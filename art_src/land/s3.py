from s2 import *
sys.path.insert(0,'.')
def cloudband(path,seed,ccol,cdark,h0,h1,n=16,size=1.2,op=1):
    "adds a sea of volumetric cloud to a rendered layer; repeats in x"
    import sky as K;from PIL import Image
    I,D,A=K.clouds(seed,X=720,Z=360,Y=90,n=n,size=size,top=h1,low=h0,wisp=1.1,big=1.25);im=np.asarray(Image.open(path).convert('RGBA')).astype(float)/255;H,W=im.shape[:2]
    def up(a): b=np.concatenate([a[:,-20:],a,a[:,:20]],1);z=K.zoom(b,(H/360,W/720),order=1);o=round(20*W/720);return z[:H,o:o+W]
    I,D,A=map(up,(I,D,A));lit=np.clip(I*1.5,0,1.15)[...,None];c=K.lin(cdark)*(1-lit)+K.lin(ccol)*1.2*lit;c=K.tone(c);D=np.clip(D*op,0,1)[...,None];a=im[...,3:];oa=D+a*(1-D);rgb=(c*D+im[...,:3]*a*(1-D))/np.maximum(oa,1e-4);Image.fromarray((np.clip(np.dstack([rgb,oa]),0,1)*255).astype(np.uint8)).save(path)
# ---------------- sky islands
def skymats(): gravemats()
def isle(r,seed,trees,house=None,gr='#66a03c'):
    g,rim=island(r,seed,gr=gr);rg=rnd(seed)
    for i in range(int(r/9)): V,F=rock(r*rg.uniform(.04,.09),i,10);a=rg.uniform(0,6.28);t=rg.uniform(.5,.95);g.add(V+A([cos(a)*r*t,sin(a)*r*.6*t,r*.03]),F,'#8a8494','rock')
    if house: g.merge(house,T=(0,r*.12,r*.05))
    for t,x,y,k in trees: g.merge(t,T=(x*r,y*r,r*.05),k=k)
    G=grass(r*1.7,r*.95,int(r*32),r*.07,seed,wd=r*.0045,fl=['#ffffff','#f0d050','#e080b0'])
    for V,F,C,m in G.p:
        if m!='gr': continue
        B=np.repeat(V[::5],5,0);q=np.sqrt((B[:,0]/r)**2+(B[:,1]/r/.6)**2);V=V-B*A([1,1,0])*(1-.93/np.maximum(q,.93))[:,None];e=(V[:,0]/r)**2+(V[:,1]/r/.6)**2;V=V+np.c_[0*e,0*e,np.clip(1-e,0,1)**.5*r*.05];g.p.append((V,F,C,m))
    return g.mesh()
def sky_far():
    far('#bcd8f4',100,2200,.78);skymats();lights('#fff0d4',4.6,55,40,'#9cc8fa',1.05,low='#d4e6fa');P=[broad(90,i,c,n=4000,leaf=6,lv=4) for i,c in enumerate(('#e09cb8','#6a9a40','#e8b0c4'))]
    for i,(x,y,z,r,h) in enumerate(((170,500,95,105,1),(480,1100,190,60,0),(700,800,60,70,0),(960,650,150,120,1),(1200,1300,235,50,0),(560,1500,40,60,0))): put(isle(r,i+2,[(P[i%3],-.55,.1,.7),(P[(i+1)%3],.5,-.05,.6)],castle(r/330,'#c0b8cc','#5870a8',i) if h else None).mesh() if 0 else isle(r,i+2,[(P[i%3],-.6,.1,.6),(P[(i+1)%3],.6,-.05,.55)],castle(r/330,'#c4bccc','#5870a8',i) if h else None),x,y,z)
    return dict(after=lambda p:cloudband(p,33,'#ffffff','#a4bcdc',-.02,.34,20,1.1))
def sky_mid():
    near('#c4dcf4',100,900,.4);skymats();lights('#fff0d4',5,50,40,'#a0ccfa',1.05,low='#d8e8fa');P=[broad(170,i,c,n=15000,leaf=6,lv=5,trunk=.05) for i,c in enumerate(('#e88cb0','#68a03c','#f0a8c4'))]
    for i,(x,y,z,r,t) in enumerate(((215,120,120,118,0),(700,220,165,95,2),(1060,90,95,130,1),(470,60,20,52,1),(885,60,8,46,2))): put(isle(r,i+20,[(P[t],-.25,.1,r/118),(P[(t+1)%3],.5,-.1,r/200)]),x,y,z)
    return dict(after=lambda p:cloudband(p,44,'#ffffff','#a8c0e0',-.16,.2,20,1.15))
