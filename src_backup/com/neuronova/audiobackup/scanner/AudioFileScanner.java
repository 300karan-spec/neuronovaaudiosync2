package com.neuronova.audiobackup.scanner;

import android.content.ContentResolver;
import android.content.Context;
import android.database.Cursor;
import android.net.Uri;
import android.os.Environment;
import android.provider.MediaStore;
import android.support.v4.provider.DocumentFile;

import com.neuronova.audiobackup.db.BackupDbHelper;
import com.neuronova.audiobackup.model.AudioFileItem;
import com.neuronova.audiobackup.model.SelectedFolderItem;

import java.io.InputStream;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

public class AudioFileScanner {
    private static final Set<String> SUPPORTED_EXTENSIONS = new HashSet<>(Arrays.asList(
            "mp3", "m4a", "wav", "aac", "amr", "awb", "ogg", "opus", "flac", "wma", "aiff", "3gp", "mid", "midi"
    ));

    private static final Set<String> IGNORED_DIRS = new HashSet<>(Arrays.asList(
            "android", ".coloros", "coloros", ".trashed", "dcim", "pictures", "movies", "lost.dir", ".system"
    ));

    // High-priority Vivo (FuntouchOS / OriginOS) and universal call recording subpaths
    private static final String[] HIGH_PRIORITY_CALL_REL_PATHS = {
            "Record/Call",
            "Record/Phone",
            "Recordings/Record/Call",
            "Recordings/Call Recording",
            "Recordings/Call Recordings",
            "Recordings/Call",
            "Recordings/Phone",
            "Record",
            "Music/Recordings/Call Recordings",
            "Music/Recordings/Call Recording",
            "Music/Recordings/Call",
            "Music/Recordings",
            "PhoneRecord",
            "CallRecording",
            "CallRecordings",
            "Call",
            "Sounds/Call",
            "Sounds/CallRecord",
            "MIUI/sound_recorder/call_rec",
            "SoundRecorder/call_rec",
            "Recordings"
    };

    // Standard lower-priority audio directories
    private static final String[] STANDARD_AUDIO_REL_PATHS = {
            "WhatsApp/Media/WhatsApp Voice Notes",
            "WhatsApp/Media/WhatsApp Audio",
            "Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Voice Notes",
            "Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Audio",
            "Telegram/Telegram Audio",
            "Voice Recorder",
            "SoundRecorder",
            "Download",
            "Downloads",
            "Podcasts",
            "Audiobooks",
            "Music",
            "Ringtones",
            "Notifications",
            "Alarms"
    };

    private static final long STABILITY_DELAY_MS = 5000L; // 5 seconds stability window

