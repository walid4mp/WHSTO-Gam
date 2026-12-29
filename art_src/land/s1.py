from props3 import *
rnd=np.random.RandomState
def front(z=lambda x,y:0*x): return lambda x,y: z(x,y)*sstep(-10,60,y)-np.maximum(0,-y-20)*2.2
def slope(Z): gy,gx=np.gradient(Z);return np.hypot(gx,gy)
def tufts(f,G,rows=4,n=10,s=20,k=(.9,1.2),y0=-10,dy=55): [scatter(G,n,(y0+r*dy,y0+r*dy+22),s+r,f,k,jit=.14) for r in range(rows)]
def rocks(col='#807c74',m='rock',n=4,**k): return [G1(*rock(24,i,**k),col,m).mesh() for i in range(n)]
def massif(cols,f,y0=-30,y1=1900,snowline=None,m='mt',nx=1100,ny=700,lo=2.0,hi=4.5):
    def c(X,Y,Z):
        s=slope(Z);t=[sstep(lo,hi,s)]
        if snowline: t.append(sstep(snowline-30,snowline+40,Z+fbm(X,Y,120,3,77)*50)*(1-sstep(hi,hi*1.9,s)*.8))
        return mixc(cols[:len(t)+1],t)
    ground(f,y0,y1,m,c,nx,ny)
def far(hz,y0,y1,a,**k): reset(hz,y0,y1,a,**k);stdmats();mat('mt',world=True,rough=.95,var=.3,ns=60,bump=.8,bs=16);mat('gd',world=True,rough=.95,var=.3,ns=30,bump=.6,bs=6)
near=far
# ---------------- forest
def forest_far():
    far('#a9c9e6',150,2300,.86);lights('#ffefd2',4.4,55,40,'#9cc4f2',.95)
    f=lambda x,y:ridged(x,y,560,8,3)*230*sstep(1000,2000,y)+fbm(x,y,420,4,9)*60*sstep(0,200,y)+y*.012;massif(['#567a38','#7a7468','#eef2f8'],f,y1=2300,snowline=240)
    T=[pine(74,i,'#3c6640',dens=.6).mesh() for i in range(3)]+[broad(66,i,'#5f8a3a',n=2600,leaf=5.5,lv=4).mesh() for i in range(4)];r=rnd(5)
    for i in range(560): x=r.uniform(0,PW);y=r.uniform(20,1150);put(T[r.randint(7)],x,y,float(f(A([x]),A([y]))[0]),r.uniform(0,6),r.uniform(.7,1.25),margin=60)
def forest_mid():
    near('#a4c69a',90,900,.5);lights('#fff0cf',5,48,40,'#a4c8f0',1.0);f=front(lambda x,y:fbm(x,y,300,4,2)*22+y*.02)
    ground(f,-140,420,'gd',lambda X,Y,Z:mixc(['#4c7428','#5e4a30'],[sstep(.12,.5,fbm(X,Y,90,4,8))]))
    B=[broad(300,s,c,n=36000,leaf=6.4,trunk=.05).mesh() for s,c in((1,'#5a9430'),(4,'#6a9c36'),(7,'#4e8a30'))];S=[bush(36,i,'#548a30',fl=(['#e8e0f0','#d890c0'],None,['#f0d060'])[i]).mesh() for i in range(3)];Fr=[fern(32,i).mesh() for i in range(2)];G=[grass(seed=i,fl=['#ffffff','#f0d050','#c878d8'] if i==0 else None).mesh() for i in range(3)]
    for x,y,i,k in((70,90,0,1.05),(330,60,1,.86),(455,210,2,.95),(730,120,2,1.08),(930,230,0,.8),(1120,80,1,1.0)): put(B[i],x,y,float(f(A([x]),A([y]))[0]),x,k)
    scatter(S,11,(20,150),5,f,(.6,1.1));scatter(Fr,11,(5,70),6,f,(.6,1.1));scatter(rocks(),6,(20,120),7,f,(.4,1.0));tufts(f,G)