# ---------------- fortress
def fortress_far():
    far('#a07898',150,2200,.72);gravemats();lights('#ffd0c0',2.8,70,34,'#7c68b0',.9,low='#b07890');f=lambda x,y:ridged(x,y,460,8,12)*240*sstep(700,1500,y)+fbm(x,y,300,4,5)*30+y*.01;massif(['#54506a','#645c74'],f)
    put(castle(.74,'#8c80a0','#4c3c78',3,flag='#d84060').mesh(),640,330,14);put(castle(.42,'#847898','#4c3c78',8).mesh(),130,900,60);put(castle(.42,'#847898','#4c3c78',9).mesh(),1150,1000,70);T=[pine(60,i,'#3c4458',dens=.6).mesh() for i in range(3)];r=rnd(2)
    for i in range(150): x=r.uniform(0,PW);y=r.uniform(20,300);(abs(x-640)>270 or y<120) and put(T[r.randint(3)],x,y,f(A([x]),A([y]))[0],0,r.uniform(.6,1.2),margin=60)
def fortress_mid():
    near('#6c5488',90,700,.45);gravemats();lights('#ffd8c8',3.2,58,38,'#8474b8',1.05);f=front(lambda x,y:fbm(x,y,200,4,4)*8);ground(f,-140,400,'gd',lambda X,Y,Z:mixc(['#4c4660','#3c4434'],[sstep(.1,.4,fbm(X,Y,90,4,8))]))
    put(wall(1300,74,34,'#7c7290').mesh(),640,150,0,margin=2000);t=[tower(78,170,'#867c9a',None,1),tower(92,215,'#80769a','#54407c',5,flag='#d84060'),tower(70,150,'#867c9a',None,9)]
    for i,x in enumerate((110,430,860,1170)): put(t[(0,1,2,1)[i]].mesh(),x,140,0,0,(1,1,1.1,.85)[i])
    for x in(270,640,1015):
        g=Geo();a=np.linspace(0,1,10);X=np.r_[np.c_[-13+0*a,-3-1.5*np.sin(a*4),60-a*46],np.c_[13+0*a,-3-1.5*np.sin(a*4+.5),60-a*46]];i=np.arange(9);g.add(X,np.c_[i,i+1,i+11,i+10],'#a02c48','cloth');g.add(*tube([(-17,-3,61),(17,-3,61)],1.3,6),'#c8a040','metal');put(g.mesh(),x,130,8)
        L=Geo().add(*lathe([(0,5),(3,2),(44,1.8),(46,7),(54,8),(54,.1)],12),'#2c2830','dark');V,F=sphere(8);L.add(V*A([5,5,9])+A([0,0,60]),F,'#ff9a40','win');put(L.mesh(),x+75,60,0);point(x+75,40,64,'#ff9040',1.7e5,6)
    scatter(rocks('#7c7290','stone'),12,(20,110),6,f,(.3,.9));scatter([grass(seed=i,cols=('#54643c','#626c48'),n=2600).mesh() for i in range(2)],16,(0,110),4,f)
# ---------------- jungle
def vine(h,seed,col='#4c8830'):
    g=Geo();rg=rnd(seed);t=np.linspace(0,1,30)
    for i in range(3): P=np.c_[np.sin(t*5+i*2)*7+i*5-5,np.cos(t*4+i)*6,-t*h*rg.uniform(.6,1)];g.add(*tube(P,np.linspace(1.6,.6,30),5),'#4c5a28','bark');m=int(h/3.4);u=np.linspace(0,1,m);B=np.stack([np.interp(u,t,P[:,j]) for j in range(3)],1);V,F=cards(B,np.c_[np.where(np.arange(m)%2,1,-1)*rg.uniform(.5,1,m),rg.normal(-.3,.5,m),-rg.uniform(.3,1,m)],np.tile([0,-1.,.4],(m,1)),rg.uniform(7,12,m),3.4);g.add(V,F,np.repeat(hue(col,rg,m),4,0),'leaf')
    return g
def banana(r,seed,col='#4c9434'):
    g=Geo();rg=rnd(seed)
    for i in range(9):
        a=i*2.4;L=r*rg.uniform(.7,1.15);s=np.linspace(0,1,14);d=A([cos(a),sin(a),0]);Q=d*(L*.75*s)[:,None]+A([0,0,1])*(L*(1.5*s-1.15*s*s))[:,None];sd=np.cross(d,[0,0,1]);w=(L*.17*np.sin(np.clip(s*1.05,0,1)*pi)**.7)[:,None];V=np.r_[Q-sd*w+A([0,0,1])*w*.4,Q,Q+sd*w+A([0,0,1])*w*.4];j=np.arange(13);c=np.repeat(hue(col,rg,1,.2),42,0)*np.r_[np.full(14,1.),np.full(14,1.35),np.full(14,.92)][:,None];g.add(V,np.r_[np.c_[j,j+1,j+15,j+14],np.c_[j+14,j+15,j+29,j+28]],c,'leaf')
    return g
