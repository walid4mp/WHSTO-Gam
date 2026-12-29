from s1 import *
def bare(hz,y0,y1,a,**k): far(hz,y0,y1,a,**k)
def spike(h,w,seed,n=30,k=26,up=True):
    rg=rnd(seed);t=np.linspace(0,1,k);r=w*((1-t)**.8*.75+.25*(1-t)**3+.012);V,F=lathe(np.c_[t*h,r],n);V=V+np.c_[n3(V,h*.4,seed)*w*.5*(V[:,2]/h),0*V[:,0],0*V[:,0]];d=1+.35*n3(V*A([1,1,.35])+seed*99,w*.8,seed)+.16*n3(V+7,w*.3,seed+1)+.08*np.sin(V[:,2]/w*7+n3(V,w,2)*4);V[:,:2]*=d[:,None]
    if not up: V=V*A([1,1,-1]);F=F[:,::-1]
    return V,F
# ---------------- cave
def cavemats(em=.5): mat('cr',world=True,rough=.75,var=.4,ns=60,bump=1,bs=18,coat=.25);mat('sp',rough=.6,var=.4,ns=22,bump=.8,bs=7,coat=.4);mat('cry',rough=.1,var=.35,ns=26,bump=.25,bs=9,coat=1,smooth=False,emit=em,sss=.1);mat('sk',rough=.6,var=.2,ns=6,bump=.2,bs=2,sss=.2);mat('glow',rough=.35,var=.3,ns=5,bump=.1,bs=3,emit=1.6)
def cave_sky():
    far('#221440',0,900,.45);cavemats();lights('#9070d8',.6,60,50,'#3c2c78',.5);f=lambda x,y:0*x
    X,Z=np.meshgrid(np.linspace(-60,PW+60,900),np.linspace(-300,520,560));Y=500-ridged(X,Z*1.0,360,7,5)*230+fbm(X,Z,160,5,9)*50;i,j=np.meshgrid(np.arange(559),np.arange(899),indexing='ij');i=i.ravel();j=j.ravel();put(G1(np.stack([X,Y,Z],-1).reshape(-1,3),np.c_[i*900+j,i*900+j+1,(i+1)*900+j+1,(i+1)*900+j],'#645a80','cr').mesh(),wrap=False)
    for x,z,c in((250,60,'#7a50ff'),(700,150,'#40b0e0'),(1040,30,'#c04cc8')): point(x,120,z,c,9e5,60)
    return dict(el=0,mg=0,sat=.85,exp=.5)
def cave_far():
    far('#40346c',60,900,.7);cavemats(.9);lights('#a890f0',1.3,50,50,'#4c3c90',.7);f=lambda x,y:fbm(x,y,260,5,3)*50+y*.03;ground(f,-40,800,'cr',lambda X,Y,Z:mixc(['#5e5478'],[X*0]),900,300);r=rnd(4)
    for i in range(26): y=r.uniform(40,650);h=r.uniform(60,210);put(G1(*spike(h,h*.2,i),'#665a80','sp').mesh(),(i+.5)*PW/26,y,f(A([(i+.5)*PW/26]),A([y]))[0]-8)
    for i in range(40): h=r.uniform(60,260);put(G1(*spike(h,h*.19,i+50,up=False),'#5e5478','sp').mesh(),(i*.618%1)*PW,r.uniform(40,500),482,0,1.35)
    for x,y,k,c in((210,200,1.2,'#7a5cff'),(620,300,1.6,'#3cb8e0'),(1000,160,1.,'#d050c0')): put(crystal(110,int(x),col=c).mesh(),x,y,6,0,k);point(x,y-60,50,c,2.4e5,20)
def cave_mid():
    far('#2c1e58',60,500,.45);cavemats(.75);lights('#b8a0f0',1.7,45,48,'#5c4ca0',.75);f=front(lambda x,y:fbm(x,y,200,5,3)*30+6);ground(f,-140,300,'cr',lambda X,Y,Z:mixc(['#665a80'],[X*0]));r=rnd(7)
    for i,x in enumerate((60,165,520,610,900,1165)): h=(150,80,190,95,130,170)[i];put(G1(*spike(h,h*.21,i+3),'#6c6090','sp').mesh(),x,110+i%3*40,0)
    for i in range(17): h=r.uniform(50,190)*(1.2 if i%4==0 else .8);put(G1(*spike(h,h*.18,i+20,up=False),'#665a80','sp').mesh(),(i+.5+r.uniform(-.3,.3))*PW/17,r.uniform(20,140),478,0,1.3)
    for x,y,h,c in((335,70,150,'#38b8e8'),(405,40,70,'#38b8e8'),(735,60,135,'#d850c8'),(790,30,60,'#d850c8'),(1040,70,150,'#7c5cff'),(20,40,80,'#7c5cff')): put(crystal(h,int(x+3),col=c,n=7).mesh(),x,y,0);h>100 and point(x,y-50,60,c,2.2e5,14)
    Sh=[shroom(38,i,c).mesh() for i,c in enumerate(('#30d8c0','#60a0ff','#30d8c0'))];scatter(Sh,16,(-6,40),8,f,(.4,1.2));scatter(rocks('#6c6090','sp'),14,(-5,90),5,f,(.3,1.1))
    return dict(exp=.35,sat=.9)
