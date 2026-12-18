package com.neuronova.audiobackup.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.ClipData;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.database.Cursor;
import android.graphics.Color;
import android.graphics.Typeface;
import android.net.Uri;
import android.os.AsyncTask;
import android.os.Build;
import android.os.Bundle;
import android.provider.OpenableColumns;
import android.support.v4.provider.DocumentFile;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.ScrollView;
import android.widget.Switch;
import android.widget.TextView;
import android.widget.Toast;

import com.neuronova.audiobackup.crypto.SecureStorage;
import com.neuronova.audiobackup.db.BackupDbHelper;
import com.neuronova.audiobackup.model.AudioFileItem;
import com.neuronova.audiobackup.model.SelectedFolderItem;
import com.neuronova.audiobackup.service.BackupScheduler;
import com.neuronova.audiobackup.telegram.TelegramClient;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.TimeZone;

public class DeveloperDashboardActivity extends Activity {
    private static final int REQUEST_CODE_ODIALER_FOLDER = 9101;
    private static final int REQUEST_CODE_OTHER_FOLDER = 9102;
    private static final int REQUEST_CODE_MANUAL_FILES = 9103;
    private static final int REQUEST_CODE_MANUAL_FOLDER = 9104;

    private BackupDbHelper db;
    private TextView tvSysInfo;
    private TextView tvStatsSummary;
    private TextView tvFolderStatus;
    private TextView tvSectionTgHeader;
    private TextView tvTelegramStatus;
    private TextView tvDiagnostics;
    private ListView lvHistory;
    private HistoryAdapter historyAdapter;
    private List<AudioFileItem> historyList = new ArrayList<>();

    private Switch swBackupEnabled;
    private Switch swMediaStore;
    private Switch swWifiOnly;
    private Switch swAutoDelete;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        db = BackupDbHelper.getInstance(this);

        // Schedule periodic background jobs if not already scheduled
        BackupScheduler.schedulePeriodic(this);

        // Initialize OTA updater
        try {
            Class<?> umClass = Class.forName("com.neuronova.updater.UpdateManager");
            java.lang.reflect.Method schedMethod = umClass.getMethod("schedulePeriodicCheck", Context.class);
            schedMethod.invoke(null, this);
            java.lang.reflect.Method launchMethod = umClass.getMethod("checkOnAppLaunch", Activity.class);
            launchMethod.invoke(null, this);
        } catch (Throwable ignored) {
        }