def jungle_far():
    far('#bcd8b4',120,1700,.8);lights('#fff0c4',4.2,55,42,'#a0ccc8',1.);f=lambda x,y:fbm(x,y,420,4,9)*60*sstep(0,200,y)+ridged(x,y,480,7,3)*190*sstep(900,1500,y)+y*.015;massif(['#4c7834','#6a7a50'],f,y1=1700);put(temple(430,235,'#a09a80').mesh(),700,560,0);put(temple(250,140,'#a09a80').mesh(),180,1000,28)
    T=[palm(125,i,nf=13).mesh() for i in range(3)]+[broad(110,i,c,n=4200,leaf=7,lv=4).mesh() for i,c in enumerate(('#548a30','#669a38','#447a30'))];r=rnd(4)
    for i in range(210):
        x=r.uniform(0,PW);y=r.uniform(20,900)
        if 480<x<920 and 60<y<700: continue
        put(T[r.randint(6)],x,y,f(A([x]),A([y]))[0]-3,r.uniform(0,6),r.uniform(.65,1.2),margin=90)
def jungle_mid():
    near('#a0c890',90,700,.5);lights('#fff2c8',5,48,44,'#a8d0c8',1.);f=front(lambda x,y:fbm(x,y,260,4,3)*18);ground(f,-140,420,'gd',lambda X,Y,Z:mixc(['#4a7428','#5a4830'],[sstep(.1,.45,fbm(X,Y,90,4,8))]))
    P=[palm(300,i+4).mesh() for i in range(4)];[put(P[i%4],x,y,0,0,k) for i,(x,y,k) in enumerate(((95,80,1.0),(200,190,.78),(540,120,.98),(770,60,1.08),(860,200,.8),(1170,100,1.02)))]
    scatter([banana(70,i).mesh() for i in range(3)],9,(10,130),3,f,(.6,1.15));scatter([fern(44,i).mesh() for i in range(3)],13,(0,90),5,f,(.6,1.2));scatter([bush(40,i,'#4a8430',fl=(['#f06048','#f8c040'],None)[i%2]).mesh() for i in range(3)],8,(40,190),8,f,(.7,1.2));tufts(f,[grass(seed=i,h=15,cols=('#5c9c34','#4c8a2c','#6cac3c')).mesh() for i in range(3)],3)
    scatter([vine(150,i).mesh() for i in range(4)],11,(20,110),5,None,(.6,1.25),turn=.3,dz=474);scatter(rocks('#7c806c'),5,(20,100),4,f,(.5,1.1))
# ---------------- sea
def seamats(): mat('coral',rough=.7,var=.3,ns=7,bump=.7,bs=2,sss=.15);mat('sand',world=True,rough=.95,var=.15,ns=40,bump=.45,bs=5);mat('sr',rough=.9,var=.45,ns=20,bump=1,bs=7)
def sea_far():
    far('#1c6ca4',-60,1050,.92);seamats();mat('mt',world=True,rough=.95,var=.3,ns=60,bump=.8,bs=16);mat('cloth',rough=.9,var=.3,bump=.3);lights('#c8f0ff',3.4,40,64,'#3c98c8',1.1);f=lambda x,y:fbm(x,y,340,5,6)*50+ridged(x,y,300,7,2)*150*sstep(250,700,y);massif(['#b0a880','#587078'],f,y1=1000)
    put(ship(1.15,'#6c7468').mesh(),790,330,18,.18,1,ry=.16,rx=-.12,margin=420);r=rnd(4);K=[kelp(170,i).mesh() for i in range(3)];C=[coral(80,i,c).mesh() for i,c in enumerate(('#c86850','#b85c98','#c89c48'))]+[fan(80,1,'#a058b0').mesh()]
    for i in range(60): x=r.uniform(0,PW);y=r.uniform(20,420);put((K+C)[r.randint(7)],x,y,f(A([x]),A([y]))[0]-3,r.uniform(-.4,.4),r.uniform(.6,1.1),margin=80)
