.class public Lcom/oplus/internal/telephony/OplusTelephonyFactoryImpl;
.super Lcom/android/internal/telephony/OplusTelephonyFactory;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Lcom/android/internal/telephony/OplusTelephonyFactory;-><init>()V
    return-void
.end method

.method public varargs getFeature(Lcom/android/internal/telephony/common/IOplusCommonFeature;[Ljava/lang/Object;)Lcom/android/internal/telephony/common/IOplusCommonFeature;
    .registers 6
    instance-of v0, p1, Lcom/android/internal/telephony/data/IOplusDataProfileManager;
    if-eqz v0, :uicc
    const/4 v0, 0x0
    aget-object v0, p2, v0
    check-cast v0, Lcom/android/internal/telephony/Phone;
    new-instance v1, Lcom/oplus/internal/telephony/data/OplusDataProfileManagerImpl;
    invoke-direct {v1, v0}, Lcom/oplus/internal/telephony/data/OplusDataProfileManagerImpl;-><init>(Lcom/android/internal/telephony/Phone;)V
    invoke-virtual {v0}, Lcom/android/internal/telephony/Phone;->getPhoneId()I
    move-result v0
    invoke-static {v0, v1}, Lcom/oplus/internal/telephony/OplusFeatureCache;->set(ILcom/android/internal/telephony/common/IOplusCommonFeature;)V
    return-object v1
    :uicc
    instance-of v0, p1, Lcom/android/internal/telephony/IOplusUiccManager;
    if-eqz v0, :other
    new-instance v0, Lcom/oplus/internal/telephony/EsimNameOnly;
    invoke-direct {v0}, Lcom/oplus/internal/telephony/EsimNameOnly;-><init>()V
    return-object v0
    :other
    return-object p1
.end method

.method public getFeatureInCache(ILcom/android/internal/telephony/common/IOplusCommonFeature;)Lcom/android/internal/telephony/common/IOplusCommonFeature;
    .registers 4
    instance-of v0, p2, Lcom/android/internal/telephony/data/IOplusDataProfileManager;
    if-eqz v0, :dflt
    invoke-static {p1, p2}, Lcom/oplus/internal/telephony/OplusFeatureCache;->get(ILcom/android/internal/telephony/common/IOplusCommonFeature;)Lcom/android/internal/telephony/common/IOplusCommonFeature;
    move-result-object v0
    return-object v0
    :dflt
    return-object p2
.end method
