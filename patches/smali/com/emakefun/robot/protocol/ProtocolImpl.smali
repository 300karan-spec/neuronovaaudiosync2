.class public Lcom/emakefun/robot/protocol/ProtocolImpl;
.super Ljava/lang/Object;
.source "ProtocolImpl.java"

# interfaces
.implements Lcom/emakefun/robot/protocol/ProtocolInterface;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;
    }
.end annotation


# static fields
.field private static TAG:Ljava/lang/String;

.field public static mProtocol:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

.field public static mProtocolImpl:Lcom/emakefun/robot/protocol/ProtocolImpl;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 15
    const-class v0, Lcom/emakefun/robot/protocol/ProtocolImpl;

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl;->TAG:Ljava/lang/String;

    return-void
.end method

.method private constructor <init>()V
    .locals 2

    .line 26
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 27
    invoke-direct {p0}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getCurrentProtocol()Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    move-result-object v0

    sput-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocol:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    .line 28
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-direct {p0}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getCurrentProtocol()Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    const-string v1, ""

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "CurrentProtocol"

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    return-void
.end method

.method private getCurrentProtocol()Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;
    .locals 1

    .line 43
    sget-boolean v0, Lcom/emakefun/robot/activity/CarModeSelectionActivity;->iswifi:Z

    if-eqz v0, :cond_0

    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;->E_PROTOCOL_WIFI:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    goto :goto_0

    :cond_0
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;->E_PROTOCOL_BLUETOOTH:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    :goto_0
    return-object v0
.end method

.method public static getInstance()Lcom/emakefun/robot/protocol/ProtocolImpl;
    .locals 2

    .line 32
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocolImpl:Lcom/emakefun/robot/protocol/ProtocolImpl;

    if-nez v0, :cond_0

    .line 33
    new-instance v0, Lcom/emakefun/robot/protocol/ProtocolImpl;

    invoke-direct {v0}, Lcom/emakefun/robot/protocol/ProtocolImpl;-><init>()V

    sput-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocolImpl:Lcom/emakefun/robot/protocol/ProtocolImpl;

    goto :goto_0

    .line 35
    :cond_0
    invoke-direct {v0}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getCurrentProtocol()Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    move-result-object v0

    sput-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocol:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    .line 36
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v1, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocolImpl:Lcom/emakefun/robot/protocol/ProtocolImpl;

    invoke-direct {v1}, Lcom/emakefun/robot/protocol/ProtocolImpl;->getCurrentProtocol()Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    const-string v1, ""

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "sSSS"

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 38
    :goto_0
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocolImpl:Lcom/emakefun/robot/protocol/ProtocolImpl;

    return-object v0
.end method


