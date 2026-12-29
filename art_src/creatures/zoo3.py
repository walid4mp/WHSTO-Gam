from biped import *
from zoo2 import crown,flesh,CL,LT
FUR=dict(rough=.85,var=.35,bump=.4,sss=0)
def zombie(mum=False):
    b=Biped(L=34,T=32,B=12.6,lw=8.4,hw=6,al=17,fl=16,hs=1.0,neck=5);hc=b.hc;c='#7d8a68' if not mum else '#b9a67c'
    if mum:
        # bandages: thin raised bands that spiral around the body
        def wr(p): t=(p[...,2]*.42+p[...,1]*.10*np.sin(p[...,2]*.07)+p[...,0]*.12+1.2*vnoise(p*.05));u=t-np.floor(t);return -.55*np.clip(np.minimum(u,1-u)*9,0,1)+.2*fbm(p*.5)
        W=dict(rough=.92,var=.5,bump=.5,sss=0,bs=1.6,ns=.16)
        b.soft(b.torso(c)+b.neck(c,5)+b.arms(c,.3)+b.hands(c)+b.legs(c,.3)+b.feet(c),res=.7,k=2.4,disp=wr,**W)
        b.soft(at([E((-1,0,2.4),(10,8.4,9.2),c),E((3.4,0,-4.6),(6.8,6.4,6.6),c),E((8.6,0,-1.4),(2,1.6,2.4),c),E((8.4,0,1),(3,7,1.7),'#0e0a08',op='sub',k=.6),E((9.4,.6,-6),(1.6,2.8,.9),'#1a100c',op='sub',k=.6)],hc,1.08),res=.55,k=1.4,disp=wr,**W)
        b.soft(at(mir([E((7.6,3.2,1.0),1.15,'#ffb020')]),hc,1.08),res=.32,k=0,glow=2.2,sss=0,bump=0)
        b.soft([P([(-3,-4,86),(-13,-6,80),(-19,-8,66),(-20,-7,52)],[1.7,1.6,1.4,.6],c,'head')]+P([b.p['ha_r']+V(-1,0,0),b.p['ha_r']+V(-3,-1,-10),b.p['ha_r']+V(-1,0,-20)],[1.6,1.4,.6],c,'fa_r')+P([(-6,8,44),(-10,10,30),(-8,9,18)],[1.8,1.6,.5],c,'root'),res=.5,k=1,**W)
        b.soft([T((0,0,38),10.8,1.6,'#a8342a','root',sq=.95),E((11.4,0,38),(1.2,3,3),'#c8963a','root'),E((12.4,0,38),(1,1.4,1.4),'#1f8a8a','root')],res=.5,k=.5,rough=.5,sss=0)
    else:
        b.soft(b.neck(c,4.6)+b.arms(c)+b.hands(c,1.08,'#3a3428')+b.torso(c),**flesh(res=.7,k=2.2,bump=.6,disp=lambda p:.35*fbm(p*.4)))
        L=[E((-1.4,0,2.8),(10,8,9),c),E((3.6,0,-4.6),(6.4,6,6.8),c),C((6.4,-4,3.4),(6.4,4,3.4),1.7,1.7,c),P([(8,0,2),(10.2,0,-1.6)],[1.1,1.4],c)]+mir([E((5.4,5,-2.4),(2.8,2,2),c),E((8.2,3.3,.6),(2.4,2.5,2),'#2c2a22',op='sub',k=1),E((5.6,5.6,-5.4),(2.6,1.6,2.2),'#5a5a42',op='sub',k=1.2),E((-1.4,8.2,-.2),(2,1.1,3),c)])+[E((9.4,0,-6.6),(3,3.6,2.2),'#2a1210',op='sub',k=.7),E((2,6,7),(3.4,3,2),'#6a4438',op='paint',soft=2)]
        b.soft(at(L,hc,1.06),**flesh(res=.5,k=1.4,bump=.6,disp=lambda p:.3*fbm(p*.6)));b.soft(at(eye(7.0,3.3,.7,1.7,'#c8c49a','#d8d4b4'),hc,1.06),res=.32,k=0,glow=.2,**EYE)
        b.soft(at([E((8.4,i*1.35,-4.9),(.6,.6,1.0),'#c8b98a',k=.1) for i in(-2,-1,0,1,2)]+[E((8.2,i*1.35,-8.2),(.6,.6,.9),'#c8b98a',k=.1) for i in(-1.5,-.5,.5,1.5)],hc,1.06),res=.35,k=.1,rough=.4,sss=0)
        sh='#3f5674';b.soft(b.torso(sh,.8)+b.arms(sh,.9,upto=.25)+[E((12,-6,52),(6,3,6),None,op='sub',k=1),E((13,4,66),(6,5,7),None,op='sub',k=1),E((0,-12,40),(5,6,5),None,op='sub',k=1)]+[E((q[0],q[1],38),(2.6,2.6,5),None,op='sub',k=1) for q in ((11,4),(6,-10),(-4,11),(-10,-3))],disp=lambda q:.5*fbm(q*.3),res=.75,k=2.4,island=.05,**dict(CL,var=.7,ns=.12))
        pn='#3a3440';b.soft(b.legs(pn,1.0,upto=.8)+[E((0,0,34),(9.6,10.4,6),pn,'root'),E((8,-7,18),(5,4,3),None,op='sub',k=1)],disp=lambda q:.5*fbm(q*.3),res=.75,k=2.4,**dict(CL,var=.7));b.soft(b.feet('#1c1714',.6,sole='#0c0a08'),res=.6,k=1.2,**LT)
        b.soft(at([E((-3.4,0,6),(8.8,8.2,7.4),'#241c16')],hc,1.06),res=.7,k=1,rough=.9,bump=.6,sss=0,fur=dict(n=2600,l=4.5,w=.26,grav=.9,flow=(-.3,0,-1),mask=lambda q:((q[:,2]>hc[2]+2)&(q[:,0]<hc[0]+6))*1.0))
    def pose(f):
        o=b.pose(f,stride=9,lift=4 if not mum else 5,arm='reach',crouch=2.5,lean=7);p,w,s,h=cyc(f);o['head']=o['head']@RX(9+5*s_(p));o['chest']=o['chest']@RX(4*s_(p));return o
    return b,pose
