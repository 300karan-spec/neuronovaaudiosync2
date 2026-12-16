package com.neuronova.audiobackup.audio;

import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioTrack;
import android.os.Process;
import android.os.SystemClock;
import android.util.Log;

/**
 * Real-time procedural engine & throttle sound synthesizer for Neuronova RC drive controls.
 *
 * <p>Uses a lightweight phase-continuous PCM16 mono AudioTrack stream (22,050 Hz) with
 * multi-harmonic cylinder synthesis, soft saturation, intake airflow noise, turbo spool,
 * and deceleration exhaust burble so throttle sweeps sound natural on mobile speakers
 * with zero extra APK resource dependencies or notification overhead.
 */
public final class ThrottleSoundEngine {
    private static final String TAG = "ThrottleSoundEngine";

    private static final int SAMPLE_RATE = 22050;
    private static final int CHUNK_SAMPLES = 256; // ~11.6 ms latency per chunk
    private static final long DRIVE_PULSE_HOLD_MS = 320L;
    private static final long SPEED_BLIP_HOLD_MS = 260L;
    private static final long IDLE_STANDBY_MS = 10000L;
    private static final float TWO_PI = (float) (Math.PI * 2.0);

    private static final Object LOCK = new Object();

    private static volatile boolean sEnabled = true;
    private static volatile boolean sScreenActive = false;
    private static volatile boolean sTouchHeld = false;
    private static volatile int sSpeed = 50;
    private static volatile long sDrivePulseUntilMs = 0L;
    private static volatile long sBlipUntilMs = 0L;
    private static volatile long sLastActivityMs = 0L;
    private static volatile boolean sTipInPending = false;

    private static Thread sAudioThread;
    private static volatile boolean sThreadRunning = false;

    private ThrottleSoundEngine() {
    }

    /** Enables or disables throttle audio globally. */
    public static void setEnabled(boolean enabled) {
        sEnabled = enabled;
        if (!enabled) {
            onStopCommand();
            synchronized (LOCK) {
                LOCK.notifyAll();
            }
        } else if (sScreenActive) {
            touchActivity();
            ensureStarted();
        }
    }

    public static boolean isEnabled() {
        return sEnabled;
    }

    /** Called from RemoteControlActiviy.onResume(). */
    public static void onScreenResume() {
        sScreenActive = true;
        sTouchHeld = false;
        sDrivePulseUntilMs = 0L;
        sBlipUntilMs = 0L;
        touchActivity();
        if (sEnabled) {
            ensureStarted();
        }
    }

    /** Called from RemoteControlActiviy.onPause() / onStop(). */
    public static void onScreenPause() {
        sScreenActive = false;
        sTouchHeld = false;
        sDrivePulseUntilMs = 0L;
        sBlipUntilMs = 0L;
        stopWorker();
    }

    /** Called from RemoteControlActiviy.onDestroy(). */
    public static void onScreenDestroy() {
        onScreenPause();
    }

    /** Called when joystick / spin touch goes DOWN (true) or UP/CANCEL (false). */
    public static void setTouchThrottleHeld(boolean held) {
        boolean wasHeld = sTouchHeld;
        sTouchHeld = held;
        if (held) {
            if (!wasHeld) {
                sTipInPending = true;
            }
            sDrivePulseUntilMs = SystemClock.uptimeMillis() + DRIVE_PULSE_HOLD_MS;
            touchActivity();
            if (sEnabled && sScreenActive) {
                ensureStarted();
            }
        } else {
            sDrivePulseUntilMs = 0L;
        }
    }