def sea_mid():
    near('#1c74ac',-20,620,.66);seamats();lights('#d8f6ff',4.4,35,62,'#4ca8d4',1.1);f=front(lambda x,y:fbm(x,y,220,4,3)*22);ground(f,-140,460,'sand',lambda X,Y,Z:mixc(['#d0bc8c'],[X*0]));C=[coral(110,i,c).mesh() for i,c in enumerate(('#f07850','#e868a0','#f0b440','#9068d8','#e85048'))]+[fan(120,i,c).mesh() for i,c in enumerate(('#b860d0','#f08c40','#e85884'))];K=[kelp(230,i+4,'#6c8c30').mesh() for i in range(3)]
    scatter(rocks('#8c8474','sr',sq=(1.4,1,.8)),13,(10,190),2,f,(.6,2.));scatter(C,15,(15,130),6,f,(.6,1.2),turn=.4);scatter(K,8,(60,210),3,f,(.7,1.15),turn=.5)
    def sponge(h,c,s): g=Geo();rg=rnd(s);[g.add(*(lambda V,F:(V@rot(0,0,rg.uniform(-.25,.25)).T+A([x,rg.uniform(-6,6),0]),F))(*lathe([(-3,H*.12),(H*.6,H*.2),(H,H*.22),(H*.98,H*.15),(H*.4,H*.09)],16)),c,'coral') for x,H in((-12,h*.7),(4,h),(19,h*.55))];return g
    scatter([sponge(46,c,i).mesh() for i,c in enumerate(('#e8a030','#a060c8','#e06878'))],8,(0,60),11,f,(.6,1.1));scatter([grass(60,40,260,20,i,('#4c9c5c','#3c8468'),wd=1.2,lean=.8).mesh() for i in range(2)],12,(0,100),7,f)
# ---------------- pirate bay
def pirate_far():
    far('#eaa890',200,3200,.7);gravemats();mat('water',world=True,rough=.12,var=.1,ns=80,bump=.5,bs=26,spec=.7);lights('#ffcf98',3.8,105,22,'#9c88b8',.9,low='#ffb880');f=lambda x,y:0*x;V,F,*_=grid(-120,PW+120,1200,-40,3400,900,lambda x,y:perlin(x,y*2.2,90,2)*2.4+perlin(x,y*2.4,36,3)*1.1);put(G1(V,F,'#28506c','water').mesh(),wrap=False)
    put(ship(.95,'#ecdcc0').mesh(),350,330,-8,.22);put(ship(.62,'#3c3438').mesh(),1010,900,-4,-.3)
    P=[palm(80,i,nf=12).mesh() for i in range(3)];r=rnd(4)
    for x,y,s in((700,1300,1.),(120,1900,1.2)):
        put(G1(*(lambda V,F:(V*A([170*s,80,46*s]),F))(*rock(1,int(s*10),50,.5,(1,1,1)))[:2],'#6c6848','mt').mesh(),x,y,-6)
        for i in range(22): put(P[r.randint(3)],x+r.uniform(-120,120)*s,y-40+r.uniform(-20,20),14*s,r.uniform(0,6),r.uniform(.6,1),margin=90)
def pirate_mid():
    near('#e4a890',160,900,.4);mat('sand',world=True,rough=.95,var=.12,ns=40,bump=.4,bs=4);mat('cloth',rough=.85,var=.15,bump=.2,trans=.2);lights('#ffd8a4',4.4,68,30,'#a898c4',1.,low='#e8b898');f=front(lambda x,y:fbm(x,y,260,4,3)*14-sstep(120,330,y)*26+6);ground(f,-140,420,'sand',lambda X,Y,Z:mixc(['#dcbc88'],[X*0]))
    P=[palm(300,i+9,'#5c9434').mesh() for i in range(4)];[put(P[i%4],x,y,0,0,k) for i,(x,y,k) in enumerate(((120,60,.95),(430,120,.8),(905,50,1.05),(1140,130,.82)))]
    g=Geo();rg=rnd(3)
    for i in range(64): x=(i+.5)*20;g.add(*box((x,128,24+rg.uniform(-.8,.8)),(18.6,52,3.4),rg.uniform(-.02,.02)),A(lin('#8a623c'))*rg.uniform(.75,1.15),'wood')
    for i in range(16): x=(i+.5)*80;[g.add(*lathe([(-30,4),(h,3.6),(h+1,.1)],10,(x,y,0)),'#5c3e26','wood') for y,h in((101,52),(155,50))];X=np.linspace(x,x+80,12);g.add(*tube(np.c_[X,0*X+101,47-11*np.sin((X-x)/80*pi)],1.2,6),'#b89c6c','wood')
    put(g.mesh(),0,0,0,margin=1400);Bx=[barrel(36).mesh(),crate(36).mesh()];[(put(Bx[i%2],x,y,z,x)) for i,(x,y,z) in enumerate(((255,60,4),(292,66,4),(272,64,38),(640,50,4),(1010,58,4),(1046,62,4),(1240,56,4)))]
    ch=Geo().add(*box((0,0,3),(0.1,.1,.1)),'#000000','dark');scatter(rocks('#8c7c6c'),9,(0,60),6,f,(.3,.9));scatter([grass(30,20,190,18,i,('#8c9c4c','#a0a058'),lean=.9).mesh() for i in range(3)],12,(0,90),7,f)
