"""Skies: volumetric clouds marched in numpy, stars, moon, planets. python sky.py names out"""
import sys,os,numpy as np
from scipy.ndimage import zoom,gaussian_filter,map_coordinates
from PIL import Image
W,H=1920,1080
def lin(h): return np.array([int(h[i:i+2],16)/255 for i in(1,3,5)])**2.2
def field(sh,lo,hi,rg,p=1.8):
    "isotropic random field with wavelengths from lo to hi (cells); repeats in every axis"
    F=np.fft.rfftn(rg.standard_normal(sh).astype(np.float32));k=np.sqrt(sum(np.square(f) for f in np.meshgrid(np.fft.fftfreq(sh[0]),np.fft.fftfreq(sh[1]),np.fft.rfftfreq(sh[2]),indexing='ij',sparse=True)));m=np.where((k>1/hi)&(k<1/lo),np.maximum(k,1e-6)**-p,0);a=np.fft.irfftn(F*m,sh).astype(np.float32);return a/a.std()
def clouds(seed,X=720,Z=360,Y=120,n=9,size=1.,top=.86,low=.2,dens=.22,sun=(-.5,.6),wisp=1.,flat=.35,big=1.,spread=1.):
    "piles of puffs, eroded by noise. returns light, alpha, distance at Z x X"
    rg=np.random.default_rng(seed);sh=(Y,Z,X);N1=field(sh,9,46,rg,1.6);N2=np.abs(field(sh,2.6,14,rg,1.5));rho=np.zeros(sh,np.float32);far=np.zeros((Z,X),np.float32);A=np.zeros((Z,X),np.float32);I=np.zeros((Z,X),np.float32);tr=np.ones((Z,X),np.float32)
    q=np.sort(((np.arange(n)+.5)/n)**.8)                       # 0 near and high ... 1 far and low
    for c in range(n):
        t=q[c];k=(1-.72*t)*size*rg.uniform(.75,1.25)*big;cx=((c*.382*1.62+rg.uniform(-.1,.1))%1)*X;cz=(low+(top-low)*(1-t)**1.05)*Z-28*k;w=105*k*rg.uniform(.8,1.5);d=np.full(sh,9.,np.float32) if 0 else None
        x0=int(cx-w*1.5);x1=int(cx+w*1.5);z0=max(0,int(cz-26*k));z1=min(Z,int(cz+105*k));xs=np.arange(x0,x1);zs=np.arange(z0,z1)
        if len(zs)<4: continue
        Yc=Y/2;f=np.full((Y,len(zs),len(xs)),-9.,np.float32);yy=np.arange(Y,dtype=np.float32)[:,None,None];zz=zs[None,:,None].astype(np.float32);xx=xs[None,None,:].astype(np.float32)
        for b in range(int(20)):
            u=float(np.clip(rg.normal(0,.46),-1,1));r=k*rg.uniform(15,34)*(1-.62*abs(u)**1.5);bx=cx+u*w;bz=cz+r*.35+rg.uniform(0,1)**1.5*46*k*(1-abs(u)**1.3);by=Yc+rg.uniform(-1,1)*24*min(1,k);f=np.maximum(f,1-np.sqrt((xx-bx)**2+((zz-bz)*1.12)**2+(yy-by)**2)/r)
        ix=xs%X;er=N1[:,z0:z1][:,:,ix]*.13-N2[:,z0:z1][:,:,ix]*.17*wisp+.10;g=f*1.0+er-np.clip((cz-zz)/(9*k),0,3)*flat*1.6;r=np.clip(g/.30,0,1);r=r*r*(3-2*r)*dens/max(.45,k)**.5
        # sunlight through the cloud
        T=np.zeros((Y,len(xs)),np.float32);L=np.empty_like(r);sx=sun[0]/sun[1]
        for m in range(len(zs)-1,-1,-1):
            i=int(np.floor(-sx));fr=-sx-i;T=np.roll(T,-i,1)*(1-fr)+np.roll(T,-i-1,1)*fr;T=.62*T+.38*np.roll(T,1,0);T=T+r[:,m];L[:,m]=T
        lt=.72*np.exp(-L*.62)+.28*np.exp(-L*.09);lt*=(1-.35*np.exp(-r/dens*3.)) 
        for y in range(Y):
            a=1-np.exp(-r[y]*1.5);sl=np.s_[z0:z1];wv=tr[sl][:,ix]*a;I[z0:z1,ix]+=wv*lt[y];A[z0:z1,ix]+=wv;far[z0:z1,ix]+=wv*t;tr[z0:z1,ix]*=1-a
    M=np.maximum(A,1e-3);return [v[::-1] for v in(I/M,A,far/M)]
