# Sculpting with distance fields: a creature is a list of soft shapes, each tied to a bone. Faces +X, up +Z, units = game units.
import numpy as np, math
from skimage.measure import marching_cubes
def lin3(h): return np.array([ (c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4) for c in (int(h[i:i+2],16)/255 for i in(1,3,5))])
def rot(ax,deg):
    a=np.array(ax,float);a/=np.linalg.norm(a);t=math.radians(deg);K=np.array([[0,-a[2],a[1]],[a[2],0,-a[0]],[-a[1],a[0],0]]);return np.eye(3)+math.sin(t)*K+(1-math.cos(t))*K@K
RX=lambda d:rot((1,0,0),d)
RY=lambda d:rot((0,-1,0),d)      # positive lifts the nose (+X towards +Z)
RZ=lambda d:rot((0,0,1),d)
_L=np.random.RandomState(7).rand(32,32,32)
def vnoise(p):
    i=np.floor(p).astype(int);f=p-i;f=f*f*(3-2*f);r=0
    for a in(0,1):
        for b in(0,1):
            for c in(0,1): r=r+_L[(i[...,0]+a)&31,(i[...,1]+b)&31,(i[...,2]+c)&31]*(f[...,0] if a else 1-f[...,0])*(f[...,1] if b else 1-f[...,1])*(f[...,2] if c else 1-f[...,2])
    return r*2-1
def fbm(p,o=4): return sum(vnoise(p*2**i+i*7.3)/2**i for i in range(o))
_V=np.random.RandomState(3).rand(16,16,16,3)
def worley(p):
    i=np.floor(p).astype(int);a=np.full(p.shape[:-1],9.);b=a.copy()
    for x in(-1,0,1):
        for y in(-1,0,1):
            for z in(-1,0,1):
                c=i+np.array([x,y,z]);d=np.linalg.norm(c+_V[c[...,0]&15,c[...,1]&15,c[...,2]&15]-p,axis=-1);b=np.where(d<a,a,np.minimum(b,d));a=np.minimum(a,d)
    return a,b
# --- primitives: each returns a dict with a distance function
def _p(f,ctr,rad,**k): return dict(f=f,ctr=np.array(ctr,float),rad=rad,**k)
def E(c,r,col,b='root',R=None,**k):
    c=np.array(c,float);r=np.array([r]*3 if np.isscalar(r) else r,float)
    def f(p):
        q=p-c
        if R is not None: q=q@R
        a=np.linalg.norm(q/r,axis=-1);g=np.linalg.norm(q/(r*r),axis=-1);return a*(a-1)/np.maximum(g,1e-6)
    return _p(f,c,r.max(),col=col,b=b,**k)
def C(a,z,ra,rb,col,b='root',**k):
    a=np.array(a,float);z=np.array(z,float);v=z-a;L=v@v
    def f(p):
        t=np.clip((p-a)@v/L,0,1);return np.linalg.norm(p-a-t[...,None]*v,axis=-1)-(ra+(rb-ra)*t)
    return _p(f,(a+z)/2,math.sqrt(L)/2+max(ra,rb),col=col,b=b,**k)
def P(pts,rs,col,b='root',**k): 
    "chain of cones; b may be a list, one bone per segment"
    return [C(pts[i],pts[i+1],rs[i],rs[i+1],col,b[min(i,len(b)-1)] if isinstance(b,(list,tuple)) else b,**k) for i in range(len(pts)-1)]
def B(c,h,rd,col,b='root',R=None,**k):
    c=np.array(c,float);h=np.array(h,float)-rd
    def f(p):
        q=p-c
        if R is not None: q=q@R
        q=np.abs(q)-h;return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-rd
    return _p(f,c,np.linalg.norm(h)+rd,col=col,b=b,**k)
def T(c,Rr,r,col,b='root',R=None,sq=1,**k):
    "ring in the XY plane before rotation"
    c=np.array(c,float)
    def f(p):
        q=p-c
        if R is not None: q=q@R
        return np.hypot(np.hypot(q[...,0],q[...,1]*sq)-Rr,q[...,2])-r
    return _p(f,c,Rr+r+Rr*(1/min(sq,1)-1),col=col,b=b,**k)
def swap(b): return b[:-2]+('_r' if b.endswith('_l') else '_l') if b[-2:] in('_l','_r') else b
def mir(L):
    "adds the mirrored half (y -> -y)"
    L=flat(L);o=[]
    for q in L:
        o.append(q);n=dict(q);g=q['f'];n['f']=(lambda g:lambda p:g(p*np.array([1,-1,1])))(g);n['ctr']=q['ctr']*np.array([1,-1,1]);n['b']=swap(q['b']);o.append(n)
    return o
