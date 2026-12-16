.class Lcom/neuronova/updater/UpdateManager$3$1;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager$3;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/neuronova/updater/UpdateManager$3;

.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$apkUrl:Ljava/lang/String;

.field final synthetic val$changelog:Ljava/lang/String;

.field final synthetic val$currentVersionCode:I

.field final synthetic val$currentVersionName:Ljava/lang/String;

.field final synthetic val$force:Z

.field final synthetic val$isManual:Z

.field final synthetic val$remoteVersionCode:I

.field final synthetic val$remoteVersionName:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/neuronova/updater/UpdateManager$3;Landroid/app/Activity;IILjava/lang/String;Ljava/lang/String;Ljava/lang/String;ZZLjava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010,
            0x1010,
            0x1010,
            0x1010,
            0x1010,
            0x1010,
            0x1010,
            0x1010
        }
        names = {
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 219
    iput-object p2, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$activity:Landroid/app/Activity;

    iput p3, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$remoteVersionCode:I

    iput p4, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$currentVersionCode:I

    iput-object p5, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$remoteVersionName:Ljava/lang/String;

    iput-object p6, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$apkUrl:Ljava/lang/String;

    iput-object p7, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$changelog:Ljava/lang/String;

    iput-boolean p8, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$force:Z

    iput-boolean p9, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$isManual:Z

    iput-object p10, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$currentVersionName:Ljava/lang/String;

    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$3$1;->this$0:Lcom/neuronova/updater/UpdateManager$3;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 10

    .line 222
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 223
    :cond_0
    iget v0, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$remoteVersionCode:I

    iget v1, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$currentVersionCode:I

    if-le v0, v1, :cond_1

    .line 224
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$activity:Landroid/app/Activity;

    iget-object v1, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$remoteVersionName:Ljava/lang/String;

    iget-object v2, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$apkUrl:Ljava/lang/String;

    iget-object v3, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$changelog:Ljava/lang/String;

    invoke-static {v0, v1, v2, v3}, Lcom/neuronova/updater/UpdateManager;->postUpdateNotification(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 225
    iget-object v4, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$activity:Landroid/app/Activity;

    iget-object v5, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$remoteVersionName:Ljava/lang/String;

    iget-object v6, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$apkUrl:Ljava/lang/String;

    iget-object v7, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$changelog:Ljava/lang/String;

    iget-boolean v8, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$force:Z

    iget v9, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$remoteVersionCode:I

    invoke-static/range {v4 .. v9}, Lcom/neuronova/updater/UpdateManager;->access$800(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZI)V

    goto :goto_0

    .line 226
    :cond_1
    iget-boolean v0, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$isManual:Z

    if-eqz v0, :cond_2

    .line 227
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$activity:Landroid/app/Activity;

    iget-object v1, p0, Lcom/neuronova/updater/UpdateManager$3$1;->val$currentVersionName:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/neuronova/updater/UpdateManager;->access$900(Landroid/app/Activity;Ljava/lang/String;)V

    .line 229
    :cond_2
    :goto_0
    return-void
.end method
