from biped import *
import zoo1
from zoo1 import eyes
from zoo2 import crown,flesh,CL,LT
from zoo4 import MT,GL
def crag(a=1.7,s=.16):
    def d(p):
        u,v=worley(p*s);return a*(1.0*np.clip((v-u)*-3+.55,0,1)*1.6)+a*.7*fbm(p*.22)
    return d
STONE=dict(kind='rock',rough=.85,var=.6,ns=.07,bump=.7,bs=.45,bd=1.2,sss=0)
def golemy(kind):
    big=kind=='golem';idol=kind=='idol';c={'rocky':'#6f5e4c','golem':'#59607c','idol':'#66705a'}[kind];g={'rocky':'#ff8a20','golem':'#ffb020','idol':'#40ffb0'}[kind]
    b=Biped(L=24 if not big else 27,T=38 if not big else 42,B=22 if not big else 26,lw=17 if not big else 21,hw=9.5 if not big else 12,al=18 if not big else 21,fl=18 if not big else 23,hs=1,neck=-3);hc=b.hc+V(5,0,0);p=b.p;z=b.z;L=b.L;w=b.lw*.5
    R1=lambda a,bb,cc:RZ(a)@RY(bb)@RX(cc);X=lambda *a,**k:B(*a,k=.8,**k)
    if idol:
        # carved temple blocks
        def cut(q): return .35*fbm(q*.25)+.9*np.clip(1-np.abs((q[...,2]%9.5)-.6)*1.6,0,1)
        b.soft([B((0,0,L+T_*.5),(13,17,T_*.56),2.5,c,'chest' if 0 else 'root') for T_ in(20,)]+[B((1,0,z-9),(15,20,12),3,c,'chest'),B((13,0,z-10),(4,11,7),1.5,'#7a8468','chest',k=.4)]+mir([B((p['ua_l']+p['fa_l'])/2,(7,6.6,11),2,c,'ua_l'),B((p['fa_l']+p['ha_l'])/2,(7.6,7.4,11),2,c,'fa_l'),B(p['ha_l']+V(1,0,-4),(7.4,7,6.4),2.4,c,'ha_l'),B((p['th_l']+p['sh_l'])/2,(7.6,7.6,8),2,c,'th_l'),B((p['sh_l']+p['ft_l'])/2+V(0,0,-1),(8,8,7),2,c,'sh_l'),B(p['ft_l']+V(3,0,-1),(10,8.4,4),1.6,c,'ft_l')]),res=.95,k=.8,disp=cut,ws=1.0,**STONE)
        H=[B((0,0,2),(12.6,14,13),2.6,c),B((12,0,-1),(3.6,3,6),1.2,'#7a8468',k=.5),B((11.6,0,7.6),(3.6,12.4,2.2),1,'#7a8468',k=.4)]+mir([B((13,6,2.6),(4,3.4,2.8),1,'#12160e',op='sub',k=.4),B((0,15,-1),(4.4,2.6,8),1.4,'#7a8468',k=.4),E((3,16,-8),(2.6,2.6,2.6),'#b88a30',k=.2)])+[B((13,0,-8),(4,9.4,2.6),.8,'#12160e',op='sub',k=.4)]
        b.soft(at(H,hc,1.0),res=.8,k=.8,disp=lambda q:.3*fbm(q*.3),**STONE);b.soft(at([B((11.4,i*2.7,-8+s*1.7),(1.4,1.05,1.3),.3,'#a8a88c') for i in(-3,-2,-1,0,1,2,3) for s in(-1,1)],hc,1),res=.45,k=0,rough=.7,sss=0)
        b.soft(at(mir([E((11.6,6,2.6),2,g)]),hc,1),res=.4,k=0,glow=5,**GL)
        cl=['#b82a20','#d89a20','#1f8a6a','#2a5aa8'];ft=[]
        for i in range(-4,5): a=math.radians(i*17);d=V(-.15,s_(a),c_(a));b0=V(-4,0,8)+d*9;ft+=P([b0,b0+d*9+V(-1,0,0),b0+d*(19-abs(i)*.9)+V(-3,0,0)],[1.6,2.6,.5],cl[abs(i)%4],k=.3)
        b.soft(at(ft,hc,1),res=.55,k=.3,rough=.7,sss=0,bump=.6,bs=2);b.soft(at([T((-1,0,9),13.4,2.2,'#b88a30',sq=.9)],hc,1),res=.6,k=0,**MT)
        b.soft([E((q[0],q[1],q[2]),(5,5,3),'#3f6a2c',n,k=3) for q,n in(((-2,-18,z+1),'chest'),((3,17,z+1),'chest'),((-6,4,z+3),'chest'))]+P([(8,-20,z),(14,-17,z-14),(14,-14,z-26),(12,-15,z-36)],[1.1,1,.9,.4],'#4c8a34','chest')+P([(9,19,z),(14,16,z-10),(14,13,z-20)],[1.1,1,.4],'#4c8a34','chest'),res=.6,k=1.4,disp=lambda q:.7*fbm(q*.5),rough=.9,sss=0,bump=.8);b.hold(club,'ha_r',p['ha_r']+V(1,0,-4),None,1.3)
    else:
        rg=np.random.RandomState(5);bl=lambda c_,h,n,**k:E(c_,h,c,n,k=1.4,**k)
        L_=[bl((1,0,L+7),(15,17,12),'root'),bl((2,0,z-11),(19,22,17),'chest'),bl((-7,0,z-2),(12,19,10),'chest'),E((13,8,z-8),(8,9,9),c,'chest',k=1),E((13,-8,z-8),(8,9,9),c,'chest',k=1),E((13,0,L+12),(6,10,8),c,'root',k=1)]+mir([bl(p['ua_l']+V(0,1,2),(w*1.35,w*1.3,w*1.2),'ua_l'),bl((p['ua_l']+p['fa_l'])/2,(w*.95,w*.95,w*1.15),'ua_l'),bl(p['fa_l']*.55+p['ha_l']*.45,(w*1.2,w*1.2,w*1.35),'fa_l'),bl(p['ha_l']+V(1,0,-3),(w*1.2,w*1.1,w*1.0),'ha_l'),bl((p['th_l']+p['sh_l'])/2,(w*1.0,w*1.0,w*.95),'th_l'),bl((p['sh_l']+p['ft_l'])/2,(w*1.0,w*1.0,w*.85),'sh_l'),bl(p['ft_l']+V(3,0,-1),(w*1.35,w*1.1,w*.5),'ft_l')])+[B((0,0,-6),(60,60,6),.5,None,op='sub',k=.5)]
        for i in range(4): L_+=mir([E(p['ha_l']+V(w*.9,(i-1.5)*w*.5,-6),(w*.38,w*.27,w*.5),c,'ha_l',k=.6)])
        b.soft(L_,res=1.0,k=1.4,disp=crag(1.9,.15),ws=1.2,**STONE)
        H=[E((0,0,1),(11,10.6,11),c),E((6,0,-6),(8,9,6),c,k=1),C((8.6,-7,5),(8.6,7,5),3,3,c,k=1),E((11,0,-1),(2.4,2.6,3),c,k=1)]+mir([E((11.4,4.4,1),(3.6,2.8,2.4),'#0e0c10',op='sub',k=.6)])+[E((13.6,0,-7),(4,7,1.5),'#0e0c10',op='sub',k=.5)]
        b.soft(at(H,hc,1.0),res=.7,k=1.4,disp=crag(1.1,.2),**STONE);b.soft(at(mir([E((9.8,4.3,1),1.7,g)]),hc,1),res=.35,k=0,glow=5,**GL)
        # light in the cracks
        cr=[]
        for s in(1,-1):
            for ch in ([(20.4,3*s,z-6),(19.4,8*s,z-9),(17,14*s,z-6)],[(20,3*s,z-14),(18,9*s,z-17),(17,12*s,z-22)]): cr.append(P(ch,[.9,1.0,.3],g,'chest'))
        b.soft(cr+[E((21.4,0,z-10),(1.6,3.4,3.4),g,'chest')],res=.45,k=.6,disp=lambda q:.3*fbm(q*.8),glow=4,**dict(sss=0,bump=0))
        if big:
            b.soft(at(mir([P([(0,8,8),(0,15,12),(4,20,21)],[4,3,.3],'#b8a888')]),hc,1.05),res=.6,k=.5,disp=lambda q:.3*np.sin(q[...,2]*1.8),rough=.6,bump=.5,sss=0)
            b.soft([E((-8,-17,z+4),(8,8,4),'#40682c','chest'),E((-6,18,z+3),(8,7,4),'#4a7030','chest'),E((-10,3,z+6),(9,8,3.4),'#40682c','chest')],res=.9,k=3,disp=lambda q:.9*fbm(q*.4),rough=.95,sss=0,bump=.8,fur=dict(n=7000,l=2.6,w=.24,grav=-.2,jit=.7))
        else: b.soft([E((8,-13,z-3),(2,2,2),'#e0b040','chest'),E((17,6,L+14),(2.2,2.2,2.2),'#e0b040','root'),E((14,-10,L+9),(1.8,1.8,1.8),'#e0b040','root'),E((4,-24,z-1),(2.2,2,2),'#e0b040','ua_r')],res=.4,k=0,disp=lambda q:.5*fbm(q*.6),rough=.25,Metallic=1,sss=0)
    return b,lambda f:b.pose(f,stride=11,lift=7,arm='swing' if idol else 'punch',crouch=2,lean=9 if not idol else 5,rest=(17,-27,34) if idol else (13,-30,-60),wind=(-12,20,120) if idol else (-6,27,60),hit=(32,-14,-22) if idol else (36,-20,-40),off=(10,0,10) if big else None,heavy=.8)
