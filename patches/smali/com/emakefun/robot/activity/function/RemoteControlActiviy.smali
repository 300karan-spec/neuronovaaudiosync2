.class public Lcom/emakefun/robot/activity/function/RemoteControlActiviy;

.super Lcom/emakefun/robot/activity/function/BaseFunctionActivity;

.source "RemoteControlActiviy.java"



# interfaces

.implements Lme/jessyan/autosize/internal/CancelAdapt;

.implements Landroid/hardware/SensorEventListener;

.implements Lcom/emakefun/robot/widget/AngleSeekBar$OnProgressChangedListener;





# annotations

.annotation system Ldalvik/annotation/MemberClasses;

    value = {

        Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;

    }

.end annotation





# static fields

.field static final synthetic $assertionsDisabled:Z = false



.field public static final DIRECTION_DEMITER:I = 0x190



.field public static final SPEED_DEMITER:I = 0xc8



.field private static final TAG:Ljava/lang/String;



.field private static final debug:Z = true





# instance fields

.field btn_switch:Landroid/widget/Button;



.field private buzzer_btn:Lcom/emakefun/robot/widget/LongClickButton;



.field private help_background:Landroid/widget/FrameLayout;



.field private help_horn_background:Landroid/widget/FrameLayout;



.field private isAnimFinished:Z



.field lastTempTime:J



.field lastTempTime1:J



.field mAlbumOrientationEventListener:Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;



.field private mAnimation:Landroid/view/animation/Animation;



.field public mCarAngle:I



.field private mControlPanelView:Lcom/emakefun/robot/widget/ControlPanelView;



.field private mDashboardView4:Lcom/emakefun/robot/widget/DashboardView;



.field private mSensor:Landroid/hardware/Sensor;



.field private mSensorManager:Landroid/hardware/SensorManager;



.field private mSpeed:I



.field private mToggle:Landroid/widget/ToggleButton;



.field private mWheelView:Landroid/widget/ImageView;
.field private lastJoystickSendTime:J



.field offTouchListener:Landroid/view/View$OnTouchListener;



.field onTouchListener:Landroid/view/View$OnTouchListener;



.field panelViewTouchListener:Landroid/view/View$OnTouchListener;



.field private remoteButton:Landroid/widget/LinearLayout;



.field private remoteSeekbar:Landroid/widget/LinearLayout;



.field private remote_left_rotation:Lcom/emakefun/robot/widget/LongClickButton;



.field private remote_right_rotation:Lcom/emakefun/robot/widget/LongClickButton;



.field public second_angle:I



.field private second_speed:I



.field private seekBar:Lcom/emakefun/robot/widget/AngleSeekBar;



.field private seekBarFour:Lcom/emakefun/robot/widget/AngleSeekBar;



.field private seekBarOne:Lcom/emakefun/robot/widget/AngleSeekBar;



.field private seekBarThree:Lcom/emakefun/robot/widget/AngleSeekBar;



.field private seekBarTwo:Lcom/emakefun/robot/widget/AngleSeekBar;



.field private sendLeftThread:Z



.field private sendRightThread:Z



.field private switchText:Landroid/widget/TextView;



.field private toggleRemote:Landroid/widget/ToggleButton;



.field private toggleRemoteText:Landroid/widget/TextView;





# direct methods

.method static constructor <clinit>()V

    .locals 1



    .line 57

    const-class v0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;



    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;



    move-result-object v0



    sput-object v0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->TAG:Ljava/lang/String;



    return-void

.end method