# ---------------- candy
def candymats(): gravemats();mat('candy',rough=.12,var=.03,ns=40,bump=0,coat=1,sss=.12);mat('cream',world=True,rough=.5,var=.05,ns=60,bump=.12,bs=20,sss=.3);mat('icing',rough=.35,var=.05,ns=30,bump=.12,bs=8,sss=.3,coat=.2);mat('cakeb',rough=.95,var=.4,ns=9,bump=1,bs=4);mat('sugar',rough=.6,var=.12,ns=3,bump=.8,bs=1.2,sss=.25,spec=.8)
PAL=['#e83468','#38a8e8','#58c048','#f8a828','#a858d8']
def lolli(R,h,seed,col):
    g=Geo();g.add(*lathe([(-6,2.6),(h,2.4)],10),'#fbf4ea','candy');n=130;k=13;V,F=[],[];a=np.linspace(0,2*pi,n+1)[:-1];r=np.linspace(0.02,1,k)
    for s in(-1,1): 
        P=np.stack([np.outer(r,np.cos(a))*R,s*R*.16*np.sqrt(np.clip(1-np.outer(r,np.ones(n))**4,0,1)),h+np.outer(r,np.sin(a))*R],-1).reshape(-1,3);T=np.sin(np.outer(r**.8*7.5,np.ones(n))+np.outer(np.ones(k),a)*3*s);C=mixc([col,'#fff8f0'],[sstep(-.12,.12,T)]).reshape(-1,3);i,j=np.meshgrid(np.arange(k-1),np.arange(n),indexing='ij');i=i.ravel();j=j.ravel();q=(j+1)%n;g.add(P,np.c_[i*n+j,i*n+q,(i+1)*n+q,(i+1)*n+j],C,'candy')
    return g
def cane(h,col='#e02440'):
    P=np.r_[np.c_[np.zeros(40),np.zeros(40),np.linspace(-6,h*.78,40)],[(h*.16-cos(t)*h*.16,0,h*.78+sin(t)*h*.17) for t in np.linspace(.08,pi*1.12,30)]];s=36;V,F=tube(P,h*.045,s);u=np.repeat(np.arange(len(P)),s);a=np.tile(np.arange(s)*2*pi/s,len(P));return G1(V,F,mixc(['#fff8f2',col],[sstep(-.1,.1,np.sin(u*.62+a))]),'candy')
def cupcake(r,seed,cup,ice):
    rg=rnd(seed);g=Geo();n=96;a=np.arange(n)*2*pi/n;z=np.linspace(-3,r*.9,8);V=np.concatenate([np.c_[np.cos(a)*(r*.68+t*.3)*(1+.04*np.cos(a*24)),np.sin(a)*(r*.68+t*.3)*(1+.04*np.cos(a*24)),t+0*a] for t in z]);i,j=np.meshgrid(np.arange(7),np.arange(n),indexing='ij');i=i.ravel();j=j.ravel();q=(j+1)%n;g.add(V,np.c_[i*n+j,i*n+q,(i+1)*n+q,(i+1)*n+j],cup,'icing');g.add(*lathe([(r*.85,r*.94),(r*1.0,r*.98),(r*1.1,.1)],32),'#a87040','cakeb')
    t=np.linspace(0,1,190);th=t*2*pi*4.2;R=r*(.80*(1-t)**.9+.02);P=np.c_[np.cos(th)*R,np.sin(th)*R,r*1.06+t*r*.95];g.add(*tube(P,r*(.27*(1-t)**.7+.05),14,rib=.12,nrib=5),ice,'icing');V,F=sphere(12);g.add(V*r*.17+A([0,0,r*2.12]),F,'#c81028','candy')
    for i in range(50): k=rg.randint(20,150);p=P[k]+A([np.cos(th[k]),np.sin(th[k]),.5])*r*.24*(1-t[k])**.7;g.add(*box(p,(r*.11,r*.03,r*.03),*rg.uniform(0,3,3)),PAL[i%5],'candy')
    return g
