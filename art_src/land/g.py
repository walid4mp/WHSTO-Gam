"""ground tiles: 512 x 420 units, walking line 14 units below the top. PW=512 python g.py region out"""
import os;os.environ['PW']='512'
from s3 import *
def cutwall(f,m,colf,z0=-430,z1=0,nx=640,nz=520):
    X,Z=np.meshgrid(np.linspace(-60,PW+60,nx),np.linspace(z0,z1,nz));Y=f(X,Z);lip=sstep(-7,0,Z);Y=Y+lip*7;V=np.stack([X,Y,Z],-1).reshape(-1,3);i,j=np.meshgrid(np.arange(nz-1),np.arange(nx-1),indexing='ij');i=i.ravel();j=j.ravel();put(G1(V,np.c_[i*nx+j,i*nx+j+1,(i+1)*nx+j+1,(i+1)*nx+j],colf(X,Z,Y).reshape(-1,3)*(.42+.58*sstep(-420,-20,Z)).reshape(-1,1),m).mesh(),wrap=False)
def top(m,col,h=lambda x,y:fbm(x,y,60,4,3)*2.5,d=36): ground(lambda x,y:h(x,y)*sstep(-6,8,y)-np.maximum(0,-y-3)*1.0,-9,d,m,lambda X,Y,Z:mixc([col[0],col[-1]],[sstep(-.1,.4,fbm(X,Y,40,3,8))]),500,60)
def stones(cols,m,n,seed=1,r=(4,15),z=(-400,-34),y=2):
    rg=rnd(seed)
    for i in range(n):
        R=r[0]+(r[1]-r[0])*rg.rand()**2.2;V,F=rock(R,i,18,.4,(1.25,.7,.85));zz=rg.uniform(*z);put(G1(V@rot(0,0,rg.uniform(-.7,.7)).T,F,A(lin(cols[i%len(cols)]))*(.5+.5*sstep(-420,-20,zz)),m).mesh(),rg.uniform(0,PW),y+R*.18,zz,margin=60)
def soil(c1,c2,c3,sc=46,amp=7,seed=4): return (lambda x,z:-fbm(x,z,sc*2,5,seed)*amp-ridged(x,z*1.3,sc,5,seed+2)*amp*.7+3),(lambda X,Z,Y:mixc([c1,c2,c3],[sstep(-.25,.35,fbm(X,Z*2.2,110,4,seed+5)),sstep(.1,.5,fbm(X,Z*1.5,34,4,seed+9))*.8]))
def roots(n,seed=3):
    rg=rnd(seed);g=Geo()
    for i in range(n):
        x=rg.uniform(0,PW);l=rg.uniform(22,75);t=np.linspace(0,1,14);P=np.c_[x+np.cumsum(rg.normal(0,2.4,14)),-6-2*np.sin(t*5),-4-t*l]
        for o in(-PW,0,PW): g.add(*tube(P+A([o,0,0]),np.linspace(1.7,.3,14),5),'#6a4e34','bark')
    put(g.mesh(),wrap=False)
def turf(cols,h=9,fl=None,over=13,moss=None):
    "standing grass plus blades that hang over the edge"
    f=lambda x,y:fbm(x,y,60,4,3)*2.5
    for r in range(3): scatter([grass(120,16,1900,h,i+r*7,cols,fl=fl if i==0 and r==2 else None,wd=.75).mesh() for i in range(3)],6,(r*10-1,r*10+3),r,f,(.9,1.1),turn=.1,jit=.12)
    rg=rnd(5);n=9000;x=rg.uniform(0,PW,n);k=1+.75*perlin(x,0*x,44,6)+.4*perlin(x,0*x,17,8);L=over*np.clip(k,.35,2)*rg.uniform(.5,1.2,n);P=np.c_[x,rg.uniform(-5,3,n),rg.uniform(-3,2,n)];V=[]
    a=rg.normal(0,.35,n);t=np.linspace(0,1,4)[None,:,None];D=np.stack([np.sin(a)*L,0*L-3.5-rg.uniform(0,3,n),-L],1)[:,None];Q=P[:,None]+A([0,-6,4.])*np.sin(t*2.6)+D*t**1.35;w=(.8*(1-t**2*.95))*A([1,.1,0]);V=np.stack([Q-w,Q+w],2).reshape(-1,3);b=np.arange(n)*8;F=np.concatenate([np.c_[b+i,b+i+1,b+i+3,b+i+2] for i in(0,2,4)]);C=A([lin(c) for c in cols])[rg.randint(0,len(cols),n)]*rg.uniform(.6,1.15,(n,1));C=np.repeat(C,8,0)*np.tile([1.1,1.1,1,1,.8,.8,.6,.6],n)[:,None];g=Geo()
    for o in(-PW,0,PW): g.add(V+A([o,0,0]),F,C,'gr')
    put(g.mesh(),wrap=False)
