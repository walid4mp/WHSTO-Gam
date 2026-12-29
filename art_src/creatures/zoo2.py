from biped import *
def crown(sc=1,m='gold',gem='#e02038'):
    def f():
        g=M(m,'#e2a93a');pts=[]
        bm=bmesh.new();n=40;a=[];b=[];r=8.4
        for i in range(n): q=i/n*2*math.pi;t=(i%8)/8;h=4.2+5.4*max(0,1-abs(t-.5)*3.2);a.append((r*math.cos(q),r*math.sin(q),0));b.append((r*1.12*math.cos(q),r*1.12*math.sin(q),h))
        A=[bm.verts.new(v) for v in a];Q=[bm.verts.new(v) for v in b]
        for i in range(n): bm.faces.new((A[i],A[(i+1)%n],Q[(i+1)%n],Q[i]))
        o=fin(bm,g);q=o.modifiers.new('s','SOLIDIFY');q.thickness=1.1
        lathe([(-.6,8.2),(-.6,9.2),(1.8,9.4),(1.8,8.4)],g,'Z')
        for i in range(5): q=(i+.5)*2*math.pi/5;ball((9.5*math.cos(q),9.5*math.sin(q),10.2),1.1,g);ball((9.2*math.cos(q),9.2*math.sin(q),2.6),1.3,M('glass',gem))
    return f
def flesh(**o): return dict(dict(rough=.46,var=.4,bump=.5,sss=.14,bs=1.3),**o)
CL=dict(rough=.88,var=.4,bump=.35,sss=0,bs=.9);LT=dict(rough=.55,var=.45,bump=.5,sss=0,bs=1.2)
def goblin():
    b=Biped(L=23,T=25,B=11.5,lw=7.4,hw=5.6,al=15,fl=14,hs=1.05,neck=3);c='#52693a';hc=b.hc
    b.soft(b.torso(c,belly=2.2)+b.neck(c,4)+b.arms(c)+b.legs(c)+b.hands(c,1.15,'#2c2418')+b.feet(c,claw='#2c2418',r=1.1),**flesh(res=.85,k=2.2,disp=lambda p:.35*fbm(p*.35)))
    b.soft(at(h_goblin(),hc,1.12),**flesh(res=.6,k=1.8,disp=lambda p:.25*fbm(p*.6)));b.soft(at(h_goblin_x(),hc,1.12),res=.4,k=.2,rough=.3,bump=.1);b.soft(at(eye(7.9,3.7,1.0,2.3,'#ffcf20','#d8c860',True),hc,1.12),res=.35,k=0,glow=.15,**EYE)
    v='#6b4528';b.soft(b.torso(v,.9,belly=2.2,bot='#4a2f1c')+[E((14,0,37),(9,3.2,14),None,op='sub',k=1),B((0,0,49),(16,20,3),1,None,op='sub',k=1)]+[E((0,s*11,20),(8,7,8),'#4a2f1c','root') for s in()]+mir([C((0,5.6,23),(1,6,15),5.6,5.8,'#4a2f1c','th_l')]),disp=lambda p:.4*fbm(p*.5),res=.8,k=2,**LT)
    b.soft([T((1.6,0,25),9.4,1.5,'#2e1c12','root',sq=.95)]+[E((11.6,0,25),(1.2,2.6,2.6),'#b8904a','root')],res=.6,k=.5,**LT);b.tool(club,.78)
    return b,lambda f:b.pose(f,stride=11,lift=7,crouch=3,lean=9,rest=(15,-15,48))