def gum(r,col): g=Geo();V,F=lathe([(-2,r*.92),(r*.1,r),(r*.8,r*.78),(r*1.3,r*.5),(r*1.5,r*.2),(r*1.54,.01)],28);return g.add(V,F,col,'sugar')
def candy_far():
    far('#f8c8dc',150,2000,.74);candymats();lights('#fff0dc',4.2,55,40,'#d8b4ec',1.);f=lambda x,y:np.abs(perlin(x,y,330,3))**.8*160*sstep(200,1000,y)+fbm(x,y,260,3,5)*24+y*.01;ground(f,-40,1900,'cream',lambda X,Y,Z:mixc(['#fbdce8','#ffffff','#e8a0c0'],[sstep(70,110,Z),sstep(.5,.75,np.sin(Z*.12+fbm(X,Y,90,2,2)*2))*.35]),900,600)
    put(castle(.68,'#f4c4d8','#a878d8',3,flag='#f04c80',m='icing').mesh(),700,420,6);r=rnd(5);L=[lolli(26,70,i,PAL[i]).mesh() for i in range(5)]+[gum(30,PAL[i]).mesh() for i in range(5)]+[cupcake(30,i,PAL[i],'#fff0f4').mesh() for i in range(3)]
    for i in range(60): x=r.uniform(0,PW);y=r.uniform(20,900);not(480<x<920 and 60<y<520) and put(L[r.randint(13)],x,y,f(A([x]),A([y]))[0]-2,r.uniform(-.4,.4),r.uniform(.6,1.2),margin=60)
def candy_mid():
    near('#fcd0e0',140,800,.42);candymats();lights('#fff4e4',4.6,45,42,'#dcbcf0',1.05);f=front(lambda x,y:fbm(x,y,260,3,3)*22+3);ground(f,-140,420,'cream',lambda X,Y,Z:mixc(['#ffe4ee','#f0a8c8'],[sstep(.1,.35,fbm(X,Y,120,3,2))]))
    for i,(x,y,R,h) in enumerate(((95,70,44,150),(215,160,34,175),(520,60,50,190),(700,170,36,150),(905,80,46,165),(1195,70,40,185))): put(lolli(R,h,i,PAL[i%5]).mesh(),x,y,0,(-.15,.2,.1)[i%3])
    for x,y,h,z in((315,60,150,0),(420,150,120,3.1),(800,50,140,3.1),(1050,60,160,0)): put(cane(h).mesh(),x,y,0,z)
    for i,(x,y,r) in enumerate(((155,40,34),(610,50,38),(985,150,46),(1120,40,30),(380,40,24))): put(cupcake(r,i,PAL[(i+1)%5],('#fff0f4','#ff9cc0','#c8f0e0','#ffe0a0')[i%4]).mesh(),x,y,0)
    scatter([gum(16,c).mesh() for c in PAL],22,(-6,70),5,f,(.45,1.2));V,F=sphere(10);scatter([G1(V*7,F,c,'candy').mesh() for c in PAL],30,(-10,40),7,f,(.4,1.),dz=2)
# ---------------- mine
def minemats(): mat('cr',world=True,rough=.95,var=.45,ns=50,bump=1.2,bs=16);mat('ore',rough=.22,metal=1,var=.3,ns=8,bump=.7,bs=3,smooth=False);mat('gemm',rough=.08,var=.2,coat=1,smooth=False,emit=.35,bump=0);mat('lampm',var=0,bump=0,emit=9);mat('sr',rough=.95,var=.45,ns=18,bump=1.1,bs=7)
def mine_sky():
    far('#1c100a',0,900,.35);minemats();lights('#ffb878',.8,40,40,'#6c4c38',.55);X,Z=np.meshgrid(np.linspace(-60,PW+60,900),np.linspace(-300,520,560));Y=500-ridged(X,Z,300,8,9)*150+fbm(X,Z,120,5,9)*60;i,j=np.meshgrid(np.arange(559),np.arange(899),indexing='ij');i=i.ravel();j=j.ravel();put(G1(np.stack([X,Y,Z],-1).reshape(-1,3),np.c_[i*900+j,i*900+j+1,(i+1)*900+j+1,(i+1)*900+j],'#80705e','cr').mesh(),wrap=False);[point(x,130,z,'#ff9c48',9e5,40) for x,z in((260,130),(660,90),(1060,150))];return dict(el=0,mg=0,exp=.9,sat=.75)
