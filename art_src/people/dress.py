from lib import *
import json, numpy as np
from mathutils import Vector
HI=S+'ch/hi/'
PE=json.load(open(S+'ch/people.json'));LK=json.load(open(S+'ch/looks.json'))
def lin(h): return [ (c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4) for c in (int(h[i:i+2],16)/255 for i in(1,3,5))]
def nset(m,**k):
    p=m.node_tree.nodes['Principled BSDF']
    for a,b in k.items(): p.inputs[a.replace('_',' ')].default_value=b
_c={}
def material(kind,col,g,pid):
    key=(kind,col,g,pid if kind=='skin' else '')
    if key in _c:return _c[key]
    c=lin(col);T=lambda n:HI+n+'.png'
    if kind=='skin': m=mat('skin',T('skin_'+pid),rough=.48,sss=.12)
    elif kind.startswith('map:'):
        n=kind[4:];n=n+g if n=='tee' else n;m=mat(kind,T('c_'+n),[x*1.25 for x in c],rough=.8 if n not in('oxfords','boots') else .5,normal=T('n_'+n) if os.path.exists(T('n_'+n)) else None)
    elif kind in('cloth','knit','fur','leather','scale'): m=mat(kind,T('a_'+kind),[x*1.1 for x in c],rough=dict(cloth=.85,knit=.95,fur=1,leather=.48,scale=.4)[kind],normal=T('d_'+kind),nstr=dict(cloth=.5,knit=.7,fur=1,leather=.6,scale=.9)[kind])
    elif kind in('metal','gold'): m=mat(kind,T('a_metal'),lin('#e2a93a') if kind=='gold' else [x*.8+.12 for x in c],rough=.28 if kind=='gold' else .33,metal=1,normal=T('d_metal'),nstr=.35)
    elif kind=='glow': m=mat(kind,None,c,emit=c)
    elif kind=='glass': m=mat(kind,None,c,rough=.03);nset(m,Alpha=.16 if col!='#20304a' else .85)
    elif kind=='lens': m=mat(kind,None,c,rough=.22)
    elif kind=='ice': m=mat(kind,None,c,rough=.1,emit=[x*.2 for x in c]);nset(m,Alpha=.8)
    elif kind=='bone': m=mat(kind,T('a_leather'),c,rough=.4)
    elif kind=='feather': m=mat(kind,T('a_fur'),c,rough=.9)
    elif kind=='paint': m=mat(kind,None,c,rough=.15);nset(m,Coat_Weight=1)
    elif kind=='stars': m=mat(kind,T('a_cloth'),c,rough=.7,emit=[x*.05 for x in c])
    elif kind=='stripes': m=mat(kind,T('t_stripes'),(1,1,1),rough=.5)
    elif kind.startswith('em:'): m=mat(kind,T('em_'+kind[3:]),c,rough=.6,alpha=True)
    else: raise Exception(kind)
    _c[key]=m;return m
def dress(pid,look,show=True):
    "hides every part except the look; the kit of the right gender must be open"
    g=PE[pid]['g'];p=PE[pid];L=LK[look];want={}
    for part,kind,col in L['parts']:
        if part=='tee' or part in bpy.data.objects: want[part]=material(kind,col,g,pid)
        else: print('MISSING',part)
    want[pid+'_head']=material('skin','#ffffff',g,pid)
    T=lambda n:HI+n+'.png'
    def hm(n,r=.55,al=True): 
        k=('h',n)
        if k not in _c:
            _c[k]=mat(n,T(n),rough=r,alpha=al)
            if n.split('_')[-1] in('hero','zaki','khaled','nini') and n[:4] in('hair','unde','capt'): nset(_c[k],Roughness=.7,Specular_IOR_Level=.12)
        return _c[k]
    want[pid+'_eyes']=hm('eye_'+p['eye'],.06);want[pid+'_brow']=hm('brow_'+pid,.9);want[pid+'_lash']=hm('lash_'+('01' if g=='m' else '04'),.9)
    h=L['hair'];h='capt' if h in('none','capt') and g=='f' else 'under' if h=='none' else h
    want[pid+'_'+('under' if h=='under' and p['hair']=='short04' and False else h)]=hm(h+'_'+pid)
    if h=='under' and pid+'_under' not in bpy.data.objects: want.pop(pid+'_under');want[pid+'_hair']=hm('hair_'+pid)
    for o in bpy.data.objects:
        if o.type!='MESH': continue
        o.hide_render=o.name not in want
        if o.name in want: setmat(o,want[o.name])
    return want
def pose(rig,rot):
    from mathutils import Matrix
    "rot: bone -> (world axis, degrees) list, applied root first"
    for b in rig.pose.bones: b.matrix_basis.identity()
    for n,L in rot.items():
        b=rig.pose.bones[n]
        for ax,a in L:
            bpy.context.view_layer.update();m=b.matrix.copy();h=m.translation.copy();R=Matrix.Rotation(math.radians(a),4,Vector(ax));b.matrix=Matrix.Translation(h)@R@Matrix.Translation(-h)@m
    bpy.context.view_layer.update()
def keys(pid,**k):
    for o in bpy.data.objects:
        if o.name.startswith(pid+'_') and o.type=='MESH' and o.data.shape_keys:
            for kb in o.data.shape_keys.key_blocks[1:]: kb.value=k.get(kb.name,0)
def studio(tgt=(0,0,1),warm=1):
    w=bpy.data.worlds.new('w');bpy.context.scene.world=w;w.use_nodes=True;nt=w.node_tree;bg=nt.nodes['Background']
    # soft gradient surroundings, so metal has something to reflect
    tc=nt.nodes.new('ShaderNodeTexCoord');sp=nt.nodes.new('ShaderNodeSeparateXYZ');r=nt.nodes.new('ShaderNodeValToRGB');nt.links.new(tc.outputs['Generated'],sp.inputs[0]);nt.links.new(sp.outputs[2],r.inputs[0]);nt.links.new(r.outputs[0],bg.inputs[0])
    r.color_ramp.elements[0].color=(.10,.09,.16,1);r.color_ramp.elements[1].color=(.75,.85,1,1);e=r.color_ramp.elements.new(.45);e.color=(.30,.32,.48,1);bg.inputs[1].default_value=.8
    light('AREA',(-1.8,-2.6,2.9),150,1.4,(1,.94,.86),tgt);light('AREA',(2.4,1.6,2.4),240,.9,(.62,.76,1),tgt);light('AREA',(2.2,-2.4,1.2),35,2,(1,.85,.9),tgt)
A_POSE={'upperarm_l':[((0,1,0),32)],'upperarm_r':[((0,1,0),-32)]}