def orc(boss=False):
    b=Biped(L=31,T=37,B=19.5,lw=13.5,hw=8.5,al=18,fl=17,hs=1.0,neck=1);c='#43593a';hc=b.hc+V(3,0,0)
    b.soft(b.torso(c,belly=4)+b.neck(c,8)+b.arms(c)+b.hands(c,1.05,'#2c2418')+[E((14,0,52),(2,.7,9),'#35482a',op='paint',soft=2),E((16,-5,63),(3,7,.7),'#8a5a4a',op='paint',soft=1,b='chest',R=RX(35))],**flesh(res=1.0,k=3.2,disp=lambda p:.5*fbm(p*.25)))
    b.soft(at(h_orc(),hc,1.12),**flesh(res=.65,k=1.8,disp=lambda p:.3*fbm(p*.5)));b.soft(at(h_orc_x(),hc,1.12),res=.4,k=.3,rough=.35,bump=.2);b.soft(at(eye(8.0,3.6,1.6,1.8,'#e03a18','#e0c890'),hc,1.12),res=.35,k=0,**EYE)
    pn='#5a2a20' if boss else '#4a3626';b.soft(b.legs(pn,1.2)+[E((0,0,30),(15,16.5,9),pn,'root')],res=1,k=3,disp=lambda p:.5*fbm(p*.3),**CL);b.soft(b.feet('#2e2018',1,top=.75,sole='#15100c'),res=.8,k=1.5,**LT)
    b.soft([T((3,0,35),17.4,2.6,'#2a1a10','root',sq=.97),E((20.2,0,35),(1.8,5,5),'#b08a4a' if boss else '#77736c','root',k=.4)]+P([(9,14,66),(17,4,55),(15,-9,44),(2,-19,37)],[2,2,2,2],'#2a1a10','chest'),res=.75,k=.8,**LT)
    fur='#5a4028' if not boss else '#3a2a20';b.soft(mir([E((-1,16.5,66),(9,8.5,6),fur,'chest')])+[E((-7,0,68),(8,17,6),fur,'chest')],res=1,k=3,rough=.9,var=.4,bump=.5,sss=0,fur=dict(n=9000,l=6.5,w=.3,grav=.8))
    if boss:
        b.cape('#8a1a20',52);b.hold(crown(),'head',hc+V(-1.5,0,10.6),RY(4),1.08);b.hold(w_axe,'ha_r',b.p['ha_r']+V(.6,0,-4),None,1.25)
    else:
        b.soft(at([E((-1,0,5),(10.6,9.8,8),'#50545c'),B((0,0,-4),(20,20,7),1,None,op='sub',k=.5),T((-1,0,3.4),10.2,1.1,'#8a7a50')]+mir([P([(0,9.5,8),(1,15,11),(5,17,17)],[2.6,2.1,.2],'#d8caa0')]),hc,1.12),res=.7,k=.6,rough=.4,sss=0,Metallic=.7,bump=.35);b.tool(w_axe,1.0)
    return b,lambda f:b.pose(f,stride=13,lift=7,crouch=2,lean=8,rest=(19,-17,46),wind=(-13,17,128),hit=(31,-10,-24))
