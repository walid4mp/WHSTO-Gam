# road props and collectables; 1 unit = 4 picture pixels, centred on the picture
import sys
from beast import *
from arms import *
from zoo4 import MT,GL
from zoo5 import crag,STONE
V=lambda *a:np.array(a,float)
IR=lambda c='#6d7480':M('iron',c);W=lambda c='#7a4a28':M('wood',c)
def S3(L,**k): b=Beast({'root':(None,(0,0,0))});b.soft(L,**k);b.set({});return b
def rivets(P,r=.9,m=None): [ball(p,r,m or IR('#9aa2ae'),(1,.6,1)) for p in P]
def frame_(w,h,t,m): pass
def p_crate():
    box((0,4,0),(52,30,52),W('#2e1a0e'),1)
    for i in range(5): box((0,0,-20+i*10),(50,40,9.4),W('#8a5a32'),.7)
    for x in(-26,26): box((x,-2,0),(7.4,46,59),W('#6a4022'),1)
    for z in(-26,26): box((0,-3,z),(59,47,7.4),W('#74482a'),1)
    o=box((0,-21.5,0),(62,3,7),W('#6a4022'),.8,43);[box((x,-24,z),(8.4,2.4,8.4),IR('#4e545e'),.6) for x in(-25.6,25.6) for z in(-25.6,25.6)];rivets([(x+a,-26,z+b) for x in(-25.6,25.6) for z in(-25.6,25.6) for a,b in((-2.4,-2.4),(2.4,2.4))])
def p_chest(open_=False):
    w=W('#7a4422');g=GO()
    for i in range(3): box((0,0,-28+i*8.6),(76,46,8.2),w,.6)
    bm=bmesh.new();n=14;A=[];Q=[]
    for i in range(n+1): a=math.pi*i/n;A.append(bm.verts.new((-38,-23*math.cos(a),1+27*math.sin(a))));Q.append(bm.verts.new((38,-23*math.cos(a),1+27*math.sin(a))))
    for i in range(n): bm.faces.new((A[i],A[i+1],Q[i+1],Q[i]))
    bm.faces.new(A);bm.faces.new(Q[::-1]);fin(bm,w,bevel=.4);[tube([(-38.2,-23.3*math.cos(a),1+27.4*math.sin(a)),(38.2,-23.3*math.cos(a),1+27.4*math.sin(a))],.3,M('paint','#1a0e08')) for a in(.35,.8,1.25)]
    for x in(-26,26,-38,38):
        P=[(x,-23.8*math.cos(math.pi*i/20),1+27.8*math.sin(math.pi*i/20)) for i in range(21)];r=3.2 if abs(x)<30 else 2.2
        bm=bmesh.new();a=[bm.verts.new((x-r,p[1],p[2])) for p in P];b=[bm.verts.new((x+r,p[1],p[2])) for p in P];[bm.faces.new((a[i],a[i+1],b[i+1],b[i])) for i in range(20)];o=fin(bm,g);q=o.modifiers.new('s','SOLIDIFY');q.thickness=2;q.offset=0;box((x,-23.8,-16),(r*2,2,33),g,.5);rivets([(x,-25,z) for z in(-28,-18,-8)],.9,g)
    box((0,-24,1),(78,2.6,3.4),g,.6);box((0,-24,-31),(78,2.6,3.4),g,.6);box((0,-26,-3),(13,4,15),g,1.4);ball((0,-28,-1),2.6,M('paint','#120a06'),(1,.4,1));box((0,-28,-5.4),(2.2,1.6,6),M('paint','#120a06'),.3)
