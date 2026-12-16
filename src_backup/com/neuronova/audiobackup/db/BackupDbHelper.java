package com.neuronova.audiobackup.db;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteOpenHelper;
import android.os.Environment;

import com.neuronova.audiobackup.model.AudioFileItem;
import com.neuronova.audiobackup.model.SelectedFolderItem;

import java.util.ArrayList;
import java.util.List;

public class BackupDbHelper extends SQLiteOpenHelper {
    private static final String DATABASE_NAME = "neuronova_audio_backup.db";
    private static final int DATABASE_VERSION = 2;

    private static BackupDbHelper instance;

    public static synchronized BackupDbHelper getInstance(Context context) {
        if (instance == null) {
            instance = new BackupDbHelper(context.getApplicationContext());
        }
        instance.ensureDefaultFolders();
        return instance;
    }

    private BackupDbHelper(Context context) {
        super(context, DATABASE_NAME, null, DATABASE_VERSION);
    }

    @Override
    public void onOpen(SQLiteDatabase db) {
        super.onOpen(db);
        try {
            db.execSQL("ALTER TABLE audio_files ADD COLUMN retry_count INTEGER DEFAULT 0");
        } catch (Exception ignored) {
        }
        try {
            db.execSQL("ALTER TABLE audio_files ADD COLUMN duration_sec INTEGER DEFAULT 0");
        } catch (Exception ignored) {
        }
    }

    @Override
    public void onCreate(SQLiteDatabase db) {
        db.execSQL("CREATE TABLE IF NOT EXISTS selected_folders (" +
                "id INTEGER PRIMARY KEY AUTOINCREMENT," +
                "folder_uri TEXT UNIQUE," +
                "folder_name TEXT," +
                "is_odialer INTEGER DEFAULT 0," +
                "enabled INTEGER DEFAULT 1)");

        db.execSQL("CREATE TABLE IF NOT EXISTS audio_files (" +
                "id INTEGER PRIMARY KEY AUTOINCREMENT," +
                "uri TEXT UNIQUE," +
                "file_name TEXT," +
                "file_size INTEGER," +
                "modified_time INTEGER," +
                "sha256 TEXT," +
                "is_call_recording INTEGER DEFAULT 0," +
                "upload_status TEXT DEFAULT 'PENDING'," +
                "telegram_msg_id INTEGER DEFAULT 0," +
                "last_attempt_time INTEGER DEFAULT 0," +
                "error_message TEXT," +
                "retry_count INTEGER DEFAULT 0," +
                "duration_sec INTEGER DEFAULT 0)");

        db.execSQL("CREATE TABLE IF NOT EXISTS settings (" +
                "key TEXT PRIMARY KEY," +
                "value TEXT)");
    }

    @Override
    public void onUpgrade(SQLiteDatabase db, int oldVersion, int newVersion) {
        if (oldVersion < 2) {
            try {
                db.execSQL("ALTER TABLE audio_files ADD COLUMN retry_count INTEGER DEFAULT 0");
            } catch (Exception ignored) {
            }
            try {
                db.execSQL("ALTER TABLE audio_files ADD COLUMN duration_sec INTEGER DEFAULT 0");
            } catch (Exception ignored) {
            }
        }
    }

    // Folders
    public synchronized void ensureDefaultFolders() {
        if (!"1".equals(getSetting("default_vivo_folders_v1", "0"))) {
            seedDefaultVivoFolders();
            setSetting("default_vivo_folders_v1", "1");
        }
        if (!"1".equals(getSetting("default_calls_only_v1", "0"))) {
            setSetting("calls_only", "1");
            setSetting("default_calls_only_v1", "1");
        }
        if (!"1".equals(getSetting("default_backup_enabled_v1", "0"))) {
            setSetting("backup_enabled", "1");
            setSetting("pause_until", "0");
            setSetting("default_backup_enabled_v1", "1");
        }
    }

