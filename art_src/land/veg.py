from core import *
def leafmats(): 
    mat('bark',rough=.95,var=.35,ns=9,bump=.9,bs=5);mat('leaf',rough=.5,var=0,bump=0,trans=.38,spec=.3);mat('gr',rough=.6,var=0,bump=0,trans=.35,spec=.2);mat('rock',rough=.9,var=.3,ns=14,bump=.8,bs=5)
def hue(c,rg,n,v=.25,w=.1): c=A(lin(c));k=rg.uniform(1-v,1+v,(n,1));t=rg.uniform(-w,w,(n,1));return np.clip(c*k*(1+t*A([1.6,0,-1.])),0,1)
def broad(h=300,seed=0,col='#4f8a2c',bark='#5a4534',n=26000,leaf=7,dens=1,crown=(.34,.3),trunk=.045,bare=0,gn=.18,moss=None,lv=5):
    "tree grown by recursive branching, with single leaves"
    rg=np.random.RandomState(seed);g=Geo();tips=[]
    def grow(p,d,l,r,k):
        m=6 if k<2 else 4;P=[p];q=p.copy();dd=d.copy()
        for i in range(m): dd=dd+rg.normal(0,gn*(.5 if k==0 else 1),3)+A([0,0,.06 if k<3 else -.02]);dd/=np.linalg.norm(dd);q=q+dd*l/m;P.append(q.copy())
        R=np.linspace(r,r*.62,m+1)
        if k==0: R[0]*=1.7;R[1]*=1.15
        V,F=tube(P,R,12 if k<2 else 6 if k<4 else 4);g.add(V,F,lin(bark),'bark')
        if k>=lv-2: tips.extend([(P[j],dd) for j in range(1,m+1)])
        if k<lv:
            c=3 if k<1 else rg.choice([2,3]) ;ph=rg.uniform(0,6.28)
            for i in range(c):
                a=ph+i*2*pi/c+rg.uniform(-.4,.4);sp=rg.uniform(.45,.85) if k else rg.uniform(.45,.75);u=np.cross(dd,[.3,.5,.8]);u/=np.linalg.norm(u);v=np.cross(dd,u);nd=dd*cos(sp)+(u*cos(a)+v*sin(a))*sin(sp);grow(q if i or k else P[-2],nd,l*rg.uniform(.66,.86),r*.62*rg.uniform(.75,1),k+1)
            if k: grow(q,dd,l*.7,r*.6,k+1)
    grow(A([0,0,-4.]),A([0,0,1.]),h*.33,h*trunk,0)
    if n:
        T=A([t[0] for t in tips]);T=T[rg.randint(0,len(T),n)];P=T+rg.normal(0,h*.022,(n,3));c=T.mean(0);O=P-c;D=O/np.linalg.norm(O,axis=1)[:,None]*.5+rg.normal(0,.6,(n,3))+A([0,0,-.25]);U=rg.normal(0,.5,(n,3))+A([0,0,1.]);V,F=cards(P,D,U,leaf*rg.uniform(.7,1.3,n),leaf*.36*rg.uniform(.8,1.2,n),bend=.15)
        C=np.repeat(hue(col,rg,n),4,0);g.add(V,F,C,'leaf')
    if moss: hang(g,A([t[0] for t in tips]),rg,moss,h)
    return g
def hang(g,T,rg,col,h,n=260):
    for p in T[rg.randint(0,len(T),n)]:
        l=h*rg.uniform(.08,.26);m=int(l/2.2);t=np.linspace(0,1,m);P=p+np.c_[rg.normal(0,1.6,m)+rg.normal(0,1)*t*3,rg.normal(0,1.6,m),-t*l];V,F=cards(P,np.c_[rg.normal(0,.4,m),rg.normal(0,.4,m),-np.ones(m)],rg.normal(0,1,(m,3)),7*(1-t*.5),1.5);g.add(V,F,np.repeat(hue(col,rg,m),4,0),'leaf')
