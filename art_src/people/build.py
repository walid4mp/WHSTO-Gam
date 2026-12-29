# Builds one gender's kit: rig, clothing parts, hats, heads. usage: build.py m|f
from lib import *
import bmesh, numpy as np, json
from mathutils import Vector, Matrix
G=sys.argv[-1]
start()
SC=bpy.context.scene
MACRO=dict(m={'gender':1.0,'age':.54,'muscle':.66,'weight':.44,'height':.56,'proportions':.95,'race':{'asian':.12,'caucasian':.8,'african':.08}},
           f={'gender':0.0,'age':.54,'muscle':.52,'weight':.42,'height':.56,'proportions':.95,'race':{'asian':.15,'caucasian':.8,'african':.05}})[G]
HS=svc('services.humanservice','HumanService');TS=svc('services.targetservice','TargetService')
base=human(MACRO,{'torso-vshape-incr':.3} if G=='m' else {})
TS.bake_targets(base)
rig=HS.add_builtin_rig(base,'game_engine')
rig.name='Rig'
def active(o):
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
KEEP=[]
def bone(n): return rig.data.bones[n].head_local.copy()
def realize(o,name):
    "apply everything but the armature"
    active(o)
    if o.data.shape_keys: bpy.ops.object.shape_key_remove(all=True,apply_mix=True)
    for m in list(o.modifiers):
        if m.type!='ARMATURE': bpy.ops.object.modifier_apply(modifier=m.name)
    o.name=name;o.data.name=name;KEEP.append(o);return o
def groups(o):
    return {g.index:g.name for g in o.vertex_groups}
def dup(o,name):
    d=o.copy();d.data=o.data.copy();bpy.context.collection.objects.link(d);d.name=name;return d
def rigid(o,bn):
    o.vertex_groups.clear();g=o.vertex_groups.new(name=bn);g.add(range(len(o.data.vertices)),1,'REPLACE')
    o.parent=rig;m=o.modifiers.new('a','ARMATURE');m.object=rig
def newobj(name,bm,bn=None,smooth=True):
    me=bpy.data.meshes.new(name);bm.to_mesh(me);bm.free();o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o)
    for p in me.polygons: p.use_smooth=smooth
    if bn: rigid(o,bn)
    KEEP.append(o);return o
def boxuv(o,s=4.0):
    me=o.data
    uv=me.uv_layers[0] if me.uv_layers else me.uv_layers.new(name='UVMap')
    for p in me.polygons:
        n=p.normal;a=max(range(3),key=lambda i:abs(n[i]))
        for li in p.loop_indices:
            c=me.vertices[me.loops[li].vertex_index].co
            uv.data[li].uv=((c.y,c.z),(c.x,c.z),(c.x,c.y))[a][0]*s,((c.y,c.z),(c.x,c.z),(c.x,c.y))[a][1]*s
# ---------- skin parts shared by everyone of this gender
def split(src,name,pick,keepkeys=False):
    d=dup(src,name);me=d.data
    gi=groups(d);dom=[]
    bones=set(x.name for x in rig.data.bones)
    for v in me.vertices:
        w=[(g.weight,gi[g.group]) for g in v.groups if gi[g.group] in bones];dom.append(max(w)[1] if w else 'none')
    inbody=set(v.index for v in me.vertices if any(gi[g.group]=='body' for g in v.groups))
    bm=bmesh.new();bm.from_mesh(me);bm.verts.ensure_lookup_table()
    dead=[f for f in bm.faces if not all(v.index in inbody for v in f.verts) or not pick(f,[dom[v.index] for v in f.verts],f.calc_center_median())]
    bmesh.ops.delete(bm,geom=dead,context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
    bm.to_mesh(me);bm.free()
    for m in list(d.modifiers):
        if m.type=='MASK': d.modifiers.remove(m)
    KEEP.append(d);return d
HAND=('hand','index','middle','ring','pinky','thumb')
ishead=lambda f,d,c: sum(x in('head','neck_01') for x in d)*2>=len(d) or (c.z>bone('clavicle_l').z-.09 and abs(c.x)<.12 and any(x.startswith(('spine_03','clav')) for x in d))
split(base,'hands',lambda f,d,c: sum(x.startswith(HAND) for x in d)*2>=len(d) or (abs(c.x)>abs(bone('hand_l').x)-.035 and any(x.startswith('lowerarm') for x in d)))
split(base,'arms',lambda f,d,c: any(x.startswith(('upperarm','lowerarm')) for x in d))
split(base,'legs',lambda f,d,c: any(x.startswith(('calf','thigh')) for x in d) and c.z<.62)
split(base,'waist',lambda f,d,c: any(x.startswith(('spine','pelvis')) for x in d) and .95<c.z<1.25)
# ---------- shells grown from the tight suit helper
def helper(name,grp,grow,cuts=(),smooth=2,only=None,solid=0,bevel=False):
    d=dup(base,name);me=d.data
    gi={g.name:g.index for g in d.vertex_groups}[grp]
    ins=set(v.index for v in me.vertices if any(g.group==gi for g in v.groups))
    for m in list(d.modifiers):
        if m.type=='MASK': d.modifiers.remove(m)
    bm=bmesh.new();bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.index not in ins],context='VERTS')
    for co,no in cuts: bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=co,plane_no=no,clear_outer=True)
    if only: bmesh.ops.delete(bm,geom=[v for v in bm.verts if not only(v.co)],context='VERTS')
    bm.normal_update()
    if grow:
        off={v:v.normal*(grow(v.co) if callable(grow) else grow) for v in bm.verts}
        for v,q in off.items(): v.co+=q
    for i in range(smooth): bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if not v.is_boundary],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    bm.to_mesh(me);bm.free()
    for p in me.polygons: p.use_smooth=True
    active(d)
    if solid:
        m=d.modifiers.new('s','SOLIDIFY');m.thickness=solid;m.offset=1;m.use_rim=True;m.edge_crease_rim=.0
        bpy.ops.object.modifier_move_to_index(modifier='s',index=0);bpy.ops.object.modifier_apply(modifier='s')
        b=d.modifiers.new('b','BEVEL');b.width=.004;b.segments=2;b.limit_method='ANGLE';b.angle_limit=1.0;bpy.ops.object.modifier_move_to_index(modifier='b',index=0);bpy.ops.object.modifier_apply(modifier='b')
    boxuv(d);KEEP.append(d);return d
waist=bone('spine_01').z;hipz=bone('thigh_l').z;shz=bone('upperarm_l').z;wr=bone('hand_l');el=bone('lowerarm_l');sh=bone('upperarm_l');knee=bone('calf_l');ank=bone('foot_l');nk=bone('neck_01')
Z=lambda z,up=True:(Vector((0,0,z)),Vector((0,0,-1 if up else 1)))      # keep above / below
def limbcut(a,b,t,far=True):                                         # keep the outer/inner side of a limb, both sides at once
    return None
