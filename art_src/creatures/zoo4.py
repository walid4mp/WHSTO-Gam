from biped import *
from zoo1 import eyes
from zoo2 import crown,flesh,CL,LT
MT=dict(rough=.34,Metallic=.9,var=.35,bump=.2,sss=0)
GL=dict(sss=0,bump=0,var=.1)
def flap(f,amp=38,mid=14):
    p,w,s,h=cyc(f);return mid+amp*s_(2*p) if f<10 else {10:mid+30,11:mid+44,12:mid-10,13:mid-34,14:mid+18,15:mid}[f]
def fly(be,f,o,amp=38,mid=14,z=0,names=('w',),pitch=1.0):
    p,w,s,h=cyc(f);a=flap(f,amp,mid);d=-c_(2*p)*.4 if f<10 else 0
    o['root']=(RY((6*w*2-14*s+16*h)*pitch),(-8*w+12*s-7*h,0,(-3*s_(2*p-.5) if f<10 else 4*w-6*s)+z))
    for n in names:
        for q,g in(('_l',1),('_r',-1)): o[n+'0'+q]=RX(g*a);o[n+'1'+q]=RX(g*(-a*.35-10+(14*c_(2*p) if f<10 else 0)))
    return o
def bat():
    be=Beast({'root':(None,(0,0,58)),'hd':('root',(4,0,60))});c='#3a2a48'
    be.soft([E((-4,0,54),(11,9.4,11.4),c),E((6,0,62),(9.4,8.8,8.6),c,'hd'),P([(13,0,61),(16.4,0,60)],[4.2,2.6],'#5a4052','hd')]+mir([P([(4,5,67),(1,10,77),(2,13,85)],[4,3.8,.5],c,'hd'),E((4,10.4,77),(1.5,2.6,6),'#8a5a66','hd',op='sub',k=1),C((-10,4,46),(-12,5,39),2,1.2,c)])+[E((15.4,0,57.4),(4,4.6,1.7),'#4a1018','hd',op='sub',k=.6)],res=.65,k=2.2,rough=.8,bump=.4,fur=dict(n=9000,l=3.0,w=.2,grav=.5,mask=lambda q:(q[:,0]<12)*(q[:,2]<74)*1.0))
    be.soft(mir([C((17,2.2,59.2),(17.4,2.3,55),.75,.1,'#f0e8d4','hd')]),res=.3,k=0,rough=.2);be.soft(eyes(12.4,4.2,64.6,2.3,'hd','#ff7a18',True),res=.3,k=0,glow=.5,**EYE)
    for q in('_l','_r'): be.wing((-3,6,60),46,'#4a3058','#7a4a78','root',q,bone_col='#2c1e36')
    return be,lambda f:fly(be,f,{'hd':RY(0)},42,16),dict(yaw=58,el=8)