def p_gem():
    c='#1fa8ff';m=bpy.data.materials.new('gm');m.use_nodes=True;p=m.node_tree.nodes['Principled BSDF'];q=lin(c);p.inputs['Base Color'].default_value=(*q,1);p.inputs['Roughness'].default_value=.02;p.inputs['Metallic'].default_value=.35;p.inputs['Coat Weight'].default_value=1;p.inputs['Emission Color'].default_value=(*q,1);p.inputs['Emission Strength'].default_value=.35
    bm=bmesh.new();n=8;R=lambda r,z,o=0:[bm.verts.new((r*math.cos((i+o)*2*math.pi/n),r*.6*math.sin((i+o)*2*math.pi/n),z)) for i in range(n)]
    t=R(13,18,.5);a=R(22.6,8);b=bm.verts.new((0,0,-21));u=R(12,-6,.5);bm.faces.new(t)
    for i in range(n): j=(i+1)%n;bm.faces.new((a[i],a[j],t[i]));bm.faces.new((t[i],a[j],t[j]));bm.faces.new((a[i],a[j],u[i]));bm.faces.new((u[i],a[j],u[j]));bm.faces.new((u[i],u[j],b))
    o=fin(bm,m);[setattr(f,'use_smooth',False) for f in o.data.polygons];o.modifiers.clear()
def p_gift():
    m=M('paint','#5a2a9a',r=.3);g=M('cloth','#e0a828');box((0,0,-9),(46,40,38),m,1);box((0,0,10),(52,46,10),m,1.2);box((0,-20.4,-9),(8,1.4,38),g,.3);box((0,-23.4,10),(8.4,1.4,10.4),g,.3)
    for s in(-1,1): o=tube([(0,-6,17)]+[(s*(9+8*math.sin(t*math.pi/7)*1.0+0*t),-8,18+9*math.sin(t*math.pi/7*1.0+.2)-(t-3.5)*.9) for t in range(8)]+[(0,-6,17)],3.0,g,20)
    ball((0,-10,17.5),4.4,g,(1,.8,.9))
def p_herb():
    L=[P([(0,0,-23),(1,0,-10),(0,0,4)],[1.2,1.1,1],'#4a7a2c')]
    for x,z,a in((-9,-8,150),(9,-5,30),(-10,4,160),(11,-14,15)): L+=[E((x*(.35+t*.28),-1,z+t*2.4),(4.2,1.0,4.4*math.sin(math.pi*(.2+.2*t))),'#4f9434' if t%2 else '#448a2e',R=RY(a),k=2) for t in range(4)]
    S3(L,res=.4,k=1.6,rough=.45,sss=.2,bump=.4);S3([E((6.4*math.cos(a),-3,13+6.4*math.sin(a)),(5,2,3.6),'#d86aa8',R=RY(math.degrees(a)),k=.5) for a in np.arange(0,6.2,1.047)],res=.35,k=.5,rough=.5,sss=.35,ssr=(3,1,1),bump=.25);S3([E((0,-4.4,13),(3.6,2.4,3.6),'#e8b428')],res=.3,k=0,disp=lambda q:.3*fbm(q*1.4),rough=.8)
