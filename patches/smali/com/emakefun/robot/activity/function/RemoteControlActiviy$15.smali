.class Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;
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

    .line 805
    iput-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onTouch(Landroid/view/View;Landroid/view/MotionEvent;)Z
    .locals 1

    .line 808
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$100(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/ControlPanelView;

    move-result-object v0

    invoke-virtual {v0}, Lcom/emakefun/robot/widget/ControlPanelView;->getAngle()I

    move-result v0

    invoke-static {p1, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$2102(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;I)I

    .line 827
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getAction()I

    move-result p1

    if-eqz p1, :cond_1

    const/4 p2, 0x1

    if-eq p1, p2, :cond_0

    const/4 p2, 0x2

    if-eq p1, p2, :cond_2

    const/4 p2, 0x3

    if-eq p1, p2, :cond_0

    goto :goto_0

    .line 829
    :cond_0
    const/4 v0, 0x0

    invoke-static {v0}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->setTouchThrottleHeld(Z)V

    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$2000(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/LongClickButton;

    move-result-object p1

    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    iget-object p2, p2, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->onTouchListener:Landroid/view/View$OnTouchListener;

    invoke-virtual {p1, p2}, Lcom/emakefun/robot/widget/LongClickButton;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    .line 830
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$1900(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/LongClickButton;

    move-result-object p1

    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    iget-object p2, p2, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->onTouchListener:Landroid/view/View$OnTouchListener;

    invoke-virtual {p1, p2}, Lcom/emakefun/robot/widget/LongClickButton;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    .line 831
    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;

    move-result-object p1

    invoke-virtual {p1}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendResetData_Stop()V

    .line 832
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$200(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/widget/ImageView;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/ImageView;->clearAnimation()V

    goto :goto_0

    .line 835
    :cond_1
    const/4 v0, 0x1

    invoke-static {v0}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->setTouchThrottleHeld(Z)V

    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$2000(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/LongClickButton;

    move-result-object p1

    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    iget-object p2, p2, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->offTouchListener:Landroid/view/View$OnTouchListener;

    invoke-virtual {p1, p2}, Lcom/emakefun/robot/widget/LongClickButton;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    .line 836
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$1900(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/LongClickButton;

    move-result-object p1

    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    iget-object p2, p2, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->offTouchListener:Landroid/view/View$OnTouchListener;

    invoke-virtual {p1, p2}, Lcom/emakefun/robot/widget/LongClickButton;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    .line 837
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$200(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/widget/ImageView;

    move-result-object p1

    iget-object p2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$400(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/view/animation/Animation;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/widget/ImageView;->startAnimation(Landroid/view/animation/Animation;)V

    .line 865
    :cond_2
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$100(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/ControlPanelView;

    move-result-object p1

    invoke-virtual {p1}, Lcom/emakefun/robot/widget/ControlPanelView;->getControlMode()Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;

    move-result-object p1

    sget-object p2, Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;->D_PAD_CONTROL_MODE:Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;

    if-eq p1, p2, :cond_3

    .line 866
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$2100(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)I

    move-result p1

    if-ltz p1, :cond_3

    .line 867
    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;->this$0:Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

    invoke-static {p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$2100(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)I

    move-result p2

    invoke-static {p1, p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->access$1600(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;I)V

    :cond_3
    :goto_0
    const/4 p1, 0x0

    return p1
.end method
