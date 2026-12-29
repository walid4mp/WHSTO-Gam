"""Landscape kit: numpy geometry -> Blender Cycles, orthographic, repeats every 1280 units in x.
World: x right, y away from the camera, z up; z=0,y=0 lands on the walking line of the game."""
import os,sys,math,bpy,numpy as np
from math import sin,cos,pi
PW=float(os.environ.get('PW','1280'));EL=math.radians(7);PXU=2400/1280
A=np.array
def lin(h):
    if not isinstance(h,str): return tuple(h)
    return tuple(c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4 for c in (int(h[i:i+2],16)/255 for i in(1,3,5)))
# ---- noise, periodic in x
def _h(ix,iy,s):
    n=(ix.astype(np.int64)*374761393+iy.astype(np.int64)*668265263+s*1274126177)&0xffffffff;n=((n^(n>>13))*1274126177)&0xffffffff;return ((n^(n>>16))&0xffff)/65536*2*pi
def perlin(x,y,sc,seed=0,per=PW):
    n=max(1,round(per/sc));u=x/per*n;v=y/sc;i=np.floor(u).astype(int);j=np.floor(v).astype(int);f=u-i;g=v-j;w=lambda t:t*t*t*(t*(t*6-15)+10)
    def gr(a,b): t=_h((i+a)%n,j+b,seed);return np.cos(t)*(f-a)+np.sin(t)*(g-b)
    a=gr(0,0);b=gr(1,0);c=gr(0,1);d=gr(1,1);U=w(f);W=w(g);return ((a+(b-a)*U)*(1-W)+(c+(d-c)*U)*W)*1.5
def fbm(x,y,sc,o=5,seed=0,g=.5,per=PW): return sum(perlin(x,y,sc/2**k,seed+k,per)*g**k for k in range(o))
def ridged(x,y,sc,o=7,seed=0,per=PW):
    r=0;w=1;a=1
    for k in range(o): n=1-np.abs(perlin(x,y,sc/2**k,seed+k,per)*1.25);n=n*n*w;r=r+n*a;w=np.clip(n*1.9,0,1);a*=.5
    return r/1.6