def p_boulder(): S3([E((0,0,0),(41,40,41),'#7a6c5c'),E((-20,-12,14),(22,22,22),'#7a6c5c'),E((16,-10,-16),(26,26,24),'#74665a')],res=1.0,k=6,disp=crag(3.2,.075),**STONE)
def p_ore(): S3([E((0,0,-3),(21,16,17),'#5a5048'),E((-6,0,4),(13,13,13),'#5a5048'),E((9,-2,0),(13,13,12),'#524840')],res=.6,k=3,disp=crag(1.6,.13),**STONE);S3([E(q,r,'#f0b428') for q,r in(((-8,-15,5),(5.4,4,5)),((5,-17,-3),(6,4.4,5.4)),((-4,-16,-10),(4,3.4,3.6)),((12,-13,6),(3.6,3,4)),((14,-14,-9),(3,3,3)))],res=.4,k=0,disp=lambda q:1.1*fbm(q*.35),rough=.24,Metallic=1,sss=0,bump=.4)
def p_cage():
    m=IR('#7d8694')
    for z in(-58,58): lathe([(-6,42),(-5,47),(5,47),(6,42)],W('#6a4022'),'Z',(0,0,z));[lathe([(q,47.2),(q+2,47.6),(q+3,47.2)],IR('#4e545e'),'Z',(0,0,z)) for q in(-5,2)]
    for i in range(18):
        a=i*2*math.pi/18+.17
        if -2.2<(a if a<math.pi else a-2*math.pi)<-.9 and False: continue
        lathe([(-54,1.7),(54,1.7)],m,'Z',(41*math.cos(a),41*math.sin(a),0))
    lathe([(-1.4,42.8),(1.4,42.8)],m,'Z',(0,0,26)) if 0 else tube([(42*math.cos(t*.15708),42*math.sin(t*.15708),30) for t in range(40)],1.5,m,close=True);tube([(42*math.cos(t*.15708),42*math.sin(t*.15708),-30) for t in range(40)],1.5,m,close=True)
    box((0,-45,-2),(15,7,14),GO(),1.6);tube([(-4.6,-45,4),(-4.6,-45,11),(0,-45,14.6),(4.6,-45,11),(4.6,-45,4)],1.5,IR('#aab2be'));ball((0,-49,-.6),2.2,M('paint','#0c0806'),(1,.4,1));box((0,-49,-4.4),(1.8,1.4,5),M('paint','#0c0806'),.2)
def p_cannon():
    m=M('gun','#30343e');lathe([(-44,1),(-43,4),(-40,4.6),(-37,3),(-35,12),(-30,14.4),(-20,14.4),(10,12.4),(32,11),(33,13.4),(40,13.8),(42,12),(42.2,8)],m,c=(0,0,8));lathe([(41,7.6),(42.4,7.6)],M('paint','#040405'),c=(0,0,8));[lathe([(x,12.6+a),(x+1,14+a),(x+3,14+a),(x+4,12.6+a)],GO(),c=(0,0,8)) for x,a in((-22,1.4),(4,0))]
    w=W('#6a3e20');ext([(-38,-6),(-6,2),(14,2),(14,-7),(-4,-14),(-38,-20)],18,w,1);
    for y in(-13,13): lathe([(-2.6,12),(-2,15.6),(2,15.6),(2.6,12)],W('#5a3218'),'Y',(-6,y,-15));lathe([(-2.8,14.4),(-2.4,16.6),(2.4,16.6),(2.8,14.4)],IR('#4e545e'),'Y',(-6,y,-15));lathe([(-4,3.4),(4,3.4)],GO(),'Y',(-6,y,-15))
def p_cart():
    w=W('#7a4a28')
    for i in range(3): x=36-i*3.4;box((0,0,8-i*11),(x*2+4,38,10.4),w,.7)
    box((0,0,14.6),(88,44,5),IR('#6d7480'),1.4)
    for s in(-1,1): box((s*33,-20,-4),(6,3,34),IR('#5a606a'),.8,-s*8);rivets([(s*(35-j*1.4),-22,8-j*10) for j in range(3)])
    for x in(-20,20):
        lathe([(-3,8),(-2.4,11.6),(2.4,11.6),(3,8)],IR('#7d8694'),'Y',(x,-17,-22));lathe([(-4,2.6),(3,2.6)],GO(),'Y',(x,-18,-22));[box((x+6*math.cos(a),-20,-22+6*math.sin(a)),(1.6,1.4,1.6),M('paint','#16181c'),.3) for a in np.arange(0,6.2,1.047)]
    rg=np.random.RandomState(1);S3([E((-30+i*5,-6+6*(i%3),19+4*rg.rand()+(5-abs(i-6)*.7)),(5.4,5,4.6),'#f0b428' if i%3 else '#30b8e8') for i in range(13)],res=.6,k=0,disp=lambda q:1.2*fbm(q*.3),rough=.2,Metallic=.7,sss=0,bump=.4)
