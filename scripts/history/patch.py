import struct,zlib,hashlib,zipfile,io,os,sys
# 1) screen overlay: change values in place, fix the zip CRCs
a=bytearray(open('/w/out/display.apk','rb').read())
i=zipfile.ZipFile(io.BytesIO(bytes(a))).getinfo('resources.arsc'); assert i.compress_type==0
n,x=struct.unpack_from('<HH',a,i.header_offset+26); s=i.header_offset+30+n+x; r=bytearray(a[s:s+i.file_size])
def value(old,new,typ):
    pat=struct.pack('<HBBI',8,0,typ,old); c=r.count(pat); assert c==1,(old,c)
    r[r.index(pat):][:0]; p=r.index(pat); r[p:p+8]=struct.pack('<HBBI',8,0,typ,new)
value(176<<8,67<<8,5)           # corner radius px: 67 = the 50 px Nothing OS shows at 0.75 scale
value(1272,1440,0x10); value(2772,3120,0x10)   # panel size
old=b'M -39,0 L -39,141 L 39,141 L 39,0 Z'; new=b'M -43,0 L -43,115 L 43,115 L 43,0 Z'
assert len(old)==len(new) and r.count(old)==1; r=r.replace(old,new)
a[s:s+i.file_size]=r; crc=struct.pack('<I',zlib.crc32(bytes(r)))
a[i.header_offset+14:i.header_offset+18]=crc
p=a.find(b'PK\x01\x02')
while p>=0:
    nl,=struct.unpack_from('<H',a,p+28)
    if a[p+46:p+46+nl]==b'resources.arsc': a[p+16:p+20]=crc
    p=a.find(b'PK\x01\x02',p+4)
assert zipfile.ZipFile(io.BytesIO(bytes(a))).testzip() is None
open('/w/out/display.patched.apk','wb').write(a); print('screen values patched')
# 2) eSIM naming: never return null
import glob; J=glob.glob('/v/system_ext/framework/oplus-telephony-common.jar')[0]
z=zipfile.ZipFile(J); out=io.BytesIO(); done=0
import subprocess
with zipfile.ZipFile(out,'w') as w:
    for inf in z.infolist():
        d=z.read(inf)
        if inf.filename.endswith('.dex'):
            open('/tmp/c.dex','wb').write(d)
            t=subprocess.run(['dexdump','-d','/tmp/c.dex'],capture_output=True,text=True).stdout
            import re
            m=re.search(r'\|\[([0-9a-f]+)\] com\.oplus\.internal\.telephony\.OplusUiccManagerImpl\.getEsimCarrierName:',t)
            if m:
                block=t[m.end():m.end()+20000]
                def addr(off,op):
                    mm=re.search(r'^([0-9a-f]+): [0-9a-f ]+\s*\|%s: %s '%(off,op),block,re.M); assert mm,(off,op); return int(mm[1],16)
                b=bytearray(d); j=addr('0041','if-ne'); k=addr('004d','if-nez'); addr('004b','const-string')
                assert b[j]==0x33 and b[k]==0x39
                b[j:j+4]=b'\x28\x0a\x00\x00'; b[k:k+4]=b'\x00\x00\x00\x00'
                b[12:32]=hashlib.sha1(bytes(b[32:])).digest(); b[8:12]=struct.pack('<I',zlib.adler32(bytes(b[12:])))
                d=bytes(b); done+=1
                open('/tmp/c.dex','wb').write(d)
                chk=subprocess.run(['dexdump','-d','/tmp/c.dex'],capture_output=True,text=True); assert chk.returncode==0
                blk=chk.stdout[chk.stdout.index('OplusUiccManagerImpl.getEsimCarrierName:'):][:2500]
                print('\n'.join(l.split('|')[1] for l in blk.splitlines() if re.search(r'\|00(41|4b|4d|4f):',l)))
        w.writestr(inf,d)
assert done==1
with open(J,'wb') as f: f.write(out.getvalue())
print('eSIM naming patched')