    public static int scanAll(Context context) {
        BackupDbHelper db = BackupDbHelper.getInstance(context);
        int discovered = 0;

        Set<String> scannedCanonicalPaths = new HashSet<>();
        Set<String> scannedDocUris = new HashSet<>();
        List<SelectedFolderItem> folders = db.getAllFolders();

        // 1. Scan High-Priority configured folders FIRST (includes Vivo defaults & SAF Call Recording folders)
        for (SelectedFolderItem folder : folders) {
            if (folder.enabled && folder.isODialer && folder.folderUri != null) {
                discovered += scanConfiguredFolder(context, folder, db, scannedCanonicalPaths, scannedDocUris);
            }
        }

        // 2. Scan built-in High-Priority Vivo & Call Recording physical paths across storage roots
        List<String> storageRoots = getStorageRoots();
        for (String relPath : HIGH_PRIORITY_CALL_REL_PATHS) {
            for (String root : storageRoots) {
                java.io.File dir = new java.io.File(root, relPath);
                if (dir.exists() && dir.isDirectory()) {
                    discovered += scanPhysicalDir(context, dir, true, db, scannedCanonicalPaths);
                }
            }
        }

        // 3. Scan standard (normal-priority) user-selected folders
        for (SelectedFolderItem folder : folders) {
            if (folder.enabled && !folder.isODialer && folder.folderUri != null) {
                discovered += scanConfiguredFolder(context, folder, db, scannedCanonicalPaths, scannedDocUris);
            }
        }

        // 4. Scan standard lower-priority audio directories (WhatsApp, Telegram, Music, Downloads, etc.)
        for (String relPath : STANDARD_AUDIO_REL_PATHS) {
            for (String root : storageRoots) {
                java.io.File dir = new java.io.File(root, relPath);
                if (dir.exists() && dir.isDirectory()) {
                    boolean isCall = isCallRecordingFile(dir.getAbsolutePath(), dir.getName());
                    discovered += scanPhysicalDir(context, dir, isCall, false, db, scannedCanonicalPaths);
                }
            }
        }

        // 4b. Auto-discover any remaining user/device folders on internal storage (including Vivo custom dirs & Android/media)
        for (String root : storageRoots) {
            java.io.File rootDir = new java.io.File(root);
            if (rootDir.exists() && rootDir.isDirectory()) {
                java.io.File androidMedia = new java.io.File(rootDir, "Android/media");
                if (androidMedia.exists() && androidMedia.isDirectory()) {
                    discovered += scanPhysicalDir(context, androidMedia, false, false, db, scannedCanonicalPaths);
                }
                java.io.File[] topDirs = rootDir.listFiles();
                if (topDirs != null) {
                    for (java.io.File sub : topDirs) {
                        if (sub.isDirectory()) {
                            String name = sub.getName();
                            if (name != null && !name.startsWith(".") && !IGNORED_DIRS.contains(name.toLowerCase(Locale.ROOT))) {
                                boolean isCall = isCallRecordingFile(sub.getAbsolutePath(), name);
                                discovered += scanPhysicalDir(context, sub, isCall, false, db, scannedCanonicalPaths);
                            }
                        }
                    }
                }
            }
        }

        // 5. Scan MediaStore if enabled
        String scanMediaStore = db.getSetting("scan_mediastore", "1");
        if ("1".equals(scanMediaStore)) {
            discovered += scanMediaStoreAudio(context, db);
        }

        db.setSetting("last_scan_time", String.valueOf(System.currentTimeMillis()));
        return discovered;
    }

    public static class DeviceFolderInfo {
        public String relativePath;
        public String absolutePath;
        public boolean isHighPriority;
        public boolean isSelected;
        public int audioFiles;
        public int totalFiles;
        public long totalBytes;
        public int subFolderCount;
    }

    public static String getPrimaryStorageRoot() {
        List<String> roots = getStorageRoots();
        for (String root : roots) {
            java.io.File f = new java.io.File(root);
            if (f.exists() && f.isDirectory()) {
                return f.getAbsolutePath();
            }
        }
        return "/storage/emulated/0";
    }

    public static java.io.File resolveDeviceFolder(String pathOrRel) {
        if (pathOrRel == null) return null;
        String cleaned = pathOrRel.trim();
        if (cleaned.startsWith("file://")) cleaned = cleaned.substring(7);
        if (cleaned.isEmpty() || cleaned.equals("/")) {
            return new java.io.File(getPrimaryStorageRoot());
        }
        if (cleaned.startsWith("/")) {
            return new java.io.File(cleaned);
        }
        return new java.io.File(getPrimaryStorageRoot(), cleaned);
    }

    public static List<DeviceFolderInfo> discoverAllDeviceFolders(Context context, String subPath) {
        List<DeviceFolderInfo> result = new ArrayList<>();
        BackupDbHelper db = BackupDbHelper.getInstance(context);
        List<SelectedFolderItem> configured = db.getAllFolders();

        Set<String> highPriorityPaths = new HashSet<>();
        Set<String> selectedPaths = new HashSet<>();
        for (SelectedFolderItem sf : configured) {
            if (sf.folderUri != null && (sf.folderUri.startsWith("file://") || sf.folderUri.startsWith("/"))) {
                String p = sf.folderUri.startsWith("file://") ? sf.folderUri.substring(7) : sf.folderUri;
                try {
                    p = new java.io.File(p).getCanonicalPath();
                } catch (Exception ignored) {
                }
                selectedPaths.add(p);
                if (sf.isODialer) {
                    highPriorityPaths.add(p);
                }
            }
        }

        java.io.File baseDir = resolveDeviceFolder(subPath);
        if (baseDir == null || !baseDir.exists() || !baseDir.isDirectory()) {
            return result;
        }

        String rootAbs = getPrimaryStorageRoot();
        try {
            rootAbs = new java.io.File(rootAbs).getCanonicalPath();
        } catch (Exception ignored) {
        }

        Set<String> visitedCanonical = new HashSet<>();
        int maxDepth = (subPath != null && !subPath.trim().isEmpty()) ? 2 : 3;
        collectFolderTree(baseDir, rootAbs, 0, maxDepth, highPriorityPaths, selectedPaths, visitedCanonical, result);

        java.util.Collections.sort(result, new java.util.Comparator<DeviceFolderInfo>() {
            @Override
            public int compare(DeviceFolderInfo a, DeviceFolderInfo b) {
                if (a.isHighPriority != b.isHighPriority) return a.isHighPriority ? -1 : 1;
                if (a.audioFiles != b.audioFiles) return Integer.compare(b.audioFiles, a.audioFiles);
                return a.relativePath.compareToIgnoreCase(b.relativePath);
            }
        });
        return result;
    }