def p_saw():
    bm=bmesh.new();n=20;pts=[]
    for i in range(n): a=i*2*math.pi/n;pts+=[(36*math.cos(a),36*math.sin(a)),(45*math.cos(a+.24),45*math.sin(a+.24)),(37*math.cos(a+.27),37*math.sin(a+.27))]
    ext(pts,3,M('steel','#aeb7c4'),.4);lathe([(-3,18),(-2.6,21),(2.6,21),(3,18)],M('iron','#6d7480'),'Y');lathe([(-7,3),(-6,9),(6,9),(7,3)],M('iron','#4a505a'),'Y');[lathe([(-4,1),(-3.6,2.2),(3.6,2.2)],GO(),'Y',(14*math.cos(a),0,14*math.sin(a))) for a in np.arange(0,6.2,1.047)];[ball((26*math.cos(a+.3),-2,26*math.sin(a+.3)),3.2,M('paint','#22252c'),(1,.2,1)) for a in np.arange(0,6.2,1.2566)];lathe([(-8.4,.5),(-7,3)],M('paint','#a01818'),'Y')
def p_spikes():
    box((0,0,-16.6),(95,20,6),W('#5a3a24'),1)
    for r,y in((0,5),(1,-5)):
        for i in range(7-r): x=-39+i*13+r*6.5;lathe([(-14,4.6),(-12,4.8),(8,2.6),(18.6,.1)],M('steel','#b4bcc8'),'Z',(x,y,0));lathe([(-15,5.6),(-12.6,5.6),(-12,4.8)],IR('#4e545e'),'Z',(x,y,0))
def p_spring():
    lathe([(-17.6,24),(-17,31),(-11,31),(-10,26)],IR('#5a606a'),'Z');P_=[];
    for i in range(97): a=i/16*2*math.pi/1.6;P_.append((17*math.cos(a),17*math.sin(a),-10+i*.17))
    tube(P_,1.9,M('steel','#c4ccd8'));lathe([(6.6,26),(7.4,33),(15.6,33),(17,28)],M('paint','#a81c1c',r=.3),'Z');lathe([(5.4,28),(7,32)],IR('#4e545e'),'Z');[ball((33*math.cos(a),33*math.sin(a),11.4),1.2,GO()) for a in np.arange(3.3,6.2,.45)]
def p_stal(): S3([C((0,0,46),(1,0,-46),25,.6,'#5c5866'),C((-13,-3,46),(-13,0,8),13,.8,'#544f5e'),C((14,-5,46),(13,0,-6),12,.8,'#605b6a'),B((0,0,60),(60,60,13),1,None,op='sub',k=.5)],res=.8,k=4,disp=lambda q:2.0*fbm(q*np.array([.11,.11,.03]))+.5*fbm(q*.3),kind='rock',rough=.42,var=.6,ns=.09,bump=.6,bs=.5,sss=0,Coat_Weight=.3)
def p_pillar():
    def fl(q): a=np.arctan2(q[...,1],q[...,0]);z=np.abs(q[...,2]);return np.where(z<48,1.5*np.maximum(0,np.cos(a*12)),0)+.7*fbm(q*.12)+1.6*np.maximum(0,vnoise(q*.16)-.45)
    c='#8a8074';S3([C((0,0,-50),(0,0,50),22.4,21,c),B((0,0,0),(40,40,52),1,c,op='paint',a=0),B((0,0,57),(33,33,7),2,c),B((0,0,-57),(33,33,7),2,c),T((0,0,48),23,2.6,c),T((0,0,-48),24,2.8,c)],res=1.0,k=1.4,disp=fl,**STONE)
