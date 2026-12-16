.class public Lcom/neuronova/updater/UpdateJobService;
.super Landroid/app/job/JobService;
.source "UpdateJobService.java"


# static fields
.field private static final TAG:Ljava/lang/String; = "UpdateJobService"


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 7
    invoke-direct {p0}, Landroid/app/job/JobService;-><init>()V

    return-void
.end method


# virtual methods
.method public onStartJob(Landroid/app/job/JobParameters;)Z
    .locals 2

    .line 12
    const-string v0, "UpdateJobService"

    const-string v1, "Periodic update job started"

    invoke-static {v0, v1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 13
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/neuronova/updater/UpdateJobService$1;

    invoke-direct {v1, p0, p1}, Lcom/neuronova/updater/UpdateJobService$1;-><init>(Lcom/neuronova/updater/UpdateJobService;Landroid/app/job/JobParameters;)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 24
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 25
    const/4 p1, 0x1

    return p1
.end method

.method public onStopJob(Landroid/app/job/JobParameters;)Z
    .locals 0

    .line 30
    const/4 p1, 0x0

    return p1
.end method