def sstep(a,b,x): t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
# ---- geometry
class Geo:
    def __init__(s): s.p=[]
    def add(s,V,F,C,m): 
        V=np.asarray(V,float);C=np.asarray(lin(C) if isinstance(C,str) else C,float);C=np.broadcast_to(C,(len(V),3)) if C.ndim==1 else C;s.p.append((V,np.asarray(F),C,m));return s
    def merge(s,o,M=None,T=(0,0,0),k=1):
        for V,F,C,m in o.p: s.p.append(((V*k if M is None else (V*k)@M.T)+A(T),F,C,m))
        return s
    def mesh(s,name='g'):
        V=np.concatenate([p[0] for p in s.p]);C=np.concatenate([p[2] for p in s.p]);L=[];S=[];MI=[];o=0;mats=[]
        for v,f,c,m in s.p:
            if m not in mats: mats.append(m)
            L.append((f+o).ravel());S.append(np.full(len(f),f.shape[1]));MI.append(np.full(len(f),mats.index(m)));o+=len(v)
        L=np.concatenate(L);S=np.concatenate(S);MI=np.concatenate(MI);me=bpy.data.meshes.new(name);me.vertices.add(len(V));me.vertices.foreach_set('co',V.astype(np.float32).ravel());me.loops.add(len(L));me.loops.foreach_set('vertex_index',L.astype(np.int32));me.polygons.add(len(S));me.polygons.foreach_set('loop_start',np.concatenate([[0],np.cumsum(S)[:-1]]).astype(np.int32));me.polygons.foreach_set('material_index',MI.astype(np.int32))
        for m in mats: me.materials.append(MAT[m])
        me.update(calc_edges=True);a=me.color_attributes.new('Col','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[C,np.ones(len(C))].astype(np.float32).ravel())
        sm=np.array([MATO[m].get('smooth',True) for m in mats])[MI];me.polygons.foreach_set('use_smooth',sm);return me
def put(me,x=0,y=0,z=0,rz=0,k=1,wrap=True,margin=420,rx=0,ry=0):
    for o in((-PW,0,PW) if wrap else (0,)):
        if wrap and not -margin<x%PW+o<PW+margin: continue
        ob=bpy.data.objects.new('o',me);ob.location=((x%PW if wrap else x)+o,y,z);ob.rotation_euler=(rx,ry,rz);ob.scale=(k,k,k) if not isinstance(k,tuple) else k;bpy.context.collection.objects.link(ob)
def frames(P):
    P=np.asarray(P,float);T=np.gradient(P,axis=0);T/=np.linalg.norm(T,axis=1)[:,None]+1e-9;u=A([0,0,1.]) if abs(T[0][2])<.9 else A([1.,0,0]);N=[]
    for t in T: u=u-t*(u@t);u/=np.linalg.norm(u)+1e-9;N.append(u)
    N=A(N);return P,T,N,np.cross(T,N)
def tube(P,R,seg=8,cap=True,rib=0,nrib=0):
    P,T,N,B=frames(P);R=np.broadcast_to(np.asarray(R,float),(len(P),));a=np.arange(seg)*2*pi/seg;r=1+rib*np.cos(a*nrib) if nrib else np.ones(seg)
    V=(P[:,None]+(np.cos(a)*r)[None,:,None]*N[:,None]*R[:,None,None]+(np.sin(a)*r)[None,:,None]*B[:,None]*R[:,None,None]).reshape(-1,3);n=len(P);i,j=np.meshgrid(np.arange(n-1),np.arange(seg),indexing='ij');i=i.ravel();j=j.ravel();k=(j+1)%seg
    return V,np.c_[i*seg+j,i*seg+k,(i+1)*seg+k,(i+1)*seg+j]
def curve(P,n=8):
    P=np.asarray(P,float);t=np.linspace(0,len(P)-1,n);Q=[]
    for s in t:
        i=min(int(s),len(P)-2);f=s-i;a=P[max(i-1,0)];b=P[i];c=P[i+1];d=P[min(i+2,len(P)-1)];Q.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return A(Q)
def lathe(pr,seg=32,c=(0,0,0)):
    pr=np.asarray(pr,float);a=np.arange(seg)*2*pi/seg;V=np.stack([pr[:,None,1]*np.cos(a),pr[:,None,1]*np.sin(a),np.repeat(pr[:,:1],seg,1)],-1).reshape(-1,3)+A(c);n=len(pr);i,j=np.meshgrid(np.arange(n-1),np.arange(seg),indexing='ij');i=i.ravel();j=j.ravel();k=(j+1)%seg;return V,np.c_[i*seg+j,i*seg+k,(i+1)*seg+k,(i+1)*seg+j]
def box(c,s,rz=0,rx=0,ry=0):
    V=A([(x,y,z) for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)])*A(s);V=V@rot(rz,rx,ry).T+A(c);return V,A([(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)])
def rot(z=0,x=0,y=0): c,s=cos(z),sin(z);Z=A([[c,-s,0],[s,c,0],[0,0,1]]);c,s=cos(x),sin(x);X=A([[1,0,0],[0,c,-s],[0,s,c]]);c,s=cos(y),sin(y);Y=A([[c,0,s],[0,1,0],[-s,0,c]]);return Z@Y@X
def sphere(n=24):
    u=np.linspace(0,pi,n+1);V,F=lathe(np.c_[-np.cos(u),np.sin(u)+1e-5],n*2);return V,F
def n3(P,sc,seed): return perlin(P[:,0]+P[:,2]*.71+500,P[:,1]+P[:,2]*.63+300,sc,seed,per=1e5*sc)
def rock(r,seed=0,n=26,rough=.35,sq=(1,1,.8),cut=6):
    V,F=sphere(n);rg=np.random.RandomState(seed)
    for _ in range(cut): d=rg.normal(size=3);d/=np.linalg.norm(d);h=rg.uniform(.55,.85);q=V@d;V=V-np.maximum(0,q-h)[:,None]*d
    V=V*(1+rough*(.5*n3(V,.9,seed)+.3*n3(V,.4,seed+1)+.16*n3(V,.18,seed+2)))[:,None];return V*A(sq)*r,F
