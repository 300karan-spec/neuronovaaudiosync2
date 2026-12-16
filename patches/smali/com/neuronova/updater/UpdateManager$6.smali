.class Lcom/neuronova/updater/UpdateManager$6;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->showThemedUpdateDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZI)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$apkUrl:Ljava/lang/String;

.field final synthetic val$dialog:Landroid/app/AlertDialog;

.field final synthetic val$expectedVersionCode:I

.field final synthetic val$force:Z

.field final synthetic val$versionName:Ljava/lang/String;


# direct methods
.method constructor <init>(Landroid/app/AlertDialog;Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 556
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$6;->val$dialog:Landroid/app/AlertDialog;

    iput-object p2, p0, Lcom/neuronova/updater/UpdateManager$6;->val$activity:Landroid/app/Activity;

    iput-object p3, p0, Lcom/neuronova/updater/UpdateManager$6;->val$apkUrl:Ljava/lang/String;

    iput-object p4, p0, Lcom/neuronova/updater/UpdateManager$6;->val$versionName:Ljava/lang/String;

    iput p5, p0, Lcom/neuronova/updater/UpdateManager$6;->val$expectedVersionCode:I

    iput-boolean p6, p0, Lcom/neuronova/updater/UpdateManager$6;->val$force:Z

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 4

    .line 559
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$6;->val$dialog:Landroid/app/AlertDialog;

    invoke-virtual {p1}, Landroid/app/AlertDialog;->dismiss()V

    .line 560
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$6;->val$activity:Landroid/app/Activity;

    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$6;->val$apkUrl:Ljava/lang/String;

    iget-object v1, p0, Lcom/neuronova/updater/UpdateManager$6;->val$versionName:Ljava/lang/String;

    iget v2, p0, Lcom/neuronova/updater/UpdateManager$6;->val$expectedVersionCode:I

    iget-boolean v3, p0, Lcom/neuronova/updater/UpdateManager$6;->val$force:Z

    invoke-static {p1, v0, v1, v2, v3}, Lcom/neuronova/updater/UpdateManager;->access$1100(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V

    .line 561
    return-void
.end method
