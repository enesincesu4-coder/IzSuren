from pathlib import Path
import struct, json

STAGE=Path(__file__).parent/'akareza_update'
def records(data):
    out=[]; off=0
    while off < len(data):
        if off+4>len(data): raise ValueError(('trailing',off,len(data)))
        size=struct.unpack_from('<I',data,off)[0]; flags=size>>24; size &= 0xffffff
        payload=data[off+4:off+4+size]
        if len(payload)!=size: raise ValueError(('length',off,size,len(data)))
        out.append((flags,payload)); off+=4+size
    return out
def fields(payload):
    return dict(kv.split('=',1) for kv in payload.rstrip(b'\0').decode('cp1252').split('|') if '=' in kv)

if __name__=='__main__':
    for name in ['Cap_Multi_SMD','Res_SMD','Ind_SMD']:
        rr=records((STAGE/(name+'.bin')).read_bytes())
        print('\nLIBRARY',name,'records',len(rr))
        for i,(flags,payload) in enumerate(rr):
            if flags: print(i,'BINARY',flags,len(payload),payload.hex())
            else:
                f=fields(payload)
                if f.get('RECORD') in ['1','2','6','7','12','13','14','11','5','4','8']:
                    print(i,json.dumps(f,ensure_ascii=True))
    rr=records((STAGE/'FileHeader.original.bin').read_bytes())
    (STAGE/'schematic_records.json').write_text(json.dumps([fields(p) if not fl else {'binary':p.hex()} for fl,p in rr],indent=2),encoding='utf8')
    print('\nSCHEMATIC',len(rr),'records','binary',sum(bool(f) for f,p in rr))
    for i,(fl,p) in enumerate(rr):
        if not fl:
            f=fields(p)
            if f.get('RECORD')=='1' or (f.get('RECORD')=='2' and f.get('OwnerIndex') in ['97','237','646']):
                print(i,json.dumps(f,ensure_ascii=True))
