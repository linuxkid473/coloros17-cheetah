import os,re,glob,zipfile,io,collections
S='/v/system/system'; X='/v/system_ext'; P='/v/product'; V='/m/vendor'
def props(f): return dict(l.rstrip('\n').split('=',1) for l in open(f,errors='replace') if '=' in l and l[0]!='#') if os.path.exists(f) else {}
vp={**props(V+'/build.prop'),**props(V+'/default.prop'),**props(V+'/odm/etc/build.prop')}
for k in ['ro.zygote','ro.vendor.product.cpu.abilist','ro.vendor.product.cpu.abilist64','ro.control_privapp_permissions','ro.apex.updatable']: print(k,vp.get(k))
z=vp.get('ro.zygote','zygote64'); print('zygote rc', os.path.exists(f'{S}/etc/init/hw/init.{z}.rc'))
def apexname(f):
    zz=zipfile.ZipFile(f)
    if 'original_apex' in zz.namelist(): zz=zipfile.ZipFile(io.BytesIO(zz.read('original_apex')))
    d=zz.read('apex_manifest.pb'); assert d[0]==10; return d[2:2+d[1]].decode()
ap=collections.defaultdict(list)
for part,root in (('system',S),('system_ext',X),('product',P),('vendor',V),('odm',V+'/odm')):
    if os.path.isdir(root+'/apex'):
        for n in os.listdir(root+'/apex'):
            f=root+'/apex/'+n
            name=apexname(f) if os.path.isfile(f) else n
            ap[name].append(part)
for part in glob.glob('/v/system/my_*/apex/*'): ap[apexname(part)].append(part.split('/')[3])
print('apex total',len(ap),'duplicates',{k:v for k,v in ap.items() if len(v)>1})
def entries(files,kind):
    d=collections.defaultdict(set)
    for f in files:
        if not os.path.exists(f): continue
        for l in open(f,errors='replace'):
            if l.startswith('neverallow'): continue
            t=l.split()
            if not t or t[0].startswith('#'): continue
            if kind=='prop': d[(t[0],t[2] if len(t)>2 else 'prefix')].add((t[1],f.split('/')[-1]))
            elif kind=='ctx': d[t[0]].add((t[-1],f.split('/')[-1]))
            else:
                kv=dict(x.split('=',1) for x in t)
                if 'domain' not in kv: continue
                key=tuple(sorted((k,v) for k,v in kv.items() if k in('isSystemServer','isEphemeralApp','user','seinfo','name','isPrivApp','minTargetSdkVersion','fromRunAs','isIsolatedComputeApp','isSdkSandboxNext')))
                d[key].add((kv.get('domain')+'/'+kv.get('type',''),f.split('/')[-1]))
    return d
sides=lambda suf:[f'{S}/etc/selinux/plat_{suf}',f'{X}/etc/selinux/system_ext_{suf}',f'{P}/etc/selinux/product_{suf}',f'{V}/etc/selinux/vendor_{suf}',f'{V}/odm/etc/selinux/odm_{suf}']
for suf,kind in (('property_contexts','prop'),('service_contexts','ctx'),('hwservice_contexts','ctx'),('seapp_contexts','seapp')):
    d=entries(sides(suf),kind)
    bad={k:v for k,v in d.items() if len({c for c,_ in v})>1 and any(f.startswith(('vendor','odm')) for _,f in v)}
    print(suf,'vendor-vs-ColorOS conflicts',len(bad))
    for k,v in list(bad.items())[:12]: print('   ',k,sorted(v))
