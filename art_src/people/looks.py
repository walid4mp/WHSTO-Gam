# outfit colours (skins.json) -> list of 3D parts with materials. writes looks.json, shared by Blender and the game
import json,colorsys
import os
S=os.environ.get('WHSTO_ART','work/')+'ch/'
O=json.load(open(S+'skins.json'))
def rgb(h): return [int(h[i:i+2],16)/255 for i in(1,3,5)]
def hx(c): return '#%02x%02x%02x'%tuple(round(max(0,min(1,x))*255) for x in c)
def dark(h,k=.4): return hx([x*(1-k) for x in rgb(h)])
def lite(h,k=.3): return hx([x+(1-x)*k for x in rgb(h)])
def calm(h,s=.82,v=.92):   # drawn colours are loud, cloth is not
    a,b,c=colorsys.rgb_to_hsv(*rgb(h));return hx(colorsys.hsv_to_rgb(a,b*s,c*v))
isgold=lambda h: h in('#ffc83a','#ffd95e','#ffc02e','#ffb52e','#ffe27a')
def boots(b,kind='leather'): return [['boots','map:boots',b],['shaft',kind,b]]
def torso(o):
    c,t,p,b=(calm(o[k]) for k in 'ctpb');s=calm(o['s']) if o.get('s') else None;st=o['st'];mt='gold' if isgold(o['t']) else 'metal';mc='gold' if isgold(o['c']) else 'metal'
    skin=[['hands','skin','#ffffff']]
    if st=='armor': return [['suit','leather',dark(p,.1)],['plate',mc,c],['pauldron',mt,t],['neckring',mt,t],['bracer',mc,c],['ringarm',mt,t],['gloves','leather',dark(p,.2)],['belt','leather','#3a2418'],['buckle',mt,t],['tasset',mc,c],['cuisse',mc,dark(c,.25)],['kneepad',mt,t],['greaves',mc,c]]+boots(dark(b,.35))
    if st=='jacket': return skin+[['jacket','map:field',c],['jinner','map:field',s or t],['jcollar','map:field',s or t],['pants','map:field',p]]+boots(b)
    if st=='hoodie': return skin+[['hoodie','knit',c],['hoodback','knit',c],['cuff','knit',t],['pants','map:field',p],['sneakers','map:sneakers',lite(b,.4)]]
    if st=='gi': return [['suit','cloth',s or c],['tunic','cloth',c],['belt','leather',t],['bracer','leather',b],['gloves','leather',b],['pants','map:field',p]]+boots(b)
    if st=='robe': return skin+[['suit','cloth',s or c],['tunic','cloth',c],['belt',mt if mt=='gold' else 'leather',t],['cuff',mt if mt=='gold' else 'cloth',t]]+boots(b)
    if st=='tac': return [['suit','cloth',c],['vest','leather',dark(t,.45) if t!='#30363f' else t],['pouches','leather',dark(t,.55)],['smallpaul','leather',dark(p,.2)],['belt','leather','#26221c'],['buckle','metal','#8a8f98'],['gloves','leather',s or b],['pants','map:field',p],['kneepad','leather','#26241f']]+boots(b)
    if st=='space': return [['puffy','cloth',c],['gloves','leather',s or t],['neckring','metal',t],['ringarm','leather',t],['bracer','leather',t],['belt','leather',dark(b,.2)],['chestbox','metal','#aeb8c8'],['core','glow','#35e0ff'],['kneepad','leather',t]]+boots(b)
    if st=='robot': return [['suit','scale',dark(p,.35)],['plate','metal',c],['bigpaul','metal',c],['neckring','metal',t if t[1:3]>'90' else p],['bracer','metal',c],['ringarm','metal',p],['gloves','metal',dark(p,.2)],['belt','metal',p],['buckle','glow',o['t']],['tasset','metal',p],['cuisse','metal',c],['kneepad','metal',p],['greaves','metal',c],['core','glow',o['t']],['boots','map:boots',b],['shaft','metal',b]]
    if st=='tee': return skin+[['arms','skin','#ffffff'],['tee','map:tee',c],['shorts','cloth',p],['legs','skin','#ffffff'],['greaves','knit',c],['boots','map:boots',b]]
def capeparts(o):
    k=o.get('cape');t=o['t'];c=calm(o['c'])
    red='#8f1a26'
    return {None:[], 'fur':[['cape','cloth',red if isgold(t) and o['c'] not in('#a01c28',) else dark(calm(t),.15) if t!='#5cc8ff' else '#3f78a8'],['furcollar','fur','#f1ece2' if t!='#c9b27a' else '#8a6a48']],
     'cloak':[['cape','cloth',dark(c,.25)]],'flame':[['caperag','cloth','#c8401a']],'collar':[['cape','cloth','#7a1020'],['highcollar','cloth','#1a1422']],'collarv':[['caperag','cloth','#3c2470'],['highcollar','cloth','#241a40']],
     'stars':[['cape','stars','#2a1a70']],'wings':[['batwings','leather',dark(calm(t),.35)],['wingbones','leather',dark(c,.1)]] if o['st']!='robot' else [['mechwings','metal',calm(t)]],
     'angel':[['featherwings','feather','#ffffff' if o['c']!='#ffc83a' else '#eaf4ff']],'angelfire':[['featherwings','feather','#ff8a3a']],
     'scarf':[['scarf','cloth',calm(t)],['tail','cloth',calm(t)]],'jet':[['pack','metal',dark(calm(o['p']),.1) if o['c']!='#f2f5ff' else '#c8d0dc'],['thrusters','metal','#4a5060'],['flames','glow','#ff9a3a']]}[k]
