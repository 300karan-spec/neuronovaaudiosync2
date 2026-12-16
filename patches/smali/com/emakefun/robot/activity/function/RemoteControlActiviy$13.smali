.class Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;
.super Ljava/lang/Object;
.source "RemoteControlActiviy.java"

# interfaces
.implements Landroid/view/View$OnTouchListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/emakefun/robot/activity/function/RemoteControlActiviy;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;


# direct methods
.method constructor <init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V
    .locals 0

    .line 765
    iput-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onTouch(Landroid/view/View;Landroid/view/MotionEvent;)Z
    .locals 2

    .line 768
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getAction()I

    move-result p2

    const/4 v0, 0x0

    if-eqz p2, :cond_1

    const/4 p1, 0x1

    if-ne p2, p1, :cond_check_cancel_13

    goto :cond_0

    :cond_check_cancel_13
    const/4 p1, 0x3

    if-ne p2, p1, :cond_goto_zero

    goto :cond_0

    :cond_goto_zero
    goto :goto_0

    .line 770
    :cond_0
    const/4 v0, 0x0

    invoke-static {v0}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->setTouchThrottleHeld(Z)V

    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$100(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/ControlPanelView;

    move-result-object p1

    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    iget-object p2, p2, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->panelViewTouchListener:Landroid/view/View$OnTouchListener;

    invoke-virtual {p1, p2}, Lcom/emakefun/robot/widget/ControlPanelView;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    .line 771
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$1702(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;Z)Z

    .line 772
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$1802(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;Z)Z

    .line 773
    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;

    move-result-object p1

    invoke-virtual {p1}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendResetData_Stop()V

    .line 774
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$200(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/widget/ImageView;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/ImageView;->clearAnimation()V

    goto :goto_0

    .line 777
    :cond_1
    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$100(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/ControlPanelView;

    move-result-object p2

    iget-object v1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    iget-object v1, v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->offTouchListener:Landroid/view/View$OnTouchListener;

    invoke-virtual {p2, v1}, Lcom/emakefun/robot/widget/ControlPanelView;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    .line 778
    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$200(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/widget/ImageView;

    move-result-object p2

    iget-object v1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {v1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$400(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/view/animation/Animation;

    move-result-object v1

    invoke-virtual {p2, v1}, Landroid/widget/ImageView;->startAnimation(Landroid/view/animation/Animation;)V

    .line 779
    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$1900(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/LongClickButton;

    move-result-object p2

    if-ne p1, p2, :cond_2

    .line 780
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$1800(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Z

    move-result p1

    if-nez p1, :cond_3

    const/16 p1, 0x2000

    .line 783
    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendRotationAngleOrWheel(I)V

    const/4 v0, 0x1

    invoke-static {v0}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->setTouchThrottleHeld(Z)V

    const/4 v0, 0x0

    goto :goto_0

    .line 785
    :cond_2
    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$2000(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/LongClickButton;

    move-result-object p2

    if-ne p1, p2, :cond_3

    .line 786
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$1700(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Z

    move-result p1

    if-nez p1, :cond_3

    const p1, 0x8000

    .line 788
    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendRotationAngleOrWheel(I)V

    const/4 v0, 0x1

    invoke-static {v0}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->setTouchThrottleHeld(Z)V

    const/4 v0, 0x0

    :cond_3
    :goto_0
    return v0
.end method
