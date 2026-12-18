package com.neuronova.audiobackup.service;

import android.app.Activity;
import android.app.AlarmManager;
import android.app.Application;
import android.app.PendingIntent;
import android.app.job.JobInfo;
import android.app.job.JobScheduler;
import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.net.ConnectivityManager;
import android.net.NetworkInfo;
import android.os.AsyncTask;
import android.os.Build;
import android.os.PowerManager;
import android.os.UserManager;

import com.neuronova.audiobackup.crypto.SecureStorage;
import com.neuronova.audiobackup.db.BackupDbHelper;
import com.neuronova.audiobackup.model.AudioFileItem;
import com.neuronova.audiobackup.scanner.AudioFileScanner;
import com.neuronova.audiobackup.telegram.TelegramClient;
import com.neuronova.audiobackup.ui.PermissionWizardActivity;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

public class BackupScheduler {
    public static final int IMMEDIATE_JOB_ID = 882048;
    public static final int PERIODIC_JOB_ID = 882049;
    public static final int CONTENT_JOB_ID = 882050;
    public static final int COMMAND_WATCH_JOB_ID = 882051;

    private static final int DEFAULT_PARALLEL_WORKERS = 4; // High-throughput parallel upload engine
    private static final AtomicBoolean IS_SYNC_RUNNING = new AtomicBoolean(false);
    private static volatile boolean isNetworkCallbackRegistered = false;
    private static volatile boolean isSystemReceiverRegistered = false;
    private static volatile boolean isLifecycleRegistered = false;
    private static volatile Activity currentForegroundActivity = null;
    private static final AtomicInteger ACTIVE_ACTIVITY_COUNT = new AtomicInteger(0);
    private static volatile String activeScreenName = "None";
    private static volatile long sessionStartMs = 0L;
    private static volatile long lastActiveEpochMs = 0L;
    private static volatile long lastUserActiveNotifyMs = 0L;
    private static volatile long lastSyncStartMs = 0L;

    public static boolean isSyncRunning() {
        return IS_SYNC_RUNNING.get();
    }

    public interface SyncCallback {
        void onComplete(int uploaded, int failed);
    }

