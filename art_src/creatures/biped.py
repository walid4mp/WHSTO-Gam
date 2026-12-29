# one skeleton for everything on two legs; clothes are shells grown from the same limbs
from beast import *
from arms import *
import arms
s_=math.sin;c_=math.cos
V=lambda *a:np.array(a,float)
def at(L,c,s=1,b='head'):
    o=[]
    for q in flat(L):
        n=dict(q);g=q['f'];c=np.array(c,float);n['f']=(lambda g:lambda p:s*g((p-c)/s))(g);n['ctr']=q['ctr']*s+c;n['rad']=q['rad']*s;n['b']=b if q['b']=='root' else q['b']
        for k in('k','cs','soft'):
            if k in n: n[k]=n[k]*s
        o.append(n)
    return o
def basis(d,h): d=d/np.linalg.norm(d);h=h-d*(h@d);h/=np.linalg.norm(h);return np.stack([d,h,np.cross(d,h)],1)
def ik2(a,j,e,t,pole):
    "a,j,e rest points of root, middle, end; t target: world rotations of the two bones (a stays)"
    l1=np.linalg.norm(j-a);l2=np.linalg.norm(e-j)
    def go(a_,t):
        d=t-a_;L=np.linalg.norm(d);m=(l1+l2)*.995;L2=min(L,m);d=d/max(L,1e-6);x=(l1*l1-l2*l2+L2*L2)/(2*L2);h=math.sqrt(max(l1*l1-x*x,0));p=pole-d*(pole@d);p/=np.linalg.norm(p);J=a_+d*x+p*h;E_=a_+d*L2
        ax=np.cross(d,p);r0=np.cross(e-a,(j-a)-(e-a)*((j-a)@(e-a))/((e-a)@(e-a)));r0=r0/max(np.linalg.norm(r0),1e-6)
        return basis(J-a_,ax)@basis(j-a,r0).T,basis(E_-J,ax)@basis(e-j,r0).T
    return go
