.class Lcom/neuronova/updater/UpdateManager$4;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->checkInBackground(Landroid/content/Context;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$context:Landroid/content/Context;


# direct methods
.method constructor <init>(Landroid/content/Context;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 260
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$4;->val$context:Landroid/content/Context;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 8

    .line 263
    const-string v0, ""

    .line 265
    const/4 v1, 0x0

    :try_start_0
    const/4 v2, 0x0

    iget-object v3, p0, Lcom/neuronova/updater/UpdateManager$4;->val$context:Landroid/content/Context;

    invoke-static {v3}, Lcom/neuronova/audiobackup/updater/OtaHttpHelper;->init(Landroid/content/Context;)V

    invoke-static {}, Lcom/neuronova/audiobackup/updater/OtaHttpHelper;->fetchVersionJson()Ljava/lang/String;

    move-result-object v4

    if-eqz v4, :cond_1

    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3, v4}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 284
    const-string v4, "versionCode"

    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v4

    .line 285
    const-string v5, "versionName"

    invoke-virtual {v3, v5, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 286
    const-string v6, "apkUrl"

    invoke-virtual {v3, v6, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 287
    const-string v6, "changelog"

    const-string v7, "Bug fixes and improvements."

    invoke-virtual {v3, v6, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 288
    invoke-static {v3}, Lcom/neuronova/updater/UpdateManager;->access$700(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 290
    iget-object v6, p0, Lcom/neuronova/updater/UpdateManager$4;->val$context:Landroid/content/Context;

    invoke-virtual {v6}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v6

    iget-object v7, p0, Lcom/neuronova/updater/UpdateManager$4;->val$context:Landroid/content/Context;

    invoke-virtual {v7}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7, v2}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v2

    .line 291
    iget v2, v2, Landroid/content/pm/PackageInfo;->versionCode:I

    if-le v4, v2, :cond_1

    .line 292
    iget-object v2, p0, Lcom/neuronova/updater/UpdateManager$4;->val$context:Landroid/content/Context;

    invoke-static {v2, v5, v0, v3}, Lcom/neuronova/updater/UpdateManager;->postUpdateNotification(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 298
    :cond_1
    if-eqz v1, :cond_2

    .line 299
    :try_start_1
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    goto :goto_1

    :catch_0
    move-exception v0

    goto :goto_1

    .line 298
    :catchall_0
    move-exception v0

    goto :goto_2

    .line 295
    :catch_1
    move-exception v0

    .line 296
    :try_start_2
    const-string v2, "NeuronovaUpdate"

    const-string v3, "Background check failed"

    invoke-static {v2, v3, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 298
    if-eqz v1, :cond_2

    .line 299
    :try_start_3
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0

    .line 302
    :cond_2
    :goto_1
    return-void

    .line 298
    :goto_2
    if-eqz v1, :cond_3

    .line 299
    :try_start_4
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_2

    goto :goto_3

    :catch_2
    move-exception v1

    .line 301
    :cond_3
    :goto_3
    throw v0
.end method
