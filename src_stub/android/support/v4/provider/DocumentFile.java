package android.support.v4.provider;

import android.content.Context;
import android.net.Uri;

public abstract class DocumentFile {
    public static DocumentFile fromTreeUri(Context context, Uri treeUri) { return null; }
    public abstract String getName();
    public abstract long length();
    public abstract long lastModified();
    public abstract boolean isDirectory();
    public abstract boolean isFile();
    public abstract DocumentFile[] listFiles();
    public abstract DocumentFile findFile(String displayName);
    public abstract Uri getUri();
}