def pine(h=300,seed=0,col='#2f5a38',bark='#4a382c',w=.24,dens=1.0,nl=7):
    rg=np.random.RandomState(seed);g=Geo();V,F=tube([(0,0,-4),(0,0,h*.5),(0,0,h)],[h*.028,h*.017,h*.003],10);g.add(V,F,bark,'bark');z=h*.13;Ps=[];Ds=[];Us=[];Ls=[]
    while z<h*.985:
        t=(z-h*.13)/(h*.87);R=h*w*(1-t)**.85*rg.uniform(.82,1.12)+h*.012;nb=int(6+4*(1-t))
        for i in range(nb):
            a=rg.uniform(0,6.28);d=A([cos(a),sin(a),0]);m=max(3,int(R/6));s=np.linspace(0,1,m+1);P=A([0,0,z])+d*(R*s)[:,None]+A([0,0,1])*(R*(.1*s-.55*s*s+.22*s**4)*(1.15-t*.8))[:,None];V,F=tube(P,np.linspace(max(.5,R*.022),.3,m+1),4);g.add(V,F,bark,'bark')
            k=int(R*1.5*dens)+6;u=rg.uniform(.08,1,k)**.8;Q=np.stack([np.interp(u,s,P[:,j]) for j in range(3)],1);sd=np.cross(d,[0,0,1]);sg=rg.choice([-1,1],k)[:,None];Ps.append(Q);Ds.append(d*rg.uniform(.35,1,k)[:,None]+sd*sg*rg.uniform(.3,1,k)[:,None]+A([0,0,1])*rg.uniform(-.45,.15,k)[:,None]);Us.append(np.tile([0,0,1.],(k,1))+rg.normal(0,.3,(k,3)));Ls.append(h*.034*(1.25-t*.5)*(1.15-u*.4)*rg.uniform(.7,1.3,k))
        z+=h*.021*(1.25-t*.6)
    P,D,U,L=map(np.concatenate,(Ps,Ds,Us,Ls));V,F=cards(P,D,U,L,L*.17,fold=-.3,bend=.1);g.add(V,F,np.repeat(hue(col,rg,len(P)),4,0),'leaf');return g
