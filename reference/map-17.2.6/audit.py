"""Rebuild static version comparisons; never executes extracted map code."""
import sys,importlib.util,json,csv,re,struct,hashlib,collections
sys.dont_write_bytecode = True
from pathlib import Path
R=Path(__file__).resolve().parents[2]; N=R/'reference/map-17.2.6'; F=N/'files'; O=N/'audit';O.mkdir(exist_ok=True)
s=importlib.util.spec_from_file_location('tables',R/'tools/build_map_reference.py');m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
def write(name,data): (O/name).write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
def csvout(name,rows,fields):
 with (O/name).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fields);w.writeheader();w.writerows(rows)
def decode(path,extended):
 b=path.read_bytes();p=4;out=[]
 def num(fmt):
  nonlocal p
  v=struct.unpack_from('<'+fmt,b,p)[0];p+=struct.calcsize('<'+fmt);return v
 def st():
  nonlocal p
  end=b.index(0,p);v=b[p:end].decode('utf8');p=end+1;return v
 assert struct.unpack_from('<I',b)[0]==2
 for group in range(2):
  for _ in range(num('I')):
   old=b[p:p+4].decode('ascii');new=b[p+4:p+8].decode('ascii');p+=8;mods=[]
   for _ in range(num('I')):
    key=b[p:p+4].decode('ascii');p+=4;t=num('I');level=num('I') if extended else None;data=num('I') if extended else None
    value=st() if t==3 else num('i' if t==0 else 'f');p+=4
    mods.append(dict(key=key,type=t,level=level,data=data,value=value))
   out.append(dict(old=old,new=new,mods=mods))
 assert p==len(b),(path,p,len(b))
 return out
summary={'tables':{},'objects':{}}
allchanges=[];tables={}
for path in sorted((F/'units').glob('*.slk')):
 rows=m.parse_slk(path);key=next(iter(rows[0]));new={str(r[key]):r for r in rows};tables[path.stem]=new;write(path.stem+'.json',rows)
 oldpath=R/'reference/map-6.25'/('units_'+path.stem+'.json');oldrows=json.loads(oldpath.read_text()) if oldpath.exists() else [];old={str(r[next(iter(r))]):r for r in oldrows}
 counts=collections.Counter()
 for id in sorted(old.keys()|new.keys()):
  a=old.get(id,{});b=new.get(id,{});status='added' if not a else 'removed' if not b else 'changed'
  diff=[dict(field=k,old=a.get(k),new=b.get(k)) for k in sorted(a.keys()|b.keys()) if a.get(k)!=b.get(k)]
  if diff:
   counts[status]+=1;allchanges.append(dict(table=path.stem,id=id,status=status,changes=diff))
 summary['tables'][path.stem]=dict(old=len(old),new=len(new),**counts)
objects={}
for ext in ['w3u','w3a','w3t','w3d']:
 path=F/('war3map.'+ext);rows=decode(path,ext in ['w3a','w3d']);write(path.name+'.json',rows)
 oldpath=R/'reference/map-6.25'/(path.name+'.json');oldrows=json.loads(oldpath.read_text()) if oldpath.exists() else []
 def idx(rows):return {(r['new'] if r['new'].strip('\0') else r['old']):{(v['key'],v['level'],v['data']):v['value'] for v in r['mods']} for r in rows}
 a=idx(oldrows);b=idx(rows);objects[ext]=b;changes=[];counts=collections.Counter()
 for id in sorted(a.keys()|b.keys()):
  x=a.get(id,{});y=b.get(id,{});diff=[dict(field=k[0],level=k[1],data=k[2],old=x.get(k),new=y.get(k)) for k in sorted(x.keys()|y.keys(),key=str) if x.get(k)!=y.get(k)]
  if diff:
   status='added' if id not in a else 'removed' if id not in b else 'changed';counts[status]+=1;changes.append(dict(id=id,status=status,changes=diff))
 write(path.name+'-diff.json',changes);summary['objects'][ext]=dict(old=len(a),new=len(b),**counts)
