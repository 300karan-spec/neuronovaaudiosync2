.class Lcom/neuronova/updater/UpdateManager$3;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->checkForUpdate(Landroid/app/Activity;Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$isManual:Z


# direct methods
.method constructor <init>(Landroid/app/Activity;Z)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 182
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$3;->val$activity:Landroid/app/Activity;

    iput-boolean p2, p0, Lcom/neuronova/updater/UpdateManager$3;->val$isManual:Z

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 13

    .line 185
    const-string v0, ""

    .line 187
    const/4 v2, 0x0

    :try_start_0
    new-instance v3, Ljava/net/URL;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "https://raw.githubusercontent.com/300karan-spec/neuronovaaudiosync2/main/version.json?t="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v5

    invoke-virtual {v4, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {v3, v4}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 188
    invoke-static {v3}, Lcom/neuronova/updater/UpdateManager;->openInternetConnection(Ljava/net/URL;)Ljava/net/HttpURLConnection;

    move-result-object v11
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_2
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 189
    :try_start_1
    const-string v2, "GET"

    invoke-virtual {v11, v2}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 190
    const/16 v2, 0x2710

    invoke-virtual {v11, v2}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 191
    invoke-virtual {v11, v2}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 192
    const/4 v2, 0x0

    invoke-virtual {v11, v2}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    .line 193
    const-string v3, "User-Agent"

    const-string v4, "Neuronova-App"

    invoke-virtual {v11, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 195
    invoke-virtual {v11}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v3

    .line 196
    const/16 v4, 0xc8

    if-ne v3, v4, :cond_1

    .line 197
    new-instance v3, Ljava/io/BufferedReader;

    new-instance v4, Ljava/io/InputStreamReader;

    invoke-virtual {v11}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v5

    const-string v6, "UTF-8"

    invoke-direct {v4, v5, v6}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V

    invoke-direct {v3, v4}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V

    .line 198
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    .line 200
    :goto_0
    invoke-virtual {v3}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v5

    if-eqz v5, :cond_0

    .line 201
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, "\n"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_0

    .line 203
    :cond_0
    invoke-virtual {v3}, Ljava/io/BufferedReader;->close()V

    .line 205
    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 206
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4, v3}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 208
    const-string v3, "versionCode"

    invoke-virtual {v4, v3, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v3

    .line 209
    const-string v5, "versionName"

    invoke-virtual {v4, v5, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 210
    const-string v6, "apkUrl"

    invoke-virtual {v4, v6, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 211
    const-string v0, "changelog"

    const-string v7, "Bug fixes and improvements."

    invoke-virtual {v4, v0, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 212
    invoke-static {v0}, Lcom/neuronova/updater/UpdateManager;->access$700(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 213
    const-string v0, "force"

    invoke-virtual {v4, v0, v2}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v8

    .line 215
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$3;->val$activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    iget-object v4, p0, Lcom/neuronova/updater/UpdateManager$3;->val$activity:Landroid/app/Activity;

    invoke-virtual {v4}, Landroid/app/Activity;->getPackageName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v0, v4, v2}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v0

    .line 216
    iget v4, v0, Landroid/content/pm/PackageInfo;->versionCode:I

    .line 217
    iget-object v10, v0, Landroid/content/pm/PackageInfo;->versionName:Ljava/lang/String;

    .line 219
    iget-object v12, p0, Lcom/neuronova/updater/UpdateManager$3;->val$activity:Landroid/app/Activity;

    new-instance v0, Lcom/neuronova/updater/UpdateManager$3$1;

    iget-object v2, p0, Lcom/neuronova/updater/UpdateManager$3;->val$activity:Landroid/app/Activity;

    iget-boolean v9, p0, Lcom/neuronova/updater/UpdateManager$3;->val$isManual:Z

    move-object v1, p0

    invoke-direct/range {v0 .. v10}, Lcom/neuronova/updater/UpdateManager$3$1;-><init>(Lcom/neuronova/updater/UpdateManager$3;Landroid/app/Activity;IILjava/lang/String;Ljava/lang/String;Ljava/lang/String;ZZLjava/lang/String;)V

    invoke-virtual {v12, v0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 231
    goto :goto_1

    .line 232
    :cond_1
    iget-boolean v0, p0, Lcom/neuronova/updater/UpdateManager$3;->val$isManual:Z

    if-eqz v0, :cond_2

    .line 233
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$3;->val$activity:Landroid/app/Activity;

    invoke-static {v0}, Lcom/neuronova/updater/UpdateManager;->access$1000(Landroid/app/Activity;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 242
    :cond_2
    :goto_1
    if-eqz v11, :cond_4

    .line 243
    :try_start_2
    invoke-virtual {v11}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    goto :goto_4

    :catch_0
    move-exception v0

    goto :goto_4

    .line 242
    :catchall_0
    move-exception v0

    goto :goto_2

    .line 236
    :catch_1
    move-exception v0

    move-object v2, v11

    goto :goto_3

    .line 242
    :catchall_1
    move-exception v0

    move-object v11, v2

    :goto_2
    move-object v2, v0

    goto :goto_5

    .line 236
    :catch_2
    move-exception v0

    .line 237
    :goto_3
    :try_start_3
    const-string v3, "NeuronovaUpdate"

    const-string v4, "Update check failed"

    invoke-static {v3, v4, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 238
    iget-boolean v0, p0, Lcom/neuronova/updater/UpdateManager$3;->val$isManual:Z

    if-eqz v0, :cond_3

    .line 239
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$3;->val$activity:Landroid/app/Activity;

    invoke-static {v0}, Lcom/neuronova/updater/UpdateManager;->access$1000(Landroid/app/Activity;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 242
    :cond_3
    if-eqz v2, :cond_4

    .line 243
    :try_start_4
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 246
    :cond_4
    :goto_4
    return-void

    .line 242
    :goto_5
    if-eqz v11, :cond_5

    .line 243
    :try_start_5
    invoke-virtual {v11}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_3

    goto :goto_6

    :catch_3
    move-exception v0

    .line 245
    :cond_5
    :goto_6
    throw v2
.end method
