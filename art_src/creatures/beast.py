# turns sculpted creatures into 16-frame sheets.  usage: beast.py name[,name] [frames|all] ; frames 0-9 move, 10-11 wind-up, 12-13 strike, 14 hit, 15 calm
from lib import *
import hard, numpy as np, time
from hard import M as HM, OBJ, lin
from sdf import *
from mathutils import Matrix, Vector
def skinmat(kind,**o):
    m=bpy.data.materials.new('s_'+kind);m.use_nodes=True;nt=m.node_tree;p=nt.nodes['Principled BSDF'];N=nt.nodes.new;L=nt.links.new
    ca=N('ShaderNodeAttribute');ca.attribute_name='Col';ra=N('ShaderNodeAttribute');ra.attribute_name='rest';co=ra.outputs['Vector']
    def S(k,v): p.inputs[k.replace('_',' ')].default_value=v
    n=N('ShaderNodeTexNoise');n.inputs['Scale'].default_value=o.get('ns',.22);n.inputs['Detail'].default_value=8;L(co,n.inputs['Vector'])
    mr=N('ShaderNodeMapRange');mr.inputs[1].default_value=.3;mr.inputs[2].default_value=.7;mr.inputs[3].default_value=1-o.get('var',.35);mr.inputs[4].default_value=1+o.get('var',.35);L(n.outputs[0],mr.inputs[0])
    mx=N('ShaderNodeVectorMath');mx.operation='SCALE';L(ca.outputs['Color'],mx.inputs[0]);L(mr.outputs[0],mx.inputs['Scale']);L(mx.outputs[0],p.inputs['Base Color'])
    S('Roughness',o.get('rough',.5))
    if o.get('sss',.12): S('Subsurface_Weight',o.get('sss',.12));p.inputs['Subsurface Radius'].default_value=o.get('ssr',(3,1.2,.8));p.inputs['Subsurface Scale'].default_value=o.get('ssc',1)
    if kind=='scale':
        v=N('ShaderNodeTexVoronoi');v.inputs['Scale'].default_value=o.get('bs',.42);L(co,v.inputs['Vector']);h=v.outputs[0];inv=True
    elif kind=='rock':
        v=N('ShaderNodeTexNoise');v.inputs['Scale'].default_value=o.get('bs',.5);v.inputs['Detail'].default_value=12;L(co,v.inputs['Vector']);h=v.outputs[0];inv=False
    elif kind=='cloth':
        v=N('ShaderNodeTexWave');v.inputs['Scale'].default_value=o.get('bs',.6);v.inputs['Distortion'].default_value=3;L(co,v.inputs['Vector']);h=v.outputs[0];inv=False
    else:
        v=N('ShaderNodeTexNoise');v.inputs['Scale'].default_value=o.get('bs',1.1);v.inputs['Detail'].default_value=6;L(co,v.inputs['Vector']);h=v.outputs[0];inv=False
    b=N('ShaderNodeBump');b.invert=inv;b.inputs['Strength'].default_value=o.get('bump',.35);b.inputs['Distance'].default_value=o.get('bd',.8);L(h,b.inputs['Height']);L(b.outputs[0],p.inputs['Normal'])
    for k in('Metallic','Coat_Weight','Coat_Roughness','Transmission_Weight','IOR','Alpha','Sheen_Weight','Specular_IOR_Level'):
        if k in o: S(k,o[k])
    if 'glow' in o: L(mx.outputs[0],p.inputs['Emission Color']);S('Emission_Strength',o['glow']*(.42 if o['glow']>1.5 else 1))
    return m
def furmat():
    m=bpy.data.materials.new('fur');m.use_nodes=True;nt=m.node_tree;p=nt.nodes['Principled BSDF'];ca=nt.nodes.new('ShaderNodeAttribute');ca.attribute_name='Col';hi=nt.nodes.new('ShaderNodeHairInfo');mr=nt.nodes.new('ShaderNodeMapRange');mr.inputs[3].default_value=.55;mr.inputs[4].default_value=1.35
    nt.links.new(hi.outputs['Intercept'],mr.inputs[0]);mx=nt.nodes.new('ShaderNodeVectorMath');mx.operation='SCALE';nt.links.new(ca.outputs['Color'],mx.inputs[0]);nt.links.new(mr.outputs[0],mx.inputs['Scale']);nt.links.new(mx.outputs[0],p.inputs['Base Color']);p.inputs['Roughness'].default_value=.55;p.inputs['Specular IOR Level'].default_value=.25;return m