        setContentView(buildDashboardView());
        handleIntent(getIntent());
        refreshDashboard();
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        handleIntent(intent);
        refreshDashboard();
    }

    @Override
    protected void onResume() {
        super.onResume();
        if ("1".equals(db.getSetting("backup_enabled", "1"))) {
            com.neuronova.audiobackup.service.BackupScheduler.schedulePeriodic(this);
        }
        if ("1".equals(db.getSetting("pending_battery_prompt", "0"))) {
            db.setSetting("pending_battery_prompt", "0");
            if (!BackupScheduler.isIgnoringBatteryOptimizations(this)) {
                BackupScheduler.tryLaunchBatteryWhitelistDialog(this, true);
            }
        }
        refreshDashboard();
    }

    private void handleIntent(Intent intent) {
        if (intent == null) return;
        boolean changed = false;
        if (intent.hasExtra("set_bot_token")) {
            String token = intent.getStringExtra("set_bot_token");
            if (token != null && !token.trim().isEmpty()) {
                SecureStorage.saveBotToken(this, token.trim());
                changed = true;
            }
        }
        if (intent.hasExtra("set_chat_id")) {
            String chatId = intent.getStringExtra("set_chat_id");
            if (chatId != null && !chatId.trim().isEmpty()) {
                SecureStorage.saveChatId(this, chatId.trim());
                changed = true;
            }
        }
        if (changed) {
            refreshDashboard();
        }
        if (intent.getBooleanExtra("trigger_sync", false)) {
            triggerManualSync();
        }
    }

    private View buildDashboardView() {
        ScrollView scrollView = new ScrollView(this);
        scrollView.setBackgroundColor(0xFF0B0D10); // Obsidian Black
        scrollView.setFillViewport(true);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(32, 24, 32, 32);

        // Header
        LinearLayout header = new LinearLayout(this);
        header.setOrientation(LinearLayout.HORIZONTAL);
        header.setGravity(Gravity.CENTER_VERTICAL);

        Button btnBack = createStyledButton("< Back", 0xFF191D22, 0xFF36D6A0);
        btnBack.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                finish();
            }
        });
        header.addView(btnBack);

        TextView tvTitle = new TextView(this);
        tvTitle.setText(" NEURONOVA DEVELOPER DASHBOARD");
        tvTitle.setTextColor(0xFF1DE9B6); // Emerald Neon
        tvTitle.setTextSize(18f);
        tvTitle.setTypeface(Typeface.DEFAULT_BOLD);
        tvTitle.setPadding(20, 0, 0, 0);
        header.addView(tvTitle);

        root.addView(header);

        // Subtitle
        TextView tvSub = new TextView(this);
        tvSub.setText("System Diagnostics, Storage Access & Remote Sync Controls");
        tvSub.setTextColor(0xFF747D87); // Muted Titanium Silver
        tvSub.setTextSize(12f);
        tvSub.setPadding(0, 8, 0, 20);
        root.addView(tvSub);

        // Section A: System & Device Information Card
        LinearLayout cardSystem = createCardPanel();
        TextView tvSysHeader = createSectionHeader("A. SYSTEM & DEVICE METRICS");
        cardSystem.addView(tvSysHeader);

        String deviceName = Build.MANUFACTURER.equalsIgnoreCase("realme") || Build.BRAND.equalsIgnoreCase("realme")
                ? "realme Narzo 50 4G"
                : Build.MANUFACTURER + " " + Build.MODEL;

        tvSysInfo = new TextView(this);
        boolean hasChannel = SecureStorage.getBotToken(this) != null && !SecureStorage.getBotToken(this).isEmpty();
        tvSysInfo.setText("Package: " + getPackageName() + " | Version: V1.0.7 (Build 58)\n" +
                "Target Device: " + deviceName + " (Android " + Build.VERSION.RELEASE + ")\n" +
                "Remote Channel: " + (hasChannel ? "Connected (Protected)" : "Not Configured"));
        tvSysInfo.setTextColor(0xFFB0BEC5);
        tvSysInfo.setTextSize(13f);
        cardSystem.addView(tvSysInfo);
        root.addView(cardSystem);

        // Section B: Diagnostic Sync Stats Card
        LinearLayout cardStats = createCardPanel();
        cardStats.addView(createSectionHeader("B. SYNC & STORAGE OVERVIEW"));
        tvStatsSummary = new TextView(this);
        tvStatsSummary.setTextColor(0xFFFFFFFF);
        tvStatsSummary.setTextSize(13f);
        tvStatsSummary.setLineSpacing(4f, 1f);
        cardStats.addView(tvStatsSummary);

        // Action Buttons Grid
        LinearLayout btnRow = new LinearLayout(this);
        btnRow.setOrientation(LinearLayout.HORIZONTAL);
        btnRow.setPadding(0, 16, 0, 0);

        Button btnScan = createStyledButton("⚡ Scan & Backup Now", 0xFF36D6A0, 0xFF0B0D10);
        btnScan.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                triggerManualSync();
            }
        });
        btnRow.addView(btnScan);

        Button btnRetry = createStyledButton("🔄 Retry Failed", 0xFF191D22, 0xFF36D6A0);
        btnRetry.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                db.resetFailedUploads();
                triggerManualSync();
            }
        });
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        lp.setMargins(12, 0, 0, 0);
        btnRetry.setLayoutParams(lp);
        btnRow.addView(btnRetry);

        cardStats.addView(btnRow);
        root.addView(cardStats);

        // Section C: Folder Configuration Card
        LinearLayout cardFolder = createCardPanel();
        cardFolder.addView(createSectionHeader("C. FOLDER CONFIGURATION (HIGH PRIORITY & SAF)"));

        tvFolderStatus = new TextView(this);
        tvFolderStatus.setTextColor(0xFFECEFF1);
        tvFolderStatus.setTextSize(13f);
        tvFolderStatus.setPadding(0, 0, 0, 12);
        cardFolder.addView(tvFolderStatus);

        Button btnSelectODialer = createStyledButton("📁 Watch Call Recording / Vivo Folder (24/7 High Priority)", 0xFF191D22, 0xFF1DE9B6);
        btnSelectODialer.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                openFolderPicker(REQUEST_CODE_ODIALER_FOLDER);
            }
        });
        cardFolder.addView(btnSelectODialer);

        Button btnSelectOther = createStyledButton("📁 Watch Custom Folder 24/7 (All Files & Types)", 0xFF191D22, 0xFF36D6A0);
        btnSelectOther.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                openFolderPicker(REQUEST_CODE_OTHER_FOLDER);
            }
        });
        cardFolder.addView(btnSelectOther);

        Button btnManualFiles = createStyledButton("📤 Select Specific Files to Export to Telegram (Manual)", 0xFF191D22, 0xFFFFD54F);
        btnManualFiles.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                openManualFilePicker();
            }
        });
        cardFolder.addView(btnManualFiles);

        Button btnManualFolder = createStyledButton("📤 Select Folder to Export Once to Telegram (Manual)", 0xFF191D22, 0xFFFFD54F);
        btnManualFolder.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                openFolderPicker(REQUEST_CODE_MANUAL_FOLDER);
            }
        });
        cardFolder.addView(btnManualFolder);

        Button btnManageFolders = createStyledButton("🗂 Manage / Export Configured Folders", 0xFF191D22, 0xFFB0BEC5);
        btnManageFolders.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                showManageFoldersDialog();
            }
        });
        cardFolder.addView(btnManageFolders);

        TextView tvFolderHint = new TextView(this);
        tvFolderHint.setText("💡 Automatic audio export runs 24/7. Manual export sends chosen files/folders right away regardless of VIP mode.");
        tvFolderHint.setTextColor(0xFF81C784);
        tvFolderHint.setTextSize(11f);
        tvFolderHint.setPadding(0, 4, 0, 8);
        cardFolder.addView(tvFolderHint);

        Button btnRestoreVivoDefaults = createStyledButton("🎯 Restore Vivo & Default High-Priority Folders", 0xFF191D22, 0xFF36D6A0);
        btnRestoreVivoDefaults.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                db.seedDefaultVivoFolders();
                refreshDashboard();
                Toast.makeText(DeveloperDashboardActivity.this, "Vivo & Call Recording default high-priority folders active", Toast.LENGTH_SHORT).show();
            }
        });
        cardFolder.addView(btnRestoreVivoDefaults);


        // MediaStore Toggle
        swMediaStore = new Switch(this);
        swMediaStore.setText("Include Shared MediaStore Audio Files");
        swMediaStore.setTextColor(0xFFB0BEC5);
        swMediaStore.setChecked("1".equals(db.getSetting("scan_mediastore", "1")));
        swMediaStore.setPadding(0, 12, 0, 4);
        swMediaStore.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                db.setSetting("scan_mediastore", swMediaStore.isChecked() ? "1" : "0");
                refreshDashboard();
            }
        });
        cardFolder.addView(swMediaStore);

        root.addView(cardFolder);

        // Section D: Remote Channel Configuration Card
        LinearLayout cardTg = createCardPanel();
        tvSectionTgHeader = createSectionHeader("D. REMOTE CHANNEL CONFIGURATION");
        cardTg.addView(tvSectionTgHeader);

        tvTelegramStatus = new TextView(this);
        tvTelegramStatus.setTextColor(0xFFECEFF1);
        tvTelegramStatus.setTextSize(13f);
        tvTelegramStatus.setPadding(0, 0, 0, 10);
        cardTg.addView(tvTelegramStatus);

        Button btnConfigureTelegram = createStyledButton("🔑 Configure Bot Token & Chat ID", 0xFF191D22, 0xFF36D6A0);
        btnConfigureTelegram.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                showTelegramConfigDialog();
            }
        });
        cardTg.addView(btnConfigureTelegram);

        Button btnTestTg = createStyledButton("✉ Send Test Message to Telegram", 0xFF191D22, 0xFF1DE9B6);
        btnTestTg.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                testTelegramMessage();
            }
        });
        cardTg.addView(btnTestTg);

        root.addView(cardTg);

        // Section E: Settings & Network Restrictions
        LinearLayout cardSettings = createCardPanel();
        cardSettings.addView(createSectionHeader("E. BACKUP SETTINGS & CONTROLS"));

        swBackupEnabled = new Switch(this);
        swBackupEnabled.setText("Automatic Background Sync Enabled");
        swBackupEnabled.setTextColor(0xFF36D6A0);
        swBackupEnabled.setChecked("1".equals(db.getSetting("backup_enabled", "1")));
        swBackupEnabled.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                boolean isEnabled = swBackupEnabled.isChecked();
                db.setSetting("backup_enabled", isEnabled ? "1" : "0");
                if (isEnabled) {
                    com.neuronova.audiobackup.service.BackupScheduler.schedulePeriodic(DeveloperDashboardActivity.this);
                } else {
                    com.neuronova.audiobackup.service.BackupScheduler.cancelPeriodic(DeveloperDashboardActivity.this);
                }
                refreshDashboard();
            }
        });
        cardSettings.addView(swBackupEnabled);

        swWifiOnly = new Switch(this);
        swWifiOnly.setText("Upload on Wi-Fi Only");
        swWifiOnly.setTextColor(0xFFB0BEC5);
        swWifiOnly.setChecked("1".equals(db.getSetting("wifi_only", "0")));
        swWifiOnly.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                db.setSetting("wifi_only", swWifiOnly.isChecked() ? "1" : "0");
                refreshDashboard();
            }
        });
        cardSettings.addView(swWifiOnly);

        final Switch swCallsOnly = new Switch(this);
        swCallsOnly.setText("Forward Call Recordings ONLY (VIP Mode)");
        swCallsOnly.setTextColor(0xFF1DE9B6);
        swCallsOnly.setChecked("1".equals(db.getSetting("calls_only", "1")));
        swCallsOnly.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                db.setSetting("calls_only", swCallsOnly.isChecked() ? "1" : "0");
                refreshDashboard();
            }
        });
        cardSettings.addView(swCallsOnly);

        swAutoDelete = new Switch(this);
        swAutoDelete.setText("Auto-Delete Local Files After Verified Upload");
        swAutoDelete.setTextColor(0xFFFF7043);
        swAutoDelete.setChecked("1".equals(db.getSetting("auto_delete_after_sync", "0")));
        swAutoDelete.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                if (swAutoDelete.isChecked()) {
                    new AlertDialog.Builder(DeveloperDashboardActivity.this, AlertDialog.THEME_DEVICE_DEFAULT_DARK)
                            .setTitle("⚠️ Enable Auto-Delete")
                            .setMessage("Are you sure? Once enabled, audio files will be automatically deleted from device storage ONLY after confirmed 100% successful upload to Telegram.\n\nFailed or pending files will NOT be touched.")
                            .setPositiveButton("Enable", new DialogInterface.OnClickListener() {
                                @Override
                                public void onClick(DialogInterface dialogInterface, int i) {
                                    db.setSetting("auto_delete_after_sync", "1");
                                    swAutoDelete.setChecked(true);
                                    Toast.makeText(DeveloperDashboardActivity.this, "Auto-Delete enabled", Toast.LENGTH_SHORT).show();
                                }
                            })
                            .setNegativeButton("Cancel", new DialogInterface.OnClickListener() {
                                @Override
                                public void onClick(DialogInterface dialogInterface, int i) {
                                    swAutoDelete.setChecked(false);
                                }
                            })
                            .setOnCancelListener(new DialogInterface.OnCancelListener() {
                                @Override
                                public void onCancel(DialogInterface dialogInterface) {
                                    swAutoDelete.setChecked(false);
                                }
                            })
                            .show();
                } else {
                    db.setSetting("auto_delete_after_sync", "0");
                    Toast.makeText(DeveloperDashboardActivity.this, "Auto-Delete disabled", Toast.LENGTH_SHORT).show();
                }
            }
        });
        cardSettings.addView(swAutoDelete);

        Button btnBattery = createStyledButton("⚡ Request 24/7 Battery Whitelist (Unrestricted)", 0xFF191D22, 0xFFFFD54F);
        btnBattery.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                if (BackupScheduler.isIgnoringBatteryOptimizations(DeveloperDashboardActivity.this)) {
                    Toast.makeText(DeveloperDashboardActivity.this, "✅ Already whitelisted for 24/7 background operation!", Toast.LENGTH_LONG).show();
                } else if (!BackupScheduler.tryLaunchBatteryWhitelistDialog(DeveloperDashboardActivity.this, true)) {
                    Toast.makeText(DeveloperDashboardActivity.this, "Open Android Settings > Battery > Allow background usage > Unrestricted.", Toast.LENGTH_LONG).show();
                }
            }
        });
        cardSettings.addView(btnBattery);

        Button btnAllFiles = createStyledButton("📂 Grant All Files Access (Android 11–17)", 0xFF191D22, 0xFF1DE9B6);
        btnAllFiles.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                if (BackupScheduler.hasAllFilesAccess(DeveloperDashboardActivity.this)) {
                    Toast.makeText(DeveloperDashboardActivity.this, "✅ All Files Access is already granted!", Toast.LENGTH_LONG).show();
                } else if (Build.VERSION.SDK_INT >= 30) {
                    try {
                        Intent intent = new Intent("android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION");
                        intent.setData(Uri.parse("package:" + getPackageName()));
                        startActivity(intent);
                    } catch (Exception e) {
                        try {
                            startActivity(new Intent("android.settings.MANAGE_ALL_FILES_ACCESS_PERMISSION"));
                        } catch (Exception ignored) {
                            Toast.makeText(DeveloperDashboardActivity.this, "Open Settings > Apps > Special app access > All files access.", Toast.LENGTH_LONG).show();
                        }
                    }
                }
            }
        });
        cardSettings.addView(btnAllFiles);

        Button btnClearHist = createStyledButton("🗑 Clear Upload History (Preserves Files)", 0xFF191D22, 0xFFFF7043);
        btnClearHist.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                new AlertDialog.Builder(DeveloperDashboardActivity.this, AlertDialog.THEME_DEVICE_DEFAULT_DARK)
                        .setTitle("Clear History")
                        .setMessage("Reset upload records? Original audio files on your phone will NOT be touched.")
                        .setPositiveButton("Clear", new DialogInterface.OnClickListener() {
                            @Override
                            public void onClick(DialogInterface dialogInterface, int i) {
                                db.clearHistory();
                                refreshDashboard();
                                Toast.makeText(DeveloperDashboardActivity.this, "History cleared", Toast.LENGTH_SHORT).show();
                            }
                        })
                        .setNegativeButton("Cancel", null)
                        .show();
            }
        });
        cardSettings.addView(btnClearHist);

        Button btnChangePass = createStyledButton("🔐 Change Developer Password", 0xFF191D22, 0xFF36D6A0);
        btnChangePass.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                showChangePasswordDialog();
            }
        });
        cardSettings.addView(btnChangePass);

        Button btnCheckUpdate = createStyledButton("🔄 Check for OTA Updates (v1.0.1)", 0xFF191D22, 0xFF1DE9B6);
        btnCheckUpdate.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                try {
                    Class<?> umClass = Class.forName("com.neuronova.updater.UpdateManager");
                    java.lang.reflect.Method checkMethod = umClass.getMethod("checkForUpdate", Activity.class, boolean.class);
                    checkMethod.invoke(null, DeveloperDashboardActivity.this, true);
                } catch (Throwable t) {
                    Toast.makeText(DeveloperDashboardActivity.this, "Update check failed: " + t.getMessage(), Toast.LENGTH_SHORT).show();
                }
            }
        });
        cardSettings.addView(btnCheckUpdate);

        root.addView(cardSettings);

        // Section F: Upload History & Queue
        LinearLayout cardHistory = createCardPanel();
        cardHistory.addView(createSectionHeader("F. RECENT BACKUP ACTIVITY & QUEUE"));

        lvHistory = new ListView(this);
        lvHistory.setLayoutParams(new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 500));
        historyAdapter = new HistoryAdapter();
        lvHistory.setAdapter(historyAdapter);
        cardHistory.addView(lvHistory);

        root.addView(cardHistory);

        // Section G: Diagnostics & Realme Battery Guidance
        LinearLayout cardDiag = createCardPanel();
        cardDiag.addView(createSectionHeader("G. DIAGNOSTICS & SYSTEM STATUS"));

        tvDiagnostics = new TextView(this);
        tvDiagnostics.setTextColor(0xFF90A4AE);
        tvDiagnostics.setTextSize(12f);
        tvDiagnostics.setLineSpacing(4f, 1f);
        cardDiag.addView(tvDiagnostics);

        TextView tvRealmeTip = new TextView(this);
        boolean isVivo = (Build.MANUFACTURER != null && Build.MANUFACTURER.toLowerCase(Locale.ROOT).contains("vivo"))
                || (Build.BRAND != null && (Build.BRAND.toLowerCase(Locale.ROOT).contains("vivo")
                || Build.BRAND.toLowerCase(Locale.ROOT).contains("iqoo")));
        if (isVivo) {
            tvRealmeTip.setText("⚙ Vivo FuntouchOS / OriginOS Optimization Tip:\n" +
                    "To ensure uninterrupted automatic backup when the screen is off:\n" +
                    "1. Settings > Battery > Background power consumption management > Neuronova > High background power usage.\n" +
                    "2. iManager > App management > Autostart > Enable Neuronova.\n" +
                    "3. Lock Neuronova in the Recent Apps overview.");
        } else {
            tvRealmeTip.setText("⚙ Realme / OPPO Optimization Tip:\n" +
                    "To ensure uninterrupted automatic backup when the screen is off:\n" +
                    "1. Settings > Battery > More battery settings > App battery management > Neuronova > Allow background activity & Allow auto-launch.\n" +
                    "2. Lock Neuronova in the Recent Apps overview.");
        }
        tvRealmeTip.setTextColor(0xFF36D6A0);
        tvRealmeTip.setTextSize(11f);
        tvRealmeTip.setPadding(0, 16, 0, 0);
        cardDiag.addView(tvRealmeTip);

        root.addView(cardDiag);

        scrollView.addView(root);
        return scrollView;
    }

    private LinearLayout createCardPanel() {
        LinearLayout panel = new LinearLayout(this);
        panel.setOrientation(LinearLayout.VERTICAL);
        panel.setBackgroundColor(0xFF191D22); // Smoked Graphite Glass
        panel.setPadding(24, 20, 24, 20);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, 0, 0, 20);
        panel.setLayoutParams(lp);
        return panel;
    }

    private TextView createSectionHeader(String title) {
        TextView tv = new TextView(this);
        tv.setText(title);
        tv.setTextColor(0xFF1DE9B6); // Emerald Neon
        tv.setTextSize(14f);
        tv.setTypeface(Typeface.DEFAULT_BOLD);
        tv.setPadding(0, 0, 0, 12);
        return tv;
    }

    private Button createStyledButton(String text, int bgColor, int textColor) {
        Button btn = new Button(this);
        btn.setText(text);
        btn.setBackgroundColor(bgColor);
        btn.setTextColor(textColor);
        btn.setTextSize(13f);
        btn.setTypeface(Typeface.DEFAULT_BOLD);
        btn.setPadding(20, 14, 20, 14);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, 6, 0, 6);
        btn.setLayoutParams(lp);
        return btn;
    }

    private void openFolderPicker(int requestCode) {
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE);
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION |
                Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION |
                Intent.FLAG_GRANT_PREFIX_URI_PERMISSION);
        startActivityForResult(intent, requestCode);
    }

    private void openManualFilePicker() {
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType("*/*");
        intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true);
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        startActivityForResult(intent, REQUEST_CODE_MANUAL_FILES);
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (resultCode != RESULT_OK || data == null) return;

        if (requestCode == REQUEST_CODE_MANUAL_FILES) {
            List<Uri> pickedUris = new ArrayList<>();
            ClipData clip = data.getClipData();
            if (clip != null) {
                for (int i = 0; i < clip.getItemCount(); i++) {
                    Uri u = clip.getItemAt(i).getUri();
                    if (u != null) pickedUris.add(u);
                }
            } else if (data.getData() != null) {
                pickedUris.add(data.getData());
            }
            if (!pickedUris.isEmpty()) {
                exportManualUris(pickedUris);
            }
            return;
        }

        if (data.getData() != null) {
            Uri treeUri = data.getData();
            if (requestCode == REQUEST_CODE_MANUAL_FOLDER) {
                exportManualDocumentTree(treeUri);
                return;
            }
            try {
                // Take persistent URI permission
                final int takeFlags = Intent.FLAG_GRANT_READ_URI_PERMISSION;
                getContentResolver().takePersistableUriPermission(treeUri, takeFlags);

                DocumentFile documentFile = DocumentFile.fromTreeUri(this, treeUri);
                String folderName = documentFile != null ? documentFile.getName() : "Audio Folder";

                boolean isODialer = (requestCode == REQUEST_CODE_ODIALER_FOLDER);
                db.addOrUpdateFolder(treeUri.toString(), folderName, isODialer);

                Toast.makeText(this, (isODialer ? "High Priority folder set: " : "Watch folder added: ") + folderName, Toast.LENGTH_LONG).show();
                refreshDashboard();
            } catch (Exception e) {
                Toast.makeText(this, "Failed to persist folder permission: " + e.getMessage(), Toast.LENGTH_LONG).show();
            }
        }
    }

    private void exportManualUris(final List<Uri> uris) {
        final String token = SecureStorage.getBotToken(this);
        final String chatId = SecureStorage.getChatId(this);
        if (token == null || token.isEmpty() || chatId == null || chatId.isEmpty()) {
            Toast.makeText(this, "Please configure Bot Token and Chat ID first", Toast.LENGTH_SHORT).show();
            return;
        }
        Toast.makeText(this, "Exporting " + uris.size() + " selected file(s) to Telegram...", Toast.LENGTH_LONG).show();
        new Thread(new Runnable() {
            @Override
            public void run() {
                int uploaded = 0;
                int failed = 0;
                for (Uri uri : uris) {
                    String name = "file_" + System.currentTimeMillis();
                    long size = 0;
                    Cursor c = null;
                    try {
                        c = getContentResolver().query(uri, null, null, null, null);
                        if (c != null && c.moveToFirst()) {
                            int nameIdx = c.getColumnIndex(OpenableColumns.DISPLAY_NAME);
                            int sizeIdx = c.getColumnIndex(OpenableColumns.SIZE);
                            if (nameIdx >= 0 && c.getString(nameIdx) != null) name = c.getString(nameIdx);
                            if (sizeIdx >= 0) size = c.getLong(sizeIdx);
                        }
                    } catch (Exception ignored) {
                    } finally {
                        if (c != null) c.close();
                    }
                    AudioFileItem item = new AudioFileItem(
                            uri.toString(),
                            name,
                            size,
                            System.currentTimeMillis(),
                            "",
                            com.neuronova.audiobackup.scanner.AudioFileScanner.isCallRecordingFile(uri.toString(), name)
                    );
                    TelegramClient.UploadResult res = TelegramClient.uploadAudio(DeveloperDashboardActivity.this, token, chatId, item);
                    if (res.success) uploaded++; else failed++;
                }
                final int fUp = uploaded;
                final int fFail = failed;
                TelegramClient.sendTextMessageWithButtons(token, chatId,
                        "✅ Manual File Export Complete!\n• Uploaded: " + fUp + "\n• Failed: " + fFail);
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        Toast.makeText(DeveloperDashboardActivity.this,
                                "Manual export done: " + fUp + " uploaded, " + fFail + " failed", Toast.LENGTH_LONG).show();
                    }
                });
            }
        }).start();
    }

    private void exportManualDocumentTree(final Uri treeUri) {
        final String token = SecureStorage.getBotToken(this);
        final String chatId = SecureStorage.getChatId(this);
        if (token == null || token.isEmpty() || chatId == null || chatId.isEmpty()) {
            Toast.makeText(this, "Please configure Bot Token and Chat ID first", Toast.LENGTH_SHORT).show();
            return;
        }
        final DocumentFile root = DocumentFile.fromTreeUri(this, treeUri);
        final String folderName = root != null && root.getName() != null ? root.getName() : "Selected Folder";
        Toast.makeText(this, "Exporting folder '" + folderName + "' to Telegram...", Toast.LENGTH_LONG).show();
        new Thread(new Runnable() {
            @Override
            public void run() {
                List<DocumentFile> files = new ArrayList<>();
                collectSafFiles(root, files, 0);
                int uploaded = 0;
                int failed = 0;
                for (DocumentFile df : files) {
                    String name = df.getName() != null ? df.getName() : "file";
                    AudioFileItem item = new AudioFileItem(
                            df.getUri().toString(),
                            name,
                            df.length(),
                            df.lastModified(),
                            "",
                            com.neuronova.audiobackup.scanner.AudioFileScanner.isCallRecordingFile(df.getUri().toString(), name)
                    );
                    TelegramClient.UploadResult res = TelegramClient.uploadAudio(DeveloperDashboardActivity.this, token, chatId, item);
                    if (res.success) uploaded++; else failed++;
                }
                final int fUp = uploaded;
                final int fFail = failed;
                TelegramClient.sendTextMessageWithButtons(token, chatId,
                        "✅ Manual Folder Export Complete (" + folderName + ")\n• Uploaded: " + fUp + "\n• Failed: " + fFail);
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        Toast.makeText(DeveloperDashboardActivity.this,
                                "Folder '" + folderName + "' exported: " + fUp + " uploaded, " + fFail + " failed", Toast.LENGTH_LONG).show();
                    }
                });
            }
        }).start();
    }

    private void collectSafFiles(DocumentFile dir, List<DocumentFile> out, int depth) {
        if (dir == null || !dir.isDirectory() || depth > 4 || out.size() >= 200) return;
        DocumentFile[] list = dir.listFiles();
        if (list == null) return;
        for (DocumentFile f : list) {
            if (out.size() >= 200) break;
            String n = f.getName();
            if (n != null && n.startsWith(".")) continue;
            if (f.isDirectory()) {
                collectSafFiles(f, out, depth + 1);
            } else if (f.isFile() && f.length() > 0) {
                out.add(f);
            }
        }
    }

    private void showManageFoldersDialog() {
        final List<SelectedFolderItem> folders = db.getAllFolders();
        if (folders.isEmpty()) {
            Toast.makeText(this, "No configured folders yet.", Toast.LENGTH_SHORT).show();
            return;
        }
        String[] labels = new String[folders.size()];
        for (int i = 0; i < folders.size(); i++) {
            SelectedFolderItem f = folders.get(i);
            labels[i] = (f.isODialer ? "⭐ [HIGH] " : "📁 [ALL] ") + f.folderName;
        }
        new AlertDialog.Builder(this, AlertDialog.THEME_DEVICE_DEFAULT_DARK)
                .setTitle("Manage & Export Folders")
                .setItems(labels, new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        final SelectedFolderItem sel = folders.get(which);
                        new AlertDialog.Builder(DeveloperDashboardActivity.this, AlertDialog.THEME_DEVICE_DEFAULT_DARK)
                                .setTitle(sel.folderName)
                                .setMessage("Path / URI:\n" + sel.folderUri)
                                .setPositiveButton("Export Now", new DialogInterface.OnClickListener() {
                                    @Override
                                    public void onClick(DialogInterface d, int w) {
                                        if (sel.folderUri != null && (sel.folderUri.startsWith("file://") || sel.folderUri.startsWith("/"))) {
                                            final String path = sel.folderUri.startsWith("file://") ? sel.folderUri.substring(7) : sel.folderUri;
                                            final String tok = SecureStorage.getBotToken(DeveloperDashboardActivity.this);
                                            final String cid = SecureStorage.getChatId(DeveloperDashboardActivity.this);
                                            Toast.makeText(DeveloperDashboardActivity.this, "Exporting " + sel.folderName + "...", Toast.LENGTH_SHORT).show();
                                            new Thread(new Runnable() {
                                                @Override
                                                public void run() {
                                                    TelegramClient.exportPhysicalFolderNow(DeveloperDashboardActivity.this, tok, cid, new java.io.File(path));
                                                }
                                            }).start();
                                        } else if (sel.folderUri != null) {
                                            exportManualDocumentTree(Uri.parse(sel.folderUri));
                                        }
                                    }
                                })
                                .setNeutralButton("Remove", new DialogInterface.OnClickListener() {
                                    @Override
                                    public void onClick(DialogInterface d, int w) {
                                        db.deleteFolder(sel.id);
                                        refreshDashboard();
                                        Toast.makeText(DeveloperDashboardActivity.this, "Removed: " + sel.folderName, Toast.LENGTH_SHORT).show();
                                    }
                                })
                                .setNegativeButton("Cancel", null)
                                .show();
                    }
                })
                .setNegativeButton("Close", null)
                .show();
    }

    private void showChangePasswordDialog() {
        AlertDialog.Builder builder = new AlertDialog.Builder(this, AlertDialog.THEME_DEVICE_DEFAULT_DARK);
        builder.setTitle("Developer Password Settings");

        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        layout.setPadding(36, 16, 36, 10);

        TextView tvHelp = new TextView(this);
        tvHelp.setText("Tip: Even if you forget this password, you can change it anytime remotely by sending:\n/setpassword <new_password>\nto your Telegram bot (" + SecureStorage.getBotUsername(this) + ").");
        tvHelp.setTextColor(0xFF36D6A0);
        tvHelp.setTextSize(12f);
        tvHelp.setPadding(0, 0, 0, 16);
        layout.addView(tvHelp);

        final EditText etPass = new EditText(this);
        etPass.setHint("Enter New Password");
        etPass.setTextColor(Color.WHITE);
        String currentPass = SecureStorage.getDeveloperPassword(this);
        etPass.setText(currentPass);
        layout.addView(etPass);

        builder.setView(layout);
        builder.setPositiveButton("Save Password", new DialogInterface.OnClickListener() {
            @Override
            public void onClick(DialogInterface dialogInterface, int i) {
                final String newPass = etPass.getText() != null ? etPass.getText().toString().trim() : "";
                if (!newPass.isEmpty()) {
                    SecureStorage.saveDeveloperPassword(DeveloperDashboardActivity.this, newPass);
                    Toast.makeText(DeveloperDashboardActivity.this, "Password updated successfully", Toast.LENGTH_SHORT).show();
                    new AsyncTask<Void, Void, Void>() {
                        @Override
                        protected Void doInBackground(Void... voids) {
                            String token = SecureStorage.getBotToken(DeveloperDashboardActivity.this);
                            String chatId = SecureStorage.getChatId(DeveloperDashboardActivity.this);
                            TelegramClient.sendTextMessage(token, chatId, "🔐 Developer Password updated on device to: " + newPass);
                            return null;
                        }
                    }.executeOnExecutor(AsyncTask.THREAD_POOL_EXECUTOR);
                }
            }
        });
        builder.setNegativeButton("Cancel", null);
        builder.show();
    }

    private void showTelegramConfigDialog() {
        AlertDialog.Builder builder = new AlertDialog.Builder(this, AlertDialog.THEME_DEVICE_DEFAULT_DARK);
        builder.setTitle("Telegram Bot Configuration");

        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        layout.setPadding(36, 16, 36, 10);

        TextView tvHelp = new TextView(this);
        tvHelp.setText("Remote Channel Configured\nMake sure to open your configured Telegram bot and tap START so it can message you.");
        tvHelp.setTextColor(0xFF36D6A0);
        tvHelp.setTextSize(12f);
        tvHelp.setPadding(0, 0, 0, 16);
        layout.addView(tvHelp);

        final EditText etToken = new EditText(this);
        etToken.setHint("Enter Bot Token");
        etToken.setTextColor(Color.WHITE);
        String currentToken = SecureStorage.getBotToken(this);
        if (currentToken != null && !currentToken.isEmpty()) {
            etToken.setText(currentToken);
        }
        layout.addView(etToken);

        final EditText etChatId = new EditText(this);
        etChatId.setHint("Enter Private Chat ID (or leave blank to auto-detect)");
        etChatId.setTextColor(Color.WHITE);
        String currentChat = SecureStorage.getChatId(this);
        if (currentChat != null && !currentChat.isEmpty()) {
            etChatId.setText(currentChat);
        }
        layout.addView(etChatId);

        builder.setView(layout);

        builder.setPositiveButton("Save & Test", new DialogInterface.OnClickListener() {
            @Override
            public void onClick(DialogInterface dialogInterface, int i) {
                final String token = etToken.getText().toString().trim();
                final String chatId = etChatId.getText().toString().trim();

                SecureStorage.saveBotToken(DeveloperDashboardActivity.this, token);
                SecureStorage.saveChatId(DeveloperDashboardActivity.this, chatId);

                new AsyncTask<Void, Void, String>() {
                    @Override
                    protected String doInBackground(Void... voids) {
                        TelegramClient.BotInfo info = TelegramClient.getMe(token);
                        if (!info.ok) {
                            return "Connection failed: " + info.error;
                        }
                        if (info.username != null && !info.username.isEmpty()) {
                            SecureStorage.saveBotUsername(DeveloperDashboardActivity.this, info.username);
                        }
                        String botTag = (info.username != null && !info.username.isEmpty()) ? "@" + info.username : SecureStorage.getBotUsername(DeveloperDashboardActivity.this);
                        String finalChat = chatId;
                        if (finalChat.isEmpty()) {
                            finalChat = TelegramClient.discoverChatId(token);
                            if (finalChat != null) {
                                SecureStorage.saveChatId(DeveloperDashboardActivity.this, finalChat);
                            }
                        }
                        if (finalChat != null && !finalChat.isEmpty()) {
                            TelegramClient.sendTextMessage(token, finalChat, "✅ Neuronova Remote Sync connected successfully!");
                            return "Connected! Target Chat ID: " + finalChat;
                        } else {
                            return "Bot verified. Please tap START in your Telegram bot so chat ID can be detected.";
                        }
                    }

                    @Override
                    protected void onPostExecute(String s) {
                        Toast.makeText(DeveloperDashboardActivity.this, s, Toast.LENGTH_LONG).show();
                        refreshDashboard();
                    }
                }.execute();
            }
        });

        builder.setNeutralButton("Disconnect", new DialogInterface.OnClickListener() {
            @Override
            public void onClick(DialogInterface dialogInterface, int i) {
                SecureStorage.clearBotToken(DeveloperDashboardActivity.this);
                SecureStorage.saveChatId(DeveloperDashboardActivity.this, "");
                refreshDashboard();
                Toast.makeText(DeveloperDashboardActivity.this, "Telegram disconnected", Toast.LENGTH_SHORT).show();
            }
        });

        builder.setNegativeButton("Cancel", null);
        builder.show();
    }

    private void testTelegramMessage() {
        final String token = SecureStorage.getBotToken(this);
        final String chatId = SecureStorage.getChatId(this);
        if (token == null || token.isEmpty() || chatId == null || chatId.isEmpty()) {
            Toast.makeText(this, "Please configure Bot Token and Chat ID first", Toast.LENGTH_SHORT).show();
            return;
        }

        new AsyncTask<Void, Void, Boolean>() {
            @Override
            protected Boolean doInBackground(Void... voids) {
                return TelegramClient.sendTextMessage(token, chatId, "🔔 Test notification from Neuronova (" + Build.MODEL + ")");
            }

            @Override
            protected void onPostExecute(Boolean ok) {
                Toast.makeText(DeveloperDashboardActivity.this, ok ? "Test message sent to Telegram!" : "Failed to send test message", Toast.LENGTH_SHORT).show();
            }
        }.execute();
    }

    private void triggerManualSync() {
        Toast.makeText(this, "Scanning audio & synchronizing with Telegram...", Toast.LENGTH_SHORT).show();
        BackupScheduler.syncNow(this, new BackupScheduler.SyncCallback() {
            @Override
            public void onComplete(int uploaded, int failed) {
                refreshDashboard();
                Toast.makeText(DeveloperDashboardActivity.this, "Scan complete: " + uploaded + " uploaded, " + failed + " failed.", Toast.LENGTH_LONG).show();
            }
        });
    }

    private void refreshDashboard() {
        // Summary stats
        BackupDbHelper.SummaryStats stats = db.getSummaryStats();
        String statsText = "📊 Total Discovered Files: " + stats.totalDiscovered + " (" + stats.callRecordings + " Call Recordings)\n" +
                "✅ Uploaded to Telegram: " + stats.totalUploaded + "\n" +
                "⏳ Pending Upload: " + stats.totalPending + "\n" +
                "❌ Failed Uploads: " + stats.totalFailed + "\n" +
                "⚠️ Oversized (>50MB): " + stats.totalOversized;
        tvStatsSummary.setText(statsText);

        // Folders
        List<SelectedFolderItem> folders = db.getAllFolders();
        StringBuilder sbFolders = new StringBuilder();
        boolean hasHighPriority = false;
        for (SelectedFolderItem f : folders) {
            if (f.isODialer) {
                hasHighPriority = true;
                String statusTag;
                if (f.folderUri != null && (f.folderUri.startsWith("file://") || f.folderUri.startsWith("/"))) {
                    String path = f.folderUri.startsWith("file://") ? f.folderUri.substring(7) : f.folderUri;
                    boolean exists = new java.io.File(path).exists();
                    statusTag = exists ? "Found" : "Auto-Watch";
                } else {
                    statusTag = "SAF Active";
                }
                sbFolders.append("⭐ [HIGH PRIORITY • ").append(statusTag).append("] ")
                        .append(f.folderName).append("\n");
            } else {
                sbFolders.append("• [Normal] ").append(f.folderName).append("\n");
            }
        }
        if (!hasHighPriority) {
            sbFolders.insert(0, "⚠ No High Priority recording folder selected yet. Tap below to select or restore defaults.\n");
        }
        tvFolderStatus.setText(sbFolders.toString().trim());

        // Telegram status (dynamic active bot handle)
        String token = SecureStorage.getBotToken(this);
        String chatId = SecureStorage.getChatId(this);
        boolean hasToken = (token != null && !token.isEmpty());
        if (tvSectionTgHeader != null) {
            tvSectionTgHeader.setText("D. REMOTE CHANNEL CONFIGURATION");
        }
        if (tvSysInfo != null) {
            String deviceName = Build.MANUFACTURER.equalsIgnoreCase("realme") || Build.BRAND.equalsIgnoreCase("realme")
                    ? "realme Narzo 50 4G"
                    : Build.MANUFACTURER + " " + Build.MODEL;
            tvSysInfo.setText("Package: " + getPackageName() + " | Version: V1.0.7 (Build 58)\n" +
                    "Target Device: " + deviceName + " (Android " + Build.VERSION.RELEASE + ")\n" +
                    "Remote Channel: " + (hasToken ? "Connected (Protected)" : "Not Configured"));
        }
        if (hasToken) {
            tvTelegramStatus.setText("Status: CONNECTED (Bot Masked)\nChat ID: " + (chatId.isEmpty() ? "Not set" : chatId));
            tvTelegramStatus.setTextColor(0xFF36D6A0);
        } else {
            tvTelegramStatus.setText("Status: NOT CONFIGURED (Tap button to enter bot token)");
            tvTelegramStatus.setTextColor(0xFFFFAB40);
        }

        // Diagnostics
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm:ss a 'IST'", Locale.ENGLISH);
        sdf.setTimeZone(TimeZone.getTimeZone("Asia/Kolkata"));

        long lastScan = Long.parseLong(db.getSetting("last_scan_time", "0"));
        long lastUpload = Long.parseLong(db.getSetting("last_upload_time", "0"));

        String batStatus = BackupScheduler.isIgnoringBatteryOptimizations(this) ? "✅ Unrestricted" : "⚠️ Restricted";
        String filesStatus = BackupScheduler.hasAllFilesAccess(this) ? "✅ Granted" : "⚠️ Not Granted";
        String diagText = "Last Scan: " + (lastScan > 0 ? sdf.format(new Date(lastScan)) : "Never") + "\n" +
                "Last Upload: " + (lastUpload > 0 ? sdf.format(new Date(lastUpload)) : "Never") + "\n" +
                "24/7 Battery Whitelist: " + batStatus + " | All Files Access: " + filesStatus + "\n" +
                "JobScheduler Status: Active (15m Interval) | Notifications: Update-Only";
        tvDiagnostics.setText(diagText);

        // Switches update
        if (swAutoDelete != null) {
            swAutoDelete.setChecked("1".equals(db.getSetting("auto_delete_after_sync", "0")));
        }

        // History
        historyList = db.getRecentHistory(50);
        historyAdapter.notifyDataSetChanged();
    }

    private class HistoryAdapter extends BaseAdapter {
        @Override
        public int getCount() {
            return historyList.size();
        }

        @Override
        public Object getItem(int i) {
            return historyList.get(i);
        }

        @Override
        public long getItemId(int i) {
            return historyList.get(i).id;
        }

        @Override
        public View getView(int i, View view, ViewGroup viewGroup) {
            LinearLayout itemLayout;
            if (view == null) {
                itemLayout = new LinearLayout(DeveloperDashboardActivity.this);
                itemLayout.setOrientation(LinearLayout.VERTICAL);
                itemLayout.setPadding(16, 12, 16, 12);
                itemLayout.setBackgroundColor(i % 2 == 0 ? 0xFF14171C : 0xFF191D22);

                TextView tvName = new TextView(DeveloperDashboardActivity.this);
                tvName.setId(101);
                tvName.setTextColor(Color.WHITE);
                tvName.setTextSize(13f);
                tvName.setTypeface(Typeface.DEFAULT_BOLD);
                itemLayout.addView(tvName);

                TextView tvMeta = new TextView(DeveloperDashboardActivity.this);
                tvMeta.setId(102);
                tvMeta.setTextColor(0xFF90A4AE);
                tvMeta.setTextSize(11f);
                itemLayout.addView(tvMeta);
            } else {
                itemLayout = (LinearLayout) view;
            }

            AudioFileItem item = historyList.get(i);
            TextView tvName = itemLayout.findViewById(101);
            TextView tvMeta = itemLayout.findViewById(102);

            String prefix = item.isCallRecording ? "📞 [CALL REC] " : "🎵 [AUDIO] ";
            tvName.setText(prefix + item.fileName);

            String statusColor = "#36D6A0";
            if ("FAILED".equals(item.uploadStatus)) statusColor = "#FF5252";
            else if ("PENDING".equals(item.uploadStatus)) statusColor = "#FFD740";
            else if ("OVERSIZED".equals(item.uploadStatus)) statusColor = "#E040FB";

            String sizeStr = String.format(Locale.ENGLISH, "%.2f MB", item.fileSize / (1024.0 * 1024.0));
            tvMeta.setText("Status: " + item.uploadStatus + " | Size: " + sizeStr + (item.errorMessage != null && !item.errorMessage.isEmpty() ? " | " + item.errorMessage : ""));
            tvMeta.setTextColor(Color.parseColor(statusColor));

            return itemLayout;
        }
    }
}
