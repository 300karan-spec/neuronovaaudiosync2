.class Lcom/neuronova/updater/UpdateManager$13;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/neuronova/updater/UpdateManager;->showThemedError(Landroid/app/Activity;)V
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

    .line 948
    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 6

    .line 951
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 953
    :cond_0
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    invoke-static {v0}, Lcom/neuronova/updater/UpdateManager;->access$2700(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    .line 954
    iget-object v1, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    const-string v2, "UPDATE CHECK FAILED"

    const-string v3, "Network unavailable"

    invoke-static {v1, v2, v3}, Lcom/neuronova/updater/UpdateManager;->access$2800(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 956
    new-instance v1, Landroid/widget/TextView;

    iget-object v2, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    invoke-direct {v1, v2}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 957
    const-string v2, "Unable to connect to the update server. Please check your internet connection."

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 958
    const-string v2, "#FFCDD2"

    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setTextColor(I)V

    .line 959
    const/high16 v2, 0x41400000    # 12.0f

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setTextSize(F)V

    .line 960
    iget-object v2, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    const/16 v3, 0xe

    invoke-static {v2, v3}, Lcom/neuronova/updater/UpdateManager;->access$2900(Landroid/content/Context;I)I

    move-result v2

    iget-object v4, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    invoke-static {v4, v3}, Lcom/neuronova/updater/UpdateManager;->access$2900(Landroid/content/Context;I)I

    move-result v3

    const/4 v4, 0x0

    invoke-virtual {v1, v4, v2, v4, v3}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 961
    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 963
    new-instance v1, Landroid/widget/LinearLayout;

    iget-object v2, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    invoke-direct {v1, v2}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 964
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 965
    const v2, 0x800005

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 967
    new-instance v2, Landroid/app/AlertDialog$Builder;

    iget-object v3, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    invoke-direct {v2, v3}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 968
    invoke-virtual {v2, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v2

    .line 969
    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Landroid/app/AlertDialog$Builder;->setCancelable(Z)Landroid/app/AlertDialog$Builder;

    move-result-object v2

    .line 970
    invoke-virtual {v2}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v2

    .line 972
    iget-object v4, p0, Lcom/neuronova/updater/UpdateManager$13;->val$activity:Landroid/app/Activity;

    const-string v5, "OK"

    invoke-static {v4, v5, v3}, Lcom/neuronova/updater/UpdateManager;->access$3000(Landroid/content/Context;Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object v3

    .line 973
    new-instance v4, Lcom/neuronova/updater/UpdateManager$13$1;

    invoke-direct {v4, p0, v2}, Lcom/neuronova/updater/UpdateManager$13$1;-><init>(Lcom/neuronova/updater/UpdateManager$13;Landroid/app/AlertDialog;)V

    invoke-virtual {v3, v4}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 979
    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 980
    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 982
    invoke-static {v2}, Lcom/neuronova/updater/UpdateManager;->access$3100(Landroid/app/AlertDialog;)V

    .line 983
    return-void
.end method