def ginger():
    b=Biped(L=22,T=27,B=13,lw=11,hw=6.6,al=15,fl=13,hs=1.2,neck=-1);hc=b.hc;p=b.p;c='#a8622a';ic='#fdf6ea'
    K=dict(rough=.8,var=.35,ns=.3,bump=.6,bs=.9,sss=.1);D=lambda q:.35*fbm(q*.4)
    b.soft([E((0,0,34),(9,14,16),c,'root'),E((0,0,43),(8.6,14.6,10),c,'chest')]+b.arms(c,1.2)+b.legs(c,1.2)+b.hands(c,1.5)+[E(p['ft_l']*V(1,g,1)+V(2,0,-.5),(8.4,6.4,5),c,'ft'+q) for q,g in(('_l',1),('_r',-1))]+[B((0,0,-6),(60,60,6),.5,None,op='sub',k=.5)],res=.8,k=3,disp=D,**K)
    b.soft(at([E((0,0,1),(9.6,12.6,12.4),c),E((9.4,0,-5),(3,6,1.7),'#4a220c',op='sub',k=.8),E((6.6,8.6,8.6),(5,4,4),None,op='sub',k=1)],hc,1.1),res=.65,k=2,disp=D,**K)
    b.soft(at(mir([E((8.2,4.6,3),(2.4,2.9,3.2),ic)])+[P([(6,-9,-2),(7.6,-6.4,-6.4)],[.8,.8],ic),P([(6,9,-2),(7.6,6.4,-6.4)],[.8,.8],ic)],hc,1.1),res=.4,k=.8,rough=.3,sss=.3,bump=.1);b.soft(at(mir([E((10.4,4.4,2.6),(1,1.5,1.8),'#1c0c08'),P([(8.6,2,7.6),(8,7.4,8.6)],[.9,.8],'#5a2c10')]),hc,1.1),res=.3,k=0,rough=.1,sss=0,Coat_Weight=1)
    b.soft([E((9.4,0,31+i*6.4),(1.9,2.3,2.3),['#c01838','#20883a','#c01838'][i],'root' if i<2 else 'chest') for i in range(3)],res=.35,k=0,rough=.08,sss=.2,bump=0,Coat_Weight=1)
    zz=[]
    for q,g in(('_l',1),('_r',-1)):
        for bn,j,r in(('fa'+q,p['fa_l']*.4+p['ha_l']*.6,6.7),('sh'+q,p['sh_l']*.35+p['ft_l']*.65,7.0)):
            j=j*V(1,g,1);n=18;pts=[j+V(r*c_(a*6.283/n),r*s_(a*6.283/n),1.1*(-1)**a) for a in range(n+1)];zz.append(P(pts,[.75]*(n+1),ic,bn))
    b.soft(zz,res=.4,k=.6,rough=.3,sss=.3,bump=.1);b.hold(cane,'ha_r',p['ha_r']+V(.6,0,-4),None,.78)
    return b,lambda f:b.pose(f,stride=11,lift=7,crouch=2,lean=5,rest=(18,-13,50))
