.class Lcom/neuronova/updater/UpdateManager$2;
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

    .line 169
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$2;->val$activity:Landroid/app/Activity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 172
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$2;->val$activity:Landroid/app/Activity;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$100()Ljava/lang/String;

    move-result-object v1

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v2

    invoke-static {v0, v1, v2}, Lcom/neuronova/updater/UpdateManager;->access$600(Landroid/app/Activity;Ljava/lang/String;Ljava/io/File;)V

    .line 173
    return-void
.end method