# ---------------- city
def citymats(): mat('conc',rough=.92,var=.4,ns=30,bump=.7,bs=6);mat('win',rough=.4,var=.35,ns=9,bump=0,emit=1.5);mat('glass',rough=.12,var=.2,bump=0,spec=.8);mat('lampm',var=0,bump=0,emit=14);mat('road',world=True,rough=.8,var=.35,ns=40,bump=.6,bs=6)
def city_far():
    far('#74587c',40,1300,.82);citymats();lights('#e0b0a8',1.6,120,30,'#6c62a4',.8);r=rnd(2);ground(lambda x,y:0*x-4,-40,1300,'road',lambda X,Y,Z:mixc(['#3a3648'],[X*0]),200,80)
    B=[building(w,h,60,i,'#565068',lit=.22,ruin=(0,.35,0,.5,.25,0)[i%6],fl=16,bay=15).mesh() for i,(w,h) in enumerate(((90,300),(120,190),(76,390),(150,230),(100,270),(84,340)))]
    for i in range(44): y=60+(i/44)*1100;put(B[r.randint(6)],r.uniform(0,PW),y,-4,r.uniform(-.25,.25),(r.uniform(.8,1.2),1,r.uniform(.55,.95)+.15*(i/44)),margin=160)
def city_mid():
    near('#54466c',90,600,.5);citymats();lights('#e0c0c8',3.,55,40,'#7c78b8',1.2);f=front(lambda x,y:fbm(x,y,200,4,4)*9);ground(f,-140,520,'road',lambda X,Y,Z:mixc(['#4c4a56','#5c5450'],[sstep(.05,.3,fbm(X,Y,110,4,2))]))
    for i,(x,y,w,h,ru,li) in enumerate(((70,170,150,250,.55,.3),(290,240,120,150,.6,.2),(480,170,170,290,.5,.35),(770,220,140,180,.65,.25),(960,160,130,310,.45,.3),(1170,250,150,170,.6,.3))): put(building(w,h,70,i+20,('#6a6270','#74605c','#5c6070')[i%3],li,ru).mesh(),x,y,0,(-.06,.05)[i%2])
    L=lamp(170).mesh()
    for x in(190,610,1070): put(L,x,24,0);point(x+22,20,150,'#ffbc70',1.6e5,5)
    scatter([rubble(60,i).mesh() for i in range(4)],11,(20,140),4,None,(.5,1.3));scatter([barrel(30).mesh(),crate(28).mesh()],5,(6,40),9);scatter([grass(60,26,200,15,i,('#5a6a3c','#6c7040')).mesh() for i in range(2)],12,(0,120),5,f)
    x=np.linspace(-120,PW+120,300)
    for z in(236,250): put(Geo().add(*tube(np.c_[x,x*0+140,z+z*0-22*np.abs(np.sin(x/PW*pi*4))],.8,4),'#15151c','dark').mesh(),wrap=False)
# ---------------- graveyard
def gravemats(): citymats();mat('brick',rough=.9,var=.35,ns=18,bump=.9,bs=6);mat('roof',rough=.7,var=.35,ns=9,bump=.8,bs=4);mat('cloth',rough=.85,var=.15,bump=.2,bs=4,trans=.25)
def grave_far():
    far('#4c608c',60,1500,.8);gravemats();lights('#c4d4ff',1.9,120,36,'#4c649c',.85);f=lambda x,y:fbm(x,y,420,4,3)*70+y*.03+ridged(x,y,480,7,4)*160*sstep(900,1400,y);massif(['#3c4a34','#4c5058'],f,y1=1500)
    put(castle(.62,'#5c6078','#30344c',3).mesh(),860,620,f(A([860]),A([620]))[0]-14);T=[deadtree(150,i,'#2c2a30',5).mesh() for i in range(4)];r=rnd(9)
    for i in range(34): x=r.uniform(0,PW);y=r.uniform(40,620);put(T[r.randint(4)],x,y,f(A([x]),A([y]))[0]-3,r.uniform(0,6),r.uniform(.6,1.1))
    Tm=[tomb(i%4,34,i).mesh() for i in range(4)]
    for i in range(60): x=r.uniform(0,PW);y=r.uniform(20,420);put(Tm[r.randint(4)],x,y,f(A([x]),A([y]))[0],r.uniform(-.3,.3),r.uniform(.7,1.1),margin=60)