def imp():
    be=Beast({'root':(None,(0,0,50)),'hd':('root',(2,0,60)),'t0':('root',(-6,0,42)),'t1':('t0',(-15,0,35)),'t2':('t1',(-24,0,37)),'a_l':('root',(1,9,56)),'a_r':('root',(1,-9,56))});c='#8f2418';d='#4a1210'
    L=[E((0,0,49),(8.4,8.6,11),c),E((4,0,65),(9.4,8.8,9),c,'hd'),E((9,0,60),(5.6,5.6,4),c,'hd'),E((13,0,64),(2.2,1.8,1.8),c,'hd'),E((13.4,0,59),(4,4.4,1.3),'#2a0608','hd',op='sub',k=.7),C((10,-4,69.4),(10,4,69.4),1.7,1.7,d,'hd'),P([(-6,0,42),(-15,0,35),(-24,0,37),(-31,0,46)],[2.6,1.9,1.5,1.0],c,['t0','t1','t2'])]+mir([P([(0,8.6,66),(-3,14,69),(-6,20,75)],[2.8,2.2,.3],c,'hd'),E((11.2,3.6,66.4),(2,2,1.5),'#1c0406','hd',op='sub',k=.7),P([(1,9,56),(4,14,49),(12,13,49)],[2.6,2.1,1.7],c,'a_l'),E((14,13,49.4),(2.8,2.2,2.2),c,'a_l'),P([(2,5,41),(7,6,34),(3,6.4,27),(8,6.6,25)],[3.6,2.6,1.8,1.4],c)])
    be.soft(L,**flesh(res=.6,k=2,bump=.5,disp=lambda p:.3*fbm(p*.5)));be.soft(mir([P([(6,5,72),(5,9,79),(10,11,86)],[2.6,1.9,.2],'#2a1c18','hd'),C((14,2.6,58),(14.6,2.7,61.4),.7,.1,'#f0e4c4','hd')]+[C((16,13+i*1.4,49.4),(19.4,13+i*1.9,48),.7,.1,'#1c1210','a_l') for i in(-1,0,1)])+[P([(-30,0,45),(-33,0,50),(-32,0,56)],[3.2,2.6,.2],'#2a1410','t2')],res=.4,k=.4,rough=.35,bump=.3,sss=0)
    be.soft(eyes(11.2,3.5,66.2,1.8,'hd','#ffcf20',True),res=.28,k=0,glow=1.0,**EYE);be.rig.b['fb']=('root',V(20,0,50));be.soft([E((22,0,50),5.6,'#ffb030','fb'),E((20,0,53),4,'#ff7a18','fb')],res=.5,k=3,disp=lambda p:1.2*fbm(p*.35),glow=1.1,sss=0,bump=0)
    for q in('_l','_r'): be.wing((-5,5,58),44,'#6a1814','#b04020','root',q,bone_col='#3a100e')
    def pose(f):
        p,w,s,h=cyc(f);o=fly(be,f,{},40,20);o['hd']=RY(6*w-6*s);k=.55+.25*w+.0 if s==0 else 1.1;o['fb']=(None,(6*s*2,0,-2*w),(k+.08*s_(3*p),)*3)
        for i in range(3): o[f't{i}']=RY(9*s_(p-i))
        for q,g in(('_l',1),('_r',-1)): o['a'+q]=RY(26*w-10*s+5*s_(p+g))
        return o
    return be,pose,dict(yaw=46,el=8)
def ghost(boss=False):
    b0={'root':(None,(0,0,60)),'t0':('root',(-2,0,44)),'t1':('t0',(-5,0,30)),'t2':('t1',(-9,0,18)),'a_l':('root',(1,15,58)),'a_r':('root',(1,-15,58))};be=Beast(b0);c='#c4dcf0';d='#7ea4cc'
    def fold(p): t=np.clip((62-p[...,2])/45,0,1);a=np.arctan2(p[...,1],p[...,0]+3);return t*1.9*np.sin(a*9+vnoise(p*.05)*2)+.35*fbm(p*.2)
    L=[E((0,0,70),(17,16,18),c),C((-1,0,62),(-3,0,40),16.4,17,c,'root'),C((-3,0,42),(-6,0,28),17,15.5,c,'t0'),C((-6,0,30),(-12,0,14),15,9,d,'t1'),C((-12,0,16),(-20,0,6),7,2,d,'t2')]+[E((-6+10*c_(a),13*s_(a),14+3*s_(a*3)),(3.4,3.4,9),None,op='sub',k=2) for a in(-1.9,-1.0,-.2,.6,1.5,2.3)]+mir([P([(1,14,60),(9,20,52),(21,17,50)],[5,4.4,3],c,'a_l'),P([(21,17,50),(26,15.6,49)],[2.6,1.0],c,'a_l'),P([(20,18,51),(25,19,53)],[2,.7],c,'a_l'),E((13.4,5.6,73),(5,3.6,5),'#0a1428',op='sub',k=1.2,soft=2)])+[E((15.4,0,62),(5,4.4,5.4),'#0a1428','root',op='sub',k=1.2,soft=2)]
    be.soft(L,res=.85,k=4,disp=fold,rough=.55,sss=.6,ssr=(4,6,9),var=.2,ns=.05,bump=.12,bs=.3,Alpha=.94,Sheen_Weight=.5,glow=.12);be.soft(mir([E((14.2,5.4,73),1.6,'#60e8ff' if not boss else '#ff5ad0')]),res=.35,k=0,glow=7,sss=0,bump=0)
    if boss:
        be.hold(crown(),'root',V(-1.5,0,85.4),RY(4),1.55);be.soft([E((18.4,0,57),(1.6,4,4.4),'#c8963a')],res=.55,k=.8,**MT);be.soft([E((20,0,57),(1,2.4,2.6),'#c02060')],res=.35,k=0,**EYE)
    def pose(f):
        p,w,s,h=cyc(f);o={'root':(RY(12*w-20*s+14*h),(-7*w+12*s-6*h,0,3*s_(p)+5*w-5*s))}
        for i in range(3): o[f't{i}']=RY(5*s_(p-i*.9)-7*s+5*w)@RX(3*s_(p-i))
        for q,g in(('_l',1),('_r',-1)): o['a'+q]=RY(8*s_(p+g)+62*w-6*s)@RZ(-g*10*s)
        return o
    return be,pose,dict(yaw=34,el=6)
