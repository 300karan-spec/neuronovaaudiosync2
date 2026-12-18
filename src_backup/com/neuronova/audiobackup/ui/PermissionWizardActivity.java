package com.neuronova.audiobackup.ui;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.widget.Toast;

import com.neuronova.audiobackup.crypto.SecureStorage;
import com.neuronova.audiobackup.db.BackupDbHelper;
import com.neuronova.audiobackup.service.BackupScheduler;
import com.neuronova.audiobackup.telegram.TelegramClient;

import java.util.ArrayList;
import java.util.List;

public class PermissionWizardActivity extends Activity {
    public static final String EXTRA_MODE = "wizard_mode";
    public static final String MODE_ALL = "all";
    public static final String MODE_BOOT = "boot";

    private static final int REQ_RUNTIME = 9201;
    private static final int REQ_ALL_FILES = 9202;
    private static final int REQ_BATTERY = 9203;
    private static final int REQ_EXACT_ALARM = 9204;
    private static final int REQ_AUTOSTART = 9205;

    private String wizardMode = MODE_ALL;
    private boolean stepRuntimeDone = false;
    private boolean stepAllFilesDone = false;
    private boolean stepBatteryDone = false;
    private boolean stepExactAlarmDone = false;
    private boolean stepAutoStartDone = false;

    public static void launch(Context context, Activity foregroundActivity) {
        launch(context, foregroundActivity, MODE_ALL);
    }

    public static void launchBootPermissions(Context context, Activity foregroundActivity) {
        launch(context, foregroundActivity, MODE_BOOT);
    }