def knight():
    b=Biped(L=36,T=33,B=15.5,lw=10,hw=6.6,al=17,fl=16,hs=1.0,neck=3);hc=b.hc;p=b.p;m='#5a5670';d='#2a2836';g='#b8862e'
    PLT=dict(rough=.3,Metallic=.95,var=.35,bump=.16,bs=.5,sss=0)
    b.soft(b.torso(d,.2)+b.arms(d,.2)+b.legs(d,.2)+b.neck(d,5)+b.hands(d,1.15),res=.8,k=2.4,rough=.7,bump=.6,bs=2.2,sss=0,Metallic=.5)
    b.soft([E((1,0,59),(12.8,15,13),m,'chest'),E((13,0,58),(2,1.2,11),'#6c6884','chest',k=2),T((0,0,44.4),11.4,1.6,m,'chest',sq=.86)]+[T((0,0,41-i*3.4),11.8+i*.9,1.5,m if i%2 else '#4a4660','root',sq=.9,k=.8) for i in range(3)]+mir([E((1,b.B+1.4,66),(8.4,8,6.6),m,'ua_l',k=.4),E((.6,b.B+3.6,62.6),(7,6.4,4.6),'#4a4660','ua_l',k=.4),T((1,b.B+1.6,62.4),7.6,.7,g,'ua_l',k=.3,sq=.96),C(p['fa_l']+V(0,.3,-2),p['ha_l']+V(0,0,2),6.2,5,m,'fa_l',k=.5),E(p['fa_l']+V(-1.6,1,0),(5,5,4.6),'#4a4660','fa_l',k=.5),C(p['fa_l']+V(-4,2,0),p['fa_l']+V(-9,4,2),1.6,.1,m,'fa_l',k=1)]),res=.7,k=1,**PLT)
    b.soft(mir([C(p['th_l']+V(1.4,1,-3),p['sh_l']+V(.6,.4,4),7.4,6,m,'th_l'),E(p['sh_l']+V(2,0,0),(5.4,5.6,5),'#6c6884','sh_l',k=.4),C(p['sh_l']+V(4,0,1),p['sh_l']+V(8.4,0,3),1.8,.1,m,'sh_l',k=.8),C(p['sh_l']+V(.6,0,-3),p['ft_l']+V(0,0,2),6,5.2,m,'sh_l',k=.5),E(p['ft_l']+V(3.4,0,-1.8),(9,5,3.6),m,'ft_l',k=.6),T(p['ft_l']+V(0,0,2.6),5.4,.8,g,'sh_l',k=.2)]),res=.7,k=.8,**PLT)
    H=[E((-.4,0,2),(10.8,9.4,11.6),m),E((4.6,0,-5.4),(7,7,6.4),m),C((-7,0,12),(9.6,0,8.6),1.2,1.1,g,k=.5),C((9.4,0,9),(11.6,0,-3),1.1,1.2,g,k=.5),B((12,0,1),(7,7.4,1.0),.4,'#060408',op='sub',k=.3)]+[B((12,s*(1.6+i*1.7),-6),(5,.42,2.2),.3,'#060408',op='sub',k=.2) for s in(-1,1) for i in range(3)]
    b.soft(at(H,hc,1.02),res=.45,k=1,**PLT);b.soft(at(mir([E((9.6,3,1),(.9,1.5,.7),'#ff2a5a')]),hc,1.02),res=.3,k=0,glow=4,sss=0,bump=0)
    b.soft(at([P([(-2,0,13),(-8,0,20),(-17,0,18),(-22,0,8)],[2.2,3.6,3.6,1],'#6a1230')],hc,1.02),res=.8,k=3,rough=.9,bump=.4,sss=0,fur=dict(n=3000,l=6,w=.3,grav=1.1))
    b.soft([T((0,0,40),12.4,1.5,'#1c130e','root',sq=.92),E((13,0,40),(1.3,3.2,3.2),g,'root')],res=.5,k=.4,rough=.35,Metallic=.7,sss=0);b.cape('#5a1230',54);b.hold(w_sword,'ha_r',p['ha_r']+V(.6,0,-4),None,1.1)
    return b,lambda f:b.pose(f,stride=13,lift=7,crouch=2,lean=4,rest=(17,-17,46))
