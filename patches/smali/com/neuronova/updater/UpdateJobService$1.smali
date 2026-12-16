.class Lcom/neuronova/updater/UpdateJobService$1;
.super Ljava/lang/Object;
.source "UpdateJobService.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateJobService;->onStartJob(Landroid/app/job/JobParameters;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/neuronova/updater/UpdateJobService;

.field final synthetic val$params:Landroid/app/job/JobParameters;


# direct methods
.method constructor <init>(Lcom/neuronova/updater/UpdateJobService;Landroid/app/job/JobParameters;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010
        }
        names = {
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 13
    iput-object p2, p0, Lcom/neuronova/updater/UpdateJobService$1;->val$params:Landroid/app/job/JobParameters;

    iput-object p1, p0, Lcom/neuronova/updater/UpdateJobService$1;->this$0:Lcom/neuronova/updater/UpdateJobService;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 17
    const/4 v0, 0x0

    :try_start_0
    iget-object v1, p0, Lcom/neuronova/updater/UpdateJobService$1;->this$0:Lcom/neuronova/updater/UpdateJobService;

    invoke-virtual {v1}, Lcom/neuronova/updater/UpdateJobService;->getApplicationContext()Landroid/content/Context;

    move-result-object v1

    invoke-static {v1}, Lcom/neuronova/updater/UpdateManager;->checkInBackground(Landroid/content/Context;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 21
    :goto_0
    iget-object v1, p0, Lcom/neuronova/updater/UpdateJobService$1;->this$0:Lcom/neuronova/updater/UpdateJobService;

    iget-object v2, p0, Lcom/neuronova/updater/UpdateJobService$1;->val$params:Landroid/app/job/JobParameters;

    invoke-virtual {v1, v2, v0}, Lcom/neuronova/updater/UpdateJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V

    .line 22
    goto :goto_1

    .line 21
    :catchall_0
    move-exception v1

    goto :goto_2

    .line 18
    :catch_0
    move-exception v1

    .line 19
    :try_start_1
    const-string v2, "UpdateJobService"

    const-string v3, "Periodic check execution error"

    invoke-static {v2, v3, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    .line 23
    :goto_1
    return-void

    .line 21
    :goto_2
    iget-object v2, p0, Lcom/neuronova/updater/UpdateJobService$1;->this$0:Lcom/neuronova/updater/UpdateJobService;

    iget-object v3, p0, Lcom/neuronova/updater/UpdateJobService$1;->val$params:Landroid/app/job/JobParameters;

    invoke-virtual {v2, v3, v0}, Lcom/neuronova/updater/UpdateJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V

    .line 22
    throw v1
.end method