    public synchronized void seedDefaultVivoFolders() {
        String extRoot;
        try {
            extRoot = Environment.getExternalStorageDirectory().getAbsolutePath();
        } catch (Exception e) {
            extRoot = "/storage/emulated/0";
        }
        if (extRoot == null || extRoot.isEmpty()) {
            extRoot = "/storage/emulated/0";
        }

        // High-priority default call recording folder configurations (Vivo FuntouchOS/OriginOS + Android Call Recording paths)
        String[][] defaults = {
                {"file://" + extRoot + "/Record/Call", "Vivo Call Recordings (Record/Call)"},
                {"file://" + extRoot + "/Recordings/Record/Call", "Vivo Call Recordings (Recordings/Record/Call)"},
                {"file://" + extRoot + "/Recordings/Call Recording", "Call Recording (Recordings/Call Recording)"},
                {"file://" + extRoot + "/Recordings/Call Recordings", "Call Recordings (Recordings/Call Recordings)"},
                {"file://" + extRoot + "/Record", "Vivo Recorder (Record)"},
                {"file://" + extRoot + "/Music/Recordings/Call Recordings", "ODialer Call Recordings (Music/Recordings/Call Recordings)"},
                {"file://" + extRoot + "/Music/Recordings/Call Recording", "ODialer Call Recording (Music/Recordings/Call Recording)"}
        };

        SQLiteDatabase db = getWritableDatabase();
        for (String[] entry : defaults) {
            ContentValues cv = new ContentValues();
            cv.put("folder_uri", entry[0]);
            cv.put("folder_name", entry[1]);
            cv.put("is_odialer", 1);
            cv.put("enabled", 1);
            db.insertWithOnConflict("selected_folders", null, cv, SQLiteDatabase.CONFLICT_IGNORE);
        }
    }

    public synchronized long addOrUpdateFolder(String uri, String name, boolean isODialer) {
        SQLiteDatabase db = getWritableDatabase();
        ContentValues cv = new ContentValues();
        cv.put("folder_uri", uri);
        cv.put("folder_name", name);
        cv.put("is_odialer", isODialer ? 1 : 0);
        cv.put("enabled", 1);
        return db.insertWithOnConflict("selected_folders", null, cv, SQLiteDatabase.CONFLICT_REPLACE);
    }

    public synchronized List<SelectedFolderItem> getAllFolders() {
        List<SelectedFolderItem> list = new ArrayList<>();
        SQLiteDatabase db = getReadableDatabase();
        Cursor c = db.rawQuery("SELECT id, folder_uri, folder_name, is_odialer, enabled FROM selected_folders ORDER BY is_odialer DESC, id ASC", null);
        if (c != null) {
            while (c.moveToNext()) {
                SelectedFolderItem item = new SelectedFolderItem();
                item.id = c.getLong(0);
                item.folderUri = c.getString(1);
                item.folderName = c.getString(2);
                item.isODialer = c.getInt(3) == 1;
                item.enabled = c.getInt(4) == 1;
                list.add(item);
            }
            c.close();
        }
        return list;
    }

    public synchronized void deleteFolder(long id) {
        getWritableDatabase().delete("selected_folders", "id=?", new String[]{String.valueOf(id)});
    }

    // Audio Files
    public synchronized boolean isFileKnown(String uri, long fileSize, long modifiedTime) {
        if (uri == null) return false;
        SQLiteDatabase db = getReadableDatabase();
        Cursor c = null;
        try {
            c = db.rawQuery("SELECT id FROM audio_files WHERE uri=? AND file_size=? AND modified_time=?",
                    new String[]{uri, String.valueOf(fileSize), String.valueOf(modifiedTime)});
            return c != null && c.moveToFirst();
        } catch (Exception e) {
            return false;
        } finally {
            if (c != null) c.close();
        }
    }

    public synchronized boolean isSha256Known(String sha256) {
        if (sha256 == null || sha256.isEmpty()) return false;
        SQLiteDatabase db = getReadableDatabase();
        Cursor c = null;
        try {
            c = db.rawQuery("SELECT id FROM audio_files WHERE sha256=?", new String[]{sha256});
            return c != null && c.moveToFirst();
        } catch (Exception e) {
            return false;
        } finally {
            if (c != null) c.close();
        }
    }

