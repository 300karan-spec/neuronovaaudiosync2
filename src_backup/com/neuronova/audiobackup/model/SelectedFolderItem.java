package com.neuronova.audiobackup.model;

public class SelectedFolderItem {
    public long id;
    public String folderUri;
    public String folderName;
    public boolean isODialer;
    public boolean enabled;

    public SelectedFolderItem() {
        this.enabled = true;
    }

    public SelectedFolderItem(String folderUri, String folderName, boolean isODialer) {
        this.folderUri = folderUri;
        this.folderName = folderName;
        this.isODialer = isODialer;
        this.enabled = true;
    }
}