def lolly():
    b=Biped(L=30,T=26,B=10.5,lw=7,hw=5.2,al=15,fl=15,hs=1.0,neck=10);hc=b.hc+V(-2,0,5);p=b.p;c='#e8dcd0'
    b.soft(b.torso('#2f8fa8',.6)+b.arms('#2f8fa8',.6)+b.legs('#e8e0ea',.6),res=.75,k=2.4,**dict(CL,bs=1.4));b.soft(b.hands('#f4b8d0',1.2)+b.feet('#c02058',1.2,top=.35),res=.6,k=1.2,rough=.25,sss=.1,Coat_Weight=.6);b.soft([C((-1,0,b.z-6),hc+V(0,0,-10),1.9,1.9,c,'head')],res=.5,k=0,rough=.6)
    # swirl painted on the disc
    def sw():
        m=M('candy2','#ffffff') if 0 else bpy.data.materials.new('sw');m.use_nodes=True;nt=m.node_tree;P_=nt.nodes['Principled BSDF'];N=nt.nodes.new;Lk=nt.links.new;tc=N('ShaderNodeTexCoord');sp=N('ShaderNodeSeparateXYZ');Lk(tc.outputs['Object'],sp.inputs[0])
        at_=N('ShaderNodeMath');at_.operation='ARCTAN2';Lk(sp.outputs[1],at_.inputs[0]);Lk(sp.outputs[2],at_.inputs[1]);ln=N('ShaderNodeVectorMath');ln.operation='LENGTH';Lk(tc.outputs['Object'],ln.inputs[0]);mu=N('ShaderNodeMath');mu.operation='MULTIPLY_ADD';mu.inputs[1].default_value=.42;Lk(ln.outputs['Value'],mu.inputs[0]);Lk(at_.outputs[0],mu.inputs[2]);x3=N('ShaderNodeMath');x3.operation='MULTIPLY';x3.inputs[1].default_value=3;Lk(mu.outputs[0],x3.inputs[0]);sn=N('ShaderNodeMath');sn.operation='SINE';Lk(x3.outputs[0],sn.inputs[0]);r=N('ShaderNodeValToRGB');r.color_ramp.elements[0].position=.46;r.color_ramp.elements[1].position=.54;r.color_ramp.elements[0].color=(.75,.01,.10,1);r.color_ramp.elements[1].color=(.92,.86,.82,1);mr=N('ShaderNodeMapRange');mr.inputs[1].default_value=-1;Lk(sn.outputs[0],mr.inputs[0]);Lk(mr.outputs[0],r.inputs[0]);Lk(r.outputs[0],P_.inputs['Base Color']);P_.inputs['Roughness'].default_value=.08;P_.inputs['Coat Weight'].default_value=1;P_.inputs['Subsurface Weight'].default_value=.2
        lathe([(-6.4,2),(-6,12),(-4.4,15.4),(-1.6,17),(1.6,17),(4.4,15.4),(6,12),(6.4,2)],m,seg=64)
    b.hold(sw,'head',hc,RZ(6)@RY(4),1.0)
    b.soft(at(eyes(6.6,5,2.6,3.3,'root','#2a78c0',look=(1,0,0))+[],hc),res=.35,k=0,**EYE);b.soft(at(mir([C((8.6,2,7.4),(7.6,8,9),1.2,1.0,'#5a0a24')])+[E((6.8,0,-6),(1.6,5,2.4),'#3a0614')],hc),res=.4,k=.3,rough=.4,sss=0);b.soft(at([B((8,i*2.2,-5),(.6,1,.9),.25,'#fff6ea') for i in(-1.5,-.5,.5,1.5)],hc),res=.3,k=0,rough=.2)
    b.soft(mir([E((8.4,5,b.z-4),(2.6,5,3.4),'#c02058','chest')])+[E((9.4,0,b.z-4),(2.4,2.2,2.2),'#c02058','chest')],res=.5,k=.6,rough=.5,sss=0);b.hold(w_plasma,'ha_r',p['ha_r']+V(.6,0,-4),None,.72)
    return b,lambda f:b.pose(f,stride=11,lift=8,arm='aim',crouch=2,lean=3),dict(yaw=38)