def grid(x0,x1,nx,y0,y1,ny,f):
    X,Y=np.meshgrid(np.linspace(x0,x1,nx),np.linspace(y0,y1,ny));Z=f(X,Y);i,j=np.meshgrid(np.arange(ny-1),np.arange(nx-1),indexing='ij');i=i.ravel();j=j.ravel();return np.stack([X,Y,Z],-1).reshape(-1,3),np.c_[i*nx+j,i*nx+j+1,(i+1)*nx+j+1,(i+1)*nx+j],X,Y,Z
def cards(P,D,U,L,W,fold=.25,bend=0):
    "leaf: diamond of 2 folded quads; D direction, U up, L length, W width"
    P,D,U=[np.asarray(q,float) for q in(P,D,U)];n=len(P);D=D/np.linalg.norm(D,axis=1)[:,None];Sd=np.cross(D,U);Sd/=np.linalg.norm(Sd,axis=1)[:,None]+1e-9;U=np.cross(Sd,D);L=np.broadcast_to(L,(n,))[:,None];W=np.broadcast_to(W,(n,))[:,None]
    a=P;b=P+D*L-U*bend*L;m=P+D*L*.45;l=m-Sd*W+U*W*fold;r=m+Sd*W+U*W*fold;V=np.stack([a,l,b,r],1).reshape(-1,3);k=np.arange(n)*4;return V,np.r_[np.c_[k,k+1,k+2],np.c_[k,k+2,k+3]]
def blades(P,H,W,lean,rg,seg=2):
    n=len(P);a=rg.uniform(0,2*pi,n);S_=np.c_[np.cos(a),np.sin(a),0*a];b=rg.uniform(0,2*pi,n);Ld=np.c_[np.cos(b),np.sin(b),0*b]*(lean*rg.uniform(.2,1,n)*H)[:,None];up=A([0,0,1.]);R=[]
    for t in(0,.5): c=P+up*(H*t)[:,None]+Ld*t*t;w=(W*(1-t*.55))[:,None]*S_;R+=[c-w,c+w]
    R.append(P+up*H[:,None]+Ld);V=np.stack(R,1).reshape(-1,3);k=np.arange(n)*5;return V,np.c_[k,k+1,k+3,k+2],np.c_[k+2,k+3,k+4]
