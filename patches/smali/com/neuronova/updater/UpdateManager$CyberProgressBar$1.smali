.class Lcom/neuronova/updater/UpdateManager$CyberProgressBar$1;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Landroid/animation/ValueAnimator$AnimatorUpdateListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->init()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;


# direct methods
.method constructor <init>(Lcom/neuronova/updater/UpdateManager$CyberProgressBar;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 1131
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar$1;->this$0:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onAnimationUpdate(Landroid/animation/ValueAnimator;)V
    .locals 1

    .line 1134
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar$1;->this$0:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    invoke-virtual {p1}, Landroid/animation/ValueAnimator;->getAnimatedValue()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Float;

    invoke-virtual {p1}, Ljava/lang/Float;->floatValue()F

    move-result p1

    invoke-static {v0, p1}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->access$3202(Lcom/neuronova/updater/UpdateManager$CyberProgressBar;F)F

    .line 1135
    iget-object p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar$1;->this$0:Lcom/neuronova/updater/UpdateManager$CyberProgressBar;

    invoke-virtual {p1}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->invalidate()V

    .line 1136
    return-void
.end method