def robot(boss=False):
    b=Biped(L=31,T=33,B=17 if not boss else 21,lw=11 if not boss else 14,hw=7.4 if not boss else 9.4,al=17,fl=16,hs=1,neck=2);p=b.p;z=b.z;L=b.L;hc=b.hc+V(2,0,0);w=b.lw*.5;c='#7e8a9c' if not boss else '#8a3428';d='#2c323e';g='#ff5a20' if not boss else '#40e8ff';Bx=b.B
    M1=dict(MT,ns=.16,var=.45);X=lambda ce,h,n,col=c,r=1.6,**k:B(ce,h,r,col,n,k=.3,**k)
    b.soft([X((0,0,z-9),(12.4,Bx*.92,11.4),'chest',r=4),X((11.4,0,z-10),(3,Bx*.62,7),'chest','#9aa6b8' if not boss else '#a8a49c',1.4),X((0,0,L+2),(9.4,Bx*.66,6),'root',r=2.4)]+[T((0,0,L+9+i*2.6),7.4,1.5,d,'root',k=.2) for i in range(3)]+mir([X((-8,Bx*.5,z-4),(5,4,9),'chest',d,1.6)]),res=.75,k=.4,**M1)
    b.soft(mir([E(p['ua_l']+V(0,1,1),(w*1.6,w*1.5,w*1.6),c,'ua_l',k=.3),C(p['ua_l'],p['fa_l'],w*.62,w*.62,d,'ua_l',k=.3),E(p['fa_l'],(w*.95,w*.95,w*.95),'#9aa6b8','fa_l',k=.3),C(p['fa_l']+(p['ha_l']-p['fa_l'])*.25,p['ha_l'],w*1.0,w*1.12,c,'fa_l',k=.3),C(p['th_l'],p['sh_l'],w*.8,w*.8,d,'th_l',k=.3),X((p['th_l']+p['sh_l'])/2+V(1,0,0),(w*1.05,w*1.05,5.4),'th_l'),E(p['sh_l']+V(1,0,0),(w*1.05,w*1.05,w*1.05),'#9aa6b8','sh_l',k=.3),X((p['sh_l']+p['ft_l'])/2+V(-.4,0,-.6),(w*1.15,w*1.15,6.4),'sh_l',r=2),X(p['ft_l']+V(3,0,-1.4),(w*2,w*1.35,3.2),'ft_l',d,1.4)])+[T(p['ha_l']*V(1,s,1)-(p['ha_l']-p['fa_l'])*V(1,s,1)*k_,w*1.2,.7,g if 0 else d,'fa_l' if s>0 else 'fa_r',k=.2) for s in(1,-1) for k_ in(.1,.4)],res=.7,k=.4,**M1);b.soft(b.hands(d,1.2),res=.55,k=.8,**M1)
    b.soft(at([X((0,0,0),(10,9.4,9),'root',r=3.4),X((9.4,0,1.6),(2.4,8,3.2),'root','#0a0c12',1),X((9.6,0,-6),(2,5.6,2),'root',d,.6)]+[X((11.4,i*2.2,-6),(.8,.55,1.6),'root','#0a0c12',.2) for i in(-2,-1,0,1,2)]+mir([C((0,9,0),(0,12.4,0),3.6,3.2,d,k=.3)])+([C((-2,5,8),(-4,6,19),.7,.5,d,k=.3)] if not boss else mir([P([(-2,7,7),(-4,12,14),(-2,14,22)],[2.6,2,.3],'#9aa6b8',k=.3)])),hc,1.02),res=.5,k=.4,**M1)
    b.soft(at(mir([E((11.4,3.6,1.8),(1,1.8,1.7),g)])+([E((-4,6,20),1.8,g)] if not boss else []),hc,1.02)+[E((14.4,0,z-10),(1.4,4.4,4.4),g,'chest')],res=.35,k=0,glow=5,**GL)
    b.soft(mir([E((14.4,Bx*.5,z-4-i*4),(.6,.8,.8),'#d8d8d8','chest') for i in range(3)])+[T((14,0,z-10),5,.9,'#c8ccd4','chest',R=RY(90))],res=.35,k=0,**MT)
    if boss:
        b.soft([P([(x_,s*12,z+2),(x_-3,s*13,z+14)],[3,2.6],d,'chest') for s in(-1,1) for x_ in(-10,)]+[X((-12,0,z-10),(6,13,12),'chest',d,2)]+mir([X(p['ua_l']+V(0,3,9),(9,5,4),'ua_l',r=1.5)]+[C(p['ua_l']+V(8,1+j*4,9),p['ua_l']+V(12,1+j*4,9),1.8,1.8,'#d8b040','ua_l',k=.1) for j in(0,1)]),res=.7,k=.4,**M1)
        b.hold(w_minigun,'ha_r',p['ha_r']+V(1,0,-2),None,1.05)
    else: b.hold(w_plasma,'ha_r',p['ha_r']+V(.6,0,-4),None,.85)
    return b,lambda f:b.pose(f,stride=11,lift=8,arm='aim',crouch=1.5,lean=2)