def hatparts(o):
    h=o.get('hat');c,t,p=calm(o['c']),calm(o['t']),calm(o['p']);gm='gold' if isgold(o['t']) else 'metal'
    H={None:([], 'hair'),'horns':([['horns','bone','#e0d2b4' if o['c']=='#7a4a2a' else dark(t,.25)]]+([['helmet','metal','#9a9484'],['band','leather','#5a3a20']] if o['c']=='#7a4a2a' else []),'under' if o['c']=='#7a4a2a' else 'hair'),
     'knight':([['helmet','metal',c],['faceguard','metal',c],['nasal',gm,t],['band',gm,t]],'none'),'winged':([['helmet',gm if gm=='gold' else 'metal',t if gm=='gold' else c],['helmwings','gold' if gm=='gold' else 'metal','#fff2cc' if gm=='gold' else '#dfe8ff'],['band',gm,t]],'under'),
     'band':([['band','cloth',t],['mask','cloth',c]],'hair'),'kabuto':([['helmet','metal',c],['kabutoflare','metal',dark(c,.2)],['kabutocrest','gold',t],['visorknob','gold',t]],'none'),
     'glass':([['glass','glass','#bfe4ff']],'under'),'robot':([['helmet','metal',c],['faceguard','metal',p],['visor','glow',o['t']],['band','metal',p]],'none'),'helmet':([['helmet','cloth',dark(c,.1)],['band','leather','#2e2a22']],'under'),
     'pirate':([['widebrim','leather','#1d1a22'],['cowdome','leather','#1d1a22'],['hatband','gold',t]],'under'),'santa':([['santacone','cloth',c],['santafur','fur','#ffffff'],['pompom','fur','#ffffff']],'under'),
     'wizard':([['wizcone','cloth',c],['widebrim','cloth',c],['hatband','gold',t]],'under'),'halo':([['halo','glow','#ffd95e']],'hair'),'cowboy':([['cowdome','leather','#7a4a24'],['cowbrim','leather','#7a4a24'],['hatband','leather','#2a1a10']],'under'),
     'cap':([['capdome','cloth',c],['capbrim','leather','#12131a'],['hatband','cloth','#12131a']],'under'),'shemagh':([['shemagh','cloth','#efe9dc'],['band','leather','#15131a']],'none'),'visor':([['visor','glow',o['t']]],'hair'),
     'chef':([['chefhat','cloth','#fbfbfb']],'under'),'nemes':([['nemes','stripes','#d9a62a'],['band','gold','#ffc83a']],'none'),'medic':([['capdome','cloth',lite(t,.2)]],'under'),
     'moto':([['motohelm','paint',c],['motovisor','glass','#20304a']],'none'),'hood':([['hood','cloth',dark(c,.12)]],'none'),'gas':([['mask','leather','#26282c'],['gascans','metal','#5a6068'],['lenses','glow',o['c']],['frames','metal','#26282c'],['band','leather','#26282c']],'hair'),
     'crown':([['crown','gold','#ffc83a'],['jewels','glow','#e02a48']],'hair'),'tophat':([['topdome','cloth','#17181f'],['topbrim','cloth','#17181f'],['hatband','cloth','#8f1f2f']],'under'),'antenna':([['antenna','leather','#26262e'],['antballs','cloth','#ffc83a']],'hair'),'icecrown':([['icecrown','ice','#bfeaff']],'hair')}
    return H[h]
L={}
for k,o in O.items():
    P=torso(o)
    if o.get('skirt')==1: P=P+[['kilt','cloth',dark(calm(o['c']),.1)]]
    if o.get('skirt')==2: P=P+[['robe','cloth',calm(o['c'])]]
    h,hair=hatparts(o);P=P+capeparts(o)+h
    if o.get('em'): P.append(['em_tee' if o['st']=='tee' else 'em_hoodie','em:'+o['em'],o['t']])
    if k in('royal','king','knight','gold','dragon','phoenix','fire','demon','galaxy','ice'): P.append(['em_plate','em:'+dict(royal='lion',king='lion',knight='lion',gold='star',dragon='flame',phoenix='flame',fire='flame',demon='flame',galaxy='star',ice='snow')[k],o['t']])if any(q[0]=='plate' for q in P) else None
    L[k]=dict(parts=P,hair=hair)
# details that need a hand
def fix(k,rm=(),add=(),hair=None):
    L[k]['parts']=[q for q in L[k]['parts'] if q[0] not in rm]+[list(a) for a in add]
    if hair: L[k]['hair']=hair