def up(a,w,h): return zoom(a,(h/a.shape[0],w/a.shape[1]),order=3 if a.ndim==2 else 1)
def tone(c): c=np.clip(c,0,None);c=c*(1+c/6)/(1+c*.62);return np.clip(c,0,1)**(1/2.2)
def sky(zen,mid,hor,sun=None,suncol='#fff0c8',glow=1,cl=None,ccol='#ffffff',cdark='#8fa8c8',chaze=None,stars=0,moon=None,extra=None,seed=1,hy=.68,ck=1.25,name=''):
    y=np.linspace(0,1,H)[:,None];x=np.linspace(0,1,W)[None];t=np.clip(y/hy,0,1);a,b,c=map(lin,(zen,mid,hor));t=t[...,None];s=np.where(t<.55,a+(b-a)*(t/.55)**1.1,b+(c-b)*((t-.55)/.45)**1.3);s=np.broadcast_to(s,(H,W,3)).copy()
    rg=np.random.default_rng(seed)
    if stars:
        n=int(1500*stars);m=np.zeros((H,W));m[rg.integers(0,int(H*.8),n),rg.integers(0,W,n)]=rg.pareto(1.6,n).clip(0,14)+.4;big=gaussian_filter(m,.75)*3.2+gaussian_filter(np.where(m>7,m,0),3)*2.5;big=big*np.clip(1.15-y/(hy*.95),0,1);s+=big[...,None]*np.array([.85,.92,1.])*.32
    if extra: s=extra(s,x,y,rg)
    if sun:
        r=np.hypot((x-sun[0])*W/H,y-sun[1]);sc=lin(suncol);s+=((np.exp(-r*9)*.9+np.exp(-r*3.2)*.42)*glow)[...,None]*sc;s+=((1-np.clip((r-.028)/.006,0,1))*4*min(1,glow))[...,None]*sc
    if moon:
        mx,my,mr=moon[:3];mc=lin(moon[3]);u=(x-mx)*W/H/mr;v=(y-my)/mr;r=np.hypot(u,v);z=np.sqrt(np.clip(1-r*r,0,1));crat=np.zeros((H,W))
        for i in range(60): cu,cv=rg.uniform(-.9,.9,2);cr=rg.pareto(2)*.05+.03;q=np.hypot(u-cu,v-cv)/min(cr,.24);crat+=np.where(q<1,-.10,0)+np.exp(-((q-1)/.14)**2)*.12
        mar=zoom(rg.random((9,16)),(H/9,W/16),order=3);disc=np.clip((1-r)/.012,0,1);lum=(.75+crat-.42*np.clip(mar-.5,0,1)*1.3)*(.45+.65*np.clip(z*.75-u*.35-v*.35,0,1.2));s=s*(1-disc[...,None])+disc[...,None]*(lum[...,None]*mc*1.5);s+=(np.exp(-np.clip(r-1,0,None)*1.5)*.22*(1-disc))[...,None]*mc
    if cl and ck>1:   # thin high cloud
        q=field((8,H//4,W//4),6,240,rg,1.9)[0];g=np.meshgrid(np.arange(H),np.arange(W),indexing='ij');q=map_coordinates(q,[(g[0]*1.25-g[1]*.22)/4%(H//4-1),(g[1]*.22+g[0]*.1)/4],order=1);v=(np.clip(q*.5+.05,0,1)**1.5*.42*np.clip(1-y/hy,0,1)**.6)[...,None];s=s*(1-v)+lin(ccol)*1.1*v
    if cl:
        k=dict(cl);op=k.pop('op',1);I,D,A=clouds(seed,**k);I,D,A=[up(q,W,H) for q in(I,D,A)];lit=np.clip(I*1.5,0,1.15)[...,None];cc=lin(cdark)*(1-lit)+lin(ccol)*ck*lit
        if sun: r=np.hypot((x-sun[0])*W/H,y-sun[1]);cc=cc+(np.exp(-r*3.5)*(1-D*.55)*.9*glow)[...,None]*lin(suncol)
        hz=np.clip(A*1.0,0,1)[...,None]*.62;cc=cc*(1-hz)+(lin(chaze) if chaze else s)*hz;D=(np.clip(D*1.04,0,1)*op)[...,None];s=s*(1-D)+cc*D
    s=tone(s)+rg.normal(0,.0035,(H,W,1));return Image.fromarray((np.clip(s,0,1)*255).astype(np.uint8))
def nebula(cols,k=1):
    def f(s,x,y,rg):
        for i,c in enumerate(cols):
            n=sum(zoom(rg.random((3*2**o,5*2**o)),(H/(3*2**o),W/(5*2**o)),order=3)*.5**o for o in range(1,7));m=np.clip((n-n.mean())/n.std()*.5,0,3)**1.7;s=s+m[...,None]*lin(c)*k
        return s
    return f
def planet(cx,cy,r,cols,seed,ring=None,bands=1,lx=(-.6,-.45,.66)):
    def f(s,x,y,rg):
        q=np.random.default_rng(seed);u=(x-cx)*W/H/r;v=(y-cy)/r;ct,st=.94,.34;U=u*ct+v*st;V=-u*st+v*ct;rr=np.hypot(U,V);z=np.sqrt(np.clip(1-rr*rr,0,1));lon=np.arctan2(U,z+1e-6);lat_=np.arcsin(np.clip(V,-1,1))
        n=sum(map_coordinates(q.random((40,64)),[(lat_*(5 if bands else 4)*2**o+17)%39,((lon*(1.1 if bands else 4))*2**o+31)%63],order=1)*.55**o for o in range(5));n=(n-n.mean())/n.std();t=.5+.5*np.sin(V*(9 if bands else .1)+n*(.75 if bands else 1.5));c=lin(cols[0])*(1-t[...,None])+lin(cols[1])*t[...,None];t2=np.clip(n*.4,0,1)[...,None];c=c*(1-t2)+lin(cols[2])*t2
        L=np.clip(u*lx[0]+v*lx[1]+np.sqrt(np.clip(1-u*u-v*v,0,1))*lx[2],0,1);rim=np.exp(-((1-rr)/.10))*L;d=np.clip((1-rr)/.008,0,1)[...,None];c=c*(L[...,None]*1.7+.015)+rim[...,None]*lin(cols[2])*.6
        def rings(s,front):
            R=np.hypot(U,V/.24);b=np.clip((R-1.35)/.02,0,1)*np.clip((2.25-R)/.03,0,1);al=b*(.5+.35*np.sin(R*34)*np.sin(R*13+1))*np.where(np.abs(R-1.86)<.035,.12,1);al=al*((V>0) if front else (V<=0));sh=np.where((rr<1.0)|((U>0)&(V<0)&(np.abs(V*1.0)<.9)&(rr<1.6)),.35,1.)
            return s*(1-al[...,None])+al[...,None]*lin(ring)*sh[...,None]*1.2
        if ring: s=rings(s,0)
        s=s*(1-d)+c*d
        return rings(s,1) if ring else s
    return f
def both(*F):
    def f(s,x,y,rg):
        for g in F: s=g(s,x,y,rg)
        return s
    return f
def rays(col,cx=.62,n=26,k=.5):
    "light shafts under water"
    def f(s,x,y,rg):
        a=np.arctan2((x-cx)*W/H,y+.55);t=np.linspace(-1.6,1.6,900);v=np.interp(t,np.linspace(-1.6,1.6,n*4),gaussian_filter(rg.random(n*4),.8));v=(v-v.min())/(v.max()-v.min());b=np.interp(a,t,v**2.2);s=s+(b*np.exp(-y*2.1)*k*np.exp(-((x-cx)/.42)**2))[...,None]*lin(col)
        ca=0
        for i in range(3): p=[zoom(rg.random((5,14)),(H/5,W/14),order=3) for _ in(0,1)];ca=ca+np.abs(np.sin(p[0]*17+x*40)*np.sin(p[1]*15+y*60))
        return s+(np.clip(1-ca/1.1,0,1)**3*np.exp(-y*13))[...,None]*lin(col)*.8
    return f
SUN=(.70,.17)
SK=dict(
 forest=dict(zen='#2a6cc4',mid='#6aa8e4',hor='#cfe4f2',sun=SUN,cl=dict(n=10),seed=3),
 desert=dict(zen='#4a78b0',mid='#e0b078',hor='#f8dca8',sun=(.7,.2),suncol='#ffdc98',cl=dict(n=8,size=.8),ccol='#fff2dc',cdark='#b88c78',seed=5),
 swamp=dict(zen='#28443c',mid='#5c7c62',hor='#b4c088',sun=(.7,.22),suncol='#e0e098',glow=.55,cl=dict(n=13,size=1.15,wisp=1.2),ccol='#c4cca0',cdark='#4c6050',seed=7),
 ice=dict(zen='#1e5cae',mid='#74b0e8',hor='#e4f0fa',sun=SUN,cl=dict(n=10),cdark='#90aed4',seed=9),
 city=dict(zen='#141634',mid='#3c3666',hor='#a8707c',moon=(.70,.2,.06,'#ffe8c4'),stars=.8,cl=dict(n=9),ccol='#a890b8',cdark='#2c2850',chaze='#7c5878',seed=11,ck=.9),
 grave=dict(zen='#080e26',mid='#1c2c58',hor='#5c7498',moon=(.68,.2,.075,'#eef2ff'),stars=1.1,cl=dict(n=9,size=1.05),ccol='#8ca0c8',cdark='#141e3c',chaze='#40547c',seed=13,ck=.9),
 volcano=dict(zen='#12080c',mid='#4a1614',hor='#e0602c',cl=dict(n=18,size=1.45,top=.98,wisp=1.1),ccol='#7c3426',cdark='#1c0e12',chaze='#983820',seed=15,ck=.75),
 sky=dict(zen='#1c5cc0',mid='#62a4ec',hor='#dceefa',sun=SUN,cl=dict(n=13,size=1.05),seed=17),
 fortress=dict(zen='#1a1440',mid='#584080',hor='#d88ca0',moon=(.71,.18,.055,'#f4e8ff'),stars=.7,cl=dict(n=9),ccol='#c8a0c8',cdark='#38285c',chaze='#94688c',seed=19,ck=.95),
 jungle=dict(zen='#2c7ca0',mid='#84bcb0',hor='#e4ecc0',sun=(.7,.2),suncol='#fff0b8',cl=dict(n=10),cdark='#88a8a4',seed=21),
 sea=dict(zen='#58b8dc',mid='#1c78b0',hor='#0c4878',extra=rays('#c0f0ff'),seed=23),
 pirate=dict(zen='#3a4a90',mid='#c47c94',hor='#ffc890',sun=(.68,.4),suncol='#ffd090',glow=1.1,cl=dict(n=11,top=.95),ccol='#ffdcc0',cdark='#8c5c84',seed=25),
 candy=dict(zen='#7c94e0',mid='#eca8d4',hor='#ffe4e4',sun=(.7,.2),cl=dict(n=10),ccol='#fff4f8',cdark='#d898c4',seed=27),
 space=dict(zen='#04040e',mid='#0a0a20',hor='#181838',stars=2.2,extra=both(nebula(['#3a1c70','#143c78','#701c50'],.32),planet(.30,.26,.165,('#a0502c','#d8a070','#f0d0a8'),3,ring='#d8c0a0'),planet(.76,.2,.07,('#1c4c98','#2c78b8','#d0e4f0'),5,bands=0),planet(.9,.44,.025,('#605c58','#8c8880','#b0aca4'),8,bands=0)),seed=29))
if __name__=='__main__':
    os.makedirs(sys.argv[2],exist_ok=True)
    for n in (SK if sys.argv[1]=='all' else sys.argv[1].split(',')): sky(**SK[n]).save(f'{sys.argv[2]}/sky_{n}.png');print(n)
