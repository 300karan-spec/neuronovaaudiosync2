.class Lcom/neuronova/updater/UpdateManager$1;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->checkForUpdate(Landroid/app/Activity;Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;


# direct methods
.method constructor <init>(Landroid/app/Activity;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 158
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$1;->val$activity:Landroid/app/Activity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 161
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$1;->val$activity:Landroid/app/Activity;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$000()Ljava/lang/String;

    move-result-object v1

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$100()Ljava/lang/String;

    move-result-object v2

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$200()I

    move-result v3

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$300()Z

    move-result v4

    invoke-static {v0, v1, v2, v3, v4}, Lcom/neuronova/updater/UpdateManager;->access$400(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V

    .line 162
    return-void
.end method
