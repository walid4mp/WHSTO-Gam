# high quality stills of the same people. usage: portraits.py <m|f> job,job
from dress import *
from mathutils import Matrix
OUT=S+'ch/art/';os.makedirs(OUT,exist_ok=True)
g=sys.argv[-2];jobs=sys.argv[-1].split(',')
start();bpy.ops.wm.open_mainfile(filepath=S+f'ch/kit_{g}.blend')
for o in list(bpy.data.objects):
    if o.name in PE: bpy.data.objects.remove(o)
rig=bpy.data.objects['Rig'];rig.hide_render=True
B=rig.data.bones;hd=B['head'].head_local;eye=Vector((0,hd.y-.09,hd.z+.055))
def lights(tgt,k=1.0,rim=(.62,.76,1),key=(1,.94,.86)):
    for o in [o for o in bpy.data.objects if o.type=='LIGHT']: bpy.data.objects.remove(o)
    t=Vector(tgt)
    light('AREA',t+Vector((-1.5,-2.4,1.5)),120*k,1.2,key,tgt);light('AREA',t+Vector((1.9,1.5,1.3)),230*k,.8,rim,tgt);light('AREA',t+Vector((-1.9,1.4,.9)),90*k,.8,rim,tgt);light('AREA',t+Vector((2.2,-2.2,.2)),30*k,2,(1,.88,.9),tgt)
studio()
def ik(hands):
    for o in [o for o in bpy.data.objects if o.name.startswith('ik')]: bpy.data.objects.remove(o)
    for s in 'lr':
        b=rig.pose.bones['lowerarm_'+s]
        for c in list(b.constraints): b.constraints.remove(c)
        if s in hands:
            for k,(n,co) in enumerate((('t',hands[s][0]),('p',hands[s][1]))):
                e=bpy.data.objects.new('ik'+n+s,None);e.location=co;bpy.context.collection.objects.link(e)
            c=b.constraints.new('IK');c.target=bpy.data.objects['ikt'+s];c.pole_target=bpy.data.objects['ikp'+s];c.chain_count=2
            best=(9,0)
            for a in range(-180,180,15):          # the pole angle that puts the elbow closest to the pole
                c.pole_angle=math.radians(a);bpy.context.view_layer.update();d=(b.head-Vector(hands[s][1])).length
                best=min(best,(d,a))
            c.pole_angle=math.radians(best[1]);bpy.context.view_layer.update()
def fingers(s,k):
    ax=(B['pinky_01_'+s].head_local-B['index_01_'+s].head_local).normalized()*(1 if s=='r' else -1)
    for f in('index','middle','ring','pinky'):
        for j in(1,2,3):
            b=rig.pose.bones[f'{f}_0{j}_{s}'];m=b.bone.matrix_local.to_3x3();b.matrix_basis=(m.inverted()@Matrix.Rotation(k*[1.1,1.3,.8][j-1],3,ax)@m).to_4x4()
def smooth():
    for o in bpy.data.objects:
        if o.type=='MESH' and not o.hide_render and not any(m.type=='SUBSURF' for m in o.modifiers) and len(o.data.polygons)<7000 and not o.name.startswith('em_'):
            m=o.modifiers.new('ss','SUBSURF');m.levels=0;m.render_levels=1
def cam(tgt,off,scale=None,lens=75):
    for o in [o for o in bpy.data.objects if o.type=='CAMERA']: bpy.data.objects.remove(o)
    camera(Vector(tgt)+Vector(off),tgt,ortho=scale,lens=lens)
def head(yaw,nod=0,tilt=0): return {'neck_01':[((0,0,1),yaw*.35),((1,0,0),nod*.4)],'head':[((0,0,1),yaw*.65),((1,0,0),nod*.6),((0,1,0),tilt)]}
def shot(n,w,h,sm=48): smooth();render(OUT+n+'.png',w,h,sm)
for j in jobs:
    k,*a=j.split(':')
    if k=='head':
        p=a[0];dress(p,p);pose(rig,A_POSE);ik({});keys(p,smile=.75);c=eye+Vector((0,.05,-.035));lights(c);cam(c,(-.62,-2.4,.08),.42);shot('head_'+p,320,320,40)
    if k=='full':
        p=a[0];dress(p,p);H=.0
        if p=='hero':
            pose(rig,{'pelvis':[((0,1,0),2)],'spine_02':[((0,1,0),-3)],'thigh_l':[((0,1,0),-3)],**head(14,-2,-3)});ik({'l':((.30,-.05,1.02),(.8,.25,1.1)),'r':((-.33,-.06,.86),(-.6,.6,1.0))});fingers('l',.75);fingers('r',.6)
        else:
            pose(rig,{'pelvis':[((0,1,0),-2)],'spine_02':[((0,1,0),3)],**head(-12,-2,4)});ik({'r':((-.235,-.03,1.02),(-.8,.2,1.05)),'l':((.33,-.24,1.36),(.6,.1,.8))});fingers('r',.7);fingers('l',.12)
        keys(p,smile=.95);c=Vector((0,0,.90));lights(c,1.25);cam(c,(-.9 if p=='hero' else .9,-5.5,.12),1.94);shot(p+'_full',620,1240,40)
    if k=='bust':
        p=a[0];dress(p,p);pose(rig,{**head(-8,0,-3)});ik({'l':((.34,-.05,.95),(.8,.3,1.1)),'r':((-.34,-.05,.95),(-.8,.3,1.1))});keys(p,smile=.6);c=eye+Vector((0,.05,-.25));lights(c,1.1);cam(c,(.7,-2.6,.05),.98);shot('zayd',560,944,48)
    if k=='card':
        p,look,(tw)=a[0],a[1],a[2];dress(p,look);pose(rig,{'spine_03':[((0,0,1),-10)],**head(16,-3,-4)});ik({'l':((.33,-.05,.95),(.8,.3,1.1)),'r':((-.33,-.05,.95),(-.8,.3,1.1))});keys(p,smile=.6);c=eye+Vector((0,.05,-.13));lights(c,1.1,rim=lin(tw));cam(c,(-.75,-2.5,.02),.80);shot('c_'+p,584,912,40)
    if k=='couple':
        p=a[0];yaw=62 if p=='hero' else -62;dress(p,p);pose(rig,{'spine_03':[((1,0,0),6)],**head(0,8 if p=='hero' else -6,0)});ik({'l':((.33,-.05,.95),(.8,.3,1.1)),'r':((-.33,-.05,.95),(-.8,.3,1.1))});keys(p,smile=.95);c=eye+Vector((0,.05,-.10))
        r=math.radians(yaw);t=c+Vector((0,0,0));q=Matrix.Rotation(-r,3,'Z')
        for o in [o for o in bpy.data.objects if o.type=='LIGHT']: bpy.data.objects.remove(o)
        for off,e,s,col in (((-1.4,-2.4,1.3),110,1.2,(1,.86,.78)),((1.9,1.6,1.2),220,.8,(1,.62,.72)),((-1.9,1.5,1),180,.8,(1,.70,.55))): light('AREA',t+q@Vector(off),e,s,col,t)
        cam(t,q@Vector((0,-2.6,.03)),.74);shot('couple_'+p,900,900,48)