zcol=nk.z+.005
helper('suit','helper-tights',.004)
TORSO=lambda c: abs(c.x)<sh.x+.02+max(0,(sh.z-c.z))*.0
helper('tunic','helper-tights',lambda c:.010+.007*(c.z<1.05),[Z(hipz-.06),Z(zcol,False)],solid=.004)
helper('hoodie','helper-tights',lambda c:.013+.014*(waist-.03<c.z<waist+.09)-.004*(abs(c.x)>wr.x-.05),[Z(waist-.075),Z(zcol-.01,False)],smooth=3,solid=.006)
puff=helper('puffy','helper-tights',.020,[Z(zcol-.01,False)],smooth=4)
# plates: only the trunk, no arms
arm=lambda c: abs(c.x)>sh.x-.012 and c.z<sh.z+.06 and c.z>waist
helper('plate','helper-tights',lambda c:.020+.012*max(0,1-abs(c.z-1.27)/.12)*(c.y<0),[Z(waist+.01),Z(zcol-.045,False)],only=lambda c: not arm(c),smooth=3,solid=.007)
helper('vest','helper-tights',.026,[Z(waist-.02),Z(zcol-.06,False)],only=lambda c: not arm(c),smooth=3,solid=.014)
helper('belt','helper-tights',.022,[Z(waist-.055),Z(waist-.01,False)],smooth=1,solid=.005,only=lambda c:abs(c.x)<.3)
helper('tasset','helper-tights',lambda c:.022+(waist-c.z)*.16,[Z(hipz-.12),Z(waist-.03,False)],smooth=2,solid=.006,only=lambda c:abs(c.x)<.3)
sl=lambda z0,z1:[Z(z0),Z(z1,False)]
helper('greaves','helper-tights',.014,sl(ank.z+.05,knee.z+.01),smooth=2,solid=.006)
helper('kneepad','helper-tights',.022,sl(knee.z-.05,knee.z+.07),smooth=2,solid=.006,only=lambda c:c.y<.0)
helper('cuisse','helper-tights',.012,sl(knee.z+.09,hipz-.1),smooth=2,solid=.005)
def armshell(name,t0,t1,grow,solid,a,b):
    "a shell around the part t0..t1 of a bone, on both arms"
    d=(b-a).normalized();P0=a.lerp(b,t0);P1=a.lerp(b,t1)
    objs=[]
    for s in (1,-1):
        S_=lambda v:Vector((v.x*s,v.y,v.z))
        o=helper(name+'_t','helper-tights',grow,[(S_(P0),-S_(d)),(S_(P1),S_(d)),(Vector((s*.10,0,0)),Vector((-s,0,0)))],smooth=1,solid=solid,only=lambda c,s=s:(lambda P,A,D:((P-A)-D*max(0,(P-A).dot(D))).length<.085)(c.copy(),S_(a),S_(d)));KEEP.remove(o);objs.append(o)
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0];bpy.ops.object.join();objs[0].name=name;objs[0].data.name=name;KEEP.append(objs[0]);return objs[0]
helper('shorts','helper-tights',lambda c:.026+.03*max(0,hipz-c.z)/.3,[Z(knee.z+.10),Z(waist+.0,False)],smooth=3,solid=.005)
armshell('bracer',.28,.98,.012,.006,el,wr);armshell('cuff',.86,1.0,.022,.004,el,wr);armshell('ringarm',.0,.10,.026,.006,el,wr)
g=dup([o for o in KEEP if o.name=='hands'][0],'gloves')
bm=bmesh.new();bm.from_mesh(g.data);bm.normal_update()
for v in bm.verts: v.co+=v.normal*.0032
bm.to_mesh(g.data);bm.free();boxuv(g,8);KEEP.append(g)
# skirts from the helper: long and short
for n,z,fl in (('robe',.10,.10),('kilt',.62,.22)):
    helper(n,'helper-skirt',lambda c,fl=fl:.012+max(0,hipz-c.z)*fl*.5,[Z(z),Z(waist+.0,False)],smooth=1,solid=.004)
# ---------- MakeHuman clothes, split into their loose pieces
def cloth(n,pieces):
    o=asset(MH+f'clothes/{n}/{n}.mhclo',base,'Clothes');realize(o,n);KEEP.remove(o)
    bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table();isl=[-1]*len(bm.verts);sizes=[]
    for v in bm.verts:
        if isl[v.index]>=0: continue
        k=len(sizes);st=[v];isl[v.index]=k;c=0
        while st:
            q=st.pop();c+=1
            for e in q.link_edges:
                w=e.other_vert(q)
                if isl[w.index]<0: isl[w.index]=k;st.append(w)
        sizes.append(c)
    bm.free()
    for part,want in pieces.items():
        ids=[i for i,s in enumerate(sizes) if want is None or s in want]
        d=dup(o,part);b2=bmesh.new();b2.from_mesh(d.data);b2.verts.ensure_lookup_table()
        bmesh.ops.delete(b2,geom=[v for v in b2.verts if isl[v.index] not in ids],context='VERTS');b2.to_mesh(d.data);b2.free()
        assert len(d.data.vertices),part
        KEEP.append(d)
    bpy.data.objects.remove(o)
cloth('male_casualsuit05',{'jacket':[1659],'jinner':[373],'jcollar':[277],'pants':[886]})
cloth('male_elegantsuit01',{'suitcoat':[6256],'suitpants':[1357]})
o=dup([k for k in KEEP if k.name=='pants'][0],'breeches');bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.z<.31],context='VERTS');bm.to_mesh(o.data);bm.free();KEEP.append(o)
if G=='m': cloth('male_casualsuit06',{'tee':[2822]})
else: cloth('female_casualsuit01',{'tee':[1311]});cloth('female_elegantsuit01',{'blouse':[1810],'pencil':[395]})
for s,n in (('shoes05','sneakers'),('shoes01','oxfords'),('shoes03','boots')): cloth(s,{n:None})
helper('shaft','helper-tights',lambda c:.024+.010*(c.z>.30),sl(ank.z+.0,.36),smooth=1,solid=.005)
# ---------- free-form pieces
hd=bone('head')
top=max(v.co.z for v in base.data.vertices if any(g.group==base.vertex_groups['scalp'].index for g in v.groups))
sc=[v.co for v in base.data.vertices if any(g.group==base.vertex_groups['scalp'].index for g in v.groups)]
cx=Vector((0,(min(c.y for c in sc)+max(c.y for c in sc))/2,0));rx=max(c.x for c in sc);ry=(max(c.y for c in sc)-min(c.y for c in sc))/2
print('HEAD top',top,'c',cx,'r',rx,ry)
R=1.0
def lathe(bm,prof,seg=32,sx=1,sy=1,c=(0,0,0),rot=None):
    rings=[]
    M_=rot or Matrix()
    for r,z in prof:
        rings.append([bm.verts.new(Vector(c)+M_@Vector((math.sin(a)*r*sx,-math.cos(a)*r*sy,z))) for a in [i/seg*math.tau for i in range(seg)]])
    for A,B in zip(rings,rings[1:]):
        for i in range(seg): bm.faces.new((A[i],A[(i+1)%seg],B[(i+1)%seg],B[i]))
    return rings
def hat(name,prof,seg=36,dz=0,tilt=0,bn='head',grow=1.0,post=None,uv=5):
    bm=bmesh.new();lathe(bm,prof,seg,rx*grow,ry*grow,(0,cx.y,top+dz),Matrix.Rotation(tilt,3,'X'))
    if post: post(bm)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);o=newobj(name,bm,bn);boxuv(o,uv);return o