class Biped(Beast):
    def __init__(s,L=26,T=34,B=14,lw=9,hw=6.5,al=17,fl=16,extra={},hs=1.0,neck=5):
        s.L,s.T,s.B,s.lw,s.hw=L,T,B,lw,hw;z=L+T;b={'root':(None,(0,0,L)),'chest':('root',(0,0,L+T*.38)),'head':('chest',(1.5,0,z+1))};s.z=z;s.hc=V(3,0,z+neck+8*hs);s.hs=hs
        for q,g in(('_l',1),('_r',-1)):
            b['ua'+q]=('chest',(0,g*B,z-4));b['fa'+q]=('ua'+q,(-2.2,g*(B+al*.55),z-4-al*.83));b['ha'+q]=('fa'+q,(1,g*(B+al*.55+fl*.5),z-4-al*.83-fl*.86));b['th'+q]=('root',(0,g*hw,L));b['sh'+q]=('th'+q,(1.8,g*(hw+1),L*.53));b['ft'+q]=('sh'+q,(0,g*(hw+1.4),4.6))
        b.update(extra);super().__init__(b);s.p={k:np.array(v[1],float) for k,v in b.items()}
    def legs(s,col,g=0,r=1,upto=1,knee=None):
        p=s.p;w=s.lw*.5*r;o=[C(p['th_l']+V(-.5,-.5,0),p['sh_l'],w*1.45+g,w*1.02+g,col,'th_l'),E(p['th_l']+V(-3,-1,-1),w*1.35+g,col,'th_l'),E(p['sh_l']+V(.8,0,0),w*1.02+g,knee or col,'sh_l')]
        a=p['ft_l'];e=p['sh_l']+(a-p['sh_l'])*upto;o+=[C(p['sh_l'],e,w*.95+g,w*(.95-.3*upto)+g,col,'sh_l'),E(p['sh_l']+(a-p['sh_l'])*.35+V(-1.6,0,0),(w*.95+g,w*.9+g,(p['sh_l'][2]-4)*.3+g),col,'sh_l')];return mir(o)
    def torso(s,col,g=0,belly=0,pec=None,bot=None,deep=.68):
        L,T,B=s.L,s.T,s.B;pec=pec or col;bot=bot or col
        return [E((0,0,L+1),(B*.62+g,B*.74+g,7+g),bot,'root'),E((1+belly*.45,0,L+T*.28),(B*deep+belly+g,B*.76+belly*.9+g,T*.30+g),col,'root'),E((0,0,L+T*.68),(B*deep*1.06+g,B*.94+g,T*.32+g),col,'chest')]+mir([E((B*deep*.72,B*.40,L+T*.74),(B*.30+g,B*.42+g,T*.14+g),pec,'chest'),C((-1.5,2,L+T+2),(-1,B*.8,L+T-4),3.4+g,4+g,col,'chest')])
    def neck(s,col,r=5): return [C((-1,0,s.z-4),s.hc+V(-3,0,-4*s.hs),r*1.15,r,col,'head')]
    def arms(s,col,g=0,r=1,upto=1,fore=None,sl=1.0):
        p=s.p;w=s.lw*.5*r;fore=fore or col;a=p['fa_l'];e=a+(p['ha_l']-a)*upto
        o=[E(p['ua_l']+V(0,-.6,0),(w*1.35+g,w*1.3+g,w*1.45+g),col,'ua_l'),C(p['ua_l'],p['ua_l']+(a-p['ua_l'])*sl,w*1.0+g,w*.85+g,col,'ua_l')]
        if sl>=1: o+=[E((p['ua_l']+a)/2+V(1.2,0,0),(w*1.05+g,w*1.0+g,8+g),col,'ua_l'),C(a,e,w*.95+g,w*(.95-.32*upto)+g,fore,'fa_l'),E(a+(p['ha_l']-a)*.3,(w*1.05+g,w*1.0+g,5+g),fore,'fa_l')]
        return mir(o)
    def hands(s,col,r=1,claw=None):
        h=s.p['ha_l'];w=s.lw*.44*r;o=[E(h+V(.5,0,-3),(w*1.0,w*.72,w*1.1),col,'ha_l')]
        for i in range(4):
            y=(i-1.5)*w*.42;a=h+V(w*.4,y*.0+w*.1,-3.6-w*.55+0*y)+V(y*.9,0,0);o+=P([a,a+V(.3,w*.5,-w*.75),a+V(.2,-w*.35,-w*1.05),a+V(0,-w*.75,-w*.5)],[w*.30,w*.29,w*.26,w*.2],col,'ha_l',k=.5)
            if claw: o+=[C(a+V(0,-w*.75,-w*.5),a+V(0,-w*1.1,w*.2),w*.2,.1,claw,'ha_l',k=.3)]
        o+=P([h+V(w*.7,0,-2),h+V(w*1.3,-w*.3,-3.4),h+V(w*1.1,-w*.9,-4.8)],[w*.34,w*.32,w*.24],col,'ha_l',k=.6);return mir(o)
    def feet(s,col,g=0,r=1,claw=None,top=0,sole=None):
        f=s.p['ft_l'];w=s.lw*.5*r;o=[E(f+V(3.4,0,-1.6),(w*1.75+g,w*.85+g,3.2+g),col,'ft_l'),E(f+V(-1,0,-.6),(w*.9+g,w*.8+g,4+g),col,'ft_l')]
        if top: o+=[C(f,f+(s.p['sh_l']-f)*top,w*.92+g,w*1.12+g,col,'sh_l'),T(f+(s.p['sh_l']-f)*top,w*1.05+g,.9,col,'sh_l')]
        if sole: o+=[E(f+V(3.2,0,-3.8),(w*1.9+g,w*.95+g,1.2),sole,'ft_l',k=.3)]
        if claw:
            for i in(-1,0,1): t=f+V(3+w*1.6,i*w*.5,-2.6);o+=[E(t,(2,w*.3,1.7),col,'ft_l',k=1),C(t+V(1.4,0,.2),t+V(3.6,0,-1.2),.9,.15,claw,'ft_l',k=.2)]
        return mir(o)
    def cape(s,col,ln=46,w=1.25,tatter=1,**o):
        z=s.z-1;n=5;pb='chest';L=[]
        for i in range(n):
            a=V(-s.B*.8-i*1.3,0,z-i*ln/n);nb=f'cp{i}';s.rig.b[nb]=(pb,a);pb=nb;ww=s.B*(.9+.13*i)*w
            for j in range(-4,5): L.append(B(a+V(-.65+.9*math.cos(j*1.7)*(i*.4+.35),j*ww/4.2,-ln/n/2),(.85,ww/4.2*.75,ln/n/2+1.1),.6,col,nb,R=RY(-4),k=2.2))
        L+=[dict(q,op='sub',k=1) for q in ([E((-s.B*.8-7,j*4.2+((j*7)%3),z-ln-1),(8,1.8,5+(j*j*5)%6),None,'root') for j in range(-5,6)] if tatter else [])]
        s.capen=n;s.soft(L,'cloth',.85,4,rough=.85,sss=0,var=.3,bump=.25,ws=4,**o)
    def pose(s,f,stride=13,lift=8,arm='swing',tool=None,lean=3,w_hand=None,crouch=1.5,both=False,fly=0,reach=0,heavy=1.0,rest=(14,-20,35),wind=(-13,14,125),hit=(29,-8,-22),off=None,hop=0):
        p,w,st,h=cyc(f);mv=f<10;Lg=s.L;s1=s_(p) if mv else 0;c1=c_(p) if mv else 0;calm=1 if f==15 else 0
        ln=lean+ (-11*w+17*st-16*h)*heavy;dz=-crouch-(1.2+1.2*c_(2*p+.6) if mv else 0)-3.5*st*heavy-1.5*w-2*h
        o={'root':(RZ(5*s1)@RY(-ln*.35),(-4*w+7*st-5*h,0,dz)),'chest':RZ(-9*s1+18*w*0-14*st+0)@RY(-ln*.75)@RX(1.5*s1)}
        o['chest']=RZ((-9*s1)+(-20*w+22*st if arm in('swing','punch') else 0))@RY(-ln*.75)
        o['head']=RZ(5*s1-(-14*w+16*st if arm in('swing','punch') else 0))@RY(ln*.9+(8*w-6*st+10*h));M=s.rig.mats(o);p_=s.p
        for q,g in(('_l',1),('_r',-1)):
            k=s1*g*-1;kc=c1*g*-1;sp=[0,0]
            if mv: tgt=V(k*stride,g*(s.hw+.8),4.6+max(0,kc)*lift);toe=(-16*max(0,kc)*(1 if k<0 else .1)+14*max(0,k)*(kc>0)-26*max(0,-k)*(kc>-.3))
            else:
                a=(9+st*9 if g>0 else -9-st*5) if not calm else (4 if g>0 else -4);tgt=V(a,g*(s.hw+2.5),4.6);toe=-14*st if g<0 else 0
                if toe<0: tgt[2]+=2.5*st
            a0=M['th'+q][0]@p_['th'+q]+M['th'+q][1];ru,rl=ik2(p_['th'+q],p_['sh'+q],p_['ft'+q],None,V(1,g*.18,0))(a0,tgt);R0=M['root'][0]
            o['th'+q]=R0.T@ru;o['sh'+q]=ru.T@rl;o['ft'+q]=rl.T@RY(toe)
        for q,g in(('_l',1),('_r',-1)):
            S=M['ua'+q][0]@p_['ua'+q]+M['ua'+q][1];near=g<0;Rh=None
            if arm=='reach' or reach: t=S+V(30+3*s_(p+g)-24*w+6*st,g*(-3),-1+4*s_(p+g)+16*w*1.2-7*st);pole=V(-.2,g*.7,-1);Rh=RY(78+6*s_(p+g)+40*w)
            elif arm=='aim': t=S+(V(17-3*w+1*st-4*st,2,-7) if near else V(30-3*w-4*st,-s.B*1.55,-6));t=t+V(0,0,1*s1);pole=V(-.2,g*.5,-1);Rh=RY(0+4*w+10*st) if near else RY(10)
            elif near and arm in('swing','punch'):
                a=V(rest[0]+2.5*s1,-3,rest[1]+1.5*c1);b=V(wind[0],-5,wind[1]);c=V(hit[0],4,hit[1]);t=S+(a*(1-w-st)+b*w+c*st if w+st<=1 else b);pole=V(-1,-.5,-.35);Rh=RY(rest[2]*(1-w-st)+wind[2]*w+hit[2]*st+4*s1)
            else:
                bs=V(6-10*s1*g*-1*1.0-3,g*4.5,-26*(s.p['ua_l'][2]-s.p['ha_l'][2])/31) if not both else None
                if both and w_hand is None: bs=V(rest[0]+2.5*s1,9-0,rest[1]+3)
                bs=bs+V(15*w-13*st,g*4*(w+st),13*w+6*st)+V(8*h,g*6,10*h)
                if arm=='punch' and off: bs=bs+V(*off)*(w+st)
                t=S+bs;pole=V(-1,g*.4,-.3)
            ru,rl=ik2(p_['ua'+q],p_['fa'+q],p_['ha'+q],None,pole)(S,t);Rc=M['chest'][0];o['ua'+q]=Rc.T@ru;o['fa'+q]=ru.T@rl
            if Rh is not None: o['ha'+q]=rl.T@Rh
        for i in range(getattr(s,'capen',0)): o[f'cp{i}']=RY(-(7 if i==0 else 2.5)-(3.4*s_(p-i*.9) if mv else 0)-9*st*(i<2)+6*w*(i<2))@RX(1.5*s_(p-i))
        return o
    def tool(s,fn,sc=.95,R=None,args=()): return s.hold(fn,'ha_r',s.p['ha_r']+V(.6,0,-4),R,sc,args)
