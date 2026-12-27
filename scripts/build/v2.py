import os,hashlib,stat,sys
def idx(root,subs=()):
    out={}
    def add(p,rel):
        st=os.lstat(p)
        x={k:os.getxattr(p,k,follow_symlinks=False) for k in os.listxattr(p,follow_symlinks=False)}
        x={k:v for k,v in x.items()}
        if stat.S_ISLNK(st.st_mode): c=os.readlink(p)
        elif stat.S_ISREG(st.st_mode):
            with open(p,'rb') as f: c=hashlib.file_digest(f,'sha256').hexdigest()
        else: c=''
        out[rel]=(st.st_mode,st.st_uid,st.st_gid,c,tuple(sorted(x.items())))
        if stat.S_ISDIR(st.st_mode):
            for n in [n for n in os.listdir(p) if not (rel=='/' and n=='lost+found')]:
                r=rel.rstrip('/')+'/'+n
                add(subs[r] if r in subs else p+'/'+n, r)
    add(root,'/'); return out
os.system('mkdir -p /v/system /v/system_ext /v/product')
for p in ('system','system_ext','product'):
    os.system(f'mountpoint -q /v/{p} || mount -t ext4 -o loop,ro,noload /w/out/{p}.img /v/{p}')
    subs={}
    if p=='system': subs={'/'+m:'/m/'+m for m in 'my_product my_stock my_region my_manifest my_engineering my_heytap my_carrier my_bigball'.split()}
    a=idx('/m/'+p,subs); b=idx('/v/'+p)
    miss=sorted(set(a)-set(b)); new=sorted(set(b)-set(a))
    diff=sorted(k for k in set(a)&set(b) if a[k]!=b[k])
    import collections; c=collections.Counter()
    for k in diff:
        d=tuple(n for n,x,y in zip(("mode","uid","gid","content","xattr"),a[k],b[k]) if x!=y)
        link=stat.S_ISLNK(a[k][0]); c[(d,link)]+=1
        if not (link and d==("mode",)): print("   real",k,d)
    print("  diff kinds",dict(c))
    print(p,len(a),'src',len(b),'built; missing',miss[:5],len(miss),'added',new,'changed',diff)
    bad=[k for k,v in b.items() if any(n.startswith('trusted.') for n,_ in v[4])]
    nolab=[k for k,v in b.items() if 'security.selinux' not in dict(v[4])]
    print('  overlay xattrs',len(bad),'unlabelled',len(nolab),nolab[:5])