dome=lambda r=1.12,h=.035,low=-.12,n=8:[(r*1.0,low)]+[(r*math.cos(i/n*math.pi/2)**.8 if i<n else .001,-.075+(h+.075)*math.sin(i/n*math.pi/2)) for i in range(n+1)]
def thick(o,t=.006):
    active(o);m=o.modifiers.new('s','SOLIDIFY');m.thickness=t;m.offset=1;bpy.ops.object.modifier_move_to_index(modifier='s',index=0);bpy.ops.object.modifier_apply(modifier='s');return o
hat('capdome',dome(1.21,.040,-.078),post=lambda bm:[setattr(v.co,'y',v.co.y-.005) for v in bm.verts])
def plane_brim(bm):
    pass
bm=bmesh.new();a=[]
for i in range(17):
    t=(i/16-.5)*2.5;x=math.sin(t)*rx*1.21;y=cx.y-.005-math.cos(t)*ry*1.21
    q=max(0,math.cos(t*.62))
    a.append((bm.verts.new((x,y,top-.070)),bm.verts.new((x*1.05,y-.070*q,top-.084-.012*q))))
for A,B in zip(a,a[1:]): bm.faces.new((A[0],B[0],B[1],A[1]))
o=thick(newobj('capbrim',bm,'head'));boxuv(o)
o=hat('helmet',dome(1.24,.055,-.15,9));thick(o)
hat('chefhat',[(1.12,-.10),(1.12,-.0),(1.35,.05),(1.5,.11),(1.42,.17),(1.0,.20),(.4,.205),(.001,.205)])
hat('wizcone',[(1.14,-.075),(1.02,.02),(.8,.10),(.55,.19),(.3,.27),(.001,.33)],post=lambda bm:[setattr(v.co,'y',v.co.y+max(0,v.co.z-top-.1)**2*1.1) for v in bm.verts])
o=hat('widebrim',[(1.10,-.07),(1.5,-.085),(2.1,-.08),(2.55,-.095)]);thick(o)
o=hat('cowbrim',[(1.10,-.075),(1.5,-.085),(1.95,-.075),(2.2,-.05)],post=lambda bm:[setattr(v.co,'z',v.co.z+max(0,abs(v.co.x)-.10)**1.3*.95) for v in bm.verts]);thick(o)
hat('cowdome',[(1.12,-.085),(1.1,.0),(.98,.05),(.85,.062),(.45,.035),(.001,.03)])
hat('hatband',[(1.15,-.072),(1.15,-.04)])
hat('topdome',[(1.12,-.085),(1.08,.04),(1.18,.125),(.9,.127),(.001,.127)])
o=hat('topbrim',[(1.1,-.075),(1.55,-.085),(1.62,-.07)]);thick(o,.004)
hat('santacone',[(1.16,-.09),(1.05,.0),(.8,.07),(.55,.12),(.35,.15),(.2,.165)],post=lambda bm:[(setattr(v.co,'y',v.co.y+max(0,v.co.z-top)**1.2*1.5),setattr(v.co,'z',v.co.z-max(0,v.co.z-top-.07)*.6)) for v in bm.verts])
def ring(name,R_,r,dz,bn='head',c=None,sx=None,sy=None,seg=40,noise=0,tilt=0):
    bm=bmesh.new();n=10;rs=[]
    c=c or Vector((0,cx.y,top));sx=sx or rx;sy=sy or ry;rng=np.random.default_rng(3);M_=Matrix.Rotation(tilt,3,'X')
    for i in range(seg):
        a=i/seg*math.tau;rs.append([])
        for j in range(n):
            b=j/n*math.tau;q=r*(1+noise*rng.uniform(-1,1))
            rs[-1].append(bm.verts.new(Vector(c)+Vector((0,0,dz))+M_@Vector((math.sin(a)*(sx*R_+math.cos(b)*q),-math.cos(a)*(sy*R_+math.cos(b)*q),math.sin(b)*q))))
    for i in range(seg):
        for j in range(n): bm.faces.new((rs[i][j],rs[(i+1)%seg][j],rs[(i+1)%seg][(j+1)%n],rs[i][(j+1)%n]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);o=newobj(name,bm,bn);boxuv(o,8);return o
ring('santafur',1.13,.022,-.085,noise=.25)
ring('halo',1.0,.008,.13)
ring('band',1.10,.011,-.085)
def ball(name,c,r,bn,sq=(1,1,1),seg=16):
    bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=seg,v_segments=seg//2+2,radius=r)
    for v in bm.verts: v.co=Vector((v.co.x*sq[0],v.co.y*sq[1],v.co.z*sq[2]))+Vector(c)
    o=newobj(name,bm,bn);boxuv(o,6);return o
ball('pompom',(0,cx.y+.20,top+.035),.032,'head')
def tube(bm,pts,rad,seg=8,cap=True):
    prev=None
    for i,p in enumerate(pts):
        p=Vector(p);d=(Vector(pts[min(i+1,len(pts)-1)])-Vector(pts[max(i-1,0)])).normalized();q=d.to_track_quat('Z','Y')
        r=rad(i/(len(pts)-1)) if callable(rad) else rad
        rg=[bm.verts.new(p+q@Vector((math.cos(a)*r,math.sin(a)*r,0))) for a in [k/seg*math.tau for k in range(seg)]]
        if prev:
            for k in range(seg): bm.faces.new((prev[k],prev[(k+1)%seg],rg[(k+1)%seg],rg[k]))
        elif cap: bm.faces.new(rg[::-1])
        prev=rg
    if cap: bm.faces.new(prev)
def tubes(name,lists,rad,bn,seg=8):
    bm=bmesh.new()
    for L in lists: tube(bm,L,rad,seg)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);o=newobj(name,bm,bn);boxuv(o,8);return o
Y=cx.y
tubes('horns',[[(s*rx*(.8+.75*math.sin(t*1.5)),Y-.01-.03*t,top-.05+.16*t**1.3) for t in [i/8 for i in range(9)]] for s in(1,-1)],lambda t:.022*(1-t)+.002,'head',10)
tubes('antenna',[[(s*(.03+.05*t),Y-.05-.05*t,top-.02+.13*t) for t in [i/6 for i in range(7)]] for s in(1,-1)],.0035,'head')
bm=bmesh.new()
for s in(1,-1):
    b2=bmesh.ops.create_uvsphere(bm,u_segments=12,v_segments=8,radius=.013,matrix=Matrix.Translation((s*.08,Y-.10,top+.11)))
newobj('antballs',bm,'head')
def crown(name,h,r,n=9,z=-.055):
    bm=bmesh.new();A=[];seg=n*4
    for i in range(seg):
        a=i/seg*math.tau;k=(i%4);hh=h*(1 if k==2 else .45 if k in(1,3) else .32);w=1+.10*(hh/h)
        A.append((bm.verts.new((math.sin(a)*rx*r,Y-math.cos(a)*ry*r,top+z)),bm.verts.new((math.sin(a)*rx*r*w,Y-math.cos(a)*ry*r*w,top+z+hh))))
    for i in range(seg): bm.faces.new((A[i][0],A[(i+1)%seg][0],A[(i+1)%seg][1],A[i][1]))
    o=newobj(name,bm,'head',False);thick(o,.005);boxuv(o,8);return o
