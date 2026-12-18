.class public Lcom/neuronova/updater/UpdateManager;
.super Ljava/lang/Object;
.source "UpdateManager.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/neuronova/updater/UpdateManager$CyberProgressBar;
    }
.end annotation


# static fields
.field private static final CHANNEL_ID:Ljava/lang/String; = "neuronova_updates"

.field private static final JOB_ID:I = 0x26ad

.field private static final NOTIFICATION_ID:I = 0x26ae

.field public static final RES_BTN_CYBER_ACTION:I = 0x7f07017f

.field public static final RES_DIALOG_CYBER_FRAME:I = 0x7f07017d

.field public static final RES_IC_DIALOG_GEAR:I = 0x7f07017e

.field private static final TAG:Ljava/lang/String; = "NeuronovaUpdate"

.field private static sActiveDownloadDialog:Landroid/app/AlertDialog;

.field private static sActiveProgressBar:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

.field private static sActiveTvMb:Landroid/widget/TextView;

.field private static sActiveTvSpeed:Landroid/widget/TextView;

.field private static sCurrentActivityRef:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Landroid/app/Activity;",
            ">;"
        }
    .end annotation
.end field

.field private static sCurrentApkFile:Ljava/io/File;

.field private static sCurrentApkUrl:Ljava/lang/String;

.field private static sCurrentExpectedVersionCode:I

.field private static sCurrentForce:Z

.field private static sCurrentVersionName:Ljava/lang/String;

.field public static volatile sDownloadInProgress:Z

.field private static sDownloadThread:Ljava/lang/Thread;

.field private static sDownloadedBytes:J

.field private static volatile sIsCancelled:Z

.field private static sLastStartupCheckTime:J

.field private static sLiveSpeedMb:F

.field private static final sMainHandler:Landroid/os/Handler;

.field private static sTotalBytes:J

.field public static volatile sUpdateReadyToInstall:Z


# direct methods
.method static constructor <clinit>()V
    .locals 4

    .line 73
    const/4 v0, 0x0

    sput-boolean v0, Lcom/neuronova/updater/UpdateManager;->sDownloadInProgress:Z

    .line 74
    sput-boolean v0, Lcom/neuronova/updater/UpdateManager;->sUpdateReadyToInstall:Z

    .line 75
    sput-boolean v0, Lcom/neuronova/updater/UpdateManager;->sIsCancelled:Z

    .line 76
    const/4 v1, 0x0

    sput-object v1, Lcom/neuronova/updater/UpdateManager;->sDownloadThread:Ljava/lang/Thread;

    .line 78
    const-string v2, ""

    sput-object v2, Lcom/neuronova/updater/UpdateManager;->sCurrentApkUrl:Ljava/lang/String;

    .line 79
    sput-object v2, Lcom/neuronova/updater/UpdateManager;->sCurrentVersionName:Ljava/lang/String;

    .line 80
    sput v0, Lcom/neuronova/updater/UpdateManager;->sCurrentExpectedVersionCode:I

    .line 81
    sput-boolean v0, Lcom/neuronova/updater/UpdateManager;->sCurrentForce:Z

    .line 82
    sput-object v1, Lcom/neuronova/updater/UpdateManager;->sCurrentApkFile:Ljava/io/File;

    .line 84
    const-wide/16 v2, 0x0

    sput-wide v2, Lcom/neuronova/updater/UpdateManager;->sTotalBytes:J

    .line 85
    sput-wide v2, Lcom/neuronova/updater/UpdateManager;->sDownloadedBytes:J

    .line 86
    const/4 v0, 0x0

    sput v0, Lcom/neuronova/updater/UpdateManager;->sLiveSpeedMb:F

    .line 88
    sput-object v1, Lcom/neuronova/updater/UpdateManager;->sCurrentActivityRef:Ljava/lang/ref/WeakReference;

    .line 89
    sput-object v1, Lcom/neuronova/updater/UpdateManager;->sActiveDownloadDialog:Landroid/app/AlertDialog;

    .line 90
    sput-object v1, Lcom/neuronova/updater/UpdateManager;->sActiveProgressBar:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    .line 91
    sput-object v1, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    .line 92
    sput-object v1, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    .line 94
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    sput-object v0, Lcom/neuronova/updater/UpdateManager;->sMainHandler:Landroid/os/Handler;

    .line 119
    sput-wide v2, Lcom/neuronova/updater/UpdateManager;->sLastStartupCheckTime:J

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 61
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$000()Ljava/lang/String;
    .locals 1

    .line 61
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sCurrentApkUrl:Ljava/lang/String;

    return-object v0
.end method

.method static synthetic access$100()Ljava/lang/String;
    .locals 1

    .line 61
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sCurrentVersionName:Ljava/lang/String;

    return-object v0
.end method

.method static synthetic access$1000(Landroid/app/Activity;)V
    .locals 0

    .line 61
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->showThemedError(Landroid/app/Activity;)V

    return-void
.end method