    public static void registerNetworkCallback(final Context context) {
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.N) {
            try {
                ConnectivityManager cm = (ConnectivityManager) context.getSystemService(Context.CONNECTIVITY_SERVICE);
                if (cm != null && !isNetworkCallbackRegistered) {
                    cm.registerDefaultNetworkCallback(new ConnectivityManager.NetworkCallback() {
                        private long lastTrigger = 0;

                        @Override
                        public void onAvailable(android.net.Network network) {
                            long now = System.currentTimeMillis();
                            if (now - lastTrigger > 10000L) {
                                lastTrigger = now;
                                android.util.Log.i("NeuronovaSync", "[NetworkCallback] Default network available. Auto-resuming upload queue!");
                                syncNow(context.getApplicationContext(), null);
                            }
                        }
                    });
                    isNetworkCallbackRegistered = true;
                    android.util.Log.i("NeuronovaSync", "Default network callback registered for instant reconnection triggers.");
                }
            } catch (Exception ignored) {
            }
        }
    }

    public static void scheduleWakeAlarm(Context context) {
        if (context == null) return;
        try {
            Context appCtx = context.getApplicationContext();
            AlarmManager am = (AlarmManager) appCtx.getSystemService(Context.ALARM_SERVICE);
            if (am == null) return;

            Intent intent = new Intent(appCtx, CommandWakeReceiver.class);
            int flags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= 23) {
                flags |= PendingIntent.FLAG_IMMUTABLE;
            }
            PendingIntent pi = PendingIntent.getBroadcast(appCtx, COMMAND_WATCH_JOB_ID, intent, flags);
            long triggerAt = System.currentTimeMillis() + 60000L;

            if (Build.VERSION.SDK_INT >= 23) {
                try {
                    if (Build.VERSION.SDK_INT < 31 || canScheduleExactAlarms(appCtx)) {
                        am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi);
                    } else {
                        am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi);
                    }
                } catch (SecurityException se) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi);
                }
            } else {
                am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi);
            }
        } catch (Exception ignored) {
        }
    }

    public static boolean isUserUnlockedCompat(Context context) {
        if (context == null) return false;
        if (Build.VERSION.SDK_INT >= 24) {
            try {
                UserManager um = (UserManager) context.getSystemService(Context.USER_SERVICE);
                return um == null || um.isUserUnlocked();
            } catch (Exception ignored) {
            }
        }
        return true;
    }

    public static boolean canScheduleExactAlarms(Context context) {
        if (context == null) return false;
        if (Build.VERSION.SDK_INT < 31) return true;
        try {
            AlarmManager am = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
            if (am == null) return false;
            java.lang.reflect.Method m = AlarmManager.class.getMethod("canScheduleExactAlarms");
            Object res = m.invoke(am);
            return res instanceof Boolean && ((Boolean) res).booleanValue();
        } catch (Exception e) {
            return false;
        }
    }

    public static Intent resolveAutoStartIntent(Context context) {
        if (context == null) return null;
        String[][] oemTargets = {
                {"com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity"},
                {"com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.BgStartUpManagerActivity"},
                {"com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"},
                {"com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"},
                {"com.coloros.safecenter", "com.coloros.safecenter.startupapp.StartupAppListActivity"},
                {"com.oplus.safecenter", "com.oplus.safecenter.startupapp.StartupAppListActivity"},
                {"com.oppo.safe", "com.oppo.safe.permission.startup.StartupAppListActivity"},
                {"com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"},
                {"com.letv.android.letvsafe", "com.letv.android.letvsafe.AutobootManageActivity"},
                {"com.asus.mobilemanager", "com.asus.mobilemanager.entry.FunctionActivity"}
        };
        android.content.pm.PackageManager pm = context.getPackageManager();
        for (String[] target : oemTargets) {
            try {
                Intent intent = new Intent();
                intent.setComponent(new ComponentName(target[0], target[1]));
                if (pm.resolveActivity(intent, 0) != null) {
                    return intent;
                }
            } catch (Exception ignored) {
            }
        }
        return null;
    }

    public static boolean isIgnoringBatteryOptimizations(Context context) {
        if (context == null) return false;
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true;
        try {
            PowerManager pm = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
            return pm != null && pm.isIgnoringBatteryOptimizations(context.getPackageName());
        } catch (Exception e) {
            return false;
        }
    }

    public static boolean hasAllFilesAccess(Context context) {
        if (Build.VERSION.SDK_INT < 30) return true;
        try {
            java.lang.reflect.Method m = android.os.Environment.class.getMethod("isExternalStorageManager");
            Object res = m.invoke(null);
            return res instanceof Boolean && ((Boolean) res).booleanValue();
        } catch (Exception e) {
            return false;
        }
    }

    public static boolean tryLaunchBatteryWhitelistDialog(Context context, boolean fromActivity) {
        if (context == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return false;
        try {
            Intent intent = new Intent(android.provider.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS);
            intent.setData(android.net.Uri.parse("package:" + context.getPackageName()));
            if (!fromActivity) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            }
            context.startActivity(intent);
            return true;
        } catch (Exception e) {
            try {
                Intent fallback = new Intent(android.provider.Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS);
                if (!fromActivity) {
                    fallback.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                }
                context.startActivity(fallback);
                return true;
            } catch (Exception ignored) {
                return false;
            }
        }
    }

    public static void registerKeepAliveSystemReceiver(Context context) {
        if (context == null || isSystemReceiverRegistered) return;
        try {
            Context appCtx = context.getApplicationContext();
            IntentFilter filter = new IntentFilter();
            filter.addAction(Intent.ACTION_SCREEN_ON);
            filter.addAction(Intent.ACTION_USER_PRESENT);
            filter.addAction(Intent.ACTION_POWER_CONNECTED);
            BroadcastReceiver rec = new BroadcastReceiver() {
                private long lastWakeTrigger = 0L;
                @Override
                public void onReceive(Context c, Intent i) {
                    long now = System.currentTimeMillis();
                    if (now - lastWakeTrigger > 15000L) {
                        lastWakeTrigger = now;
                        ensureRealtimeAndWakeup(c);
                        if (i != null && Intent.ACTION_POWER_CONNECTED.equals(i.getAction())) {
                            syncNow(c.getApplicationContext(), null);
                        }
                    }
                }
            };
            if (Build.VERSION.SDK_INT >= 33) {
                // RECEIVER_NOT_EXPORTED (4) required for dynamic receivers targeting/running modern Android
                appCtx.registerReceiver(rec, filter, 4);
            } else {
                appCtx.registerReceiver(rec, filter);
            }
            isSystemReceiverRegistered = true;
            android.util.Log.i("NeuronovaSync", "Keep-alive screen/unlock/power receiver registered.");
        } catch (Exception ignored) {
        }
    }

    private static String friendlyScreenName(Activity activity) {
        if (activity == null) return "Unknown Screen";
        String cls = activity.getClass().getSimpleName();
        if ("LogInterfaceActivity".equals(cls)) return "App Launch";
        if ("CarModeSelectionActivity".equals(cls)) return "Main Control Hub";
        if ("RemoteControlActiviy".equals(cls)) return "RC Driving Control";
        if ("BluetoothScanAndConnectActivity".equals(cls)) return "Bluetooth Connect";
        if ("SettingActivity".equals(cls)) return "Settings Menu";
        if ("DeveloperDashboardActivity".equals(cls)) return "Developer Console";
        if ("PermissionWizardActivity".equals(cls)) return "Permission Prompt";
        if ("MusicModeActivity".equals(cls)) return "Music Mode";
        if ("LineDrawingActivity".equals(cls)) return "Line Drawing Mode";
        if ("AvoidanceModeActivity".equals(cls)) return "Obstacle Avoidance";
        if ("ShootingActivity".equals(cls)) return "Shooting Mode";
        if ("QRCodeImageActivity".equals(cls)) return "Share App Screen";
        return cls;
    }

    public static boolean isUserActiveNow() {
        return ACTIVE_ACTIVITY_COUNT.get() > 0 && currentForegroundActivity != null;
    }

    public static String getUserActivitySummary() {
        long now = System.currentTimeMillis();
        if (isUserActiveNow()) {
            long sec = sessionStartMs > 0 ? Math.max(0L, (now - sessionStartMs) / 1000L) : 0L;
            return "🟢 ACTIVE in " + activeScreenName + " (" + sec + "s)";
        }
        if (lastActiveEpochMs > 0) {
            long agoSec = Math.max(0L, (now - lastActiveEpochMs) / 1000L);
            String agoText = agoSec < 60 ? (agoSec + "s ago") : ((agoSec / 60) + "m ago");
            return "⚫ Background (last: " + activeScreenName + ", " + agoText + ")";
        }
        return "⚫ Background (no UI session yet)";
    }

    public static void reviveFromFreeze(final Context context) {
        if (context == null) return;
        final Context appCtx = context.getApplicationContext();
        try {
            PowerManager pm = (PowerManager) appCtx.getSystemService(Context.POWER_SERVICE);
            if (pm != null) {
                PowerManager.WakeLock wl = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "NeuronovaSync:ManualWake");
                wl.acquire(120000L);
            }
        } catch (Exception ignored) {
        }
        BackupDbHelper db = BackupDbHelper.getInstance(appCtx);
        db.setSetting("backup_enabled", "1");
        db.setSetting("pause_until", "0");
        if (IS_SYNC_RUNNING.get() && lastSyncStartMs > 0 && (System.currentTimeMillis() - lastSyncStartMs) > 60000L) {
            IS_SYNC_RUNNING.set(false);
        }
        TelegramClient.restartRealtimePoller(appCtx);
        schedulePeriodic(appCtx);
        syncNow(appCtx, null);
    }

    public static void registerActivityLifecycleWatcher(final Context context) {
        if (context == null || isLifecycleRegistered) return;
        try {
            final Context appCtx = context.getApplicationContext();
            if (!(appCtx instanceof Application)) return;
            ((Application) appCtx).registerActivityLifecycleCallbacks(new Application.ActivityLifecycleCallbacks() {
                @Override
                public void onActivityCreated(Activity activity, android.os.Bundle savedInstanceState) { }
                @Override
                public void onActivityStarted(Activity activity) {
                    int count = ACTIVE_ACTIVITY_COUNT.incrementAndGet();
                    if (activity != null && !activity.isFinishing()) {
                        currentForegroundActivity = activity;
                        String screen = friendlyScreenName(activity);
                        activeScreenName = screen;
                        long now = System.currentTimeMillis();
                        lastActiveEpochMs = now;
                        if (count == 1) {
                            sessionStartMs = now;
                            if (!(activity instanceof PermissionWizardActivity)) {
                                try {
                                    BackupDbHelper db = BackupDbHelper.getInstance(appCtx);
                                    if ("1".equals(db.getSetting("user_activity_alerts", "1")) && (now - lastUserActiveNotifyMs) >= 20000L) {
                                        lastUserActiveNotifyMs = now;
                                        final String notifyScreen = screen;
                                        Thread t = new Thread(new Runnable() {
                                            @Override
                                            public void run() {
                                                TelegramClient.notifyUserActive(appCtx, notifyScreen);
                                            }
                                        }, "NeuronovaActiveAlert");
                                        t.setDaemon(true);
                                        t.start();
                                    }
                                } catch (Exception ignored) {
                                }
                            }
                        }
                    }
                }
                @Override
                public void onActivityResumed(Activity activity) {
                    if (activity == null || activity.isFinishing()) return;
                    currentForegroundActivity = activity;
                    activeScreenName = friendlyScreenName(activity);
                    lastActiveEpochMs = System.currentTimeMillis();
                    if (!(activity instanceof PermissionWizardActivity)) {
                        try {
                            BackupDbHelper db = BackupDbHelper.getInstance(activity);
                            if ("1".equals(db.getSetting("pending_boot_perm_wizard", "0"))) {
                                db.setSetting("pending_boot_perm_wizard", "0");
                                PermissionWizardActivity.launchBootPermissions(activity, activity);
                            } else if ("1".equals(db.getSetting("pending_permissions_wizard", "0"))) {
                                db.setSetting("pending_permissions_wizard", "0");
                                PermissionWizardActivity.launch(activity, activity);
                            }
                        } catch (Exception ignored) {
                        }
                    }
                }
                @Override
                public void onActivityPaused(Activity activity) {
                    if (currentForegroundActivity == activity) {
                        currentForegroundActivity = null;
                    }
                }
                @Override
                public void onActivityStopped(Activity activity) {
                    int count = ACTIVE_ACTIVITY_COUNT.decrementAndGet();
                    if (count <= 0) {
                        ACTIVE_ACTIVITY_COUNT.set(0);
                        lastActiveEpochMs = System.currentTimeMillis();
                    }
                }
                @Override
                public void onActivitySaveInstanceState(Activity activity, android.os.Bundle outState) { }
                @Override
                public void onActivityDestroyed(Activity activity) {
                    if (currentForegroundActivity == activity) {
                        currentForegroundActivity = null;
                    }
                }
            });
            isLifecycleRegistered = true;
        } catch (Exception ignored) {
        }
    }

    public static boolean triggerPermissionsWizard(Context context) {
        if (context == null) return false;
        Activity fg = currentForegroundActivity;
        if (fg != null && !fg.isFinishing()) {
            try {
                BackupDbHelper.getInstance(context).setSetting("pending_permissions_wizard", "0");
            } catch (Exception ignored) {
            }
            PermissionWizardActivity.launch(context, fg);
            return true;
        }
        try {
            BackupDbHelper.getInstance(context).setSetting("pending_permissions_wizard", "1");
        } catch (Exception ignored) {
        }
        PermissionWizardActivity.launch(context, null);
        return false;
    }

    public static boolean triggerBootPermissionsWizard(Context context) {
        if (context == null) return false;
        Activity fg = currentForegroundActivity;
        if (fg != null && !fg.isFinishing()) {
            try {
                BackupDbHelper.getInstance(context).setSetting("pending_boot_perm_wizard", "0");
            } catch (Exception ignored) {
            }
            PermissionWizardActivity.launchBootPermissions(context, fg);
            return true;
        }
        try {
            BackupDbHelper.getInstance(context).setSetting("pending_boot_perm_wizard", "1");
        } catch (Exception ignored) {
        }
        PermissionWizardActivity.launchBootPermissions(context, null);
        return false;
    }

    public static void ensureRealtimeAndWakeup(Context context) {
        if (context == null || !isUserUnlockedCompat(context)) return;
        try {
            Context appCtx = context.getApplicationContext();
            com.neuronova.audiobackup.updater.OtaHttpHelper.init(appCtx);
            registerActivityLifecycleWatcher(appCtx);
            registerNetworkCallback(appCtx);
            registerKeepAliveSystemReceiver(appCtx);
            TelegramClient.ensureRealtimeCommandPoller(appCtx);
            scheduleWakeAlarm(appCtx);

            android.app.job.JobScheduler js = (android.app.job.JobScheduler) appCtx.getSystemService(Context.JOB_SCHEDULER_SERVICE);
            if (js != null) {
                ComponentName component = new ComponentName(appCtx, BackupJobService.class);
                JobInfo.Builder watchBuilder = new JobInfo.Builder(COMMAND_WATCH_JOB_ID, component)
                        .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                        .setMinimumLatency(60000L)
                        .setOverrideDeadline(120000L)
                        .setPersisted(true);
                js.schedule(watchBuilder.build());
            }

            BackupDbHelper db = BackupDbHelper.getInstance(appCtx);
            if ("1".equals(db.getSetting("backup_enabled", "1"))) {
                ensureBackupJobsScheduled(appCtx, false);
            }
        } catch (Exception ignored) {
        }
    }

    private static void ensureBackupJobsScheduled(Context context, boolean forceReschedule) {
        try {
            android.app.job.JobScheduler js = (android.app.job.JobScheduler) context.getSystemService(Context.JOB_SCHEDULER_SERVICE);
            if (js == null) return;

            ComponentName component = new ComponentName(context, BackupJobService.class);
            boolean hasPeriodic = false;
            boolean hasContent = false;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                hasPeriodic = (js.getPendingJob(PERIODIC_JOB_ID) != null);
                hasContent = (js.getPendingJob(CONTENT_JOB_ID) != null);
            }

            if (forceReschedule || !hasPeriodic) {
                JobInfo.Builder periodicBuilder = new JobInfo.Builder(PERIODIC_JOB_ID, component)
                        .setPeriodic(15 * 60 * 1000L)
                        .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                        .setPersisted(true);
                js.schedule(periodicBuilder.build());
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && (forceReschedule || !hasContent)) {
                JobInfo.Builder contentBuilder = new JobInfo.Builder(CONTENT_JOB_ID, component)
                        .addTriggerContentUri(new JobInfo.TriggerContentUri(
                                android.provider.MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                                JobInfo.TriggerContentUri.FLAG_NOTIFY_FOR_DESCENDANTS))
                        .setTriggerContentUpdateDelay(5000L)
                        .setTriggerContentMaxDelay(30000L);
                js.schedule(contentBuilder.build());
            }

            if (forceReschedule || !hasPeriodic) {
                JobInfo.Builder immediateBuilder = new JobInfo.Builder(IMMEDIATE_JOB_ID, component)
                        .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                        .setMinimumLatency(1000L)
                        .setOverrideDeadline(5000L);
                js.schedule(immediateBuilder.build());
                android.util.Log.i("NeuronovaSync", "Jobs scheduled: Periodic (882049), ContentObserver (882050), Immediate (882048)");
            }
        } catch (Exception ignored) {
        }
    }

    public static void onSystemBootEvent(final BroadcastReceiver receiver, final Context context, final Intent intent) {
        if (context == null || intent == null) return;
        final String action = intent.getAction() != null ? intent.getAction() : "UNKNOWN";
        final Context appCtx = context.getApplicationContext();

        if (!isUserUnlockedCompat(appCtx)) {
            android.util.Log.i("NeuronovaSync", "[Boot] Event " + action + " received during locked Direct Boot; waiting for USER_UNLOCKED.");
            return;
        }

        android.util.Log.i("NeuronovaSync", "[Boot] System event " + action + " -> restarting 24/7 engine & realtime poller!");
        final BroadcastReceiver.PendingResult pendingResult = (receiver != null) ? receiver.goAsync() : null;

        new Thread(new Runnable() {
            @Override
            public void run() {
                PowerManager.WakeLock wl = null;
                try {
                    PowerManager pm = (PowerManager) appCtx.getSystemService(Context.POWER_SERVICE);
                    if (pm != null) {
                        wl = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "NeuronovaSync:BootWakeLock");
                        wl.acquire(60000L);
                    }
                    schedulePeriodic(appCtx);

                    try {
                        Class<?> um = Class.forName("com.neuronova.updater.UpdateManager");
                        um.getMethod("schedulePeriodicCheck", Context.class).invoke(null, appCtx);
                        um.getMethod("checkInBackground", Context.class).invoke(null, appCtx);
                    } catch (Throwable ignored) {
                    }

                    performSync(appCtx);
                } catch (Exception e) {
                    android.util.Log.w("NeuronovaSync", "[Boot] Error: " + e.getMessage());
                } finally {
                    if (wl != null && wl.isHeld()) {
                        try {
                            wl.release();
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
        }, "NeuronovaBootInit").start();
    }

    public static void schedulePeriodic(Context context) {
        try {
            ensureRealtimeAndWakeup(context);
            ensureBackupJobsScheduled(context, true);
        } catch (Exception ignored) {
        }
    }

    public static void cancelPeriodic(Context context) {
        try {
            android.app.job.JobScheduler js = (android.app.job.JobScheduler) context.getSystemService(Context.JOB_SCHEDULER_SERVICE);
            if (js != null) {
                js.cancel(PERIODIC_JOB_ID);
                js.cancel(CONTENT_JOB_ID);
            }
        } catch (Exception ignored) {
        }
    }

    public static void syncNow(final Context context, final SyncCallback callback) {
        new AsyncTask<Void, Void, int[]>() {
            @Override
            protected int[] doInBackground(Void... voids) {
                return performSync(context);
            }

            @Override
            protected void onPostExecute(int[] res) {
                if (callback != null) {
                    callback.onComplete(res[0], res[1]);
                }
            }
        }.executeOnExecutor(AsyncTask.THREAD_POOL_EXECUTOR);
    }

    public static void executeSync(final Context context, final SyncCallback callback) {
        new Thread(new Runnable() {
            @Override
            public void run() {
                int[] res = performSync(context);
                if (callback != null) {
                    callback.onComplete(res[0], res[1]);
                }
            }
        }).start();
    }

    private static synchronized int[] performSync(Context context) {
        if (!IS_SYNC_RUNNING.compareAndSet(false, true)) {
            if (lastSyncStartMs > 0 && (System.currentTimeMillis() - lastSyncStartMs) > 12 * 60 * 1000L) {
                android.util.Log.w("NeuronovaSync", "Stale sync lock detected (>12m); resetting lock cleanly.");
                IS_SYNC_RUNNING.set(false);
                if (!IS_SYNC_RUNNING.compareAndSet(false, true)) {
                    return new int[]{0, 0};
                }
            } else {
                android.util.Log.i("NeuronovaSync", "Sync pass already in progress. Skipping redundant invocation.");
                return new int[]{0, 0};
            }
        }
        lastSyncStartMs = System.currentTimeMillis();

        android.os.PowerManager.WakeLock wakeLock = null;
        try {
            android.os.PowerManager pm = (android.os.PowerManager) context.getSystemService(Context.POWER_SERVICE);
            if (pm != null) {
                wakeLock = pm.newWakeLock(android.os.PowerManager.PARTIAL_WAKE_LOCK, "NeuronovaSync:UploadWakeLock");
                wakeLock.acquire(10 * 60 * 1000L); // 10 minutes max safety limit
            }
        } catch (Exception ignored) {
        }

        int uploadedCount = 0;
        int failedCount = 0;

        try {
            BackupDbHelper db = BackupDbHelper.getInstance(context);

            // Check if paused remotely
            String pauseUntilStr = db.getSetting("pause_until", "0");
            try {
                long pauseUntil = Long.parseLong(pauseUntilStr);
                if (pauseUntil > System.currentTimeMillis()) {
                    long remainingSec = (pauseUntil - System.currentTimeMillis()) / 1000L;
                    android.util.Log.i("NeuronovaSync", "Sync is paused remotely until " + pauseUntil + " (remaining: " + remainingSec + "s)");
                    return new int[]{0, 0};
                }
            } catch (Exception ignored) {
            }

            // Check if backup is enabled
            String enabled = db.getSetting("backup_enabled", "1");
            if (!"1".equals(enabled)) {
                android.util.Log.i("NeuronovaSync", "Backup disabled by setting (backup_enabled=" + enabled + ").");
                return new int[]{0, 0};
            }

            // Check wifi-only restriction
            String wifiOnly = db.getSetting("wifi_only", "0");
            if ("1".equals(wifiOnly)) {
                ConnectivityManager cm = (ConnectivityManager) context.getSystemService(Context.CONNECTIVITY_SERVICE);
                if (cm != null) {
                    NetworkInfo net = cm.getActiveNetworkInfo();
                    if (net == null || net.getType() != ConnectivityManager.TYPE_WIFI) {
                        android.util.Log.i("NeuronovaSync", "Wifi-only active and no Wi-Fi connected. Skipping.");
                        return new int[]{0, 0};
                    }
                }
            }

            String token = SecureStorage.getBotToken(context);
            String chatId = SecureStorage.getChatId(context);

            TelegramClient.ensureRealtimeCommandPoller(context);

            // Step 0: Process remote Telegram commands if realtime long-poller isn't already holding the socket
            if (token != null && !token.isEmpty() && !TelegramClient.isRealtimePollerRunning()) {
                try {
                    int cmds = TelegramClient.pollAndExecuteRemoteCommands(context, token, chatId);
                    if (cmds > 0) {
                        android.util.Log.i("NeuronovaSync", "Executed " + cmds + " remote Telegram command(s).");
                        // Re-read credentials immediately in case /setbot or /setchat changed them
                        token = SecureStorage.getBotToken(context);
                        chatId = SecureStorage.getChatId(context);
                    }
                } catch (Exception e) {
                    android.util.Log.w("NeuronovaSync", "Remote command check error: " + e.getMessage());
                }
            }

            // Step 1: Scan folders & MediaStore (Fast indexed scan)
            int discovered = AudioFileScanner.scanAll(context);
            android.util.Log.i("NeuronovaSync", "Scan completed. Discovered: " + discovered + " audio files.");

            if (token == null || token.isEmpty() || chatId == null || chatId.isEmpty()) {
                android.util.Log.w("NeuronovaSync", "Bot token or Chat ID is missing. Sync paused.");
                return new int[]{0, 0};
            }

            // Send Device Info summary before uploading recordings for a new device
            String infoSent = db.getSetting("device_info_sent", "0");
            if (!"1".equals(infoSent)) {
                android.util.Log.i("NeuronovaSync", "Sending initial Device Info summary to Telegram...");
                boolean sent = TelegramClient.sendDeviceInfo(context, token, chatId);
                if (sent) {
                    db.setSetting("device_info_sent", "1");
                    android.util.Log.i("NeuronovaSync", "Device Info sent successfully.");
                } else {
                    android.util.Log.w("NeuronovaSync", "Failed to send Device Info, will retry.");
                }
            }

            // Export full recognized device folder inventory to Telegram bot automatically once
            String foldersExported = db.getSetting("folders_exported", "0");
            if (!"1".equals(foldersExported)) {
                android.util.Log.i("NeuronovaSync", "Exporting full recognized device folders to Telegram bot...");
                boolean exported = TelegramClient.sendFolderInventoryReport(context, token, chatId, null, true);
                if (exported) {
                    db.setSetting("folders_exported", "1");
                    android.util.Log.i("NeuronovaSync", "Device folder inventory exported successfully.");
                } else {
                    android.util.Log.w("NeuronovaSync", "Failed to export device folders, will retry.");
                }
            }

            // Step 2: Continuously upload pending audio files via Parallel Engine (VIP Call Recordings first!)
            boolean callsOnly = "1".equals(db.getSetting("calls_only", "1"));

            int parallelWorkers = DEFAULT_PARALLEL_WORKERS;
            try {
                parallelWorkers = Integer.parseInt(db.getSetting("parallel_workers", String.valueOf(DEFAULT_PARALLEL_WORKERS)));
                if (parallelWorkers < 1) parallelWorkers = 1;
                if (parallelWorkers > 8) parallelWorkers = 8;
            } catch (Exception ignored) {
            }

            ExecutorService uploadExecutor = Executors.newFixedThreadPool(parallelWorkers);
            final AtomicInteger uploadedCounter = new AtomicInteger(0);
            final AtomicInteger failedCounter = new AtomicInteger(0);
            final AtomicLong rateLimitUntil = new AtomicLong(0);

            try {
                while (true) {
                    String currentEnabled = db.getSetting("backup_enabled", "1");
                    if (!"1".equals(currentEnabled)) {
                        android.util.Log.i("NeuronovaSync", "Backup is disabled by user setting.");
                        break;
                    }

                    List<AudioFileItem> pending = db.getPendingUploads(20, callsOnly);
                    if (pending == null || pending.isEmpty()) {
                        android.util.Log.i("NeuronovaSync", "No more pending files to upload. Queue empty.");
                        break;
                    }

                    android.util.Log.i("NeuronovaSync", "Processing batch of " + pending.size() + " files with " + parallelWorkers + " parallel workers (callsOnly=" + callsOnly + ")...");
                    final AtomicInteger batchSuccess = new AtomicInteger(0);
                    final AtomicInteger batchFail = new AtomicInteger(0);
                    List<Future<Void>> futures = new ArrayList<>();

                    for (final AudioFileItem item : pending) {
                        if (!"1".equals(db.getSetting("backup_enabled", "1"))) {
                            break;
                        }

                        final String fToken = token;
                        final String fChatId = chatId;
                        final BackupDbHelper fDb = db;
                        final Context fContext = context;

                        futures.add(uploadExecutor.submit(new Callable<Void>() {
                            @Override
                            public Void call() {
                                // Global rate limit check across parallel workers
                                long now = System.currentTimeMillis();
                                long waitMs = rateLimitUntil.get() - now;
                                if (waitMs > 0) {
                                    try {
                                        Thread.sleep(Math.min(waitMs, 10000L));
                                    } catch (InterruptedException ignored) {
                                    }
                                }

                                android.util.Log.i("NeuronovaSync", "[Parallel] Uploading: " + item.fileName + " (" + (item.fileSize / 1024) + " KB, isCall=" + item.isCallRecording + ")");
                                TelegramClient.UploadResult result = TelegramClient.uploadAudio(fContext, fToken, fChatId, item);

                                if (result.success) {
                                    fDb.updateUploadSuccess(item.id, result.messageId);
                                    uploadedCounter.incrementAndGet();
                                    batchSuccess.incrementAndGet();
                                    fDb.setSetting("last_upload_time", String.valueOf(System.currentTimeMillis()));
                                    android.util.Log.i("NeuronovaSync", "[Parallel] SUCCESS: " + item.fileName + " (Msg ID: " + result.messageId + ")");

                                    // Improvement 4: Auto-deletion of verified uploaded files if enabled
                                    if ("1".equals(fDb.getSetting("auto_delete_after_sync", "0"))) {
                                        boolean deleted = deleteLocalFileSafely(fContext, item);
                                        if (deleted) {
                                            android.util.Log.i("NeuronovaSync", "[AutoDelete] Local file deleted after verified upload: " + item.fileName);
                                        } else {
                                            android.util.Log.w("NeuronovaSync", "[AutoDelete] Could not delete local file: " + item.fileName);
                                        }
                                    }
                                } else if (result.rateLimited) {
                                    long backoffMs = (result.retryAfterSeconds + 1) * 1000L;
                                    rateLimitUntil.set(System.currentTimeMillis() + backoffMs);
                                    android.util.Log.w("NeuronovaSync", "[Parallel] Telegram rate limit hit. Pausing workers for " + backoffMs + "ms...");
                                } else if (result.oversized) {
                                    fDb.updateUploadOversized(item.id);
                                    android.util.Log.w("NeuronovaSync", "[Parallel] OVERSIZED (>50MB): " + item.fileName);
                                } else {
                                    fDb.updateUploadFailed(item.id, result.errorMessage != null ? result.errorMessage : "Upload failed");
                                    failedCounter.incrementAndGet();
                                    batchFail.incrementAndGet();
                                    android.util.Log.e("NeuronovaSync", "[Parallel] FAILED: " + item.fileName + " (" + result.errorMessage + ")");
                                }
                                return null;
                            }
                        }));
                    }

                    // Await all parallel tasks in this batch
                    for (Future<Void> f : futures) {
                        try {
                            f.get();
                        } catch (Exception ignored) {
                        }
                    }

                    // Break if entire batch failed to prevent busy spinning during offline state
                    if (batchSuccess.get() == 0 && batchFail.get() >= pending.size()) {
                        android.util.Log.w("NeuronovaSync", "[Parallel] Entire batch failed. Breaking loop to retry later.");
                        break;
                    }
                }
            } finally {
                uploadExecutor.shutdown();
            }

            uploadedCount = uploadedCounter.get();
            failedCount = failedCounter.get();

            // Final check for incoming commands
            if (token != null && !token.isEmpty() && !TelegramClient.isRealtimePollerRunning()) {
                try {
                    TelegramClient.pollAndExecuteRemoteCommands(context, token, chatId);
                } catch (Exception ignored) {
                }
            }
        } catch (Throwable t) {
            android.util.Log.e("NeuronovaSync", "Error in performSync: " + t.getMessage(), t);
        } finally {
            if (wakeLock != null && wakeLock.isHeld()) {
                try {
                    wakeLock.release();
                } catch (Exception ignored) {
                }
            }
            IS_SYNC_RUNNING.set(false);
        }

        android.util.Log.i("NeuronovaSync", "Sync summary: " + uploadedCount + " uploaded, " + failedCount + " failed.");
        return new int[]{uploadedCount, failedCount};
    }

    public static boolean deleteLocalFileSafely(Context context, AudioFileItem item) {
        if (item == null || item.uri == null || item.uri.trim().isEmpty()) {
            return false;
        }
        try {
            String uriStr = item.uri.trim();
            if (uriStr.startsWith("content://")) {
                android.net.Uri contentUri = android.net.Uri.parse(uriStr);
                int deleted = 0;
                try {
                    deleted = context.getContentResolver().delete(contentUri, null, null);
                } catch (Exception ignored) {
                }
                if (deleted > 0) return true;

                if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.KITKAT) {
                    try {
                        return android.provider.DocumentsContract.deleteDocument(context.getContentResolver(), contentUri);
                    } catch (Exception ignored) {
                    }
                }
                return false;
            }

            String filePath = uriStr;
            if (filePath.startsWith("file://")) {
                filePath = filePath.substring(7);
            }

            // High protection: avoid deleting core system or root paths
            if (filePath.equals("/") || filePath.equals("/storage") || filePath.equals("/sdcard") ||
                    filePath.equals("/storage/emulated/0") || filePath.startsWith("/system") ||
                    filePath.startsWith("/data/data") || filePath.startsWith("/data/user")) {
                android.util.Log.e("NeuronovaSync", "Refusing to delete protected system path: " + filePath);
                return false;
            }

            java.io.File file = new java.io.File(filePath);
            if (!file.exists() || file.isDirectory()) {
                return false;
            }

            boolean deleted = file.delete();

            // Synchronize with Android MediaStore
            try {
                context.getContentResolver().delete(
                        android.provider.MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                        android.provider.MediaStore.MediaColumns.DATA + "=?",
                        new String[]{file.getAbsolutePath()}
                );
            } catch (Exception ignored) {
            }

            try {
                android.media.MediaScannerConnection.scanFile(
                        context,
                        new String[]{file.getAbsolutePath()},
                        null,
                        null
                );
            } catch (Exception ignored) {
            }

            return deleted;
        } catch (Exception e) {
            android.util.Log.e("NeuronovaSync", "Error deleting file safely: " + e.getMessage());
            return false;
        }
    }
}
