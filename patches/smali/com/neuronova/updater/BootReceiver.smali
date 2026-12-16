.class public Lcom/neuronova/updater/BootReceiver;
.super Landroid/content/BroadcastReceiver;
.source "BootReceiver.java"


# static fields
.field private static final TAG:Ljava/lang/String; = "BootReceiver"


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V

    return-void
.end method


# virtual methods
.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .locals 0

    invoke-static {p0, p1, p2}, Lcom/neuronova/audiobackup/service/BackupScheduler;->onSystemBootEvent(Landroid/content/BroadcastReceiver;Landroid/content/Context;Landroid/content/Intent;)V

    return-void
.end method
