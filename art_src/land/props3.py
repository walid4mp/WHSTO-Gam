from veg import *
def stdmats(**k):
    leafmats();mat('stone',rough=.9,var=.35,ns=26,bump=.8,bs=5);mat('wood',rough=.85,var=.4,ns=8,bump=.7,bs=3);mat('dark',rough=.6,var=.2,ns=10,bump=.3,bs=3);mat('metal',rough=.4,metal=1,var=.3,ns=9,bump=.3,bs=2)
def G1(*a): return Geo().add(*a)
def crystal(h,seed,m='cry',col='#a070ff',n=6):
    rg=np.random.RandomState(seed);g=Geo()
    for i in range(n):
        o=i-(n-1)/2;H=h*(1-abs(o)*.2)*rg.uniform(.7,1.05);w=h*rg.uniform(.06,.1);V,F=lathe([(-8,w*.8),(H*.78,w),(H,.01)],6);g.add(V@rot(rg.uniform(0,3),rg.uniform(-.3,.3),o*.24+rg.uniform(-.1,.1)).T+A([o*h*.12,rg.uniform(-.1,.1)*h,0]),F,col,m)
    return g
def shroom(h,seed,col='#40c8b8',m='glow'):
    rg=np.random.RandomState(seed);g=Geo();x=rg.uniform(-.12,.12)*h;V,F=tube(curve([(0,0,-3),(x*.3,0,h*.45),(x,0,h*.86)],9),np.linspace(h*.07,h*.042,9),10);g.add(V,F,'#d8ccb8','sk');r=h*rg.uniform(.28,.4);V,F=lathe([(h*.80,.01),(h*.82,r*.6),(h*.78,r*.97),(h*.80,r*1.02),(h*.90,r*.86),(h*1.0,r*.5),(h*1.04,.01)],28);g.add(V+A([x,0,0]),F,col,m);return g
def wins(w,h,nx,nz,lit,rg):
    "window rectangles on the front (-y) face"
def building(w,h,d,seed,col='#4a4654',lit=.3,ruin=.5,fl=24,bay=22,winc='#ffc070'):
    rg=np.random.RandomState(seed);g=Geo();nx=max(2,int(w/bay));nz=max(2,int(h/fl));top=(nz-rg.randint(0,max(2,int(nz*ruin)),nx)*(rg.rand(nx)<.8*ruin+.1)) if ruin else np.full(nx,nz);c=A(lin(col))
    for i in range(nx):
        x=-w/2+(i+.5)*w/nx;ww=w/nx;H=top[i]*fl
        g.add(*box((x,d*.55,H/2),(ww,d*.9,H)),c*.75,'conc');g.add(*box((x-ww/2,0,H/2),(ww*.26,d*.28,H+rg.uniform(-6,3)*ruin)),c*rg.uniform(.85,1.1),'conc')
        for k in range(int(top[i])):
            z=k*fl;g.add(*box((x,.02*d,z+fl*.12),(ww*1.02,d*.22,fl*.3)),c*rg.uniform(.85,1.12),'conc');on=rg.rand()<lit;g.add(*box((x,d*.1-1,z+fl*.62),(ww*.76,1.2,fl*.72)),winc if on else '#12141e','win' if on else 'glass')
            if rg.rand()<.8: g.add(*box((x,d*.1-2.2,z+fl*.62),(1.1,1.4,fl*.72)),c*.4,'conc')
        if ruin and rg.rand()<.5:
            for q in range(3): a=rg.uniform(-.6,.6);p=A([x+rg.uniform(-.4,.4)*ww,d*.2,H]);V,F=tube([p,p+A([sin(a)*9,0,9.]),p+A([sin(a)*22,rg.uniform(-6,6),rg.uniform(12,24)])],.55,4);g.add(V,F,'#5a3a2a','dark')
    g.add(*box((w/2,0,min(top[-1],top.max())*fl/2),(ww*.26,d*.28,top[-1]*fl)),c,'conc')
    if not ruin: g.add(*box((0,d*.5,h),(w*1.03,d*1.02,5)),c*1.1,'conc')
    return g
def rubble(r,seed,col='#5a5660',m='conc',n=26):
    rg=np.random.RandomState(seed);g=Geo()
    for i in range(n): k=rg.pareto(2.2)*r*.07+r*.05;k=min(k,r*.35);a=rg.normal(0,.45);g.add(*box((a*r,rg.normal(0,.3)*r,max(0,(1-abs(a)*1.2))*r*.34*rg.rand()),(k*2.2,k*1.6,k),*rg.uniform(-.9,.9,3)),A(lin(col))*rg.uniform(.7,1.2),m)
    return g