def palm(h=300,seed=0,col='#4c8a30',bark='#7a6248',lean=.18,nf=17,fl=.42):
    rg=np.random.RandomState(seed);g=Geo();sx=rg.choice([-1,1]);P=curve([(0,0,-5),(sx*h*lean*.25,0,h*.35),(sx*h*lean*.8,rg.uniform(-9,9),h*.75),(sx*h*lean*1.2,0,h)],46);r=np.linspace(h*.03,h*.019,46);r*=1+.12*(np.arange(46)%2);r[:4]*=[1.6,1.35,1.2,1.08];V,F=tube(P,r,14);g.add(V,F,bark,'bark');top=P[-1]
    for i in range(7): a=i*.9;V,F=sphere(10);g.add(V*h*.021+top+A([cos(a)*h*.028,sin(a)*h*.028,-h*.025]),F,'#5a3e22','bark')
    for i in range(nf):
        a=i*2.4+rg.uniform(-.2,.2);el=rg.uniform(-.15,1.05);L=h*fl*rg.uniform(.85,1.12);d=A([cos(a),sin(a),0]);s=np.linspace(0,1,26);dr=.95+.35*(1-el);Q=top+d*(L*s*cos(el*.75))[:,None]+A([0,0,1])*(L*(s*sin(el)-dr*s*s*.8))[:,None];V,F=tube(Q,np.linspace(h*.0075,.3,26),5);g.add(V,F,'#8a8a40','leaf')
        m=74;u=np.repeat(np.linspace(.1,.995,m//2),2);B=np.stack([np.interp(u,s,Q[:,j]) for j in range(3)],1);T=np.stack([np.interp(u,s,np.gradient(Q[:,j])) for j in range(3)],1);T/=np.linalg.norm(T,axis=1)[:,None];sg=np.tile([-1,1],m//2)[:,None];sd=np.cross(T,[0,0,1.]);sd/=np.linalg.norm(sd,axis=1)[:,None];ll=L*.27*np.sin(np.clip(u*1.02,0,1)*pi)**.55*(1-.35*u)+3;V,F=cards(B,sd*sg+T*.65+A([0,0,-.42])+rg.normal(0,.09,(m,3)),np.tile([0,0,1.],(m,1)),ll,h*.0085,fold=.5,bend=.24);g.add(V,F,np.repeat(hue(col,rg,m,.18),4,0),'leaf')
    return g
def bush(r=40,seed=0,col='#4a7f2c',n=5000,leaf=6,fl=None):
    rg=np.random.RandomState(seed);g=Geo();C=np.c_[rg.normal(0,r*.45,9),rg.normal(0,r*.35,9),rg.uniform(.25,.7,9)*r];n_=rg.normal(size=(n,3));n_/=np.linalg.norm(n_,axis=1)[:,None];P=C[rg.randint(0,9,n)]+n_*(r*.42*rg.uniform(.55,1.05,n))[:,None];P[:,2]=np.abs(P[:,2]);V,F=cards(P,n_+rg.normal(0,.6,(n,3)),rg.normal(0,.5,(n,3))+A([0,0,1]),leaf*rg.uniform(.7,1.3,n),leaf*.4,bend=.1);g.add(V,F,np.repeat(hue(col,rg,n),4,0),'leaf')
    for i in range(14): q=C[i%9]*rg.uniform(.7,1.1);V,F=tube(curve([(q[0]*.2,q[1]*.2,-2),q*.6,q],5),[1.6,1.2,.9,.7,.4],5);g.add(V,F,'#5a4534','bark')
    if fl: flowers(g,P[n_[:,1]<.3][:150]+n_[n_[:,1]<.3][:150]*3,rg,fl,leaf*.7)
    return g
def flowers(g,P,rg,cols,r):
    for i,p in enumerate(P): k=5;a=np.arange(k)*2*pi/k+rg.uniform(0,6);n=rg.normal(0,.35,3)+A([0,-.8,.6]);n/=np.linalg.norm(n);u=np.cross(n,[1,.2,0]);u/=np.linalg.norm(u);v=np.cross(n,u);D=np.cos(a)[:,None]*u+np.sin(a)[:,None]*v+n*.3;V,F=cards(np.tile(p,(k,1)),D,np.tile(n,(k,1)),r,r*.45);g.add(V,F,np.repeat(hue(cols[i%len(cols)],rg,k,.1),4,0),'leaf')
def fern(r=40,seed=0,col='#4f8f34',nf=13):
    rg=np.random.RandomState(seed);g=Geo()
    for i in range(nf):
        a=i*2.4;d=A([cos(a),sin(a),0]);L=r*rg.uniform(.8,1.2);s=np.linspace(0,1,14);Q=d*(L*s)[:,None]+A([0,0,1])*(L*(1.15*s-1.05*s*s)*rg.uniform(.8,1.3))[:,None];m=44;u=np.repeat(np.linspace(.08,1,m//2),2);B=np.stack([np.interp(u,s,Q[:,j]) for j in range(3)],1);T=np.stack([np.interp(u,s,np.gradient(Q[:,j])) for j in range(3)],1);T/=np.linalg.norm(T,axis=1)[:,None];sd=np.cross(T,[0,0,1.]);sd/=np.linalg.norm(sd,axis=1)[:,None];V,F=cards(B,sd*np.tile([-1,1],m//2)[:,None]+T*.45,np.tile([0,0,1.],(m,1)),L*.3*(1-u)**.7+1.5,L*.028,bend=.15);g.add(V,F,np.repeat(hue(col,rg,m,.15),4,0),'leaf');V,F=tube(Q,np.linspace(.9,.2,14),4);g.add(V,F,col,'leaf')
    return g
def grass(w=170,d=90,n=5000,h=13,seed=0,cols=('#5a9a34','#6fae3c','#4a8430'),dry=0,wd=.7,lean=.5,fl=None):
    rg=np.random.RandomState(seed);g=Geo();P=np.c_[rg.uniform(-w/2,w/2,n),rg.uniform(-d/2,d/2,n),np.full(n,-1.5)];H=h*rg.uniform(.45,1.25,n)*(1+.5*perlin(P[:,0]+999,P[:,1],45,seed,1e5));V,F,T=blades(P,H,np.full(n,wd),lean,rg);C=A([lin(c) for c in cols])[rg.randint(0,len(cols),n)]*rg.uniform(.75,1.2,(n,1));C=np.repeat(C,5,0)*np.tile([.55,.55,.9,.9,1.25],n)[:,None];g.add(V,F,C,'gr');g.add(V,T,C,'gr')
    if fl: i=rg.randint(0,n,26);flowers(g,P[i]+A([0,0,1])*H[i][:,None],rg,fl,3.6)
    return g
def deadtree(h=300,seed=0,bark='#3a3230',lv=6,gn=.3): return broad(h,seed,bark=bark,n=0,gn=gn,lv=lv,trunk=.05)
def scatter(ms,n,y,seed,z=None,k=(.8,1.2),turn=True,jit=.38,dz=0):
    "even but irregular spread across the whole period"
    rg=np.random.RandomState(seed)
    for i in range(n):
        x=(i+.5+rg.uniform(-jit,jit))*PW/n%PW;yy=rg.uniform(*y);h=float(np.ravel(z(A([[x]]),A([[yy]])))[0]) if z else 0.;put(ms[rg.randint(len(ms))],x,yy,h+dz,rg.uniform(0,6.28) if turn is True else rg.uniform(-turn,turn),rg.uniform(*k))
def ground(f,y0,y1,m,colf,nx=900,ny=300): V,F,X,Y,Z=grid(-120,PW+120,nx,y0,y1,ny,f);g=Geo();g.add(V,F,colf(X,Y,Z).reshape(-1,3),m);put(g.mesh(),wrap=False)
def mixc(cs,ts):
    "blend colours by a list of masks"
    c=np.broadcast_to(A(lin(cs[0])),ts[0].shape+(3,)).copy()
    for q,t in zip(cs[1:],ts): c=c*(1-t[...,None])+A(lin(q))*t[...,None]
    return c