def grave_mid():
    near('#3c5080',60,520,.5);gravemats();lights('#ccdaff',3.6,55,42,'#6880bc',1.15);f=front(lambda x,y:fbm(x,y,240,4,4)*18+3);ground(f,-140,420,'gd',lambda X,Y,Z:mixc(['#37462c','#40382e'],[sstep(.05,.4,fbm(X,Y,80,4,8))]))
    T=[deadtree(330,i+3,'#38323a').mesh() for i in range(3)];[put(T[i],x,y,0,x,k) for x,y,i,k in((130,120,0,.95),(500,190,1,.8),(790,90,2,1.05),(1140,170,0,.85))]
    Tm=[tomb(i%4,54,i,('#8c909c','#7c8290','#989ca4')[i%3]).mesh() for i in range(8)];scatter(Tm,13,(18,46),4,f,(.75,1.15),turn=.22);scatter(Tm,11,(90,210),14,f,(.7,1.05),turn=.22)
    G=[grass(seed=i,cols=('#54703c','#485e38','#66784a'),h=12,lean=.8).mesh() for i in range(3)];tufts(f,G,3);L=lamp(120,'#ffb458').mesh();[(put(L,x,34,0),point(x+22,20,100,'#ffa850',8e4,5)) for x in(330,960)]
    g=Geo()
    for i in range(128): x=(i+.5)*10;h=52+4*(i%2);g.add(*box((x,250,h/2),(1.5,1.5,h)),'#1c1c24','dark');g.add(*lathe([(h,1.8),(h+7,.1)],4,(x,250,0)),'#1c1c24','dark')
    for z in(12,44): g.add(*box((640,250,z),(1280,2,2)),'#1c1c24','dark')
    put(g.mesh(),0,0,8,margin=1300)
# ---------------- volcano
def lavamats(e=9): mat('lv',world=True,rough=.9,var=.4,ns=50,bump=1,bs=14,crack=('#ff4a08',120,.02,e*.42));mat('ls',rough=.85,var=.45,ns=24,bump=1,bs=8,crack=('#ff4a08',50,.022,e*.42));mat('lava',world=True,rough=.6,var=.5,ns=26,bump=.8,bs=8,emit=1.5)
def cone(x0,y0,h,w,x,y): d=np.minimum(np.abs(x-x0),PW-np.abs(x-x0));a=np.arctan2(y-y0,x-x0);r=np.hypot(d,y-y0)/w;z=h*np.exp(-r*1.9)*1.35;z=np.minimum(z,h-(np.clip(.16-r,0,1)*h*1.5));return z*(1+.05*np.sin(a*17+r*4)*sstep(.1,.5,r))
def volcano_far():
    far('#9c3c20',150,2100,.66);lavamats(5);lights('#ffa070',2.2,120,30,'#7c3c38',.75,low='#d05020');f=lambda x,y:np.maximum(cone(370,900,265,330,x,y),cone(1020,1350,205,280,x,y))+ridged(x,y,330,7,6)*70+y*.01
    X,Y=0,0
    def c(X,Y,Z):
        c=mixc(['#4a3432','#2c2224'],[sstep(2,5,slope(Z))]);return c
    ground(f,-30,2000,'lv',c,1200,800);g=Geo()
    for k,(x0,y0,h,w) in enumerate(((370,900,265,330),(1020,1350,205,280))):
        for a0 in(-1.9,-1.35,-.95):
            r=np.linspace(.12,.95,60);a=a0+.16*np.sin(r*9+k+a0*3)*r;x=x0+np.cos(a)*r*w;y=y0+np.sin(a)*r*w;z=f(x,y)+1.5;W=(9-5*r)*(1.1 if a0==-1.35 else .7);V=np.r_[np.c_[x-W,y,z],np.c_[x+W,y,z]];i=np.arange(59);g.add(V,np.c_[i,i+60,i+61,i+1],'#ff5a14','lava')
        point(x0,y0-30,f(A([x0]),A([y0]))[0]+70,'#ff6a20',6e6,40)
    put(g.mesh(),wrap=False)
def volcano_mid():
    near('#702818',90,700,.5);lavamats(10);lights('#ffb080',2.6,60,38,'#80484c',.8,low='#e05a24');f=front(lambda x,y:ridged(x,y,220,6,3)*26);ground(f,-140,500,'lv',lambda X,Y,Z:mixc(['#40302e'],[X*0]));r=rnd(3)
    for i,(x,h,y) in enumerate(((60,190,90),(150,110,40),(345,240,130),(430,120,60),(640,160,150),(820,220,80),(900,100,30),(1090,250,140),(1200,130,60))): put(G1(*spike(h,h*.2,i+9),'#483634','ls').mesh(),x,y,-6)
    scatter(rocks('#483634','ls'),16,(-5,150),5,f,(.4,1.5));[point(x,-30,30,'#ff5a18',1.4e5,20) for x in(250,560,740,1000)]
Z={k:v for k,v in globals().items() if k.endswith(('_far','_mid','_sky'))}