def yeti(boss=False):
    k=1.08 if boss else 1;b=Biped(L=25*k,T=38*k,B=21*k,lw=15*k,hw=9*k,al=20*k,fl=20*k,hs=1.05,neck=-2);hc=b.hc+V(5,0,0);c='#f4f8fb';sk='#5f7a92'
    def msk(q): return 1.0*~((q[:,0]>14)&(np.abs(q[:,1])<11)&(q[:,2]>b.L+8)&(q[:,2]<b.z-6)&False)
    b.soft(b.torso(c,belly=4)+b.neck(c,9)+b.arms(c)+b.legs(c,r=1.0),res=1.2,k=4,fur=dict(tint=1.25,n=36000 if boss else 28000,l=6.4,w=.27,grav=.85,flow=(-.35,0,-1),mask=lambda q:1.0-((q[:,0]>15)&(np.abs(q[:,1])<9)&(q[:,2]>b.L+16)&(q[:,2]<b.z-9))*.75),disp=lambda p:.8*fbm(p*.15),**FUR)
    b.soft(b.hands(sk,1.15,'#1c2028')+b.feet(sk,claw='#1c2028',r=1.02),**flesh(res=.8,k=1.8,bump=.6))
    b.soft(at(h_yeti(c,sk),hc,1.14),fur=dict(n=9000,l=4.6,w=.25,grav=.5,flow=(-.8,0,-.6),mask=lambda q:((q[:,0]<hc[0]+6.2)|(q[:,2]>hc[2]+8))*1.0),**flesh(res=.6,k=2,bump=.5))
    b.soft(at(mir([C((13,2.9,-7.4),(13.6,3.2,-3.6),.9,.1,'#f0ead8'),C((13.4,1,-5),(13.6,1,-7),.55,.2,'#f0ead8')])+([] if not boss else []),hc,1.14),res=.35,k=.2,rough=.25,sss=0,bump=0);b.soft(at(eye(9.4,3.1,1.0,1.5,'#38b8f0','#dfe8ee'),hc,1.14),res=.3,k=0,glow=.4,**EYE)
    if boss:
        b.soft(at(mir([P([(-1,8,8),(-3,15,12),(1,20,19),(6,20,25)],[3.4,2.9,2,.2],'#3a4450')]),hc,1.14),res=.6,k=.6,rough=.35,bump=.5,sss=0,disp=lambda p:.25*np.sin(p[...,2]*2.2))
        b.soft([T((4,0,b.L+6),20,2.2,'#3a2618','root')]+[E((4+20*c_(a),20*s_(a),b.L+3),(2.6,2.6,3.2),'#ddd2b4','root',k=.2) for a in(-1.1,-.55,0,.55,1.1,-1.65)],res=.7,k=.6,**LT)
    return b,lambda f:b.pose(f,stride=12,lift=7,arm='punch',crouch=3,lean=12,rest=(9,-32,-70),wind=(-8,22,70),hit=(38,-12,-30),off=(8,0,8) if boss else None)
