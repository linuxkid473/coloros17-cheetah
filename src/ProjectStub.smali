# Stand-in for OnePlus's "project info" service, which a Pixel does not have.
# ColorOS asks it constantly and waits on it at every power-button press. Every answer is blank.
.class public Lcom/pixel/port/ProjectStub;
.super Landroid/os/Binder;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/os/Binder;-><init>()V
    return-void
.end method

.method protected onTransact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    .registers 9
    const v0, 0x5f4e5446
    if-ne p1, v0, :not_descriptor
    const-string v0, "vendor.oplus.hardware.stability.oplus_project.IOplusProject"
    invoke-virtual {p3, v0}, Landroid/os/Parcel;->writeString(Ljava/lang/String;)V
    goto :yes
    :not_descriptor
    # interface version and hash
    const v0, 0xffffff
    if-ne p1, v0, :not_version
    invoke-virtual {p3}, Landroid/os/Parcel;->writeNoException()V
    const/4 v0, 1
    invoke-virtual {p3, v0}, Landroid/os/Parcel;->writeInt(I)V
    goto :yes
    :not_version
    const v0, 0xfffffe
    if-ne p1, v0, :not_hash
    invoke-virtual {p3}, Landroid/os/Parcel;->writeNoException()V
    const-string v0, "pixel-stand-in"
    invoke-virtual {p3, v0}, Landroid/os/Parcel;->writeString(Ljava/lang/String;)V
    goto :yes
    :not_hash
    # return type of transaction 1..35: s=String i=int z=boolean a=int[]
    const-string v0, "xisissssisssissssiiisszsssaszzzzzssz"
    const/4 v1, 1
    if-lt p1, v1, :unknown
    invoke-virtual {v0}, Ljava/lang/String;->length()I
    move-result v1
    if-ge p1, v1, :unknown
    invoke-virtual {v0, p1}, Ljava/lang/String;->charAt(I)C
    move-result v0
    invoke-virtual {p3}, Landroid/os/Parcel;->writeNoException()V
    const/16 v1, 0x73
    if-ne v0, v1, :not_string
    const-string v1, ""
    invoke-virtual {p3, v1}, Landroid/os/Parcel;->writeString(Ljava/lang/String;)V
    goto :yes
    :not_string
    const/16 v1, 0x61
    if-ne v0, v1, :number
    const/4 v1, 0
    new-array v1, v1, [I
    invoke-virtual {p3, v1}, Landroid/os/Parcel;->writeIntArray([I)V
    goto :yes
    :number
    const/4 v1, 0
    invoke-virtual {p3, v1}, Landroid/os/Parcel;->writeInt(I)V
    :yes
    const/4 v0, 1
    return v0
    :unknown
    invoke-super {p0, p1, p2, p3, p4}, Landroid/os/Binder;->onTransact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    move-result v0
    return v0
.end method

# "test" answers a few questions locally; otherwise register and serve.
.method public static main([Ljava/lang/String;)V
    .registers 7
    new-instance v0, Lcom/pixel/port/ProjectStub;
    invoke-direct {v0}, Lcom/pixel/port/ProjectStub;-><init>()V
    array-length v1, p0
    if-eqz v1, :serve
    const/4 v1, 1
    :next
    const/16 v2, 36
    if-ge v1, v2, :done
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v2
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v3
    const/4 v4, 0
    invoke-virtual {v0, v1, v2, v3, v4}, Lcom/pixel/port/ProjectStub;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    move-result v5
    if-nez v5, :answered
    sget-object v5, Ljava/lang/System;->out:Ljava/io/PrintStream;
    const-string v2, "UNANSWERED"
    invoke-virtual {v5, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    :answered
    add-int/lit8 v1, v1, 1
    goto :next
    :done
    sget-object v1, Ljava/lang/System;->out:Ljava/io/PrintStream;
    invoke-static {v0}, Lvendor/oplus/hardware/stability/oplus_project/IOplusProject$Stub;->asInterface(Landroid/os/IBinder;)Lvendor/oplus/hardware/stability/oplus_project/IOplusProject;
    move-result-object v3
    const/4 v4, 0
    invoke-interface {v3}, Lvendor/oplus/hardware/stability/oplus_project/IOplusProject;->getInterfaceVersion()I
    move-result v2
    invoke-static {v2}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;
    move-result-object v2
    const-string v5, "getInterfaceVersion="
    invoke-virtual {v5, v2}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    invoke-interface {v3}, Lvendor/oplus/hardware/stability/oplus_project/IOplusProject;->get_project()I
    move-result v2
    invoke-static {v2}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;
    move-result-object v2
    const-string v5, "get_project="
    invoke-virtual {v5, v2}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    invoke-interface {v3}, Lvendor/oplus/hardware/stability/oplus_project/IOplusProject;->get_serial_ID()Ljava/lang/String;
    move-result-object v2
    const-string v5, "get_serial_ID="
    invoke-virtual {v5, v2}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    invoke-interface {v3}, Lvendor/oplus/hardware/stability/oplus_project/IOplusProject;->is_ufs_devices()Z
    move-result v2
    invoke-static {v2}, Ljava/lang/String;->valueOf(Z)Ljava/lang/String;
    move-result-object v2
    const-string v5, "is_ufs_devices="
    invoke-virtual {v5, v2}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    invoke-interface {v3, v4}, Lvendor/oplus/hardware/stability/oplus_project/IOplusProject;->readAgingData(I)[I
    move-result-object v2
    array-length v2, v2
    invoke-static {v2}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;
    move-result-object v2
    const-string v5, "readAgingData="
    invoke-virtual {v5, v2}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    invoke-interface {v3, v4}, Lvendor/oplus/hardware/stability/oplus_project/IOplusProject;->read_theia_node(I)Ljava/lang/String;
    move-result-object v2
    const-string v5, "read_theia_node="
    invoke-virtual {v5, v2}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    const-string v2, "self-test done"
    invoke-virtual {v1, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    return-void
    :serve
    const-string v1, "vendor.oplus.hardware.stability.oplus_project.IOplusProject/default"
    invoke-static {v1, v0}, Landroid/os/ServiceManager;->addService(Ljava/lang/String;Landroid/os/IBinder;)V
    invoke-static {}, Lcom/android/internal/os/BinderInternal;->joinThreadPool()V
    return-void
.end method