def skel(boss=False,bow=False):
    k=1.12 if boss else 1;b=Biped(L=34*k,T=31*k,B=12.5*k,lw=5*k,hw=5.4,al=17*k,fl=16*k,hs=1.0,neck=5);c='#d8cbab';p=b.p;z=b.z;L=b.L;hc=b.hc;w=1.75*k;o=[]
    for i in range(9): zz=L+2+i*(z-L)/8;o+=[E((-2.4+1.6*s_(i*.6),0,zz),(2.1,2.4,1.5),c,'root' if i<4 else 'chest',k=.6),C((-3,0,zz),(-6,0,zz-1),.9,.5,c,'root' if i<4 else 'chest',k=.6)]
    for i in range(6): zz=z-4-i*4.0*k;rr=(8.4+[0,2,3,3.2,2.6,1.4][i])*k;o+=[T((1.6,0,zz),rr*.86,.95*k,c,'chest',R=RY(-14),sq=.86,k=.5)]
    o+=[C((9.0*k,0,z-5),(9.6*k,0,z-19*k),1.5,1.2,c,'chest')]+mir([C((8,1.5,z-3),(0,b.B,z-3),1.2,1.4,c,'chest'),E((-5,7,z-9),(1.2,4.4,6),c,'chest'),E((-1,5.4,L+1),(3.4,4.8,5.4),c,'root'),E((1.4,5.6,L-1),(2.6,1.8,2),None,op='sub',k=.8)])
    def bone(a,e,bn,r=w): return [C(a,e,r*.8,r*.72,c,bn,k=.8),E(a,(r*1.35,r*1.5,r*1.2),c,bn,k=1.2),E(e,(r*1.35,r*1.6,r*1.2),c,bn,k=1.2)]
    o+=mir(bone(p['ua_l'],p['fa_l'],'ua_l')+[bone(p['fa_l']+V(0,d,0),p['ha_l']+V(0,d*.9,0),'fa_l',w*.66) for d in(-1.2,1.2)]+bone(p['th_l'],p['sh_l'],'th_l',w*1.2)+bone(p['sh_l'],p['ft_l'],'sh_l',w*1.05)+[C(p['sh_l']+V(-1,1.6,-2),p['ft_l']+V(-.5,1.4,1),.8,.7,c,'sh_l')])
    for i in(-1,0,1): o+=mir(P([p['ft_l']+V(0,i*.8,-.6),p['ft_l']+V(5,i*1.7,-2.4),p['ft_l']+V(9.4,i*2.2,-3.6)],[1.4,.95,.7],c,'ft_l',k=.4))
    o+=mir([E(p['ft_l']+V(-2.6,0,-1.8),(2.2,1.6,2),c,'ft_l')])+b.hands(c,1.05)
    B_=dict(rough=.5,var=.45,bump=.55,bs=1.4,sss=.08);b.soft(o,res=.62,k=1,disp=lambda q:.2*fbm(q*.5),**B_);b.soft(at(h_skull(),hc,1.08),res=.5,k=1.2,disp=lambda q:.15*fbm(q*.5),**B_);b.rig.b['jaw']=('head',hc+V(-1,0,-4));b.soft(at(h_jaw(),hc,1.08,'jaw'),res=.5,k=.8,**B_)
    b.soft(at(mir([E((8,3.7,.9),1.0,'#20c8ff' if not bow else '#ff5a20')]),hc,1.08),res=.35,k=0,glow=1.6,sss=0,bump=0)
    cl='#4a2a80' if boss else '#6a2430' if bow else '#2f3e78'
    b.soft([E((0,0,L-1),(8.4,8.6,5.4),cl,'root')]+mir([C((0,4.4,L-1),(3,5,L-13),5.4,6.4,cl,'th_l')])+[E((0,0,L-14),(5,20,5),None,op='sub',k=1),E((4,3,L-20),(12,3,9),None,op='sub',k=1),E((2,-6,L-21),(12,2,8),None,op='sub',k=1)],res=.7,k=2.4,disp=lambda q:.5*fbm(q*.4),**CL);b.soft([T((0,0,L+3),8.6,1.2,'#2a1a10','root',sq=.95),E((9.4,0,L+3),(1.1,2.2,2.2),'#a8823c','root')],res=.5,k=.5,**LT)
    if boss:
        b.cape('#43207a',50);b.hold(crown(gem='#40c0ff'),'head',hc+V(-1.6,0,10),RY(4),1.05);A=M('gold','#c8963a')
        b.soft(mir([E((0,b.B+1,z-2),(6.6,6.4,5),'#c8963a','ua_l'),T((0,b.B+1.5,z-4.6),6,.9,'#7a5a20','ua_l')]),res=.6,k=.6,rough=.32,Metallic=1,sss=0,bump=.2);b.hold(w_sword,'ha_r',b.p['ha_r']+V(.5,0,-4),None,1.2)
    elif bow:
        b.soft(at([E((-1.2,0,4.4),(11,9.4,8.6),'#3a2a24'),B((0,0,-4.6),(20,20,7),1,None,op='sub',k=.5),T((-1.2,0,2.6),10.6,.9,'#6a5038')],hc,1.08),res=.6,k=.6,**LT);b.tool(w_bow,1.05)
        b.soft([C((-9,4,z-16),(-9,-6,z+6),3.4,3.8,'#4a2d1e','chest')]+[C((-9,-6+i*1.2-1,z+6),(-9.4,-8.6+i*1.2-1,z+14),.5,.5,'#c8a868','chest',k=.1) for i in(-1,0,1)]+[E((-9.4,-8.8+i*1.2-1,z+14),(1.6,.5,2.6),'#c02a30','chest',k=.1) for i in(-1,0,1)],res=.6,k=.5,**LT)
    else:
        b.tool(cutlass,.95);b.soft([E(p['fa_l']+V(4,2,-7),(1.6,8.4,8.4),'#5a3a22','fa_l'),T(p['fa_l']+V(4,2,-7),8.2,1,'#80868f','fa_l',R=RY(90)),E(p['fa_l']+V(5.6,2,-7),(1.6,2.6,2.6),'#80868f','fa_l')],res=.6,k=.4,**LT)
    def pose(f):
        o=b.pose(f,stride=13,lift=8,arm='aim' if bow else 'swing',crouch=2,lean=4,rest=(15,-18,42));p_,w_,st,h=cyc(f);o['jaw']=RY(-6-14*w_-10*st-12*h-(3*abs(s_(p_*2)) if f<10 else 0));return o
    return b,pose