def monkey():
    b=Biped(L=19,T=27,B=11.5,lw=7.6,hw=5.4,al=16,fl=16,hs=1.0,neck=1);hc=b.hc+V(3,0,0);c='#5a3820';f='#b98a62'
    tl=[(-7,0,22),(-16,0,18),(-26,0,22),(-32,0,34),(-28,0,46),(-20,0,47),(-18,0,41)]
    for i in range(6): b.rig.b[f't{i}']=('root' if i==0 else f't{i-1}',V(*tl[i]))
    b.soft(b.torso(c,belly=2)+b.neck(c,5)+b.arms(c)+b.legs(c)+P(tl,[3,2.8,2.5,2.2,1.9,1.6,1.2],c,[f't{i}' for i in range(6)])+[E((9,0,34),(5,6.5,10),f,'root',op='paint',soft=2)],res=.85,k=3,fur=dict(n=19000,l=3.6,w=.22,grav=.8),**FUR)
    b.soft(b.hands('#3a2620',1.2)+b.feet('#3a2620',r=1.1),**flesh(res=.65,k=1.4))
    H=[E((-1,0,2),(9.6,8.8,9.2),c),E((5,0,-.6),(5.6,6.8,6.4),f),E((9,0,-4.4),(5,5.4,3.9),f),C((8,-3.6,3.6),(8,3.6,3.6),1.7,1.7,'#7a5238'),E((12.6,1.1,-2.6),(1,.6,.6),'#2a1a14',op='sub',k=.3),E((12.6,-1.1,-2.6),(1,.6,.6),'#2a1a14',op='sub',k=.3),E((13,0,-6),(3.6,4.4,1.2),'#3a1214',op='sub',k=.6)]+mir([E((-1.6,9.8,.6),(1.8,3.4,4),f),E((-.2,10.6,.6),(1.4,2,2.6),'#8a5a44',op='sub',k=.8),E((9.2,2.8,1),(2,1.9,1.5),'#4a3020',op='sub',k=.7)])
    b.soft(at(H,hc,1.12),fur=dict(n=5200,l=3.0,w=.2,grav=.4,flow=(-1,0,0),mask=lambda q:((q[:,0]<hc[0]+4.6)&(np.abs(q[:,1])<9.4))*1.0),**flesh(res=.5,k=1.5))
    b.soft(at(eye(8.6,2.8,1,1.55,'#6a3a10','#e8dcc8'),hc,1.12),res=.3,k=0,**EYE);b.soft(at(mir([C((13,2.6,-6.8),(13.3,2.7,-4.4),.6,.1,'#f0e8d4')])+[E((13,i*1.0,-5.1),(.5,.5,.7),'#f0e8d4',k=.1) for i in(-1.5,-.5,.5,1.5)],hc,1.12),res=.3,k=.1,rough=.3,sss=0);b.tool(club,.8)
    def pose(f):
        o=b.pose(f,stride=11,lift=7,crouch=3,lean=13,rest=(15,-15,46));p=cyc(f)[0]
        for i in range(6): o[f't{i}']=RY(5*s_(p-i*.8))@RZ(6*c_(p-i*.6))
        return o
    return b,pose