.method static synthetic access$1100(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V
    .locals 0

    .line 61
    invoke-static {p0, p1, p2, p3, p4}, Lcom/neuronova/updater/UpdateManager;->startFastCyberDownload(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V

    return-void
.end method

.method static synthetic access$1200()Z
    .locals 1

    .line 61
    sget-boolean v0, Lcom/neuronova/updater/UpdateManager;->sIsCancelled:Z

    return v0
.end method

.method static synthetic access$1202(Z)Z
    .locals 0

    .line 61
    sput-boolean p0, Lcom/neuronova/updater/UpdateManager;->sIsCancelled:Z

    return p0
.end method

.method static synthetic access$1300(Landroid/content/Context;)V
    .locals 0

    .line 61
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->cancelOngoingNotification(Landroid/content/Context;)V

    return-void
.end method

.method static synthetic access$1400()Landroid/app/AlertDialog;
    .locals 1

    .line 61
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sActiveDownloadDialog:Landroid/app/AlertDialog;

    return-object v0
.end method

.method static synthetic access$1402(Landroid/app/AlertDialog;)Landroid/app/AlertDialog;
    .locals 0

    .line 61
    sput-object p0, Lcom/neuronova/updater/UpdateManager;->sActiveDownloadDialog:Landroid/app/AlertDialog;

    return-object p0
.end method

.method static synthetic access$1500()Lcom/neuronova/updater/UpdateManager$CyberProgressBar;
    .locals 1

    .line 61
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sActiveProgressBar:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    return-object v0
.end method

.method static synthetic access$1502(Lcom/neuronova/updater/UpdateManager$CyberProgressBar;)Lcom/neuronova/updater/UpdateManager$CyberProgressBar;
    .locals 0

    .line 61
    sput-object p0, Lcom/neuronova/updater/UpdateManager;->sActiveProgressBar:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    return-object p0
.end method

.method static synthetic access$1600()Landroid/widget/TextView;
    .locals 1

    .line 61
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    return-object v0
.end method

.method static synthetic access$1602(Landroid/widget/TextView;)Landroid/widget/TextView;
    .locals 0

    .line 61
    sput-object p0, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    return-object p0
.end method

.method static synthetic access$1700()Landroid/widget/TextView;
    .locals 1

    .line 61
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    return-object v0
.end method

.method static synthetic access$1702(Landroid/widget/TextView;)Landroid/widget/TextView;
    .locals 0

    .line 61
    sput-object p0, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    return-object p0
.end method

.method static synthetic access$1800()J
    .locals 2

    .line 61
    sget-wide v0, Lcom/neuronova/updater/UpdateManager;->sTotalBytes:J

    return-wide v0
.end method

.method static synthetic access$1802(J)J
    .locals 0

    .line 61
    sput-wide p0, Lcom/neuronova/updater/UpdateManager;->sTotalBytes:J

    return-wide p0
.end method

.method static synthetic access$1902(J)J
    .locals 0

    .line 61
    sput-wide p0, Lcom/neuronova/updater/UpdateManager;->sDownloadedBytes:J

    return-wide p0
.end method

.method static synthetic access$200()I
    .locals 1

    .line 61
    sget v0, Lcom/neuronova/updater/UpdateManager;->sCurrentExpectedVersionCode:I

    return v0
.end method

.method static synthetic access$2000()F
    .locals 1

    .line 61
    sget v0, Lcom/neuronova/updater/UpdateManager;->sLiveSpeedMb:F

    return v0
.end method

.method static synthetic access$2002(F)F
    .locals 0

    .line 61
    sput p0, Lcom/neuronova/updater/UpdateManager;->sLiveSpeedMb:F

    return p0
.end method

.method static synthetic access$2100()Landroid/os/Handler;
    .locals 1

    .line 61
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sMainHandler:Landroid/os/Handler;

    return-object v0
.end method

.method static synthetic access$2200(Landroid/content/Context;IJJ)V
    .locals 0

    .line 61
    invoke-static/range {p0 .. p5}, Lcom/neuronova/updater/UpdateManager;->updateDownloadNotification(Landroid/content/Context;IJJ)V

    return-void
.end method

.method static synthetic access$2300(Landroid/content/Context;Ljava/io/File;I)Z
    .locals 0

    .line 61
    invoke-static {p0, p1, p2}, Lcom/neuronova/updater/UpdateManager;->verifyDownloadedApk(Landroid/content/Context;Ljava/io/File;I)Z

    move-result p0

    return p0
.end method

.method static synthetic access$2400(Landroid/content/Context;Ljava/io/File;Ljava/lang/String;)V
    .locals 0

    .line 61
    invoke-static {p0, p1, p2}, Lcom/neuronova/updater/UpdateManager;->postInstallReadyNotification(Landroid/content/Context;Ljava/io/File;Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$2500()Ljava/lang/ref/WeakReference;
    .locals 1

    .line 61
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sCurrentActivityRef:Ljava/lang/ref/WeakReference;

    return-object v0
.end method

.method static synthetic access$2600(Landroid/app/Activity;)V
    .locals 0

    .line 61
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->showDownloadFailedDialog(Landroid/app/Activity;)V

    return-void
.end method

.method static synthetic access$2700(Landroid/content/Context;)Landroid/widget/LinearLayout;
    .locals 0

    .line 61
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->createCyberDialogRoot(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$2800(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;
    .locals 0

    .line 61
    invoke-static {p0, p1, p2}, Lcom/neuronova/updater/UpdateManager;->createCyberHeader(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$2900(Landroid/content/Context;I)I
    .locals 0

    .line 61
    invoke-static {p0, p1}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result p0

    return p0
.end method

.method static synthetic access$300()Z
    .locals 1

    .line 61
    sget-boolean v0, Lcom/neuronova/updater/UpdateManager;->sCurrentForce:Z

    return v0
.end method

.method static synthetic access$3000(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;
    .locals 0

    .line 61
    invoke-static {p0, p1, p2}, Lcom/neuronova/updater/UpdateManager;->createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$3100(Landroid/app/AlertDialog;)V
    .locals 0

    .line 61
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->styleAndShowDialog(Landroid/app/AlertDialog;)V

    return-void
.end method

.method static synthetic access$400(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V
    .locals 0

    .line 61
    invoke-static {p0, p1, p2, p3, p4}, Lcom/neuronova/updater/UpdateManager;->showFastCyberDownloadDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V

    return-void
.end method

.method static synthetic access$500()Ljava/io/File;
    .locals 1

    .line 61
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sCurrentApkFile:Ljava/io/File;

    return-object v0
.end method

.method static synthetic access$600(Landroid/app/Activity;Ljava/lang/String;Ljava/io/File;)V
    .locals 0

    .line 61
    invoke-static {p0, p1, p2}, Lcom/neuronova/updater/UpdateManager;->showUpdateReadyDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/io/File;)V

    return-void
.end method

.method static synthetic access$700(Ljava/lang/String;)Ljava/lang/String;
    .locals 0

    .line 61
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->sanitizeLog(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$800(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZI)V
    .locals 0

    .line 61
    invoke-static/range {p0 .. p5}, Lcom/neuronova/updater/UpdateManager;->showThemedUpdateDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZI)V

    return-void
.end method

.method static synthetic access$900(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 0

    .line 61
    invoke-static {p0, p1}, Lcom/neuronova/updater/UpdateManager;->showThemedUpToDateDialog(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method private static cancelOngoingNotification(Landroid/content/Context;)V
    .locals 1

    .line 433
    const-string v0, "notification"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/app/NotificationManager;

    .line 434
    if-eqz p0, :cond_0

    .line 435
    const/16 v0, 0x26ae

    invoke-virtual {p0, v0}, Landroid/app/NotificationManager;->cancel(I)V

    .line 437
    :cond_0
    return-void
.end method

.method public static checkForUpdate(Landroid/app/Activity;Z)V
    .locals 2

    .line 153
    if-eqz p0, :cond_4

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 154
    :cond_0
    new-instance v0, Ljava/lang/ref/WeakReference;

    invoke-direct {v0, p0}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    sput-object v0, Lcom/neuronova/updater/UpdateManager;->sCurrentActivityRef:Ljava/lang/ref/WeakReference;

    .line 157
    sget-boolean v0, Lcom/neuronova/updater/UpdateManager;->sDownloadInProgress:Z

    if-eqz v0, :cond_1

    .line 158
    new-instance p1, Lcom/neuronova/updater/UpdateManager$1;

    invoke-direct {p1, p0}, Lcom/neuronova/updater/UpdateManager$1;-><init>(Landroid/app/Activity;)V

    invoke-virtual {p0, p1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 164
    return-void

    .line 168
    :cond_1
    sget-boolean v0, Lcom/neuronova/updater/UpdateManager;->sUpdateReadyToInstall:Z

    if-eqz v0, :cond_2

    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sCurrentApkFile:Ljava/io/File;

    if-eqz v0, :cond_2

    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sCurrentApkFile:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_2

    .line 169
    new-instance p1, Lcom/neuronova/updater/UpdateManager$2;

    invoke-direct {p1, p0}, Lcom/neuronova/updater/UpdateManager$2;-><init>(Landroid/app/Activity;)V

    invoke-virtual {p0, p1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 175
    return-void

    .line 178
    :cond_2
    if-eqz p1, :cond_3

    .line 179
    const-string v0, "Checking for updates..."

    const/4 v1, 0x0

    invoke-static {p0, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    .line 182
    :cond_3
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/neuronova/updater/UpdateManager$3;

    invoke-direct {v1, p0, p1}, Lcom/neuronova/updater/UpdateManager$3;-><init>(Landroid/app/Activity;Z)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 247
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 248
    return-void

    .line 153
    :cond_4
    :goto_0
    return-void
.end method

.method public static checkInBackground(Landroid/content/Context;)V
    .locals 2

    .line 259
    if-nez p0, :cond_0

    return-void

    .line 260
    :cond_0
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/neuronova/updater/UpdateManager$4;

    invoke-direct {v1, p0}, Lcom/neuronova/updater/UpdateManager$4;-><init>(Landroid/content/Context;)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 303
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 304
    return-void
.end method

.method public static checkOnAppLaunch(Landroid/app/Activity;)V
    .locals 8

    .line 122
    if-eqz p0, :cond_3

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 123
    :cond_0
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->isAutoUpdateEnabled(Landroid/content/Context;)Z

    move-result v0

    const-string v1, "NeuronovaUpdate"

    if-nez v0, :cond_1

    .line 124
    const-string p0, "checkOnAppLaunch: Auto-update is disabled in settings, skipping check."

    invoke-static {v1, p0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 125
    return-void

    .line 127
    :cond_1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    .line 128
    sget-wide v4, Lcom/neuronova/updater/UpdateManager;->sLastStartupCheckTime:J

    sub-long v4, v2, v4

    const-wide/16 v6, 0x3a98

    cmp-long v0, v4, v6

    if-gez v0, :cond_2

    .line 129
    return-void

    .line 131
    :cond_2
    sput-wide v2, Lcom/neuronova/updater/UpdateManager;->sLastStartupCheckTime:J

    .line 132
    const-string v0, "checkOnAppLaunch: Auto-update enabled. Checking for update on app startup..."

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 133
    const/4 v0, 0x0

    invoke-static {p0, v0}, Lcom/neuronova/updater/UpdateManager;->checkForUpdate(Landroid/app/Activity;Z)V

    .line 134
    return-void

    .line 122
    :cond_3
    :goto_0
    return-void
.end method

.method public static cleanupOldApk(Landroid/content/Context;)V
    .locals 3

    .line 137
    const-string v0, "NeuronovaUpdate"

    if-nez p0, :cond_0

    return-void

    .line 139
    :cond_0
    :try_start_0
    sget-object v1, Landroid/os/Environment;->DIRECTORY_DOWNLOADS:Ljava/lang/String;

    invoke-virtual {p0, v1}, Landroid/content/Context;->getExternalFilesDir(Ljava/lang/String;)Ljava/io/File;

    move-result-object p0

    .line 140
    if-eqz p0, :cond_1

    .line 141
    new-instance v1, Ljava/io/File;

    const-string v2, "neuronova_update.apk"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 142
    invoke-virtual {v1}, Ljava/io/File;->exists()Z

    move-result p0

    if-eqz p0, :cond_1

    .line 143
    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    move-result p0

    .line 144
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Cleaned up old update installer: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 149
    :cond_1
    goto :goto_0

    .line 147
    :catch_0
    move-exception p0

    .line 148
    const-string v1, "Error cleaning old APK"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 150
    :goto_0
    return-void
.end method

.method private static createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;
    .locals 4

    .line 493
    new-instance v0, Landroid/widget/Button;

    invoke-direct {v0, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 494
    invoke-virtual {v0, p1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 495
    const/high16 p1, 0x41400000    # 12.0f

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setTextSize(F)V

    .line 496
    sget-object p1, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setTypeface(Landroid/graphics/Typeface;)V

    .line 497
    const/16 p1, 0x12

    invoke-static {p0, p1}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v1

    const/4 v2, 0x6

    invoke-static {p0, v2}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v3

    invoke-static {p0, p1}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result p1

    invoke-static {p0, v2}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result p0

    invoke-virtual {v0, v1, v3, p1, p0}, Landroid/widget/Button;->setPadding(IIII)V

    .line 498
    const p0, 0x7f07017f

    invoke-virtual {v0, p0}, Landroid/widget/Button;->setBackgroundResource(I)V

    .line 499
    if-eqz p2, :cond_0

    const-string p0, "#00E5FF"

    goto :goto_0

    :cond_0
    const-string p0, "#80DEEA"

    :goto_0
    invoke-static {p0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result p0

    invoke-virtual {v0, p0}, Landroid/widget/Button;->setTextColor(I)V

    .line 500
    return-object v0
.end method

.method private static createCyberDialogRoot(Landroid/content/Context;)Landroid/widget/LinearLayout;
    .locals 5

    .line 444
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 445
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 446
    const v1, 0x7f07017d

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setBackgroundResource(I)V

    .line 447
    const/16 v1, 0x1a

    invoke-static {p0, v1}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v2

    const/16 v3, 0x14

    invoke-static {p0, v3}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v4

    invoke-static {p0, v1}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v1

    invoke-static {p0, v3}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result p0

    invoke-virtual {v0, v2, v4, v1, p0}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 448
    return-object v0
.end method

.method private static createCyberHeader(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;
    .locals 7

    .line 452
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 453
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 454
    const/16 v2, 0x10

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 456
    new-instance v2, Landroid/widget/ImageView;

    invoke-direct {v2, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    .line 457
    const v3, 0x7f07017e

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setImageResource(I)V

    .line 458
    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v4, 0x2c

    invoke-static {p0, v4}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v5

    invoke-static {p0, v4}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v4

    invoke-direct {v3, v5, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 459
    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 460
    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 462
    new-instance v2, Landroid/view/View;

    invoke-direct {v2, p0}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 463
    const-string v3, "#3300E5FF"

    invoke-static {v3}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v3

    invoke-virtual {v2, v3}, Landroid/view/View;->setBackgroundColor(I)V

    .line 464
    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v4, 0x1

    invoke-static {p0, v4}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v5

    const/16 v6, 0x26

    invoke-static {p0, v6}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v6

    invoke-direct {v3, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 465
    const/16 v5, 0xe

    invoke-static {p0, v5}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v6

    invoke-static {p0, v5}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v5

    invoke-virtual {v3, v6, v1, v5, v1}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    .line 466
    invoke-virtual {v2, v3}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 467
    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 469
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 470
    invoke-virtual {v2, v4}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 472
    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 473
    invoke-virtual {v3, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 474
    const-string p1, "#00E5FF"

    invoke-static {p1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result p1

    invoke-virtual {v3, p1}, Landroid/widget/TextView;->setTextColor(I)V

    .line 475
    const/high16 p1, 0x41600000    # 14.0f

    invoke-virtual {v3, p1}, Landroid/widget/TextView;->setTextSize(F)V

    .line 476
    sget-object p1, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    invoke-virtual {v3, p1}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;)V

    .line 477
    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 479
    if-eqz p2, :cond_0

    invoke-virtual {p2}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_0

    .line 480
    new-instance p1, Landroid/widget/TextView;

    invoke-direct {p1, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 481
    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 482
    const-string p2, "#80DEEA"

    invoke-static {p2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result p2

    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setTextColor(I)V

    .line 483
    const/high16 p2, 0x41300000    # 11.0f

    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setTextSize(F)V

    .line 484
    const/4 p2, 0x2

    invoke-static {p0, p2}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result p0

    invoke-virtual {p1, v1, p0, v1, v1}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 485
    invoke-virtual {v2, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 488
    :cond_0
    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 489
    return-object v0
.end method

.method private static dp(Landroid/content/Context;I)I
    .locals 0

    .line 97
    int-to-float p1, p1

    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object p0

    iget p0, p0, Landroid/util/DisplayMetrics;->density:F

    mul-float p1, p1, p0

    const/high16 p0, 0x3f000000    # 0.5f

    add-float/2addr p1, p0

    float-to-int p0, p1

    return p0
.end method

.method public static getInstallIntent(Landroid/content/Context;Ljava/io/File;)Landroid/content/Intent;
    .locals 9

    .line 1041
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.VIEW"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 1043
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x18

    if-lt v1, v2, :cond_0

    .line 1045
    const/4 v1, 0x1

    :try_start_0
    const-string v2, "android.support.v4.content.FileProvider"

    invoke-static {v2}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v2

    .line 1046
    const-string v3, "getUriForFile"

    const/4 v4, 0x3

    new-array v5, v4, [Ljava/lang/Class;

    const-class v6, Landroid/content/Context;

    const/4 v7, 0x0

    aput-object v6, v5, v7

    const-class v6, Ljava/lang/String;

    aput-object v6, v5, v1

    const-class v6, Ljava/io/File;

    const/4 v8, 0x2

    aput-object v6, v5, v8

    invoke-virtual {v2, v3, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v2

    .line 1047
    new-array v3, v4, [Ljava/lang/Object;

    aput-object p0, v3, v7

    const-string p0, "com.neuronova.core.fileprovider"

    aput-object p0, v3, v1

    aput-object p1, v3, v8

    const/4 p0, 0x0

    invoke-virtual {v2, p0, v3}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/net/Uri;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1050
    goto :goto_0

    .line 1048
    :catch_0
    move-exception p0

    .line 1049
    invoke-static {p1}, Landroid/net/Uri;->fromFile(Ljava/io/File;)Landroid/net/Uri;

    move-result-object p0

    .line 1051
    :goto_0
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    goto :goto_1

    .line 1053
    :cond_0
    invoke-static {p1}, Landroid/net/Uri;->fromFile(Ljava/io/File;)Landroid/net/Uri;

    move-result-object p0

    .line 1055
    :goto_1
    const-string p1, "application/vnd.android.package-archive"

    invoke-virtual {v0, p0, p1}, Landroid/content/Intent;->setDataAndType(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/Intent;

    .line 1056
    const/high16 p0, 0x10000000

    invoke-virtual {v0, p0}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 1057
    return-object v0
.end method

.method public static installApk(Landroid/app/Activity;Ljava/io/File;)V
    .locals 2

    .line 1061
    if-eqz p1, :cond_1

    invoke-virtual {p1}, Ljava/io/File;->exists()Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_1

    .line 1067
    :cond_0
    :try_start_0
    invoke-static {p0, p1}, Lcom/neuronova/updater/UpdateManager;->getInstallIntent(Landroid/content/Context;Ljava/io/File;)Landroid/content/Intent;

    move-result-object p1

    .line 1068
    invoke-virtual {p0, p1}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1072
    goto :goto_0

    .line 1069
    :catch_0
    move-exception p1

    .line 1070
    const-string v0, "NeuronovaUpdate"

    const-string v1, "Failed to launch installer"

    invoke-static {v0, v1, p1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1071
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Failed to launch installer: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x1

    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p0

    invoke-virtual {p0}, Landroid/widget/Toast;->show()V

    .line 1073
    :goto_0
    return-void

    .line 1062
    :cond_1
    :goto_1
    const-string p1, "Installer file not found"

    const/4 v0, 0x0

    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p0

    invoke-virtual {p0}, Landroid/widget/Toast;->show()V

    .line 1063
    return-void
.end method

.method public static isAutoUpdateEnabled(Landroid/content/Context;)Z
    .locals 3

    .line 109
    const/4 v0, 0x1

    if-nez p0, :cond_0

    return v0

    .line 111
    :cond_0
    :try_start_0
    const-string v1, "config"

    const/4 v2, 0x0

    invoke-virtual {p0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    .line 112
    const-string v1, "flag"

    const-string v2, "1"

    invoke-interface {p0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 113
    const-string v1, "0"

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    xor-int/2addr p0, v0

    return p0

    .line 114
    :catch_0
    move-exception p0

    .line 115
    return v0
.end method

.method public static openInternetConnection(Ljava/net/URL;)Ljava/net/HttpURLConnection;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 102
    :try_start_0
    invoke-static {p0}, Lcom/neuronova/audiobackup/updater/OtaHttpHelper;->openInternetConnection(Ljava/net/URL;)Ljava/net/HttpURLConnection;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    .line 103
    :catchall_0
    move-exception v0

    .line 104
    invoke-virtual {p0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p0

    check-cast p0, Ljava/net/HttpURLConnection;

    return-object p0
.end method

.method private static postInstallReadyNotification(Landroid/content/Context;Ljava/io/File;Ljava/lang/String;)V
    .locals 5

    .line 406
    const-string v0, "notification"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 407
    if-nez v0, :cond_0

    return-void

    .line 409
    :cond_0
    invoke-static {p0, p1}, Lcom/neuronova/updater/UpdateManager;->getInstallIntent(Landroid/content/Context;Ljava/io/File;)Landroid/content/Intent;

    move-result-object p1

    .line 411
    nop

    .line 412
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x17

    if-lt v1, v2, :cond_1

    const/high16 v1, 0xc000000

    goto :goto_0

    :cond_1
    const/high16 v1, 0x8000000

    .line 413
    :goto_0
    const/4 v2, 0x1

    invoke-static {p0, v2, p1, v1}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object p1

    .line 416
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v3, 0x1a

    if-lt v1, v3, :cond_2

    .line 417
    new-instance v1, Landroid/app/Notification$Builder;

    const-string v3, "neuronova_updates"

    invoke-direct {v1, p0, v3}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    goto :goto_1

    .line 419
    :cond_2
    new-instance v1, Landroid/app/Notification$Builder;

    invoke-direct {v1, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V

    .line 422
    :goto_1
    const-string p0, "Update Ready - Tap to Install"

    invoke-virtual {v1, p0}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object p0

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Neuronova "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v3, " downloaded successfully."

    invoke-virtual {p2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 423
    invoke-virtual {p0, p2}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object p0

    .line 424
    const p2, 0x1080082

    invoke-virtual {p0, p2}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    move-result-object p0

    .line 425
    invoke-virtual {p0, v2}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;

    move-result-object p0

    .line 426
    const/4 p2, 0x0

    invoke-virtual {p0, p2}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;

    move-result-object p0

    .line 427
    invoke-virtual {p0, p1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    .line 429
    const/16 p0, 0x26ae

    invoke-virtual {v1}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object p1

    invoke-virtual {v0, p0, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V

    .line 430
    return-void
.end method

.method public static postUpdateNotification(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 7

    .line 307
    const-string v0, "notification"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 308
    if-nez v0, :cond_0

    return-void

    .line 310
    :cond_0
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const-string v2, "neuronova_updates"

    const/16 v3, 0x1a

    const/4 v4, 0x1

    if-lt v1, v3, :cond_1

    .line 311
    new-instance v1, Landroid/app/NotificationChannel;

    const-string v5, "System Updates"

    const/4 v6, 0x4

    invoke-direct {v1, v2, v5, v6}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V

    .line 316
    const-string v5, "Notifications for Neuronova system updates"

    invoke-virtual {v1, v5}, Landroid/app/NotificationChannel;->setDescription(Ljava/lang/String;)V

    .line 317
    invoke-virtual {v1, v4}, Landroid/app/NotificationChannel;->enableLights(Z)V

    .line 318
    const-string v5, "#00E5FF"

    invoke-static {v5}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v5

    invoke-virtual {v1, v5}, Landroid/app/NotificationChannel;->setLightColor(I)V

    .line 319
    invoke-virtual {v1, v4}, Landroid/app/NotificationChannel;->enableVibration(Z)V

    .line 320
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    .line 323
    :cond_1
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v1

    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v1, v5}, Landroid/content/pm/PackageManager;->getLaunchIntentForPackage(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v1

    .line 324
    if-nez v1, :cond_2

    .line 325
    new-instance v1, Landroid/content/Intent;

    const-string v5, "android.intent.action.VIEW"

    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p2

    invoke-direct {v1, v5, p2}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    goto :goto_0

    .line 327
    :cond_2
    const-string p2, "from_update_notification"

    invoke-virtual {v1, p2, v4}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    .line 328
    const/high16 p2, 0x24000000

    invoke-virtual {v1, p2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 332
    :goto_0
    nop

    .line 333
    sget p2, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v5, 0x17

    if-lt p2, v5, :cond_3

    .line 334
    const/high16 p2, 0xc000000

    goto :goto_1

    .line 333
    :cond_3
    const/high16 p2, 0x8000000

    .line 336
    :goto_1
    const/4 v5, 0x0

    invoke-static {p0, v5, v1, p2}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object p2

    .line 339
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    if-lt v1, v3, :cond_4

    .line 340
    new-instance v1, Landroid/app/Notification$Builder;

    invoke-direct {v1, p0, v2}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    goto :goto_2

    .line 342
    :cond_4
    new-instance v1, Landroid/app/Notification$Builder;

    invoke-direct {v1, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V

    .line 345
    :goto_2
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Neuronova Update: "

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, p0}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object p0

    .line 346
    const-string v3, "A new system update is available. Tap to view details."

    invoke-virtual {p0, v3}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object p0

    .line 347
    const v3, 0x1080081

    invoke-virtual {p0, v3}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    move-result-object p0

    .line 348
    invoke-virtual {p0, v4}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;

    move-result-object p0

    .line 349
    invoke-virtual {p0, p2}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    .line 351
    if-eqz p3, :cond_5

    invoke-virtual {p3}, Ljava/lang/String;->isEmpty()Z

    move-result p0

    if-nez p0, :cond_5

    .line 352
    new-instance p0, Landroid/app/Notification$BigTextStyle;

    invoke-direct {p0}, Landroid/app/Notification$BigTextStyle;-><init>()V

    .line 353
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Landroid/app/Notification$BigTextStyle;->setBigContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$BigTextStyle;

    .line 354
    invoke-virtual {p0, p3}, Landroid/app/Notification$BigTextStyle;->bigText(Ljava/lang/CharSequence;)Landroid/app/Notification$BigTextStyle;

    .line 355
    invoke-virtual {v1, p0}, Landroid/app/Notification$Builder;->setStyle(Landroid/app/Notification$Style;)Landroid/app/Notification$Builder;

    .line 358
    :cond_5
    const/16 p0, 0x26ae

    invoke-virtual {v1}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object p1

    invoke-virtual {v0, p0, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V

    .line 359
    return-void
.end method

.method private static sanitizeLog(Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    .line 251
    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    .line 252
    :cond_0
    const-string v0, "\u00e2\u20ac\u00a2"

    const-string v1, "\u2022 "

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    .line 253
    const-string v2, "\u00e2\u20ac"

    const-string v3, "- "

    invoke-virtual {p0, v2, v3}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    .line 254
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    .line 255
    const-string v0, "\\n"

    const-string v1, "\n"

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    .line 252
    return-object p0
.end method

.method public static schedulePeriodicCheck(Landroid/content/Context;)V
    .locals 4

    .line 1076
    if-eqz p0, :cond_1

    .line 1079
    :try_start_0
    const-string v0, "jobscheduler"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/job/JobScheduler;

    .line 1080
    if-eqz v0, :cond_0

    .line 1081
    new-instance v1, Landroid/content/ComponentName;

    const-class v2, Lcom/neuronova/updater/UpdateJobService;

    invoke-direct {v1, p0, v2}, Landroid/content/ComponentName;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 1082
    new-instance p0, Landroid/app/job/JobInfo$Builder;

    const/16 v2, 0x26ad

    invoke-direct {p0, v2, v1}, Landroid/app/job/JobInfo$Builder;-><init>(ILandroid/content/ComponentName;)V

    .line 1083
    const/4 v1, 0x1

    invoke-virtual {p0, v1}, Landroid/app/job/JobInfo$Builder;->setRequiredNetworkType(I)Landroid/app/job/JobInfo$Builder;

    .line 1084
    const-wide/32 v2, 0x5265c00

    invoke-virtual {p0, v2, v3}, Landroid/app/job/JobInfo$Builder;->setPeriodic(J)Landroid/app/job/JobInfo$Builder;

    .line 1085
    invoke-virtual {p0, v1}, Landroid/app/job/JobInfo$Builder;->setPersisted(Z)Landroid/app/job/JobInfo$Builder;

    .line 1086
    invoke-virtual {p0}, Landroid/app/job/JobInfo$Builder;->build()Landroid/app/job/JobInfo;

    move-result-object p0

    invoke-virtual {v0, p0}, Landroid/app/job/JobScheduler;->schedule(Landroid/app/job/JobInfo;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1090
    :cond_0
    goto :goto_0

    .line 1088
    :catch_0
    move-exception p0

    .line 1089
    const-string v0, "NeuronovaUpdate"

    const-string v1, "JobScheduler setup failed"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1091
    :goto_0
    return-void

    .line 1076
    :cond_1
    return-void
.end method

.method private static showDownloadFailedDialog(Landroid/app/Activity;)V
    .locals 7

    .line 989
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->createCyberDialogRoot(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    .line 990
    const-string v1, "DOWNLOAD INTERRUPTED"

    const-string v2, "Connection lost"

    invoke-static {p0, v1, v2}, Lcom/neuronova/updater/UpdateManager;->createCyberHeader(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 992
    new-instance v1, Landroid/widget/TextView;

    invoke-direct {v1, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 993
    const-string v2, "The download was interrupted. You can retry or visit GitHub directly."

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 994
    const-string v2, "#FFCDD2"

    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setTextColor(I)V

    .line 995
    const/high16 v2, 0x41400000    # 12.0f

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setTextSize(F)V

    .line 996
    const/16 v2, 0xe

    invoke-static {p0, v2}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v3

    invoke-static {p0, v2}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v2

    const/4 v4, 0x0

    invoke-virtual {v1, v4, v3, v4, v2}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 997
    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 999
    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 1000
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 1001
    const v2, 0x800005

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 1003
    new-instance v2, Landroid/app/AlertDialog$Builder;

    invoke-direct {v2, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 1004
    invoke-virtual {v2, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v2

    .line 1005
    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Landroid/app/AlertDialog$Builder;->setCancelable(Z)Landroid/app/AlertDialog$Builder;

    move-result-object v2

    .line 1006
    invoke-virtual {v2}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v2

    .line 1008
    const-string v5, "CANCEL"

    invoke-static {p0, v5, v4}, Lcom/neuronova/updater/UpdateManager;->createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object v4

    .line 1009
    new-instance v5, Lcom/neuronova/updater/UpdateManager$14;

    invoke-direct {v5, v2}, Lcom/neuronova/updater/UpdateManager$14;-><init>(Landroid/app/AlertDialog;)V

    invoke-virtual {v4, v5}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 1015
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 1017
    new-instance v4, Landroid/view/View;

    invoke-direct {v4, p0}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 1018
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v6, 0xa

    invoke-static {p0, v6}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v6

    invoke-direct {v5, v6, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 1019
    invoke-virtual {v4, v5}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 1020
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 1022
    const-string v4, "RETRY"

    invoke-static {p0, v4, v3}, Lcom/neuronova/updater/UpdateManager;->createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object v3

    .line 1023
    new-instance v4, Lcom/neuronova/updater/UpdateManager$15;

    invoke-direct {v4, v2, p0}, Lcom/neuronova/updater/UpdateManager$15;-><init>(Landroid/app/AlertDialog;Landroid/app/Activity;)V

    invoke-virtual {v3, v4}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 1034
    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 1035
    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 1037
    invoke-static {v2}, Lcom/neuronova/updater/UpdateManager;->styleAndShowDialog(Landroid/app/AlertDialog;)V

    .line 1038
    return-void
.end method

.method private static showFastCyberDownloadDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V
    .locals 4

    .line 571
    sget-object p1, Lcom/neuronova/updater/UpdateManager;->sActiveDownloadDialog:Landroid/app/AlertDialog;

    if-eqz p1, :cond_0

    sget-object p1, Lcom/neuronova/updater/UpdateManager;->sActiveDownloadDialog:Landroid/app/AlertDialog;

    invoke-virtual {p1}, Landroid/app/AlertDialog;->isShowing()Z

    move-result p1

    if-eqz p1, :cond_0

    .line 572
    return-void

    .line 575
    :cond_0
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->createCyberDialogRoot(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object p1

    .line 577
    const-string p3, "DOWNLOADING SYSTEM UPDATE"

    invoke-static {p0, p3, p2}, Lcom/neuronova/updater/UpdateManager;->createCyberHeader(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 580
    new-instance p2, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    invoke-direct {p2, p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;-><init>(Landroid/content/Context;)V

    sput-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveProgressBar:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    .line 581
    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    .line 582
    const/16 p3, 0xc

    invoke-static {p0, p3}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v0

    const/4 v1, -0x1

    invoke-direct {p2, v1, v0}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 583
    const/16 v0, 0x10

    invoke-static {p0, v0}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v0

    const/16 v2, 0xa

    invoke-static {p0, v2}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v2

    const/4 v3, 0x0

    invoke-virtual {p2, v3, v0, v3, v2}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    .line 584
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sActiveProgressBar:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    invoke-virtual {v0, p2}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 585
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveProgressBar:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    invoke-virtual {p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 588
    new-instance p2, Landroid/widget/TextView;

    invoke-direct {p2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    sput-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    .line 589
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    const-string v0, "0.0 MB / -- MB (0%)"

    invoke-virtual {p2, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 590
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    invoke-virtual {p2, v1}, Landroid/widget/TextView;->setTextColor(I)V

    .line 591
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    const/high16 v0, 0x41500000    # 13.0f

    invoke-virtual {p2, v0}, Landroid/widget/TextView;->setTextSize(F)V

    .line 592
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    sget-object v0, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    invoke-virtual {p2, v0}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;)V

    .line 593
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    invoke-virtual {p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 596
    new-instance p2, Landroid/widget/TextView;

    invoke-direct {p2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    sput-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    .line 597
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    const-string v0, "0.0 MB/s"

    invoke-virtual {p2, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 598
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    const-string v0, "#00E5FF"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p2, v0}, Landroid/widget/TextView;->setTextColor(I)V

    .line 599
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    const/high16 v0, 0x41300000    # 11.0f

    invoke-virtual {p2, v0}, Landroid/widget/TextView;->setTextSize(F)V

    .line 600
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    const/4 v0, 0x2

    invoke-static {p0, v0}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v1

    invoke-static {p0, p3}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result p3

    invoke-virtual {p2, v3, v1, v3, p3}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 601
    sget-object p2, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    invoke-virtual {p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 604
    new-instance p2, Landroid/widget/LinearLayout;

    invoke-direct {p2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 605
    invoke-virtual {p2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 606
    const p3, 0x800005

    invoke-virtual {p2, p3}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 608
    const-string p3, "CANCEL"

    invoke-static {p0, p3, v3}, Lcom/neuronova/updater/UpdateManager;->createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object p3

    .line 609
    invoke-virtual {p2, p3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 610
    invoke-virtual {p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 612
    new-instance p2, Landroid/app/AlertDialog$Builder;

    invoke-direct {p2, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 613
    invoke-virtual {p2, p1}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    .line 614
    const/4 p2, 0x1

    xor-int/2addr p4, p2

    invoke-virtual {p1, p4}, Landroid/app/AlertDialog$Builder;->setCancelable(Z)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    .line 615
    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object p1

    .line 617
    sput-object p1, Lcom/neuronova/updater/UpdateManager;->sActiveDownloadDialog:Landroid/app/AlertDialog;

    .line 619
    new-instance p4, Lcom/neuronova/updater/UpdateManager$7;

    invoke-direct {p4, p1, p0}, Lcom/neuronova/updater/UpdateManager$7;-><init>(Landroid/app/AlertDialog;Landroid/app/Activity;)V

    invoke-virtual {p3, p4}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 634
    new-instance p0, Lcom/neuronova/updater/UpdateManager$8;

    invoke-direct {p0}, Lcom/neuronova/updater/UpdateManager$8;-><init>()V

    invoke-virtual {p1, p0}, Landroid/app/AlertDialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 645
    invoke-static {p1}, Lcom/neuronova/updater/UpdateManager;->styleAndShowDialog(Landroid/app/AlertDialog;)V

    .line 648
    sget-wide p0, Lcom/neuronova/updater/UpdateManager;->sTotalBytes:J

    const-wide/16 p3, 0x0

    cmp-long v1, p0, p3

    if-lez v1, :cond_1

    .line 649
    sget-wide p0, Lcom/neuronova/updater/UpdateManager;->sDownloadedBytes:J

    const-wide/16 p3, 0x64

    mul-long p0, p0, p3

    sget-wide p3, Lcom/neuronova/updater/UpdateManager;->sTotalBytes:J

    div-long/2addr p0, p3

    long-to-int p1, p0

    .line 650
    sget-object p0, Lcom/neuronova/updater/UpdateManager;->sActiveProgressBar:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    invoke-virtual {p0, p1}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->setProgress(I)V

    .line 651
    sget-wide p3, Lcom/neuronova/updater/UpdateManager;->sDownloadedBytes:J

    long-to-float p0, p3

    const/high16 p3, 0x49800000    # 1048576.0f

    div-float/2addr p0, p3

    .line 652
    sget-wide v1, Lcom/neuronova/updater/UpdateManager;->sTotalBytes:J

    long-to-float p4, v1

    div-float/2addr p4, p3

    .line 653
    sget-object p3, Lcom/neuronova/updater/UpdateManager;->sActiveTvMb:Landroid/widget/TextView;

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object p0

    invoke-static {p4}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object p4

    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p1

    const/4 v2, 0x3

    new-array v2, v2, [Ljava/lang/Object;

    aput-object p0, v2, v3

    aput-object p4, v2, p2

    aput-object p1, v2, v0

    const-string p0, "%.1f MB / %.1f MB (%d%%)"

    invoke-static {v1, p0, v2}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p3, p0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 654
    sget-object p0, Lcom/neuronova/updater/UpdateManager;->sActiveTvSpeed:Landroid/widget/TextView;

    sget-object p1, Ljava/util/Locale;->US:Ljava/util/Locale;

    sget p3, Lcom/neuronova/updater/UpdateManager;->sLiveSpeedMb:F

    invoke-static {p3}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object p3

    new-array p2, p2, [Ljava/lang/Object;

    aput-object p3, p2, v3

    const-string p3, "%.1f MB/s"

    invoke-static {p1, p3, p2}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 656
    :cond_1
    return-void
.end method

.method private static showThemedError(Landroid/app/Activity;)V
    .locals 1

    .line 948
    new-instance v0, Lcom/neuronova/updater/UpdateManager$13;

    invoke-direct {v0, p0}, Lcom/neuronova/updater/UpdateManager$13;-><init>(Landroid/app/Activity;)V

    invoke-virtual {p0, v0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 985
    return-void
.end method

.method private static showThemedUpToDateDialog(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 4

    .line 914
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->createCyberDialogRoot(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    .line 915
    const-string v1, "SYSTEM IS UP TO DATE"

    invoke-static {p0, v1, p1}, Lcom/neuronova/updater/UpdateManager;->createCyberHeader(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 917
    new-instance p1, Landroid/widget/TextView;

    invoke-direct {p1, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 918
    const-string v1, "Neuronova is running the latest available firmware and application software."

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 919
    const-string v1, "#B2EBF2"

    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setTextColor(I)V

    .line 920
    const/high16 v1, 0x41400000    # 12.0f

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setTextSize(F)V

    .line 921
    const/16 v1, 0xe

    invoke-static {p0, v1}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v2

    invoke-static {p0, v1}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v1

    const/4 v3, 0x0

    invoke-virtual {p1, v3, v2, v3, v1}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 922
    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 924
    new-instance p1, Landroid/widget/LinearLayout;

    invoke-direct {p1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 925
    invoke-virtual {p1, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 926
    const v1, 0x800005

    invoke-virtual {p1, v1}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 928
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 929
    invoke-virtual {v1, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 930
    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setCancelable(Z)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 931
    invoke-virtual {v1}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v1

    .line 933
    const-string v3, "OK"

    invoke-static {p0, v3, v2}, Lcom/neuronova/updater/UpdateManager;->createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object p0

    .line 934
    new-instance v2, Lcom/neuronova/updater/UpdateManager$12;

    invoke-direct {v2, v1}, Lcom/neuronova/updater/UpdateManager$12;-><init>(Landroid/app/AlertDialog;)V

    invoke-virtual {p0, v2}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 940
    invoke-virtual {p1, p0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 941
    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 943
    invoke-static {v1}, Lcom/neuronova/updater/UpdateManager;->styleAndShowDialog(Landroid/app/AlertDialog;)V

    .line 944
    return-void
.end method

.method private static showThemedUpdateDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZI)V
    .locals 10

    .line 514
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->createCyberDialogRoot(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v7

    .line 515
    const-string v0, "SYSTEM UPDATE AVAILABLE"

    invoke-static {p0, v0, p1}, Lcom/neuronova/updater/UpdateManager;->createCyberHeader(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object v0

    invoke-virtual {v7, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 517
    new-instance v0, Landroid/widget/ScrollView;

    invoke-direct {v0, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    .line 518
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    .line 519
    const/16 v3, 0x64

    invoke-static {p0, v3}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v3

    const/4 v5, -0x1

    invoke-direct {v1, v5, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 520
    const/16 v3, 0xc

    invoke-static {p0, v3}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v5

    invoke-static {p0, v3}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v3

    const/4 v6, 0x0

    invoke-virtual {v1, v6, v5, v6, v3}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    .line 521
    invoke-virtual {v0, v1}, Landroid/widget/ScrollView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 523
    new-instance v1, Landroid/widget/TextView;

    invoke-direct {v1, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 524
    if-eqz p3, :cond_0

    invoke-virtual {p3}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_0

    move-object v3, p3

    goto :goto_0

    :cond_0
    const-string v3, "Performance optimizations & bug fixes."

    :goto_0
    invoke-virtual {v1, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 525
    const-string v3, "#B2EBF2"

    invoke-static {v3}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v3

    invoke-virtual {v1, v3}, Landroid/widget/TextView;->setTextColor(I)V

    .line 526
    const/high16 v3, 0x41400000    # 12.0f

    invoke-virtual {v1, v3}, Landroid/widget/TextView;->setTextSize(F)V

    .line 527
    invoke-virtual {v0, v1}, Landroid/widget/ScrollView;->addView(Landroid/view/View;)V

    .line 528
    invoke-virtual {v7, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 530
    new-instance v8, Landroid/widget/LinearLayout;

    invoke-direct {v8, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 531
    invoke-virtual {v8, v6}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 532
    const v0, 0x800005

    invoke-virtual {v8, v0}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 534
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 535
    invoke-virtual {v0, v7}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 536
    xor-int/lit8 v1, p4, 0x1

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setCancelable(Z)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 537
    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v1

    .line 539
    const/4 v0, 0x1

    if-nez p4, :cond_1

    .line 540
    const-string v3, "LATER"

    invoke-static {p0, v3, v6}, Lcom/neuronova/updater/UpdateManager;->createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object v3

    .line 541
    new-instance v5, Lcom/neuronova/updater/UpdateManager$5;

    invoke-direct {v5, v1}, Lcom/neuronova/updater/UpdateManager$5;-><init>(Landroid/app/AlertDialog;)V

    invoke-virtual {v3, v5}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 547
    invoke-virtual {v8, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 549
    new-instance v3, Landroid/view/View;

    invoke-direct {v3, p0}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 550
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v6, 0xa

    invoke-static {p0, v6}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v6

    invoke-direct {v5, v6, v0}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 551
    invoke-virtual {v3, v5}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 552
    invoke-virtual {v8, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 555
    :cond_1
    const-string v3, "UPDATE NOW"

    invoke-static {p0, v3, v0}, Lcom/neuronova/updater/UpdateManager;->createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object v9

    .line 556
    new-instance v0, Lcom/neuronova/updater/UpdateManager$6;

    move-object v2, p0

    move-object v4, p1

    move-object v3, p2

    move v6, p4

    move v5, p5

    invoke-direct/range {v0 .. v6}, Lcom/neuronova/updater/UpdateManager$6;-><init>(Landroid/app/AlertDialog;Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V

    invoke-virtual {v9, v0}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 563
    invoke-virtual {v8, v9}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 564
    invoke-virtual {v7, v8}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 566
    invoke-static {v1}, Lcom/neuronova/updater/UpdateManager;->styleAndShowDialog(Landroid/app/AlertDialog;)V

    .line 567
    return-void
.end method

.method private static showUpdateReadyDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/io/File;)V
    .locals 6

    .line 865
    invoke-static {p0}, Lcom/neuronova/updater/UpdateManager;->createCyberDialogRoot(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    .line 866
    const-string v1, "UPDATE READY TO INSTALL"

    invoke-static {p0, v1, p1}, Lcom/neuronova/updater/UpdateManager;->createCyberHeader(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 868
    new-instance p1, Landroid/widget/TextView;

    invoke-direct {p1, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 869
    const-string v1, "The system update has downloaded and passed integrity verification. Tap INSTALL to apply the update."

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 870
    const-string v1, "#B2EBF2"

    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setTextColor(I)V

    .line 871
    const/high16 v1, 0x41400000    # 12.0f

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setTextSize(F)V

    .line 872
    const/16 v1, 0xe

    invoke-static {p0, v1}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v2

    invoke-static {p0, v1}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v1

    const/4 v3, 0x0

    invoke-virtual {p1, v3, v2, v3, v1}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 873
    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 875
    new-instance p1, Landroid/widget/LinearLayout;

    invoke-direct {p1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 876
    invoke-virtual {p1, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 877
    const v1, 0x800005

    invoke-virtual {p1, v1}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 879
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 880
    invoke-virtual {v1, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 881
    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setCancelable(Z)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 882
    invoke-virtual {v1}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v1

    .line 884
    const-string v4, "LATER"

    invoke-static {p0, v4, v3}, Lcom/neuronova/updater/UpdateManager;->createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object v3

    .line 885
    new-instance v4, Lcom/neuronova/updater/UpdateManager$10;

    invoke-direct {v4, v1}, Lcom/neuronova/updater/UpdateManager$10;-><init>(Landroid/app/AlertDialog;)V

    invoke-virtual {v3, v4}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 891
    invoke-virtual {p1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 893
    new-instance v3, Landroid/view/View;

    invoke-direct {v3, p0}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 894
    new-instance v4, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v5, 0xa

    invoke-static {p0, v5}, Lcom/neuronova/updater/UpdateManager;->dp(Landroid/content/Context;I)I

    move-result v5

    invoke-direct {v4, v5, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 895
    invoke-virtual {v3, v4}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 896
    invoke-virtual {p1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 898
    const-string v3, "INSTALL"

    invoke-static {p0, v3, v2}, Lcom/neuronova/updater/UpdateManager;->createCyberButton(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object v2

    .line 899
    new-instance v3, Lcom/neuronova/updater/UpdateManager$11;

    invoke-direct {v3, v1, p0, p2}, Lcom/neuronova/updater/UpdateManager$11;-><init>(Landroid/app/AlertDialog;Landroid/app/Activity;Ljava/io/File;)V

    invoke-virtual {v2, v3}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 906
    invoke-virtual {p1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 907
    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 909
    invoke-static {v1}, Lcom/neuronova/updater/UpdateManager;->styleAndShowDialog(Landroid/app/AlertDialog;)V

    .line 910
    return-void
.end method

.method private static startFastCyberDownload(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V
    .locals 3

    .line 659
    sput-object p1, Lcom/neuronova/updater/UpdateManager;->sCurrentApkUrl:Ljava/lang/String;

    .line 660
    sput-object p2, Lcom/neuronova/updater/UpdateManager;->sCurrentVersionName:Ljava/lang/String;

    .line 661
    sput p3, Lcom/neuronova/updater/UpdateManager;->sCurrentExpectedVersionCode:I

    .line 662
    sput-boolean p4, Lcom/neuronova/updater/UpdateManager;->sCurrentForce:Z

    .line 663
    const/4 v0, 0x0

    sput-boolean v0, Lcom/neuronova/updater/UpdateManager;->sIsCancelled:Z

    .line 664
    const/4 v1, 0x1

    sput-boolean v1, Lcom/neuronova/updater/UpdateManager;->sDownloadInProgress:Z

    .line 665
    sput-boolean v0, Lcom/neuronova/updater/UpdateManager;->sUpdateReadyToInstall:Z

    .line 667
    sget-object v0, Landroid/os/Environment;->DIRECTORY_DOWNLOADS:Ljava/lang/String;

    invoke-virtual {p0, v0}, Landroid/app/Activity;->getExternalFilesDir(Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    .line 668
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_0

    .line 669
    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z

    .line 671
    :cond_0
    new-instance v1, Ljava/io/File;

    const-string v2, "neuronova_update.apk"

    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    sput-object v1, Lcom/neuronova/updater/UpdateManager;->sCurrentApkFile:Ljava/io/File;

    .line 672
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sCurrentApkFile:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_1

    .line 673
    sget-object v0, Lcom/neuronova/updater/UpdateManager;->sCurrentApkFile:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 676
    :cond_1
    invoke-static {p0, p1, p2, p3, p4}, Lcom/neuronova/updater/UpdateManager;->showFastCyberDownloadDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V

    .line 678
    new-instance p4, Ljava/lang/Thread;

    new-instance v0, Lcom/neuronova/updater/UpdateManager$9;

    invoke-direct {v0, p1, p0, p3, p2}, Lcom/neuronova/updater/UpdateManager$9;-><init>(Ljava/lang/String;Landroid/app/Activity;ILjava/lang/String;)V

    invoke-direct {p4, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    sput-object p4, Lcom/neuronova/updater/UpdateManager;->sDownloadThread:Ljava/lang/Thread;

    .line 832
    sget-object p0, Lcom/neuronova/updater/UpdateManager;->sDownloadThread:Ljava/lang/Thread;

    invoke-virtual {p0}, Ljava/lang/Thread;->start()V

    .line 833
    return-void
.end method

.method private static styleAndShowDialog(Landroid/app/AlertDialog;)V
    .locals 3

    .line 504
    invoke-virtual {p0}, Landroid/app/AlertDialog;->show()V

    .line 505
    invoke-virtual {p0}, Landroid/app/AlertDialog;->getWindow()Landroid/view/Window;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 506
    invoke-virtual {p0}, Landroid/app/AlertDialog;->getWindow()Landroid/view/Window;

    move-result-object v0

    new-instance v1, Landroid/graphics/drawable/ColorDrawable;

    const/4 v2, 0x0

    invoke-direct {v1, v2}, Landroid/graphics/drawable/ColorDrawable;-><init>(I)V

    invoke-virtual {v0, v1}, Landroid/view/Window;->setBackgroundDrawable(Landroid/graphics/drawable/Drawable;)V

    .line 507
    invoke-virtual {p0}, Landroid/app/AlertDialog;->getWindow()Landroid/view/Window;

    move-result-object v0

    const/4 v1, 0x2

    invoke-virtual {v0, v1}, Landroid/view/Window;->addFlags(I)V

    .line 508
    invoke-virtual {p0}, Landroid/app/AlertDialog;->getWindow()Landroid/view/Window;

    move-result-object p0

    const v0, 0x3f266666    # 0.65f

    invoke-virtual {p0, v0}, Landroid/view/Window;->setDimAmount(F)V

    .line 510
    :cond_0
    return-void
.end method

.method private static updateDownloadNotification(Landroid/content/Context;IJJ)V
    .locals 9

    .line 362
    const-string v0, "notification"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 363
    if-nez v0, :cond_0

    return-void

    .line 365
    :cond_0
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/4 v2, 0x2

    const-string v3, "neuronova_updates"

    const/16 v4, 0x1a

    if-lt v1, v4, :cond_1

    .line 366
    new-instance v1, Landroid/app/NotificationChannel;

    const-string v5, "System Updates"

    invoke-direct {v1, v3, v5, v2}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V

    .line 371
    const-string v5, "Notifications for Neuronova system updates"

    invoke-virtual {v1, v5}, Landroid/app/NotificationChannel;->setDescription(Ljava/lang/String;)V

    .line 372
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    .line 375
    :cond_1
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v1

    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v1, v5}, Landroid/content/pm/PackageManager;->getLaunchIntentForPackage(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v1

    .line 376
    if-nez v1, :cond_2

    new-instance v1, Landroid/content/Intent;

    invoke-direct {v1}, Landroid/content/Intent;-><init>()V

    .line 377
    :cond_2
    const/high16 v5, 0x24000000

    invoke-virtual {v1, v5}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 380
    nop

    .line 381
    sget v5, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v6, 0x17

    if-lt v5, v6, :cond_3

    const/high16 v5, 0xc000000

    goto :goto_0

    :cond_3
    const/high16 v5, 0x8000000

    .line 382
    :goto_0
    const/4 v6, 0x0

    invoke-static {p0, v6, v1, v5}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object v1

    .line 385
    sget v5, Landroid/os/Build$VERSION;->SDK_INT:I

    if-lt v5, v4, :cond_4

    .line 386
    new-instance v4, Landroid/app/Notification$Builder;

    invoke-direct {v4, p0, v3}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    goto :goto_1

    .line 388
    :cond_4
    new-instance v4, Landroid/app/Notification$Builder;

    invoke-direct {v4, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V

    .line 391
    :goto_1
    long-to-float p0, p2

    const/high16 p2, 0x49800000    # 1048576.0f

    div-float/2addr p0, p2

    .line 392
    const-wide/16 v7, 0x0

    cmp-long p3, p4, v7

    if-lez p3, :cond_5

    long-to-float p3, p4

    div-float/2addr p3, p2

    goto :goto_2

    :cond_5
    const/4 p3, 0x0

    .line 393
    :goto_2
    sget-object p2, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object p0

    invoke-static {p3}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object p3

    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p4

    const/4 p5, 0x3

    new-array p5, p5, [Ljava/lang/Object;

    aput-object p0, p5, v6

    const/4 p0, 0x1

    aput-object p3, p5, p0

    aput-object p4, p5, v2

    const-string p3, "%.1f MB / %.1f MB (%d%%)"

    invoke-static {p2, p3, p5}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p2

    .line 395
    const-string p3, "Downloading Neuronova Update"

    invoke-virtual {v4, p3}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object p3

    .line 396
    invoke-virtual {p3, p2}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object p2

    .line 397
    const p3, 0x1080081

    invoke-virtual {p2, p3}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    move-result-object p2

    .line 398
    const/16 p3, 0x64

    invoke-virtual {p2, p3, p1, v6}, Landroid/app/Notification$Builder;->setProgress(IIZ)Landroid/app/Notification$Builder;

    move-result-object p1

    .line 399
    invoke-virtual {p1, p0}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;

    move-result-object p0

    .line 400
    invoke-virtual {p0, v1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    .line 402
    const/16 p0, 0x26ae

    invoke-virtual {v4}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object p1

    invoke-virtual {v0, p0, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V

    .line 403
    return-void
.end method

.method private static verifyDownloadedApk(Landroid/content/Context;Ljava/io/File;I)Z
    .locals 7

    .line 836
    const/4 v0, 0x0

    const-string v1, "NeuronovaUpdate"

    if-eqz p1, :cond_4

    invoke-virtual {p1}, Ljava/io/File;->exists()Z

    move-result v2

    if-eqz v2, :cond_4

    invoke-virtual {p1}, Ljava/io/File;->length()J

    move-result-wide v2

    const-wide/32 v4, 0x100000

    cmp-long v6, v2, v4

    if-gez v6, :cond_0

    goto/16 :goto_0

    .line 841
    :cond_0
    :try_start_0
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object p0

    .line 842
    invoke-virtual {p1}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1, v0}, Landroid/content/pm/PackageManager;->getPackageArchiveInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object p0

    .line 843
    if-nez p0, :cond_1

    .line 844
    const-string p0, "Verification failed: cannot parse package info from APK"

    invoke-static {v1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 845
    return v0

    .line 847
    :cond_1
    iget-object v2, p0, Landroid/content/pm/PackageInfo;->packageName:Ljava/lang/String;

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_2

    .line 848
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "Verification failed: package name mismatch, found "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p0, p0, Landroid/content/pm/PackageInfo;->packageName:Ljava/lang/String;

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 849
    return v0

    .line 851
    :cond_2
    if-lez p2, :cond_3

    iget p1, p0, Landroid/content/pm/PackageInfo;->versionCode:I

    if-ge p1, p2, :cond_3

    .line 852
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Verification failed: versionCode mismatch: "

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget p0, p0, Landroid/content/pm/PackageInfo;->versionCode:I

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " < "

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 853
    return v0

    .line 855
    :cond_3
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "Verification succeeded for "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Landroid/content/pm/PackageInfo;->packageName:Ljava/lang/String;

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " v"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Landroid/content/pm/PackageInfo;->versionName:Ljava/lang/String;

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " ("

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget p0, p0, Landroid/content/pm/PackageInfo;->versionCode:I

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, ")"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v1, p0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 856
    const/4 p0, 0x1

    return p0

    .line 857
    :catch_0
    move-exception p0

    .line 858
    const-string p1, "Verification exception"

    invoke-static {v1, p1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 859
    return v0

    .line 837
    :cond_4
    :goto_0
    const-string p0, "Verification failed: file does not exist or smaller than 1MB"

    invoke-static {v1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 838
    return v0
.end method