write('slk-diff.json',allchanges)
# Text object metadata carries names, tooltips, and balance data absent in SLK.
def ini(path):
 out={};section=None
 for line in path.read_text(encoding='utf-8-sig',errors='replace').splitlines():
  line=line.strip()
  if line.startswith('[') and line.endswith(']'):section=line[1:-1];out.setdefault(section,{})
  elif section and '=' in line and not line.startswith('//'):
   k,v=line.split('=',1);out[section][k]=v
 return out
metadata={};textchanges=[]
for path in sorted((F/'units').glob('*.txt')):
 new=ini(path)
 for id,fields in new.items(): metadata.setdefault(id,{}).update(fields)
 oldpath=R/'reference/map-6.25'/('units_'+path.name)
 if oldpath.exists():
  old=ini(oldpath)
  for id in sorted(old.keys()|new.keys()):
   a=old.get(id,{});b=new.get(id,{});d=[dict(field=k,old=a.get(k),new=b.get(k)) for k in sorted(a.keys()|b.keys()) if a.get(k)!=b.get(k)]
   if d:textchanges.append(dict(file=path.name,id=id,changes=d))

for ext in ['w3u','w3t','w3a']:
 for id,fields in objects[ext].items():
  for (key,level,data),value in fields.items():
   mapped={'unam':'Name','anam':'Name','utip':'Tip','utub':'Ubertip','atp1':'Tip','aub1':'Ubertip'}.get(key)
   if mapped and (level is None or level in [0,1]):metadata.setdefault(id,{})[mapped]=value
write('text-metadata.json',metadata);write('text-diff.json',textchanges)
flat=[]
for row in allchanges:
 for d in row['changes']:flat.append(dict(source=row['table'],id=row['id'],status=row['status'],field=d['field'],old=d['old'],new=d['new']))
csvout('slk-diff.csv',flat,['source','id','status','field','old','new'])
# Compare resource bytes to ALL old entries, including the old anonymous blocks.
oldroot=Path.home()/'Downloads/刀圈TD 6.25 原图素材'
with (oldroot/'素材清单.csv').open(encoding='utf-8-sig') as f:oldassets=list(csv.DictReader(f))
oldhash={v['SHA-256'] for v in oldassets};oldpaths={v['原路径'].replace('\\','/').lower():v for v in oldassets if v['原路径']}
index=json.loads((N/'index.json').read_text());assets=[];models=[]
client=json.loads((R/'reference/warcraft-client/index.json').read_text())['files'];known=set(index['files']);modelerrors=[]
for key,v in index['files'].items():
 ext=Path(key).suffix
 if ext not in ['.mdx','.mdl','.blp','.tga','.gif','.mp3','.wav','.fdf','.toc']:continue
 status='same-bytes' if v['sha256'] in oldhash else 'changed-at-same-path' if key in oldpaths else 'new-bytes-path-not-known-in-old'
 assets.append(dict(path=key,kind=ext,status=status,bytes=v['bytes'],sha256=v['sha256'],oldPath=oldpaths.get(key,{}).get('原路径','')))
 if ext not in ['.mdx','.mdl']:continue
 b=(F/key).read_bytes();textures=[];sequences=[]
 if b[:4]==b'MDLX':
  p=4
  while p<len(b):
   tag=b[p:p+4];size=struct.unpack_from('<I',b,p+4)[0];p+=8;chunk=b[p:p+size];assert len(chunk)==size,(key,tag)
   if tag==b'TEXS':
    assert size%268==0
    textures += [chunk[i+4:i+264].split(b'\0')[0].decode('utf8',errors='replace') for i in range(0,size,268)]
   if tag==b'SEQS':
    assert size%132==0
    sequences += [chunk[i:i+80].split(b'\0')[0].decode('utf8',errors='replace') for i in range(0,size,132)]
   p+=size
  assert p==len(b)
 else:
  text=b.decode('utf8',errors='replace');textures=re.findall(r'Image\s+"([^"]+)"',text);sequences=re.findall(r'Anim\s+"([^"]+)"',text)
 deps=[]
 for tex in textures:
  if not tex:continue
  k=tex.replace('\\','/').lower();deps.append(dict(path=tex,status='map' if k in known else 'client' if k in client else 'unresolved'))
 models.append(dict(path=key,status=status,textures=deps,sequences=sequences))
