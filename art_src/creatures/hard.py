# hard-surface modelling helpers. A tool points along +X, up is +Z, the grip is the origin, 1 unit = 1 game unit.
import bpy, bmesh, math, os, sys
from mathutils import Vector, Matrix
def lin(h): return [ (c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4) for c in (int(h[i:i+2],16)/255 for i in(1,3,5))]
_m={}
def M(kind,col='#ffffff',**k):
    key=(kind,col,str(k))
    if key in _m:
        try: _m[key].name; return _m[key]
        except ReferenceError: pass
    m=bpy.data.materials.new(kind);m.use_nodes=True;m.use_fake_user=True;nt=m.node_tree;p=nt.nodes['Principled BSDF'];N=nt.nodes.new;L=nt.links.new;c=lin(col)
    P=lambda **q:[p.inputs[a.replace('_',' ')].__setattr__('default_value',b) for a,b in q.items()]
    tc=N('ShaderNodeTexCoord');co=tc.outputs['Object']
    def noise(sc,det=6,stretch=None):
        n=N('ShaderNodeTexNoise');n.inputs['Scale'].default_value=sc;n.inputs['Detail'].default_value=det
        if stretch:
            mp=N('ShaderNodeMapping');mp.inputs['Scale'].default_value=stretch;L(co,mp.inputs[0]);L(mp.outputs[0],n.inputs['Vector'])
        else: L(co,n.inputs['Vector'])
        return n
    def ramp(src,a,b,lo=.35,hi=.65):
        r=N('ShaderNodeValToRGB');r.color_ramp.elements[0].color=(*a,1);r.color_ramp.elements[1].color=(*b,1);r.color_ramp.elements[0].position=lo;r.color_ramp.elements[1].position=hi;L(src,r.inputs[0]);return r.outputs[0]
    def bump(src,s,d=.4):
        b=N('ShaderNodeBump');b.inputs['Strength'].default_value=s;b.inputs['Distance'].default_value=d;L(src,b.inputs['Height']);L(b.outputs[0],p.inputs['Normal'])
    dk=lambda f:[x*f for x in c]
    if kind in('steel','iron','gold','gun'):
        rough={'steel':.24,'iron':.5,'gold':.22,'gun':.38}[kind];n=noise(.35,8,(1,1,1) if kind!='steel' else (.3,1,3))
        L(ramp(n.outputs[0],dk(.62 if kind=='iron' else .82),c),p.inputs['Base Color'])
        r=N('ShaderNodeMapRange');L(n.outputs[0],r.inputs[0]);r.inputs[3].default_value=rough-.1;r.inputs[4].default_value=rough+.16;L(r.outputs[0],p.inputs['Roughness'])
        P(Metallic=1.0 if kind!='gun' else .85);bump(noise(1.2 if kind=='iron' else 2.5).outputs[0],.35 if kind=='iron' else .06)
        # worn bright edges
        g=N('ShaderNodeNewGeometry');mx=N('ShaderNodeMix');mx.data_type='RGBA';src=p.inputs['Base Color'].links[0].from_socket;L(src,mx.inputs[6]);mx.inputs[7].default_value=(*[min(1,x*1.5+.12) for x in c],1)
        rr=N('ShaderNodeMapRange');rr.inputs[1].default_value=.52;rr.inputs[2].default_value=.6;L(g.outputs['Pointiness'],rr.inputs[0]);L(rr.outputs[0],mx.inputs[0]);L(mx.outputs[2],p.inputs['Base Color'])
    elif kind=='wood':
        n=noise(.5,6,(.12,1.6,1.6));L(ramp(n.outputs[0],dk(.35),c,.38,.62),p.inputs['Base Color']);P(Roughness=.48);bump(n.outputs[0],.3)
    elif kind=='leather':
        n=noise(1.4,5);L(ramp(n.outputs[0],dk(.55),c),p.inputs['Base Color']);P(Roughness=.6);bump(n.outputs[0],.5)
    elif kind=='bone':
        n=noise(.5,7);L(ramp(n.outputs[0],dk(.55),c,.3,.6),p.inputs['Base Color']);P(Roughness=.45,Subsurface_Weight=.1);bump(n.outputs[0],.35)
    elif kind=='glow': P(Base_Color=(*c,1),Emission_Color=(*c,1),Emission_Strength=k.get('e',5))
    elif kind=='ice':
        n=noise(.12,8);L(ramp(n.outputs[0],dk(.45),(.75,.92,1),.35,.7),p.inputs['Base Color']);P(Roughness=.06,Transmission_Weight=.55,IOR=1.2,Emission_Color=(*c,1),Emission_Strength=.08);bump(n.outputs[0],.6,1.5)
    elif kind=='fire':
        n=noise(.09,5,(.6,1,1));r=N('ShaderNodeValToRGB');e=r.color_ramp.elements;e[0].color=(.35,.02,.0,1);e[0].position=.36;e[1].color=(1,.55,.08,1);e[1].position=.68;q=e.new(.5);q.color=(.95,.13,.01,1);L(n.outputs[0],r.inputs[0]);L(r.outputs[0],p.inputs['Base Color']);L(r.outputs[0],p.inputs['Emission Color']);P(Emission_Strength=k.get('e',.7),Roughness=.4)
    elif kind=='galaxy':
        n=noise(.07,6);r=N('ShaderNodeValToRGB');e=r.color_ramp.elements;e[0].color=(.02,.03,.35,1);e[0].position=.32;e[1].color=(.95,.25,.85,1);e[1].position=.7;q=e.new(.5);q.color=(.22,.08,.75,1);L(n.outputs[0],r.inputs[0]);L(r.outputs[0],p.inputs['Base Color'])
        v=N('ShaderNodeTexVoronoi');v.inputs['Scale'].default_value=.35;L(co,v.inputs['Vector']);s=N('ShaderNodeMath');s.operation='LESS_THAN';s.inputs[1].default_value=.14;L(v.outputs[0],s.inputs[0]);mx=N('ShaderNodeMix');mx.data_type='RGBA';L(s.outputs[0],mx.inputs[0]);L(r.outputs[0],mx.inputs[6]);mx.inputs[7].default_value=(9,9,10,1);L(mx.outputs[2],p.inputs['Emission Color']);P(Emission_Strength=.28,Roughness=.15,Metallic=.4)
    elif kind=='glass': P(Base_Color=(*c,1),Roughness=.03,Metallic=.2,Coat_Weight=1.0,Emission_Color=(*c,1),Emission_Strength=.25)
    elif kind=='candy':
        w=N('ShaderNodeTexWave');w.inputs['Scale'].default_value=k.get('s',.13);w.bands_direction='DIAGONAL';L(co,w.inputs['Vector']);L(ramp(w.outputs[0],c,(.95,.93,.9),.48,.52),p.inputs['Base Color']);P(Roughness=.12,Coat_Weight=1.0)
    elif kind=='cloth':
        n=noise(1.5,4);L(ramp(n.outputs[0],dk(.7),c),p.inputs['Base Color']);P(Roughness=.9);bump(n.outputs[0],.3)
    else:   # plastic / paint
        n=noise(.6,5);L(ramp(n.outputs[0],dk(.72),c,.3,.6),p.inputs['Base Color']);P(Roughness=k.get('r',.42));bump(noise(3).outputs[0],.08)
    _m[key]=m;return m
