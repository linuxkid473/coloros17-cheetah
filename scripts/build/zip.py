import zipfile,hashlib,os
os.chdir(os.path.expanduser('~/pixel7pro-cos17/out'))
n='../cos17-cheetah-dsu.zip'; h={}
with zipfile.ZipFile(n,'w',zipfile.ZIP_DEFLATED,compresslevel=1,allowZip64=True) as z:
    for p in ('system','system_ext','product'):
        f=p+'.img'; z.write(f); h[f]=hashlib.file_digest(open(f,'rb'),'sha256').hexdigest()
with zipfile.ZipFile(n) as z:
    for f,d in h.items(): assert hashlib.file_digest(z.open(f),'sha256').hexdigest()==d
print('zip verified',os.path.getsize(n))
