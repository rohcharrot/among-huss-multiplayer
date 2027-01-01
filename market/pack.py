# packs market/src/<id>/ into market/mods/<id>.json and makes the list for the mod browser
# run it after adding or changing a mod:  python market/pack.py
import base64,hashlib,json,os,re,sys
R=os.path.dirname(os.path.abspath(__file__)); S=os.path.join(R,'src'); O=os.path.join(R,'mods')
os.makedirs(O,exist_ok=True); out=[]; bad=[]
MOVES=['chase','dash','orbit','wander']; KINDS=['upgrade','curse','late curse','greater curse']
DOES='speed magnet amogus tinky combo events dash hearts shield heal luck air safe'.split()
for i in sorted(os.listdir(S)):
    d=os.path.join(S,i); p=os.path.join(d,'mod.json')
    if not os.path.isfile(p): continue
    try:
        assert re.fullmatch(r'[a-z0-9_-]{1,24}',i),'the folder name can only have a-z 0-9 - _ (24 letters)'
        m=json.load(open(p,encoding='utf-8-sig')); inside=m.pop('files',None) or {}; files={}
        cards,foes,pics=m.get('cards',[]),m.get('enemies',[]),m.get('pictures',{})
        assert len(cards)<=20 and len(foes)<=4 and len(pics)<=30,'too much in one mod (20 cards, 4 enemies, 30 pictures)'
        for c in cards:
            assert c.get('kind','upgrade') in KINDS,'kind has to be one of '+', '.join(KINDS)
            for k in c.get('does',{}): assert k in DOES,k+' is not something a card can do'
        for e in foes: assert e.get('move','chase') in MOVES,'move has to be one of '+', '.join(MOVES)
        use=[c.get(k) for c in cards for k in('picture','picture2')]+[e.get(k) for e in foes for k in('picture','banner')]+[v.get('file') if isinstance(v,dict) else v for v in pics.values()]
        for f in {u for u in use if u and not u.startswith('spr_')}:
            assert re.fullmatch(r'[\w.-]+\.png',f),f+' is not a png next to mod.json'
            q=os.path.join(d,f); b=open(q,'rb').read() if os.path.isfile(q) else base64.b64decode(inside[f]); assert b[:4]==b'\x89PNG' and len(b)<2000000,f+' has to be a png under 2 MB'
            files[f]=base64.b64encode(b).decode()
        if files: m['files']=files
        t=json.dumps(m,ensure_ascii=True,sort_keys=True); assert len(t)<12000000,'the whole mod has to be under 12 MB'
        open(os.path.join(O,i+'.json'),'w',encoding='utf-8',newline='\n').write(t)
        out.append(dict(id=i,name=str(m.get('name',i))[:24],by=str(m.get('by','?'))[:20],about=str(m.get('about',''))[:160],version=str(m.get('version','1'))[:8],sha=hashlib.sha1(t.encode()).hexdigest(),cards=len(cards),enemies=len(foes),pictures=len(pics)))
        print('ok  ',i)
    except Exception as x: bad.append(i); print('BAD ',i,'-',x)
for f in os.listdir(O):
    if f.endswith('.json') and f[:-5] not in [o['id'] for o in out]: os.remove(os.path.join(O,f))
open(os.path.join(R,'index.json'),'w',encoding='utf-8',newline='\n').write(json.dumps(dict(v=1,mods=out),indent=1))
sys.exit(1 if bad else 0)
