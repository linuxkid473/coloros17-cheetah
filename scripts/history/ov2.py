import zlib,zipfile,io,struct
T='/v/product/overlay/TelephonyResCommon_Sys.apk'
a=bytearray(open(T,'rb').read())
i=zipfile.ZipFile(io.BytesIO(bytes(a))).getinfo('resources.arsc'); assert i.compress_type==0
n,x=struct.unpack_from('<HH',a,i.header_offset+26); s=i.header_offset+30+n+x; r=bytes(a[s:s+i.file_size])
for k in (b'config_ims_mmtel_package',b'config_ims_rcs_package'):
    assert r.count(k)==1,(k,r.count(k)); r=r.replace(k,k[:-1]+b'X')
a[s:s+i.file_size]=r; crc=struct.pack('<I',zlib.crc32(r)); a[i.header_offset+14:i.header_offset+18]=crc
p=a.find(b'PK\x01\x02')
while p>=0:
    if a[p+46:p+46+struct.unpack_from('<H',a,p+28)[0]]==b'resources.arsc': a[p+16:p+20]=crc
    p=a.find(b'PK\x01\x02',p+4)
assert zipfile.ZipFile(io.BytesIO(bytes(a))).testzip() is None
open(T,'wb').write(a); print('Qualcomm calling override disabled')