crown('crown',.085,1.08);crown('icecrown',.15,1.06,7)
bm=bmesh.new()
for i in range(9):
    a=(i+.0)/9*math.tau;bmesh.ops.create_uvsphere(bm,u_segments=8,v_segments=6,radius=.009,matrix=Matrix.Translation((math.sin(a)*rx*1.11,Y-math.cos(a)*ry*1.11,top-.035)))
newobj('jewels',bm,'head')
def fan(name,pts,th=.006,bn='head',mirror=True):
    bm=bmesh.new()
    for s in((1,-1) if mirror else (1,)):
        vs=[bm.verts.new((p[0]*s,p[1],p[2])) for p in pts];bm.faces.new(vs if s>0 else vs[::-1])
    bmesh.ops.triangulate(bm,faces=bm.faces[:]);o=newobj(name,bm,bn,False);thick(o,th);boxuv(o,6);return o
fan('helmwings',[(rx*1.18,Y-.03,top-.10),(rx*1.3,Y+.02,top-.03),(rx*1.5,Y+.10,top+.10),(rx*1.35,Y+.09,top+.04),(rx*1.42,Y+.14,top+.02),(rx*1.28,Y+.11,top-.02),(rx*1.32,Y+.15,top-.06),(rx*1.18,Y+.08,top-.09)])
tubes('kabutocrest',[[(s*.11*math.sin(t*1.35),Y-ry*1.2-.012+.02*t,top-.035+.15*t**1.2) for t in [i/8 for i in range(9)]] for s in(1,-1)],lambda t:.012*(1-t)+.0015,'head')
o=hat('kabutoflare',[(1.2,-.115),(1.45,-.15),(1.62,-.19)],post=lambda bm:bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.y<Y-ry*.75],context='VERTS'));thick(o)
bm=bmesh.new();lathe(bm,[(.42,-.03),(.42,.0),(.30,.03),(.001,.035)],24,rx*1.0,ry,(0,Y,top));o=newobj('visorknob',bm,'head');
# face guards and glasses follow the face front
fz=hd.z;face=[v.co for v in base.data.vertices if any(g.group==base.vertex_groups['body'].index for g in v.groups) and v.co.z>nk.z+.03]
eyez=np.mean([v.co.z for v in base.data.vertices if any(g.group==base.vertex_groups['helper-l-eye'].index for g in v.groups)]);eyey=min(v.co.y for v in base.data.vertices if any(g.group==base.vertex_groups['helper-l-eye'].index for g in v.groups));eyex=np.mean([v.co.x for v in base.data.vertices if any(g.group==base.vertex_groups['helper-l-eye'].index for g in v.groups)])
nosey=min(c.y for c in face);chin=min(c.z for c in face if c.y<nosey+.06);print('EYE',eyez,eyey,eyex,'nose',nosey,'chin',chin)
def arcplate(name,z0,z1,r,ang,front=0,bn='head',th=.004,n=20,rows=3,bulge=0,emb=0):
    bm=bmesh.new();rowsv=[]
    fr=abs(nosey-Y)+.006
    for j in range(rows+1):
        z=z0+(z1-z0)*j/rows;q=1+bulge*math.sin(j/rows*math.pi)
        rowsv.append([bm.verts.new((math.sin(a)*rx*r*q,Y-math.cos(a)*(fr if front else ry)*r*q,z)) for a in [(-1+2*i/n)*ang for i in range(n+1)]])
    for A,B in zip(rowsv,rowsv[1:]):
        for i in range(n): bm.faces.new((A[i],A[i+1],B[i+1],B[i]))
    o=newobj(name,bm,bn);thick(o,th);boxuv(o,6);return o
arcplate('visor',eyez-.022,eyez+.026,1.10,1.25,1,bulge=.03)
arcplate('faceguard',chin-.01,eyez-.03,1.06,1.45,1,bulge=.04)
arcplate('mask',chin-.012,eyez-.022,1.02,1.5,1,bulge=.03)
arcplate('nasal',eyez-.055,top-.09,1.04,.09,1,th=.006)
bm=bmesh.new()
for s in(1,-1):
    b2=bmesh.new()
    vs=[]
    for i in range(18):
        a=i/18*math.tau;x=math.copysign(abs(math.cos(a))**.7,math.cos(a))*.030;z=math.copysign(abs(math.sin(a))**.7,math.sin(a))*(.021 if math.sin(a)>0 else .024)
        vs.append(bm.verts.new((s*(eyex+x+.001),eyey-.020+abs(x+.03 if s>0 else x+.03)*.16,eyez+z)))
    bm.faces.new(vs if s<0 else vs[::-1])