def lamp(h=150,col='#ffc878'):
    g=Geo();g.add(*lathe([(-4,7),(3,7),(5,4),(14,3),(h*.9,1.8),(h,1.6)],14),'#23252e','dark');V,F=tube(curve([(0,0,h*.97),(8,0,h*1.04),(22,0,h*1.02)],9),1.2,8);g.add(V,F,'#23252e','dark');g.add(*lathe([(h*.99,1),(h*.985,7),(h*.95,8),(h*.94,1)],14,(22,0,0)),'#23252e','dark');V,F=sphere(8);g.add(V*A([5,5,4])+A([22,0,h*.935]),F,col,'lampm');return g
def tower(w,h,col,roof=None,seed=0,win='#ffbe60',m='brick',flag=None,seg=28,lit=.6):
    rg=np.random.RandomState(seed);g=Geo();r=w/2;g.add(*lathe([(-10,r*1.12),(h*.05,r*1.08),(h*.07,r),(h*.80,r*.95),(h*.84,r*1.14),(h*.95,r*1.14),(h*.95,.1)],seg),col,m);nb=12
    for i in range(nb): a=i*2*pi/nb;g.add(*box((cos(a)*r*1.07,sin(a)*r*1.07,h*.95+w*.05),(w*.09,w*.17,w*.15),a),col,m)
    if roof: 
        g.add(*lathe([(h*.95,.1),(h*.95,r*.92),(h*1.0+w*.05,r*.92),(h*1.0+w*.05,r*1.12),(h+w*.45,r*.66),(h+w*1.0,r*.3),(h+w*1.55,.1)],seg),roof,'roof');g.add(*lathe([(h+w*1.5,1),(h+w*1.9,.4)],6),'#c8a040','metal')
        if flag: a=np.linspace(0,1,9);X=1+a*w*.62;Zz=h+w*1.86-3*np.sin(a*5)*a;V=np.r_[np.c_[X,np.sin(a*6)*2.5*a,Zz-a*w*.1],np.c_[X,np.sin(a*6)*2.5*a,Zz-w*.32+a*w*.08]];i=np.arange(8);g.add(V,np.c_[i,i+1,i+10,i+9],flag,'cloth')
    for k in range(int(h/(w*1.25))):
        for a in(-1.57,-2.5,-.65): 
            if rg.rand()<.8: z=h*.2+k*w*1.15; z<h*.78 and (g.add(*box((cos(a)*r*.985,sin(a)*r*.985,z),(r*.3,1.6,w*.26),a+pi/2),win,'win' if rg.rand()<lit else 'glass'),g.add(*box((cos(a)*r*1.0,sin(a)*r*1.0,z-w*.15),(r*.46,3,w*.04),a+pi/2),col,m))
    return g
def wall(L,h,d,col,m='brick',gate=False):
    g=Geo().add(*box((0,0,h/2-5),(L,d,h+10)),col,m);n=int(L/13)
    for i in range(n): g.add(*box((-L/2+(i+.5)*L/n,-d*.42,h+4.5),(L/n*.58,d*.18,10)),col,m)
    g.add(*box((0,-d*.52,h-6),(L,3,4)),col,m)
    if gate: g.add(*box((0,-d*.5-1,h*.3),(h*.5,4,h*.6)),'#140c0a','dark');[g.add(*box((x*h*.08,-d*.5-4,h*.3),(1.6,1.6,h*.6)),'#4a4a50','metal') for x in range(-3,4)]
    return g
def castle(s,col,roof,seed=0,flag='#c03048',m='brick',win='#ffbe60'):
    g=Geo();q=[(-230,60,170,20),(230,60,190,20),(-140,74,270,60),(150,78,250,60),(0,120,330,110),(-66,46,430,150),(74,44,395,150),(-190,40,230,110),(200,38,240,110),(22,34,480,180)]
    for i,(x,w,h,y) in enumerate(q): g.merge(tower(w,h,col,roof,seed+i,win,m,flag if i%2==0 else None),T=(x,y,0))
    g.merge(wall(420,96,26,col,m,True),T=(0,20,0));g.merge(wall(250,190,60,col,m),T=(0,90,0));return Geo().merge(g,k=s)