def drone():
    be=Beast({'root':(None,(0,0,58)),'ey':('root',(8,0,56)),**{f'r{i}':('root',(x,y,68)) for i,(x,y) in enumerate(((20,22),(20,-22),(-20,22),(-20,-22)))}});c='#8d96a6'
    be.soft([E((0,0,58),(15,14,9),c),E((0,0,60),(16.4,15.4,2),'#4a5262',k=.4),B((-9,0,65),(6,7,3),1.4,'#3a4250',k=.6),E((9,0,55),(8.4,9,8),'#3a4250',k=.8)]+[C((x*.4,y*.4,60),(x,y,64),2.6,2,'#59626f',k=1) for x,y in((20,22),(20,-22),(-20,22),(-20,-22))]+[C((x,y,61),(x,y,67),3.4,3,'#3a4250',k=.4) for x,y in((20,22),(20,-22),(-20,22),(-20,-22))]+mir([P([(-4,8,51),(-4,11,43),(6,11,41)],[1.2,1,1],'#3a4250',k=.4),C((8,6,49),(19,6,48),1.8,1.4,'#2a303c',k=.4)]),res=.55,k=1.2,**MT)
    be.soft([E((13,0,55.4),(5.6,6,6),'#14060a','ey')],res=.35,k=0,rough=.04,sss=0,var=0,bump=0,Coat_Weight=1);be.soft([E((17.6,0,55.4),(1.6,2.6,2.6),'#ff2040','ey')]+mir([E((-15,5,60),1.2,'#40ff80')]),res=.3,k=0,glow=6,**GL)
    for i in range(4): be.soft([B(be.rig.b[f'r{i}'][1]+V(0,0,1),(16,1.5,.5),.4,'#20242c',f'r{i}',k=0),E(be.rig.b[f'r{i}'][1]+V(0,0,1.4),(2,2,1.4),'#d8b040',f'r{i}',k=0)],res=.4,k=0,rough=.4,sss=0)
    def pose(f):
        p,w,s,h=cyc(f);o={'root':(RY(-6-8*s+8*w+14*h)@RX(3*s_(p)),(-4*w-4*s-6*h,0,2.4*s_(2*p))),'ey':RZ(8*s_(p)*(f<10))}
        for i in range(4): o[f'r{i}']=RZ(f*67+i*40)
        return o
    return be,pose,dict(yaw=36,el=14)