class Beast:
    def __init__(s,bones): s.rig=Rig(bones);s.G=[];s.rigid=[];s.fr=None
    def soft(s,L,kind='skin',res=1.2,k=3,disp=None,ws=3.0,fur=None,island=0.0,**o):
        v,f,c,bn,W=build(L,res,k,disp,ws,island);me=bpy.data.meshes.new('g');me.from_pydata(v.tolist(),[],f.tolist());me.shade_smooth()
        a=me.color_attributes.new('Col','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[c,np.ones(len(c))].astype(np.float32).ravel());me.color_attributes.active_color=a
        a=me.attributes.new('rest','FLOAT_VECTOR','POINT');a.data.foreach_set('vector',v.astype(np.float32).ravel())
        ob=bpy.data.objects.new('g',me);bpy.context.collection.objects.link(ob);ob.parent=s.holder();me.materials.append(o['mat'] if 'mat' in o else skinmat(kind,**o))
        if fur:
            # strands as thin curved blades: they follow the skin exactly
            s.G.append([ob,v,bn,W,None]);s.fur(v,f,c,bn,W,**fur)
        else: s.G.append([ob,v,bn,W,None])
        return ob
    def fur(s,v,f,c,bn,W,n=9000,l=6,w=.32,grav=.5,mask=None,jit=.35,flow=(-.6,0,-1),seed=1,tint=1.0):
        rg=np.random.RandomState(seed);t=v[f];cr=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);ar=np.linalg.norm(cr,axis=1);nn=cr/np.maximum(ar,1e-9)[:,None]
        if np.sum(((t.mean(1)-v.mean(0))*nn).sum(1)*ar)<0: nn=-nn
        pr=ar.copy()
        if mask is not None: pr*=np.clip(mask(t.mean(1)),0,1)
        i=rg.choice(len(f),n,p=pr/pr.sum());u=rg.rand(n,2);u=np.where(u.sum(1,keepdims=True)>1,1-u,u);bar=np.c_[1-u.sum(1),u];q=(t[i]*bar[:,:,None]).sum(1);d=nn[i]+np.array(flow)*grav+rg.normal(0,jit,(n,3))*.6;d/=np.linalg.norm(d,axis=1)[:,None]
        ln=l*(.6+.6*rg.rand(n)) if np.isscalar(l) else l(q)*(.6+.6*rg.rand(n));d2=d+np.array(flow)*grav*.8;d2/=np.linalg.norm(d2,axis=1)[:,None]
        sd=np.cross(d,rg.normal(size=(n,3)));sd/=np.linalg.norm(sd,axis=1)[:,None];P0=q-nn[i]*.4;P1=q+d*ln[:,None]*.5;P2=P1+d2*ln[:,None]*.5
        V=np.stack([P0-sd*w,P0+sd*w,P1-sd*w*.75,P1+sd*w*.75,P2],1).reshape(-1,3);k=np.arange(n)[:,None]*5;Q=np.concatenate([k+[0,1,3],k+[0,3,2],k+[2,3,4]]);wb=(W[f[i]]*bar[:,:,None]).sum(1);cc=(c[f[i]]*bar[:,:,None]).sum(1)*(.75+.5*rg.rand(n))[:,None]*tint
        CC=np.repeat(cc[:,None],5,1)*np.array([.5,.5,.95,.95,1.35])[None,:,None];me=bpy.data.meshes.new('fur');me.from_pydata(V.tolist(),[],Q.tolist())
        a=me.color_attributes.new('Col','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[CC.reshape(-1,3),np.ones(len(V))].astype(np.float32).ravel())
        NN=np.repeat((nn[i]*.75+d*.25),5,0);ob=bpy.data.objects.new('fur',me);bpy.context.collection.objects.link(ob);ob.parent=s.holder();me.shade_smooth()
        m=bpy.data.materials.get('furm')
        if not m:
            m=bpy.data.materials.new('furm');m.use_nodes=True;nt=m.node_tree;p=nt.nodes['Principled BSDF'];ca=nt.nodes.new('ShaderNodeAttribute');ca.attribute_name='Col';nt.links.new(ca.outputs['Color'],p.inputs['Base Color']);p.inputs['Roughness'].default_value=.6;p.inputs['Specular IOR Level'].default_value=.2
            na=nt.nodes.new('ShaderNodeAttribute');na.attribute_name='nrm';nt.links.new(na.outputs['Vector'],p.inputs['Normal'])
        a=me.attributes.new('nrm','FLOAT_VECTOR','POINT');me.materials.append(m);s.G.append([ob,V,bn,np.repeat(wb,5,0),NN])
    def surf(s,v,f,c,bn,W,m):
        me=bpy.data.meshes.new('sf');me.from_pydata(v.tolist(),[],[list(map(int,q)) for q in f]);me.shade_smooth();a=me.color_attributes.new('Col','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[c,np.ones(len(c))].astype(np.float32).ravel());a=me.attributes.new('rest','FLOAT_VECTOR','POINT');a.data.foreach_set('vector',v.astype(np.float32).ravel())
        ob=bpy.data.objects.new('sf',me);bpy.context.collection.objects.link(ob);ob.parent=s.holder();me.materials.append(m);s.G.append([ob,v,bn,W,None]);return ob
    def wing(s,root,l,col,edge,parent,side,name='w',bone_col=None,feather=False,up=.12,r=1):
        "leathery wing: arm, wrist, four fingers and a sagging skin between them"
        g=1 if side=='_l' else -1;R0=np.array(root,float)*np.array([1,g,1]);q=lambda x,y,z:R0+np.array([x*l,g*y*l,z*l]);wr=q(.14,.42,up);tip=[q(.22,1.0,.02),q(-.22,.92,-.02),q(-.50,.66,-.03),q(-.60,.34,-.02)];tail=q(-.50,.03,-.03)
        a,b=name+'0'+side,name+'1'+side;s.rig.b[a]=(parent,R0);s.rig.b[b]=(a,wr);bc=bone_col or col
        L=[C(R0,wr,.040*l*r,.030*l*r,bc,a)]+[P([wr,wr+(t-wr)*.5+np.array([.05*l,g*.03*l,.02*l]),t],[.026*l*r,.017*l*r,.006*l*r],bc,b) for t in tip]+[C(wr,wr+np.array([.09*l,0,.05*l]),.014*l*r,.003*l,'#1c1614',b)]
        s.soft(L,'skin',max(.45,l*.012),l*.012,rough=.5,bump=.4)
        F=[tip[0],tip[1],tip[2],tip[3],tail];V_=[];Fc=[];Cc=[];Wt=[];n,m=12,9
        for k in range(4):
            A,Bp=F[k],F[k+1];oB=wr if k<3 else R0
            for i in range(n+1):
                for j in range(m+1):
                    u,v=i/n,j/m;P0=wr+(A-wr)*u+np.array([.05*l,g*.03*l,.02*l])*4*u*(1-u)*(1 if k<4 else 0);P1=oB+(Bp-oB)*u+(np.array([.05*l,g*.03*l,.02*l])*4*u*(1-u) if k<3 else 0);sc=4*v*(1-v);pt=P0+(P1-P0)*v;pt=pt+(wr-pt)*.17*sc*u**3+np.array([0,0,-.035*l*sc*u])
                    V_.append(pt);t=u**2*.7+.15*sc;Cc.append(lin3(col)*(1-t)+lin3(edge)*t);w=np.clip(1-(np.linalg.norm(pt-wr)/(.42*l))*(1 if g*(wr[1]-pt[1])>0 else 0),0,1);Wt.append([1-w,w])
            o=k*(n+1)*(m+1);Fc+=[(o+i*(m+1)+j,o+(i+1)*(m+1)+j,o+(i+1)*(m+1)+j+1,o+i*(m+1)+j+1) for i in range(n) for j in range(m)]
        mt=skinmat('skin',rough=.5,sss=.25,bump=.4,bs=.9,var=.35);mt.node_tree.nodes['Principled BSDF'].inputs['Transmission Weight'].default_value=0
        s.surf(np.array(V_),Fc,np.array(Cc),[a,b],np.array(Wt),mt)
    def holder(s):
        h=bpy.data.objects.get('holder')
        if not h: h=bpy.data.objects.new('holder',None);bpy.context.collection.objects.link(h)
        return h
    def hold(s,fn,bone,at,R=None,sc=1,args=()):
        "hard-surface piece that follows one bone; fn builds it with its grip at the origin, pointing +X"
        n=len(OBJ);fn(*args);e=bpy.data.objects.new('h',None);bpy.context.collection.objects.link(e);e.parent=s.holder()
        for o in OBJ[n:]: o.parent=e
        A=np.eye(4);A[:3,:3]=(R if R is not None else np.eye(3))*sc;A[:3,3]=at;s.rigid.append((e,bone,A));return e
    def set(s,pose):
        Ms=s.rig.mats(pose)
        for ob,v,bn,W,nr in s.G:
            q=s.rig.skin(v,bn,W,Ms);ob.data.vertices.foreach_set('co',q.astype(np.float32).ravel())
            if nr is not None:
                r=np.zeros_like(nr)
                for i,b in enumerate(bn): r+=W[:,i][:,None]*(nr@Ms[b][0].T)
                r/=np.maximum(np.linalg.norm(r,axis=1),1e-6)[:,None];r=r@np.array(s.holder().matrix_world.to_3x3()).T;ob.data.attributes['nrm'].data.foreach_set('vector',r.astype(np.float32).ravel())
            ob.data.update()
        for e,b,A in s.rigid:
            R,t=Ms[b];m=np.eye(4);m[:3,:3]=R;m[:3,3]=t;e.matrix_local=Matrix((m@A).tolist())
CW,CH,FOOT=200,180,168
def scene(yaw=30,boss=False,el=10,k=1.0,rim=(.62,.78,1)):
    hard.stage(world=.62)
    h=bpy.data.objects.get('holder') or Beast.holder(None);h.rotation_euler=(0,0,math.radians(-yaw))
    c=Vector((0,0,FOOT-CH/2));e=math.radians(el);o=camera(c+Vector((0,-600*math.cos(e),600*math.sin(e))),c,ortho=CW);bpy.context.scene.camera.data.clip_end=2000
    for l,p,sz,col in(((-110,-200,220),620000*k,110,(1,.94,.86)),((130,150,170),820000*k,90,rim),((-150,130,90),260000*k,90,rim),((150,-210,20),90000*k,160,(1,.9,.86))): light('AREA',l,p,sz,col,(0,0,55))
def sheet(name,fn,boss,frames,out,px=None,sm=40):
    frames=[f for f in frames if not os.path.exists(f'{out}/{name}_{f:02d}.png')]
    if not frames: return
    t=time.time();bpy.ops.wm.read_factory_settings(use_empty=True);hard._m.clear();OBJ.clear();r=fn();be,pose=r[0],r[1];kw=r[2] if len(r)>2 else {}
    scene(boss=boss,**kw);px=px or (3 if boss else 2);bpy.context.scene.render.use_persistent_data=False
    os.makedirs(out,exist_ok=True)
    for f in frames:
        be.set(pose(f));bpy.context.view_layer.update();render(f'{out}/{name}_{f:02d}.png',CW*px,CH*px,sm)
    print(name,len(frames),'frames',round(time.time()-t),'s',flush=True)
def cyc(f): 
    "phase of the walk, wind-up amount, strike amount, hit"
    return (f/10*2*math.pi if f<10 else 0),{10:.7,11:1}.get(f,0),{12:.75,13:1}.get(f,0),1 if f==14 else 0