csvout('resources.csv',assets,['path','kind','status','bytes','sha256','oldPath']);write('models.json',models)
summary['resources']=dict(files=len(assets),bytes=sum(x['bytes'] for x in assets),byKind=dict(collections.Counter(x['kind'] for x in assets)),byStatus=dict(collections.Counter(x['status'] for x in assets)),modelsWithUnresolvedTextures=sum(any(t['status']=='unresolved' for t in x['textures']) for x in models))
# Cross-reference full Lua inventory to all old named functions; names alone do not prove behavioral equivalence.
oldlua=(R/'reference/map-6.25/main.readable.lua').read_text();oldnames=set(re.findall(r'[A-Za-z_][A-Za-z_0-9]*',oldlua));modules=[]
for path in sorted((F/'scripts').rglob('*.lua')):
 text=path.read_text(encoding='utf-8-sig');functions=re.findall(r'^\s*(?:local\s+)?function\s+([\w.:]+)\s*\(',text,re.M)
 ids=sorted(set(re.findall(r'''["']([A-Za-z0-9]{4})["']''',text)))
 modules.append(dict(path=str(path.relative_to(F)),lines=len(text.splitlines()),functions=functions,functionsNotNamedInOld=[x for x in functions if x not in oldnames],objectIds=ids,verification='source-indexed; semantic equivalence requires branch-by-branch audit'))
write('lua-modules.json',modules);summary['lua']=dict(modules=len(modules),lines=sum(x['lines'] for x in modules),functions=sum(len(x['functions']) for x in modules))
# Existing Web card identity versus new card identity: R IDs have moved.
cards=json.loads((R/'docs/rules/summon-and-delivery.json').read_text())['cards'];cardlookup={x['itemId']:x for x in cards}
def clean(s):return re.sub(r'\|c[0-9a-fA-F]{8}|\|r','',s).strip('"')
cardrows=[]
for rarity,lo,hi in [('SSR',501,515),('SR',551,619),('R',651,659),('N',701,717)]:
 for n in range(lo,hi+1):
  id=f'i{n}';name=clean(metadata.get(id,{}).get('Name',''));old=cardlookup.get(id)
  cardrows.append(dict(id=id,rarity=rarity,name=name,oldCard=old,newObjectFields=tables['itemdata'].get(id),identityWarning='same raw ID may have changed identity; compare name and summon target'))
write('cards.json',cardrows)
# Wave timing comparison, preserving normal and fast modes separately.
mon=(F/'scripts/model/monstershow.lua').read_text();fast=(F/'scripts/model/mapdata.lua').read_text().split('--[[')[0]
waveold=json.loads((R/'docs/rules/waves-data.json').read_text())['waves'];timings={}
for mode,text,prefix in [('normal',mon,''),('fast',fast,'Fast_')]:
 arrays={}
 for name in ['time_of_space','time_of_show','time_of_show_rate','time_of_delay_show']:
  match=re.search(r'\b'+prefix+name+r'\s*=\s*\{([^}]+)\}',text,re.S);assert match,name
  arrays[name]=[float(x) for x in re.findall(r'\d+(?:\.\d+)?',match[1])];assert len(arrays[name])==54
 rows=[]
 for i in range(54):
  old=waveold[i];row=dict(wave=i+1,unitId=old['unitId'],oldCountdown=old['countdownSeconds'],newCountdown=arrays['time_of_space'][i],oldDelay=old['startDelayFromPreviousWaveSeconds'],newDelay=arrays['time_of_delay_show'][i],oldWindow=old['spawnWindowSeconds'],newWindow=arrays['time_of_show'][i],oldInterval=old['spawnIntervalSeconds'],newInterval=arrays['time_of_show_rate'][i]);rows.append(row)
 timings[mode]=rows
write('wave-timing.json',timings);write('summary.json',summary)
print(json.dumps(summary,ensure_ascii=False,indent=2))

web=json.loads((O/'web-runtime.json').read_text());md=json.loads((O/'text-metadata.json').read_text())
slk=json.loads((O/'slk-diff.json').read_text());changes=collections.defaultdict(list)
for r in slk:changes[r['id']].append(r)
for ext in ['w3a','w3u','w3t']:
 for r in json.loads((O/f'war3map.{ext}-diff.json').read_text()):changes[r['id']].append(dict(source=ext,**r))
