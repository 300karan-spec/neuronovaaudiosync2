.class Lcom/neuronova/updater/UpdateManager$9$3;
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


# direct methods
.method constructor <init>(Lcom/neuronova/updater/UpdateManager$9;Landroid/app/Activity;)V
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

    .line 811
    iput-object p2, p0, Lcom/neuronova/updater/UpdateManager$9$3;->val$activity:Landroid/app/Activity;

    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$9$3;->this$0:Lcom/neuronova/updater/UpdateManager$9;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 814
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1400()Landroid/app/AlertDialog;

    move-result-object v0

    if-eqz v0, :cond_0

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1400()Landroid/app/AlertDialog;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/AlertDialog;->isShowing()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 815
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1400()Landroid/app/AlertDialog;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/AlertDialog;->dismiss()V

    .line 817
    :cond_0
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$9$3;->val$activity:Landroid/app/Activity;

    invoke-static {v0}, Lcom/neuronova/updater/UpdateManager;->access$1300(Landroid/content/Context;)V

    .line 818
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
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$9$3;->val$activity:Landroid/app/Activity;

    .line 819
    :goto_0
    if-eqz v0, :cond_2

    invoke-virtual {v0}, Landroid/app/Activity;->isFinishing()Z

    move-result v1

    if-nez v1, :cond_2

    .line 820
    invoke-static {v0}, Lcom/neuronova/updater/UpdateManager;->access$2600(Landroid/app/Activity;)V

    .line 822
    :cond_2
    return-void
.end method