def ufo():
    be=Beast({'root':(None,(0,0,58)),'rg':('root',(0,0,56)),'pl':('root',(0,0,66))});c='#a8b2c4'
    be.soft([E((0,0,58),(34,34,7),c),E((0,0,62),(20,20,8),'#8790a4'),T((0,0,58),33,1.6,'#5a6478'),E((0,0,52),(14,14,4.4),'#4a5264')]+[C((14*c_(a),14*s_(a),66),(31*c_(a),31*s_(a),60.4),.5,.5,'#5a6478',k=.5) for a in np.arange(0,6.2,.7854)],res=.8,k=1,**MT)
    be.soft([E((0,0,70),(6.4,6,7.4),'#6aa07a','pl'),E((0,0,64),(5,6,5),'#3c4a78','pl')]+mir([E((5,2.9,71),(1.8,1.7,2.6),'#050508','pl',op='paint',soft=.4)]),res=.45,k=1.5,**flesh(bump=.2));be.soft([E((0,0,66),(15,15,14),'#8adfff')],res=.8,k=0,rough=.02,var=0,bump=0,sss=0,Alpha=.24,Coat_Weight=1)
    be.soft([E((29*c_(i*.628),29*s_(i*.628),55),2.3,'#ff50c8' if i%2 else '#50f0ff','rg') for i in range(10)],res=.45,k=0,glow=5,**GL);be.soft([E((0,0,48.6),(9,9,1.8),'#70ffd0')],res=.5,k=0,glow=6,**GL)
    be.rig.b['bm']=('root',V(0,0,48));m=dict(glow=2.2,Alpha=.22,sss=0,bump=0,var=0);be.soft([C((0,0,46),(0,0,16),8,17,'#60ffc8','bm')],res=1.2,k=0,**m)
    def pose(f):
        p,w,s,h=cyc(f);k=.02 if (w==0 and s==0) else (.5 if f==10 else 1);return {'root':(RY(5*s_(p)-6*s+12*h)@RX(5*c_(p)),(-5*h,0,2.6*s_(2*p))),'rg':RZ(f*36),'bm':(None,None,(k*(.5 if w else 1),)*2+(k,)),'pl':RZ(14*s_(p))}
    return be,pose,dict(yaw=20,el=16)
def jelly():
    B0={'root':(None,(0,0,62)),'rim':('root',(0,0,58))};N=9
    for i in range(N):
        a=i*2*math.pi/N;r=15
        for j in range(4): B0[f't{i}{j}']=('rim' if j==0 else f't{i}{j-1}',(r*c_(a),r*s_(a),56-j*12))
    be=Beast(B0);c='#a45ad8'
    def rib(p): a=np.arctan2(p[...,1],p[...,0]);return -.6*np.maximum(0,np.cos(a*16))*np.clip((74-p[...,2])/14,0,1)*(p[...,2]>52)
    be.soft([E((0,0,63),(23,23,20),c),E((0,0,52),(19,19,10),None,op='sub',k=2),T((0,0,57),21.4,1.8,'#e8a0ff','rim')]+[E((14*c_(a),14*s_(a),75),(3.4,3.4,3),'#f0b8ff',op='paint',soft=3,a=.7) for a in np.arange(0,6.2,1.05)],res=.8,k=3,disp=rib,rough=.12,sss=.7,ssr=(6,3,8),var=.25,ns=.08,bump=.08,Coat_Weight=1,Alpha=.9,glow=.12)
    T_=[];
    for i in range(N):
        a=i*2*math.pi/N;big=i%2==0;pts=[(15*c_(a)+1.5*s_(j*1.9+i),15*s_(a),56-j*12) for j in range(5)];T_.append(P(pts,[2.6,2.4,2,1.4,.5] if big else [1.3,1.2,1,.8,.4],'#d890ff' if big else '#f4c8ff',[f't{i}{j}' for j in range(4)]))
    be.soft(T_,res=.6,k=2,rough=.2,sss=.6,ssr=(5,3,7),var=.3,bump=.2,Coat_Weight=.8,glow=.15);be.soft(eyes(19.6,6.4,63,3.6,'root','#3a1060',white='#f0e4f8',look=(1,.1,0)),res=.4,k=0,**EYE)
    def pose(f):
        p,w,s,h=cyc(f);q=1+.10*s_(2*p) if f<10 else 1-.14*w+.16*s;o={'root':(RY(8*w-16*s+14*h),(-6*w+10*s-6*h,0,3*s_(2*p-.8)+3*w-3*s),(1/math.sqrt(q),1/math.sqrt(q),q))}
        for i in range(N):
            for j in range(4): o[f't{i}{j}']=RY((9 if j else 4)*s_(2*p-j*.8+i*.7)*(f<10)+(-10*w+26*s if j<2 else 6*s))@RX(5*s_(p+i-j*.6))
        return o
    return be,pose,dict(yaw=34,el=8)