def tomb(kind,h=50,seed=0,col='#8a8c94'):
    g=Geo();w=h*.62;t=h*.2
    if kind<2: a=np.linspace(0,pi,13) if kind==0 else A([0,pi/2,pi]);pr=[(w/2,-6)]+[(cos(u)*w/2,h*.68+sin(u)*w*(.5 if kind==0 else .42)) for u in a]+[(-w/2,-6)];n=len(pr);V=A([(x,-t/2,z) for x,z in pr]+[(x,t/2,z) for x,z in pr]+[(0,-t/2,h*.3),(0,t/2,h*.3)]);i=np.arange(n);j=(i+1)%n;g.add(V,np.c_[i,i+n,j+n,j],col,'stone');g.add(V,np.c_[i,j,np.full(n,2*n)],col,'stone');g.add(V,np.c_[j+n,i+n,np.full(n,2*n+1)],col,'stone');[g.add(*box((0,-t/2-.2,h*z),(w*.6*k,1.0,1.8)),'#3c3e46','stone') for z,k in((.62,1),(.52,.8),(.42,.9))]
    elif kind==2: g.add(*box((0,0,h*.55),(h*.16,t,h*1.25)),col,'stone');g.add(*box((0,0,h*.82),(h*.7,t*.95,h*.16)),col,'stone');g.add(*box((0,0,3),(h*.5,t*2,9)),col,'stone')
    else: g.add(*box((0,0,3),(h*.6,h*.5,12)),col,'stone');g.add(*lathe([(8,h*.2),(h*1.5,h*.13),(h*1.68,.1)],4),col,'stone')
    return g
def barrel(h=34):
    g=Geo();z=np.linspace(0,1,9);r=h*(.36+.09*np.sin(z*pi));g.add(*lathe(np.r_[[(0,.1)],np.c_[z*h,r],[(h*.97,h*.33),(h*.97,.1)]],18),'#7a4c28','wood');[g.add(*lathe([(h*(t-.035),h*(.366+.09*sin(t*pi))),(h*(t+.035),h*(.366+.09*sin(t*pi)))],18),'#4a4a50','metal') for t in(.12,.34,.66,.88)];return g
def crate(h=36): 
    g=Geo().add(*box((0,0,h/2),(h*.94,h*.94,h*.94)),'#6a4626','wood')
    for a in(-1,1): [g.add(*box((a*h*.44,-h*.47,h/2),(h*.13,3,h)),'#8a5e34','wood'),g.add(*box((0,-h*.47,h/2+a*h*.44),(h,3,h*.13)),'#8a5e34','wood')]
    return g
def pyramid(w,h,col,steps=26):
    g=Geo();rg=np.random.RandomState(1)
    for i in range(steps): t=i/steps;W=w*(1-t)*(1+rg.uniform(-.004,.004));g.add(*box((0,0,h*(t+.5/steps)),(W,W,h/steps*1.02),0),A(lin(col))*rg.uniform(.88,1.08),'stone')
    return g
def temple(w,h,col,steps=7):
    g=Geo()
    for i in range(steps): t=i/steps;W=w*(1-t*.8);g.add(*box((0,0,h*.78*(t+.5/steps)),(W,W,h*.78/steps)),col,'stone');g.add(*box((0,0,h*.78*(t+1/steps)-3),(W*1.03,W*1.03,5)),col,'stone')
    n=30
    for i in range(n): t=i/n;g.add(*box((0,-w/2*(1-t*.8)-6,h*.78*(t+.5/n)),(w*.17,w*.07,h*.78/n)),A(lin(col))*1.1,'stone')
    for x in(-1,1): g.add(*box((x*w*.115,-w*.29-4,h*.39),(w*.03,w*.45,8),0,-math.atan2(h*.78,w*.4)*-1),col,'stone')
    g.add(*box((0,0,h*.87),(w*.2,w*.2,h*.18)),col,'stone');g.add(*box((0,-w*.1,h*.85),(w*.05,3,h*.12)),'#0c0c0a','dark');g.add(*box((0,0,h*.97),(w*.24,w*.24,h*.05)),col,'stone');return g