def mole(boss=False):
    k=1.12 if boss else 1;b=Biped(L=20*k,T=36*k,B=15.5*k,lw=10*k,hw=7*k,al=15*k,fl=14*k,hs=1.1,neck=0);hc=b.hc+V(4,0,-1);c='#4a3a34';n='#d08478'
    b.soft(b.torso(c,belly=4)+b.neck(c,9)+b.arms(c,r=1.05),res=1,k=4,fur=dict(n=21000,l=2.8,w=.2,grav=.9),**FUR)
    b.soft(b.hands(n,1.5,'#e8d8c0'),**flesh(res=.6,k=1.4));b.soft(b.feet('#241a14',.9,top=.6,sole='#0c0a08'),res=.65,k=1.2,**LT)
    b.soft(at([E((-1,0,0),(10,9.6,9.6),c),P([(4,0,-1),(11,0,-3.4),(17,0,-3.6)],[7.6,4.8,3],c),E((20,0,-3.4),(3,3,2.6),n),E((13,0,-7.4),(6,3.4,1.0),'#5a1c20',op='sub',k=.8)]+[E((22,s*1.2,-3.6),(1,.6,.6),'#4a1c1c',op='sub',k=.3) for s in(-1,1)],hc,1.08),fur=dict(n=7000,l=2.4,w=.18,grav=.5,flow=(-1,0,-.3),mask=lambda q:(q[:,0]<hc[0]+16)*1.0),**flesh(res=.55,k=2))
    b.soft(at([B((11.4,.9*s,-7.6),(1.1,.75,1.9),.3,'#f0e6cc') for s in(-1,1)],hc,1.08),res=.3,k=0,rough=.25,sss=0,bump=0)
    if boss:
        b.soft(at([C((8.2,-6.6,3),(8.2,6.6,3),.5,.5,'#c8963a')]+mir([T((9.6,3.6,2.4),2.9,.6,'#c8963a',R=RY(80)@RZ(0))]),hc,1.08),res=.3,k=.2,rough=.25,Metallic=1,sss=0);b.soft(at(mir([E((9.4,3.6,2.4),(1,2.5,2.5),'#0c0c12')]),hc,1.08),res=.3,k=0,rough=.04,sss=0,Coat_Weight=1)
        b.hold(crown(),'head',hc+V(-1.5,0,9),RY(6),1.18);b.cape('#5a2a80',46);co='#5a2f86'
        b.soft(mir([E((-1,b.B+1,b.z-3),(9,8,5.6),'#d8d2c4','chest')])+[E((-5,0,b.z),(9,15,5.4),'#d8d2c4','chest')],res=.9,k=3,fur=dict(n=9000,l=3.6,w=.24,grav=.5),**FUR)
    else:
        b.soft(at(mir([E((8.6,3.8,1.6),1.35,'#0a0808')]),hc,1.08),res=.3,k=0,**EYE);co='#2f4666'
        Y='#d8a41c';b.soft(at([E((-1.4,0,5),(11.8,11.2,9),Y),B((0,0,-5.6),(24,24,9),1,None,op='sub',k=.5),E((1,0,3.6),(15,13,1.4),Y,k=1),C((-10,0,8),(8,0,10),1.3,1.3,Y,k=1.6)],hc,1.08),res=.55,k=1,rough=.3,var=.35,bump=.2,sss=0,Coat_Weight=.4)
        b.soft(at([C((9.4,0,8.4),(13,0,8.8),3,3.4,'#50555e')],hc,1.08),res=.4,k=.3,rough=.3,Metallic=1,sss=0);b.soft(at([E((13.4,0,8.9),(1.2,2.9,2.9),'#ffe9a0')],hc,1.08),res=.35,k=0,glow=5,sss=0,bump=0)
    L=b.L;b.soft(b.legs(co,1.2)+[E((2,0,L+5),(15*k,15*k,11*k),co,'root'),E((12*k,0,L+20*k),(4,8,9),co,'chest')]+mir([C((13*k,6,L+26*k),(1,8,b.z-1),1.6,1.6,co,'chest'),C((1,8,b.z-1),(-11,6,L+16*k),1.6,1.6,co,'chest')]),res=.85,k=2.4,disp=lambda q:.45*fbm(q*.3),**CL)
    b.soft(mir([E((14.6*k,6,L+25*k),(1.2,1.8,1.8),'#c8963a','chest')])+[T((2,0,L+7),16*k,1.6,'#20140d','root')],res=.5,k=.3,rough=.4,Metallic=.6,sss=0);b.hold(pick,'ha_r',b.p['ha_r']+V(.6,0,-4),None,1.05*k)
    return b,lambda f:b.pose(f,stride=10,lift=6,crouch=2,lean=8,rest=(18,-14,48),wind=(-10,16,125))
