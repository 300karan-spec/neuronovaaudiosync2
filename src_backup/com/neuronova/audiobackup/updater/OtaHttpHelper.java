package com.neuronova.audiobackup.updater;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.os.Build;
import android.util.Log;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.lang.reflect.Method;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;

public class OtaHttpHelper {
    private static final String TAG = "NeuronovaUpdate";
    private static final String REPO = "300karan-spec/neuronovaaudiosync2";
    private static volatile Context sAppContext;

    public static void init(Context context) {
        if (context != null) {
            sAppContext = context.getApplicationContext();
        }
    }

    private static Context resolveContext() {
        if (sAppContext != null) return sAppContext;
        try {
            Class<?> atClass = Class.forName("android.app.ActivityThread");
            Method currentApp = atClass.getMethod("currentApplication");
            Object app = currentApp.invoke(null);
            if (app instanceof Context) {
                sAppContext = ((Context) app).getApplicationContext();
                return sAppContext;
            }
        } catch (Throwable ignored) {
        }
        return null;
    }

    public static HttpURLConnection openInternetConnection(URL url) throws IOException {
        Network validatedNet = findValidatedInternetNetwork();
        if (validatedNet != null) {
            try {
                return (HttpURLConnection) validatedNet.openConnection(url);
            } catch (Throwable t) {
                Log.w(TAG, "Validated network openConnection failed: " + t.getMessage());
            }
        }
        try {
            Class<?> binderCls = Class.forName("com.emakefun.robot.media.WifiNetworkBinder");
            Method getInternet = binderCls.getMethod("getInternetNetwork");
            Object netObj = getInternet.invoke(null);
            if (netObj instanceof Network && hasValidatedInternet((Network) netObj)) {
                return (HttpURLConnection) ((Network) netObj).openConnection(url);
            }
        } catch (Throwable ignored) {
        }
        return (HttpURLConnection) url.openConnection();
    }

    private static Network findValidatedInternetNetwork() {
        Context ctx = resolveContext();
        if (ctx == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
            return null;
        }
        try {
            ConnectivityManager cm = (ConnectivityManager) ctx.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm == null) return null;

            Network active = cm.getActiveNetwork();
            if (active != null && hasValidatedInternet(cm, active)) {
                return active;
            }

            Network[] all = cm.getAllNetworks();
            if (all != null) {
                Network cellularFallback = null;
                for (Network n : all) {
                    if (n == null || !hasValidatedInternet(cm, n)) continue;
                    NetworkCapabilities caps = cm.getNetworkCapabilities(n);
                    if (caps != null && caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)) {
                        return n;
                    }
                    if (cellularFallback == null) {
                        cellularFallback = n;
                    }
                }
                return cellularFallback;
            }
        } catch (Throwable t) {
            Log.w(TAG, "Network lookup failed: " + t.getMessage());
        }
        return null;
    }

    private static boolean hasValidatedInternet(Network network) {
        Context ctx = resolveContext();
        if (ctx == null || network == null) return false;
        ConnectivityManager cm = (ConnectivityManager) ctx.getSystemService(Context.CONNECTIVITY_SERVICE);
        return cm != null && hasValidatedInternet(cm, network);
    }

    private static boolean hasValidatedInternet(ConnectivityManager cm, Network network) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M || cm == null || network == null) {
            return true;
        }
        try {
            NetworkCapabilities caps = cm.getNetworkCapabilities(network);
            return caps != null
                    && caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                    && caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED);
        } catch (Throwable ignored) {
            return false;
        }
    }

    public static String fetchVersionJson() {
        long now = System.currentTimeMillis();
        String[] urls = new String[] {
                "https://raw.githubusercontent.com/" + REPO + "/main/version.json?t=" + now,
                "https://api.github.com/repos/" + REPO + "/contents/version.json",
                "https://github.com/" + REPO + "/raw/main/version.json?t=" + now,
                "https://cdn.jsdelivr.net/gh/" + REPO + "@main/version.json?t=" + now
        };

        for (String u : urls) {
            boolean isApi = u.contains("api.github.com");
            // Try preferred validated network first, then default OS routing if different
            String body = tryFetchUrl(u, isApi, true);
            if (body == null) {
                body = tryFetchUrl(u, isApi, false);
            }
            if (body != null) {
                return body;
            }
        }
        return null;
    }

    private static String tryFetchUrl(String urlStr, boolean isGithubApi, boolean preferValidatedNet) {
        HttpURLConnection conn = null;
        try {
            URL url = new URL(urlStr);
            conn = preferValidatedNet
                    ? openInternetConnection(url)
                    : (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(10000);
            conn.setUseCaches(false);
            conn.setInstanceFollowRedirects(true);
            conn.setRequestProperty("User-Agent", "Neuronova-App");
            if (isGithubApi) {
                conn.setRequestProperty("Accept", "application/vnd.github.raw");
            }

            int code = conn.getResponseCode();
            if (code == 200) {
                BufferedReader br = new BufferedReader(new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8));
                StringBuilder sb = new StringBuilder();
                String line;
                while ((line = br.readLine()) != null) {
                    sb.append(line).append('\n');
                }
                br.close();
                String txt = sb.toString().trim();
                JSONObject obj = new JSONObject(txt);
                if (obj.optInt("versionCode", 0) > 0) {
                    Log.i(TAG, "Fetched version.json from " + url.getHost());
                    return txt;
                }
            } else {
                Log.w(TAG, "Mirror HTTP " + code + " for " + urlStr);
            }
        } catch (Throwable t) {
            Log.w(TAG, "Mirror failed (" + urlStr + "): " + t.getClass().getSimpleName() + ": " + t.getMessage());
        } finally {
            if (conn != null) {
                try {
                    conn.disconnect();
                } catch (Throwable ignored) {
                }
            }
        }
        return null;
    }
}
