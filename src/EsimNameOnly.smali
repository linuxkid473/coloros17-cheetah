.class public Lcom/oplus/internal/telephony/EsimNameOnly;
.super Ljava/lang/Object;
.implements Lcom/android/internal/telephony/IOplusUiccManager;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

# the only thing the stubs get wrong: an eSIM without a stored name must still get one
.method public getEsimCarrierName(Landroid/content/Context;Ljava/lang/String;IILjava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .registers 9
    invoke-static {p6}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z
    move-result v0
    if-eqz v0, :named
    const-string v0, "eSIM"
    return-object v0
    :named
    return-object p6
.end method