SK=['hands','skin','#ffffff']
L['hero']=dict(hair='hair',parts=[['hoodback','knit','#2a5fd0'],['jacket','map:field','#33426f'],['jinner','map:field','#2f6bdf'],['jcollar','map:field','#2f6bdf'],['pants','map:field','#333a50'],['gloves','leather','#23262f'],['belt','leather','#3a2618'],['em_jacket','em:W','#ffc83a']]+boots('#33384a'))
L['sara']=dict(hair='hair',parts=[SK,['hoodie','knit','#ea86b0'],['hoodback','knit','#ea86b0'],['cuff','knit','#f6c8dc'],['pants','map:field','#4a72b4'],['sneakers','map:sneakers','#ffffff'],['em_hoodie','em:heart','#ffffff']])
L['zaki']=dict(hair='hair',parts=[SK,['suitcoat','map:suit','#38466e'],['suitpants','map:suit','#2b3040'],['oxfords','map:oxfords','#6b4428'],['lenses','lens','#14161c'],['frames','metal','#1a1a20']])
L['reem']=dict(hair='hair',parts=[SK,['hoodie','knit','#f1ead9'],['hoodback','knit','#f1ead9'],['cuff','knit','#d9a23a'],['pants','map:field','#6b4aa0'],['sneakers','map:sneakers','#f0a0c0'],['em_hoodie','em:star','#d9a23a']])
L['khaled']=dict(hair='under',parts=[SK,['jacket','map:field','#2f6a7c'],['jinner','map:field','#d8d2c4'],['jcollar','map:field','#d8d2c4'],['pants','map:field','#3c3540'],['capdome','cloth','#1d1f28'],['capbrim','cloth','#e8e8ec']]+boots('#5a3c28'))
L['nini']=dict(hair='hair',parts=[SK,['hoodie','knit','#2c3052'],['hoodback','knit','#2c3052'],['cuff','knit','#3a8fe0'],['pants','map:field','#5a5570'],['sneakers','map:sneakers','#e8f2ff'],['em_hoodie','em:bolt','#4ab0ff'],['phones','leather','#f2f5fa'],['phoneband','leather','#f2f5fa'],['phoneglow','glow','#3aa0ff']])
L['archer']=dict(hair='capt',parts=[['suit','cloth','#5d4a34'],['tunic','cloth','#3f7040'],['kilt','cloth','#355f38'],['belt','leather','#6b4326'],['buckle','gold','#d8a94a'],['bracer','leather','#6b4326'],['gloves','leather','#5a3a22'],['pants','map:field','#5a4632'],['smallpaul','leather','#6b4326'],['cape','cloth','#2c5231'],['hood','cloth','#31593a']]+boots('#5c3b22'))
L['mage']=dict(hair='hair',parts=[['hands','skin','#ffffff'],['suit','cloth','#3f2a80'],['tunic','cloth','#5a3aa8'],['robe','cloth','#4d3196'],['belt','gold','#e0b040'],['cuff','gold','#e0b040'],['smallpaul','gold','#e0b040'],['cape','cloth','#33206e'],['highcollar','cloth','#33206e']]+boots('#2e2048'))
L['rogue']=dict(hair='hair',parts=[['suit','leather','#2b2833'],['tunic','cloth','#35303f'],['kilt','cloth','#2c2834'],['belt','leather','#8a2a28'],['buckle','metal','#9aa0aa'],['bracer','leather','#46323a'],['gloves','leather','#22202a'],['pants','map:field','#292632'],['smallpaul','leather','#46323a'],['scarf','cloth','#a02a2a'],['tail','cloth','#a02a2a']]+boots('#352a34'))
fix('tux',rm=('jacket','jinner','jcollar','pants','boots','shaft'),add=[['suitcoat','map:suit','#30323e'],['suitpants','map:suit','#2a2c38'],['oxfords','map:oxfords','#1a1a20']])
fix('vampire',rm=('jacket','jinner','jcollar','pants','boots','shaft'),add=[['suitcoat','map:suit','#3a1822'],['suitpants','map:suit','#1c1824'],['oxfords','map:oxfords','#17151c']])
fix('dragon',rm=('suit',),add=[['suit','scale','#1c6a48']]);fix('demon',rm=('suit',),add=[['suit','scale','#4a1828']])
fix('racer',rm=('chestbox','core'));fix('king',rm=('suit',),add=[['suit','cloth','#f0ece0'],['robe','cloth','#8a1a26'],['kilt','cloth','#a02632']])
fix('pharaoh',rm=('suit','boots','shaft'),add=[['suit','cloth','#efe2c4'],['oxfords','map:oxfords','#c89a3a'],['neckring','gold','#ffc83a'],['smallpaul','gold','#e0a92e'],['robe','cloth','#efe2c4']])
fix('ninja',add=[['hoodback','cloth','#20202e']]);fix('snow',rm=('hoodback',));fix('soldier',rm=(),add=[])
for v in L.values():
    if any(q[0]=='shaft' for q in v['parts']):
        for q in v['parts']:
            if q[0]=='pants': q[0]='breeches'
json.dump(L,open(S+'looks.json','w'),separators=(',',':'));print(len(L),len(open(S+'looks.json').read()))
print(sorted({q[1] for v in L.values() for q in v['parts']}))