    private static void collectFolderTree(java.io.File dir, String rootCanonical, int depth, int maxDepth,
                                          Set<String> highPriorityPaths, Set<String> selectedPaths,
                                          Set<String> visitedCanonical, List<DeviceFolderInfo> out) {
        if (dir == null || !dir.exists() || !dir.isDirectory() || depth > maxDepth) return;

        String canonical;
        try {
            canonical = dir.getCanonicalPath();
        } catch (Exception e) {
            canonical = dir.getAbsolutePath();
        }
        if (visitedCanonical.contains(canonical)) return;
        visitedCanonical.add(canonical);

        java.io.File[] children = dir.listFiles();
        int files = 0;
        int audio = 0;
        long bytes = 0;
        int dirs = 0;
        List<java.io.File> subDirs = new ArrayList<>();

        if (children != null) {
            for (java.io.File child : children) {
                if (child.isDirectory()) {
                    String name = child.getName();
                    if (name != null && !name.startsWith(".")
                            && !name.equalsIgnoreCase("lost.dir")
                            && !name.equalsIgnoreCase("obb")
                            && !(depth == 1 && dir.getName().equalsIgnoreCase("Android") && name.equalsIgnoreCase("data"))) {
                        dirs++;
                        subDirs.add(child);
                    }
                } else if (child.isFile()) {
                    files++;
                    bytes += child.length();
                    if (isSupportedAudio(child.getName())) {
                        audio++;
                    }
                }
            }
        }

        if (depth > 0) {
            DeviceFolderInfo info = new DeviceFolderInfo();
            info.absolutePath = dir.getAbsolutePath();
            if (canonical.startsWith(rootCanonical + "/")) {
                info.relativePath = canonical.substring(rootCanonical.length() + 1);
            } else {
                info.relativePath = dir.getName();
            }
            info.totalFiles = files;
            info.audioFiles = audio;
            info.totalBytes = bytes;
            info.subFolderCount = dirs;
            info.isSelected = selectedPaths.contains(canonical);
            info.isHighPriority = highPriorityPaths.contains(canonical) || isCallRecordingFile(info.absolutePath, dir.getName());
            out.add(info);
        }

        if (depth < maxDepth) {
            for (java.io.File sub : subDirs) {
                collectFolderTree(sub, rootCanonical, depth + 1, maxDepth, highPriorityPaths, selectedPaths, visitedCanonical, out);
            }
        }
    }

    public static int scanFolderNow(Context context, String pathOrRel, boolean highPriority, boolean sendEverything) {
        java.io.File dir = resolveDeviceFolder(pathOrRel);
        if (dir == null || !dir.exists() || !dir.isDirectory()) {
            return -1;
        }
        BackupDbHelper db = BackupDbHelper.getInstance(context);
        Set<String> visited = new HashSet<>();
        return scanPhysicalDir(context, dir, highPriority || isCallRecordingFile(dir.getAbsolutePath(), dir.getName()), sendEverything, db, visited);
    }

    private static List<String> getStorageRoots() {
        Set<String> roots = new LinkedHashSet<>();
        try {
            java.io.File ext = Environment.getExternalStorageDirectory();
            if (ext != null && ext.getAbsolutePath() != null && !ext.getAbsolutePath().isEmpty()) {
                roots.add(ext.getAbsolutePath());
            }
        } catch (Exception ignored) {
        }
        roots.add("/storage/emulated/0");
        roots.add("/sdcard");
        return new ArrayList<>(roots);
    }

