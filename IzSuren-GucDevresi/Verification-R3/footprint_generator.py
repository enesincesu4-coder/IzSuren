"""R3: apply approved SMD sourcing to the current, unmodified R2 topology.

Run from the review workspace. Native compound-storage writes are performed by
assemble.ps1, after this script has produced and validated the stream manifest.
"""
from pathlib import Path
import copy, csv, hashlib, io, json, math, re, shutil, struct, sys, uuid

S = Path(__file__).resolve().parent
sys.path.insert(0, str(S))
from inspect_altium import records, fields

def block(b): return struct.pack('<I', len(b)) + b
def pack(f):
    assert all('|' not in str(v) for v in f.values())
    return block(('|' + '|'.join(k+'='+str(v) for k,v in f.items())+'\0').encode('cp1252'))
def pascal(s): return bytes([len(s)]) + s.encode('ascii')
def unit(mm): return round(mm / .0254 * 10000)
def get(line, key):
    m = re.search(r'\|'+key+r'=([^|]*)', line)
    return m[1] if m else ''
def setf(line, key, value):
    matches=list(re.finditer(r'\|([A-Z_0-9]+)=', line))
    for j,m in enumerate(matches):
        if m[1]==key:
            return line[:m.end()]+value+line[matches[j+1].start() if j+1<len(matches) else len(line):]
    return line+'|'+key+'='+value
def csvtxt(d):
    o=io.StringIO();csv.writer(o,lineterminator='').writerow(k+'='+str(v) for k,v in d.items());return o.getvalue()

audit=json.loads((S/'selection_audit.json').read_text())
# Bundle precisely the used footprints; retain original 2D geometry and pad stacks.
source_manifest=json.loads((S/'source_footprints/manifest.json').read_text(encoding='utf-8-sig'))
sources={}
for m in source_manifest:sources.setdefault(m['pattern'],{})[m['part']]=(S/m['path']).read_bytes()
def primitives(data,count):
    off=4+struct.unpack_from('<I',data)[0];out=[]
    for _ in range(count):
        kind=data[off];off+=1;subs=[]
        for _ in range(6 if kind==2 else (2 if kind==5 else 1)):
            n=struct.unpack_from('<I',data,off)[0];subs.append(data[off+4:off+4+n]);off+=4+n
        out.append((kind,subs))
    assert off==len(data),(off,len(data))
    return out
fps={}
for fp,st in sources.items():
    pr=primitives(st['Data'],struct.unpack('<I',st['Header'])[0]);pr=[p for p in pr if p[0]!=12]
    fps[fp]=dict(pr=pr,params=fields(records(st['Parameters'])[0][1]),wide=st['WideStrings'])
pad_template=copy.deepcopy(next(sub for kind,sub in fps['CAP 0805/2012']['pr'] if kind==2))
track_template=next(sub[0] for kind,sub in fps['CAP 0805/2012']['pr'] if kind==4 and sub[0][0]==33)
def pad(number,x,y,w,h):
    subs=copy.deepcopy(pad_template);subs[0]=pascal(str(number));b=bytearray(subs[4]);b[0]=1
    for pos,val in [(13,x),(17,y),(21,w),(25,h),(29,w),(33,h),(37,w),(41,h),(45,0)]:struct.pack_into('<i',b,pos,unit(val))
    b[49:52]=bytes([2,2,2]);struct.pack_into('<d',b,52,0);subs[4]=bytes(b)
    return (2,subs)
def track(x1,y1,x2,y2,layer=33,width=.2):
    b=bytearray(track_template);b[0]=layer
    for pos,val in [(13,x1),(17,y1),(21,x2),(25,y2),(29,width)]:struct.pack_into('<i',b,pos,unit(val))
    return (4,[bytes(b)])