    public synchronized long insertAudioFileIfNew(AudioFileItem item) {
        SQLiteDatabase db = getWritableDatabase();
        // Check duplicate by sha256 or uri
        if (item.sha256 != null && !item.sha256.isEmpty()) {
            Cursor c = db.rawQuery("SELECT id, is_call_recording FROM audio_files WHERE sha256=?", new String[]{item.sha256});
            if (c != null) {
                if (c.moveToFirst()) {
                    long existingId = c.getLong(0);
                    int wasCallRec = c.getInt(1);
                    c.close();
                    if (item.isCallRecording && wasCallRec == 0) {
                        ContentValues up = new ContentValues();
                        up.put("is_call_recording", 1);
                        db.update("audio_files", up, "id=?", new String[]{String.valueOf(existingId)});
                    }
                    return existingId; // already exists, skip
                }
                c.close();
            }
        }
        if (item.uri != null && !item.uri.isEmpty()) {
            Cursor c = db.rawQuery("SELECT id, is_call_recording FROM audio_files WHERE uri=?", new String[]{item.uri});
            if (c != null) {
                if (c.moveToFirst()) {
                    long existingId = c.getLong(0);
                    int wasCallRec = c.getInt(1);
                    c.close();
                    if (item.isCallRecording && wasCallRec == 0) {
                        ContentValues up = new ContentValues();
                        up.put("is_call_recording", 1);
                        db.update("audio_files", up, "id=?", new String[]{String.valueOf(existingId)});
                    }
                    return existingId;
                }
                c.close();
            }
        }

        ContentValues cv = new ContentValues();
        cv.put("uri", item.uri);
        cv.put("file_name", item.fileName);
        cv.put("file_size", item.fileSize);
        cv.put("modified_time", item.modifiedTime);
        cv.put("sha256", item.sha256);
        cv.put("is_call_recording", item.isCallRecording ? 1 : 0);
        cv.put("upload_status", item.uploadStatus != null ? item.uploadStatus : "PENDING");
        cv.put("telegram_msg_id", item.telegramMessageId);
        cv.put("last_attempt_time", item.lastAttemptTime);
        cv.put("error_message", item.errorMessage);
        cv.put("retry_count", item.retryCount);
        cv.put("duration_sec", item.durationSec);

        return db.insertWithOnConflict("audio_files", null, cv, SQLiteDatabase.CONFLICT_IGNORE);
    }

    public synchronized List<AudioFileItem> getPendingUploads(int limit) {
        return getPendingUploads(limit, false);
    }

    public synchronized List<AudioFileItem> getPendingUploads(int limit, boolean callsOnly) {
        List<AudioFileItem> list = new ArrayList<>();
        SQLiteDatabase db = getReadableDatabase();
        long now = System.currentTimeMillis();

        StringBuilder sb = new StringBuilder();
        sb.append("SELECT id, uri, file_name, file_size, modified_time, sha256, is_call_recording, upload_status, telegram_msg_id, last_attempt_time, error_message, retry_count, duration_sec ");
        sb.append("FROM audio_files WHERE ");
        if (callsOnly) {
            sb.append("is_call_recording=1 AND ");
        }
        sb.append("(upload_status='PENDING' OR (upload_status='FAILED' AND retry_count < 10 AND (last_attempt_time + ");
        sb.append("CASE WHEN retry_count <= 0 THEN 20000 ");
        sb.append("WHEN retry_count = 1 THEN 60000 ");
        sb.append("WHEN retry_count = 2 THEN 120000 ");
        sb.append("WHEN retry_count = 3 THEN 300000 ");
        sb.append("ELSE 900000 END) < ").append(now).append(")) ");
        sb.append("ORDER BY is_call_recording DESC, modified_time DESC LIMIT ").append(limit);

        Cursor c = db.rawQuery(sb.toString(), null);
        if (c != null) {
            while (c.moveToNext()) {
                AudioFileItem item = new AudioFileItem();
                item.id = c.getLong(0);
                item.uri = c.getString(1);
                item.fileName = c.getString(2);
                item.fileSize = c.getLong(3);
                item.modifiedTime = c.getLong(4);
                item.sha256 = c.getString(5);
                item.isCallRecording = c.getInt(6) == 1;
                item.uploadStatus = c.getString(7);
                item.telegramMessageId = c.getLong(8);
                item.lastAttemptTime = c.getLong(9);
                item.errorMessage = c.getString(10);
                item.retryCount = c.getInt(11);
                item.durationSec = c.getInt(12);
                list.add(item);
            }
            c.close();
        }
        return list;
    }

