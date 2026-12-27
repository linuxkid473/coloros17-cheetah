import re,glob,collections,subprocess,sys
V='/m/vendor/etc/selinux'; S='/m/system/system/etc/selinux'; X='/m/system_ext/etc/selinux'; P='/m/product/etc/selinux'; v='202604'
import os
files=[f for f in [f'{S}/plat_sepolicy.cil',f'{S}/mapping/{v}.cil',f'{S}/mapping/{v}.compat.cil',f'{X}/system_ext_sepolicy.cil',f'{X}/mapping/{v}.cil',f'{X}/mapping/{v}.compat.cil',f'{P}/product_sepolicy.cil',f'{P}/mapping/{v}.cil',f'{V}/plat_pub_versioned.cil',f'{V}/vendor_sepolicy.cil','/m/vendor/odm/etc/selinux/odm_sepolicy.cil',f'{S}/plat_sepolicy_genfs_{v}.cil'] if os.path.exists(f)]
d=collections.defaultdict(list)
for f in files:
    for l in open(f):
        m=re.match(r'\(genfscon (\S+) ("[^"]*"|\S+) (.*)\)\s*$',l)
        if m: d[(m[1],m[2].strip('"'))].append((f.split('/m/')[1],m[3]))
bad={k:x for k,x in d.items() if len({c for _,c in x})>1}
print(len(files),'files;',len(bad),'genfscon conflicts')
for k,x in bad.items(): print(k,x)