    private static int scanConfiguredFolder(Context context, SelectedFolderItem folder, BackupDbHelper db,
                                            Set<String> scannedCanonicalPaths, Set<String> scannedDocUris) {
        int discovered = 0;
        String uriStr = folder.folderUri;
        if (uriStr == null || uriStr.isEmpty()) return 0;

        if (uriStr.startsWith("file://") || uriStr.startsWith("/")) {
            String path = uriStr.startsWith("file://") ? uriStr.substring(7) : uriStr;
            java.io.File dir = new java.io.File(path);
            if (dir.exists() && dir.isDirectory()) {
                boolean isCall = folder.isODialer || isCallRecordingFile(path, dir.getName());
                boolean sendEverything = !folder.isODialer;
                discovered += scanPhysicalDir(context, dir, isCall, sendEverything, db, scannedCanonicalPaths);
            }
            return discovered;
        }

        try {
            Uri treeUri = Uri.parse(uriStr);
            DocumentFile root = DocumentFile.fromTreeUri(context, treeUri);
            if (root != null && root.isDirectory()) {
                if (folder.isODialer) {
                    // Check Vivo & Android nested call recording paths first
                    discovered += scanSafSubPath(context, root, new String[]{"Record", "Call"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Record", "Phone"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Recordings", "Record", "Call"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Recordings", "Call Recording"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Recordings", "Call Recordings"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Recordings", "Call"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Recordings", "Phone"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Music", "Recordings", "Call Recordings"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Music", "Recordings", "Call Recording"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Music", "Recordings", "Call"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Music", "Recordings"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Recordings"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Record"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Call Recording"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Call Recordings"}, true, db, scannedDocUris);
                    discovered += scanSafSubPath(context, root, new String[]{"Call"}, true, db, scannedDocUris);
                    discovered += scanDocumentTree(context, root, true, false, db, 0, scannedDocUris);
                } else {
                    // Custom user-selected folder: SEND EVERYTHING (All file types and formats)
                    discovered += scanDocumentTree(context, root, false, true, db, 0, scannedDocUris);
                }
            }
        } catch (Exception ignored) {
        }
        return discovered;
    }

    private static int scanSafSubPath(Context context, DocumentFile root, String[] segments, boolean isHighPriority,
                                      BackupDbHelper db, Set<String> scannedDocUris) {
        DocumentFile cur = root;
        for (String seg : segments) {
            if (cur == null) return 0;
            cur = cur.findFile(seg);
        }
        if (cur != null && cur.isDirectory()) {
            return scanDocumentTree(context, cur, isHighPriority, false, db, 0, scannedDocUris);
        }
        return 0;
    }

    private static int scanDocumentTree(Context context, DocumentFile dir, boolean isODialer, boolean sendEverything,
                                        BackupDbHelper db, int depth, Set<String> scannedDocUris) {
        if (dir == null || depth > 8) return 0;
        if (scannedDocUris != null && dir.getUri() != null) {
            String dirUri = dir.getUri().toString();
            if (scannedDocUris.contains(dirUri)) return 0;
            scannedDocUris.add(dirUri);
        }
        int count = 0;
        DocumentFile[] files = dir.listFiles();
        if (files == null) return 0;

        long now = System.currentTimeMillis();

        for (DocumentFile file : files) {
            if (file.isDirectory()) {
                String dName = file.getName();
                if (dName != null && !dName.startsWith(".") && !IGNORED_DIRS.contains(dName.toLowerCase(Locale.ROOT))) {
                    count += scanDocumentTree(context, file, isODialer, sendEverything, db, depth + 1, scannedDocUris);
                }
            } else if (file.isFile()) {
                String name = file.getName();
                // When sendEverything is true (user-selected folder), accept ALL files!
                if (name != null && (sendEverything || isSupportedAudio(name))) {
                    long size = file.length();
                    long lastMod = file.lastModified();

                    // Stability check: file must be > 0 bytes and not written in last 5 seconds
                    if (size > 0 && (now - lastMod > STABILITY_DELAY_MS)) {
                        String uriStr = file.getUri().toString();
                        // FAST PRE-CHECK: Skip immediately if already recorded in database
                        if (db.isFileKnown(uriStr, size, lastMod)) {
                            continue;
                        }

                        String sha256 = calculateSha256(context, file.getUri());
                        boolean isCallRec = isODialer || isCallRecordingFile(uriStr, name);
                        AudioFileItem item = new AudioFileItem(
                                uriStr,
                                name,
                                size,
                                lastMod,
                                sha256,
                                isCallRec
                        );
                        db.insertAudioFileIfNew(item);
                        count++;
                    }
                }
            }
        }
        return count;
    }