def cake():
    b=Biped(L=19,T=40,B=26,lw=12,hw=11,al=16,fl=15,hs=1,neck=0);p=b.p;L=b.L;pk='#f0a8c8';cr='#f8ecdc';br='#7a4424'
    be=b;b.rig.b['cd']=('chest',V(0,0,80))
    def drip(z0,r,col,bn,n=17,sd=0):
        o=[C((0,0,z0-2.2),(0,0,z0),r+1.0,r+.4,col,bn,k=2)]
        rg=np.random.RandomState(sd)
        for i in range(n): a=i*6.283/n;l=3+7*rg.rand();o.append(C((r*c_(a),r*s_(a),z0-1),((r+.8)*c_(a),(r+.8)*s_(a),z0-l),2.2,2.0,col,bn,k=1.6))
        return o
    def tier(z0,z1,r,bn): return [C((0,0,z0+3),(0,0,z1-3),r-3+3,r,br,bn,k=.1),B((0,0,z0-20),(60,60,20),.3,None,op='sub',k=.4),B((0,0,z1+20),(60,60,20),.3,None,op='sub',k=.4)]
    CK=dict(rough=.9,var=.5,ns=.25,bump=.8,bs=.8,sss=.05);IC=dict(rough=.28,var=.12,sss=.4,ssr=(5,2,2),bump=.12,Coat_Weight=.3)
    for z0,z1,r,bn in((17,40,29,'root'),(40,60,22,'chest'),(60,76,15,'chest')):
        b.soft([C((0,0,z0+r*.0),(0,0,z1),r,r-.8,br,bn),B((0,0,z0-30),(70,70,30),.6,None,op='sub',k=.8),B((0,0,z1+30),(70,70,30),.6,None,op='sub',k=.8)],res=1.0,k=1,disp=lambda q:.35*fbm(q*.5),**CK)
        b.soft([T((0,0,(z0+z1)/2-1),r-.1,1.5,cr,bn)],res=.7,k=0,**IC);b.soft(drip(z1+1.4,r-1.6,pk if bn!='chest' or z0>50 else '#fdf4ea',bn,sd=int(r))+[B((0,0,z1+31.6),(70,70,30),.5,None,op='sub',k=2.4)],res=.85,k=2,**IC)
        b.soft([E(((r-2)*c_(a),(r-2)*s_(a),z1+1.6),(3,3,2.6),cr,bn,k=1) for a in np.arange(0,6.28,6.283/round(r*.75))],res=.75,k=1,**IC)
    b.soft([E((11*c_(a),11*s_(a),80),(3,3,3.6),'#c01028','chest') for a in(-1.4,-.5,.4,1.3,2.3,3.4)],res=.5,k=0,rough=.12,sss=.25,var=.2,bump=.5,bs=1.6,Coat_Weight=.6)
    b.soft([C((x,y,77),(x,y,93),1.6,1.6,q,'cd',k=0) for x,y,q in((5,0,'#40a0e0'),(-3,5,'#f0c830'),(-3,-5,'#50c050'))],res=.4,k=0,rough=.4);b.soft([P([(x,y,94),(x,y,97),(x,y,102)],[1.2,1.9,.2],'#ffb030','cd') for x,y in((5,0),(-3,5),(-3,-5))],res=.35,k=.6,glow=2.6,sss=0,bump=0)
    b.soft(eyes(19.4,8.4,52,5,'chest','#b01040',look=(1,.1,-.05)),res=.45,k=0,**EYE);b.soft(mir([C((23,3,58.6),(19,14,61),1.9,1.5,'#4a1c14','chest')]),res=.5,k=0,rough=.5,sss=0)
    b.rig.b['mo']=('root',V(20,0,34));b.soft([E((27.4,0,32),(3.4,14.4,6),'#2a0a10','root')],res=.6,k=0,rough=.4,sss=0);te=[]
    for i in range(-4,5): x=29.4-abs(i)*.42;te+=[C((x,i*2.7,37-abs(i)*.45),(x+.4,i*2.7,32.6),1.5,.15,'#fff2d8','root'),C((x,i*2.7+1.3,27+abs(i)*.4),(x+.4,i*2.7+1.3,31),1.4,.15,'#fff2d8','root')]
    b.soft(te,res=.4,k=0,rough=.2);b.soft(b.arms(pk,.6)+b.hands('#fdf4ea',1.45),res=.75,k=2.4,**IC);b.soft(b.legs(pk,.8)+b.feet('#c01848',1.6),res=.75,k=2,rough=.25,sss=.15,bump=.1,Coat_Weight=.5)
    b.hold(cane,'ha_r',p['ha_r']+V(1,0,-4),None,1.25)
    def pose(f):
        o=b.pose(f,stride=8,lift=6,crouch=1,lean=1,rest=(-2,-24,80),wind=(-6,26,122),hit=(31,6,2),heavy=.7);q=cyc(f)[0];o['cd']=RY(3*s_(q));return o
    return b,pose,dict(yaw=56,el=11)
