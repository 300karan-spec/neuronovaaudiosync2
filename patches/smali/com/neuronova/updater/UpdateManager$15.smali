.class Lcom/neuronova/updater/UpdateManager$15;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->showDownloadFailedDialog(Landroid/app/Activity;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$dialog:Landroid/app/AlertDialog;


# direct methods
.method constructor <init>(Landroid/app/AlertDialog;Landroid/app/Activity;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 1023
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$15;->val$dialog:Landroid/app/AlertDialog;

    iput-object p2, p0, Lcom/neuronova/updater/UpdateManager$15;->val$activity:Landroid/app/Activity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 4

    .line 1026
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$15;->val$dialog:Landroid/app/AlertDialog;

    invoke-virtual {p1}, Landroid/app/AlertDialog;->dismiss()V

    .line 1027
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$000()Ljava/lang/String;

    move-result-object p1

    if-eqz p1, :cond_0

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$000()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_0

    .line 1028
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$15;->val$activity:Landroid/app/Activity;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$000()Ljava/lang/String;

    move-result-object v0

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$100()Ljava/lang/String;

    move-result-object v1

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$200()I

    move-result v2

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$300()Z

    move-result v3

    invoke-static {p1, v0, v1, v2, v3}, Lcom/neuronova/updater/UpdateManager;->access$1100(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V

    goto :goto_0

    .line 1030
    :cond_0
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$15;->val$activity:Landroid/app/Activity;

    const/4 v0, 0x1

    invoke-static {p1, v0}, Lcom/neuronova/updater/UpdateManager;->checkForUpdate(Landroid/app/Activity;Z)V

    .line 1032
    :goto_0
    return-void
.end method