OBJ=[]
def fin(bm,m,name='p',smooth=False,bevel=0,seg=2):
    me=bpy.data.meshes.new(name);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free();o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o);me.materials.append(m)
    for p in me.polygons: p.use_smooth=True
    if bevel: q=o.modifiers.new('b','BEVEL');q.width=bevel;q.segments=seg;q.limit_method='ANGLE';q.angle_limit=.6
    if not smooth: q=o.modifiers.new('w','WEIGHTED_NORMAL');q.keep_sharp=True;me.set_sharp_from_angle(angle=.7)
    OBJ.append(o);return o
def ext(pts,t,m,bevel=.5,y=0):
    "flat plate cut from an outline"
    bm=bmesh.new();a=[bm.verts.new((x,y-t/2,z)) for x,z in pts];b=[bm.verts.new((x,y+t/2,z)) for x,z in pts];n=len(pts)
    bm.faces.new(a);bm.faces.new(b[::-1])
    for i in range(n): bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n]))
    return fin(bm,m,bevel=bevel)
def blade(st,m,fuller=0):
    "stations (x, z of the edge, z of the back, half thickness): hollow ground, sharp on both sides"
    bm=bmesh.new();R=[]
    for x,lo,hi,t in st:
        c=(lo+hi)/2;h=(hi-lo)/2;g=fuller*t
        R.append([bm.verts.new(v) for v in((x,0,lo),(x,-t*.75,c-h*.45),(x,-t+g,c),(x,-t*.75,c+h*.45),(x,0,hi),(x,t*.75,c+h*.45),(x,t-g,c),(x,t*.75,c-h*.45))])
    for a,b in zip(R,R[1:]):
        for i in range(8): bm.faces.new((a[i],a[(i+1)%8],b[(i+1)%8],b[i]))
    bm.faces.new(R[0]);bm.faces.new(R[-1]);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.01)
    return fin(bm,m)
