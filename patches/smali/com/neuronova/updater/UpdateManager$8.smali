.class Lcom/neuronova/updater/UpdateManager$8;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Landroid/content/DialogInterface$OnDismissListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->showFastCyberDownloadDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .locals 0

    .line 634
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onDismiss(Landroid/content/DialogInterface;)V
    .locals 0

    .line 637
    const/4 p1, 0x0

    invoke-static {p1}, Lcom/neuronova/updater/UpdateManager;->access$1402(Landroid/app/AlertDialog;)Landroid/app/AlertDialog;

    .line 638
    invoke-static {p1}, Lcom/neuronova/updater/UpdateManager;->access$1502(Lcom/neuronova/updater/UpdateManager$CyberProgressBar;)Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    .line 639
    invoke-static {p1}, Lcom/neuronova/updater/UpdateManager;->access$1602(Landroid/widget/TextView;)Landroid/widget/TextView;

    .line 640
    invoke-static {p1}, Lcom/neuronova/updater/UpdateManager;->access$1702(Landroid/widget/TextView;)Landroid/widget/TextView;

    .line 642
    return-void
.end method