def alien(kind='alien'):
    br=kind=='brute';bo=kind=='boss';hue={'alien':'#5f9a72','brute':'#7a4a94','boss':'#4f9088'}[kind];dk={'alien':'#2f5a44','brute':'#432654','boss':'#20504e'}[kind]
    b=Biped(L=33,T=37,B=19,lw=13,hw=8.4,al=18,fl=17,hs=1.0,neck=1) if br else Biped(L=32,T=29,B=11.6 if not bo else 14,lw=7 if not bo else 8.4,hw=5.4,al=17,fl=17,hs=1.08 if not bo else 1.15,neck=5);hc=b.hc+V(3 if br else 0,0,0);z=b.z;L=b.L
    sk=flesh(rough=.3,var=.45,bump=.3,sss=.2,Coat_Weight=.4,ns=.12)
    b.soft(b.torso(hue)+b.neck(hue,7 if br else 3.6)+b.arms(hue)+b.hands(hue,1.15,dk),res=.8,k=2.6,**sk)
    if br:
        H=[E((-1,0,1),(9.6,9,9),hue),E((5,0,-5),(8,8.4,6),hue),C((6,-5,4.4),(6,5,4.4),2.4,2.4,dk),E((12,0,-6),(4,6.4,2.2),'#2a0a24',op='sub',k=.7)]+mir([E((9,3.6,1),(2.2,2.2,1.6),'#1c0a22',op='sub',k=.8),P([(-3,7,6),(-9,11,10),(-15,12,8)],[3,2.2,.3],dk),C((3,9,-8),(6,10,-15),2.0,.7,hue),C((8,6.4,-10),(11,6.6,-17),1.8,.6,hue)])
        b.soft(at(H,hc,1.1),res=.6,k=1.8,**sk);b.soft(at(mir([C((13,3.6,-8),(13.4,3.8,-4.6),1,.1,'#e6dcc0'),C((13,1.2,-4.2),(13.2,1.2,-7),.8,.1,'#e6dcc0')]),hc,1.1),res=.35,k=.1,rough=.3,sss=0);b.soft(at(mir([E((8.2,3.6,1.1),1.6,'#ffd820')])+[E((8.6,0,5.4),1.3,'#ffd820')],hc,1.1),res=.3,k=0,glow=1.2,**EYE)
    else:
        H=[E((-2.4,0,5),(12.4,10.6,11),hue),E((3.6,0,-5),(6.4,5.6,7),hue),E((9.4,0,-7.6),(1.4,2.4,.6),'#1c2a22',op='sub',k=.4),E((-2,0,15),(9,1.4,2),dk,op='paint',soft=2)]+mir([E((8.4,4.8,1),(3.6,4,4),dk,op='sub',k=1),E((9.2,.8,-3),(1,.4,.6),'#1c2a22',op='sub',k=.2)])
        b.soft(at(H,hc,1.0),res=.55,k=2.4,**sk);b.soft(at(mir([E((6.2,5.0,1.2),(3.7,2.7,4.3),'#040406',R=RZ(28)@RX(-22))]),hc,1.0),res=.35,k=0,rough=.03,sss=0,var=0,bump=0,Coat_Weight=1)
        b.soft(at(mir([P([(-2,4,14.4),(-1,6,21),(3,7.4,25)],[.9,.7,.6],hue)]),hc,1.0),res=.4,k=.5,**sk);b.soft(at(mir([E((3.6,7.6,26),1.7,'#a0ff50' if not bo else '#ff50d0')]),hc,1.0),res=.35,k=0,glow=3,sss=0,bump=0)
    st={'alien':'#3c4a78','brute':'#2c3850','boss':'#4a2a7a'}[kind];mt=dict(rough=.3,Metallic=.85,var=.3,bump=.12,sss=0)
    b.soft(b.torso(st,.8)+b.legs(st,.9)+[B((0,0,z+3),(12,9,6),3,None,op='sub',k=1)],res=.75,k=2.4,rough=.5,var=.25,bump=.5,bs=1.6,sss=0)
    a='#aab4c8' if not bo else '#c8963a';b.soft([E((b.B*.72,0,z-9),(3.4,b.B*.5,5.4),a,'chest'),T((0,0,L+3),b.B*.84+1.6,1.6,a,'root',sq=.94)]+mir([E((0,b.B+1,z-3),(b.lw*.86,b.lw*.8,b.lw*.6),a,'ua_l'),C(b.p['fa_l']+V(0,0,-3),b.p['ha_l']+V(0,0,3),b.lw*.66,b.lw*.56,a,'fa_l'),E(b.p['sh_l']+V(1.4,0,0),(b.lw*.6,b.lw*.62,b.lw*.55),a,'sh_l')]),res=.6,k=.8,**mt);b.soft(b.feet(a,.9,top=.6),res=.6,k=1,**mt)
    b.soft([E((b.B*.72+3.2,0,z-9),(1.2,2.6,2.6),'#30e8ff' if not bo else '#ff50d0','chest')],res=.3,k=0,glow=4,sss=0,bump=0)
    if bo:
        b.cape('#5a1a6a',50);b.hold(crown(m='steel',gem='#ff40c8'),'head',hc+V(-2.4,0,13.4),RY(4),1.15);b.hold(w_plasma,'ha_r',b.p['ha_r']+V(.6,0,-4),None,.95)
    elif br: b.hold(w_axe,'ha_r',b.p['ha_r']+V(.6,0,-4),None,1.1)
    else: b.hold(w_laser,'ha_r',b.p['ha_r']+V(.6,0,-4),None,.78)
    return b,(lambda f:b.pose(f,stride=12,lift=8,arm='swing' if br else 'aim',crouch=2,lean=8 if br else 3,rest=(19,-17,46),wind=(-13,17,128),hit=(31,-10,-24)))
Z={'m_zombie':zombie,'m_mummy':lambda:zombie(True),'m_knight':knight,'m_yeti':yeti,'b_yeti':lambda:yeti(True),'m_monkey':monkey,'m_mole':mole,'b_mole':lambda:mole(True),'m_alien':alien,'m_brute':lambda:alien('brute'),'b_alien':lambda:alien('boss')}
