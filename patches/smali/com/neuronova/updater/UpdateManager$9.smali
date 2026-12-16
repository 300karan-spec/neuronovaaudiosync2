.class Lcom/neuronova/updater/UpdateManager$9;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->startFastCyberDownload(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;IZ)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$apkUrl:Ljava/lang/String;

.field final synthetic val$expectedVersionCode:I

.field final synthetic val$versionName:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;Landroid/app/Activity;ILjava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 678
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$9;->val$apkUrl:Ljava/lang/String;

    iput-object p2, p0, Lcom/neuronova/updater/UpdateManager$9;->val$activity:Landroid/app/Activity;

    iput p3, p0, Lcom/neuronova/updater/UpdateManager$9;->val$expectedVersionCode:I

    iput-object p4, p0, Lcom/neuronova/updater/UpdateManager$9;->val$versionName:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 25

    .line 681
    move-object/from16 v1, p0

    .line 682
    nop

    .line 683
    nop

    .line 686
    const/4 v2, 0x0

    :try_start_0
    iget-object v0, v1, Lcom/neuronova/updater/UpdateManager$9;->val$apkUrl:Ljava/lang/String;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_b
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 687
    const/4 v4, 0x0

    const/4 v5, 0x0

    .line 689
    :goto_0
    const/16 v6, 0xa

    if-ge v4, v6, :cond_3

    .line 690
    :try_start_1
    new-instance v6, Ljava/net/URL;

    invoke-direct {v6, v0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 691
    invoke-static {v6}, Lcom/neuronova/updater/UpdateManager;->openInternetConnection(Ljava/net/URL;)Ljava/net/HttpURLConnection;

    move-result-object v5

    .line 692
    const/16 v6, 0x61a8

    invoke-virtual {v5, v6}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 693
    const v6, 0x88b8

    invoke-virtual {v5, v6}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 694
    invoke-virtual {v5, v2}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    .line 695
    const-string v6, "User-Agent"

    const-string v7, "Neuronova-App"

    invoke-virtual {v5, v6, v7}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 696
    const-string v6, "Accept-Encoding"

    const-string v7, "identity"

    invoke-virtual {v5, v6, v7}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 697
    invoke-virtual {v5, v2}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    .line 699
    invoke-virtual {v5}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v6

    .line 700
    const/16 v7, 0x12d

    if-eq v6, v7, :cond_0

    const/16 v7, 0x12e

    if-eq v6, v7, :cond_0

    const/16 v7, 0x133

    if-eq v6, v7, :cond_0

    const/16 v7, 0x134

    if-ne v6, v7, :cond_1

    .line 703
    :cond_0
    const-string v7, "Location"

    invoke-virtual {v5, v7}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 704
    invoke-virtual {v5}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 705
    if-eqz v7, :cond_1

    .line 706
    new-instance v6, Ljava/net/URL;

    new-instance v8, Ljava/net/URL;

    invoke-direct {v8, v0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-direct {v6, v8, v7}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    .line 707
    invoke-virtual {v6}, Ljava/net/URL;->toExternalForm()Ljava/lang/String;

    move-result-object v0

    .line 708
    add-int/lit8 v4, v4, 0x1

    .line 709
    goto :goto_0

    .line 712
    :cond_1
    const/16 v4, 0xc8

    if-ne v6, v4, :cond_2

    goto :goto_2

    .line 713
    :cond_2
    new-instance v4, Ljava/io/IOException;

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "HTTP download failed: response code "

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " for URL: "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v4, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v4
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 807
    :catch_0
    move-exception v0

    move-object v3, v5

    const/4 v4, 0x0

    const/4 v7, 0x0

    :goto_1
    const/16 v16, 0x0

    goto/16 :goto_10

    .line 718
    :cond_3
    :goto_2
    :try_start_2
    invoke-virtual {v5}, Ljava/net/HttpURLConnection;->getContentLengthLong()J

    move-result-wide v6

    invoke-static {v6, v7}, Lcom/neuronova/updater/UpdateManager;->access$1802(J)J

    .line 719
    new-instance v4, Ljava/io/BufferedInputStream;

    invoke-virtual {v5}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v0

    const/high16 v6, 0x20000

    invoke-direct {v4, v0, v6}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;I)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_a
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 720
    :try_start_3
    new-instance v7, Ljava/io/FileOutputStream;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v0

    invoke-direct {v7, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_9
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 722
    :try_start_4
    new-array v0, v6, [B

    .line 724
    nop

    .line 725
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v8

    .line 726
    const-wide/16 v10, 0x0

    move-wide v12, v10

    move-wide v14, v12

    .line 728
    :goto_3
    invoke-virtual {v4, v0}, Ljava/io/InputStream;->read([B)I

    move-result v6

    const/4 v3, -0x1

    if-eq v6, v3, :cond_b

    .line 729
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1200()Z

    move-result v3
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_8
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    if-eqz v3, :cond_6

    .line 730
    :try_start_5
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->close()V

    .line 731
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v0

    if-eqz v0, :cond_4

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->delete()Z
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_4
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    .line 826
    :cond_4
    :try_start_6
    invoke-virtual {v4}, Ljava/io/InputStream;->close()V
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_1

    goto :goto_4

    :catch_1
    move-exception v0

    .line 827
    :goto_4
    :try_start_7
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->close()V
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_2

    goto :goto_5

    :catch_2
    move-exception v0

    .line 828
    :goto_5
    if-eqz v5, :cond_5

    :try_start_8
    invoke-virtual {v5}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_8
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_8} :catch_3

    goto :goto_6

    :catch_3
    move-exception v0

    .line 732
    :cond_5
    :goto_6
    return-void

    .line 807
    :catch_4
    move-exception v0

    move-object v3, v5

    goto :goto_1

    .line 734
    :cond_6
    :try_start_9
    invoke-virtual {v7, v0, v2, v6}, Ljava/io/FileOutputStream;->write([BII)V
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_8
    .catchall {:try_start_9 .. :try_end_9} :catchall_0

    .line 735
    const/16 v16, 0x0

    int-to-long v2, v6

    add-long/2addr v12, v2

    .line 736
    :try_start_a
    invoke-static {v12, v13}, Lcom/neuronova/updater/UpdateManager;->access$1902(J)J

    .line 738
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    .line 739
    sub-long v17, v2, v14

    const-wide/16 v19, 0x50

    cmp-long v6, v17, v19

    if-lez v6, :cond_a

    .line 740
    nop

    .line 741
    nop

    .line 742
    sub-long v14, v2, v8

    .line 743
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1800()J

    move-result-wide v17

    cmp-long v6, v17, v10

    if-lez v6, :cond_7

    const-wide/16 v17, 0x64

    mul-long v17, v17, v12

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1800()J

    move-result-wide v19

    move-wide/from16 v23, v10

    div-long v10, v17, v19

    long-to-int v6, v10

    goto :goto_7

    :cond_7
    move-wide/from16 v23, v10

    const/4 v6, 0x0

    .line 744
    :goto_7
    long-to-float v10, v12

    const/high16 v11, 0x49800000    # 1048576.0f

    div-float/2addr v10, v11

    .line 745
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1800()J

    move-result-wide v17

    const/16 v19, 0x0

    cmp-long v20, v17, v23

    if-lez v20, :cond_8

    move-wide/from16 v17, v12

    const/high16 v13, 0x49800000    # 1048576.0f

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1800()J

    move-result-wide v11

    long-to-float v11, v11

    div-float/2addr v11, v13

    goto :goto_8

    :cond_8
    move-wide/from16 v17, v12

    const/4 v11, 0x0

    .line 746
    :goto_8
    cmp-long v12, v14, v23

    if-lez v12, :cond_9

    long-to-float v12, v14

    const/high16 v13, 0x447a0000    # 1000.0f

    div-float/2addr v12, v13

    div-float v19, v10, v12

    :cond_9
    invoke-static/range {v19 .. v19}, Lcom/neuronova/updater/UpdateManager;->access$2002(F)F

    .line 749
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$2100()Landroid/os/Handler;

    move-result-object v12

    new-instance v13, Lcom/neuronova/updater/UpdateManager$9$1;

    invoke-direct {v13, v1, v6, v10, v11}, Lcom/neuronova/updater/UpdateManager$9$1;-><init>(Lcom/neuronova/updater/UpdateManager$9;IFF)V

    invoke-virtual {v12, v13}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 765
    iget-object v10, v1, Lcom/neuronova/updater/UpdateManager$9;->val$activity:Landroid/app/Activity;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1800()J

    move-result-wide v21

    move-wide/from16 v19, v17

    move/from16 v18, v6

    move-object/from16 v17, v10

    invoke-static/range {v17 .. v22}, Lcom/neuronova/updater/UpdateManager;->access$2200(Landroid/content/Context;IJJ)V

    move-wide/from16 v17, v19

    move-wide v14, v2

    goto :goto_9

    .line 739
    :cond_a
    move-wide/from16 v23, v10

    move-wide/from16 v17, v12

    .line 767
    :goto_9
    move-wide/from16 v12, v17

    move-wide/from16 v10, v23

    const/4 v2, 0x0

    goto/16 :goto_3

    .line 769
    :cond_b
    const/16 v16, 0x0

    invoke-virtual {v7}, Ljava/io/FileOutputStream;->flush()V

    .line 770
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->close()V
    :try_end_a
    .catch Ljava/lang/Exception; {:try_start_a .. :try_end_a} :catch_7
    .catchall {:try_start_a .. :try_end_a} :catchall_0

    .line 771
    nop

    .line 773
    :try_start_b
    sput-boolean v16, Lcom/neuronova/updater/UpdateManager;->sDownloadInProgress:Z

    .line 776
    iget-object v0, v1, Lcom/neuronova/updater/UpdateManager$9;->val$activity:Landroid/app/Activity;

    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$500()Ljava/io/File;

    move-result-object v2

    iget v3, v1, Lcom/neuronova/updater/UpdateManager$9;->val$expectedVersionCode:I

    invoke-static {v0, v2, v3}, Lcom/neuronova/updater/UpdateManager;->access$2300(Landroid/content/Context;Ljava/io/File;I)Z

    move-result v0

    .line 778
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$2100()Landroid/os/Handler;

    move-result-object v2

    new-instance v3, Lcom/neuronova/updater/UpdateManager$9$2;

    iget-object v6, v1, Lcom/neuronova/updater/UpdateManager$9;->val$activity:Landroid/app/Activity;

    iget-object v7, v1, Lcom/neuronova/updater/UpdateManager$9;->val$versionName:Ljava/lang/String;

    invoke-direct {v3, v1, v0, v6, v7}, Lcom/neuronova/updater/UpdateManager$9$2;-><init>(Lcom/neuronova/updater/UpdateManager$9;ZLandroid/app/Activity;Ljava/lang/String;)V

    invoke-virtual {v2, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_6
    .catchall {:try_start_b .. :try_end_b} :catchall_1

    .line 826
    :try_start_c
    invoke-virtual {v4}, Ljava/io/InputStream;->close()V
    :try_end_c
    .catch Ljava/lang/Exception; {:try_start_c .. :try_end_c} :catch_5

    goto :goto_a

    :catch_5
    move-exception v0

    .line 827
    :goto_a
    nop

    .line 828
    if-eqz v5, :cond_f

    :try_start_d
    invoke-virtual {v5}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_d} :catch_e

    goto/16 :goto_13

    .line 807
    :catch_6
    move-exception v0

    goto :goto_c

    :catch_7
    move-exception v0

    goto :goto_b

    .line 826
    :catchall_0
    move-exception v0

    move-object v2, v0

    goto/16 :goto_14

    .line 807
    :catch_8
    move-exception v0

    const/16 v16, 0x0

    :goto_b
    move-object v3, v5

    goto :goto_10

    .line 826
    :catchall_1
    move-exception v0

    move-object v2, v0

    move-object v3, v4

    goto :goto_d

    .line 807
    :catch_9
    move-exception v0

    const/16 v16, 0x0

    :goto_c
    move-object v3, v5

    goto :goto_f

    .line 826
    :catchall_2
    move-exception v0

    move-object v2, v0

    const/4 v3, 0x0

    goto :goto_d

    .line 807
    :catch_a
    move-exception v0

    const/16 v16, 0x0

    move-object v3, v5

    goto :goto_e

    .line 826
    :catchall_3
    move-exception v0

    move-object v2, v0

    const/4 v3, 0x0

    const/4 v5, 0x0

    :goto_d
    const/4 v7, 0x0

    goto :goto_15

    .line 807
    :catch_b
    move-exception v0

    const/16 v16, 0x0

    const/4 v3, 0x0

    :goto_e
    const/4 v4, 0x0

    :goto_f
    const/4 v7, 0x0

    .line 808
    :goto_10
    :try_start_e
    const-string v2, "NeuronovaUpdate"

    const-string v5, "Download error"

    invoke-static {v2, v5, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 809
    sput-boolean v16, Lcom/neuronova/updater/UpdateManager;->sDownloadInProgress:Z

    .line 810
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$1200()Z

    move-result v0

    if-nez v0, :cond_c

    .line 811
    invoke-static {}, Lcom/neuronova/updater/UpdateManager;->access$2100()Landroid/os/Handler;

    move-result-object v0

    new-instance v2, Lcom/neuronova/updater/UpdateManager$9$3;

    iget-object v5, v1, Lcom/neuronova/updater/UpdateManager$9;->val$activity:Landroid/app/Activity;

    invoke-direct {v2, v1, v5}, Lcom/neuronova/updater/UpdateManager$9$3;-><init>(Lcom/neuronova/updater/UpdateManager$9;Landroid/app/Activity;)V

    invoke-virtual {v0, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_4

    .line 826
    :cond_c
    if-eqz v4, :cond_d

    :try_start_f
    invoke-virtual {v4}, Ljava/io/InputStream;->close()V
    :try_end_f
    .catch Ljava/lang/Exception; {:try_start_f .. :try_end_f} :catch_c

    goto :goto_11

    :catch_c
    move-exception v0

    .line 827
    :cond_d
    :goto_11
    if-eqz v7, :cond_e

    :try_start_10
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->close()V
    :try_end_10
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_10} :catch_d

    goto :goto_12

    :catch_d
    move-exception v0

    .line 828
    :cond_e
    :goto_12
    if-eqz v3, :cond_f

    :try_start_11
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_11
    .catch Ljava/lang/Exception; {:try_start_11 .. :try_end_11} :catch_e

    goto :goto_13

    :catch_e
    move-exception v0

    .line 829
    nop

    .line 830
    :cond_f
    :goto_13
    return-void

    .line 826
    :catchall_4
    move-exception v0

    move-object v2, v0

    move-object v5, v3

    :goto_14
    move-object v3, v4

    :goto_15
    if-eqz v3, :cond_10

    :try_start_12
    invoke-virtual {v3}, Ljava/io/InputStream;->close()V
    :try_end_12
    .catch Ljava/lang/Exception; {:try_start_12 .. :try_end_12} :catch_f

    goto :goto_16

    :catch_f
    move-exception v0

    .line 827
    :cond_10
    :goto_16
    if-eqz v7, :cond_11

    :try_start_13
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->close()V
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_13} :catch_10

    goto :goto_17

    :catch_10
    move-exception v0

    .line 828
    :cond_11
    :goto_17
    if-eqz v5, :cond_12

    :try_start_14
    invoke-virtual {v5}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_14
    .catch Ljava/lang/Exception; {:try_start_14 .. :try_end_14} :catch_11

    goto :goto_18

    :catch_11
    move-exception v0

    .line 829
    :cond_12
    :goto_18
    throw v2
.end method
