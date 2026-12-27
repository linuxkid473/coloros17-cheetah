import zipfile,hashlib,zlib
d=bytearray(open('classes3.dex','rb').read()); o=0x4016fc
assert d[o:o+4]==bytes.fromhex('39011200'), d[o:o+4].hex()
d[o:o+4]=bytes(4)
d[12:32]=hashlib.sha1(d[32:]).digest(); d[8:12]=zlib.adler32(bytes(d[12:])).to_bytes(4,'little')
with zipfile.ZipFile('services.jar') as a, zipfile.ZipFile('services-patched.jar','w') as b:
    for i in a.infolist():
        data=bytes(d) if i.filename=='classes3.dex' else a.read(i)
        if i.compress_type==0:
            pad=(4-(b.fp.tell()+30+len(i.filename.encode())))%4; i.extra=bytes(pad)
        else: i.extra=b''
        b.writestr(i,data,compress_type=i.compress_type)
with zipfile.ZipFile('services-patched.jar') as b: assert b.testzip() is None; print('patched', len(b.infolist()), b.getinfo('classes3.dex').compress_type)