def p_portal():
    m=[]
    c='#76706c'
    L=[]
    for i in range(6):
        for s in(-1,1): L.append(B((s*43,0,-60+i*15.4),(10.6,13,7.2),2.2,c if i%2 else '#6a6462',k=.3))
    for i in range(9): a=math.pi*(i+.5)/9;L.append(B((43*math.cos(a),0,30+31*math.sin(a)),(7.4,13,10.4),2.2,c if i%2 else '#6a6462',R=RY(math.degrees(a)-90),k=.3))
    S3(L,res=1.0,k=.4,disp=lambda q:.8*fbm(q*.16)+.7*np.maximum(0,vnoise(q*.3)-.3),**STONE);ext([(5.6*(1 if i%2==0 else .45)*math.sin(i*math.pi/5),62+5.6*(1 if i%2==0 else .45)*math.cos(i*math.pi/5)) for i in range(10)],2,GO(),.3,-14)
    n=60;ol=[(-34,-68),(34,-68)]+[(34*math.cos(math.pi*i/n),30+22*math.sin(math.pi*i/n)) for i in range(n+1)];mt=bpy.data.materials.new('pt');mt.use_nodes=True;nt=mt.node_tree;p=nt.nodes['Principled BSDF'];N=nt.nodes.new;w=N('ShaderNodeTexNoise');w.inputs['Scale'].default_value=.045;w.inputs['Distortion'].default_value=3.2;w.inputs['Detail'].default_value=6;tc=N('ShaderNodeTexCoord');nt.links.new(tc.outputs['Object'],w.inputs['Vector']);r=N('ShaderNodeValToRGB');e=r.color_ramp.elements;e[0].color=(.01,.004,.05,1);e[0].position=.4;e[1].color=(.55,.18,1,1);e[1].position=.72;nt.links.new(w.outputs[0],r.inputs[0]);nt.links.new(r.outputs[0],p.inputs['Emission Color']);nt.links.new(r.outputs[0],p.inputs['Base Color']);p.inputs['Emission Strength'].default_value=1.1;ext(ol,2,mt,0,4)
def p_torch(): lathe([(-37,1.6),(-34,3),(14,5),(16,5.4)],W('#5a3620'),'Z',(0,0,0));wrap_=tube([((3.4+i*.012)*math.cos(i*.4),(3.4+i*.012)*math.sin(i*.4),-24+i*.16) for i in range(90)],.9,LE());lathe([(14,6),(15,9),(22,11),(30,12),(31,10)],IR('#4e545e'),'Z');[lathe([(z,q),(z+1,q+1),(z+2,q)],GO(),'Z') for z,q in((15,9.4),(27,11.4))];S3([E((x,-1,31),(4.6,5,4),'#1c1410') for x in(-6,0,6)],res=.5,k=1,disp=lambda q:.7*fbm(q*.5),rough=.95)
def p_vent(): S3([C((0,0,-34),(0,0,-6),34,21,'#3c3642'),B((0,0,24.5),(60,60,20),1,None,op='sub',k=1.5),E((0,0,5),(17,17,8),None,op='sub',k=1.5),B((0,0,-24),(60,60,12.4),1,None,op='sub',k=.5)],res=.8,k=2,disp=crag(1.3,.13),**STONE);S3([E((0,0,1.6),(17.6,17.6,2.4),'#ff6a10')],res=.6,k=0,disp=lambda q:.6*fbm(q*.25),rough=.6,var=.8,ns=.1,glow=1.0,sss=0);S3([P([(-12+i*12,-17,3),(-14+i*14,-23,0),(-16+i*16,-29,-9)],[1.7,1.5,.8],'#ff6a10') for i in range(3)],res=.45,k=1,disp=lambda q:.4*fbm(q*.5),glow=1.0,sss=0)
def p_bonbon():
    m=M('candy','#d01c4a',s=.05);ball((0,0,0),17,m,(1.05,1,.98));mm=bpy.data.materials.new('wr');mm.use_nodes=True;p=mm.node_tree.nodes['Principled BSDF'];p.inputs['Base Color'].default_value=(*lin('#f088b0'),1);p.inputs['Roughness'].default_value=.12;p.inputs['Coat Weight'].default_value=1;p.inputs['Alpha'].default_value=.9
    for s in(-1,1):
        bm=bmesh.new();n=48;a=[];b=[]
        for i in range(n): q=i*2*math.pi/n;w=1+.22*math.cos(q*8);a.append(bm.verts.new((s*16,3*math.cos(q),3*math.sin(q))));b.append(bm.verts.new((s*(27.4+1.4*math.cos(q*8+1)),9*w*math.cos(q),15.4*w*math.sin(q))))
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
        o=fin(bm,mm,smooth=True);q=o.modifiers.new('s','SOLIDIFY');q.thickness=.5