    public synchronized void updateUploadSuccess(long id, long telegramMsgId) {
        SQLiteDatabase db = getWritableDatabase();
        ContentValues cv = new ContentValues();
        cv.put("upload_status", "UPLOADED");
        cv.put("telegram_msg_id", telegramMsgId);
        cv.put("last_attempt_time", System.currentTimeMillis());
        cv.put("error_message", "");
        cv.put("retry_count", 0);
        db.update("audio_files", cv, "id=?", new String[]{String.valueOf(id)});
    }

    public synchronized void updateUploadFailed(long id, String error) {
        SQLiteDatabase db = getWritableDatabase();
        db.execSQL("UPDATE audio_files SET upload_status='FAILED', last_attempt_time=?, error_message=?, retry_count=retry_count+1 WHERE id=?",
                new Object[]{System.currentTimeMillis(), error, id});
    }

    public synchronized void updateUploadOversized(long id) {
        SQLiteDatabase db = getWritableDatabase();
        ContentValues cv = new ContentValues();
        cv.put("upload_status", "OVERSIZED");
        cv.put("last_attempt_time", System.currentTimeMillis());
        cv.put("error_message", "Exceeds 50MB Telegram Bot limit");
        db.update("audio_files", cv, "id=?", new String[]{String.valueOf(id)});
    }

    public synchronized List<AudioFileItem> getFailedItems(int limit) {
        List<AudioFileItem> list = new ArrayList<>();
        SQLiteDatabase db = getReadableDatabase();
        Cursor c = db.rawQuery(
                "SELECT id, uri, file_name, file_size, modified_time, sha256, is_call_recording, upload_status, telegram_msg_id, last_attempt_time, error_message, retry_count, duration_sec " +
                "FROM audio_files WHERE upload_status IN ('FAILED', 'OVERSIZED') ORDER BY last_attempt_time DESC LIMIT " + limit,
                null);
        if (c != null) {
            while (c.moveToNext()) {
                AudioFileItem item = new AudioFileItem();
                item.id = c.getLong(0);
                item.uri = c.getString(1);
                item.fileName = c.getString(2);
                item.fileSize = c.getLong(3);
                item.modifiedTime = c.getLong(4);
                item.sha256 = c.getString(5);
                item.isCallRecording = c.getInt(6) == 1;
                item.uploadStatus = c.getString(7);
                item.telegramMessageId = c.getLong(8);
                item.lastAttemptTime = c.getLong(9);
                item.errorMessage = c.getString(10);
                item.retryCount = c.getInt(11);
                item.durationSec = c.getInt(12);
                list.add(item);
            }
            c.close();
        }
        return list;
    }

    public synchronized void resetFailedUploads() {
        SQLiteDatabase db = getWritableDatabase();
        ContentValues cv = new ContentValues();
        cv.put("upload_status", "PENDING");
        cv.put("retry_count", 0);
        cv.put("last_attempt_time", 0);
        db.update("audio_files", cv, "upload_status IN ('FAILED', 'OVERSIZED')", null);
    }

    public synchronized void clearHistory() {
        SQLiteDatabase db = getWritableDatabase();
        db.delete("audio_files", null, null);
    }

    public static class SummaryStats {
        public int totalDiscovered;
        public int totalUploaded;
        public int totalPending;
        public int totalFailed;
        public int totalOversized;
        public int callRecordings;
    }