o=newobj('lenses',bm,'head',False);thick(o,.003)
tubes('frames',[[(s*(eyex-.031),eyey-.018,eyez+.008),(0,eyey-.024,eyez+.012),(-s*(eyex-.031),eyey-.018,eyez+.008)] for s in(1,)]+[[(s*(eyex+.030),eyey-.008,eyez+.012),(s*(rx*.98),eyey+.03,eyez+.012),(s*rx*1.0,Y+.0,eyez+.006)] for s in(1,-1)],.0028,'head',6)
bm=bmesh.new();lathe(bm,[(1.42*math.sin(i/16*math.pi)+.001,-1.42*math.cos(i/16*math.pi)*.115) for i in range(2,17)],40,.115,.128,(0,Y+.0,eyez+.03));newobj('glass',bm,'head')
bm=bmesh.new();lathe(bm,[(1.36*math.sin(i/16*math.pi)+.001,-1.36*math.cos(i/16*math.pi)*.112) for i in range(3,17)],40,rx*1.0,ry*1.02,(0,Y+.0,eyez+.035))
bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.y<Y-.08 and eyez-.05<v.co.z<eyez+.05],context='VERTS');o=newobj('motohelm',bm,'head');thick(o,.008);boxuv(o)
arcplate('motovisor',eyez-.052,eyez+.052,1.36,1.05,0,bulge=.02,th=.003)
ring('neckring',1.0,.016,0,'neck_01',Vector((0,nk.y+.005,nk.z+.02)),.085,.09)
# gas mask cans, headphones
bm=bmesh.new()
for s in(1,-1): lathe(bm,[(.001,0),(.024,0),(.026,.012),(.026,.03),(.022,.036),(.001,.036)],16,1,1,(s*.034,nosey+.012,chin+.032),Matrix.Rotation(math.pi/2,3,'X')@Matrix.Rotation(-s*.5,3,'Y'))
bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);newobj('gascans',bm,'head')
earx=max(abs(c.x) for c in face);print('ear',earx)
bm=bmesh.new()
for s in(1,-1): lathe(bm,[(.001,.0),(.030,.0),(.039,.008),(.039,.022),(.032,.032),(.001,.034)],20,1,1.15,(s*(earx-.012),Y+.012,eyez-.012),Matrix.Rotation(s*math.pi/2,3,'Y'))
bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);newobj('phones',bm,'head')
bm=bmesh.new()
for s in(1,-1): lathe(bm,[(.018,.034),(.022,.034),(.022,.037),(.018,.037)],20,1,1.15,(s*(earx-.012),Y+.012,eyez-.012),Matrix.Rotation(s*math.pi/2,3,'Y'))
newobj('phoneglow',bm,'head')
tubes('phoneband',[[(math.sin(a)*(earx+.010),Y+.012,eyez+.0+math.cos(a)*(top-eyez+.028)) for a in [(-1+i/12)*1.5 for i in range(25)]]],.009,'head',8)
# hoods grown from the head itself
def hood(name,grow,front,low,drape=0):
    d=dup(base,name);me=d.data;gi={g.name:g.index for g in d.vertex_groups}
    for m in list(d.modifiers):
        if m.type=='MASK': d.modifiers.remove(m)
    ins=set(v.index for v in me.vertices if any(g.group==gi['body'] for g in v.groups) and not any(g.group==gi['ears'] for g in v.groups))
    n=36;m_=14;bm=bmesh.new();rows=[]
    for j in range(m_+1):                       # an own clean shell: rows run from the brow back and down
        t=j/m_;row=[]
        for i in range(n+1):
            a=(-1+2*i/n)*(math.pi*.5+.5*(1))
            pass
    bm.free();bpy.data.objects.remove(d)
    bm=bmesh.new();prof=[]
    for j in range(m_+1):
        u=j/m_*math.pi*.62-.05                    # around the ear-to-ear axis, from the forehead over the top to the nape
        row=[]
        for i in range(n+1):
            b=(-1+2*i/n)*math.pi*.5
            x=math.sin(b)*(rx+grow);rr=math.cos(b)**.6 if abs(b)<math.pi/2-.001 else 0
            y=-math.cos(u)*(ry+grow+.01);z=math.sin(u)*(top-eyez+grow)
            row.append((x,y,z,rr))
        prof.append(row)
    bm.free()
    bm=bmesh.new();n=40;rows=[]
    H=top-eyez+grow
    zs=[H*math.cos(k/10*math.pi/2) for k in range(1,11)]+[-.03,-.07,-.11,-.145,-.17-low*.5,-.19-low]
    for k,z in enumerate(zs):
        f=math.sqrt(max(0,1-(max(0,z)/H)**2));w=(rx+grow)*f*(1+drape*max(0,-z)*3);dp=(ry+grow)*f*(1+drape*max(0,-z)*2)
        if z<-.09: w*=1-.10*math.sin(min(1,(-z-.09)/.10)*math.pi)*(1-drape*2)
        op=front*min(1,(k+1)/5) if z<H*.75 else 0
        row=[]
        for i in range(n+1):
            a=op+(math.tau-2*op)*i/n
            row.append(bm.verts.new((math.sin(a)*w,Y+.004-math.cos(a)*dp-(.012 if (i<2 or i>n-2) and z<H*.7 else 0)+max(0,-z-.05)*.18,eyez+z)))
        rows.append(row)
    t0=bm.verts.new((0,Y+.004,eyez+H+.004))
    for i in range(n): bm.faces.new((t0,rows[0][i],rows[0][i+1]))
    for A,B in zip(rows,rows[1:]):
        for i in range(n): bm.faces.new((A[i],B[i],B[i+1],A[i+1]))
    bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=.0005);bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    o=newobj(name,bm,'head');thick(o,.006)
    # the lower rim follows the chest
    g1=o.vertex_groups['head'];g2=o.vertex_groups.new(name='spine_03')
    for v in o.data.vertices:
        q=min(1,max(0,(eyez-.08-v.co.z)/.10));g1.add([v.index],1-q,'REPLACE')
        if q>0: g2.add([v.index],q,'REPLACE')
    boxuv(o,5);return o
hood('hood',.026,.98,.02);hood('shemagh',.020,.95,.10,.35);hood('nemes',.022,1.0,.14,.55)
# chest cowl for hoods that hang down the back (hoodies)
bm=bmesh.new();n=28;rows=[]
for k,(r,z,b) in enumerate([(.082,.012,0),(.098,.03,.012),(.118,.022,.03),(.128,-.01,.05),(.118,-.05,.062),(.09,-.075,.055)]):
    row=[]
    for i in range(n):
        a=i/n*math.tau;back=max(0,-math.cos(a));fr=max(0,math.cos(a))
        row.append(bm.verts.new((math.sin(a)*r*1.0,nk.y+.012-math.cos(a)*r*.86+back*b*1.1,nk.z-.012+z*(.35+back*.9)-fr*.038)))
    rows.append(row)
for A,B in zip(rows,rows[1:]):
    for i in range(n): bm.faces.new((A[i],B[i],B[(i+1)%n],A[(i+1)%n]))
bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);o=newobj('hoodback',bm,'spine_03');thick(o,.008);boxuv(o,5)
ring('scarf',1.0,.034,0,'spine_03',Vector((0,nk.y+.005,nk.z+.002)),.075,.072,noise=.10,tilt=.12)
ring('furcollar',1.0,.045,0,'spine_03',Vector((0,nk.y+.016,nk.z-.045)),.135,.095,seg=56,noise=.22,tilt=.18)
# shoulders
def paul(name,layers,sq,th=.007):
    bm=bmesh.new()
    for s in(1,-1):
        for L,(r,dz,dx) in enumerate(layers):
            t=bmesh.new();lathe(t,[(r*math.cos(i/7*math.pi/2)+.001,r*sq*math.sin(i/7*math.pi/2)) for i in range(-1,8)],24,1,1.05,(0,0,0));me=bpy.data.meshes.new('t');t.to_mesh(me);t.free()
            me.transform(Matrix.Translation((s*(sh.x+dx),sh.y,sh.z+dz))@Matrix.Rotation(s*.62,4,'Y'));bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);o=newobj(name,bm,'upperarm_l');thick(o,th);boxuv(o,6)
    o.vertex_groups.clear()
    for s,S_ in((1,'l'),(-1,'r')):
        a=o.vertex_groups.new(name='upperarm_'+S_);c=o.vertex_groups.new(name='clavicle_'+S_);ids=[v.index for v in o.data.vertices if v.co.x*s>0];a.add(ids,.55,'REPLACE');c.add(ids,.45,'REPLACE')
    return o
paul('pauldron',[(.088,-.002,.012),(.080,-.035,.028)],.62);paul('bigpaul',[(.115,.0,.022),(.10,-.045,.04)],.75);paul('smallpaul',[(.074,-.004,.014)],.55)
def boxes(name,L,bn,bev=.006):
    bm=bmesh.new()
    for c,s in L: bmesh.ops.create_cube(bm,size=1,matrix=Matrix.Translation(c)@Matrix.Diagonal((*s,1)))
    o=newobj(name,bm,bn,False);active(o);m=o.modifiers.new('b','BEVEL');m.width=bev;m.segments=2;bpy.ops.object.modifier_move_to_index(modifier='b',index=0);bpy.ops.object.modifier_apply(modifier='b');boxuv(o,6);return o
def frontY(z,x=0):
    hit=[v.co.y for v in base.data.vertices if abs(v.co.z-z)<.03 and abs(v.co.x-x)<.04 and any(g.group==base.vertex_groups['helper-tights'].index for g in v.groups)];return min(hit)