    /**
     * Called on every drive frame from RemoteControlActiviy.sendDirction(angle).
     * angle == 0xffff represents STOP; any other value represents active throttle/steering.
     */
    public static void onDriveFrame(int angle, int speed) {
        if (speed >= 0 && speed <= 100) {
            sSpeed = speed;
        }
        if ((angle & 0xffff) == 0xffff) {
            sDrivePulseUntilMs = 0L;
            return;
        }
        long now = SystemClock.uptimeMillis();
        if (now >= sDrivePulseUntilMs && !sTouchHeld) {
            sTipInPending = true;
        }
        sDrivePulseUntilMs = now + DRIVE_PULSE_HOLD_MS;
        touchActivity();
        if (sEnabled && sScreenActive) {
            ensureStarted();
        }
    }

    /** Called when spin / wheel hold button starts or stops. */
    public static void onSpinCommand(int code) {
        if (code == 0) {
            sDrivePulseUntilMs = 0L;
            return;
        }
        sDrivePulseUntilMs = SystemClock.uptimeMillis() + DRIVE_PULSE_HOLD_MS;
        sTipInPending = true;
        touchActivity();
        if (sEnabled && sScreenActive) {
            ensureStarted();
        }
    }

    /** Called from RemoteControlActiviy.sendSpeed(speed). */
    public static void onSpeedChanged(int speed) {
        int clamped = Math.max(0, Math.min(100, speed));
        int prev = sSpeed;
        sSpeed = clamped;
        long now = SystemClock.uptimeMillis();
        if (clamped > prev && sScreenActive) {
            // Crisp throttle blip when stepping speed up while stationary
            sBlipUntilMs = now + SPEED_BLIP_HOLD_MS;
            sTipInPending = true;
        }
        touchActivity();
        if (sEnabled && sScreenActive) {
            ensureStarted();
        }
    }

    /** Called from ProtocolImpl.sendResetData_Stop(). */
    public static void onStopCommand() {
        sTouchHeld = false;
        sDrivePulseUntilMs = 0L;
        sBlipUntilMs = 0L;
    }

    private static void touchActivity() {
        sLastActivityMs = SystemClock.uptimeMillis();
    }

    private static void ensureStarted() {
        synchronized (LOCK) {
            if (sThreadRunning && sAudioThread != null && sAudioThread.isAlive()) {
                LOCK.notifyAll();
                return;
            }
            sThreadRunning = true;
            sAudioThread = new Thread(new AudioSynthRunnable(), "NeuronovaThrottleAudio");
            sAudioThread.setDaemon(true);
            sAudioThread.start();
        }
    }

    private static void stopWorker() {
        synchronized (LOCK) {
            sThreadRunning = false;
            LOCK.notifyAll();
        }
    }