def island(r,seed,m='rock',col='#7c7088',gr='#5c9a34'):
    rg=np.random.RandomState(seed);n=48;k=20;a=np.arange(n)*2*pi/n;V=[];rim=1+.16*np.cos(a*3+seed)+.1*np.cos(a*5+1);C=[]
    for j in range(k): t=j/(k-1);R=r*rim*(1-t)**.62*(1+.0*t);z=-r*.85*t**1.1*(1+.25*np.cos(a*4+seed*2)*t);q=np.c_[np.cos(a)*R,np.sin(a)*R*.62,z];nn=n3(q+seed*50,r*.32,seed)*.22+n3(q,r*.13,3)*.12;q=q*(1+nn[:,None]*min(1,t*5));V.append(q)
    V=np.concatenate(V);i,j=np.meshgrid(np.arange(k-1),np.arange(n),indexing='ij');i=i.ravel();j=j.ravel();q=(j+1)%n;g=Geo().add(V,np.c_[i*n+j,(i+1)*n+j,(i+1)*n+q,i*n+q],col,m)
    T=[(0,0)]+[(t,1) for t in np.linspace(.15,1.04,9)];P=np.concatenate([np.c_[np.cos(a)*r*rim*t,np.sin(a)*r*rim*.62*t,r*.075*(1-t**3)*np.ones(n)+n3(np.c_[np.cos(a)*r*t,np.sin(a)*r*t,0*a],r*.4,seed+4)*r*.05*(1-t)-2*(t>1)] for t,_ in T[1:]]+[np.tile([[0,0,r*.08]],(1,1))]);k=9;i,j=np.meshgrid(np.arange(k-1),np.arange(n),indexing='ij');i=i.ravel();j=j.ravel();q=(j+1)%n;g.add(P,np.c_[i*n+j,(i+1)*n+j,(i+1)*n+q,i*n+q],gr,'gd');j=np.arange(n);g.add(P,np.c_[np.full(n,k*n),j,(j+1)%n],gr,'gd');return g,rim
def ship(s=1,sail='#d8c8a8'):
    g=Geo();n=30;t=np.linspace(0,1,n);x=(t-.5)*260;W=34*np.sin(np.clip(t*1.12+.06,0,1)*pi)**.6+2;sh=22+26*(2*t-1)**2+14*(t<.22);V=[]
    for f,zf in((1,1),(1.04,.72),(.9,.4),(.55,.12),(.06,0)): V.append(np.c_[x*(1-.06*(1-zf)),-W*f,zf*sh+0*x]);
    for f,zf in((.06,0),(.55,.12),(.9,.4),(1.04,.72),(1,1)): V.append(np.c_[x*(1-.06*(1-zf)),W*f,zf*sh+0*x])
    V=np.concatenate(V);k=10;i,j=np.meshgrid(np.arange(k-1),np.arange(n-1),indexing='ij');i=i.ravel();j=j.ravel();g.add(V,np.c_[i*n+j,i*n+j+1,(i+1)*n+j+1,(i+1)*n+j],'#4a2e1c','wood');j=np.arange(n-1);g.add(V-A([0,0,6]),np.c_[j,j+1,9*n+j+1,9*n+j],'#7a5634','wood')
    for zf,c in((1.0,'#a88040'),(.72,'#6a4426')): Q=np.c_[x,-W*(1.04 if zf<1 else 1.01),zf*sh];g.add(*tube(Q,1.8,6),c,'wood')
    for i in range(7): g.add(*box((-70+i*24,-35,17),(8,3,7)),'#140c08','dark')
    for mx,mh,S in((-72,190,.85),(4,235,1.),(76,180,.8)):
        g.add(*lathe([(10,3.4),(mh,1.6)],8,(mx,0,0)),'#5a3c22','wood')
        for zc,w,h in((mh*.40,78*S,62*S),(mh*.72,62*S,50*S)):
            u,v=np.meshgrid(np.linspace(-1,1,12),np.linspace(0,1,9));X=u*w/2*(1-.12*v)+8*np.sin(v*pi);V=np.stack([mx+X,-9-16*np.sin(v*pi)*(1-.6*u*u),zc-h/2+v*h],-1).reshape(-1,3);i,j=np.meshgrid(np.arange(8),np.arange(11),indexing='ij');i=i.ravel();j=j.ravel();g.add(V,np.c_[i*12+j,i*12+j+1,(i+1)*12+j+1,(i+1)*12+j],sail,'cloth');g.add(*tube([(mx-w/2,-7,zc+h/2),(mx+w/2,-7,zc+h/2)],1.5,6),'#5a3c22','wood')
        g.add(*box((mx+11,0,mh+2),(20,1,11)),'#181418','cloth')
    g.add(*tube([(120,0,42),(186,0,72)],[3,1.2],6),'#5a3c22','wood')
    for a,b in(((-72,190),(4,235)),((4,235),(76,180)),((76,180),(184,71)),((-72,190),(-126,46))): g.add(*tube([(a[0],0,a[1]),(b[0],0,b[1])],.5,4),'#2a2018','wood')
    return Geo().merge(g,k=s)