# ---- heads: about 20 units tall, centre at the middle of the skull, looking to +X
def eye(x,y,z,r,iris='#ffb020',white='#e6dcc4',slit=False,yaw=14,b='root'):
    L=[]
    for sg in(1,-1):
        c=V(x,y*sg,z);d=V(c_(math.radians(yaw)),sg*s_(math.radians(yaw)),-.04);L+=[E(c,r,white,b,k=0),E(c+d*r*.9,r*.6,iris,b,op='paint',soft=.25),E(c+d*r*1.02,(r*.2,r*.2,r*.55) if slit else r*.32,'#040203',b,op='paint',soft=.2)]
    return L
EYE=dict(rough=.05,sss=0,var=.05,bump=0,Coat_Weight=1)
def h_goblin(c='#6f9a3c',d='#4c7028'):
    return [E((0,0,1),(9.6,8.6,8.8),c),E((3,0,-5),(7.6,6.6,5),c),C((8,0,-.4),(16.5,0,-4),2.4,1.5,c),E((9,0,-1),(2.6,2.4,2.6),c)]+mir([E((6.4,4.6,3.6),(3.6,3.4,1.5),d),E((7,4.4,-2.6),(3,2.6,2.4),c),P([(0,8,1),(-4,15,4),(-9,23,8)],[3.8,3.2,.5],c),E((-3.5,14,3.4),(1.2,6.5,2.2),'#a86a4a',R=RZ(0),op='sub',k=1),E((8,3.6,.9),(2.5,2.2,1.9),'#2a3a14',op='sub',k=1)])+[E((9.8,0,-6.2),(4,5.4,1.3),'#3a0f10',op='sub',k=.8)]