    private static int scanMediaStoreAudio(Context context, BackupDbHelper db) {
        int count = 0;
        long now = System.currentTimeMillis();
        ContentResolver cr = context.getContentResolver();

        String[] projection = {
                MediaStore.Audio.Media._ID,
                MediaStore.Audio.Media.DISPLAY_NAME,
                MediaStore.Audio.Media.SIZE,
                MediaStore.Audio.Media.DATE_MODIFIED,
                MediaStore.Audio.Media.DURATION,
                MediaStore.Audio.Media.DATA
        };

        Cursor cursor = null;
        try {
            cursor = cr.query(
                    MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                    projection,
                    null,
                    null,
                    MediaStore.Audio.Media.DATE_MODIFIED + " DESC"
            );

            if (cursor != null) {
                int idCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media._ID);
                int nameCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DISPLAY_NAME);
                int sizeCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.SIZE);
                int modCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_MODIFIED);
                int durCol = cursor.getColumnIndex(MediaStore.Audio.Media.DURATION);
                int dataCol = cursor.getColumnIndex(MediaStore.Audio.Media.DATA);

                while (cursor.moveToNext()) {
                    long id = cursor.getLong(idCol);
                    String name = cursor.getString(nameCol);
                    long size = cursor.getLong(sizeCol);
                    long modSec = cursor.getLong(modCol);
                    long modMs = modSec * 1000L;
                    long durMs = (durCol >= 0) ? cursor.getLong(durCol) : 0;
                    String filePath = (dataCol >= 0) ? cursor.getString(dataCol) : null;

                    if (isSupportedAudio(name) && size > 0 && (now - modMs > STABILITY_DELAY_MS)) {
                        Uri contentUri = Uri.withAppendedPath(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, String.valueOf(id));
                        String uriStr = contentUri.toString();

                        // FAST PRE-CHECK: Skip immediately if known!
                        if (db.isFileKnown(uriStr, size, modMs)) {
                            continue;
                        }

                        boolean isCallRec = isCallRecordingFile(filePath, name);
                        String sha256 = calculateSha256(context, contentUri);

                        AudioFileItem item = new AudioFileItem(
                                uriStr,
                                name != null ? name : "audio_" + id,
                                size,
                                modMs,
                                sha256,
                                isCallRec
                        );
                        if (durMs > 0) {
                            item.durationSec = (int) (durMs / 1000L);
                        }
                        db.insertAudioFileIfNew(item);
                        count++;
                    }
                }
            }
        } catch (Exception ignored) {
        } finally {
            if (cursor != null) cursor.close();
        }
        return count;
    }

    public static boolean isCallRecordingFile(String path, String name) {
        if (path != null) {
            String lowerPath = path.toLowerCase(Locale.ROOT);
            if (lowerPath.contains("whatsapp") || lowerPath.contains("telegram") ||
                    lowerPath.contains("/ringtones") || lowerPath.contains("/notifications") ||
                    lowerPath.contains("/alarms") || lowerPath.contains("/podcasts") ||
                    lowerPath.contains("/audiobooks") ||
                    (lowerPath.contains("/music/") && !lowerPath.contains("record") && !lowerPath.contains("call"))) {
                return false;
            }
            if (lowerPath.contains("call") || lowerPath.contains("record") || lowerPath.contains("dialer") ||
                    lowerPath.contains("phonerecord") || lowerPath.contains("callrecord") ||
                    lowerPath.contains("odialer") || lowerPath.contains("sound_recorder")) {
                return true;
            }
        }
        if (name != null) {
            String lowerName = name.toLowerCase(Locale.ROOT);
            if (lowerName.contains("call") || lowerName.contains("record") || lowerName.contains("dialer") ||
                    lowerName.contains("phone") || lowerName.contains("rec_") || lowerName.contains("voice") ||
                    lowerName.contains("odialer")) {
                return true;
            }
            if (name.matches(".*(\\+?[0-9]{7,15}|[0-9]{10}).*")) {
                return true;
            }
        }
        return false;
    }

    public static boolean isSupportedAudio(String fileName) {
        if (fileName == null) return false;
        int idx = fileName.lastIndexOf('.');
        if (idx <= 0 || idx == fileName.length() - 1) return false;
        String ext = fileName.substring(idx + 1).toLowerCase(Locale.ROOT);
        return SUPPORTED_EXTENSIONS.contains(ext);
    }

    private static int scanPhysicalDir(Context context, java.io.File dir, boolean isCallRecording, BackupDbHelper db,
                                       Set<String> scannedCanonicalPaths) {
        return scanPhysicalDir(context, dir, isCallRecording, false, db, scannedCanonicalPaths);
    }

    private static int scanPhysicalDir(Context context, java.io.File dir, boolean isCallRecording, boolean sendEverything,
                                       BackupDbHelper db, Set<String> scannedCanonicalPaths) {
        if (dir == null || !dir.exists() || !dir.isDirectory()) return 0;
        String canonical;
        try {
            canonical = dir.getCanonicalPath();
        } catch (Exception e) {
            canonical = dir.getAbsolutePath();
        }
        if (scannedCanonicalPaths != null) {
            if (scannedCanonicalPaths.contains(canonical)) return 0;
            scannedCanonicalPaths.add(canonical);
        }

        int count = 0;
        java.io.File[] files = dir.listFiles();
        if (files == null) return 0;
        long now = System.currentTimeMillis();

        for (java.io.File file : files) {
            if (file.isDirectory()) {
                String dName = file.getName();
                if (dName != null && !dName.startsWith(".") && !IGNORED_DIRS.contains(dName.toLowerCase(Locale.ROOT))) {
                    boolean subCall = isCallRecording || isCallRecordingFile(file.getAbsolutePath(), dName);
                    count += scanPhysicalDir(context, file, subCall, sendEverything, db, scannedCanonicalPaths);
                }
            } else if (file.isFile()) {
                String name = file.getName();
                if (name != null && (sendEverything || isSupportedAudio(name))) {
                    long size = file.length();
                    long lastMod = file.lastModified();

                    if (size > 0 && (now - lastMod > STABILITY_DELAY_MS)) {
                        String uri = "file://" + file.getAbsolutePath();

                        // FAST PRE-CHECK: Skip immediately if known!
                        if (db.isFileKnown(uri, size, lastMod)) {
                            continue;
                        }

                        String sha256 = calculateSha256(context, Uri.parse(uri));
                        boolean isCallRec = isCallRecording || isCallRecordingFile(file.getAbsolutePath(), name);
                        AudioFileItem item = new AudioFileItem(
                                uri,
                                name,
                                size,
                                lastMod,
                                sha256,
                                isCallRec
                        );
                        db.insertAudioFileIfNew(item);
                        count++;
                    }
                }
            }
        }
        return count;
    }

    private static String calculateSha256(Context context, Uri uri) {
        InputStream is = null;
        try {
            String uriStr = uri.toString();
            if (uriStr.startsWith("file://")) {
                is = new java.io.FileInputStream(new java.io.File(uriStr.substring(7)));
            } else if (uriStr.startsWith("/")) {
                is = new java.io.FileInputStream(new java.io.File(uriStr));
            } else {
                is = context.getContentResolver().openInputStream(uri);
            }
            if (is == null) return null;
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] buf = new byte[8192];
            int r;
            // Hash first 512KB for speedy stable fingerprinting without full read of massive audio
            long totalRead = 0;
            while ((r = is.read(buf)) != -1) {
                md.update(buf, 0, r);
                totalRead += r;
                if (totalRead >= 524288) break; // 512KB sample fingerprint
            }
            byte[] digest = md.digest();
            StringBuilder sb = new StringBuilder();
            for (byte b : digest) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            return null;
        } finally {
            if (is != null) {
                try {
                    is.close();
                } catch (Exception ignored) {
                }
            }
        }
    }
}