def backY(z): return max(v.co.y for v in base.data.vertices if abs(v.co.z-z)<.03 and abs(v.co.x)<.05 and any(g.group==base.vertex_groups['helper-tights'].index for g in v.groups))
fw=frontY(waist-.03)
boxes('buckle',[((0,fw-.028,waist-.032),(.05,.012,.042))],'pelvis')
boxes('pouches',[((s*.075,frontY(1.13,.075)-.044,1.13),(.055,.03,.075)) for s in(1,-1)]+[((s*.075,frontY(1.27,.075)-.040,1.27),(.05,.022,.05)) for s in(1,-1)],'spine_02')
boxes('chestbox',[((0,frontY(1.24)-.034,1.22),(.13,.04,.085))],'spine_03')
b1=backY(1.3)
boxes('pack',[((0,b1+.075,1.24),(.24,.10,.30)),((0,b1+.075,1.41),(.18,.08,.05))],'spine_03',.02)
bm=bmesh.new()
for s in(1,-1): lathe(bm,[(.03,.13),(.045,.12),(.045,-.10),(.03,-.13),(.05,-.17),(.001,-.15)],18,1,1,(s*.075,b1+.14,1.22))
bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);o=newobj('thrusters',bm,'spine_03');boxuv(o)
bm=bmesh.new()
for s in(1,-1): lathe(bm,[(.036,-.165),(.02,-.24),(.001,-.33)],12,1,1,(s*.075,b1+.14,1.22))
newobj('flames',bm,'spine_03')
bm=bmesh.new();lathe(bm,[(.001,.012),(.026,.012),(.030,.0)],20,1,1,(0,frontY(1.27)-.036,1.27),Matrix.Rotation(math.pi/2,3,'X'));newobj('core',bm,'spine_03')
# ---------- cloth with its own bones
active(rig);bpy.ops.object.mode_set(mode='EDIT');eb=rig.data.edit_bones
bk=backY(shz-.02);ys=[bk+.035,bk+.075,bk+.115,bk+.15];zs=[shz+.02,1.05,.68,.33,.12]
for i in range(4):
    b=eb.new(f'cape_{i+1}');b.head=(0,([bk+.02]+ys)[i],zs[i]);b.tail=(0,ys[i],zs[i+1]);b.parent=eb['spine_03' if i==0 else f'cape_{i}'];b.use_deform=True
for s,S_ in((1,'l'),(-1,'r')):
    b=eb.new('wing_'+S_);b.head=(s*.05,bk+.02,1.30);b.tail=(s*.45,bk+.10,1.5);b.parent=eb['spine_03'];b.use_deform=True
bpy.ops.object.mode_set(mode='OBJECT')
def cape(name,wtop,wbot,zend,collar=0,rag=0):
    bm=bmesh.new();n=22;m_=26;rows=[];rng=np.random.default_rng(5)
    for j in range(m_+1):
        t=j/m_;z=(shz+.045)*(1-t)+zend*t;row=[]
        yy=np.interp(-z,[-x for x in ([shz+.05]+zs[1:])],[bk+.012]+[y for y in ys]) if True else 0
        for i in range(n+1):
            u=-1+2*i/n;w=wtop+(wbot-wtop)*t**.8
            fold=math.sin(u*9)*.018*t**.7+math.sin(u*17+1)*.006*t
            wrap=-(abs(u)**2.2)*.13*max(0,1-t*3.2)          # hugs the shoulders at the top
            zz=z-(rag*rng.uniform(0,.05) if j==m_ else 0)+(.02*(1-abs(u))*(1-t))
            row.append(bm.verts.new((u*w,yy+fold+wrap+.006,zz-.05*abs(u)**2*max(0,1-t*4))))
        rows.append(row)
    for A,B in zip(rows,rows[1:]):
        for i in range(n): bm.faces.new((A[i],A[i+1],B[i+1],B[i]))
    uv=bm.loops.layers.uv.new('UVMap')
    for f in bm.faces:
        for l in f.loops: l[uv].uv=(l.vert.co.x*1.6+.5,l.vert.co.z*.8)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);o=newobj(name,bm);o.parent=rig;a=o.modifiers.new('a','ARMATURE');a.object=rig
    gs=[o.vertex_groups.new(name=k) for k in ('spine_03','cape_1','cape_2','cape_3','cape_4')];mids=[shz+.05,1.22,.86,.50,.2]
    for v in o.data.vertices:
        z=v.co.z;k=0
        while k<4 and z<mids[k+1]: k+=1
        if k>=4: gs[4].add([v.index],1,'REPLACE');continue
        q=min(1,max(0,(mids[k]-z)/(mids[k]-mids[k+1])));gs[k].add([v.index],1-q,'REPLACE');gs[k+1].add([v.index],q,'REPLACE')
    return o
cape('cape',.17,.36,.14);cape('capeshort',.16,.27,.62);cape('caperag',.17,.38,.20,rag=1)
o=dup([k for k in KEEP if k.name=='capeshort'][0],'tail')
for v in o.data.vertices: v.co.x=v.co.x*.22+.05
KEEP.append(o)
arcb=bmesh.new();A=[]
for i in range(25):
    a=(i/24*2-1)*2.15;A.append((arcb.verts.new((math.sin(a)*.10,nk.y+.012+math.cos(a)*.085,nk.z-.02)),arcb.verts.new((math.sin(a)*.17,nk.y+.03+math.cos(a)*.13,nk.z+.13*(.35+.65*max(0,math.cos(a*.72)))))))
for a,b in zip(A,A[1:]): arcb.faces.new((a[0],b[0],b[1],a[1]))
o=newobj('highcollar',arcb,'spine_03');thick(o,.005);boxuv(o)
def wings(name,shape,layers=1,th=.006):
    bm=bmesh.new()
    for s in(1,-1):
        for poly in shape:
            vs=[bm.verts.new((s*(.05+p[0]),bk+.03+p[0]*.28+p[2],1.30+p[1])) for p in poly];bm.faces.new(vs if s>0 else vs[::-1])
    bmesh.ops.triangulate(bm,faces=bm.faces[:]);o=newobj(name,bm,None,False);thick(o,th);boxuv(o,4)
    o.parent=rig;a=o.modifiers.new('a','ARMATURE');a.object=rig
    for s,S_ in((1,'l'),(-1,'r')): o.vertex_groups.new(name='wing_'+S_).add([v.index for v in o.data.vertices if v.co.x*s>0],1,'REPLACE')
    return o
def feather(x,y,a,l,w,d):
    c,s_=math.cos(a),math.sin(a);P=[(0,-w*.4),(l*.3,-w),(l*.8,-w*.8),(l,-w*.1),(l*.97,w*.3),(l*.6,w*.7),(0,w*.4)];return [(x+p*c-q*s_,y+p*s_+q*c,d) for p,q in P]