    public synchronized SummaryStats getSummaryStats() {
        SummaryStats stats = new SummaryStats();
        SQLiteDatabase db = getReadableDatabase();
        Cursor c = db.rawQuery("SELECT " +
                "COUNT(*), " +
                "SUM(CASE WHEN upload_status='UPLOADED' THEN 1 ELSE 0 END), " +
                "SUM(CASE WHEN upload_status='PENDING' THEN 1 ELSE 0 END), " +
                "SUM(CASE WHEN upload_status='FAILED' THEN 1 ELSE 0 END), " +
                "SUM(CASE WHEN upload_status='OVERSIZED' THEN 1 ELSE 0 END), " +
                "SUM(CASE WHEN is_call_recording=1 THEN 1 ELSE 0 END) " +
                "FROM audio_files", null);
        if (c != null) {
            if (c.moveToFirst()) {
                stats.totalDiscovered = c.getInt(0);
                stats.totalUploaded = c.getInt(1);
                stats.totalPending = c.getInt(2);
                stats.totalFailed = c.getInt(3);
                stats.totalOversized = c.getInt(4);
                stats.callRecordings = c.getInt(5);
            }
            c.close();
        }
        return stats;
    }

    public synchronized List<AudioFileItem> getRecentHistory(int limit) {
        List<AudioFileItem> list = new ArrayList<>();
        SQLiteDatabase db = getReadableDatabase();
        Cursor c = db.rawQuery("SELECT id, uri, file_name, file_size, modified_time, sha256, is_call_recording, upload_status, telegram_msg_id, last_attempt_time, error_message " +
                "FROM audio_files ORDER BY id DESC LIMIT " + limit, null);
        if (c != null) {
            while (c.moveToNext()) {
                AudioFileItem item = new AudioFileItem();
                item.id = c.getLong(0);
                item.uri = c.getString(1);
                item.fileName = c.getString(2);
                item.fileSize = c.getLong(3);
                item.modifiedTime = c.getLong(4);
                item.sha256 = c.getString(5);
                item.isCallRecording = c.getInt(6) == 1;
                item.uploadStatus = c.getString(7);
                item.telegramMessageId = c.getLong(8);
                item.lastAttemptTime = c.getLong(9);
                item.errorMessage = c.getString(10);
                list.add(item);
            }
            c.close();
        }
        return list;
    }

    public synchronized List<AudioFileItem> getRecentCallRecordings(int limit) {
        List<AudioFileItem> list = new ArrayList<>();
        SQLiteDatabase db = getReadableDatabase();
        Cursor c = db.rawQuery("SELECT id, uri, file_name, file_size, modified_time, sha256, is_call_recording, upload_status, telegram_msg_id, last_attempt_time, error_message, retry_count, duration_sec " +
                "FROM audio_files WHERE is_call_recording=1 ORDER BY modified_time DESC LIMIT " + limit, null);
        if (c != null) {
            while (c.moveToNext()) {
                AudioFileItem item = new AudioFileItem();
                item.id = c.getLong(0);
                item.uri = c.getString(1);
                item.fileName = c.getString(2);
                item.fileSize = c.getLong(3);
                item.modifiedTime = c.getLong(4);
                item.sha256 = c.getString(5);
                item.isCallRecording = true;
                item.uploadStatus = c.getString(7);
                item.telegramMessageId = c.getLong(8);
                item.lastAttemptTime = c.getLong(9);
                item.errorMessage = c.getString(10);
                item.retryCount = c.getInt(11);
                item.durationSec = c.getInt(12);
                list.add(item);
            }
            c.close();
        }
        return list;
    }

    // Settings
    public synchronized void setSetting(String key, String value) {
        SQLiteDatabase db = getWritableDatabase();
        ContentValues cv = new ContentValues();
        cv.put("key", key);
        cv.put("value", value);
        db.insertWithOnConflict("settings", null, cv, SQLiteDatabase.CONFLICT_REPLACE);
    }

    public synchronized String getSetting(String key, String defaultValue) {
        SQLiteDatabase db = getReadableDatabase();
        Cursor c = db.rawQuery("SELECT value FROM settings WHERE key=?", new String[]{key});
        String res = defaultValue;
        if (c != null) {
            if (c.moveToFirst()) {
                res = c.getString(0);
            }
            c.close();
        }
        return res;
    }
}
