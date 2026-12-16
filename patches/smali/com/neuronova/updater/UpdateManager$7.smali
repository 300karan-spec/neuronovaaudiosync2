.class Lcom/neuronova/updater/UpdateManager$7;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->showFastCyberDownloadDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V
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

    .line 619
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$7;->val$dialog:Landroid/app/AlertDialog;

    iput-object p2, p0, Lcom/neuronova/updater/UpdateManager$7;->val$activity:Landroid/app/Activity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 0

    .line 623
    const/4 p1, 0x1

    invoke-static {p1}, Lcom/neuronova/updater/UpdateManager;->access$1202(Z)Z

    .line 624
    const/4 p1, 0x0

    sput-boolean p1, Lcom/neuronova/updater/UpdateManager;->sDownloadInProgress:Z

    .line 625
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$7;->val$dialog:Landroid/app/AlertDialog;

    invoke-virtual {p1}, Landroid/app/AlertDialog;->dismiss()V

    .line 626
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$7;->val$activity:Landroid/app/Activity;

    invoke-static {p1}, Lcom/neuronova/updater/UpdateManager;->access$1300(Landroid/content/Context;)V

    .line 627
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object p1

    if-eqz p1, :cond_0

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object p1

    invoke-virtual {p1}, Ljava/io/File;->exists()Z

    move-result p1

    if-eqz p1, :cond_0

    .line 628
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object p1

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 630
    :cond_0
    return-void
.end method