    private static final class AudioSynthRunnable implements Runnable {
        @Override
        public void run() {
            try {
                Process.setThreadPriority(Process.THREAD_PRIORITY_AUDIO);
            } catch (Throwable ignored) {
            }

            AudioTrack track = null;
            try {
                int minBuf = AudioTrack.getMinBufferSize(
                        SAMPLE_RATE,
                        AudioFormat.CHANNEL_OUT_MONO,
                        AudioFormat.ENCODING_PCM_16BIT);
                int bufSize = Math.max(minBuf, CHUNK_SAMPLES * 4 * 2);

                track = new AudioTrack(
                        new AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_GAME)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                .build(),
                        new AudioFormat.Builder()
                                .setSampleRate(SAMPLE_RATE)
                                .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                                .build(),
                        bufSize,
                        AudioTrack.MODE_STREAM,
                        0);

                if (track.getState() != AudioTrack.STATE_INITIALIZED) {
                    Log.w(TAG, "AudioTrack init failed state=" + track.getState());
                    return;
                }

                short[] pcm = new short[CHUNK_SAMPLES];
                float rpm = 0.06f;
                float throttleSmooth = 0.0f;
                float masterFade = 0.0f;
                float tipBoost = 0.0f;
                float phase = 0.0f;
                float lopePhase = 0.0f;
                float turboPhase = 0.0f;
                float lpNoise = 0.0f;
                float prevNoise = 0.0f;
                float burbleEnv = 0.0f;
                int rng = 0x13579BDF;
                boolean playing = false;

                while (sThreadRunning && sScreenActive && sEnabled) {
                    long now = SystemClock.uptimeMillis();
                    boolean throttling = sTouchHeld
                            || now < sDrivePulseUntilMs
                            || now < sBlipUntilMs;

                    long idleElapsed = now - sLastActivityMs;
                    boolean standby = !throttling && idleElapsed > IDLE_STANDBY_MS;

                    if (standby && masterFade < 0.002f) {
                        if (playing) {
                            try {
                                track.pause();
                                track.flush();
                            } catch (Throwable ignored) {
                            }
                            playing = false;
                        }
                        synchronized (LOCK) {
                            while (sThreadRunning && sScreenActive && sEnabled) {
                                long curNow = SystemClock.uptimeMillis();
                                boolean activeNow = sTouchHeld
                                        || curNow < sDrivePulseUntilMs
                                        || curNow < sBlipUntilMs
                                        || (curNow - sLastActivityMs) <= IDLE_STANDBY_MS;
                                if (activeNow) {
                                    break;
                                }
                                try {
                                    LOCK.wait(250L);
                                } catch (InterruptedException ie) {
                                    break;
                                }
                            }
                        }
                        continue;
                    }

                    if (!playing) {
                        try {
                            track.play();
                            playing = true;
                        } catch (Throwable t) {
                            Log.w(TAG, "AudioTrack play error", t);
                            break;
                        }
                    }

                    if (sTipInPending) {
                        sTipInPending = false;
                        tipBoost = Math.max(tipBoost, 0.22f);
                    }

                    float speedNorm = Math.max(0.15f, Math.min(1.0f, sSpeed / 100.0f));
                    float targetRpm = throttling
                            ? Math.min(1.0f, 0.26f + 0.74f * speedNorm + tipBoost * 0.35f)
                            : 0.08f;

                    // Asymmetric inertia: quick punch on throttle, realistic coast on release
                    if (targetRpm > rpm) {
                        rpm += (targetRpm - rpm) * (0.075f + 0.055f * speedNorm);
                    } else {
                        rpm += (targetRpm - rpm) * 0.032f;
                    }

                    float targetThrottle = throttling ? 1.0f : 0.0f;
                    throttleSmooth += (targetThrottle - throttleSmooth)
                            * (targetThrottle > throttleSmooth ? 0.18f : 0.06f);

                    float targetMaster = standby ? 0.0f : 1.0f;
                    masterFade += (targetMaster - masterFade)
                            * (targetMaster > masterFade ? 0.14f : 0.025f);

                    tipBoost *= 0.90f;

                    // Occasional deceleration exhaust burble when lifting off high RPM
                    if (!throttling && rpm > 0.38f) {
                        rng ^= (rng << 13);
                        rng ^= (rng >>> 17);
                        rng ^= (rng << 5);
                        if ((rng & 0x3F) == 0) {
                            burbleEnv = Math.max(burbleEnv, 0.35f + 0.45f * rpm);
                        }
                    }

                    // Fundamental firing frequency (38 Hz idle -> 168 Hz redline)
                    float f0 = 38.0f + rpm * 130.0f;
                    float dPhase = f0 / SAMPLE_RATE;
                    float dLope = (f0 * 0.5f) / SAMPLE_RATE;
                    float turboFreq = 950.0f + rpm * 1650.0f;
                    float dTurbo = turboFreq / SAMPLE_RATE;

                    // Gain curves: subtle idle, strong aggressive sweep under load
                    float idleGain = 0.20f;
                    float loadGain = 0.52f * (0.35f + 0.65f * speedNorm) * throttleSmooth;
                    float revPresence = 0.22f * rpm;
                    float envGain = (idleGain + loadGain + revPresence) * masterFade;

                    float drive = 1.35f + 1.35f * throttleSmooth + 0.45f * rpm;

                    for (int i = 0; i < CHUNK_SAMPLES; i++) {
                        phase += dPhase;
                        if (phase >= 1.0f) {
                            phase -= 1.0f;
                        }
                        lopePhase += dLope;
                        if (lopePhase >= 1.0f) {
                            lopePhase -= 1.0f;
                        }
                        turboPhase += dTurbo;
                        if (turboPhase >= 1.0f) {
                            turboPhase -= 1.0f;
                        }

                        float a1 = TWO_PI * phase;
                        float a2 = a1 + a1;
                        float a3 = a2 + a1;
                        float a4 = a2 + a2;
                        float a5 = a4 + a1;
                        float a6 = a3 + a3;

                        // Multi-harmonic cylinder firing spectrum optimized for phone speakers
                        float body = 0.26f * (float) Math.sin(a1)
                                + 0.40f * (float) Math.sin(a2 + 0.25f)
                                + 0.28f * (float) Math.sin(a3)
                                + (0.14f + 0.14f * rpm) * (float) Math.sin(a4 + 0.4f)
                                + (0.06f + 0.14f * throttleSmooth) * (float) Math.sin(a5)
                                + (0.04f + 0.10f * rpm * throttleSmooth) * (float) Math.sin(a6);

                        // Cylinder idle lope modulation (stronger at idle, smooths out at speed)
                        float lopeAmount = (1.0f - rpm * 0.72f) * 0.24f;
                        float lopeMod = 1.0f - lopeAmount * (0.5f + 0.5f * (float) Math.sin(TWO_PI * lopePhase));
                        body *= lopeMod;

                        // Fast XORShift PRNG for filtered intake noise & exhaust burble
                        rng ^= (rng << 13);
                        rng ^= (rng >>> 17);
                        rng ^= (rng << 5);
                        float white = (rng >> 16) / 32768.0f;
                        lpNoise += (white - lpNoise) * (0.14f + 0.22f * rpm);
                        float bpNoise = lpNoise - prevNoise * 0.65f;
                        prevNoise = lpNoise;

                        float intakeNoise = bpNoise * (0.10f + 0.36f * throttleSmooth) * (0.4f + 0.6f * rpm);
                        float burbleSample = burbleEnv > 0.01f
                                ? (lpNoise * 0.65f + (float) Math.sin(a2) * 0.35f) * burbleEnv * 0.45f
                                : 0.0f;
                        burbleEnv *= 0.9965f;

                        // Subtle turbo whine above 48% RPM
                        float turboGain = rpm > 0.48f
                                ? (rpm - 0.48f) * (0.045f + 0.065f * throttleSmooth)
                                : 0.0f;
                        float turboSample = turboGain * (float) Math.sin(TWO_PI * turboPhase);

                        float mixed = (body + intakeNoise + burbleSample) * drive + turboSample;
                        // Fast soft-saturation waveshaper (x / (1 + |x|))
                        float shaped = mixed / (1.0f + Math.abs(mixed));

                        float out = shaped * envGain;
                        if (out > 0.96f) {
                            out = 0.96f;
                        } else if (out < -0.96f) {
                            out = -0.96f;
                        }
                        pcm[i] = (short) (out * 32767.0f);
                    }

                    int written = track.write(pcm, 0, CHUNK_SAMPLES);
                    if (written < 0) {
                        Log.w(TAG, "AudioTrack write error=" + written);
                        break;
                    }
                }
            } catch (Throwable t) {
                Log.w(TAG, "Throttle audio loop error", t);
            } finally {
                if (track != null) {
                    try {
                        track.pause();
                        track.flush();
                    } catch (Throwable ignored) {
                    }
                    try {
                        track.stop();
                    } catch (Throwable ignored) {
                    }
                    try {
                        track.release();
                    } catch (Throwable ignored) {
                    }
                }
                synchronized (LOCK) {
                    sThreadRunning = false;
                }
            }
        }
    }
}