def piranha():
    be=Beast({'root':(None,(0,0,58)),'jw':('root',(10,0,54)),'t0':('root',(-14,0,59)),'t1':('t0',(-25,0,59))});c='#3f7a94';bl='#c84a2c'
    be.soft([E((0,0,59),(24,11.4,17.5),c),E((3,0,51),(18,9.6,9),bl,cs=2.5),E((16,0,60),(13,9.6,13),c),E((-20,0,59),(10,5,7.4),c,'t0'),E((25,0,55),(13,8.6,4.8),'#4a0c10',op='sub',k=1)]+[E((24-i*.2,0,60.4),(1,8.4,1),c,k=1) for i in(0,)],'scale',res=.7,k=4,rough=.25,bump=.45,bs=.5,var=.45,sss=.08,Coat_Weight=.7)
    be.soft([E((13,0,47.6),(14,8.8,5.4),bl,'jw'),E((14,0,52.4),(12,6.8,3.4),'#4a0c10','jw',op='sub',k=.8)],'scale',res=.6,k=2,rough=.25,bump=.4,bs=.5,Coat_Weight=.7)
    te=[]
    for i in range(-5,6): a=i*.27;x,y=11+15*c_(a),8*s_(a);te+=[C((x,y,59.4),(x+.4,y,54.4),1.25,.1,'#f6f0de','root')];x,y=10.4+14.4*c_(a+.13),7.6*s_(a+.13);te+=[C((x,y,50.4),(x+.4,y,55.4),1.2,.1,'#f6f0de','jw')]
    be.soft(te,res=.38,k=0,rough=.18,sss=.1,bump=0);be.soft(eyes(19.6,8.2,65,3.2,'root','#ffb018',look=(.55,-.9+1.2,0),white='#f0e0b0'),res=.35,k=0,**EYE)
    def fin(pts,bone,col='#d86a34'):
        L=[]
        for a,b in pts: L.append(P([a,(np.array(a)+np.array(b))/2,b],[1.5,1.1,.35],col,bone,k=2.6))
        return L
    be.soft(fin([((4-i*4,0,74-i*1.0),(-6-i*5,0,92-i*3.4)) for i in range(5)],'root')+fin([((-24,0,59+j*1.4),(-41+abs(j)*1.0,0,59+j*5.4)) for j in range(-3,4)],'t1')+mir(fin([((6-i*1.4,10,54-i*.8),(-4-i*2,19,46-i*2.4)) for i in range(4)],'root')),res=.55,k=2.6,rough=.35,bump=.3,sss=.3)
    def pose(f):
        p,w,s,h=cyc(f);return {'root':(RY(8*w-8*s+14*h)@RZ(5*s_(p)),(-9*w+15*s-6*h,0,2.4*s_(p))),'jw':RY(-(10+7*s_(2*p) if f<10 else 12+20*w+2*s if f<12 else 2)),'t0':RZ(16*s_(p*1-.7)*(f<10)-14*w),'t1':RZ(22*s_(p-1.5)*(f<10)+14*s)}
    return be,pose,dict(yaw=26,el=6)
