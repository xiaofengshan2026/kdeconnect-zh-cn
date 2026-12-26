#!/usr/bin/env python3
# Localize embedded KPluginMetaData (CBOR) of KDE Connect plugins in-place.
import argparse, json, pathlib, sys

def cbor_text(b):
    n=len(b)
    if n<24: return bytes([0x60+n])+b
    if n<256: return bytes([0x78,n])+b
    if n<65536: return bytes([0x79])+n.to_bytes(2,'big')+b
    raise ValueError('too long')

def patch(data, key, old, new, ident):
    old_b=old.encode('utf-8'); new_b=new.encode('utf-8')
    if len(new_b)>len(old_b): raise ValueError('%s: %s translation too long (%d > %d)' % (ident,key,len(new_b),len(old_b)))
    needle=cbor_text(key.encode('ascii'))+cbor_text(old_b)
    positions=[]; start=0
    while True:
        i=data.find(needle,start)
        if i<0: break
        positions.append(i); start=i+1
    if len(positions)<1: raise ValueError('%s: expected CBOR %s entry for %r, found %d' % (ident,key,old,len(positions)))
    for pos in positions:
        i=pos+len(needle)-len(old_b)
        data[i:i+len(old_b)]=new_b+b' '*(len(old_b)-len(new_b))

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--source',required=True)
    ap.add_argument('--map',default=str(pathlib.Path(__file__).with_name('plugin_names_zh.json')))
    ap.add_argument('--out',required=True)
    ap.add_argument('--report',default='')
    a=ap.parse_args()
    src=pathlib.Path(a.source); out=pathlib.Path(a.out); out.mkdir(parents=True,exist_ok=True)
    m=json.loads(pathlib.Path(a.map).read_text(encoding='utf-8'))
    report=[]; errors=[]
    for dll in sorted(src.glob('kdeconnect_*.dll')):
        ident=dll.stem; spec=m.get(ident)
        if not spec: errors.append('%s: no translation mapping' % ident); continue
        data=bytearray(dll.read_bytes())
        try:
            patch(data,'Name',spec['enName'],spec['name'],ident)
            patch(data,'Description',spec['enDescription'],spec['description'],ident)
        except Exception as e:
            errors.append(str(e)); continue
        (out/dll.name).write_bytes(data)
        report.append('OK %s: %s -> %s' % (ident,spec['enName'],spec['name']))
    if a.report: pathlib.Path(a.report).write_text('\n'.join(report+['']+['ERROR '+e for e in errors])+'\n',encoding='utf-8')
    print('\n'.join(report)); print('\n'.join('ERROR '+e for e in errors))
    return 1 if errors else 0

if __name__=='__main__': raise SystemExit(main())