def h_goblin_x(): return mir([C((10.4,2.6,-7),(11.2,2.8,-3.6),.8,.1,'#e8dcae'),C((9.6,4,-7),(10,4.4,-4.4),.6,.1,'#e8dcae'),C((11,1,-5),(11,1,-7),.6,.2,'#d8cc9a')])
def h_orc(c='#5c7f3e',d='#3f5c2a'):
    return [E((-1,0,2),(9.6,8.8,9),c),E((4,0,-6),(9,8.4,6),c),E((8.6,0,.2),(2.6,3.6,2),c),C((5,-5,4.6),(5,5,4.6),2.7,2.7,d)]+mir([E((9.8,1.8,-.6),(1.6,1.4,1.3),c),E((5,6,-2),(3.4,2.8,3),c),P([(-1,8.4,1),(-4,13,3),(-7,16,5)],[2.6,1.8,.3],c),E((8,3.6,1.6),(2.2,2,1.4),'#1c2a10',op='sub',k=.8),E((10.8,1.6,-1.6),(.9,.8,.7),'#16200c',op='sub',k=.4)])+[E((11,0,-5.6),(4,6.4,1.1),'#2e0c0e',op='sub',k=.8),E((10.6,0,-8),(3,5.6,1.8),c,k=1.5)]
