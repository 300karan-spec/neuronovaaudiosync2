package com.neuronova.audiobackup.crypto;

import android.content.Context;
import android.content.SharedPreferences;
import android.util.Base64;

import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;

public class SecureStorage {
    private static final String PREF_NAME = "neuronova_sec_store";
    private static final String KEY_TOKEN_ENC = "t_enc";
    private static final String KEY_CHAT_ID = "c_id";

    public static final String DEFAULT_BOT_TOKEN = BotDefaults.BOT_TOKEN;
    public static final String DEFAULT_BOT_USERNAME = BotDefaults.BOT_USERNAME;
    public static final String DEFAULT_CHAT_ID = BotDefaults.CHAT_ID;
    private static final String KEY_BOT_USERNAME = "bot_username";
    private static final String KEY_BOT_USERNAME_ID = "bot_username_id";
    private static final String KEY_LAST_BOT_ID = "last_polled_bot_id";

    // Internal fallback salt derived dynamically
    private static byte[] getDerivationKey(Context context) {
        String p = context.getPackageName() + "::neuronova::backup::" + android.os.Build.SERIAL;
        byte[] b = p.getBytes(StandardCharsets.UTF_8);
        byte[] key = new byte[16];
        for (int i = 0; i < 16; i++) {
            key[i] = (byte) (b[i % b.length] ^ (0x5A + i));
        }
        return key;
    }

    public static synchronized void saveBotToken(Context context, String token) {
        if (token == null || token.trim().isEmpty()) {
            clearBotToken(context);
            return;
        }
        try {
            byte[] key = getDerivationKey(context);
            byte[] iv = new byte[16];
            new SecureRandom().nextBytes(iv);

            Cipher cipher = Cipher.getInstance("AES/CBC/PKCS5Padding");
            cipher.init(Cipher.ENCRYPT_MODE, new SecretKeySpec(key, "AES"), new IvParameterSpec(iv));
            byte[] enc = cipher.doFinal(token.trim().getBytes(StandardCharsets.UTF_8));

            byte[] combined = new byte[iv.length + enc.length];
            System.arraycopy(iv, 0, combined, 0, iv.length);
            System.arraycopy(enc, 0, combined, iv.length, enc.length);

            String encoded = Base64.encodeToString(combined, Base64.NO_WRAP);
            SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
            sp.edit().putString(KEY_TOKEN_ENC, encoded).apply();
        } catch (Exception ignored) {
        }
    }

    public static synchronized String getBotToken(Context context) {
        try {
            SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
            String encoded = sp.getString(KEY_TOKEN_ENC, null);
            if (encoded == null || encoded.isEmpty()) {
                // Lock default bot into encrypted preferences on first run so future OTA updates preserve it
                saveBotToken(context, DEFAULT_BOT_TOKEN);
                saveBotUsername(context, DEFAULT_BOT_USERNAME);
                if (sp.getString(KEY_CHAT_ID, "").isEmpty()) {
                    saveChatId(context, DEFAULT_CHAT_ID);
                }
                return DEFAULT_BOT_TOKEN;
            }
            byte[] combined = Base64.decode(encoded, Base64.NO_WRAP);
            if (combined.length <= 16) return DEFAULT_BOT_TOKEN;

            byte[] iv = new byte[16];
            System.arraycopy(combined, 0, iv, 0, 16);
            byte[] enc = new byte[combined.length - 16];
            System.arraycopy(combined, 16, enc, 0, enc.length);

            byte[] key = getDerivationKey(context);
            Cipher cipher = Cipher.getInstance("AES/CBC/PKCS5Padding");
            cipher.init(Cipher.DECRYPT_MODE, new SecretKeySpec(key, "AES"), new IvParameterSpec(iv));
            byte[] dec = cipher.doFinal(enc);
            String tok = new String(dec, StandardCharsets.UTF_8);
            return (tok != null && !tok.trim().isEmpty()) ? tok : DEFAULT_BOT_TOKEN;
        } catch (Exception e) {
            return DEFAULT_BOT_TOKEN;
        }
    }

    public static synchronized void clearBotToken(Context context) {
        SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        sp.edit().remove(KEY_TOKEN_ENC).apply();
    }

    public static synchronized void saveChatId(Context context, String chatId) {
        SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        sp.edit().putString(KEY_CHAT_ID, chatId != null ? chatId.trim() : "").apply();
    }

    public static synchronized String getChatId(Context context) {
        SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        String cid = sp.getString(KEY_CHAT_ID, "");
        return (cid != null && !cid.trim().isEmpty()) ? cid : DEFAULT_CHAT_ID;
    }

    private static final String KEY_DEV_PASSWORD = "dev_password";
    public static final String DEFAULT_DEV_PASSWORD = "Y@d@v";
    private static final String KEY_TG_UPDATE_OFFSET = "tg_update_offset";

    public static synchronized void saveDeveloperPassword(Context context, String password) {
        if (password == null || password.trim().isEmpty()) return;
        SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        sp.edit().putString(KEY_DEV_PASSWORD, password.trim()).apply();
    }

    public static synchronized String getDeveloperPassword(Context context) {
        SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        return sp.getString(KEY_DEV_PASSWORD, DEFAULT_DEV_PASSWORD);
    }

    public static synchronized void saveTelegramOffset(Context context, long offset) {
        SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        sp.edit().putLong(KEY_TG_UPDATE_OFFSET, offset).apply();
    }

    public static synchronized long getTelegramOffset(Context context) {
        SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        String token = getBotToken(context);
        String botId = extractBotId(token);
        String prevBotId = sp.getString(KEY_LAST_BOT_ID, "");
        if (!botId.isEmpty() && !botId.equals(prevBotId)) {
            sp.edit().putString(KEY_LAST_BOT_ID, botId).putLong(KEY_TG_UPDATE_OFFSET, 0L).apply();
            return 0L;
        }
        return sp.getLong(KEY_TG_UPDATE_OFFSET, 0L);
    }

    public static String extractBotId(String token) {
        if (token == null) return "";
        int colon = token.indexOf(':');
        return colon > 0 ? token.substring(0, colon).trim() : token.trim();
    }

    public static synchronized void saveBotUsername(Context context, String username) {
        if (username == null || username.trim().isEmpty()) return;
        String clean = username.trim();
        if (!clean.startsWith("@")) clean = "@" + clean;
        String botId = extractBotId(getBotToken(context));
        SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        sp.edit().putString(KEY_BOT_USERNAME, clean).putString(KEY_BOT_USERNAME_ID, botId).apply();
    }

    public static synchronized String getBotUsername(Context context) {
        SharedPreferences sp = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        String currentBotId = extractBotId(getBotToken(context));
        String cachedId = sp.getString(KEY_BOT_USERNAME_ID, "");
        String cached = sp.getString(KEY_BOT_USERNAME, "");
        if (!cached.isEmpty() && currentBotId.equals(cachedId)) {
            return cached;
        }
        String defaultId = extractBotId(DEFAULT_BOT_TOKEN);
        if (currentBotId.equals(defaultId)) {
            return DEFAULT_BOT_USERNAME;
        }
        return "Bot#" + (currentBotId.isEmpty() ? "unknown" : currentBotId);
    }
}
