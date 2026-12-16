package com.neuronova.audiobackup.service;

import android.app.job.JobInfo;
import android.app.job.JobParameters;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.content.ComponentName;
import android.content.Context;
import android.os.AsyncTask;

import com.neuronova.audiobackup.crypto.SecureStorage;
import com.neuronova.audiobackup.db.BackupDbHelper;
import com.neuronova.audiobackup.model.AudioFileItem;
import com.neuronova.audiobackup.scanner.AudioFileScanner;
import com.neuronova.audiobackup.telegram.TelegramClient;

import java.util.List;

public class BackupJobService extends JobService {
    public static final int JOB_ID = 882049;

    @Override
    public boolean onStartJob(final JobParameters params) {
        Context appCtx = getApplicationContext();
        BackupScheduler.ensureRealtimeAndWakeup(appCtx);
        if (params.getJobId() == BackupScheduler.CONTENT_JOB_ID) {
            BackupScheduler.schedulePeriodic(appCtx);
        }

        BackupScheduler.executeSync(appCtx, new BackupScheduler.SyncCallback() {
            @Override
            public void onComplete(int uploaded, int failed) {
                jobFinished(params, false);
            }
        });
        return true; // running in background thread
    }

    @Override
    public boolean onStopJob(JobParameters params) {
        return true; // reschedule if interrupted
    }
}