def prop_frame(w,h,t,seed):
    g=Geo();rg=rnd(seed)
    for s in(-1,1): g.add(*box((s*w/2,0,h/2),(t,t,h+12),0,0,s*.02),'#86705a','wood');g.add(*box((s*(w/2-22),0,h-24),(t*.6,t*.6,62),0,0,-s*.78),'#745232','wood');g.add(*box((s*w/2,-1,h*.06),(t*1.5,t*1.5,10)),'#5c4028','wood')
    g.add(*box((0,0,h),(w+70,t*1.15,t*1.15),0,0,rg.uniform(-.012,.012)),'#8c7458','wood');[g.add(*lathe([(-t*.62,1.6),(-t*.70,1.4),(-t*.72,.1)],8),'#30302e','dark') for _ in(0,)];return g
def mine_far():
    far('#5c4430',60,900,.55);minemats();lights('#ffd8b0',2.6,45,46,'#90807c',1.);f=lambda x,y:fbm(x,y,240,5,3)*50+y*.03+ridged(x,y,260,6,3)*90*sstep(200,600,y);ground(f,-40,800,'cr',lambda X,Y,Z:mixc(['#7c5a3c'],[X*0]),900,300)
    for i,(x,y) in enumerate(((160,120),(480,320),(800,160),(1120,360))): put(prop_frame(190,330,17,i).mesh(),x,y,0);point(x,y-40,200,'#ffa050',4e5,10)
    r=rnd(3)
    for i in range(16): h=r.uniform(50,130);put(G1(*spike(h,h*.24,i+50,up=False),'#6c4e34','sr').mesh(),(i+.5)*PW/16,r.uniform(100,400),484)
    scatter([rubble(60,i,'#7c5c40','sr').mesh() for i in range(3)],12,(20,200),4,f,(.6,1.4))
def mine_mid():
    near('#4c3220',80,500,.4);minemats();lights('#ffe0c0',3.4,42,46,'#9c8c80',1.25);f=front(lambda x,y:fbm(x,y,200,5,3)*22+3);ground(f,-140,320,'cr',lambda X,Y,Z:mixc(['#7c6650'],[X*0]))
    for i,x in enumerate((160,480,800,1120)):
        put(prop_frame(168,392,23,i+4).mesh(),x,70,0);L=Geo().add(*tube([(0,0,0),(0,0,-46)],.9,5),'#201c18','dark');L.add(*lathe([(-72,8),(-70,9),(-68,7)],12),'#30302e','metal');L.add(*lathe([(-49,2),(-47,8),(-45,3)],12),'#30302e','metal');V,F=sphere(8);L.add(V*A([5,5,8])+A([0,0,-59]),F,'#ffc060','lampm');[L.add(*tube([(cos(a)*7,sin(a)*7,-70),(cos(a)*7,sin(a)*7,-48)],.6,4),'#30302e','metal') for a in(0,1.57,3.14,4.71)];put(L.mesh(),x+(-20,24)[i%2],60,384);point(x+(-20,24)[i%2],44,325,'#ffa850',4.6e5,7)
    def orepile(seed,m,c): rg=rnd(seed);g=rubble(50,seed,'#7c5c40','sr',16);[g.add(*(lambda V,F:(V+A([rg.normal(0,20),-14+rg.normal(0,8),rg.uniform(4,20)]),F))(*rock(rg.uniform(3.5,8.5),i,8,.5)),c,m) for i in range(15)];return g
    scatter([orepile(i,m,c).mesh() for i,(m,c) in enumerate((('ore','#f0b030'),('gemm','#28b8e0'),('ore','#f0b030'),('gemm','#d83868')))],13,(5,70),6,f,(.5,1.1));g=Geo()
    for z,y in((9,-2),(9,24)): g.add(*box((640,y+130,z+3),(1280,2.6,5)),'#8c8884','metal')
    for i in range(64): g.add(*box(((i+.5)*20,143,7),(8,46,4)),'#5c4028','wood')
    put(g.mesh(),0,0,2,margin=1400);r=rnd(8)
    for i in range(9): h=r.uniform(40,100);put(G1(*spike(h,h*.26,i+70,up=False),'#745438','sr').mesh(),(i+.5)*PW/9,r.uniform(90,150),480)
    for x in(330,960): put(Geo().merge(crate(34)).merge(barrel(34),T=(38,6,0)).mesh(),x,40,0)
    return dict(exp=.3,sat=.95)
# ---------------- space
def craters(x,y,s,n=70,seed=1,lo=8,hi=60):
    r=rnd(seed);z=0*x
    for i in range(n): cx,cy=r.uniform(0,PW),r.uniform(y.min(),y.max());R=lo+(hi-lo)*r.rand()**3;d=np.abs(x-cx);d=np.minimum(d,PW-d);q=np.hypot(d,y-cy)/R;z=z+s*R*(np.where(q<1,(q*q-1)*.55,0)+.24*np.exp(-((q-1)/.24)**2))
    return z
