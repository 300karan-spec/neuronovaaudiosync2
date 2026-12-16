package com.neuronova.audiobackup.service;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.net.ConnectivityManager;
import android.net.NetworkInfo;

public class NetworkChangeReceiver extends BroadcastReceiver {
    private static long lastTriggerTime = 0;

    @Override
    public void onReceive(Context context, Intent intent) {
        if (context == null) return;
        try {
            ConnectivityManager cm = (ConnectivityManager) context.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm != null) {
                NetworkInfo activeNetwork = cm.getActiveNetworkInfo();
                if (activeNetwork != null && activeNetwork.isConnected()) {
                    long now = System.currentTimeMillis();
                    // Debounce to prevent multiple rapid triggers (10s threshold)
                    if (now - lastTriggerTime > 10000L) {
                        lastTriggerTime = now;
                        android.util.Log.i("NeuronovaSync", "[NetworkChangeReceiver] Internet reconnected (" +
                                activeNetwork.getTypeName() + "). Triggering instant upload pass!");
                        BackupScheduler.ensureRealtimeAndWakeup(context.getApplicationContext());
                        BackupScheduler.syncNow(context.getApplicationContext(), null);
                    }
                }
            }
        } catch (Exception ignored) {
        }
    }
}