def blocks(cols,m,h=27,w=(38,66),seed=2,z1=-9,d=16,rough=.6,gap=1.6):
    rg=rnd(seed);z=z1;r=0
    while z>-430:
        xs=[0]
        while xs[-1]<PW-w[1]: xs.append(xs[-1]+rg.uniform(*w))
        xs=A(xs)*(PW/(xs[-1]+rg.uniform(*w)));xs=np.r_[xs,PW];o=rg.uniform(0,40)
        for a,b in zip(xs[:-1],xs[1:]):
            n=9;V,F=sphere(14);V=np.sign(V)*np.abs(V)**.22;V/=np.abs(V).max(0);W=(b-a-gap)/2;V=V*A([W,d/2,(h-gap)/2]);V=V+np.stack([n3(V+k*31+a*7+z,14,k)*rough+n3(V+a*3+k,5,k+4)*rough*.5 for k in range(3)],1);put(G1(V,F,A(lin(cols[rg.randint(len(cols))]))*rg.uniform(.78,1.15)*(.42+.58*sstep(-420,-20,z)),m).mesh(),(a+b)/2+o,rg.uniform(-1.2,1.2)+2,z-h/2,rg.uniform(-.012,.012),margin=80)
        z-=h;r+=1
    V,F=box((PW/2,14,-220),(PW+200,8,460));put(G1(V,F,A(lin(cols[0]))*.3,m).mesh(),wrap=False)
def drip(col,m,l=(8,34),n=30,seed=4,r=(4,8)):
    rg=rnd(seed);g=Geo();x=np.linspace(-60,PW+60,260);y=np.linspace(0,1,14);X,T=np.meshgrid(x,y);L=l[0]+(l[1]-l[0])*np.clip(.5+.9*perlin(X,0*X,36,seed)+.35*perlin(X,0*X,17,seed+1),0,1);a=T*pi/2;Yy=-2-6*np.sin(np.clip(T*3,0,1)*pi/2)-1.5*np.sin(T*pi)+np.where(T>.95,3,0);Zz=3.0-T**1.5*L;V=np.stack([X,Yy,Zz],-1).reshape(-1,3);i,j=np.meshgrid(np.arange(13),np.arange(259),indexing='ij');i=i.ravel();j=j.ravel();put(G1(V,np.c_[i*260+j,(i+1)*260+j,(i+1)*260+j+1,i*260+j+1],col,m).mesh(),wrap=False)