def coral(h,seed,col,m='coral'):
    rg=np.random.RandomState(seed);g=Geo()
    def gr(p,d,l,r,k):
        P=[p];q=p.copy();dd=d.copy()
        for _ in range(4): dd=dd+rg.normal(0,.16,3)*A([1,.5,1]);dd/=np.linalg.norm(dd);q=q+dd*l/4;P.append(q)
        V,F=tube(P,np.linspace(r,r*.8,5),8);g.add(V,F,A(lin(col))*(.75+.12*k),m);V,F=sphere(5);g.add(V*r*.82+q,F,A(lin(col))*(1.1+.1*k),m)
        if k<5:
            for s in(-1,1): 
                if rg.rand()<.95: a=s*rg.uniform(.3,.62);c_=A([dd[0]*cos(a)+dd[2]*sin(a),dd[1]+rg.normal(0,.3),-dd[0]*sin(a)+dd[2]*cos(a)]);gr(q,c_/np.linalg.norm(c_),l*.78,r*.76,k+1)
    for i in range(3): gr(A([(i-1)*h*.07,0,-3.]),A([(i-1)*.45,0,1.])/1.1,h*.27,h*.036,0)
    return g
def fan(h,seed,col):
    rg=np.random.RandomState(seed);g=Geo()
    def gr(p,a,l,r,k):
        q=p+A([sin(a)*l,rg.normal(0,.02)*l,cos(a)*l]);V,F=tube([p,(p+q)/2+rg.normal(0,l*.03,3),q],[r,r*.9,r*.8],5);g.add(V,F,A(lin(col))*(.7+.09*k),'coral')
        if k<7: [gr(q,a+s*rg.uniform(.16,.36),l*.84,r*.77,k+1) for s in(-1,1)]
    gr(A([0,0,-2.]),0,h*.2,h*.032,0);return g
def kelp(h,seed,col='#5a7a2c'):
    rg=np.random.RandomState(seed);g=Geo()
    for i in range(5):
        H=h*rg.uniform(.6,1.05);t=np.linspace(0,1,26);ph=rg.uniform(0,6);P=np.c_[i*7-14+np.sin(t*7+ph)*h*.035*t**.5+t*h*.06,rg.uniform(-9,9)+np.cos(t*6+ph)*5,t*H-3];g.add(*tube(P,np.linspace(1.3,.5,26),5),'#6a6a28','leaf');m=int(H/6);u=np.linspace(.05,1,m);B=np.stack([np.interp(u,t,P[:,j]) for j in range(3)],1);sg=np.where(np.arange(m)%2,1,-1);V,F=cards(B,np.c_[sg*1.,rg.normal(0,.4,m),np.full(m,.75)],rg.normal(0,1,(m,3)),h*.11*(1-.4*u),h*.012,bend=.2);g.add(V,F,np.repeat(hue(col,rg,m),4,0),'leaf')
    return g
def saguaro(h,seed,col='#5c8048'):
    rg=np.random.RandomState(seed);g=Geo();r=h*.075
    def limb(P,r): 
        P=curve(P,24);R=np.full(24,r);R[-5:]*=[.98,.92,.78,.55,.05];R[0]*=.9;V,F=tube(P,R,48,rib=.13,nrib=12);g.add(V,F,np.repeat(A(lin(col))[None]*np.tile(np.where(np.cos(np.arange(48)*2*pi/48*12)>.5,1.15,.8),24)[:,None],1,0),'cact')
        P_,T,N,B=frames(P);k=np.repeat(np.arange(1,23),12);a=np.tile(np.arange(12)*2*pi/12,22);D=np.cos(a)[:,None]*N[k]+np.sin(a)[:,None]*B[k];Q=P[k]+D*(R[k]*1.12)[:,None]
        for s in(-1,1): V,F=cards(Q,D+T[k]*s*.8,T[k],r*.42,r*.02);g.add(V,F,'#d8ccA0'.lower(),'leaf')
    limb([(0,0,-6),(0,0,h*.5),(0,0,h)],r)
    for s in rg.permutation([-1,1])[:rg.randint(1,3)]: z=h*rg.uniform(.32,.55);e=h*rg.uniform(.72,.92);w=h*rg.uniform(.19,.25);limb([(0,0,z),(s*w*.8,0,z+h*.02),(s*w,0,z+h*.12),(s*w,0,e)],r*.72)
    return g