def dragon(ice=False):
    c,bl,dk,mb,me=('#8a1f16','#c89a5a','#3a0e0c','#5a1410','#c8501c') if not ice else ('#3a6fa8','#c8dcea','#183450','#285078','#88c8f0')
    nk=[(17,0,58),(27,0,70),(34,0,83),(42,0,94),(53,0,99)];tl=[(-22,0,40),(-38,0,31),(-52,0,21),(-64,0,14),(-76,0,15),(-86,0,24)]
    B0={'root':(None,(0,0,44)),'chest':('root',(6,0,48)),'hd':('n3',nk[4]),'jw':('hd',(56,0,95))}
    for i in range(4): B0[f'n{i}']=('chest' if i==0 else f'n{i-1}',nk[i])
    for i in range(5): B0[f't{i}']=('root' if i==0 else f't{i-1}',tl[i])
    J={}
    for q,g in(('_l',1),('_r',-1)):
        m=V(1,g,1);J.update({'th'+q:V(-14,10,40)*m,'sh'+q:V(-6,14,22)*m,'ft'+q:V(-15,14,7)*m,'ua'+q:V(14,9,42)*m,'fa'+q:V(8,13,23)*m,'ha'+q:V(17,13,6)*m})
        B0.update({'th'+q:('root',J['th'+q]),'sh'+q:('th'+q,J['sh'+q]),'ft'+q:('sh'+q,J['ft'+q]),'ua'+q:('chest',J['ua'+q]),'fa'+q:('ua'+q,J['fa'+q]),'ha'+q:('fa'+q,J['ha'+q])})
    be=Beast(B0);j=J;SC=dict(kind='scale',rough=.32,var=.5,ns=.1,bump=.55,bs=.42,sss=.05,Coat_Weight=.35)
    body=[E((-8,0,42),(20,13,14),c),E((9,0,46),(16,13.4,16),c,'chest'),P(nk,[10,8,6.8,6,6],c,['n0','n1','n2','n3']),P(tl,[10,8,6,4.4,3,1.2],c,[f't{i}' for i in range(5)]),E((6,0,37),(17,9,10),bl,'chest',cs=1.6),E((-8,0,33),(14,8,8),bl,'root',cs=1.6)]+[E(np.array(nk[i])*(1-t)+np.array(nk[i+1])*t+V(5.4-i*.5,0,-3.2),(4.6-i*.35,5.4-i*.6,3.4),bl,f'n{i}',cs=.8,k=1) for i in range(4) for t in(.0,.5)]
    legs=mir([E(j['th_l'],(11,7.4,12),c,'th_l'),C(j['th_l'],j['sh_l'],8,5.4,c,'th_l'),C(j['sh_l'],j['ft_l'],5,3.4,c,'sh_l'),C(j['ft_l'],j['ft_l']+V(5,0,-3),3.4,3.4,c,'ft_l'),E(j['ua_l'],(7.4,6,9),c,'ua_l'),C(j['ua_l'],j['fa_l'],6,4.2,c,'ua_l'),C(j['fa_l'],j['ha_l'],4,3,c,'fa_l')]+[C(j[a]+V(5 if a=='ft_l' else 2,0,-3),j[a]+V(13 if a=='ft_l' else 9,i*3.4,-4),2.8,1.9,c,a) for a in('ft_l','ha_l') for i in(-1,0,1)])
    be.soft(body+legs,res=1.05,k=4,disp=lambda p:.45*fbm(p*.2),**SC)
    be.soft(mir([C(j[a]+V(13 if a=='ft_l' else 9,i*3.4,-4),j[a]+V(18 if a=='ft_l' else 14,i*4.0,-6),1.6,.15,'#1c1614',a) for a in('ft_l','ha_l') for i in(-1,0,1)]),res=.5,k=0,rough=.2,sss=0,Coat_Weight=.6)
    h=V(55,0,100);be.soft([E(h+V(-1,0,1),(9.6,8.2,7.6),c,'hd'),C(h+V(4,0,-.6),h+V(21,0,-2.6),6.2,4.2,c,'hd'),E(h+V(22,0,-1.6),(4.4,4.6,3.6),c,'hd'),B(h+V(16,0,-10),(20,12,6),1,None,op='sub',k=1)]+mir([C(h+V(-2,5,5.4),h+V(9,4.4,4),2.4,1.6,dk,'hd'),E(h+V(24.6,2.2,.4),(1.5,1.1,1.0),'#180606',op='sub',k=.6),E(h+V(6,5.6,2),(2.8,2,1.9),'#1a0806',op='sub',k=.8)]),res=.6,k=2,**dict(SC,bs=.7))
    be.soft([C(h+V(-1,0,-6),h+V(19,0,-7.4),4.6,3,c,'jw'),B(h+V(12,0,-1),(20,12,4),1,None,op='sub',k=1),E(h+V(11,0,-4.6),(10,3.6,1.8),'#8a2c30','jw',k=.6)],res=.55,k=1.6,**dict(SC,bs=.7))
    hn='#d8c49a' if not ice else '#e8f6ff';be.soft(mir([P([h+V(-5,4.6,5),h+V(-15,8,11),h+V(-27,9,12)],[3,2.2,.2],hn,'hd'),P([h+V(-6,6.6,0),h+V(-14,10,0),h+V(-20,11,3)],[2,1.3,.15],hn,'hd'),P([h+V(-2,6,-6),h+V(-9,9,-9)],[1.6,.2],hn,'hd')]),res=.5,k=.4,disp=lambda q:.18*np.sin(np.linalg.norm(q-h,axis=-1)*1.9),rough=.4 if not ice else .08,bump=.3,sss=.1 if not ice else .5)
    te=[]
    for i in range(6): t=i/5;x=7+16*t;y=5.0-1.4*t;l=3.6 if i%2 else 2.6;te+=mir([C(h+V(x,y,-3.6),h+V(x+.4,y,-3.6-l),1.0,.1,'#f4ead0','hd'),C(h+V(x-1.2,y-.6,-5.6),h+V(x-1,y-.4,-5.6+l*.8),.9,.1,'#f4ead0','jw')])
    be.soft(te,res=.38,k=0,rough=.2);e=[]
    for g in(1,-1): cc=h+V(6.6,5.0*g,2.2);e+=[E(cc,2.1,'#ffc020' if not ice else '#60e8ff','hd'),E(cc+V(.5,2.0*g,.1),(.5,.9,1.7),'#080202','hd',op='paint',soft=.2)]
    be.soft(e,res=.3,k=0,glow=.9,**EYE)
    sp=[]
    for i in range(4):
        for t in(.15,.6): q=np.array(nk[i])*(1-t)+np.array(nk[i+1])*t;d=V(-.75,0,.66);sp.append(C(q+d*(8-i*.7),q+d*(15-i)+V(-2,0,0),2.4,.2,dk if not ice else hn,f'n{i}'))
    for x in(2,-6,-14,-21): sp.append(C((x,0,56 if x>-10 else 52),(x-4,0,66 if x>-10 else 61),2.8,.2,dk if not ice else hn,'chest' if x>0 else 'root'))
    for i in range(4): q=np.array(tl[i+1])*1.0;sp.append(C(q+V(0,0,5-i*.8),q+V(-4,0,12-i*1.6),2.2-i*.3,.2,dk if not ice else hn,f't{i+1}'))
    sp+=[C((-85,0,23),(-94,0,33),3,.3,dk if not ice else hn,'t4'),C((-85,0,23),(-90,6,29),2,.2,dk if not ice else hn,'t4'),C((-85,0,23),(-90,-6,29),2,.2,dk if not ice else hn,'t4')];be.soft(sp,res=.6,k=.4,rough=.35 if not ice else .08,bump=.3,sss=0 if not ice else .5)
    for q in('_l','_r'): be.wing((4,8,58),70,mb,me,'chest',q,bone_col=c,up=.22,r=1.1)
    be.rig.b['br']=('hd',h+V(24,0,-6));fc='#ffa028' if not ice else '#b8f0ff';be.soft([E(h+V(28,0,-6),5,fc,'br'),E(h+V(34,0,-6.6),4.4,fc,'br'),E(h+V(22,0,-5.6),3.4,fc,'br'),E(h+V(39,0,-6),2.8,fc,'br')],res=.55,k=3,disp=lambda q:1.3*fbm(q*.3),glow=1.0,sss=0,bump=0)
    def pose(f):
        p,w,s,hh=cyc(f);mv=f<10;br=s_(p) if mv else 0;o={'root':(RY(2*w-5*s+7*hh),(-6*w+7*s-5*hh,0,1.4*s_(2*p)*mv-1.5*w-2.5*s)),'chest':RY(1.4*br+9*w-6*s)}
        nw=[10,12,12,8];ns=[-14,-16,-12,-6]
        for i in range(4): o[f'n{i}']=RY(2.4*s_(p-i*.6)*mv+nw[i]*w+ns[i]*s+5*hh)@RZ(2.5*c_(p-i*.5)*mv)
        o['hd']=RY(-(sum(nw))*w*.92-sum(ns)*s*.95-3*br);o['jw']=RY(-(5+3*s_(2*p) if mv else 9+7*w+(26 if f==12 else 30)*(s>0)))
        for i in range(5): o[f't{i}']=RZ(9*s_(p-i*.8)*mv+5*w-7*s)@RY(3*c_(p-i*.7)*mv+4*w-3*s)
        a=24+20*s_(p) if mv else {10:46,11:58,12:22,13:8,14:40,15:26}[f]
        for q,g in(('_l',1),('_r',-1)): o['w0'+q]=RX(g*a)@RZ(g*-16);o['w1'+q]=RX(g*(-a*.3-4+8*(c_(p) if mv else 0)))
        M_=be.rig.mats(o)
        for up,lo,ft in(('th','sh','ft'),('ua','fa','ha')):
            for q,g in(('_l',1),('_r',-1)):
                par='root' if up=='th' else 'chest';S0=M_[up+q][0]@J[up+q]+M_[up+q][1];ph=p+(0 if (up=='th')==(g>0) else math.pi);t=J[ft+q]+V(7*s_(ph)*mv,0,max(0,c_(ph))*6*mv)
                if up=='ua' and g<0: t=t+V(8*s-4*w,0,16*w+4*s)
                ru,rl=ik2(J[up+q],J[lo+q],J[ft+q],None,V(1,0,0) if up=='th' else V(-1,0,0))(S0,t);R=M_[par][0];o[up+q]=R.T@ru;o[lo+q]=ru.T@rl;o[ft+q]=rl.T
        k=.01 if not s else (.7 if f==12 else 1.25);k=.55 if f==11 else k;o['br']=(None,None,k);return o
    return be,pose,dict(yaw=30,el=8)