def base(sun='#fff0d8',e=4,amb='#b0c4e0',ae=1.0,az=40,el=48): reset('#000000',9000,9001,0);stdmats();candymats();minemats();lavamats(7);cavemats(.6);seamats();mat('sn',world=True,rough=.55,var=.06,ns=40,bump=.35,bs=5,sss=.12);mat('sl',world=True,rough=.95,var=.35,ns=24,bump=1,bs=6);mat('st',rough=.9,var=.35,ns=12,bump=.8,bs=4);mat('sand',world=True,rough=.95,var=.15,ns=30,bump=.6,bs=4);mat('gd',world=True,rough=.95,var=.3,ns=30,bump=.6,bs=6);mat('ice',world=True,rough=.12,var=.3,ns=40,bump=.5,bs=12,coat=.8,sss=.2);mat('road',world=True,rough=.85,var=.3,ns=30,bump=.6,bs=3);lights(sun,e,az,el,amb,ae)
GR=('#5e9c36','#74b040','#4c842c')
def grassy(c1,c2,c3,st,cols,n=46,fl=('#ffffff','#f0d050'),sun='#fff0d8',e=4.4,amb='#b0c8e4',ae=1.05,rt=16,**k): base(sun,e,amb,ae);f,c=soil(c1,c2,c3);cutwall(f,'sl',c);stones(st,'st',n);roots(rt);top('gd',[cols[2]]);turf(cols,fl=fl,**k)
def forest(): grassy('#6a4a2e','#523820','#8a6844',['#847868','#6c6258'],GR)
def swamp(): grassy('#463c26','#342e1c','#5c5236',['#5c5c48','#484a3a'],('#64802e','#54702a','#7c9040'),fl=None,sun='#eef0b8',e=3.8,amb='#a4bca4',over=17,rt=26)
def grave(): grassy('#3e3a44','#2c2a34','#565060',['#6a6a7a','#c8c4b8','#54546a'],('#50704a','#446240','#64805a'),fl=None,sun='#ccdaff',e=3.6,amb='#6c84c0',ae=1.0)
def sky(): grassy('#786c90','#5c5478','#948aa8',['#a098b0','#8478a0'],('#6cac40','#84c050','#589634'),fl=('#ffffff','#f0a0c8','#f0d050'),n=70)
def jungle(): grassy('#5c4228','#443018','#7c6038',['#6c7058','#7c7460'],('#4c9c30','#60ac38','#3c8428'),fl=('#f06048','#f8c040'),over=19,h=11,rt=30)
def sandy(c,t,st,sun='#ffe8c0',e=4.6,amb='#c4c8dc'):
    base(sun,e,amb,1.);f=lambda x,z:-fbm(x,z*3.0,140,5,4)*4.5-np.sin(z*.24+fbm(x,z,140,3,2)*7)*2.2+2;cutwall(f,'sl',lambda X,Z,Y:mixc(c,[sstep(-.3,.4,np.sin(Z*.12+fbm(X,Z,160,3,2)*5)),sstep(.2,.6,fbm(X,Z*4,90,4,9))*.7]));stones(st,'st',34);top('sand',t);drip(t[0],'sand',(4,17))
def desert(): sandy(['#c08a54','#a46a3c','#d8a870'],['#e0b47c','#d0a068'],['#a87048','#8c5c3c'])
def pirate(): sandy(['#a88460','#8c6848','#c4a478'],['#e4c898','#d4b484'],['#8c7c6c','#e8d8c0'],sun='#ffdcb0')
def sea(): sandy(['#9c946c','#7c8468','#b8ac80'],['#d8c898','#c8b888'],['#6c8078','#e8b8a8','#8c7c70'],sun='#d8f4ff',amb='#80c0dc')
def ice(): base('#fff4e4',4.2,'#a8c8f0',1.1);f=lambda x,z:-ridged(x*1.,z*.8,120,5,3)*13+5;cutwall(f,'ice',lambda X,Z,Y:mixc(['#6ca4d0','#a8d0ec','#40709c'],[sstep(-.2,.5,fbm(X,Z,70,5,4)),sstep(.1,.5,fbm(X,Z*2,120,4,7))*.8]));stones(['#6c8098','#58708c'],'st',26);top('sn',['#f4f8ff']);drip('#f2f7ff','sn',(7,30))
def cave():
    base('#c8b8f8',2.8,'#6c5cb0',1.0);f=lambda x,z:-ridged(x,z,90,6,3)*16+6;cutwall(f,'cr',lambda X,Z,Y:mixc(['#5c5078','#463c62'],[sstep(-.2,.4,fbm(X,Z,80,4,4))]));stones(['#6c6090','#544a74'],'sp',50);top('cr',['#786c9c']);rg=rnd(6)
    for i in range(11): z=rg.uniform(-380,-60);c=('#30b8e0','#c850c0','#7c5cff')[i%3];put(Geo().merge(crystal(rg.uniform(18,34),i,col=c),M=rot(0,pi*.32,rg.uniform(-.8,.8))).mesh(),rg.uniform(0,PW),2,z,margin=60)
    drip('#8478a8','cr',(5,15))
