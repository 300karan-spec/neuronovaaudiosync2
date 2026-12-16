package com.neuronova.speech;

import android.content.Context;

public class SpeechManager {
    public interface SpeechCallback {
        void onResult(String text);
        void onPartialDisplay(String text);
        void onCommand(int cmd);
        void onListeningStart();
        void onListeningEnd();
        void onError(String error);
    }

    private final Context context;
    private final SpeechCallback callback;

    public SpeechManager(Context context, SpeechCallback callback) {
        this.context = context;
        this.callback = callback;
    }

    public void startListening() {
    }

    public void stopListening() {
    }

    public void cancelListening() {
    }

    public void destroy() {
    }
}