def rectangle(x1,y1,x2,y2,layer=33):return [track(x1,y1,x2,y1,layer),track(x2,y1,x2,y2,layer),track(x2,y2,x1,y2,layer),track(x1,y2,x1,y1,layer)]
def add(fp,pr,height,description):fps[fp]=dict(pr=pr,params={'PATTERN':fp,'HEIGHT':str(height/.0254)+'mil','DESCRIPTION':description,'ITEMGUID':'','REVISIONGUID':''},wide=b'')
for fp,a,b,c,d,h in [('CP_SMD_PAN_F12',4.3,13.1,1.9,10,12.7),('CP_SMD_PAN_E7',2.8,11.1,1.9,8,7.0)]:
    w=(b-a)/2;centre=(b+a)/4
    pr=[pad(1,-centre,0,w,c),pad(2,centre,0,w,c)]
    # Body outline above/below the lands, with a positive mark on the left.
    for n in range(64):
        t1=n*2*math.pi/64;t2=(n+1)*2*math.pi/64
        x1,y1=d/2*math.cos(t1),d/2*math.sin(t1);x2,y2=d/2*math.cos(t2),d/2*math.sin(t2)
        if min(abs(y1),abs(y2))>c/2+.3:pr.append(track(x1,y1,x2,y2))
    pr+=rectangle(-b/2-.25,-d/2-.25,b/2+.25,d/2+.25,69)
    pr += [track(-d/2,-2.3,-d/2+1,-2.3),track(-d/2+.5,-2.8,-d/2+.5,-1.8)]
    add(fp,pr,h,f'Panasonic SVPF {fp.rsplit("_",1)[1]} polarized SMD; pin1 positive; manufacturer AAB8000COL10 2025-10-31; no drill')
pr=[]
for num,y in [(1,2),(2,-2)]:pr += [pad(num,-5.25,y,3.5,2),pad(num,4.5,y,5,2)]
pr+=rectangle(-6.5,-3.95,5,3.95)
pr+=rectangle(-7.25,-4.25,7.25,4.25,69)
pr += [track(-6.25,3.5,-5.75,3.5),track(-6,3.25,-6,3.75)]
add('DB2062B_2P_SMD',pr,4.6,'DORABO DB2062B 2P 4mm SMD; two lands per pole; 3.5x2 and5x2mm; outer span14mm; family drawing M0 2024-06-20; no drill')
assert set(fps)=={a['footprint'] for a in audit}
pad_audit=[]
for fp,data in fps.items():
    pads=[]
    for kind,sub in data['pr']:
        if kind!=2:continue
        b=sub[4];number=sub[0][1:].decode('ascii'); vals=[struct.unpack_from('<i',b,k)[0]/10000*.0254 for k in [13,17,21,25,45]]
        pads.append(dict(number=number,layer=b[0],x=vals[0],y=vals[1],width=vals[2],height=vals[3],hole=vals[4]))
        assert b[0]==1 and vals[-1]==0,(fp,number,b[0],vals[-1])
    pad_audit.append(dict(footprint=fp,pads=pads))
(S/'footprint_pad_audit.json').write_text(json.dumps(pad_audit,indent=2))
lib_head=fields(records((S/'library_header.bin').read_bytes()[:94728])[0][1]);lib_head['FILENAME']='IzSuren_Sourcing.PcbLib'
streams={'FileHeader':(S/'library_fileheader.bin').read_bytes(),'Library/Header':struct.pack('<I',len(fps)),'Library/Data':pack(lib_head)+struct.pack('<I',len(fps))+b''.join(block(pascal(fp)) for fp in sorted(fps))}
for fp,data in fps.items():
    storage=fp.replace('/','_');pr=data['pr'];streams[storage+'/Header']=struct.pack('<I',len(pr));streams[storage+'/Data']=block(pascal(fp))+b''.join(bytes([kind])+b''.join(block(b) for b in sub) for kind,sub in pr)
    streams[storage+'/Parameters']=pack(data['params']);streams[storage+'/WideStrings']=data['wide']
(S/'library_streams').mkdir(exist_ok=True);manifest=[]
for n,(key,b) in enumerate(streams.items()):
    p=S/'library_streams'/f'{n}.bin';p.write_bytes(b);manifest.append(dict(stream=key,path=str(p)))
(S/'library_manifest.json').write_text(json.dumps(manifest,indent=2));(S/'Libraries').mkdir(exist_ok=True)
(S/'Libraries/SOURCE.txt').write_text('R3 portable footprint library. All 46 component instances use 13 SMD footprints; every pad is Top Layer with zero drill. No 3D bodies are claimed.\nPassives/diodes/inductor and primitive templates: aKaReZa75/Altium-Library, GPL-3.0: https://github.com/aKaReZa75/Altium-Library\nOriginal 2D geometry retained; 3D bodies omitted for a self-contained library.\nU1 and Q1/Q2: existing project vendor footprints extracted from LM25116MHX_NOPB and AOD4184A integrated libraries supplied with the project.\nC21/C22 F12 and C23 E7: pad geometry from Panasonic AAB8000COL10,31-Oct-2025. Pin1 positive.\nJ1/J2: DORABO DB2062B family M0 drawing,20-Jun-2024; two SMD pads per potential.\nSource generator build.py and structured_storage.ps1 in Verification-R3.\n',encoding='utf8')