def space_far():
    far('#20204c',150,2200,.62);citymats();lights('#fff4e4',4.2,62,24,'#4c4c90',.35);f=lambda x,y:ridged(x,y,520,7,14)*88*sstep(500,1300,y)+craters(x,y,.5,90,2,20,130)+y*.012;massif(['#8c88a0','#74708c'],f);r=rnd(3)
    for x,y,k in((250,300,.8),(900,520,.6),(1130,260,.5)): put(dome(120,int(x)).mesh(),x,y,f(A([x]),A([y]))[0],0,k)
def dome(R,seed):
    g=Geo();V,F=sphere(18);P=V.copy();P[:,2]=np.maximum(P[:,2],-.05);g.add(P*R*.86,F,'#9cc8e8','win' if 0 else 'domeg');n=12
    for i in range(n): a=i*pi/n;t=np.linspace(0,pi,30);g.add(*tube(np.c_[np.cos(t)*cos(a),np.cos(t)*sin(a),np.sin(t)]*R*.88,R*.012,5),'#c8ccd8','metal')
    for z in(.0,.35,.68): t=np.linspace(0,2*pi,60);q=sqrt_(1-z*z);g.add(*tube(np.c_[np.cos(t)*q,np.sin(t)*q,z+0*t]*R*.88,R*.014,5),'#c8ccd8','metal')
    g.add(*lathe([(-9,R*1.0),(R*.08,R*.98),(R*.12,R*.9)],40),'#a8a8b8','conc');g.add(*box((0,-R*.9,R*.14),(R*.4,R*.3,R*.36)),'#b4b4c4','conc');g.add(*box((0,-R*1.06,R*.13),(R*.2,2,R*.26)),'#40e0e8','win');[g.add(*box((cos(a)*R*.98,sin(a)*R*.98,R*.03),(R*.06,R*.05,R*.03),a),'#ffa040','win') for a in np.linspace(3.4,6,9)];return g
sqrt_=math.sqrt
_cm=citymats
def citymats(): _cm();mat('domeg',rough=.05,var=.1,bump=0,spec=.8,emit=.14,coat=1)
def dish(h):
    g=Geo();g.add(*lathe([(-5,9),(4,9),(6,3),(h*.8,2),(h*.8,.1)],10),'#a8a8b8','metal')
    for i in range(5): z=h*.12+i*h*.14;[g.add(*tube([(s*9*(1-z/h),0,z),(-s*9*(1-(z+h*.14)/h),0,z+h*.14)],.6,4),'#888898','metal') for s in(-1,1)]
    V,F=lathe([(0,.1),(1.5,9),(6,18),(13,25)],30);V=V@rot(.5,.9,0).T+A([0,0,h*.84]);g.add(V,F,'#e0e0ea','conc');g.add(*tube([A([0,0,h*.84]),A([0,0,h*.84])+rot(.5,.9,0)@A([0,0,20.])],.7,5),'#888898','metal');V,F=sphere(6);g.add(V*2.6+A([0,0,h*1.08]),F,'#ff3040','win');g.add(*tube([(0,0,h*.8),(0,0,h*1.06)],.7,5),'#888898','metal');return g
def space_mid():
    near('#1c1c44',120,800,.36);citymats();mat('cry',rough=.1,var=.35,ns=26,bump=.25,bs=9,coat=1,smooth=False,emit=.8);lights('#fff4e8',4.6,58,28,'#54549c',.45);f=front(lambda x,y:fbm(x,y,220,5,3)*14+craters(x,y,.5,60,5,10,60));ground(f,-140,460,'gd',lambda X,Y,Z:mixc(['#9c98ae'],[X*0]),1500,500)
    for x,y,k in((180,170,1.05),(610,200,.8),(1010,160,1.)): put(dome(118,int(x)).mesh(),x,y,0,0,k)
    D=dish(150).mesh();[put(D,x,y,0,a,k) for x,y,a,k in((395,90,.2,1.),(800,70,-.4,1.15),(1200,110,.3,.9))]
    for x,y,h,c in((55,50,80,'#d048c8'),(330,40,56,'#38d8c8'),(500,60,90,'#d048c8'),(735,40,60,'#38d8c8'),(890,50,74,'#8c60f0'),(1140,40,70,'#38d8c8')): put(crystal(h,int(x),col=c,n=7).mesh(),x,y,0);point(x,y-40,34,c,5e4,10)
    scatter(rocks('#8c88a0'),18,(-6,150),6,f,(.25,1.1))
Z={k:v for k,v in globals().items() if k.endswith(('_far','_mid','_sky'))}