# virtual methods
.method public notify(Landroid/os/Handler;)V
    .locals 2

    invoke-static {}, Lcom/emakefun/robot/protocol/PacketReceiverHelper;->reset()V

    .line 75
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl$2;->$SwitchMap$com$emakefun$robot$protocol$ProtocolImpl$ProtocolEnum:[I

    sget-object v1, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocol:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    invoke-virtual {v1}, Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;->ordinal()I

    move-result v1

    aget v0, v0, v1

    const/4 v1, 0x1

    if-eq v0, v1, :cond_1

    const/4 v1, 0x2

    if-eq v0, v1, :cond_0

    .line 93
    sget-object p1, Lcom/emakefun/robot/protocol/ProtocolImpl;->TAG:Ljava/lang/String;

    const-string v0, "initDevice: error"

    invoke-static {p1, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 89
    :cond_0
    invoke-static {}, Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;->getInstance()Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;

    move-result-object v0

    invoke-virtual {v0, p1}, Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;->getData(Landroid/os/Handler;)V

    goto :goto_0

    .line 77
    :cond_1
    invoke-static {}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->getInstance()Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;

    move-result-object v0

    new-instance v1, Lcom/emakefun/robot/protocol/ProtocolImpl$1;

    invoke-direct {v1, p0, p1}, Lcom/emakefun/robot/protocol/ProtocolImpl$1;-><init>(Lcom/emakefun/robot/protocol/ProtocolImpl;Landroid/os/Handler;)V

    invoke-virtual {v0, v1}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->notify(Lcom/emakefun/robot/blockly/bleutils/callback/OnReceiverCallback;)V

    :goto_0
    return-void
.end method

.method public readData(Landroid/os/Handler;)V
    .locals 2

    .line 100
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl$2;->$SwitchMap$com$emakefun$robot$protocol$ProtocolImpl$ProtocolEnum:[I

    sget-object v1, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocol:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    invoke-virtual {v1}, Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;->ordinal()I

    move-result v1

    aget v0, v0, v1

    const/4 v1, 0x1

    if-eq v0, v1, :cond_0

    const/4 p1, 0x2

    if-eq v0, p1, :cond_1

    .line 108
    sget-object p1, Lcom/emakefun/robot/protocol/ProtocolImpl;->TAG:Ljava/lang/String;

    const-string v0, "initDevice: sendData"

    invoke-static {p1, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 102
    :cond_0
    invoke-static {}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->getInstance()Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;

    move-result-object v0

    invoke-virtual {v0, p1}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->readData(Landroid/os/Handler;)V

    :cond_1
    :goto_0
    return-void
.end method

.method public sendData(B[B)V
    .locals 4

    .line 49
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl$2;->$SwitchMap$com$emakefun$robot$protocol$ProtocolImpl$ProtocolEnum:[I

    sget-object v1, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocol:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    invoke-virtual {v1}, Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;->ordinal()I

    move-result v1

    aget v0, v0, v1

    const/4 v1, 0x2

    const/4 v2, 0x1

    if-eq v0, v2, :cond_1

    if-eq v0, v1, :cond_0

    .line 69
    sget-object p1, Lcom/emakefun/robot/protocol/ProtocolImpl;->TAG:Ljava/lang/String;

    const-string p2, "initDevice: sendData"

    invoke-static {p1, p2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 65
    :cond_0
    invoke-static {}, Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;->getInstance()Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;

    move-result-object v0

    invoke-virtual {v0, p1, p2}, Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;->sendData(B[B)V

    goto :goto_0

    .line 51
    :cond_1
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl$2;->$SwitchMap$com$emakefun$robot$data$PublicData$RobotType:[I

    sget-object v3, Lcom/emakefun/robot/data/PublicData;->robotType:Lcom/emakefun/robot/data/PublicData$RobotType;

    invoke-virtual {v3}, Lcom/emakefun/robot/data/PublicData$RobotType;->ordinal()I

    move-result v3

    aget v0, v0, v3

    if-eq v0, v2, :cond_2

    if-eq v0, v1, :cond_3

    .line 60
    invoke-static {}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->getInstance()Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;

    move-result-object v0

    invoke-virtual {v0, p1, p2}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->sendData(B[B)V

    goto :goto_0

    .line 53
    :cond_2
    invoke-static {}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->getInstance()Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;

    move-result-object v0

    invoke-virtual {v0, p1, p2}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->sendDataLot(B[B)V

    :cond_3
    :goto_0
    return-void
.end method

.method public sendResetData()V
    .locals 2

    .line 114
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl$2;->$SwitchMap$com$emakefun$robot$protocol$ProtocolImpl$ProtocolEnum:[I

    sget-object v1, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocol:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    invoke-virtual {v1}, Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;->ordinal()I

    move-result v1

    aget v0, v0, v1

    const/4 v1, 0x1

    if-eq v0, v1, :cond_1

    const/4 v1, 0x2

    if-eq v0, v1, :cond_0

    .line 123
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl;->TAG:Ljava/lang/String;

    const-string v1, "initDevice: sendData"

    invoke-static {v0, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 119
    :cond_0
    invoke-static {}, Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;->getInstance()Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;

    move-result-object v0

    invoke-virtual {v0}, Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;->sendResetData()V

    goto :goto_0

    .line 116
    :cond_1
    invoke-static {}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->getInstance()Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;

    move-result-object v0

    invoke-virtual {v0}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->sendResetData()V

    :goto_0
    return-void
.end method

.method public sendResetData_Stop()V
    .locals 2

    invoke-static {}, Lcom/neuronova/audiobackup/audio/ThrottleSoundEngine;->onStopCommand()V

    .line 129
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl$2;->$SwitchMap$com$emakefun$robot$protocol$ProtocolImpl$ProtocolEnum:[I

    sget-object v1, Lcom/emakefun/robot/protocol/ProtocolImpl;->mProtocol:Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;

    invoke-virtual {v1}, Lcom/emakefun/robot/protocol/ProtocolImpl$ProtocolEnum;->ordinal()I

    move-result v1

    aget v0, v0, v1

    const/4 v1, 0x1

    if-eq v0, v1, :cond_1

    const/4 v1, 0x2

    if-eq v0, v1, :cond_0

    .line 138
    sget-object v0, Lcom/emakefun/robot/protocol/ProtocolImpl;->TAG:Ljava/lang/String;

    const-string v1, "initDevice: sendData"

    invoke-static {v0, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 134
    :cond_0
    invoke-static {}, Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;->getInstance()Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;

    move-result-object v0

    invoke-virtual {v0}, Lcom/emakefun/robot/protocol/wifi/WifiConnectManger;->sendResetData_Stop()V

    goto :goto_0

    .line 131
    :cond_1
    invoke-static {}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->getInstance()Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;

    move-result-object v0

    invoke-virtual {v0}, Lcom/emakefun/robot/protocol/bluetooth/BluetoothUtils;->sendResetData_Stop()V

    :goto_0
    return-void
.end method