def kraken():
    N=8;S_=7;B0={'root':(None,(0,0,40)),'mt':('root',(-4,0,56))};c='#7c2a46';u='#c89088';ch=[]
    for i in range(N):
        a=(i+.5)*2*math.pi/N;d=V(c_(a),s_(a),0);pts=[d*(12+0*0)+V(0,0,26)]+[d*r+V(0,0,z) for r,z in((24,20),(37,11),(50,6),(62,5),(72,9),(79,17),(80,26))];ch.append((a,pts))
        for j in range(S_): B0[f'k{i}{j}']=('root' if j==0 else f'k{i}{j-1}',pts[j])
    be=Beast(B0);L=[E((-6,0,72),(26,24,32),c,'mt'),E((2,0,45),(20,20,17),c),E((0,0,32),(18,18,11),c)];sk=[]
    for i,(a,pts) in enumerate(ch):
        rs=[8.4,7.4,6.4,5.4,4.3,3.2,2.1,.8];L.append(P(pts,rs,c,[f'k{i}{j}' for j in range(S_)]))
        for j in range(1,S_):
            for t in(.25,.75):
                q=np.array(pts[j])*(1-t)+np.array(pts[j+1])*t;r=rs[j]*(1-t)+rs[j+1]*t
                if j<S_-0: dv=np.array(pts[j+1])-np.array(pts[j]);dv/=np.linalg.norm(dv);sd=V(-s_(a),c_(a),0);dn=np.cross(dv,sd);dn=dn if dn[2]<0 or j>4 else -dn;L.append(E(q+dn*r*.35,(r*.7,r*.7,r*.7),u,f'k{i}{j}',cs=.4,k=.5));sk+=[(q+dn*r*.86+sd*r*.42*s,r*.34,f'k{i}{j}') for s in(-1,1)]
    L+=[E((-6+25*c_(a)*c_(e),23*s_(a)*c_(e),74+30*s_(e)),(4,4,4),'#5a1430','mt',op='paint',soft=3,a=.7) for a,e in((-1.2,.5),(-.4,1.0),(-1.9,.2),(-2.3,.9),(.3,.7),(-1.0,-.1),(-1.6,1.1),(1.2,.6))]+mir([E((15,11,49),(8,7,8.4),c,k=3)])
    be.soft(L,res=1.25,k=5,disp=lambda p:.6*fbm(p*.13)+.35*np.maximum(0,vnoise(p*.6)),rough=.24,var=.5,ns=.06,bump=.35,bs=.7,sss=.25,Coat_Weight=.55,Coat_Roughness=.2);be.soft([E(q,(r,r,r),'#f4d8cc',n) for q,r,n in sk],res=.75,k=0,rough=.3,sss=.2,bump=0)
    be.soft(eyes(19.6,12.4,50,5.6,'root','#ffc020',True,look=(1,.25,0)),res=.5,k=0,glow=.35,**EYE);be.soft(mir([C((25,5,55.6),(18,17.6,58),3,2.4,'#7a2240')]),res=.7,k=0,rough=.3,sss=.2,Coat_Weight=.8);be.soft([E((21.6,0,37),(3.4,6.4,4.6),'#2a0814')]+[P([(23,0,41),(28,0,38),(27,0,33)],[3.4,2.4,.2],'#2a2018')],res=.5,k=.5,rough=.2,sss=0,Coat_Weight=.8)
    def pose(f):
        p,w,s,h=cyc(f);mv=f<10;q=1+.03*s_(p)*mv-.06*w+.05*s;o={'root':(RY(5*w-9*s+9*h),(-5*w+6*s-4*h,0,2*s_(p)*mv+4*w+1*s+3),(.87,.87,.87)),'mt':(RY(3*s_(p-.8)*mv+7*w-10*s),None,(1/math.sqrt(q),1/math.sqrt(q),q))}
        for i,(a,pts) in enumerate(ch):
            ax=V(s_(a),-c_(a),0);front=max(0,c_(a))*(1 if s_(a)<0 else .8)
            for j in range(S_):
                e=(5+j*1.1)*s_(p-j*.8+i*1.3)*mv+(11*s_(i*2.1-j*.7) if not mv else 0)*.5;lift=front*([40,30,18,8,4,4,6][j]*w+[12,1,-7,-8,-5,-4,-6][j]*s);o[f'k{i}{j}']=rot(ax,e+lift+(2 if j<1 else 0))@RZ(3.5*c_(p-j*.6+i)*mv)
        return o
    return be,pose,dict(yaw=28,el=13)
Z={'m_rocky':lambda:golemy('rocky'),'b_golem':lambda:golemy('golem'),'b_idol':lambda:golemy('idol'),'m_ginger':ginger,'m_lolly':lolly,'m_robot':robot,'b_robot':lambda:robot(True),'b_cake':cake,'b_dragon':dragon,'b_ice':lambda:dragon(True),'b_kraken':kraken,
 'b_spider':lambda:zoo1.spider('#30204a','#ff4a20',True),'b_scorpion':lambda:zoo1.scorpion('#8a3a1a','#3a160c')}
