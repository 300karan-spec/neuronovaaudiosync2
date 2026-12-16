.class public Lcom/neuronova/updater/UpdateManager$CyberProgressBar;
.super Landroid/view/View;
.source "UpdateManager.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/neuronova/updater/UpdateManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "CyberProgressBar"
.end annotation


# instance fields
.field private mAnimator:Landroid/animation/ValueAnimator;

.field private final mBorderPaint:Landroid/graphics/Paint;

.field private final mClipPath:Landroid/graphics/Path;

.field private mProgress:I

.field private final mProgressPaint:Landroid/graphics/Paint;

.field private mStripeOffset:F

.field private final mStripePaint:Landroid/graphics/Paint;

.field private final mTrackPaint:Landroid/graphics/Paint;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    .line 1107
    invoke-direct {p0, p1}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 1097
    const/4 p1, 0x0

    iput p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mProgress:I

    .line 1098
    const/4 p1, 0x0

    iput p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mStripeOffset:F

    .line 1099
    new-instance p1, Landroid/graphics/Paint;

    const/4 v0, 0x1

    invoke-direct {p1, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mTrackPaint:Landroid/graphics/Paint;

    .line 1100
    new-instance p1, Landroid/graphics/Paint;

    invoke-direct {p1, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mBorderPaint:Landroid/graphics/Paint;

    .line 1101
    new-instance p1, Landroid/graphics/Paint;

    invoke-direct {p1, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mProgressPaint:Landroid/graphics/Paint;

    .line 1102
    new-instance p1, Landroid/graphics/Paint;

    invoke-direct {p1, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mStripePaint:Landroid/graphics/Paint;

    .line 1103
    new-instance p1, Landroid/graphics/Path;

    invoke-direct {p1}, Landroid/graphics/Path;-><init>()V

    iput-object p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mClipPath:Landroid/graphics/Path;

    .line 1108
    invoke-direct {p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->init()V

    .line 1109
    return-void
.end method

.method static synthetic access$3202(Lcom/neuronova/updater/UpdateManager$CyberProgressBar;F)F
    .locals 0

    .line 1096
    iput p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mStripeOffset:F

    return p1
.end method

.method private init()V
    .locals 5

    .line 1112
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mTrackPaint:Landroid/graphics/Paint;

    const-string v1, "#1500E5FF"

    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1113
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mTrackPaint:Landroid/graphics/Paint;

    sget-object v1, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1115
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mBorderPaint:Landroid/graphics/Paint;

    const-string v1, "#3300E5FF"

    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1116
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mBorderPaint:Landroid/graphics/Paint;

    sget-object v1, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1117
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mBorderPaint:Landroid/graphics/Paint;

    invoke-virtual {p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->getContext()Landroid/content/Context;

    move-result-object v1

    const/4 v2, 0x1

    invoke-static {v1, v2}, Lcom/neuronova/updater/UpdateManager;->access$2900(Landroid/content/Context;I)I

    move-result v1

    int-to-float v1, v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1119
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mProgressPaint:Landroid/graphics/Paint;

    const-string v1, "#00B0FF"

    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1120
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mProgressPaint:Landroid/graphics/Paint;

    sget-object v1, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1122
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mStripePaint:Landroid/graphics/Paint;

    const-string v1, "#00E5FF"

    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1123
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mStripePaint:Landroid/graphics/Paint;

    sget-object v1, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1124
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mStripePaint:Landroid/graphics/Paint;

    invoke-virtual {p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->getContext()Landroid/content/Context;

    move-result-object v1

    const/4 v3, 0x4

    invoke-static {v1, v3}, Lcom/neuronova/updater/UpdateManager;->access$2900(Landroid/content/Context;I)I

    move-result v1

    int-to-float v1, v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1126
    invoke-virtual {p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->getContext()Landroid/content/Context;

    move-result-object v0

    const/16 v1, 0xe

    invoke-static {v0, v1}, Lcom/neuronova/updater/UpdateManager;->access$2900(Landroid/content/Context;I)I

    move-result v0

    int-to-float v0, v0

    const/4 v1, 0x2

    new-array v1, v1, [F

    const/4 v3, 0x0

    const/4 v4, 0x0

    aput v3, v1, v4

    aput v0, v1, v2

    invoke-static {v1}, Landroid/animation/ValueAnimator;->ofFloat([F)Landroid/animation/ValueAnimator;

    move-result-object v0

    iput-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mAnimator:Landroid/animation/ValueAnimator;

    .line 1127
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mAnimator:Landroid/animation/ValueAnimator;

    const-wide/16 v3, 0x1c2

    invoke-virtual {v0, v3, v4}, Landroid/animation/ValueAnimator;->setDuration(J)Landroid/animation/ValueAnimator;

    .line 1128
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mAnimator:Landroid/animation/ValueAnimator;

    const/4 v1, -0x1

    invoke-virtual {v0, v1}, Landroid/animation/ValueAnimator;->setRepeatCount(I)V

    .line 1129
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mAnimator:Landroid/animation/ValueAnimator;

    invoke-virtual {v0, v2}, Landroid/animation/ValueAnimator;->setRepeatMode(I)V

    .line 1130
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mAnimator:Landroid/animation/ValueAnimator;

    new-instance v1, Landroid/view/animation/LinearInterpolator;

    invoke-direct {v1}, Landroid/view/animation/LinearInterpolator;-><init>()V

    invoke-virtual {v0, v1}, Landroid/animation/ValueAnimator;->setInterpolator(Landroid/animation/TimeInterpolator;)V

    .line 1131
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mAnimator:Landroid/animation/ValueAnimator;

    new-instance v1, Lcom/neuronova/updater/UpdateManager$CyberProgressBar$1;

    invoke-direct {v1, p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar$1;-><init>(Lcom/neuronova/updater/UpdateManager$CyberProgressBar;)V

    invoke-virtual {v0, v1}, Landroid/animation/ValueAnimator;->addUpdateListener(Landroid/animation/ValueAnimator$AnimatorUpdateListener;)V

    .line 1138
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mAnimator:Landroid/animation/ValueAnimator;

    invoke-virtual {v0}, Landroid/animation/ValueAnimator;->start()V

    .line 1139
    return-void
.end method


# virtual methods
.method protected onDetachedFromWindow()V
    .locals 1

    .line 1148
    invoke-super {p0}, Landroid/view/View;->onDetachedFromWindow()V

    .line 1149
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mAnimator:Landroid/animation/ValueAnimator;

    if-eqz v0, :cond_0

    .line 1150
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mAnimator:Landroid/animation/ValueAnimator;

    invoke-virtual {v0}, Landroid/animation/ValueAnimator;->cancel()V

    .line 1152
    :cond_0
    return-void
.end method

.method protected onDraw(Landroid/graphics/Canvas;)V
    .locals 8

    .line 1156
    invoke-super {p0, p1}, Landroid/view/View;->onDraw(Landroid/graphics/Canvas;)V

    .line 1157
    invoke-virtual {p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->getWidth()I

    move-result v0

    int-to-float v0, v0

    .line 1158
    invoke-virtual {p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->getHeight()I

    move-result v1

    int-to-float v4, v1

    .line 1159
    const/4 v1, 0x0

    cmpg-float v2, v0, v1

    if-lez v2, :cond_3

    cmpg-float v2, v4, v1

    if-gtz v2, :cond_0

    goto :goto_1

    .line 1161
    :cond_0
    const/high16 v2, 0x40000000    # 2.0f

    div-float v2, v4, v2

    .line 1162
    new-instance v3, Landroid/graphics/RectF;

    invoke-direct {v3, v1, v1, v0, v4}, Landroid/graphics/RectF;-><init>(FFFF)V

    .line 1163
    iget-object v5, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mTrackPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v3, v2, v2, v5}, Landroid/graphics/Canvas;->drawRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Paint;)V

    .line 1164
    iget-object v5, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mBorderPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v3, v2, v2, v5}, Landroid/graphics/Canvas;->drawRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Paint;)V

    .line 1166
    iget v3, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mProgress:I

    int-to-float v3, v3

    mul-float v0, v0, v3

    const/high16 v3, 0x42c80000    # 100.0f

    div-float v5, v0, v3

    .line 1167
    cmpl-float v0, v5, v1

    if-lez v0, :cond_2

    .line 1168
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mClipPath:Landroid/graphics/Path;

    invoke-virtual {v0}, Landroid/graphics/Path;->reset()V

    .line 1169
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mClipPath:Landroid/graphics/Path;

    new-instance v3, Landroid/graphics/RectF;

    invoke-direct {v3, v1, v1, v5, v4}, Landroid/graphics/RectF;-><init>(FFFF)V

    sget-object v1, Landroid/graphics/Path$Direction;->CW:Landroid/graphics/Path$Direction;

    invoke-virtual {v0, v3, v2, v2, v1}, Landroid/graphics/Path;->addRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Path$Direction;)V

    .line 1170
    invoke-virtual {p1}, Landroid/graphics/Canvas;->save()I

    .line 1171
    iget-object v0, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mClipPath:Landroid/graphics/Path;

    invoke-virtual {p1, v0}, Landroid/graphics/Canvas;->clipPath(Landroid/graphics/Path;)Z

    .line 1173
    move v6, v4

    const/4 v4, 0x0

    iget-object v7, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mProgressPaint:Landroid/graphics/Paint;

    const/4 v3, 0x0

    move-object v2, p1

    invoke-virtual/range {v2 .. v7}, Landroid/graphics/Canvas;->drawRect(FFFFLandroid/graphics/Paint;)V

    .line 1175
    move v0, v5

    invoke-virtual {p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->getContext()Landroid/content/Context;

    move-result-object p1

    const/16 v1, 0xe

    invoke-static {p1, v1}, Lcom/neuronova/updater/UpdateManager;->access$2900(Landroid/content/Context;I)I

    move-result p1

    int-to-float p1, p1

    .line 1176
    neg-float v1, v6

    iget v3, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mStripeOffset:F

    add-float/2addr v1, v3

    move v3, v1

    :goto_0
    add-float v5, v0, v6

    cmpg-float v1, v3, v5

    if-gez v1, :cond_1

    .line 1177
    add-float v5, v3, v6

    move v4, v6

    const/4 v6, 0x0

    iget-object v7, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mStripePaint:Landroid/graphics/Paint;

    invoke-virtual/range {v2 .. v7}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    .line 1176
    move v6, v4

    add-float/2addr v3, p1

    goto :goto_0

    .line 1179
    :cond_1
    invoke-virtual {v2}, Landroid/graphics/Canvas;->restore()V

    .line 1181
    :cond_2
    return-void

    .line 1159
    :cond_3
    :goto_1
    return-void
.end method

.method public setProgress(I)V
    .locals 1

    .line 1142
    const/16 v0, 0x64

    invoke-static {v0, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    const/4 v0, 0x0

    invoke-static {v0, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p0, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->mProgress:I

    .line 1143
    invoke-virtual {p0}, Lcom/neuronova/updater/UpdateManager$CyberProgressBar;->postInvalidate()V

    .line 1144
    return-void
.end method