def p_chip():
    box((0,0,0),(32,6,32),M('paint','#101c3a',r=.35),1.4);[box((d*i,0,s*20) if v else (s*20,0,d*i),(2.4,2,8) if v else (8,2,2.4),M('steel','#d0d4dc'),.4) for i in(-1.5,-.5,.5,1.5) for d in(7.4,) for s in(-1,1) for v in(0,1)];box((0,-3.4,0),(18,2,18),M('steel','#8a94a4'),1);box((0,-4.8,0),(12.4,2,12.4),M('glow','#28e8c8',e=1.6),.8);[tube([(a,-3.2,b),(a*1.0+c,-3.2,b+d)],.35,GO()) for a,b,c,d in((-12,6,-3,4),(12,-6,3,-5),(-12,-9,-3,-3),(12,9,3,4),(-5,12,-3,3),(6,-12,3,-3))]
def p_idol():
    c='#66705a';H=[B((0,0,-50),(30,26,9),2.4,c),B((0,0,52),(30,26,8),2.4,c),B((0,0,2),(24,22,46),4,c),B((0,-22,30),(20,4,3.6),1.4,'#7a8468',k=.5),B((0,-23,14),(5,4,9),1.6,'#7a8468',k=.5)]+[E((s*10.4,-22,21),(6.4,4,5.4),'#12160e',op='sub',k=.6) for s in(-1,1)]+[B((0,-23,-13),(16,5,9),3,'#12160e',op='sub',k=.6)]
    S3(H,res=1.0,k=.8,disp=lambda q:.45*fbm(q*.2)+.8*np.clip(1-np.abs(q[...,2]+33)*.9,0,1),**STONE);S3([E((s*10.4,-18.6,21),(3.6,3.6,3.6),'#ff7a20') for s in(-1,1)],res=.5,k=0,glow=4,**GL);S3([C((-12+i*4.8,-21,z),(-12+i*4.8,-21,z+d),2.4,.2,'#c8c0a4') for i in range(6) for z,d in((-5,-7),)]+[C((-9.6+i*4.8,-21,-21.4),(-9.6+i*4.8,-21,-15),2.4,.2,'#c8c0a4') for i in range(5)],res=.45,k=0,rough=.6,sss=0);S3([E((-20,-8,60),(12,14,3),'#44702e'),E((16,-14,43),(9,8,3),'#44702e'),E((14,2,60),(12,16,2.6),'#4c7a34')],res=.8,k=2,disp=lambda q:.9*fbm(q*.35),rough=.95,sss=0,bump=.8)
def p_pearl():
    def rb(q): a=np.arctan2(q[...,0],q[...,2]+16);return 1.0*np.cos(a*17)*np.clip(np.hypot(q[...,0],q[...,2]+16)/22,0,1)
    S3([E((0,6,0),(24,6,21),'#d89aa8'),E((0,-4,3),(20.6,8,16),'#f4dcd4',op='sub',k=1.5,soft=2)],res=.5,k=2,disp=rb,rough=.3,sss=.2,var=.3,bump=.2,Coat_Weight=.5);S3([E((0,-6,-15),(24.4,11,7),'#c88a98'),E((0,-9,-9),(19.6,10,6),'#f4dcd4',op='sub',k=1.5,soft=2)],res=.5,k=2,disp=lambda q:.7*np.cos(np.arctan2(q[...,0],q[...,2]+4)*17)*np.clip((-10-q[...,2])/4,0,1),rough=.3,sss=.2,bump=.2,Coat_Weight=.5);S3([E((0,-7,-5),10,'#e8ecf6')],res=.4,k=0,rough=.12,sss=.4,ssr=(3,3,3),var=.05,bump=0,Coat_Weight=1,Metallic=.25)