def flat(L):
    o=[]
    for q in L: o+=flat(q) if isinstance(q,(list,tuple)) else [q]
    return o
def build(L,res=1.2,k=3,disp=None,ws=3.0,island=0.0):
    "-> verts, faces, colours, bone names, weights.   op: add (default), sub, paint;  disp(p)->offset"
    L=flat(L);A=[q for q in L if q.get('op','add')=='add'];pad=4+res*2
    lo=np.min([q['ctr']-q['rad'] for q in A],0)-pad;hi=np.max([q['ctr']+q['rad'] for q in A],0)+pad;n=np.ceil((hi-lo)/res).astype(int)+1
    ax=[lo[i]+np.arange(n[i])*res for i in range(3)];big=np.full(n,1e3,np.float32)
    def field(p,q,cur,kk):
        d=q['f'](p);o=q.get('op','add')
        if o=='add': h=np.maximum(kk-np.abs(cur-d),0)/max(kk,1e-6);return np.minimum(cur,d)-h*h*kk*.25
        if o=='sub': d=-d;h=np.maximum(kk-np.abs(cur-d),0)/max(kk,1e-6);return np.maximum(cur,d)+h*h*kk*.25
        return cur
    for q in L:
        kk=q.get('k',k)
        a=np.maximum(np.floor((q['ctr']-q['rad']-kk*1.5-3*res-lo)/res).astype(int),0);z=np.minimum(np.ceil((q['ctr']+q['rad']+kk*1.5+3*res-lo)/res).astype(int)+1,n)
        if q.get('op')=='paint' or (z<=a).any(): continue
        s=tuple(slice(a[i],z[i]) for i in range(3));g=np.stack(np.meshgrid(*[ax[i][s[i]] for i in range(3)],indexing='ij'),-1)
        big[s]=field(g,q,big[s],kk)
    if disp is not None:
        m=np.abs(big)<8+res*2;I=np.argwhere(m);big[m]+=disp(lo+I*res)
    v,f,_,_=marching_cubes(big,0,spacing=(res,)*3);v=v+lo;f=f[:,::-1]
    from scipy.sparse import coo_matrix;from scipy.sparse.csgraph import connected_components
    _,lb=connected_components(coo_matrix((np.ones(len(f)),(f[:,0],f[:,1])),shape=(len(v),)*2),directed=False);ct=np.bincount(lb);ok=ct[lb]>max(30,ct.max()*island);ix=np.cumsum(ok)-1;f=ix[f[ok[f].all(1)]];v=v[ok]
    w=np.zeros((len(v),3));tw=np.zeros(len(v));bn=sorted({q['b'] for q in A});bd=np.full((len(v),len(bn)),1e3)
    for q in A:
        d=q['f'](v);e=np.exp(-np.maximum(d,0)/q.get('cs',.5))+1e-9;w+=e[:,None]*lin3(q['col']);tw+=e;i=bn.index(q['b']);bd[:,i]=np.minimum(bd[:,i],d)
    c=w/tw[:,None]
    for q in L:
        if q.get('op') in('paint','sub') and q.get('col'):
            d=q['f'](v);s=q.get('soft',1.0);t=np.clip(.5-(d-(s*.8 if q['op']=='sub' else 0))/s,0,1);t=t*t*(3-2*t)*q.get('a',1);c=c*(1-t[:,None])+t[:,None]*lin3(q['col'])
    W=np.exp(-(bd-bd.min(1,keepdims=True))/ws);W[W<.02]=0;W/=W.sum(1,keepdims=True)
    return v,f,c,bn,W
class Rig:
    def __init__(s,bones): s.b={k:(p,np.array(c,float)) for k,(p,c) in bones.items()}
    def mats(s,pose):
        "pose: bone -> (R, move, scale) ; returns 3x4 matrices from rest to posed"
        o={}
        def g(n):
            if n in o: return o[n]
            p,c=s.b[n];q=pose.get(n);q=q if isinstance(q,tuple) else (q,);R=q[0] if q and q[0] is not None else np.eye(3);t=np.array(q[1],float) if len(q)>1 and q[1] is not None else 0
            if len(q)>2: R=R@np.diag([q[2]]*3 if np.isscalar(q[2]) else q[2])
            M=(R,c+t-R@c)
            if p: A=g(p);M=(A[0]@M[0],A[0]@M[1]+A[1])
            o[n]=M;return M
        for n in s.b: g(n)
        return o
    def skin(s,v,bn,W,M):
        o=np.zeros_like(v)
        for i,b in enumerate(bn):
            m=W[:,i]>0
            if m.any(): R,t=M[b];o[m]+=W[m,i][:,None]*(v[m]@R.T+t)
        return o