# ---- materials
MAT={};MATO={};HZ=dict(c='#9fc4e8',y0=0,y1=2000,a=.9,z=0)
def mat(name,rough=.8,var=.25,ns=20,bump=.4,bs=6,trans=0,metal=0,emit=0,ecol=None,snow=0,sc='#eef4ff',coat=0,alpha=1,world=False,smooth=True,sss=0,detail=6,spec=.4,ior=1.45,glass=0,ov=(.35,.35),crack=None):
    m=bpy.data.materials.new(name);m.use_nodes=True;t=m.node_tree;N=t.nodes;K=t.links.new;p=N['Principled BSDF'];out=N['Material Output'];nn=lambda k,**q:[setattr(x:=N.new('ShaderNode'+k),a,b) for a,b in q.items()] and x or N.new('ShaderNode'+k) if q else N.new('ShaderNode'+k)
    def mk(k,**q):
        x=N.new('ShaderNode'+k)
        for a,b in q.items(): setattr(x,a,b)
        return x
    at=mk('Attribute',attribute_name='Col');tc=mk('TexCoord');vec=tc.outputs['Object'];dim='3D';w=None
    if world:   # coordinates wrapped round a cylinder so that the picture repeats every 1280 units
        sp=mk('SeparateXYZ');K(vec,sp.inputs[0]);q=mk('Math',operation='MULTIPLY');K(sp.outputs[0],q.inputs[0]);q.inputs[1].default_value=2*pi/PW;cb=mk('CombineXYZ')
        for i,o in enumerate(('COSINE','SINE')): g=mk('Math',operation=o);K(q.outputs[0],g.inputs[0]);h=mk('Math',operation='MULTIPLY');K(g.outputs[0],h.inputs[0]);h.inputs[1].default_value=PW/2/pi;K(h.outputs[0],cb.inputs[i])
        K(sp.outputs[2],cb.inputs[2]);vec=cb.outputs[0];dim='4D';w=sp.outputs[1]
    def noise(size,det=detail,ro=.55,dist=0):
        x=mk('TexNoise',noise_dimensions=dim);x.inputs['Scale'].default_value=1/size;x.inputs['Detail'].default_value=det;x.inputs['Roughness'].default_value=ro;x.inputs['Distortion'].default_value=dist;K(vec,x.inputs['Vector'])
        if w: 
            K(w,x.inputs['W'])
        return x.outputs[0]
    col=at.outputs['Color']
    if var:
        mr=mk('MapRange');K(noise(ns),mr.inputs[0]);mr.inputs[1].default_value=.3;mr.inputs[2].default_value=.7;mr.inputs[3].default_value=1-var;mr.inputs[4].default_value=1+var;mx=mk('VectorMath',operation='SCALE');K(col,mx.inputs[0]);K(mr.outputs[0],mx.inputs['Scale']);col=mx.outputs[0]
        oi=mk('ObjectInfo');hs=mk('HueSaturation');r=mk('MapRange');K(oi.outputs['Random'],r.inputs[0]);r.inputs[3].default_value=.485;r.inputs[4].default_value=.515;K(r.outputs[0],hs.inputs['Hue']);r=mk('MapRange');K(oi.outputs['Random'],r.inputs[0]);r.inputs[3].default_value=1.12;r.inputs[4].default_value=.88;K(r.outputs[0],hs.inputs['Value'])
        if not world: K(col,hs.inputs['Color']);col=hs.outputs[0]
    if snow:
        ge=mk('NewGeometry');sx=mk('SeparateXYZ');K(ge.outputs['Normal'],sx.inputs[0]);ad=mk('Math',operation='MULTIPLY_ADD');K(noise(bs*3),ad.inputs[0]);ad.inputs[1].default_value=.5;K(sx.outputs[2],ad.inputs[2]);mr=mk('MapRange');K(ad.outputs[0],mr.inputs[0]);mr.inputs[1].default_value=1.25-snow-.08;mr.inputs[2].default_value=1.25-snow+.12;mx=mk('Mix',data_type='RGBA');K(mr.outputs[0],mx.inputs['Factor']);K(col,mx.inputs[6]);mx.inputs[7].default_value=(*lin(sc),1);col=mx.outputs[2]
    K(col,p.inputs['Base Color']);I=p.inputs;I['Roughness'].default_value=rough;I['Metallic'].default_value=metal;I['Coat Weight'].default_value=coat;I['Coat Roughness'].default_value=.1;I['Specular IOR Level'].default_value=spec;I['Subsurface Weight'].default_value=sss;I['Subsurface Radius'].default_value=(4,3,2.5);I['Subsurface Scale'].default_value=1;I['Transmission Weight'].default_value=glass;I['IOR'].default_value=ior;I['Alpha'].default_value=alpha
    if bump: b=mk('Bump');b.inputs['Strength'].default_value=bump;b.inputs['Distance'].default_value=bs*.35;K(noise(bs,8,.62),b.inputs['Height']);K(b.outputs[0],I['Normal'])
    if emit:
        K(col if ecol is None else col,I['Emission Color']);I['Emission Strength'].default_value=emit
        if ecol: I['Emission Color'].default_value=(*lin(ecol),1);[t.links.remove(l) for l in list(t.links) if l.to_socket==I['Emission Color']]
    if crack:   # glowing cracks: colour, cell size, width, strength
        vo=mk('TexVoronoi',feature='DISTANCE_TO_EDGE',voronoi_dimensions=dim);vo.inputs['Scale'].default_value=1/crack[1]
        dn=mk('VectorMath',operation='SCALE');nz=mk('TexNoise',noise_dimensions=dim);nz.inputs['Scale'].default_value=2.2/crack[1];K(vec,nz.inputs['Vector']);w and K(w,nz.inputs['W']);K(nz.outputs[1],dn.inputs[0]);dn.inputs['Scale'].default_value=crack[1]*.7;va=mk('VectorMath',operation='ADD');K(vec,va.inputs[0]);K(dn.outputs[0],va.inputs[1]);K(va.outputs[0],vo.inputs['Vector']);w and K(w,vo.inputs['W'])
        mr=mk('MapRange');K(vo.outputs[0],mr.inputs[0]);mr.inputs[1].default_value=0;mr.inputs[2].default_value=crack[2];mr.inputs[3].default_value=1;mr.inputs[4].default_value=0;g=mk('Math',operation='MULTIPLY');K(mr.outputs[0],g.inputs[0]);mk2=mk('MapRange');K(noise(crack[1]*2.5,2),mk2.inputs[0]);mk2.inputs[1].default_value=.45;mk2.inputs[2].default_value=.62;K(mk2.outputs[0],g.inputs[1]);h=mk('Math',operation='MULTIPLY');K(g.outputs[0],h.inputs[0]);h.inputs[1].default_value=crack[3];K(h.outputs[0],I['Emission Strength']);I['Emission Color'].default_value=(*lin(crack[0]),1)
    sh=p.outputs[0]
    if trans: tr=mk('BsdfTranslucent');K(col,tr.inputs[0]);mi=mk('MixShader');mi.inputs[0].default_value=trans;K(sh,mi.inputs[1]);K(tr.outputs[0],mi.inputs[2]);sh=mi.outputs[0]
    # distance haze, only for what the camera sees directly
    ge=mk('NewGeometry');sp=mk('SeparateXYZ');K(ge.outputs['Position'],sp.inputs[0]);mr=mk('MapRange');K(sp.outputs[1],mr.inputs[0]);mr.inputs[1].default_value=HZ['y0'];mr.inputs[2].default_value=HZ['y1'];mr.inputs[3].default_value=HZ.get('min',0);mr.inputs[4].default_value=HZ['a'];f=mr.outputs[0]
    if HZ['z']: m2=mk('MapRange');K(sp.outputs[2],m2.inputs[0]);m2.inputs[1].default_value=0;m2.inputs[2].default_value=HZ['z'];m2.inputs[3].default_value=HZ.get('za',.35);m2.inputs[4].default_value=0;ad=mk('Math',operation='ADD');K(f,ad.inputs[0]);K(m2.outputs[0],ad.inputs[1]);ad.use_clamp=True;f=ad.outputs[0]
    lp=mk('LightPath');mu=mk('Math',operation='MULTIPLY');K(f,mu.inputs[0]);K(lp.outputs['Is Camera Ray'],mu.inputs[1]);em=mk('Emission');em.inputs[0].default_value=(*lin(HZ['c']),1);mi=mk('MixShader');K(mu.outputs[0],mi.inputs[0]);K(sh,mi.inputs[1]);K(em.outputs[0],mi.inputs[2]);K(mi.outputs[0],out.inputs[0])
    MAT[name]=m;MATO[name]=dict(smooth=smooth);return name