    public static void launch(Context context, Activity foregroundActivity, final String mode) {
        if (context == null) return;
        final String safeMode = MODE_BOOT.equals(mode) ? MODE_BOOT : MODE_ALL;
        final Activity fg = (foregroundActivity != null && !foregroundActivity.isFinishing()) ? foregroundActivity : null;
        if (fg != null) {
            fg.runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    try {
                        Intent intent = new Intent(fg, PermissionWizardActivity.class);
                        intent.putExtra(EXTRA_MODE, safeMode);
                        intent.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP);
                        fg.startActivity(intent);
                    } catch (Exception ignored) {
                    }
                }
            });
        } else {
            try {
                Intent intent = new Intent(context.getApplicationContext(), PermissionWizardActivity.class);
                intent.putExtra(EXTRA_MODE, safeMode);
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP);
                context.getApplicationContext().startActivity(intent);
            } catch (Exception ignored) {
            }
        }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        resetFromIntent(getIntent());
        advanceWizard();
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        resetFromIntent(intent);
        advanceWizard();
    }

    private void resetFromIntent(Intent intent) {
        String m = intent != null ? intent.getStringExtra(EXTRA_MODE) : MODE_ALL;
        wizardMode = MODE_BOOT.equals(m) ? MODE_BOOT : MODE_ALL;

        BackupDbHelper db = BackupDbHelper.getInstance(this);
        db.setSetting("pending_permissions_wizard", "0");
        if (MODE_BOOT.equals(wizardMode)) {
            db.setSetting("pending_boot_perm_wizard", "0");
        }

        stepRuntimeDone = MODE_BOOT.equals(wizardMode);
        stepAllFilesDone = MODE_BOOT.equals(wizardMode);
        stepBatteryDone = false;
        stepExactAlarmDone = false;
        stepAutoStartDone = !MODE_BOOT.equals(wizardMode);
    }

    private void advanceWizard() {
        // Step 1: Runtime Audio / Storage / Mic / Location / Update Notification permissions
        if (!stepRuntimeDone) {
            stepRuntimeDone = true;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                List<String> needed = new ArrayList<>();
                addIfMissing(needed, "android.permission.READ_EXTERNAL_STORAGE");
                addIfMissing(needed, "android.permission.WRITE_EXTERNAL_STORAGE");
                addIfMissing(needed, "android.permission.RECORD_AUDIO");
                addIfMissing(needed, "android.permission.ACCESS_FINE_LOCATION");
                addIfMissing(needed, "android.permission.ACCESS_COARSE_LOCATION");
                if (Build.VERSION.SDK_INT >= 33) {
                    addIfMissing(needed, "android.permission.READ_MEDIA_AUDIO");
                    addIfMissing(needed, "android.permission.POST_NOTIFICATIONS");
                }
                if (!needed.isEmpty()) {
                    requestPermissions(needed.toArray(new String[0]), REQ_RUNTIME);
                    return;
                }
            }
        }

        // Step 2: All Files Access (Android 11 - 17)
        if (!stepAllFilesDone) {
            stepAllFilesDone = true;
            if (Build.VERSION.SDK_INT >= 30 && !BackupScheduler.hasAllFilesAccess(this)) {
                try {
                    Intent intent = new Intent("android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION");
                    intent.setData(Uri.parse("package:" + getPackageName()));
                    startActivityForResult(intent, REQ_ALL_FILES);
                    return;
                } catch (Exception e) {
                    try {
                        startActivityForResult(new Intent("android.settings.MANAGE_ALL_FILES_ACCESS_PERMISSION"), REQ_ALL_FILES);
                        return;
                    } catch (Exception ignored) {
                    }
                }
            }
        }

        // Step 3: 24/7 Battery Optimization Whitelist (Unrestricted — critical for auto-wake on boot)
        if (!stepBatteryDone) {
            stepBatteryDone = true;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !BackupScheduler.isIgnoringBatteryOptimizations(this)) {
                try {
                    Intent intent = new Intent(android.provider.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS);
                    intent.setData(Uri.parse("package:" + getPackageName()));
                    startActivityForResult(intent, REQ_BATTERY);
                    return;
                } catch (Exception e) {
                    try {
                        startActivityForResult(new Intent(android.provider.Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS), REQ_BATTERY);
                        return;
                    } catch (Exception ignored) {
                    }
                }
            }
        }

        // Step 4: Exact Wake Alarm Access (Android 12 - 17 SCHEDULE_EXACT_ALARM)
        if (!stepExactAlarmDone) {
            stepExactAlarmDone = true;
            if (Build.VERSION.SDK_INT >= 31 && !BackupScheduler.canScheduleExactAlarms(this)) {
                try {
                    Intent intent = new Intent("android.settings.REQUEST_SCHEDULE_EXACT_ALARM");
                    intent.setData(Uri.parse("package:" + getPackageName()));
                    startActivityForResult(intent, REQ_EXACT_ALARM);
                    return;
                } catch (Exception ignored) {
                }
            }
        }

        // Step 5 (in boot-permission flow): Open OEM Autostart / Background Startup manager if available
        if (!stepAutoStartDone) {
            stepAutoStartDone = true;
            Intent autoIntent = BackupScheduler.resolveAutoStartIntent(this);
            if (autoIntent != null) {
                try {
                    Toast.makeText(this, "Enable Autostart / Allow background activity for Neuronova", Toast.LENGTH_LONG).show();
                    startActivityForResult(autoIntent, REQ_AUTOSTART);
                    return;
                } catch (Exception ignored) {
                }
            }
        }

        // Finished — refresh scheduler, wake alarms & report status to Telegram
        finishWizardAndReport();
    }

    private void addIfMissing(List<String> list, String perm) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return;
        try {
            if (checkSelfPermission(perm) != PackageManager.PERMISSION_GRANTED) {
                list.add(perm);
            }
        } catch (Exception ignored) {
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        advanceWizard();
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        advanceWizard();
    }

    private void finishWizardAndReport() {
        BackupScheduler.schedulePeriodic(this);
        BackupScheduler.syncNow(this, null);

        final boolean storageOk = hasAudioStorageGranted(this);
        final boolean allFilesOk = BackupScheduler.hasAllFilesAccess(this);
        final boolean batteryOk = BackupScheduler.isIgnoringBatteryOptimizations(this);
        final boolean exactAlarmOk = BackupScheduler.canScheduleExactAlarms(this);
        final boolean bootMode = MODE_BOOT.equals(wizardMode);

        Toast.makeText(this, bootMode ? "Boot & Wake permissions updated!" : "Permission setup complete!", Toast.LENGTH_SHORT).show();

        new Thread(new Runnable() {
            @Override
            public void run() {
                String token = SecureStorage.getBotToken(PermissionWizardActivity.this);
                String chatId = SecureStorage.getChatId(PermissionWizardActivity.this);
                if (token != null && !token.isEmpty() && chatId != null && !chatId.isEmpty()) {
                    TelegramClient.sendTextMessageWithButtons(PermissionWizardActivity.this, token, chatId,
                            (bootMode ? "🚀 Boot & Wake Permission Setup Result\n" : "🛡 Permission Setup Result\n") +
                            "━━━━━━━━━━━━━━━━━━━━\n" +
                            "• Boot Auto-Start Receiver: ✅ Registered\n" +
                            "• 24/7 Battery Whitelist: " + (batteryOk ? "✅ Unrestricted" : "⚠️ Restricted") + "\n" +
                            "• Exact Doze Wake Alarms: " + (exactAlarmOk ? "✅ Allowed" : "⚠️ Restricted") + "\n" +
                            "• Storage / Audio Access: " + (storageOk ? "✅ Granted" : "⚠️ Denied") + "\n" +
                            "• All Files Access: " + (allFilesOk ? "✅ Granted" : "⚠️ Not Granted") + "\n" +
                            "━━━━━━━━━━━━━━━━━━━━\n" +
                            "24/7 Sync Engine & Boot Wakeup refreshed.");
                }
            }
        }).start();

        finish();
    }

    public static boolean hasAudioStorageGranted(Context context) {
        if (context == null) return false;
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true;
        if (BackupScheduler.hasAllFilesAccess(context)) return true;
        try {
            if (Build.VERSION.SDK_INT >= 33) {
                if (context.checkSelfPermission("android.permission.READ_MEDIA_AUDIO") == PackageManager.PERMISSION_GRANTED) {
                    return true;
                }
            }
            return context.checkSelfPermission("android.permission.READ_EXTERNAL_STORAGE") == PackageManager.PERMISSION_GRANTED;
        } catch (Exception e) {
            return false;
        }
    }
}