def parrot():
    be=Beast({'root':(None,(0,0,56)),'hd':('root',(9,0,64)),'jw':('hd',(17,0,66)),'tl':('root',(-12,0,52))});c='#c8201c'
    FT=dict(n=9000,l=4.2,w=.62,grav=.7,flow=(-1,0,-.35),jit=.12)
    be.soft([E((-2,0,55),(14,9.4,10),c),E((9,0,66),(9.4,8.2,9),c,'hd')],res=.8,k=5,rough=.7,bump=.2,sss=0,fur=dict(FT,mask=lambda q:(q[:,0]<15.4)*1.0));be.soft(mir([E((12.4,5.4,66),(4.6,3,5),'#f0e8dc','hd')]),res=.5,k=1,rough=.7)
    be.soft([P([(15,0,69.6),(22,0,69),(25.6,0,62),(23.4,0,57)],[4.4,3.8,2,.2],'#e8a020','hd')],res=.4,k=1,rough=.22,sss=.1,Coat_Weight=.6,bump=.1);be.soft([P([(16,0,63.4),(20.4,0,61)],[2.6,1],'#2a2420','jw')],res=.4,k=1,rough=.25);be.soft(eyes(14.4,7.0,67.4,1.9,'hd','#ffd040',look=(.5,.5,0)),res=.3,k=0,**EYE)
    be.soft([P([(-12,i*1.6,52),(-26,i*2.6,47),(-40-abs(i)*-3,i*3.6,42)],[1.8,1.7,.5],['#2050c0','#e8b020','#c8201c'][abs(i)%3],'tl',k=.4) for i in range(-3,4)]+mir([P([(-2,3,46),(-7,3.4,41),(-11,3.6,42)],[1.6,1.2,.8],'#4a4038')]),res=.5,k=.5,rough=.6,sss=0,bump=.5,bs=2)
    # feathered wings: rows of vanes
    for q,g in(('_l',1),('_r',-1)):
        r=V(1,7*g,60);w1=r+V(4,18*g,3);be.rig.b['w0'+q]=('root',r);be.rig.b['w1'+q]=('w0'+q,w1);L=[C(r,w1,3.4,2.6,c,'w0'+q),C(w1,w1+V(0,10*g,0),2.4,1.2,c,'w1'+q)]
        for i in range(15):
            t=i/14;b=r+(w1-r)*min(1,t*2) if t<.5 else w1+V(0,(t-.5)*20*g,0);an=math.radians(6+t*66);ln=22+16*t;e=b+V(-c_(an)*ln,s_(an)*ln*g,-1.5);n='w0'+q if t<.5 else 'w1'+q
            L.append(P([b,(b+e)/2,e],[1.5,1.75,.7],'#1c48b8' if i%1==0 else c,n,k=.3));e2=b+(e-b)*.5+V(0,0,1.6);L.append(P([b+V(0,0,1.4),e2],[1.7,1.0],'#f0b41c' if t>.15 else c,n,k=.3))
        be.soft(L,res=.6,k=.4,rough=.6,sss=0,bump=.5,bs=2,var=.3)
    def pose(f):
        p,w,s,h=cyc(f);o=fly(be,f,{},40,12);o['hd']=RY(8*w-8*s);o['jw']=RY(-(24 if f in(10,11,13) else 4));o['tl']=RY(6*s_(2*p));return o
    return be,pose,dict(yaw=44,el=8)
def cupcake():
    be=Beast({'root':(None,(0,0,50))});b='#6a3a9a'
    def pl(p): a=np.arctan2(p[...,1],p[...,0]);return -1.1*np.cos(a*22)*np.clip((56-p[...,2])/3,0,1)
    be.soft([C((0,0,30),(0,0,50),14.6,19.5,b),B((0,0,16),(30,30,9),1,None,op='sub',k=.5),B((0,0,66),(30,30,9),1,None,op='sub',k=.5)],res=.7,k=1,disp=pl,rough=.4,sss=.05,var=.15,bump=.1)
    sw=[]
    for i in range(110): t=i/109;a=t*3.2*2*math.pi;r=18.5*(1-t)**.75+1.5;sw.append((r*c_(a),r*s_(a),57+t*23))
    be.soft([E((0,0,60),(16,16,9),'#f0a4cc')]+[C(sw[i],sw[i+1],5.4*(1-i/150),5.4*(1-(i+1)/150),'#f6b4d8',k=1.2) for i in range(0,109,1)],res=.95,k=1.4,rough=.35,sss=.4,ssr=(5,2,2),var=.12,bump=.1);be.soft([E((0,0,86),6,'#c01028')],res=.4,k=0,rough=.06,sss=.2,var=.1,bump=0,Coat_Weight=1);be.soft([P([(0,0,91),(2,0,97),(6,0,101)],[.7,.6,.6],'#4a6a20')],res=.3,k=0)
    rg=np.random.RandomState(4);sp=[]
    for i in range(46): j=rg.randint(8,96);o=V(*sw[j]);n=V(o[0],o[1],6+j*.05);n/=np.linalg.norm(n);q=o+n*5.2*(1-j/150);t=np.cross(n,rg.normal(size=3));t/=np.linalg.norm(t);sp.append(C(q-t*1.3,q+t*1.3,.7,.7,['#30c0e0','#f0d020','#e02860','#60d040','#ffffff'][i%5],k=0))
    be.soft(sp,res=.35,k=0,rough=.3,sss=0,bump=0);be.soft(eyes(17.4,6.4,45,3.8,'root','#c02050',look=(1,.15,-.05)),res=.35,k=0,**EYE);be.soft(mir([C((19.4,2.6,51.6),(17,10.6,48.6),1.2,1.0,'#2a1040')])+[E((18,0,37.6),(3.4,6.4,3),'#1c0820')],res=.45,k=.4,rough=.5,sss=0);be.soft([C((20.4,i*2.0,40),(20.8,i*2,36.6),1.1,.1,'#fff6e0') for i in(-2,-1,0,1,2)],res=.3,k=0,rough=.2)
    for q in('_l','_r'): be.wing((-6,14,54),30,'#fff0fa','#ffc0e8','root',q,bone_col='#ffd8f0')
    return be,lambda f:fly(be,f,{},34,18),dict(yaw=52,el=9)