F=[]
for i in range(9): t=i/8;F.append(feather(.05+.50*t,.02+.26*math.sin(t*1.9),-1.45+1.75*t,.34+.20*t,.036,.0))
for i in range(8): t=i/7;F.append(feather(.04+.46*t,.05+.25*math.sin(t*1.9),-1.35+1.65*t,.20+.10*t,.032,-.012))
for i in range(8): t=i/7;F.append(feather(.03+.46*t,.08+.25*math.sin(t*1.9),-1.2+1.5*t,.11+.03*t,.03,-.022))
wings('featherwings',F)
wings('batwings',[[(0,0,0),(.22,.20,0),(.40,.36,0),(.62,.30,0),(.74,.10,0),(.62,-.02,0),(.60,-.14,0),(.50,-.10,0),(.42,-.24,0),(.32,-.14,0),(.22,-.30,0),(.14,-.14,0),(.02,-.2,0)]])
bm=bmesh.new()
for s in(1,-1):
    for L in ([(0,0),(.22,.20),(.40,.36)],[(.40,.36),(.60,.14),(.60,-.14)],[(.40,.36),(.46,.06),(.42,-.24)],[(.40,.36),(.28,.06),(.22,-.30)],[(.40,.36),(.62,.30),(.74,.10)]):
        tube(bm,[(s*(.05+x),bk+.026+x*.28,1.30+z) for x,z in L],lambda t:.012*(1-t*.7),6)
o=newobj('wingbones',bm);boxuv(o);o.parent=rig;a=o.modifiers.new('a','ARMATURE');a.object=rig
for s,S_ in((1,'l'),(-1,'r')): o.vertex_groups.new(name='wing_'+S_).add([v.index for v in o.data.vertices if v.co.x*s>0],1,'REPLACE')
wings('mechwings',[[(.02,.06,0),(.30,.30,0),(.66,.40,0),(.60,.28,0),(.34,.14,0),(.10,-.02,0)],[(.04,-.02,.01),(.32,.10,.01),(.64,.18,.01),(.56,.06,.01),(.30,-.04,.01),(.10,-.12,.01)],[(.04,-.12,.02),(.26,-.06,.02),(.50,-.04,.02),(.42,-.14,.02),(.22,-.18,.02),(.08,-.20,.02)]],th=.014)
# emblems: small grids wrapped on the clothes
from mathutils.bvhtree import BVHTree
def emblem(name,target,x,z,s):
    dg=bpy.context.evaluated_depsgraph_get();t=[k for k in KEEP if k.name==target][0]
    bv=BVHTree.FromPolygons([v.co for v in t.data.vertices],[p.vertices for p in t.data.polygons]);bm=bmesh.new();uv=bm.loops.layers.uv.new('UVMap');n=8;g=[]
    for j in range(n+1):
        for i in range(n+1):
            X=x+(i/n-.5)*s;Z_=z+(j/n-.5)*s;h=bv.ray_cast(Vector((X,-1,Z_)),Vector((0,1,0)))
            v=bm.verts.new((X,(h[0].y if h[0] else -.1)-.005,Z_));g.append((v,(i/n,j/n)))
    for j in range(n):
        for i in range(n):
            q=[g[j*(n+1)+i],g[j*(n+1)+i+1],g[(j+1)*(n+1)+i+1],g[(j+1)*(n+1)+i]];f=bm.faces.new([k[0] for k in q])
            for l,k in zip(f.loops,q): l[uv].uv=k[1]
    o=newobj(name,bm,'spine_03')
emblem('em_hoodie','hoodie',0,1.25,.15);emblem('em_tee','tee',0,1.24,.19);emblem('em_jacket','jacket',.095,1.285,.07);emblem('em_plate','plate',0,1.27,.13)
# ---------- people
PEOPLE=dict(
 hero=dict(g='m',hair='short01',hc=[.28,.27,.33],eye='brown',brow='eyebrow001',skin='young_lightskinned_male_diffuse2',tone=[1,.93,.86],beard=0.12,f={'chin-prominent-incr':.3,'head-scale-horiz-decr':.15,'eyebrows-trans-down':.2,'nose-scale-horiz-decr':.3}),
 zaki=dict(g='m',hair='short02',hc=[.42,.36,.33],eye='brown',brow='eyebrow004',skin='young_lightskinned_male_diffuse',tone=[1,.88,.76],beard=.30,f={'head-rectangular':.35,'chin-width-incr':.4,'nose-greek-incr':.3}),
 khaled=dict(g='m',hair='short04',hc=[.45,.38,.34],eye='brown',brow='eyebrow002',skin='middleage_lightskinned_male_diffuse',tone=[1,.86,.74],beard=1.0,f={'head-round':.35,'head-fat-incr':.35,'nose-scale-horiz-incr':.3,'cheek-l':0}),
 rogue=dict(g='m',hair='short03',hc=[2.6,2.7,3.1],eye='ice',brow='eyebrow006',skin='young_lightskinned_male_diffuse3',tone=[.93,.84,.80],beard=0,f={'head-triangular':.4,'head-scale-horiz-decr':.3,'nose-point-width-decr':.4}),
 sara=dict(g='f',wavy=1,hair='long01',hc=[1.05,.78,.66],eye='brown',brow='eyebrow009',skin='young_lightskinned_female_diffuse2',tone=[1,.94,.88],beard=0,lip=[.86,.36,.38],f={'head-oval':.4}),
 reem=dict(g='f',hair='long01',hc=[3.4,1.0,.72],eye='green',brow='eyebrow012',skin='young_lightskinned_female_diffuse',tone=[1,.95,.9],beard=0,lip=[.84,.32,.30],freckles=1,f={'head-round':.3,'nose-point-up':.4}),
 nini=dict(g='f',hair='bob01',hc=[.55,.55,.75],eye='deepblue',brow='eyebrow011',skin='young_lightskinned_female_diffuse3',tone=[1,.95,.89],beard=0,lip=[.88,.34,.44],f={'head-oval':.2,'head-invertedtriangular':.2,'l-eye-epicanthus-in':.3,'r-eye-epicanthus-in':.3}),
 archer=dict(g='f',hair='ponytail01',hc=[1.0,.68,.44],eye='green',brow='eyebrow012',skin='young_lightskinned_female_diffuse2',tone=[.95,.80,.68],beard=0,lip=[.74,.32,.28],f={'head-diamond':.35,'cheek-bones':0}),
 mage=dict(g='f',hair='bob02',hc=[.50,.36,.95],eye='lightblue',brow='eyebrow009',skin='young_lightskinned_female_diffuse',tone=[1,.92,.89],beard=0,lip=[.66,.22,.42],f={'head-triangular':.3,'eyes-up':0}))
PRETTY={'l-eye-scale-incr':.35,'r-eye-scale-incr':.35,'mouth-upperlip-volume-incr':.35,'mouth-lowerlip-volume-incr':.35,'nose-scale-vert-decr':.25,'nose-scale-horiz-decr':.3,'nose-width3-decr':.3,'chin-width-decr':.3,'mouth-scale-horiz-incr':.1}
FACEUNIT=svc('services.locationservice','LocationService').get_mpfb_data('targets')+'/expression/units/caucasian/'
def unit(o,names):
    ks=o.data.shape_keys.key_blocks if o.data.shape_keys else []
    for n,w in names.items(): TS.load_target(o,FACEUNIT+n+'.target.gz',weight=w,name='u_'+n)