# Complete existing skill/item/enemy/talent baseline: every ID gets an explicit static comparison status.
coverage=[]
for kind,file,key in [('skill','skill-readiness-review.json','skills'),('item','item-effect-coverage.json','items'),('enemy','enemy-ability-coverage.json','templates'),('talent','worker-talents.json','records')]:
 d=json.loads((R/'docs/rules'/file).read_text())[key]
 rows=[dict(id=k,**v) for k,v in d.items()] if isinstance(d,dict) else d
 for r in rows:
  id=r['id'];diff=changes.get(id,[])
  coverage.append(dict(kind=kind,id=id,name=r.get('name',md.get(id,{}).get('Name','')),staticStatus='changed' if diff else 'no-difference-in-compared-object-fields',diff=diff,behaviorStatus='not-runtime-verified; unchanged object fields do not establish unchanged Lua behavior'))
write('baseline-coverage.json',coverage)
# Compare mana/cooldown entries currently executed by Web to explicit new map fields.
abilities={r['alias']:r for r in json.loads((O/'abilitydata.json').read_text())};override={}
for r in json.loads((O/'war3map.w3a.json').read_text()):override[r['new'] if r['new'].strip('\0') else r['old']]={(x['key'],x['level']):x['value'] for x in r['mods']}
spellrows=[]
for id,spell in web['heroSpells'].items():
 for webkey,field,modkey in [('mana','Cost','amcs'),('cooldown','Cool','acdn')]:
  if webkey not in spell:continue
  old=spell[webkey];count=abilities.get(id,{}).get('levels',len(old));new=[]
  for level in range(1,count+1):new.append(override.get(id,{}).get((modkey,level),abilities.get(id,{}).get(field+str(level))))
  expanded=[old[min(i,len(old)-1)] for i in range(count)]
  spellrows.append(dict(id=id,field=webkey,web=expanded,mapExplicit=new,status='differs' if any(b is not None and a!=b for a,b in zip(expanded,new)) else 'matches-explicit-fields',missingFieldPolicy='None means unspecified, not zero; inherited/default values not asserted'))
write('web-spell-cost-cooldown.json',spellrows)
itemtext=(F/'scripts/model/item.lua').read_text();block=re.search(r'local itemComList\s*=\s*\{(.*?)\n\}',itemtext,re.S)[1];newrecipes={}
for line in block.splitlines():
 ids=re.findall(r'''GetId\(["'](\w{4})["']\)''',line)
 if ids:newrecipes[ids[0]]=ids[1:]
oldrecipes=dict(web['recipes']);recipediff=[]
for id in sorted(oldrecipes.keys()|newrecipes.keys()):
 a=oldrecipes.get(id);b=newrecipes.get(id)
 if a!=b:recipediff.append(dict(id=id,name=md.get(id,{}).get('Name',''),web=a,map=b,status='map-only' if a is None else 'web-only' if b is None else 'changed'))
write('recipes.json',dict(webCount=len(oldrecipes),mapCount=len(newrecipes),differences=recipediff))
# Recover true summon identity from the item ability and its unitID fields.
itemrows={r['itemID']:r for r in json.loads((O/'itemdata.json').read_text())};oldcards=dict(web['cards']);cards=json.loads((O/'cards.json').read_text());cardcomp=[]
for c in cards:
 row=itemrows.get(c['id'],{});abil=row.get('abilList','');summon=abilities.get(abil,{});target=summon.get('UnitID1','').split(',')[0] or None;old=oldcards.get(c['id']);sameTarget=next((k for k,v in oldcards.items() if v['root']==target),None)
 cardcomp.append(dict(id=c['id'],rarity=c['rarity'],name=c['name'],ability=abil,target=target,webSameIdName=old['name'] if old else None,webSameIdRoot=old['root'] if old else None,webEquivalentCard=sameTarget,status='same-target' if old and old['root']==target else 'id-reused-different-target' if old else 'moved-id' if sameTarget else 'new-target'))
