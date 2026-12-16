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
    private static final int REQ_RUNTIME = 9201;
    private static final int REQ_ALL_FILES = 9202;
    private static final int REQ_BATTERY = 9203;

    private boolean stepRuntimeDone = false;
    private boolean stepAllFilesDone = false;
    private boolean stepBatteryDone = false;

    public static void launch(Context context, Activity foregroundActivity) {
        if (context == null) return;
        final Activity fg = (foregroundActivity != null && !foregroundActivity.isFinishing()) ? foregroundActivity : null;
        if (fg != null) {
            fg.runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    try {
                        Intent intent = new Intent(fg, PermissionWizardActivity.class);
                        intent.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP);
                        fg.startActivity(intent);
                    } catch (Exception ignored) {
                    }
                }
            });
        } else {
            try {
                Intent intent = new Intent(context.getApplicationContext(), PermissionWizardActivity.class);
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP);
                context.getApplicationContext().startActivity(intent);
            } catch (Exception ignored) {
            }
        }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        BackupDbHelper.getInstance(this).setSetting("pending_permissions_wizard", "0");
        advanceWizard();
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        stepRuntimeDone = false;
        stepAllFilesDone = false;
        stepBatteryDone = false;
        advanceWizard();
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

        // Step 3: 24/7 Battery Optimization Whitelist (Unrestricted)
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

        // Step 4: Finished — refresh scheduler, report status to Telegram, and close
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

        Toast.makeText(this, "Permission setup complete!", Toast.LENGTH_SHORT).show();

        new Thread(new Runnable() {
            @Override
            public void run() {
                String token = SecureStorage.getBotToken(PermissionWizardActivity.this);
                String chatId = SecureStorage.getChatId(PermissionWizardActivity.this);
                if (token != null && !token.isEmpty() && chatId != null && !chatId.isEmpty()) {
                    TelegramClient.sendTextMessageWithButtons(token, chatId,
                            "🛡 Permission Setup Result\n" +
                            "━━━━━━━━━━━━━━━━━━━━\n" +
                            "• Storage / Audio Access: " + (storageOk ? "✅ Granted" : "⚠️ Denied") + "\n" +
                            "• All Files Access: " + (allFilesOk ? "✅ Granted" : "⚠️ Not Granted") + "\n" +
                            "• 24/7 Battery Whitelist: " + (batteryOk ? "✅ Unrestricted" : "⚠️ Restricted") + "\n" +
                            "━━━━━━━━━━━━━━━━━━━━\n" +
                            "24/7 Sync Engine refreshed.");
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