json.dump({k:{a:b for a,b in v.items() if a!='f'} for k,v in PEOPLE.items()},open(S+'ch/people.json','w'))
from mathutils.kdtree import KDTree
def near(o,rest,keys,ids):
    "lashes and brows follow the lids through the same shape keys"
    ids=[i for i in ids if rest[i][2]>1.4*rest[:,2].max()/1.75];kd=KDTree(len(ids))
    for i in ids: kd.insert(rest[i],i)
    kd.balance();idx=[kd.find(v.co)[1] for v in o.data.vertices];o.shape_key_add(name='Basis')
    co=np.array([v.co[:] for v in o.data.vertices])
    for k,c in keys.items(): o.shape_key_add(name=k).data.foreach_set('co',(co+(c-rest)[idx]).ravel())
for pid,p in PEOPLE.items():
    if p['g']!=G: continue
    t={**(PRETTY if G=='f' else {'l-eye-scale-incr':.2,'r-eye-scale-incr':.2}),**{k:v for k,v in p['f'].items() if v}}
    b=human(MACRO,{**({'torso-vshape-incr':.3} if G=='m' else {}),**t});TS.bake_targets(b)
    b.data.transform(Matrix.Translation((0,0,0)))
    # weights of the shared body
    for v in b.data.vertices: pass
    tmp=dup(b,'tmp')
    r2=HS.add_builtin_rig(b,'game_engine')
    b.name=pid
    REST={'mouth-corner-puller':.22,'eye-left-slit':.06,'eye-right-slit':.06}
    SMILE={'mouth-corner-puller':.75,'mouth-upward-retraction':.12,'eye-left-slit':.28,'eye-right-slit':.28}
    BLINK={'eye-left-closure':1,'eye-right-closure':1}
    OPEN={'mouth-open':.55,'mouth-corner-puller':.3}
    def shape(d):
        q=dup(tmp,'q');unit(q,{**{k:0 for k in ()},**d});active(q);bpy.ops.object.shape_key_remove(all=True,apply_mix=True);c=np.empty(len(q.data.vertices)*3);q.data.vertices.foreach_get('co',c);bpy.data.objects.remove(q);return c.reshape(-1,3)
    rest=shape(REST);keys={'smile':shape(SMILE),'blink':shape({**REST,**BLINK}),'open':shape({**REST,**OPEN})}
    b.data.vertices.foreach_set('co',rest.ravel());b.data.update()
    # masks for lips and beard as a colour attribute, used only while baking the skin
    gl={g.name:g.index for g in b.vertex_groups}
    att=b.data.color_attributes.new('mask','FLOAT_COLOR','POINT');fz_=[c for c in rest]
    cy=min(v.co.y for v in b.data.vertices if v.co.z>nk.z+.05);mz=np.mean([v.co.z for v in b.data.vertices if any(g.group==gl['lips'] for g in v.groups)])
    lips=set(v.index for v in b.data.vertices if any(g.group==gl['lips'] for g in v.groups))
    for v in b.data.vertices:
        c=v.co;z=c.z-mz;yy=c.y-cy
        sm=lambda a,b_,x:min(1,max(0,(x-a)/(b_-a)))
        be=sm(-.105,-.062,z)*sm(.040,.020,z-max(0,yy-.045)*.75)*sm(.120,.09,yy)*(1-sm(.004,.014,z)*sm(.028,.018,abs(c.x)))
        cheek=math.exp(-(((abs(c.x)-.043)/.020)**2+((z-.035)/.020)**2))*(yy<.08)
        att.data[v.index].color=(1.0 if v.index in lips else 0,0 if v.index in lips else be,cheek,1)
    bd=set(v.index for v in b.data.vertices if any(g.group==gl['body'] for g in v.groups));uvl=b.data.uv_layers[0].data;T=[]
    for f in b.data.polygons:
        if all(i in bd for i in f.vertices):
            L=[(tuple(uvl[l].uv),tuple(att.data[b.data.loops[l].vertex_index].color)[:3],tuple(b.data.vertices[b.data.loops[l].vertex_index].co)) for l in f.loop_indices]
            for k in range(1,len(L)-1): T.append([[*L[j][0],*L[j][1],*L[j][2]] for j in (0,k,k+1)])
    np.save(S+f'ch/mask_{pid}.npy',np.array(T,dtype='f4'))
    for grp in ('eyebrows','eyelashes'):
        n=p['brow'] if grp=='eyebrows' else ('eyelashes04' if G=='f' else 'eyelashes01');o=asset(MH+f'{grp}/{n}/{n}.mhclo',b,grp.capitalize());realize(o,f'{pid}_{grp[3:7]}')
        near(o,rest,keys,bd)
    o=asset(MH+'eyes/high-poly/high-poly.mhclo',b,'Eyes');realize(o,pid+'_eyes')
    o=asset(MH+f"hair/{p['hair']}/{p['hair']}.mhclo",b,'Hair');realize(o,pid+'_hair')
    if p.get('wavy'):
        for v in o.data.vertices:
            c=v.co;k=min(1,max(0,(eyez-.02-c.z)/.12));c.x+=math.sin(c.z*52+c.y*9)*.011*k;c.y+=math.cos(c.z*47+c.x*14)*.012*k;c.x*=1+.10*k
    if pid=='reem':
        for v in o.data.vertices:
            c=v.co;k=min(1,max(0,(eyez-.10-c.z)/.2));c.z+=(eyez-.10-c.z)*.30*(k>0)
    if p['hair'].startswith('bob'):
        me=o.data;hy=Y
        for v in me.vertices:
            c=v.co;c.x=-c.x;lim=eyez+.030;fr=min(1,max(0,(eyey+.055-c.y)/.03))*min(1,max(0,(.066-abs(c.x))/.02))
            if c.z<lim: c.z+=(lim-(lim-c.z)*.12-c.z)*fr;c.y-=.006*fr
        me.flip_normals()
    sc2='short04' if G=='m' else 'ponytail01'
    if p['hair']!=sc2: o=asset(MH+f'hair/{sc2}/{sc2}.mhclo',b,'Hair');realize(o,pid+'_under')
    if G=='f': o=asset(MH+'hair/short04/short04.mhclo',b,'Hair');realize(o,pid+'_capt')
    b.data.name=pid
    b.shape_key_add(name='Basis')
    for k,c in keys.items():
        sk=b.shape_key_add(name=k);sk.data.foreach_set('co',c.ravel())
    d=split(b,pid+'_head',ishead)
    if G=='m': # a full beard also gets a thin shell
        pass
    b.hide_render=True;bpy.data.objects.remove(tmp)
    # move every piece on the shared rig
    for o in KEEP:
        if o.name.startswith(pid+'_'):
            o.parent=rig
            for m in o.modifiers:
                if m.type=='ARMATURE': m.object=rig
bpy.ops.wm.save_as_mainfile(filepath=S+f'ch/kit_{G}.blend')
# export
for o in bpy.data.objects: o.select_set(False)
tris=0
for o in KEEP:
    o.data.materials.clear();o.hide_set(False);o.select_set(True)
    q=sum(len(p.vertices)-2 for p in o.data.polygons);tris+=q
    if q>9000: print('HEAVY',o.name,q)
rig.select_set(True);print('parts',len(KEEP),'tris',tris)
bpy.ops.export_scene.gltf(filepath=S+f'ch/kit_{G}.glb',use_selection=True,export_format='GLB',export_materials='NONE',export_animations=False,export_skins=True,export_morph=True,export_morph_normal=False,export_tangents=False,export_yup=True,export_apply=False,export_all_influences=False,export_vertex_color='NONE')