def p_scroll():
    bm=bmesh.new();n=24;a=[bm.verts.new((-19+38*i/n,-2+1.4*math.sin(i*.8),15)) for i in range(n+1)];b=[bm.verts.new((-19+38*i/n,-2+1.4*math.sin(i*.8),-15)) for i in range(n+1)];[bm.faces.new((a[i],a[i+1],b[i+1],b[i])) for i in range(n)];fin(bm,M('paint','#d8c090',r=.9),smooth=True)
    for x in(-22,22): lathe([(-15,3.6),(15,3.6)],M('paint','#c8ae7c',r=.9),'Z',(x,-1,0));[lathe([(s*15-1.4,3),(s*15,4.6),(s*15+s*2.4,3.6),(s*15+s*5,1.6)] if s>0 else [(-20,1.6),(-17.4,3.6),(-15,4.6),(-13.6,3)],W('#6a3e20'),'Z',(x,-1,0)) for s in(-1,1)]
    P_=[(-14,-9),(-11,-3),(-7,1),(-2,2),(2,-1),(5,-3)];[tube([(P_[i][0]*.75+P_[i+1][0]*.25,-4.4,P_[i][1]*.75+P_[i+1][1]*.25),(P_[i][0]*.25+P_[i+1][0]*.75,-4.4,P_[i][1]*.25+P_[i+1][1]*.75)],.8,M('paint','#4a2a14')) for i in range(5)];[tube([(10-4*s,-4.4,-1),(10+4*s,-4.4,7)],1.2,M('paint','#a81818')) for s in(-1,1)]
SZ=dict(p_bonbon=(232,152),p_boulder=(368,368),p_cage=(400,520),p_cannon=(384,256),p_cart=(400,280),p_chest=(336,272),p_chip=(184,184),p_crate=(240,240),p_gem=(192,192),p_gift=(240,240),p_herb=(176,192),p_idol=(280,480),p_ore=(200,176),p_pearl=(200,176),p_pillar=(280,520),p_portal=(440,560),p_saw=(368,368),p_scroll=(216,176),p_spikes=(384,160),p_spring=(280,144),p_stal=(216,384),p_torch=(136,312),p_vent=(280,96))
if __name__=='__main__':
    i,n=int(sys.argv[-2]),int(sys.argv[-1]);os.makedirs('props',exist_ok=True);D=os.getcwd()+'/props/'
    for k in (sys.argv[-3].split(',') if n>90 else list(SZ)[i::n]):
        bpy.ops.wm.read_factory_settings(use_empty=True);hard._m.clear();OBJ.clear();globals()[k]();hard.stage(world=.7);w,h=SZ[k];el={'p_spikes':8,'p_spring':8,'p_vent':20,'p_chest':9,'p_crate':0,'p_gift':10,'p_cart':8,'p_cage':5}.get(k,0);e=math.radians(el);sc=max(w,h)/4*1.03
        camera((0,-400*math.cos(e),400*math.sin(e)),(0,0,0),ortho=sc);f=(sc/60)**2
        for l,en,sz,col in(((-70,-130,130),52000,60,(1,.94,.86)),((90,90,100),62000,60,(.62,.78,1)),((90,-140,10),9000,90,(1,.9,.86))): s=sc/90;light('AREA',tuple(v*s for v in l),en*s*s*4,sz*s,col,(0,0,0))
        bpy.context.view_layer.update();render(D+k+'.png',w*2 if max(w,h)<300 else w,h*2 if max(w,h)<300 else h,24)