def reset(haze='#9fc4e8',y0=0,y1=2000,a=.9,z=0,**k): bpy.ops.wm.read_factory_settings(use_empty=True);MAT.clear();MATO.clear();HZ.clear();HZ.update(c=haze,y0=y0,y1=y1,a=a,z=z,**k)
def lights(sun='#fff0d8',e=4,az=50,el=38,amb='#a8c8f0',ae=.8,soft=2.5,low=None):
    "az: 0 behind the camera, 90 from the right, 180 from behind the scene"
    l=bpy.data.lights.new('s','SUN');l.energy=e;l.color=lin(sun);l.angle=math.radians(soft);o=bpy.data.objects.new('s',l);a=math.radians(az);h=math.radians(el);d=A([sin(a)*cos(h),-cos(a)*cos(h),sin(h)]);import mathutils;o.rotation_euler=mathutils.Vector(d).to_track_quat('Z','Y').to_euler();bpy.context.collection.objects.link(o)
    w=bpy.data.worlds.new('w');bpy.context.scene.world=w;w.use_nodes=True;t=w.node_tree;b=t.nodes['Background'];b.inputs[1].default_value=ae;tc=t.nodes.new('ShaderNodeTexCoord');sp=t.nodes.new('ShaderNodeSeparateXYZ');r=t.nodes.new('ShaderNodeValToRGB');t.links.new(tc.outputs['Generated'],sp.inputs[0]);m=t.nodes.new('ShaderNodeMapRange');m.inputs[1].default_value=-1;t.links.new(sp.outputs[2],m.inputs[0]);t.links.new(m.outputs[0],r.inputs[0]);e_=r.color_ramp.elements;e_[0].color=(*lin(low or amb),1);e_[0].position=.42;e_[1].color=(*lin(amb),1);e_[1].position=.6;t.links.new(r.outputs[0],b.inputs[0])
