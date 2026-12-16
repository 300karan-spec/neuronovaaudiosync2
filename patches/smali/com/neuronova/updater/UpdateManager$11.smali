.class Lcom/neuronova/updater/UpdateManager$11;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->showUpdateReadyDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/io/File;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$apkFile:Ljava/io/File;

.field final synthetic val$dialog:Landroid/app/AlertDialog;


# direct methods
.method constructor <init>(Landroid/app/AlertDialog;Landroid/app/Activity;Ljava/io/File;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 899
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$11;->val$dialog:Landroid/app/AlertDialog;

    iput-object p2, p0, Lcom/neuronova/updater/UpdateManager$11;->val$activity:Landroid/app/Activity;

    iput-object p3, p0, Lcom/neuronova/updater/UpdateManager$11;->val$apkFile:Ljava/io/File;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 1

    .line 902
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$11;->val$dialog:Landroid/app/AlertDialog;

    invoke-virtual {p1}, Landroid/app/AlertDialog;->dismiss()V

    .line 903
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$11;->val$activity:Landroid/app/Activity;

    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$11;->val$apkFile:Ljava/io/File;

    invoke-static {p1, v0}, Lcom/neuronova/updater/UpdateManager;->installApk(Landroid/app/Activity;Ljava/io/File;)V

    .line 904
    return-void
.end method
