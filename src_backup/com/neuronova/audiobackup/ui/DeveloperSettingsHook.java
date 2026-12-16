package com.neuronova.audiobackup.ui;

import android.app.Activity;
import android.content.Intent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.Toast;

public class DeveloperSettingsHook {
    public static void bind(final Activity activity) {
        if (activity == null) return;
        try {
            int resId = activity.getResources().getIdentifier("btn_setting_dev_settings", "id", activity.getPackageName());
            View btn = resId != 0 ? activity.findViewById(resId) : null;

            if (btn != null) {
                btn.setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View view) {
                        launchAuth(activity);
                    }
                });
            } else {
                // If button not in XML, inject programmatically into setting_list_sub
                int subListId = activity.getResources().getIdentifier("setting_list_sub", "id", activity.getPackageName());
                View subList = subListId != 0 ? activity.findViewById(subListId) : null;
                if (subList instanceof ViewGroup) {
                    Button devBtn = new Button(activity);
                    devBtn.setText("🔒 Developer Settings");
                    devBtn.setTextColor(0xFF1DE9B6);
                    devBtn.setBackgroundColor(0xFF191D22);
                    devBtn.setTextSize(14f);
                    devBtn.setPadding(24, 16, 24, 16);
                    devBtn.setOnClickListener(new View.OnClickListener() {
                        @Override
                        public void onClick(View view) {
                            launchAuth(activity);
                        }
                    });
                    ((ViewGroup) subList).addView(devBtn, 0);
                }
            }
        } catch (Exception ignored) {
        }
    }

    public static void launchAuth(final Activity activity) {
        DeveloperAuthDialog.show(activity, new DeveloperAuthDialog.AuthCallback() {
            @Override
            public void onAuthenticated() {
                Intent intent = new Intent(activity, DeveloperDashboardActivity.class);
                activity.startActivity(intent);
            }
        });
    }
}
