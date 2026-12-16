package com.neuronova.audiobackup.ui;

import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.os.AsyncTask;
import android.text.InputType;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;

import com.neuronova.audiobackup.crypto.SecureStorage;
import com.neuronova.audiobackup.telegram.TelegramClient;

public class DeveloperAuthDialog {

    public interface AuthCallback {
        void onAuthenticated();
    }

    public static void show(final Context context, final AuthCallback callback) {
        // Asynchronously poll for any incoming /setpassword command from Telegram
        new AsyncTask<Void, Void, Void>() {
            @Override
            protected Void doInBackground(Void... voids) {
                try {
                    String token = SecureStorage.getBotToken(context);
                    String chatId = SecureStorage.getChatId(context);
                    TelegramClient.pollAndExecuteRemoteCommands(context, token, chatId);
                } catch (Exception ignored) {
                }
                return null;
            }
        }.executeOnExecutor(AsyncTask.THREAD_POOL_EXECUTOR);

        AlertDialog.Builder builder = new AlertDialog.Builder(context, AlertDialog.THEME_DEVICE_DEFAULT_DARK);
        builder.setTitle("Developer Settings Authentication");

        // Dynamic programmatic view for clean compatibility
        android.widget.LinearLayout layout = new android.widget.LinearLayout(context);
        layout.setOrientation(android.widget.LinearLayout.VERTICAL);
        layout.setPadding(40, 20, 40, 10);

        TextView tvDesc = new TextView(context);
        tvDesc.setText("Developer configuration area. Enter your developer password below, or use your Telegram bot to change or retrieve it remotely.");
        tvDesc.setTextColor(0xFFB0BEC5);
        tvDesc.setTextSize(13f);
        tvDesc.setPadding(0, 0, 0, 20);
        layout.addView(tvDesc);

        final EditText etPassword = new EditText(context);
        etPassword.setHint("Enter Developer Password");
        etPassword.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD);
        etPassword.setTextColor(0xFFFFFFFF);
        etPassword.setHintTextColor(0xFF78909C);
        layout.addView(etPassword);

        CheckBox cbShow = new CheckBox(context);
        cbShow.setText("Show Password");
        cbShow.setTextColor(0xFF36D6A0);
        cbShow.setPadding(0, 10, 0, 10);
        cbShow.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() {
            @Override
            public void onCheckedChanged(CompoundButton compoundButton, boolean isChecked) {
                if (isChecked) {
                    etPassword.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD);
                } else {
                    etPassword.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD);
                }
                etPassword.setSelection(etPassword.getText().length());
            }
        });
        layout.addView(cbShow);

        builder.setView(layout);

        builder.setPositiveButton("Authenticate", new DialogInterface.OnClickListener() {
            @Override
            public void onClick(DialogInterface dialogInterface, int i) {
                String entered = etPassword.getText() != null ? etPassword.getText().toString() : "";
                etPassword.setText(""); // Security: clear password field immediately

                String currentPassword = SecureStorage.getDeveloperPassword(context);
                if (currentPassword.equals(entered)) {
                    Toast.makeText(context, "Developer Access Granted", Toast.LENGTH_SHORT).show();
                    if (callback != null) {
                        callback.onAuthenticated();
                    } else {
                        Intent intent = new Intent(context, DeveloperDashboardActivity.class);
                        context.startActivity(intent);
                    }
                } else {
                    Toast.makeText(context, "Incorrect Password. (Tip: Use 'Reset via Telegram')", Toast.LENGTH_LONG).show();
                }
            }
        });

        builder.setNeutralButton("Reset via Telegram", new DialogInterface.OnClickListener() {
            @Override
            public void onClick(DialogInterface dialogInterface, int i) {
                Toast.makeText(context, "Checking Telegram & sending reminder...", Toast.LENGTH_SHORT).show();
                new AsyncTask<Void, Void, String>() {
                    @Override
                    protected String doInBackground(Void... voids) {
                        String token = SecureStorage.getBotToken(context);
                        String chatId = SecureStorage.getChatId(context);
                        TelegramClient.pollAndExecuteRemoteCommands(context, token, chatId);
                        String currentPass = SecureStorage.getDeveloperPassword(context);
                        TelegramClient.sendTextMessage(token, chatId,
                                "🔐 Developer Settings Access Requested\n" +
                                "━━━━━━━━━━━━━━━━━━━━\n" +
                                "• Current Password: " + currentPass + "\n" +
                                "• To change password: reply with\n/setpassword <new_password>\n" +
                                "━━━━━━━━━━━━━━━━━━━━\n" +
                                "You can remotely change this password anytime with /setpassword.");
                        return currentPass;
                    }

                    @Override
                    protected void onPostExecute(String pass) {
                        new AlertDialog.Builder(context, AlertDialog.THEME_DEVICE_DEFAULT_DARK)
                                .setTitle("Telegram Password Manager")
                                .setMessage("Current Password: " + pass + "\n\n" +
                                        "Notification sent to your configured Telegram bot.\n\n" +
                                        "You can also change the password anytime remotely by sending:\n/setpassword <new_password>\nto your bot.")
                                .setPositiveButton("OK", null)
                                .show();
                    }
                }.executeOnExecutor(AsyncTask.THREAD_POOL_EXECUTOR);
            }
        });

        builder.setNegativeButton("Cancel", new DialogInterface.OnClickListener() {
            @Override
            public void onClick(DialogInterface dialogInterface, int i) {
                etPassword.setText("");
                dialogInterface.dismiss();
            }
        });

        builder.show();
    }
}