def plant():
    st=[(0,0,4),(-9,0,18),(-10,0,34),(-3,0,49),(8,0,60)];B0={'root':(None,(0,0,0))}
    for i in range(4): B0[f's{i}']=('root' if i==0 else f's{i-1}',st[i])
    B0['hd']=('s3',(8,0,62));B0['jw']=('hd',(12,0,62));be=Beast(B0);g='#3f7a2c'
    be.soft([P(st,[4.4,3.8,3.4,3.2,3.2],g,['s0','s1','s2','s3'])]+[C(np.array(st[i])*.5+np.array(st[i+1])*.5,np.array(st[i])*.5+np.array(st[i+1])*.5+V(s*4,sy*4,3),1.3,.1,'#8aa040',f's{i}',k=.8) for i in range(4) for s,sy in((1,-1),(-1,1),(-.3,-1.3))],res=.7,k=2,rough=.4,bump=.4,sss=.15)
    lf=[]
    for a,l in((-.5,31),(.6,29),(1.7,27),(2.7,30),(-1.6,30),(-2.6,28)):
        for j in range(7): t=j/6;c=V(c_(a)*l*t,s_(a)*l*t,3+11*s_(t*3.0));lf.append(E(c,(4.4,8.6*math.sin(math.pi*(.12+.8*t))+.6,1.1),'#4c8a30' if j%2 else '#437c2b',R=RZ(math.degrees(a))@RY(24-50*t),k=2.4))
    be.soft(lf,res=.8,k=2.6,rough=.38,sss=.2,bump=.5,bs=.5,Coat_Weight=.3)
    hc=V(14,0,74);c='#b0244c';spots=[E(hc+V(13*c_(a)*c_(e)-2,15*s_(a),14*s_(e)*1.0+4),(3.4,3.4,3.4),'#f0c8d0','hd',op='paint',soft=1.5) for a,e in((-1.2,.5),(-.7,1.2),(-2.1,.8),(-.2,.9),(.6,.7),(-1.6,1.3),(-2.6,.4))]
    be.soft([E(hc+V(2,0,2),(19,16,15),c,'hd'),B(hc+V(4,0,-12),(26,20,12),1,None,op='sub',k=1),E(hc+V(6,0,-1),(16.4,12.4,9),'#4a0c20','hd',op='sub',k=1),T(hc+V(2,0,.6),15.8,1.9,'#d8809a','hd',sq=1.14)]+spots,res=.7,k=2,rough=.35,sss=.25,bump=.35,Coat_Weight=.4)
    lc=hc+V(0,0,-3);be.soft([E(lc+V(2,0,0),(18,15,11),c,'jw'),B(lc+V(4,0,12),(26,20,12),1,None,op='sub',k=1),E(lc+V(5,0,0),(15,11.6,7.6),'#4a0c20','jw',op='sub',k=1),T(lc+V(2,0,-.4),15,1.8,'#d8809a','jw',sq=1.14)],res=.7,k=2,rough=.35,sss=.25,bump=.35,Coat_Weight=.4);be.soft([P([lc+V(-4,0,-3),lc+V(8,0,0),lc+V(17,0,3),lc+V(21,0,8)],[3.4,3.4,2.6,.8],'#e0607a','jw')],res=.5,k=1,rough=.15,sss=.3,Coat_Weight=1)
    te=[]
    for i in range(-6,7): a=i*.26;te.append(C(hc+V(2+16*c_(a),13.8*s_(a),.4),hc+V(2.6+16*c_(a),13.6*s_(a),-7),1.6,.12,'#f4ecd4','hd'));a+=.13;te.append(C(lc+V(2+15*c_(a),13*s_(a),0),lc+V(2.6+15*c_(a),12.8*s_(a),6.4),1.5,.12,'#f4ecd4','jw'))
    be.soft(te,res=.42,k=0,rough=.2,bump=0,sss=.1)
    def pose(f):
        p,w,s,h=cyc(f);o={'hd':RY(5*s_(p-1.4)+16*w-26*s),'jw':RY(-(16+10*s_(2*p) if f<10 else 34*w+(26 if f==12 else 8) if not h else 20))}
        for i in range(4): o[f's{i}']=RY(3.4*s_(p-i*.6)+[7,8,6,4][i]*w-[10,12,8,4][i]*s+4*h)
        return o
    return be,pose,dict(yaw=32,el=9)