def h_orc_x(): return mir([P([(10.6,4.4,-7.4),(12.4,5,-3.6),(11.8,5.4,.4)],[1.5,1.1,.12],'#eadfb8'),C((12.2,1.8,-6.6),(12.6,1.9,-4.4),.7,.2,'#e0d4a8')])
def h_skull(c='#d8cbab',d='#1a1210'):
    return [E((-1.5,0,2.4),(10.4,8.6,9.2),c),E((5,0,-3.6),(5.6,5.4,5),c),C((6.4,-5,3.8),(6.4,5,3.8),1.8,1.8,c)]+mir([C((6,5.4,-1.4),(-1,8,-1.6),1.5,1.2,c),E((8.2,3.7,.9),(3.6,2.9,3),d,op='sub',k=1),E((-1,8.8,-4),(4,2.4,4),None,op='sub',k=2),E((10.4,1.0,-3.4),(2.4,.85,2),d,op='sub',k=.4)])+[E((9.6,2.0*i*.82,-7.4),(.9,.75,1.5),'#e8dfc4',k=.25) for i in range(-3,4)]
def h_jaw(c='#cfc09c'): return mir([P([(-1.5,6.8,-3),(0,6.4,-9.6),(7.4,3.6,-12)],[1.4,1.6,1.7],c),C((7.4,3.6,-12),(8.8,0,-12.2),1.7,1.9,c)])+[E((9.0-abs(i)*.42,2.0*i*.8,-10.1),(.8,.7,1.3),'#e8dfc4',k=.25) for i in range(-3,4)]
def h_man(c='#c08a64',old=0,brow='#2a1a12',beard=None,ear=1):
    L=[E((-1.6,0,2.6),(9.8,7.8,8.8),c),E((3.4,0,-4.2),(6.4,6,6.8),c),E((6.6,0,-9.4),(3,3.4,2.4),c),C((6.6,-3.9,3.6),(6.6,3.9,3.6),1.7,1.7,c),P([(8.2,0,2.6),(10.8,0,-1.4),(10.6,0,-2.8)],[1.2,1.5,1.7],c)]+mir([E((5.4,4.6,-2),(2.8,2.2,2.2),c),E((8.8,1.7,-2.6),(1.2,1.1,1),c),E((8.4,3.2,1),(2.0,2.1,1.4),'#7a4a34',op='sub',k=.8),E((8.9,3.3,3.9),(1.3,2.7,.75),brow,op='paint',soft=.7)]+([E((-1.4,8,-.2),(2.2,1.1,3.2),c)] if ear else []))+[E((9.4,0,-5.7),(1.7,2.9,.55),'#7a2f2a',k=.5),E((9.2,0,-6.8),(1.6,2.5,.7),'#9a4a40',k=.6)]
    if beard: L+=[E((6.0,0,-8.6),(4.6,5.6,5.4),beard,k=1.2),E((9.6,0,-4.5),(1.4,3.6,.8),beard,k=.6)]+mir([E((3,5.4,-5.4),(3.4,1.8,4.6),beard,k=1)])
    return L
def h_yeti(c='#e8eef2',f='#7d98b0'):
    return [E((-1,0,3),(10,9.4,10),c),E((6,0,-1.4),(5.6,6.8,7.6),f),E((9.4,0,-5),(4,5,3.6),f),C((8.4,-4.4,3.6),(8.4,4.4,3.6),2,2,'#5d7890'),E((11,0,-1.6),(1.8,2.6,1.5),'#3a4a5c')]+mir([E((10.2,3.2,1),(2,2,1.5),'#28323e',op='sub',k=.7)])+[E((12.6,0,-6.4),(3,4.2,1.3),'#3a1218',op='sub',k=.6)]