def lathe(pr,m,axis='X',c=(0,0,0),seg=36,bevel=0):
    bm=bmesh.new();R=[]
    for x,r in pr:
        r=max(r,.01);R.append([bm.verts.new((x,r*math.cos(2*math.pi*i/seg),r*math.sin(2*math.pi*i/seg))) for i in range(seg)])
    for a,b in zip(R,R[1:]):
        for i in range(seg): bm.faces.new((a[i],a[(i+1)%seg],b[(i+1)%seg],b[i]))
    bm.faces.new(R[0]);bm.faces.new(R[-1])
    if axis!='X': bmesh.ops.transform(bm,matrix=Matrix.Rotation(math.radians(-90),4,'Y') if axis=='Z' else Matrix.Rotation(math.radians(90),4,'Z'),verts=bm.verts)
    bmesh.ops.translate(bm,vec=c,verts=bm.verts);return fin(bm,m,bevel=bevel)
def ball(c,r,m,sq=(1,1,1)): 
    bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=28,v_segments=18,radius=r);bmesh.ops.scale(bm,vec=sq,verts=bm.verts);bmesh.ops.translate(bm,vec=c,verts=bm.verts);return fin(bm,m,smooth=True)
def box(c,s,m,bevel=1,rot=0):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1);bmesh.ops.scale(bm,vec=s,verts=bm.verts);bmesh.ops.rotate(bm,matrix=Matrix.Rotation(math.radians(rot),3,'Y'),verts=bm.verts);bmesh.ops.translate(bm,vec=c,verts=bm.verts);return fin(bm,m,bevel=bevel,seg=3)
def tube(pts,r,m,seg=14,close=False):
    cu=bpy.data.curves.new('t','CURVE');cu.dimensions='3D';s=cu.splines.new('POLY');s.points.add(len(pts)-1);s.use_cyclic_u=close
    rs=r if isinstance(r,(list,tuple)) else [r]*len(pts)
    for q,p,k in zip(s.points,pts,rs): q.co=(*p,1);q.radius=k
    cu.bevel_depth=1;cu.bevel_resolution=seg//4;cu.use_fill_caps=True;s.use_smooth=True
    o=bpy.data.objects.new('t',cu);bpy.context.collection.objects.link(o);cu.materials.append(m);OBJ.append(o);return o
def arc(c,R,a0,a1,n=20,y=0): return [(c[0]+R*math.cos(math.radians(a0+(a1-a0)*i/n)),y,c[1]+R*math.sin(math.radians(a0+(a1-a0)*i/n))) for i in range(n+1)]
def wrap(x0,x1,r,m,n=9):
    "leather cord wound round a grip"
    P=[];T=n*16
    for i in range(T+1): a=i/16*2*math.pi;P.append((x0+(x1-x0)*i/T,r*math.cos(a),r*math.sin(a)))
    return tube(P,(x1-x0)/n*.42,m,8)
def stage(warm=1,k=1.0,size=100,world=.9):
    "sky, key, rim and fill; `size` is the height of the subject. The camera looks along +Y"
    from lib import light
    w=bpy.data.worlds.new('w');bpy.context.scene.world=w;w.use_nodes=True;nt=w.node_tree;bg=nt.nodes['Background'];N=nt.nodes.new
    tc=N('ShaderNodeTexCoord');sp=N('ShaderNodeSeparateXYZ');r=N('ShaderNodeValToRGB');mr=N('ShaderNodeMapRange');mr.inputs[1].default_value=-1
    nt.links.new(tc.outputs['Generated'],sp.inputs[0]);nt.links.new(sp.outputs[2],mr.inputs[0]);nt.links.new(mr.outputs[0],r.inputs[0]);nt.links.new(r.outputs[0],bg.inputs[0])
    e=r.color_ramp.elements;e[0].color=(.05,.045,.08,1);e[1].color=(.85,.93,1,1);q=e.new(.5);q.color=(.16,.17,.26,1);q=e.new(.56);q.color=(.42,.47,.62,1);bg.inputs[1].default_value=world