.method public constructor <init>()V

    .locals 2



    .line 55

    invoke-direct {p0}, Lcom/emakefun/robot/activity/function/BaseFunctionActivity;-><init>()V



    const/4 v0, 0x0



    .line 64

    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mControlPanelView:Lcom/emakefun/robot/widget/ControlPanelView;



    .line 67

    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mWheelView:Landroid/widget/ImageView;



    .line 68

    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAnimation:Landroid/view/animation/Animation;



    .line 71

    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSensorManager:Landroid/hardware/SensorManager;



    .line 72

    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSensor:Landroid/hardware/Sensor;



    .line 75

    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mToggle:Landroid/widget/ToggleButton;



    const/4 v0, 0x1



    .line 77

    iput-boolean v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->isAnimFinished:Z



    const/16 v0, 0x32



    .line 80

    iput v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSpeed:I



    const/4 v0, 0x0



    .line 83

    iput v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_angle:I



    .line 84

    iput v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_speed:I



    .line 89

    iput-boolean v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendLeftThread:Z



    .line 90

    iput-boolean v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendRightThread:Z



    const-wide/16 v0, 0x0



    .line 532

    iput-wide v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime:J



    .line 533

    iput-wide v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    .line 765

    new-instance v0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;



    invoke-direct {v0, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$13;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->onTouchListener:Landroid/view/View$OnTouchListener;



    .line 798

    new-instance v0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$14;



    invoke-direct {v0, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$14;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->offTouchListener:Landroid/view/View$OnTouchListener;



    .line 805

    new-instance v0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;



    invoke-direct {v0, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$15;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->panelViewTouchListener:Landroid/view/View$OnTouchListener;



    return-void

.end method



.method private Sleep(I)V

    .locals 2



    int-to-long v0, p1



    .line 630

    :try_start_0

    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    :try_end_0

    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0



    goto :goto_0



    :catch_0

    move-exception p1



    .line 632

    invoke-virtual {p1}, Ljava/lang/InterruptedException;->printStackTrace()V



    :goto_0

    return-void

.end method



.method private Transformation(I)Ljava/lang/String;

    .locals 3



    .line 473

    new-instance v0, Ljava/lang/StringBuilder;



    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V



    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;



    const-string p1, ""



    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;



    move-result-object v0



    .line 474

    invoke-virtual {v0}, Ljava/lang/String;->length()I



    move-result v1



    const/4 v2, 0x1



    if-ne v1, v2, :cond_0



    .line 475

    new-instance v1, Ljava/lang/StringBuilder;



    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V



    const-string v2, "00"



    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;



    move-result-object v0



    goto :goto_0



    .line 476

    :cond_0

    invoke-virtual {v0}, Ljava/lang/String;->length()I



    move-result v1



    const/4 v2, 0x2



    if-ne v1, v2, :cond_1



    .line 477

    new-instance v1, Ljava/lang/StringBuilder;



    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V



    const-string v2, "0"



    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;



    move-result-object v0



    .line 479

    :cond_1

    :goto_0

    new-instance v1, Ljava/lang/StringBuilder;



    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V



    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;



    move-result-object p1



    const-string v1, "angle"



    invoke-static {v1, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I



    return-object v0

.end method



.method static synthetic access$000(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V

    .locals 0



    .line 55

    invoke-direct {p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->vibrate()V



    return-void

.end method



.method static synthetic access$100(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/ControlPanelView;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mControlPanelView:Lcom/emakefun/robot/widget/ControlPanelView;



    return-object p0

.end method



.method static synthetic access$1000(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/widget/FrameLayout;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_horn_background:Landroid/widget/FrameLayout;



    return-object p0

.end method



.method static synthetic access$1100(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/widget/FrameLayout;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_background:Landroid/widget/FrameLayout;



    return-object p0

.end method



.method static synthetic access$1200(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/widget/LinearLayout;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remoteSeekbar:Landroid/widget/LinearLayout;



    return-object p0

.end method



.method static synthetic access$1300(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/widget/LinearLayout;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remoteButton:Landroid/widget/LinearLayout;



    return-object p0

.end method



.method static synthetic access$1402(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;Z)Z

    .locals 0



    .line 55

    iput-boolean p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->isAnimFinished:Z



    return p1

.end method



.method static synthetic access$1500(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/DashboardView;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mDashboardView4:Lcom/emakefun/robot/widget/DashboardView;



    return-object p0

.end method



.method static synthetic access$1600(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;I)V

    .locals 0



    .line 55

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendDirction(I)V



    return-void

.end method



.method static synthetic access$1700(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Z

    .locals 0



    .line 55

    iget-boolean p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendLeftThread:Z



    return p0

.end method



.method static synthetic access$1702(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;Z)Z

    .locals 0



    .line 55

    iput-boolean p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendLeftThread:Z



    return p1

.end method



.method static synthetic access$1800(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Z

    .locals 0



    .line 55

    iget-boolean p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendRightThread:Z



    return p0

.end method



.method static synthetic access$1802(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;Z)Z

    .locals 0



    .line 55

    iput-boolean p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendRightThread:Z



    return p1

.end method



.method static synthetic access$1900(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/LongClickButton;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_right_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    return-object p0

.end method



.method static synthetic access$200(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/widget/ImageView;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mWheelView:Landroid/widget/ImageView;



    return-object p0

.end method



.method static synthetic access$2000(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Lcom/emakefun/robot/widget/LongClickButton;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_left_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    return-object p0

.end method



.method static synthetic access$2100(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)I

    .locals 0



    .line 55

    iget p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mCarAngle:I



    return p0

.end method



.method static synthetic access$2102(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;I)I

    .locals 0



    .line 55

    iput p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mCarAngle:I



    return p1

.end method



.method static synthetic access$300(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;I)V

    .locals 0



    .line 55

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendRotationWheel(I)V



    return-void

.end method



.method static synthetic access$400(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/view/animation/Animation;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAnimation:Landroid/view/animation/Animation;



    return-object p0

.end method



.method static synthetic access$500(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)I

    .locals 0



    .line 55

    iget p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSpeed:I



    return p0

.end method



.method static synthetic access$502(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;I)I

    .locals 0



    .line 55

    iput p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSpeed:I



    return p1

.end method



.method static synthetic access$600(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;I)V

    .locals 0



    .line 55

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSpeed(I)V



    return-void

.end method



.method static synthetic access$700(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;B)V

    .locals 0



    .line 55

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendBuzzer(B)V



    return-void

.end method



.method static synthetic access$800(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/hardware/Sensor;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSensor:Landroid/hardware/Sensor;



    return-object p0

.end method



.method static synthetic access$900(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)Landroid/hardware/SensorManager;

    .locals 0



    .line 55

    iget-object p0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSensorManager:Landroid/hardware/SensorManager;



    return-object p0

.end method



.method private disPlayHelp()V

    .locals 2



    .line 887

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_background:Landroid/widget/FrameLayout;



    invoke-virtual {v0}, Landroid/widget/FrameLayout;->getVisibility()I



    move-result v0



    if-eqz v0, :cond_2



    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_horn_background:Landroid/widget/FrameLayout;



    .line 888

    invoke-virtual {v0}, Landroid/widget/FrameLayout;->getVisibility()I



    move-result v0



    if-nez v0, :cond_0



    goto :goto_0



    .line 892

    :cond_0

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->buzzer_btn:Lcom/emakefun/robot/widget/LongClickButton;



    invoke-virtual {v0}, Lcom/emakefun/robot/widget/LongClickButton;->getVisibility()I



    move-result v0



    const/4 v1, 0x0



    if-nez v0, :cond_1



    .line 893

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_horn_background:Landroid/widget/FrameLayout;



    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->setVisibility(I)V



    goto :goto_1



    .line 895

    :cond_1

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_background:Landroid/widget/FrameLayout;



    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->setVisibility(I)V



    goto :goto_1



    .line 889

    :cond_2

    :goto_0

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_horn_background:Landroid/widget/FrameLayout;



    const/16 v1, 0x8



    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->setVisibility(I)V



    .line 890

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_background:Landroid/widget/FrameLayout;



    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->setVisibility(I)V



    :goto_1

    return-void

.end method



.method private initUI()V

    .locals 8



    .line 114

    new-instance v0, Landroid/content/Intent;



    invoke-direct {v0}, Landroid/content/Intent;-><init>()V



    const-string v1, "refresh_menu_help"



    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;



    move-result-object v0



    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendBroadcast(Landroid/content/Intent;)V



    const v0, 0x7f0f0117



    .line 115

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->getString(I)Ljava/lang/String;



    move-result-object v0



    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->setTitle(Ljava/lang/CharSequence;)V



    .line 116

    new-instance v0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;



    const/4 v1, 0x1



    invoke-direct {v0, p0, p0, v1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;Landroid/content/Context;I)V



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAlbumOrientationEventListener:Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;



    const v0, 0x7f080182



    .line 118

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Lcom/emakefun/robot/widget/ControlPanelView;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mControlPanelView:Lcom/emakefun/robot/widget/ControlPanelView;



    const v0, 0x7f08009c



    .line 119

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/Button;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->btn_switch:Landroid/widget/Button;



    const v0, 0x7f0802d4



    .line 120

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/TextView;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->switchText:Landroid/widget/TextView;



    .line 121

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mControlPanelView:Lcom/emakefun/robot/widget/ControlPanelView;



    new-instance v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$1;



    invoke-direct {v1, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$1;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/ControlPanelView;->setOnClickListener(Landroid/view/View$OnClickListener;)V



    .line 128

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mControlPanelView:Lcom/emakefun/robot/widget/ControlPanelView;



    iget-object v1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->panelViewTouchListener:Landroid/view/View$OnTouchListener;



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/ControlPanelView;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V



    .line 129

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->btn_switch:Landroid/widget/Button;



    new-instance v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$2;



    invoke-direct {v1, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$2;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v0, v1}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V



    const v0, 0x7f080312



    .line 141

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/ImageView;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mWheelView:Landroid/widget/ImageView;



    .line 150

    new-instance v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$3;



    invoke-direct {v1, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$3;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v0, v1}, Landroid/widget/ImageView;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V



    const v0, 0x7f080050



    .line 166

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Lcom/emakefun/robot/widget/LongClickButton;



    const v1, 0x7f08018e



    .line 167

    invoke-virtual {p0, v1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v1



    check-cast v1, Lcom/emakefun/robot/widget/LongClickButton;



    const v2, 0x7f080269



    .line 168

    invoke-virtual {p0, v2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v2



    check-cast v2, Lcom/emakefun/robot/widget/LongClickButton;



    iput-object v2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_left_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    const v2, 0x7f0802b4



    .line 169

    invoke-virtual {p0, v2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v2



    check-cast v2, Lcom/emakefun/robot/widget/LongClickButton;



    iput-object v2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->buzzer_btn:Lcom/emakefun/robot/widget/LongClickButton;



    const v2, 0x7f08026c



    .line 170

    invoke-virtual {p0, v2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v2



    check-cast v2, Lcom/emakefun/robot/widget/LongClickButton;



    iput-object v2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_right_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    const-wide/16 v2, 0x96



    .line 171

    invoke-virtual {v0, v2, v3}, Lcom/emakefun/robot/widget/LongClickButton;->setIntervalTime(J)V



    const/4 v4, 0x1



    .line 172

    invoke-virtual {v0, v4}, Lcom/emakefun/robot/widget/LongClickButton;->setLongClickable(Z)V



    .line 173

    invoke-virtual {v1, v2, v3}, Lcom/emakefun/robot/widget/LongClickButton;->setIntervalTime(J)V



    .line 174

    invoke-virtual {v1, v4}, Lcom/emakefun/robot/widget/LongClickButton;->setLongClickable(Z)V



    .line 175

    iget-object v5, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->buzzer_btn:Lcom/emakefun/robot/widget/LongClickButton;



    invoke-virtual {v5, v2, v3}, Lcom/emakefun/robot/widget/LongClickButton;->setIntervalTime(J)V



    .line 176

    iget-object v5, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->buzzer_btn:Lcom/emakefun/robot/widget/LongClickButton;



    invoke-virtual {v5, v4}, Lcom/emakefun/robot/widget/LongClickButton;->setLongClickable(Z)V



    .line 177

    invoke-virtual {v0, v2, v3}, Lcom/emakefun/robot/widget/LongClickButton;->setIntervalTime(J)V



    .line 178

    invoke-virtual {v0, v4}, Lcom/emakefun/robot/widget/LongClickButton;->setLongClickable(Z)V



    .line 179

    iget-object v5, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_left_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    invoke-virtual {v5, v2, v3}, Lcom/emakefun/robot/widget/LongClickButton;->setIntervalTime(J)V



    .line 180

    iget-object v5, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_left_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    invoke-virtual {v5, v4}, Lcom/emakefun/robot/widget/LongClickButton;->setLongClickable(Z)V



    .line 181

    iget-object v5, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_right_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    invoke-virtual {v5, v2, v3}, Lcom/emakefun/robot/widget/LongClickButton;->setIntervalTime(J)V



    .line 182

    iget-object v2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_right_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    invoke-virtual {v2, v4}, Lcom/emakefun/robot/widget/LongClickButton;->setLongClickable(Z)V



    .line 183

    iget-object v2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_right_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    iget-object v3, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->onTouchListener:Landroid/view/View$OnTouchListener;



    invoke-virtual {v2, v3}, Lcom/emakefun/robot/widget/LongClickButton;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V



    .line 184

    iget-object v2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remote_left_rotation:Lcom/emakefun/robot/widget/LongClickButton;



    iget-object v3, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->onTouchListener:Landroid/view/View$OnTouchListener;



    invoke-virtual {v2, v3}, Lcom/emakefun/robot/widget/LongClickButton;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V



    .line 185

    new-instance v2, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$4;



    invoke-direct {v2, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$4;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v1, v2}, Lcom/emakefun/robot/widget/LongClickButton;->setOnClickListener(Landroid/view/View$OnClickListener;)V



    .line 205

    new-instance v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$5;



    invoke-direct {v1, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$5;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/LongClickButton;->setOnClickListener(Landroid/view/View$OnClickListener;)V



    .line 225

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->buzzer_btn:Lcom/emakefun/robot/widget/LongClickButton;



    new-instance v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$6;



    invoke-direct {v1, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$6;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/LongClickButton;->setOnClickListener(Landroid/view/View$OnClickListener;)V



    const v0, 0x7f010015



    .line 240

    invoke-static {p0, v0}, Landroid/view/animation/AnimationUtils;->loadAnimation(Landroid/content/Context;I)Landroid/view/animation/Animation;



    move-result-object v0



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAnimation:Landroid/view/animation/Animation;



    .line 242

    new-instance v1, Landroid/view/animation/LinearInterpolator;



    invoke-direct {v1}, Landroid/view/animation/LinearInterpolator;-><init>()V



    invoke-virtual {v0, v1}, Landroid/view/animation/Animation;->setInterpolator(Landroid/view/animation/Interpolator;)V



    const v0, 0x7f0802ef



    .line 244

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/ToggleButton;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mToggle:Landroid/widget/ToggleButton;



    .line 245

    new-instance v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$7;



    invoke-direct {v1, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$7;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v0, v1}, Landroid/widget/ToggleButton;->setOnCheckedChangeListener(Landroid/widget/CompoundButton$OnCheckedChangeListener;)V



    const v0, 0x7f08018d



    .line 263

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Lcom/emakefun/robot/widget/DashboardView;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mDashboardView4:Lcom/emakefun/robot/widget/DashboardView;



    const v0, 0x7f0801cf



    .line 265

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/FrameLayout;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_horn_background:Landroid/widget/FrameLayout;



    const v0, 0x7f0801ce



    .line 267

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/FrameLayout;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_background:Landroid/widget/FrameLayout;



    .line 269

    sget-object v0, Lcom/emakefun/robot/data/PublicData;->robotType:Lcom/emakefun/robot/data/PublicData$RobotType;



    sget-object v1, Lcom/emakefun/robot/data/PublicData$RobotType;->E_HUMMER_BOT:Lcom/emakefun/robot/data/PublicData$RobotType;



    const/16 v2, 0x8



    const/4 v3, 0x0



    if-eq v0, v1, :cond_0



    sget-object v0, Lcom/emakefun/robot/data/PublicData;->robotType:Lcom/emakefun/robot/data/PublicData$RobotType;



    sget-object v1, Lcom/emakefun/robot/data/PublicData$RobotType;->E_STARTER_BOT:Lcom/emakefun/robot/data/PublicData$RobotType;



    if-ne v0, v1, :cond_1



    .line 271

    :cond_0

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->buzzer_btn:Lcom/emakefun/robot/widget/LongClickButton;



    invoke-virtual {v0, v2}, Lcom/emakefun/robot/widget/LongClickButton;->setVisibility(I)V



    .line 272

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->buzzer_btn:Lcom/emakefun/robot/widget/LongClickButton;



    invoke-virtual {v0, v3}, Lcom/emakefun/robot/widget/LongClickButton;->setEnabled(Z)V



    :cond_1

    const v0, 0x7f080299



    .line 275

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Lcom/emakefun/robot/widget/AngleSeekBar;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBar:Lcom/emakefun/robot/widget/AngleSeekBar;



    const v0, 0x7f08029b



    .line 276

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Lcom/emakefun/robot/widget/AngleSeekBar;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarOne:Lcom/emakefun/robot/widget/AngleSeekBar;



    const v0, 0x7f08029d



    .line 277

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Lcom/emakefun/robot/widget/AngleSeekBar;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarTwo:Lcom/emakefun/robot/widget/AngleSeekBar;



    const v0, 0x7f08029c



    .line 278

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Lcom/emakefun/robot/widget/AngleSeekBar;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarThree:Lcom/emakefun/robot/widget/AngleSeekBar;



    const v0, 0x7f08029a



    .line 279

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Lcom/emakefun/robot/widget/AngleSeekBar;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarFour:Lcom/emakefun/robot/widget/AngleSeekBar;



    .line 280

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBar:Lcom/emakefun/robot/widget/AngleSeekBar;



    invoke-virtual {v0, p0}, Lcom/emakefun/robot/widget/AngleSeekBar;->setOnProgressChangedListener(Lcom/emakefun/robot/widget/AngleSeekBar$OnProgressChangedListener;)V



    .line 281

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarOne:Lcom/emakefun/robot/widget/AngleSeekBar;



    invoke-virtual {v0, p0}, Lcom/emakefun/robot/widget/AngleSeekBar;->setOnProgressChangedListener(Lcom/emakefun/robot/widget/AngleSeekBar$OnProgressChangedListener;)V



    .line 282

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarTwo:Lcom/emakefun/robot/widget/AngleSeekBar;



    invoke-virtual {v0, p0}, Lcom/emakefun/robot/widget/AngleSeekBar;->setOnProgressChangedListener(Lcom/emakefun/robot/widget/AngleSeekBar$OnProgressChangedListener;)V



    .line 283

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarThree:Lcom/emakefun/robot/widget/AngleSeekBar;



    invoke-virtual {v0, p0}, Lcom/emakefun/robot/widget/AngleSeekBar;->setOnProgressChangedListener(Lcom/emakefun/robot/widget/AngleSeekBar$OnProgressChangedListener;)V



    .line 284

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarFour:Lcom/emakefun/robot/widget/AngleSeekBar;



    invoke-virtual {v0, p0}, Lcom/emakefun/robot/widget/AngleSeekBar;->setOnProgressChangedListener(Lcom/emakefun/robot/widget/AngleSeekBar$OnProgressChangedListener;)V



    .line 285

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBar:Lcom/emakefun/robot/widget/AngleSeekBar;



    const/16 v1, 0x5a



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/AngleSeekBar;->setProgress(I)V



    .line 286

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarOne:Lcom/emakefun/robot/widget/AngleSeekBar;



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/AngleSeekBar;->setProgress(I)V



    .line 287

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarTwo:Lcom/emakefun/robot/widget/AngleSeekBar;



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/AngleSeekBar;->setProgress(I)V



    .line 288

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarThree:Lcom/emakefun/robot/widget/AngleSeekBar;



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/AngleSeekBar;->setProgress(I)V



    .line 289

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->seekBarFour:Lcom/emakefun/robot/widget/AngleSeekBar;



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/AngleSeekBar;->setProgress(I)V



    const-string v0, "check_remote"



    .line 290

    invoke-virtual {p0, v0, v3}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;



    move-result-object v0



    .line 291

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;



    move-result-object v1



    const-string v5, "frist"



    .line 292

    invoke-interface {v0, v5, v4}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z



    move-result v0



    .line 293

    new-instance v6, Ljava/lang/StringBuilder;



    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V



    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;



    const-string v7, ""



    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;



    move-result-object v6



    const-string v7, "sss"



    invoke-static {v7, v6}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I



    if-eqz v0, :cond_2



    .line 295

    invoke-direct {p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->disPlayHelp()V



    .line 296

    invoke-interface {v1, v5, v3}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;



    .line 297

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z



    .line 300

    :cond_2

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_horn_background:Landroid/widget/FrameLayout;



    new-instance v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$8;



    invoke-direct {v1, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$8;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->setOnClickListener(Landroid/view/View$OnClickListener;)V



    .line 306

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->help_background:Landroid/widget/FrameLayout;



    new-instance v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$9;



    invoke-direct {v1, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$9;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->setOnClickListener(Landroid/view/View$OnClickListener;)V



    const v0, 0x7f08026b



    .line 312

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/LinearLayout;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remoteSeekbar:Landroid/widget/LinearLayout;



    const v0, 0x7f08026a



    .line 313

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/LinearLayout;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->remoteButton:Landroid/widget/LinearLayout;



    const v0, 0x7f0802f0



    .line 314

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/ToggleButton;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemote:Landroid/widget/ToggleButton;



    const v0, 0x7f0802f1



    .line 315

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->findViewById(I)Landroid/view/View;



    move-result-object v0



    check-cast v0, Landroid/widget/TextView;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemoteText:Landroid/widget/TextView;



    .line 316

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemote:Landroid/widget/ToggleButton;



    new-instance v1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$10;



    invoke-direct {v1, p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$10;-><init>(Lcom/emakefun/robot/activity/function/RemoteControlActiviy;)V



    invoke-virtual {v0, v1}, Landroid/widget/ToggleButton;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V



    .line 340

    sget-object v0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$16;->$SwitchMap$com$emakefun$robot$data$PublicData$RobotType:[I



    sget-object v1, Lcom/emakefun/robot/data/PublicData;->robotType:Lcom/emakefun/robot/data/PublicData$RobotType;



    invoke-virtual {v1}, Lcom/emakefun/robot/data/PublicData$RobotType;->ordinal()I



    move-result v1



    aget v0, v0, v1



    if-eq v0, v4, :cond_4



    const/4 v1, 0x2



    if-eq v0, v1, :cond_3



    .line 354

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mControlPanelView:Lcom/emakefun/robot/widget/ControlPanelView;



    sget-object v1, Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;->POINTER_CONTROL_MODE:Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/ControlPanelView;->setControlMode(Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;)V



    .line 355

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemote:Landroid/widget/ToggleButton;



    invoke-virtual {v0, v2}, Landroid/widget/ToggleButton;->setVisibility(I)V



    .line 356

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemoteText:Landroid/widget/TextView;



    invoke-virtual {v0, v2}, Landroid/widget/TextView;->setVisibility(I)V



    goto :goto_0



    .line 342

    :cond_3

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mControlPanelView:Lcom/emakefun/robot/widget/ControlPanelView;



    sget-object v1, Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;->POINTER_CONTROL_MODE:Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/ControlPanelView;->setControlMode(Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;)V



    .line 343

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemote:Landroid/widget/ToggleButton;



    invoke-virtual {v0, v3}, Landroid/widget/ToggleButton;->setVisibility(I)V



    .line 344

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemoteText:Landroid/widget/TextView;



    invoke-virtual {v0, v2}, Landroid/widget/TextView;->setVisibility(I)V



    goto :goto_0



    .line 349

    :cond_4

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mControlPanelView:Lcom/emakefun/robot/widget/ControlPanelView;



    sget-object v1, Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;->POINTER_CONTROL_MODE:Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/widget/ControlPanelView;->setControlMode(Lcom/emakefun/robot/widget/ControlPanelView$ControlMode;)V



    .line 350

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->btn_switch:Landroid/widget/Button;



    const v1, 0x7f0700b0



    invoke-virtual {v0, v1}, Landroid/widget/Button;->setBackgroundResource(I)V



    .line 351

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemoteText:Landroid/widget/TextView;



    invoke-virtual {p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->getResources()Landroid/content/res/Resources;



    move-result-object v1



    const v2, 0x7f0f0048



    invoke-virtual {v1, v2}, Landroid/content/res/Resources;->getString(I)Ljava/lang/String;



    move-result-object v1



    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V



    :goto_0

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemote:Landroid/widget/ToggleButton;



    const/4 v1, 0x0



    invoke-virtual {v0, v1}, Landroid/widget/ToggleButton;->setVisibility(I)V



    invoke-virtual {v0, v1}, Landroid/widget/ToggleButton;->setButtonDrawable(Landroid/graphics/drawable/Drawable;)V



    const v1, 0x7f070170



    invoke-virtual {v0, v1}, Landroid/widget/ToggleButton;->setBackgroundResource(I)V



    const-string v1, ""



    invoke-virtual {v0, v1}, Landroid/widget/ToggleButton;->setTextOn(Ljava/lang/CharSequence;)V



    invoke-virtual {v0, v1}, Landroid/widget/ToggleButton;->setTextOff(Ljava/lang/CharSequence;)V



    invoke-virtual {v0, v1}, Landroid/widget/ToggleButton;->setText(Ljava/lang/CharSequence;)V



    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->toggleRemoteText:Landroid/widget/TextView;



    const/16 v1, 0x8



    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setVisibility(I)V



    const v0, 0x7f08031c



    const v1, 0x7f08031d



    invoke-static {p0, v0, v1}, Lcom/emakefun/robot/util/ExtraControlsController;->initUI(Landroid/app/Activity;II)V



    # Initialize dashboard gauge view with mSpeed (50)
    iget v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSpeed:I

    invoke-direct {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->updateView(I)V

    return-void

.end method



.method private sendBuzzer(B)V

    .locals 3



    const/4 v0, 0x2



    new-array v0, v0, [B



    const/4 v1, 0x1



    const/4 v2, 0x0



    aput-byte v1, v0, v2



    aput-byte p1, v0, v1



    .line 416

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;



    move-result-object p1



    const/4 v1, 0x3



    invoke-virtual {p1, v1, v0}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendData(B[B)V



    return-void

.end method



.method private sendDirction(I)V
    .locals 8

    invoke-static {}, Lcom/emakefun/robot/util/LightController;->onDriveFrame()V

    iget v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSpeed:I

    invoke-static {p1, v0}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->onDriveFrame(II)V

    # Check if STOP packet (0xffff)
    const v0, 0xffff
    if-ne p1, v0, :cond_check_throttle

    # Stop packet: always send immediately, do not throttle
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v0
    iput-wide v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastJoystickSendTime:J
    goto :cond_1

    :cond_check_throttle
    # Drive packet: throttle to max 20 packets/sec (50ms interval)
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v0
    iget-wide v2, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastJoystickSendTime:J
    sub-long v4, v0, v2
    const-wide/16 v2, 0x32
    cmp-long v6, v4, v2
    if-gez v6, :cond_time_ok
    # Throttled (under 50ms): drop redundant packet to prevent GATT overflow
    return-void

    :cond_time_ok
    iput-wide v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastJoystickSendTime:J

    # Delta angle threshold filter
    iget v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_angle:I
    if-eqz v0, :cond_1

    sub-int v1, v0, p1
    const/4 v2, 0x3
    if-ge v1, v2, :cond_2

    sub-int/2addr v0, p1
    const/4 v1, -0x3
    if-le v0, v1, :cond_2
    return-void

    :cond_1
    iput p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_angle:I

    :cond_2
    iput p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_angle:I

    iget v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_angle:I
    invoke-static {v0}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;
    move-result-object v0
    const-string v1, "second_angle"
    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    sget-object v0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$16;->$SwitchMap$com$emakefun$robot$data$PublicData$RobotType:[I
    sget-object v1, Lcom/emakefun/robot/data/PublicData;->robotType:Lcom/emakefun/robot/data/PublicData$RobotType;
    invoke-virtual {v1}, Lcom/emakefun/robot/data/PublicData$RobotType;->ordinal()I
    move-result v1
    aget v0, v0, v1
    const/4 v1, 0x1
    if-eq v0, v1, :cond_3

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;
    move-result-object p1
    const/4 v0, 0x5
    iget v1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_angle:I
    invoke-static {v1}, Lcom/emakefun/robot/util/StreamToolUtil;->intToCByte(I)[B
    move-result-object v1
    invoke-virtual {p1, v0, v1}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendData(B[B)V
    goto :goto_1

    :cond_3
    invoke-static {}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->getInstance()Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;
    move-result-object v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "angle"
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    move-result-object v1
    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->Transformation(I)Ljava/lang/String;
    move-result-object p1
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    move-result-object p1
    const-string v1, "#"
    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    move-result-object p1
    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object p1
    invoke-virtual {p1}, Ljava/lang/String;->getBytes()[B
    move-result-object p1
    invoke-virtual {v0, p1}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->sendDataMicro([B)V

    :goto_1
    return-void
.end method



.method public static sendRotationAngleOrWheel(I)V
    .locals 3

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;

    move-result-object v0

    const/16 v1, 0xd

    invoke-static {p0}, Lcom/emakefun/robot/util/StreamToolUtil;->intToCByte(I)[B

    move-result-object v2

    invoke-virtual {v0, v1, v2}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendData(B[B)V

    return-void
.end method

.method private sendRotationWheel(I)V

    .locals 2



    .line 362

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;



    move-result-object v0



    invoke-static {p1}, Lcom/emakefun/robot/util/StreamToolUtil;->intToCByte(I)[B



    move-result-object p1



    const/16 v1, 0xd



    invoke-virtual {v0, v1, p1}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendData(B[B)V



    return-void

.end method



.method private sendSpeed(I)V

    .locals 5

    invoke-static {p1}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->onSpeedChanged(I)V



    const/16 v0, 0x64



    if-le p1, v0, :cond_0



    const/16 p1, 0x64



    .line 375

    :cond_0

    iget v1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_speed:I



    if-eqz v1, :cond_2



    if-eqz p1, :cond_2



    if-ne p1, v0, :cond_1



    goto :goto_0



    :cond_1

    sub-int v0, v1, p1



    const/4 v2, 0x3



    if-ge v0, v2, :cond_3



    sub-int/2addr v1, p1



    const/4 v0, -0x3



    if-le v1, v0, :cond_3



    return-void



    .line 376

    :cond_2

    :goto_0

    iput p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_speed:I



    .line 380

    :cond_3

    iput p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_speed:I



    .line 381

    sget-object v0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$16;->$SwitchMap$com$emakefun$robot$data$PublicData$RobotType:[I



    sget-object v1, Lcom/emakefun/robot/data/PublicData;->robotType:Lcom/emakefun/robot/data/PublicData$RobotType;



    invoke-virtual {v1}, Lcom/emakefun/robot/data/PublicData$RobotType;->ordinal()I



    move-result v1



    aget v0, v0, v1



    const/4 v1, 0x1



    if-eq v0, v1, :cond_4



    .line 386

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;



    move-result-object v0



    const/4 v2, 0x6



    new-array v1, v1, [B



    const/4 v3, 0x0



    iget v4, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_speed:I



    int-to-byte v4, v4



    aput-byte v4, v1, v3



    invoke-virtual {v0, v2, v1}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendData(B[B)V



    goto :goto_1



    .line 383

    :cond_4

    invoke-static {}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->getInstance()Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;



    move-result-object v0



    new-instance v1, Ljava/lang/StringBuilder;



    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V



    const-string v2, "speed"



    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->Transformation(I)Ljava/lang/String;



    move-result-object v2



    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    const-string v2, "#"



    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;



    move-result-object v1



    invoke-virtual {v1}, Ljava/lang/String;->getBytes()[B



    move-result-object v1



    invoke-virtual {v0, v1}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->sendDataMicro([B)V



    .line 389

    :goto_1

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->updateView(I)V



    return-void

.end method



.method private sendSteeringAngle(I)V

    .locals 1



    invoke-static {}, Lcom/emakefun/robot/util/LightController;->onDriveFrame()V



    invoke-static {p1}, Lcom/emakefun/robot/media/ServoSweepHelper;->sendAngle(I)V



    return-void

.end method



.method private sendSteeringAngle(Ljava/lang/String;I)V

    .locals 2



    const/4 v0, 0x2



    new-array v0, v0, [B



    .line 402

    invoke-static {p1}, Ljava/lang/Byte;->parseByte(Ljava/lang/String;)B



    move-result p1



    const/4 v1, 0x0



    aput-byte p1, v0, v1



    int-to-byte p1, p2



    const/4 p2, 0x1



    aput-byte p1, v0, p2



    .line 403

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;



    move-result-object p1



    const/16 p2, 0x13



    invoke-virtual {p1, p2, v0}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendData(B[B)V



    return-void

.end method



.method private updateView(I)V

    .locals 1



    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mDashboardView4:Lcom/emakefun/robot/widget/DashboardView;

    if-eqz v0, :cond_0

    invoke-virtual {v0, p1}, Lcom/emakefun/robot/widget/DashboardView;->setVelocity(I)V



    invoke-static {p1}, Lcom/emakefun/robot/media/CameraRemoteHelper;->updateSpeedDisplay(I)V

    :cond_0

    return-void

.end method



.method private vibrate()V

    .locals 3



    const-string v0, "vibrator"



    .line 487

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;



    move-result-object v0



    check-cast v0, Landroid/os/Vibrator;



    const/4 v1, 0x2



    new-array v1, v1, [J



    .line 489

    fill-array-data v1, :array_0



    const/4 v2, -0x1



    invoke-virtual {v0, v1, v2}, Landroid/os/Vibrator;->vibrate([JI)V



    return-void



    nop



    :array_0

    .array-data 8

        0x0

        0xa

    .end array-data

.end method





# virtual methods

.method public onAccuracyChanged(Landroid/hardware/Sensor;I)V

    .locals 0



    return-void

.end method



.method public onAnimated(Z)V

    .locals 1



    if-eqz p1, :cond_0



    .line 526

    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mWheelView:Landroid/widget/ImageView;



    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAnimation:Landroid/view/animation/Animation;



    invoke-virtual {p1, v0}, Landroid/widget/ImageView;->startAnimation(Landroid/view/animation/Animation;)V



    goto :goto_0



    .line 528

    :cond_0

    iget-object p1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mWheelView:Landroid/widget/ImageView;



    invoke-virtual {p1}, Landroid/widget/ImageView;->clearAnimation()V



    :goto_0

    return-void

.end method



.method protected onCreate(Landroid/os/Bundle;)V

    .locals 1



    .line 102

    invoke-super {p0, p1}, Lcom/emakefun/robot/activity/function/BaseFunctionActivity;->onCreate(Landroid/os/Bundle;)V



    .line 103

    invoke-static {}, Lcom/emakefun/robot/DestructionApplication;->getInstance()Lcom/emakefun/robot/DestructionApplication;



    move-result-object p1



    invoke-virtual {p1, p0}, Lcom/emakefun/robot/DestructionApplication;->addActivity(Landroid/app/Activity;)V



    sget-object p1, Lcom/emakefun/robot/data/PublicData$RobotType;->E_HUMMER_BOT:Lcom/emakefun/robot/data/PublicData$RobotType;

    sput-object p1, Lcom/emakefun/robot/data/PublicData;->robotType:Lcom/emakefun/robot/data/PublicData$RobotType;



    .line 104

    sget-object p1, Lcom/emakefun/robot/data/PublicData;->robotType:Lcom/emakefun/robot/data/PublicData$RobotType;



    sget-object v0, Lcom/emakefun/robot/data/PublicData$RobotType;->E_STARTER_BOT:Lcom/emakefun/robot/data/PublicData$RobotType;



    if-eq p1, v0, :cond_1



    sget-object p1, Lcom/emakefun/robot/data/PublicData;->robotType:Lcom/emakefun/robot/data/PublicData$RobotType;



    sget-object v0, Lcom/emakefun/robot/data/PublicData$RobotType;->E_HUMMER_BOT:Lcom/emakefun/robot/data/PublicData$RobotType;



    if-ne p1, v0, :cond_0



    goto :goto_0



    :cond_0

    const p1, 0x7f0b0031



    .line 108

    invoke-virtual {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->setContentView(I)V



    goto :goto_1



    :cond_1

    :goto_0

    const p1, 0x7f0b0031



    .line 106

    invoke-virtual {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->setContentView(I)V



    .line 110

    :goto_1

    invoke-direct {p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->initUI()V



    invoke-static {p0}, Lcom/emakefun/robot/media/CameraRemoteHelper;->init(Landroid/app/Activity;)V



    return-void

.end method



.method protected onDestroy()V

    .locals 1



    .line 752

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAlbumOrientationEventListener:Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;



    invoke-virtual {v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;->disable()V



    .line 753

    invoke-static {}, Lcom/emakefun/robot/util/ExtraControlsController;->onDestroy()V



    invoke-static {}, Lcom/emakefun/robot/media/CameraRemoteHelper;->onDestroy()V

    invoke-static {}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->onScreenDestroy()V



    invoke-super {p0}, Lcom/emakefun/robot/activity/function/BaseFunctionActivity;->onDestroy()V



    return-void

.end method



.method public onKeyDown(ILandroid/view/KeyEvent;)Z

    .locals 1



    const/4 v0, 0x4



    if-ne p1, v0, :cond_0



    invoke-static {p0}, Lcom/emakefun/robot/media/CameraRemoteHelper;->handleBackPressed(Landroid/app/Activity;)Z



    move-result v0



    if-eqz v0, :cond_back_exit



    const/4 p1, 0x1



    return p1



    :cond_back_exit

    .line 759

    invoke-virtual {p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->finish()V



    const/4 p1, 0x0



    return p1



    .line 762

    :cond_0

    invoke-super {p0, p1, p2}, Lcom/emakefun/robot/activity/function/BaseFunctionActivity;->onKeyDown(ILandroid/view/KeyEvent;)Z



    move-result p1



    return p1

.end method



.method public onOptionsItemSelected(Landroid/view/MenuItem;)Z

    .locals 2



    .line 878

    invoke-interface {p1}, Landroid/view/MenuItem;->getItemId()I



    move-result v0



    const v1, 0x7f080227



    if-eq v0, v1, :cond_0



    goto :goto_0



    .line 880

    :cond_0

    invoke-direct {p0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->disPlayHelp()V



    .line 883

    :goto_0

    invoke-super {p0, p1}, Lcom/emakefun/robot/activity/function/BaseFunctionActivity;->onOptionsItemSelected(Landroid/view/MenuItem;)Z



    move-result p1



    return p1

.end method



.method protected onPause()V

    .locals 1



    invoke-static {}, Lcom/emakefun/robot/util/ExtraControlsController;->onPause()V

    invoke-static {}, Lcom/emakefun/robot/media/CameraRemoteHelper;->onPause()V






    invoke-static {}, Lcom/emakefun/robot/util/LightController;->stop()V

    invoke-static {}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->onScreenPause()V



    .line 739

        iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSensorManager:Landroid/hardware/SensorManager;
    if-eqz v0, :cond_pause_sensor_done
    invoke-virtual {v0, p0}, Landroid/hardware/SensorManager;->unregisterListener(Landroid/hardware/SensorEventListener;)V
    :cond_pause_sensor_done
    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAlbumOrientationEventListener:Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;
    if-eqz v0, :cond_pause_album_done
    invoke-virtual {v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;->disable()V
    :cond_pause_album_done

    .line 740

    invoke-super {p0}, Lcom/emakefun/robot/activity/function/BaseFunctionActivity;->onPause()V



    return-void

.end method



.method public onProgressChange(Landroid/view/View;I)V

    .locals 2



    if-eqz p1, :cond_0



    invoke-virtual {p1}, Landroid/view/View;->getId()I



    move-result v0



    const v1, 0x7f080299



    if-ne v0, v1, :cond_0



    invoke-static {p2}, Lcom/emakefun/robot/media/ServoSweepHelper;->onProgressChange(I)V



    :cond_0

    return-void

.end method



.method public onProgressChanged(Landroid/view/View;I)V

    .locals 2



    .line 648

    invoke-virtual {p1}, Landroid/view/View;->getId()I



    move-result p1



    packed-switch p1, :pswitch_data_0



    goto :goto_0



    :pswitch_0

    const-string p1, "2"



    .line 663

    invoke-direct {p0, p1, p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSteeringAngle(Ljava/lang/String;I)V



    goto :goto_0



    :pswitch_1

    const-string p1, "3"



    .line 666

    invoke-direct {p0, p1, p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSteeringAngle(Ljava/lang/String;I)V



    goto :goto_0



    :pswitch_2

    const-string p1, "1"



    .line 660

    invoke-direct {p0, p1, p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSteeringAngle(Ljava/lang/String;I)V



    goto :goto_0



    :pswitch_3

    const-string p1, "4"



    .line 669

    invoke-direct {p0, p1, p2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSteeringAngle(Ljava/lang/String;I)V



    goto :goto_0



    .line 650

    :pswitch_4

    invoke-static {p2}, Lcom/emakefun/robot/media/ServoSweepHelper;->onProgressChanged(I)V



    goto :goto_0

    :goto_0

    return-void



    nop



    :pswitch_data_0

    .packed-switch 0x7f080299

        :pswitch_4

        :pswitch_3

        :pswitch_2

        :pswitch_1

        :pswitch_0

    .end packed-switch

.end method



.method protected onResume()V
    .locals 3



    .line 731

    invoke-super {p0}, Lcom/emakefun/robot/activity/function/BaseFunctionActivity;->onResume()V

    invoke-static {p0}, Lcom/emakefun/robot/media/CameraRemoteHelper;->onResume(Landroid/content/Context;)V



    const-string v0, "sensor"



    .line 732

    invoke-virtual {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;



    move-result-object v0



    check-cast v0, Landroid/hardware/SensorManager;



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSensorManager:Landroid/hardware/SensorManager;



    const/4 v1, 0x1



    .line 734

    invoke-virtual {v0, v1}, Landroid/hardware/SensorManager;->getDefaultSensor(I)Landroid/hardware/Sensor;



    move-result-object v0



    iput-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSensor:Landroid/hardware/Sensor;



    
    # Re-register sensor listener if gravity toggle is checked
    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mToggle:Landroid/widget/ToggleButton;
    if-eqz v0, :cond_resume_extra
    invoke-virtual {v0}, Landroid/widget/ToggleButton;->isChecked()Z
    move-result v0
    if-eqz v0, :cond_resume_extra
    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSensorManager:Landroid/hardware/SensorManager;
    if-eqz v0, :cond_resume_extra
    iget-object v1, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mSensor:Landroid/hardware/Sensor;
    if-eqz v1, :cond_resume_extra
    const/4 v2, 0x1
    invoke-virtual {v0, p0, v1, v2}, Landroid/hardware/SensorManager;->registerListener(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;I)Z
    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAlbumOrientationEventListener:Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;
    if-eqz v0, :cond_resume_extra
    invoke-virtual {v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;->enable()V
    :cond_resume_extra

    invoke-static {}, Lcom/emakefun/robot/util/ExtraControlsController;->onResume()V

    invoke-static {}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->onScreenResume()V



    return-void

.end method



.method public onSensorChanged(Landroid/hardware/SensorEvent;)V

    .locals 14



    .line 538

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAlbumOrientationEventListener:Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;



    invoke-virtual {v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;->canDetectOrientation()Z



    move-result v0



    if-eqz v0, :cond_0



    .line 539

    iget-object v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mAlbumOrientationEventListener:Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;



    invoke-virtual {v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy$AlbumOrientationEventListener;->enable()V



    goto :goto_0



    :cond_0

    const-string v0, "chengcj1"



    const-string v1, "Can\'t Detect Orientation"



    .line 541

    invoke-static {v0, v1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I



    .line 545

    :goto_0

    iget-object v0, p1, Landroid/hardware/SensorEvent;->sensor:Landroid/hardware/Sensor;



    if-nez v0, :cond_1



    return-void



    .line 548

    :cond_1

    iget-object v0, p1, Landroid/hardware/SensorEvent;->sensor:Landroid/hardware/Sensor;



    invoke-virtual {v0}, Landroid/hardware/Sensor;->getType()I



    move-result v0



    const/4 v1, 0x1



    if-ne v0, v1, :cond_c



    .line 550

    iget-object v0, p1, Landroid/hardware/SensorEvent;->values:[F



    const/4 v2, 0x0



    aget v0, v0, v2



    .line 551

    iget-object v3, p1, Landroid/hardware/SensorEvent;->values:[F



    aget v3, v3, v1



    .line 552

    iget-object p1, p1, Landroid/hardware/SensorEvent;->values:[F



    const/4 v4, 0x2



    aget p1, p1, v4



    .line 553

    sget-object v4, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->TAG:Ljava/lang/String;



    new-instance v5, Ljava/lang/StringBuilder;



    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V



    const-string v6, "[14] --> gx:"



    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;



    const-string v6, "------gy:"



    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;



    const-string v6, "------gz:"



    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;



    invoke-virtual {v5, p1}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;



    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;



    move-result-object p1



    invoke-static {v1, v4, p1}, Lcom/emakefun/robot/util/LogUtil;->i(ZLjava/lang/String;Ljava/lang/String;)V



    .line 554

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J



    move-result-wide v4



    const/high16 p1, -0x3fc00000    # -3.0f



    const v6, 0xffff



    const/16 v7, 0x96



    const-wide/high16 v8, 0x4024000000000000L    # 10.0



    const-wide/16 v10, 0x32



    cmpg-float p1, v0, p1



    if-gez p1, :cond_3



    .line 557

    iget-wide v12, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    sub-long v12, v4, v12



    cmp-long p1, v12, v10



    if-gez p1, :cond_2



    return-void



    .line 561

    :cond_2

    iput-wide v4, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    mul-float v0, v0, v0



    mul-float v3, v3, v3



    add-float/2addr v0, v3



    float-to-double v10, v0



    .line 562

    invoke-static {v10, v11}, Ljava/lang/Math;->sqrt(D)D



    move-result-wide v10



    mul-double v10, v10, v8



    double-to-int p1, v10



    .line 563

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSpeed(I)V



    



    .line 566

    sget-object p1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->TAG:Ljava/lang/String;



    const-string v0, "[10] --> go forward..."



    invoke-static {v1, p1, v0}, Lcom/emakefun/robot/util/LogUtil;->i(ZLjava/lang/String;Ljava/lang/String;)V



    goto/16 :goto_1



    :cond_3

    const/high16 p1, 0x40400000    # 3.0f



    cmpl-float p1, v0, p1



    if-lez p1, :cond_5



    .line 569

    iget-wide v12, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    sub-long v12, v4, v12



    cmp-long p1, v12, v10



    if-gez p1, :cond_4



    return-void



    .line 573

    :cond_4

    iput-wide v4, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    mul-float v0, v0, v0



    mul-float v3, v3, v3



    add-float/2addr v0, v3



    float-to-double v10, v0



    .line 574

    invoke-static {v10, v11}, Ljava/lang/Math;->sqrt(D)D



    move-result-wide v10



    mul-double v10, v10, v8



    double-to-int p1, v10



    .line 575

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSpeed(I)V



    



    .line 578

    sget-object p1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->TAG:Ljava/lang/String;



    const-string v0, "[11] --> go backward..."



    invoke-static {v1, p1, v0}, Lcom/emakefun/robot/util/LogUtil;->i(ZLjava/lang/String;Ljava/lang/String;)V



    goto/16 :goto_1



    :cond_5

    const/high16 p1, -0x3f800000    # -4.0f



    cmpg-float p1, v3, p1



    if-gez p1, :cond_7



    .line 581

    iget-wide v12, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    sub-long v12, v4, v12



    cmp-long p1, v12, v10



    if-gez p1, :cond_6



    return-void



    .line 585

    :cond_6

    iput-wide v4, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    .line 586

    sget-object p1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->TAG:Ljava/lang/String;



    const-string v10, "[12] --> turn left..."



    invoke-static {v1, p1, v10}, Lcom/emakefun/robot/util/LogUtil;->i(ZLjava/lang/String;Ljava/lang/String;)V



    mul-float v0, v0, v0



    mul-float v3, v3, v3



    add-float/2addr v0, v3



    float-to-double v0, v0



    .line 588

    invoke-static {v0, v1}, Ljava/lang/Math;->sqrt(D)D



    move-result-wide v0



    mul-double v0, v0, v8



    double-to-int p1, v0



    .line 589

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSpeed(I)V



    



    goto :goto_1



    :cond_7

    const/high16 p1, 0x40800000    # 4.0f



    cmpl-float p1, v3, p1



    if-lez p1, :cond_9



    .line 593

    iget-wide v12, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    sub-long v12, v4, v12



    cmp-long p1, v12, v10



    if-gez p1, :cond_8



    return-void



    .line 597

    :cond_8

    iput-wide v4, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    mul-float v0, v0, v0



    mul-float v3, v3, v3



    add-float/2addr v0, v3



    float-to-double v10, v0



    .line 598

    invoke-static {v10, v11}, Ljava/lang/Math;->sqrt(D)D



    move-result-wide v10



    mul-double v10, v10, v8



    double-to-int p1, v10



    .line 599

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSpeed(I)V



    



    .line 602

    sget-object p1, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->TAG:Ljava/lang/String;



    const-string v0, "[13] --> turn right..."



    invoke-static {v1, p1, v0}, Lcom/emakefun/robot/util/LogUtil;->i(ZLjava/lang/String;Ljava/lang/String;)V



    goto :goto_1



    .line 605

    :cond_9

    iget-wide v12, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    sub-long v12, v4, v12



    cmp-long p1, v12, v10



    if-gez p1, :cond_a



    return-void



    .line 609

    :cond_a

    iput-wide v4, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime1:J



    mul-float v0, v0, v0



    mul-float v3, v3, v3



    add-float/2addr v0, v3



    float-to-double v0, v0



    .line 610

    invoke-static {v0, v1}, Ljava/lang/Math;->sqrt(D)D



    move-result-wide v0



    mul-double v0, v0, v8



    double-to-int p1, v0



    .line 611

    invoke-direct {p0, p1}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSpeed(I)V



    .line 613

    invoke-virtual {p0, v2}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->onAnimated(Z)V



    const v2, 0xffff



    .line 616

    :goto_1

    iget-wide v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime:J



    sub-long v0, v4, v0



    const-wide/16 v7, 0x50



    cmp-long p1, v0, v7



    if-gez p1, :cond_b



    return-void



    .line 620

    :cond_b

    iput-wide v4, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->lastTempTime:J



    if-ne v2, v6, :cond_c



    .line 623

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;



    move-result-object p1



    invoke-static {}, Lcom/emakefun/robot/util/LightController;->onDriveFrame()V



    invoke-virtual {p1}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendResetData_Stop()V



    :cond_c

    return-void

.end method



.method protected onStart()V
    .locals 5

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;
    move-result-object v0
    invoke-virtual {v0}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendResetData_Stop()V

    const v0, 0xffff
    iput v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->second_angle:I
    const/4 v0, -0x1
    iput v0, p0, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->mCarAngle:I

    const/4 v0, 0x0
    invoke-static {v0}, Lcom/emakefun/robot/util/StreamToolUtil;->intToCByte1(I)[B
    move-result-object v0

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;
    move-result-object v1
    const/16 v2, 0xc
    invoke-virtual {v1, v2, v0}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendData(B[B)V

    const/16 v0, 0x5a
    invoke-direct {p0, v0}, Lcom/emakefun/robot/activity/function/RemoteControlActiviy;->sendSteeringAngle(I)V

    invoke-super {p0}, Lcom/emakefun/robot/activity/function/BaseFunctionActivity;->onStart()V
    return-void
.end method



.method public onStartChange(Landroid/view/View;)V

    .locals 0



    return-void

.end method



.method protected onStop()V

    .locals 1






    invoke-static {}, Lcom/emakefun/robot/util/LightController;->stop()V

    invoke-static {}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->onScreenPause()V



    .line 745

    invoke-static {}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;



    move-result-object v0



    invoke-virtual {v0}, Lcom/emakefun/robot/protocol/ProtocolImpl;->sendResetData_Stop()V



    .line 746

    invoke-super {p0}, Lcom/emakefun/robot/activity/function/BaseFunctionActivity;->onStop()V



    return-void

.end method

