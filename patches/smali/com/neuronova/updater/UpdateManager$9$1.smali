.class Lcom/neuronova/updater/UpdateManager$9$1;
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

.field final synthetic val$curMb:F

.field final synthetic val$percent:I

.field final synthetic val$totMb:F


# direct methods
.method constructor <init>(Lcom/neuronova/updater/UpdateManager$9;IFF)V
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

    .line 749
    iput p2, p0, Lcom/neuronova/updater/UpdateManager$9$1;->val$percent:I

    iput p3, p0, Lcom/neuronova/updater/UpdateManager$9$1;->val$curMb:F

    iput p4, p0, Lcom/neuronova/updater/UpdateManager$9$1;->val$totMb:F

    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$9$1;->this$0:Lcom/neuronova/updater/UpdateManager$9;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 8

    .line 752
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1500()Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 753
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1500()Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    move-result-object v0

    iget v1, p0, Lcom/neuronova/updater/UpdateManager$9$1;->val$percent:I

    invoke-virtual {v0, v1}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->setProgress(I)V

    .line 755
    :cond_0
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1600()Landroid/widget/TextView;

    move-result-object v0

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz v0, :cond_1

    .line 756
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1600()Landroid/widget/TextView;

    move-result-object v0

    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;

    iget v4, p0, Lcom/neuronova/updater/UpdateManager$9$1;->val$curMb:F

    invoke-static {v4}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v4

    iget v5, p0, Lcom/neuronova/updater/UpdateManager$9$1;->val$totMb:F

    invoke-static {v5}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v5

    iget v6, p0, Lcom/neuronova/updater/UpdateManager$9$1;->val$percent:I

    invoke-static {v6}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    const/4 v7, 0x3

    new-array v7, v7, [Ljava/lang/Object;

    aput-object v4, v7, v2

    aput-object v5, v7, v1

    const/4 v4, 0x2

    aput-object v6, v7, v4

    const-string v4, "%.1f MB / %.1f MB (%d%%)"

    invoke-static {v3, v4, v7}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 758
    :cond_1
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1700()Landroid/widget/TextView;

    move-result-object v0

    if-eqz v0, :cond_2

    .line 759
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1700()Landroid/widget/TextView;

    move-result-object v0

    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$2000()F

    move-result v4

    invoke-static {v4}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v4

    new-array v1, v1, [Ljava/lang/Object;

    aput-object v4, v1, v2

    const-string v2, "%.1f MB/s"

    invoke-static {v3, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 761
    :cond_2
    return-void
.end method