def pirate(gun=False,cap=False):
    b=Biped(L=35,T=32,B=14 if cap else 12.6,lw=8.6,hw=6,al=17,fl=16,hs=.98,neck=4);c='#b87e58' if not gun else '#8a5a3c';hc=b.hc
    b.soft(b.torso(c)+b.neck(c,4.4)+b.arms(c)+b.hands(c),**flesh(res=.75,k=2.4,bump=.3))
    b.soft(at(h_man(c,beard='#1a1110' if cap else '#3a2416' if not gun else '#17100e',brow='#120b08'),hc,1.06),**flesh(res=.5,k=1.4,bump=.3,disp=lambda q:.15*fbm(q*.7)*(q[...,0]>5)));b.soft(at(eye(7.4,3.2,1.0,1.75,'#5a3a1c','#ece4d8'),hc,1.06),res=.32,k=0,**EYE)
    if cap:
        co='#7a1620';tr='#c8963a'
        b.soft(b.torso('#e4dccb',.5),res=.8,k=2.4,**CL)
        b.soft(b.arms(co,1.3,upto=.7),res=.8,k=2.4,ws=2,disp=lambda q:.4*fbm(q*.25),**CL);b.soft(b.torso(co,1.5)+[C((-1,0,36),(-4,0,19),11.5,14.5,co,'root',k=4),C((12,0,66),(17,0,18),4.6,7.5,None,op='sub',k=1),E((-2,0,5),(40,40,13),None,op='sub',k=1)]+mir([T(b.p['ha_l']+(b.p['fa_l']-b.p['ha_l'])*.35,5.2,1.6,tr,'fa_l',k=.6),E((0,13.6,66.5),(6.4,6,2.4),tr,'ua_l',k=.6)]),island=.03,disp=lambda q:.5*fbm(q*.22),res=.85,k=2.6,ws=2,**CL)
        b.soft(mir([E((12.2-i*.3,5.6+i*.2,63-i*6.2),1.25,tr,'chest' if i<3 else 'root',k=0) for i in range(5)])+[T((0,0,37),13,1.9,'#2a1a10','root',sq=.95),E((13.6,0,37),(1.4,3.6,3.2),tr,'root')],res=.5,k=.3,rough=.32,Metallic=.8,sss=0,bump=.2)
        b.soft(at([E((-1,0,5.4),(10.6,9,8.4),'#15131c'),E((-1,0,5.6),(17,17,3.2),'#15131c',k=1.5),P([(7,-14,6),(11.5,-6,14),(12,0,16.5),(11.5,6,14),(7,14,6)],[2,1.7,1.8,1.7,2],'#15131c'),P([(-10,-14,6),(-13,0,12),(-10,14,6)],[2,1.8,2],'#15131c'),B((0,0,-5.4),(22,22,8),1,None,op='sub',k=.6)]+[E(q,(1.0,1.0,1.0),tr,k=.5) for q in [(8.6+3.8*math.cos(a*.262),14*math.sin(a*.262),7.0+10.4*math.cos(a*.262)) for a in range(-6,7)]],hc,1.05),res=.65,k=2,**CL)
        b.soft(at([E((13.6,0,10),(.8,2.6,2.5),'#e8e0cc'),E((13.6,0,7.6),(.8,1.5,1.2),'#e8e0cc')]+mir([E((14.3,1.05,10),(.7,.7,.75),'#15131c',op='sub',k=.2),C((13.4,4.4,6.8),(13.4,-4.4,11.6),.55,.55,'#e8e0cc')]),hc,1.05),res=.32,k=.3,rough=.6,sss=0)
        b.soft(at([E((9.2,-3.3,1.2),(1.2,2.7,2.3),'#0c0a0e'),T((0,0,2.6),9.6,.45,'#0c0a0e',R=RX(16),sq=1.12)],hc,1.06),res=.4,k=.3,**LT)
    else:
        st='#e2dac8';b.soft(b.torso(st if not gun else '#2c5a58',.8)+b.arms(st if not gun else '#2c5a58',.9,upto=.35)+[E((13,0,67),(7,4,10),None,op='sub',k=1)],disp=lambda q:.35*fbm(q*.3),res=.75,k=2.4,**CL)
        if not gun: b.soft([T((.6,0,40+i*5.2),b.B*.80+[0,.4,.9,1.2,1.3][i],.55,'#a82a2a','root' if i<2 else 'chest',sq=.93,k=0) for i in range(5)],res=.45,k=0,**CL)
        b.soft([T((0,0,37),11.4,2.1,'#8a1c22' if not gun else '#a87a2a','root',sq=.95)]+[P([(6,-11,37),(8,-13,30),(6,-13,21)],[2.4,2.6,1.2],'#8a1c22' if not gun else '#a87a2a','root')],res=.6,k=1,**CL)
        bn='#a81e24' if not gun else '#c8952a';b.soft(at([E((-1.4,0,4.2),(10.9,8.9,8.6),bn),B((3,0,-4.6),(20,20,8),2,None,op='sub',k=.6,R=RY(-10)),T((-1,0,3.6),10.2,1.2,bn,R=RY(8)),P([(-10.6,2,2),(-15,4,-1),(-18,5,-7)],[2,1.7,.6],bn),P([(-10.6,2,2),(-15,1,-3),(-16,1,-10)],[1.9,1.6,.5],bn)],hc,1.06),res=.55,k=1,disp=lambda q:.25*fbm(q*.4),**CL)
        b.soft(at([T((0,-8.6,-4.4),1.7,.45,'#d8a63c',R=RX(90))],hc,1.06),res=.3,k=0,rough=.2,Metallic=1,sss=0)
    pn='#2c2836' if cap else '#4a3a2c' if not gun else '#33383f';b.soft(b.legs(pn,1.0)+[E((0,0,35),(10,11,6),pn,'root')],disp=lambda q:.4*fbm(q*.3),res=.8,k=2.4,**CL);b.soft(b.feet('#20150f',.9,top=.72,sole='#0c0806'),res=.65,k=1.2,**LT)
    b.hold(cutlass if not gun else musket,'ha_r',b.p['ha_r']+V(.6,0,-4),None,1.15 if cap else .95 if not gun else .8)
    return b,lambda f:b.pose(f,stride=13,lift=8,arm='aim' if gun else 'swing',crouch=2,lean=4,rest=(16,-18,44))
Z={'m_goblin':goblin,'m_orc':orc,'b_orc':lambda:orc(True),'m_skeleton':lambda:skel(bow=True),'m_bones':skel,'b_bones':lambda:skel(True),'m_pirate':pirate,'m_gunner':lambda:pirate(True),'b_captain':lambda:pirate(cap=True)}