def city(): base('#e8d0d0',3.4,'#8484b8',1.1);blocks(['#64626e','#5a5a66','#706a70','#585460'],'st',26,z1=-12);V,F=box((PW/2,8,-6),(PW+200,34,13));top('road',['#54525c','#48464e']);[put(G1(*box((0,0,0),(62.4,9,13)),A(lin('#8c8a94'))*k,'st').mesh(),i*64+32,-5,-5.5,margin=80) for i,k in enumerate((1,.9,1.05,.95,1.1,.88,1.,.93))]
def fortress(): base('#ffe0d0',3.6,'#9080c0',1.1);blocks(['#746a88','#686080','#80769a','#625874'],'st',32,(44,78),z1=-13,rough=.9);[put(G1(*box((0,0,0),(49.4,13,14)),A(lin('#9c92b0'))*k,'st').mesh(),i*51.2+25,-3,-6,margin=80) for i,k in enumerate((1,.9,1.05,.95,1.1,.88,1.,.93,1.06,.97))];top('road',['#8c829c'],d=34)
def volcano(): base('#ffb890',3.2,'#8c5450',.9);f=lambda x,z:-ridged(x,z,80,6,3)*15+6;cutwall(f,'lv',lambda X,Z,Y:mixc(['#3c2e2e','#2a2022'],[sstep(-.2,.4,fbm(X,Z,80,4,4))]));stones(['#4a3a38','#342a2a'],'st',36);top('lv',['#54403c']);drip('#ff5410','lava',(3,17),r=(3,5))
def mine():
    base('#ffe0b8',3.6,'#9c8878',1.);f=lambda x,z:-ridged(x,z,80,6,3)*13+5;cutwall(f,'cr',lambda X,Z,Y:mixc(['#6c543e','#523e2c'],[sstep(-.2,.4,fbm(X,Z,80,4,4))]));stones(['#7c6650','#645040'],'sr',44);top('cr',['#8c7458']);rg=rnd(4)
    for i in range(62):
        cx,cz=[(70,-90),(210,-230),(330,-120),(440,-300),(130,-340)][i%5];m,c=(('ore','#f0b030'),('gemm','#28b8e0'))[i%5 in(1,3)];V,F=rock(rg.uniform(3,8),i,8,.5);put(G1(V,F,c,m).mesh(),cx+rg.normal(0,26),-2,cz+rg.normal(0,20),margin=60)
    drip('#8c7458','cr',(4,14))
def candy():
    base('#fff4e4',4.2,'#dcc4ec',1.1);f=lambda x,z:-fbm(x,z,14,4,4)*3+2;cutwall(f,'cakeb2',lambda X,Z,Y:mixc(['#c08850','#a86c3c'],[sstep(-.2,.4,fbm(X,Z,30,4,4))]));g=Geo()
    for z,c in((-100,'#fff0ec'),(-200,'#e06090'),(-300,'#fff0ec')): x=np.linspace(-60,PW+60,160);g.add(*tube(np.c_[x,0*x+3,z+3*perlin(x,0*x,60,3)],8+1.5*perlin(x,0*x,34,2),14),c,'icing')
    put(g.mesh(),wrap=False);top('cream',['#ffb8d4']);drip('#ff9cc4','cream',(12,44));rg=rnd(5);[put(G1(*box((0,0,0),(7,2,2),*rg.uniform(0,3,3)),PAL[i%5],'candy').mesh(),rg.uniform(0,PW),rg.uniform(-9,26) if i%2 else -10.5,2.5 if i%2 else -rg.uniform(3,14),margin=60) for i in range(90)]
def space(): base('#fff4e8',4.4,'#6464ac',.8,az=55,el=36);f=lambda x,z:-fbm(x,z,90,6,4)*11-ridged(x,z,60,4,2)*4+2;cutwall(f,'sl',lambda X,Z,Y:mixc(['#74708a','#5c5872'],[sstep(-.2,.4,fbm(X,Z*2,90,4,4))]));stones(['#8c88a0','#66627c'],'st',60);top('gd',['#a8a4b8'],h=lambda x,y:craters(x,y,.5,26,4,5,16)+fbm(x,y,60,4,3)*2);drip('#9c98ae','gd',(4,14))
if __name__=='__main__':
    for n in sys.argv[1].split(','):

        if n=='candy':
            _base=base
            def base(*a,**k): _base(*a,**k);mat('cakeb2',world=True,rough=.95,var=.35,ns=10,bump=1.2,bs=5)
        globals()[n]();os.makedirs(sys.argv[2],exist_ok=True);p=os.path.abspath(f'{sys.argv[2]}/gnd_{n}.png');shoot(p,float(sys.argv[3]),int(sys.argv[4]),w=512,h=420,exp=dict(cave=.75,swamp=.6,volcano=.6,mine=.35,grave=.45,city=.25,fortress=.2).get(n,0),sat=.98,zc=14-210,el=math.radians(11),mg=20,pxu=2);print('TIME',n)
