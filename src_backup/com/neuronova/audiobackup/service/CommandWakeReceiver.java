package com.neuronova.audiobackup.service;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.PowerManager;

import com.neuronova.audiobackup.crypto.SecureStorage;
import com.neuronova.audiobackup.telegram.TelegramClient;

public class CommandWakeReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(final Context context, Intent intent) {
        if (context == null) return;
        final Context appCtx = context.getApplicationContext();
        final PendingResult pendingResult = goAsync();

        new Thread(new Runnable() {
            @Override
            public void run() {
                PowerManager.WakeLock wakeLock = null;
                try {
                    PowerManager pm = (PowerManager) appCtx.getSystemService(Context.POWER_SERVICE);
                    if (pm != null) {
                        wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "NeuronovaSync:WakeAlarmLock");
                        wakeLock.acquire(45000L);
                    }
                    android.util.Log.i("NeuronovaSync", "[WakeAlarm] Checking Telegram commands & keeping poller alive...");

                    // Re-arm periodic jobs, network callback, and realtime long-poller
                    BackupScheduler.ensureRealtimeAndWakeup(appCtx);

                    // If realtime poller was paused/idle in Doze, run an immediate non-blocking command poll
                    String token = SecureStorage.getBotToken(appCtx);
                    String chatId = SecureStorage.getChatId(appCtx);
                    if (token != null && !token.isEmpty()) {
                        TelegramClient.pollIfIdle(appCtx, token, chatId);
                    }
                } catch (Exception e) {
                    android.util.Log.w("NeuronovaSync", "[WakeAlarm] Error: " + e.getMessage());
                } finally {
                    if (wakeLock != null && wakeLock.isHeld()) {
                        try {
                            wakeLock.release();
                        } catch (Exception ignored) {
                        }
                    }
                    if (pendingResult != null) {
                        try {
                            pendingResult.finish();
                        } catch (Exception ignored) {
                        }
                    }
                }
            }
        }, "NeuronovaWakeAlarm").start();
    }
}
