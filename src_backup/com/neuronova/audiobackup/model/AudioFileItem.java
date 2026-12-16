package com.neuronova.audiobackup.model;

public class AudioFileItem {
    public long id;
    public String uri;
    public String fileName;
    public long fileSize;
    public long modifiedTime;
    public String sha256;
    public boolean isCallRecording;
    public String uploadStatus; // PENDING, UPLOADING, UPLOADED, FAILED, OVERSIZED
    public long telegramMessageId;
    public long lastAttemptTime;
    public String errorMessage;
    public int retryCount = 0;
    public int durationSec = 0;

    public AudioFileItem() {
        this.uploadStatus = "PENDING";
    }

    public AudioFileItem(String uri, String fileName, long fileSize, long modifiedTime, String sha256, boolean isCallRecording) {
        this.uri = uri;
        this.fileName = fileName;
        this.fileSize = fileSize;
        this.modifiedTime = modifiedTime;
        this.sha256 = sha256;
        this.isCallRecording = isCallRecording;
        this.uploadStatus = "PENDING";
        this.retryCount = 0;
        this.durationSec = 0;
    }
}
