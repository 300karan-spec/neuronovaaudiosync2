.class Lcom/neuronova/updater/UpdateManager$9$2;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager$9;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/neuronova/updater/UpdateManager$9;

.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$verified:Z

.field final synthetic val$versionName:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/neuronova/updater/UpdateManager$9;ZLandroid/app/Activity;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010,
            0x1010
        }
        names = {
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

    .line 778
    iput-boolean p2, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$verified:Z

    iput-object p3, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$activity:Landroid/app/Activity;

    iput-object p4, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$versionName:Ljava/lang/String;

    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$9$2;->this$0:Lcom/neuronova/updater/UpdateManager$9;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 781
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1400()Landroid/app/AlertDialog;

    move-result-object v0

    if-eqz v0, :cond_0

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1400()Landroid/app/AlertDialog;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/AlertDialog;->isShowing()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 782
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1400()Landroid/app/AlertDialog;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/AlertDialog;->dismiss()V

    .line 785
    :cond_0
    iget-boolean v0, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$verified:Z

    if-eqz v0, :cond_3

    .line 786
    const/4 v0, 0x1

    sput-boolean v0, Lcom/neuronova/updater/UpdateManager;->sUpdateReadyToInstall:Z

    .line 787
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$activity:Landroid/app/Activity;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v1

    iget-object v2, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$versionName:Ljava/lang/String;

    invoke-static {v0, v1, v2}, Lcom/neuronova/updater/UpdateManager;->access$2400(Landroid/content/Context;Ljava/io/File;Ljava/lang/String;)V

    .line 789
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$2500()Ljava/lang/ref/WeakReference;

    move-result-object v0

    if-eqz v0, :cond_1

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$2500()Ljava/lang/ref/WeakReference;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/Activity;

    goto :goto_0

    :cond_1
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$activity:Landroid/app/Activity;

    .line 790
    :goto_0
    if-eqz v0, :cond_2

    invoke-virtual {v0}, Landroid/app/Activity;->isFinishing()Z

    move-result v1

    if-nez v1, :cond_2

    .line 791
    iget-object v1, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$versionName:Ljava/lang/String;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v2

    invoke-static {v0, v1, v2}, Lcom/neuronova/updater/UpdateManager;->access$600(Landroid/app/Activity;Ljava/lang/String;Ljava/io/File;)V

    .line 792
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v1

    invoke-static {v0, v1}, Lcom/neuronova/updater/UpdateManager;->installApk(Landroid/app/Activity;Ljava/io/File;)V

    goto :goto_1

    .line 794
    :cond_2
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$activity:Landroid/app/Activity;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v1

    invoke-static {v0, v1}, Lcom/neuronova/updater/UpdateManager;->installApk(Landroid/app/Activity;Ljava/io/File;)V

    .line 796
    :goto_1
    goto :goto_3

    .line 797
    :cond_3
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v0

    if-eqz v0, :cond_4

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 798
    :cond_4
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$activity:Landroid/app/Activity;

    invoke-static {v0}, Lcom/neuronova/updater/UpdateManager;->access$1300(Landroid/content/Context;)V

    .line 799
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$2500()Ljava/lang/ref/WeakReference;

    move-result-object v0

    if-eqz v0, :cond_5

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$2500()Ljava/lang/ref/WeakReference;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/Activity;

    goto :goto_2

    :cond_5
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$9$2;->val$activity:Landroid/app/Activity;

    .line 800
    :goto_2
    if-eqz v0, :cond_6

    invoke-virtual {v0}, Landroid/app/Activity;->isFinishing()Z

    move-result v1

    if-nez v1, :cond_6

    .line 801
    invoke-static {v0}, Lcom/neuronova/updater/UpdateManager;->access$2600(Landroid/app/Activity;)V

    .line 804
    :cond_6
    :goto_3
    return-void
.end method