write('card-identity.json',cardcomp)
# All Lua files, including non-scripts modules, for coverage and provenance.
oldnames=set(re.findall(r'[A-Za-z_][A-Za-z_0-9]*',(R/'reference/map-6.25/main.readable.lua').read_text()));modules=[]
for path in sorted(F.rglob('*.lua')):
 b=path.read_bytes();text=b.decode('utf8',errors='replace');functions=re.findall(r'^\s*(?:local\s+)?function\s+([\w.:]+)\s*\(',text,re.M)
 modules.append(dict(path=str(path.relative_to(F)),sha256=hashlib.sha256(b).hexdigest(),lines=len(text.splitlines()),functions=functions,functionsNotNamedInOld=[x for x in functions if x not in oldnames],objectIds=sorted(set(re.findall(r'''["']([A-Za-z0-9]{4})["']''',text))),verification='source-indexed; branch equivalence not established'))
write('lua-modules.json',modules)
sumdata=json.loads((O/'summary.json').read_text());sumdata['lua']=dict(modules=len(modules),lines=sum(x['lines'] for x in modules),functions=sum(len(x['functions']) for x in modules));sumdata['webComparison']=dict(baselineByKind={kind:dict(collections.Counter(x['staticStatus'] for x in coverage if x['kind']==kind)) for kind in ['skill','item','enemy','talent']},cardIdentity=dict(collections.Counter(x['status'] for x in cardcomp)),spellExplicitDifferences=sum(x['status']=='differs' for x in spellrows),recipes=dict(web=len(oldrecipes),map=len(newrecipes),differences=len(recipediff)));write('summary.json',sumdata)
manifest=[]
for path in sorted(list((R/'src/game/m2').glob('*'))+[R/'docs/m3-configuration.json',R/'docs/adr/0001-rule-source-priority.md',R/'docs/adr/0003-remove-platform-level-gates.md']):
 if path.is_file():manifest.append(dict(path=str(path.relative_to(R)),sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
write('web-source-manifest.json',manifest)
print(json.dumps(sumdata['webComparison'],ensure_ascii=False,indent=2))

# Verify decoder against the independent historical snapshots before accepting the new report.
for extension in ['w3u', 'w3a', 'w3t']:
    historical = R / 'reference/map-6.25' / ('war3map.' + extension)
    expected = json.loads(historical.with_suffix(historical.suffix + '.json').read_text())
    assert decode(historical, extension == 'w3a') == expected, extension
assert len(cardcomp) == 110 and all(card['target'] for card in cardcomp)
assert len(coverage) == 335 + 243 + 110 + 8
assert len(models) == 928
assert len(modules) == 543

archive_index = json.loads((N / 'index.json').read_text())
assert not archive_index['failures']
for relative, entry in archive_index['files'].items():
    raw = (F / relative).read_bytes()
    assert len(raw) == entry['bytes'], relative
    assert hashlib.sha256(raw).hexdigest() == entry['sha256'], relative
csvout('new-or-changed-resources.csv',
       [resource for resource in assets if resource['status'] != 'same-bytes'],
       ['path', 'kind', 'status', 'bytes', 'sha256', 'oldPath'])
file_comparison = []
for relative, entry in archive_index['files'].items():
    status = ('same-bytes' if entry['sha256'] in oldhash else
              'changed-at-same-path' if relative in oldpaths else
              'new-bytes-path-not-known-in-old')
    file_comparison.append(dict(path=relative, bytes=entry['bytes'],
                                sha256=entry['sha256'], oldComparison=status))
csvout('all-files-comparison.csv', file_comparison,
       ['path', 'bytes', 'sha256', 'oldComparison'])
coverage_rows = []
for entry in coverage:
    coverage_rows.append(dict(kind=entry['kind'], id=entry['id'], name=entry['name'],
                              staticStatus=entry['staticStatus'],
                              behaviorStatus=entry['behaviorStatus']))
csvout('baseline-coverage.csv', coverage_rows,
       ['kind', 'id', 'name', 'staticStatus', 'behaviorStatus'])
write('extraction-verification.json', dict(
    verifiedFiles=len(archive_index['files']), failures=0,
    unlistedBlocks=sum(len(source['unlisted']) for source in archive_index['sources']),
    allFilesSizeAndSha256Verified=True, historicalObjectDecodersMatched=True,
    modelHeaderParses=len(models), clientRuntimeVerified=False, webRendererVerified=False))
print('Historical decoder checks and all extracted file hashes passed.')