# ---------------- desert
def dunes(x,y,h=40,sc=520,s=0): w=perlin(x,y*1.6,sc,s);return (1-np.abs(w)*1.7)**1*h+perlin(x,y,sc/3,s+4)*h*.18
def desert_far():
    far('#efcf9c',300,3000,.72);mat('sand',world=True,rough=.95,var=.12,ns=50,bump=.35,bs=5);lights('#ffe2ac',4.8,62,34,'#c0c8dc',.75,low='#e0b888')
    f=lambda x,y:dunes(x,y,46,640,3)+y*.018+ridged(x,y,420,7,8)*150*sstep(2200,2700,y);ground(f,-40,2900,'sand',lambda X,Y,Z:mixc(['#d8a868','#a8683c'],[sstep(2300,2700,Y)*sstep(1.5,4,slope(Z))]),1000,800)
    for x,y,w in((235,820,390),(560,1500,300),(905,1050,330),(1130,1900,250)): put(pyramid(w,w*.63,'#d0a468',58).mesh(),x,y,f(A([x]),A([y]))[0]-14,.7)
def desert_mid():
    near('#ecc894',150,1300,.55);mat('sand',world=True,rough=.95,var=.12,ns=40,bump=.5,bs=4);mat('cact',rough=.6,var=.2,ns=14,bump=.2,bs=2,spec=.3);lights('#ffe4b0',5,58,36,'#c0cce0',.85,low='#e0b888')
    f=front(lambda x,y:dunes(x,y,30,430,5)*sstep(40,260,y)+np.sin((x*.9+perlin(x,y,120,3)*24)*2*pi/PW*92+y*.05)*.5+y*.02);ground(f,-140,700,'sand',lambda X,Y,Z:mixc(['#dcae70'],[X*0]),1500,460)
    C=[saguaro(170,i).mesh() for i in range(4)];R=rocks('#b0764a',sq=(1.2,1,.7));Dg=[grass(26,20,190,16,i,('#b89a58','#a08448','#c8ac68'),wd=.5,lean=.9).mesh() for i in range(3)]
    for x,y,i,k in((95,60,0,1.15),(262,150,1,.7),(560,50,2,.9),(790,190,3,.65),(985,70,1,1.2),(1190,140,0,.75)): put(C[i],x,y,float(f(A([x]),A([y]))[0]),0,k)
    scatter(R,9,(10,190),4,f,(.4,1.5));scatter(Dg,16,(0,160),6,f,(.7,1.3));put(rocks('#b4784c',n=1,seed=0)[0] if 0 else G1(*rock(70,9,40,sq=(1.5,1,.8)),'#b0744a','rock').mesh(),410,240,15)
# ---------------- swamp
def swamp_far():
    far('#a4b48c',40,1100,.88);lights('#e8ecb0',2.8,120,34,'#8cac98',.9);f=lambda x,y:fbm(x,y,400,4,2)*30+y*.01;massif(['#3e4e2c','#4a4030'],f,y1=1300,ny=300)
    T=[deadtree(230,i,'#4a443a',5).mesh() for i in range(3)]+[broad(230,i+5,'#5c6c38',n=9000,leaf=7,moss='#8c9468').mesh() for i in range(3)];r=rnd(3)
    for i in range(48): x=r.uniform(0,PW);y=60+(i/48)**1.3*1000;put(T[r.randint(6)],x,y,f(A([x]),A([y]))[0]-4,r.uniform(0,6),r.uniform(.7,1.15))