def slime(c,d,ey='#1c1030',**m):
    be=Beast({'root':(None,(0,0,0)),'top':('root',(0,0,22))})
    be.soft([E((0,0,22),(31,29,26),c),E((0,0,7),(37,34,9),c),B((0,0,-9.6),(60,60,10),.5,None,op='sub',k=2),E((25,0,17),(6,6.6,4.2),d,op='sub',k=1.6)]+[E((34*c_(a),31*s_(a),5),(6,6,5+2*s_(a*3)),c) for a in np.arange(0,6.2,.9)]+[E((-6,-14,40),(9,7,4),'#ffffff',op='paint',soft=6,a=.35)],res=.95,k=7,disp=lambda p:.7*fbm(p*.07),**dict(dict(rough=.08,sss=.85,ssr=(9,9,9),ssc=1.2,var=.35,ns=.05,bump=.05,Coat_Weight=1,glow=.10),**m))
    be.soft(eyes(26,9.4,28,5.2,'root',ey,look=(1,.05,.05),white='#f4f0e8'),res=.45,k=0,**EYE)
    rg=np.random.RandomState(2);be.soft([E((26*c_(a)*c_(e),25*s_(a)*c_(e),22+22*s_(e)),1.1+1.5*rg.rand(),'#ffffff') for a,e in zip(rg.uniform(-2.6,.4,9),rg.uniform(-.3,1.0,9))],res=.45,k=0,rough=.03,sss=0,var=0,bump=0,Alpha=.35,Coat_Weight=1)
    be.sl=1
    def pose(f):
        p,w,s,h=cyc(f);q=1+.055*s_(p) if f<10 else 1-.24*w+.24*s-.12*h;return {'root':(RY(-5*s+9*h),(0,0,0),(1.16/math.sqrt(q),1.16/math.sqrt(q),1.22*q)),'top':RY(0)}
    return be,pose,dict(yaw=42,el=10)
def slime_ice():
    be,pose,k=slime('#58b8f0','#1c4a80');be.soft([P([(x,y,z),(x*1.25,y*1.25,z+l)],[r,.2],'#d8f2ff',k=0) for x,y,z,l,r in((-6,0,42,20,5),(6,-8,41,15,4),(-16,-9,36,15,4),(2,10,42,14,4),(-20,8,32,12,3.6))],res=.5,k=0,rough=.06,sss=.5,ssr=(3,5,8),Coat_Weight=1,glow=.15);return be,pose,k
def slime_fire():
    be,pose,k=slime('#e0480c','#5a0c04','#2a0804',rough=.3,glow=.55,var=.8,ns=.07);be.soft([P([(x,y,z),(x*1.1-2,y*1.1,z+l*.6),(x*.9-6,y,z+l)],[r,r*.7,.2],'#ff9a20',k=2) for x,y,z,l,r in((-2,0,42,26,7),(9,-7,39,17,5),(-14,-8,37,18,5.4),(4,10,40,17,5),(-20,6,32,13,4.6))],res=.6,k=2,disp=lambda p:.8*fbm(p*.2),rough=.5,sss=0,glow=.9,var=.7);return be,pose,k
Z={'m_bat':bat,'m_imp':imp,'m_ghost':ghost,'b_ghost':lambda:ghost(True),'m_drone':drone,'m_ufo':ufo,'m_jelly':jelly,'m_piranha':piranha,'m_parrot':parrot,'m_cupcake':cupcake,'m_plant':plant,
 'm_green':lambda:slime('#3aa838','#0c3a10'),'m_purple':lambda:slime('#7a34c0','#280a4a'),'m_ice':slime_ice,'m_fire':slime_fire}