def point(x,y,z,col,e,r=6):
    for o in(-PW,0,PW):
        if -250<x+o<PW+250: l=bpy.data.lights.new('p','POINT');l.energy=e;l.color=lin(col);l.shadow_soft_size=r;q=bpy.data.objects.new('p',l);q.location=(x+o,y,z);bpy.context.collection.objects.link(q)
MG=40
def shoot(path,scale=1.0,sm=32,sat=1.12,look='AgX - Medium High Contrast',exp=0,blur=0,post=None,w=PW,h=720,zc=104,el=EL,mg=MG,pxu=None,gam=1):
    import mathutils;from PIL import Image,ImageFilter
    s=bpy.context.scene;cam=bpy.data.cameras.new('c');cam.type='ORTHO';cam.ortho_scale=max(w+2*mg,h);cam.clip_end=20000;o=bpy.data.objects.new('c',cam);D=6000;o.location=(w/2,-D*cos(el),zc/cos(el)*1+D*sin(el));o.rotation_euler=(pi/2-el,0,0);bpy.context.collection.objects.link(o);s.camera=o;pu=(pxu or PXU)*scale
    s.render.engine='CYCLES';s.cycles.samples=sm;s.cycles.use_denoising=True;s.cycles.max_bounces=5;s.cycles.transparent_max_bounces=12;s.cycles.caustics_reflective=False;s.cycles.caustics_refractive=False;s.render.film_transparent=True;s.render.resolution_x=round((w+2*mg)*pu);s.render.resolution_y=round(h*pu);s.render.resolution_percentage=100;s.view_settings.look=look;s.view_settings.exposure=exp;s.view_settings.gamma=gam;s.render.threads_mode='FIXED';s.render.threads=int(os.environ.get('TH','4'));s.render.filepath=path+'.raw.png';s.render.image_settings.color_mode='RGBA';s.render.use_persistent_data=False
    bpy.ops.render.render(write_still=True);a=np.asarray(Image.open(path+'.raw.png').convert('RGBA')).astype(np.float32);m=round(mg*pu);W=round(w*pu);os.remove(path+'.raw.png')
    a[...,:3]*=a[...,3:]/255
    a=np.pad(a,((0,0),(0,4),(0,0)),mode='edge')
    if m: # blend the two overlapping edges so that the picture repeats without a seam
        t=np.linspace(0,1,2*m)[None,:,None];L=a[:,:2*m];R=a[:,W:W+2*m];mix=R*(1-t)+L*t;c=a[:,m:m+W].copy();c[:,:m]=mix[:,m:];c[:,W-m:]=mix[:,:m];a=c
    if blur:
        from scipy.ndimage import gaussian_filter1d as gf;a=gf(gf(a,blur*pu,axis=0,mode='nearest'),blur*pu,axis=1,mode='wrap')
    rgb=a[...,:3]/np.maximum(a[...,3:],1)*255;g=rgb@A([.3,.59,.11],np.float32);rgb=np.clip(g[...,None]+(rgb-g[...,None])*sat,0,255);a=np.dstack([rgb,a[...,3]])
    if post: a=post(a)
    Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save(path);print('DONE',path)