def swamp_mid():
    near('#8c9c70',60,700,.62);mat('water',world=True,rough=.06,var=.1,ns=60,bump=.12,bs=22,spec=.6,coat=.5);mat('sk',rough=.6,var=.2,ns=6,bump=.2,bs=2,sss=.2);mat('glow',rough=.35,var=.3,ns=5,bump=.1,bs=3,emit=.55,sss=.2);lights('#eef0b8',3.6,65,38,'#9cbca4',.95)
    f=front(lambda x,y:fbm(x,y,260,4,6)*30+3);ground(f,-140,500,'gd',lambda X,Y,Z:mixc(['#3a3420','#52622c'],[sstep(2,8,Z)]))
    V,F,*_=grid(-120,PW+120,4,16,470,4,lambda x,y:0*x);put(G1(V,F,'#28342a','water').mesh(),wrap=False)
    B=[broad(310,s,'#5c7034',bark='#453a2e',n=20000,leaf=7,gn=.28,trunk=.07,moss='#a0a878').mesh() for s in(11,14,17)];G=[grass(seed=i,cols=('#6c8434','#58702c','#7c8c40'),h=17).mesh() for i in range(3)];Re=[grass(50,30,130,58,i,('#7c8848','#6c7838'),wd=1.,lean=.35).mesh() for i in range(3)];Sh=[shroom(30,i,c).mesh() for i,c in enumerate(('#38c8b0','#d89c38','#b868d0','#38c8b0'))]
    for x,y,i,k in((90,60,0,.95),(420,120,1,1.05),(700,50,2,.85),(1010,100,0,1.1)): put(B[i],x,y,-2,x,k)
    scatter(Re,10,(20,190),3,None,(.7,1.2));scatter(Sh,15,(-6,40),8,f,(.5,1.25));tufts(f,G,2,9);scatter(rocks('#5c6048'),6,(10,90),9,f,(.4,.9))
# ---------------- ice
def ice_far():
    far('#c4daf0',250,2600,.75);mat('sn',world=True,rough=.6,var=.08,ns=50,bump=.35,bs=9,sss=.1);lights('#fff2dc',4.4,62,34,'#94bcf0',.95,low='#b8d0ec')
    f=lambda x,y:ridged(x,y,520,8,21)*330*sstep(300,1500,y)+fbm(x,y,300,4,5)*24+y*.012;massif(['#f0f5fb','#66748a','#ffffff'],f,m='sn',y1=2300,snowline=120,lo=3.2,hi=5.5)
    T=[pine(66,i,'#3a5f50',dens=.6).mesh() for i in range(3)];MAT['leaf'];r=rnd(8)
    for i in range(170): x=r.uniform(0,PW);y=r.uniform(20,520);put(T[r.randint(3)],x,y,float(f(A([x]),A([y]))[0]),0,r.uniform(.6,1.2),margin=60)
def snowleaf(): mat('leaf',rough=.6,var=0,bump=0,trans=.25,snow=.78,bs=30,spec=.3);mat('rock',rough=.9,var=.3,ns=14,bump=.8,bs=5,snow=.75)
def ice_mid():
    near('#c0d8f0',120,900,.5);snowleaf();mat('sn',world=True,rough=.55,var=.06,ns=40,bump=.35,bs=5,sss=.12);mat('cry',rough=.08,var=.25,ns=20,bump=.25,bs=9,sss=.25,coat=1,smooth=False,emit=.12);lights('#fff0d8',4.4,58,36,'#a0c4f4',1.0,low='#c8dcf4')
    f=front(lambda x,y:fbm(x,y,240,4,4)*26+y*.03+4);ground(f,-140,520,'sn',lambda X,Y,Z:mixc(['#eef4fc'],[X*0]))
    T=[pine(290,i,'#2f5a48',dens=1.15).mesh() for i in range(3)];C=[crystal(120,i,col='#78c0ec').mesh() for i in range(4)]
    for x,y,i,k in((60,70,0,1.05),(190,200,1,.8),(470,90,2,1.12),(660,230,0,.75),(860,60,1,.95),(985,160,2,1.1),(1200,240,0,.85)): put(T[i],x,y,float(f(A([x]),A([y]))[0]),x,k)
    for x,y,i,k in((330,40,0,1.),(385,90,1,.7),(745,30,2,.85),(1095,40,3,1.05),(1140,90,1,.6)): put(C[i],x,y,0,x*.1,k)
    scatter(rocks('#6c7888',sq=(1.2,1,.7)),10,(0,120),6,f,(.4,1.2))
Z={k:v for k,v in globals().items() if k.endswith(('_far','_mid'))}
