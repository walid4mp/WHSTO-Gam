from beast import *
s_=math.sin;c_=math.cos
def eyes(x,y,z,r,b,iris='#ffb020',slit=False,look=(1,-.15,0),white='#e8d8b0'):
    "glossy eyeball with iris and pupil, both sides"
    L=[]
    for sg in(1,-1):
        d=np.array([look[0],look[1]*1+sg*.35,look[2]]);d/=np.linalg.norm(d);c=np.array([x,y*sg,z])
        L+=[E(c,r,white,b,k=0),E(c+d*r*.86,r*.62,iris,b,op='paint',soft=.3),E(c+d*r*1.0,(r*.2,r*.2,r*.5) if slit else r*.34,'#050304',b,op='paint',soft=.25)]
    return L
def spider(col='#2b2130',mark='#c02030',boss=False):
    bones={'root':(None,(0,0,30)),'ab':('root',(-10,0,32)),'hd':('root',(12,0,30)),'fg':('hd',(21,0,26))}
    A=[24,64,106,150];leg=[]
    for i,a in enumerate(A):
        d=np.array([c_(math.radians(a)),s_(math.radians(a)),0]);h=np.array([4,0,30])+d*8;kn=h+d*22+np.array([0,0,24]);an=kn+d*20+np.array([0,0,-26]);ft=an+d*7;ft[2]=1.2
        for q,sg in(('_l',1),('_r',-1)):
            m=np.array([1,sg,1]);bones[f'a{i}{q}']=('root',h*m);bones[f'b{i}{q}']=(f'a{i}{q}',kn*m);bones[f'c{i}{q}']=(f'b{i}{q}',an*m)
        leg+=mir([C(h,kn,3.4,2.5,col,f'a{i}_l'),E(kn,2.9,'#4a3644',f'b{i}_l'),C(kn,an,2.4,1.7,col,f'b{i}_l'),C(an,ft,1.6,.55,'#17101a',f'c{i}_l')])
    be=Beast(bones);b=[E((-24,0,34),(22,17,16),col,'ab'),E((-6,0,31),(7,6,6),col,'root'),E((8,0,31),(13,11,8.5),col,'root'),E((17,0,30),(8,8,7),col,'hd')]
    b+=[E((-24+x,0,49.5),(4.5-abs(x)*.12,4-abs(x)*.1,3),mark,'ab',op='paint',soft=1) for x in(-9,-3,4)]+mir([E((-26,8,46),(6,2.4,4),mark,'ab',op='paint',soft=1)])
    be.soft(b+leg,'skin',1.0,2.5,lambda p:.35*fbm(p*.4),rough=.42,var=.5,bump=.6,sss=.03,fur=dict(n=15000,l=lambda q:np.where(q[:,0]<-6,5.0,2.6),w=.16,grav=.35,flow=(-1,0,-.2)))
    ey=[]
    for x,y,z,r in((23.5,2.7,32,2.7),(22,6,33,1.8),(20,3.2,36,1.5),(18,6,36,1.2)): ey+=mir([E((x,y,z),r,'#3a0508','hd',k=0),E((x+r*.7,y-r*.2,z+r*.4),r*.55,'#ff2a20','hd',op='paint',soft=.8)])
    be.soft(ey,'skin',.45,0,rough=.05,sss=0,var=0,bump=0,Coat_Weight=1,glow=.35)
    be.soft(mir([P([(22,3.4,27),(27,4,23),(27.5,2.6,16)],[3,2.4,.3],'#1a0d10','fg'),P([(20,7,27),(29,9,29),(33,8,22)],[1.8,1.6,1.2],col,'hd')]),'skin',.7,1.5,rough=.18,sss=0,Coat_Weight=1)
    def pose(f):
        p,w,s,h=cyc(f);o={'root':(RY(-2*s_(2*p)*(f<10)+16*w-10*s-14*h),(-7*w+14*s-6*h,0,1.2*c_(2*p)*(f<10)-5*w+5*s)),'ab':RY(4*s_(p)+10*w-14*s),'fg':RY(0+22*w-18*s),'hd':RY(6*w-6*s)}
        for i in range(4):
            for q,sg in(('_l',1),('_r',-1)):
                ph=p+i*math.pi*.5*1+(math.pi if sg>0 else 0)+(i%2)*math.pi*.5;sw=s_(ph)*13 if f<10 else 0;up=max(0,c_(ph))*14 if f<10 else 0
                if i==0: up+=52*w+34*s;sw-=10*s
                ax=np.array([-s_(math.radians(A[i])),c_(math.radians(A[i])),0])*np.array([sg,1,1]);ax=np.cross([c_(math.radians(A[i])),sg*s_(math.radians(A[i])),0],[0,0,1])
                o[f'a{i}{q}']=RZ(sg*sw*-1)@rot(ax,up);o[f'b{i}{q}']=rot(ax,-up*.5+(-6*w if i else 25*s))
        return o
    return be,pose
def scorpion(col='#9a5a22',dk='#4a2610'):
    bones={'root':(None,(0,0,17)),'hd':('root',(16,0,18)),'t0':('root',(-26,0,20))};tp=[(-26,0,20),(-39,0,27),(-46,0,40),(-43,0,55),(-33,0,66),(-20,0,69)]
    for i in range(1,5): bones[f't{i}']=(f't{i-1}',tp[i])
    be=None;L=[]
    for i in range(7): x=16-i*6.4;w=14-abs(i-2.4)*1.7;L.append(E((x,0,18+(.8 if i<5 else 0)),(5.6,w,7.4-abs(i-2)*.6),col if i%2==0 else '#8a4e1c','root',k=1.0))
    L+=[E((19,0,18),(8,11,6),col,'hd',k=1.5)]
    for i in range(5):
        a,b=np.array(tp[i],float),np.array(tp[i+1],float);m=(a+b)/2;r=5.6-i*.5;L+=[E(m,(np.linalg.norm(b-a)*.56,r,r),col if i%2 else '#a8662a',f't{i}',R=rot((0,-1,0),math.degrees(math.atan2(b[2]-a[2],b[0]-a[0]))),k=.8)]
    L+=[E((-15,0,68),(7.4,5.4,5.4),'#7a3a14','t4',k=1)];leg=[]
    for i,a in enumerate((42,74,106,140)):
        d=np.array([c_(math.radians(a)),s_(math.radians(a)),0]);h=np.array([10-i*7,8,16]);kn=h+d*15+np.array([0,0,10]);ft=kn+d*13;ft[2]=1
        for q,sg in(('_l',1),('_r',-1)): bones[f'a{i}{q}']=('root',h*np.array([1,sg,1]));bones[f'b{i}{q}']=(f'a{i}{q}',kn*np.array([1,sg,1]))
        leg+=[C(h,kn,2.7,2.2,col,f'a{i}_l'),C(kn,ft,2.1,.6,dk,f'b{i}_l')]
    el=(33,20,24);wr=(48,15,20)
    for q,sg in(('_l',1),('_r',-1)):
        m=np.array([1,sg,1]);bones['p'+q]=('hd',np.array((20,8,18))*m);bones['q'+q]=('p'+q,np.array(el)*m);bones['j'+q]=('q'+q,np.array((57,13,23))*m)
    leg+=[C((20,8,18),el,3.2,3,col,'p_l'),E(el,3.8,col,'q_l'),C(el,wr,3,3.4,col,'q_l'),E((54,14,20),(10,7,6.4),col,'q_l',k=2),P([(60,17,20),(70,19,19),(77,14,19)],[4.4,3,.6],dk,'q_l'),P([(59,9,21),(69,7,22),(76,11,20)],[3.6,2.3,.5],dk,'j_l')]
    be=Beast(bones);be.soft(L+mir(leg),'scale',.95,1.4,lambda p:.45*fbm(p*.3)-.25*np.maximum(0,vnoise(p*.9)),rough=.3,var=.45,bump=.3,bs=.35,sss=.05,Coat_Weight=.5,Coat_Roughness=.25)
    be.soft([P([(-9,0,69),(0,0,69),(7,0,63),(9,0,54)],[3.6,2.6,1.5,.2],'#160a08','t4')],'skin',.7,1,rough=.12,sss=0,Coat_Weight=1);be.soft(mir([E((25,3,22.6),1.9,'#0a0404','hd'),E((23,6.6,21.6),1.2,'#0a0404','hd'),C((26,2.4,15),(32,2,12),2,.7,dk,'hd')]),'skin',.6,.5,rough=.06,sss=0,Coat_Weight=1)
    def pose(f):
        p,w,s,h=cyc(f);o={'root':(RY(4*w-7*s-12*h),(-8*w+9*s-5*h,0,1*s_(2*p)*(f<10)-3*w)),'t0':RY(-14*w+16*s+3*s_(p))}
        for i in range(1,5): o[f't{i}']=RY((-13*w)+[0,-6,-22,-26,-24][i]*s*1.0+3*s_(p-i*.6)*(f<10))
        for i,a in enumerate((42,74,106,140)):
            for q,sg in(('_l',1),('_r',-1)):
                ph=p+i*2.1+(math.pi if sg>0 else 0);ax=np.cross([c_(math.radians(a)),sg*s_(math.radians(a)),0],[0,0,1]);o[f'a{i}{q}']=RZ(-sg*s_(ph)*13*(f<10))@rot(ax,max(0,c_(ph))*15*(f<10))
        for q,sg in(('_l',1),('_r',-1)):
            o['p'+q]=RZ(sg*(26*w-10*s+4*s_(p)))@RY(20*w+2*s_(p+sg));o['q'+q]=RZ(sg*(12*w-12*s));o['j'+q]=RZ(-sg*(26*w+4+(8*s_(2*p) if f<10 else 0)-4*s))
        return o
    return be,pose
def crab():
    col='#c2381c';bones={'root':(None,(0,0,26))};leg=[]
    for i,a in enumerate((48,86,124)):
        d=np.array([c_(math.radians(a)),s_(math.radians(a)),0]);h=np.array([10-i*10,16,24]);kn=h+d*20+np.array([0,0,10]);an=kn+d*12+np.array([0,0,-19]);ft=an+d*4;ft[2]=1
        for q,sg in(('_l',1),('_r',-1)): m=np.array([1,sg,1]);bones[f'a{i}{q}']=('root',h*m);bones[f'b{i}{q}']=(f'a{i}{q}',kn*m)
        leg+=[C(h,kn,4,3.4,col,f'a{i}_l'),C(kn,an,3.2,2.4,'#d8583a',f'b{i}_l'),C(an,ft,2.2,.6,'#4a1610',f'b{i}_l')]
    for q,sg in(('_l',1),('_r',-1)): m=np.array([1,sg,1]);bones['p'+q]=('root',np.array((18,12,26))*m);bones['q'+q]=('p'+q,np.array((32,22,34))*m);bones['j'+q]=('q'+q,np.array((44,17,48))*m)
    leg+=[C((18,12,26),(32,22,34),4.6,4.4,col,'p_l'),E((32,22,34),5.4,col,'q_l'),E((41,19,46),(10,8,13),col,'q_l',R=RY(-28)),P([(49,17,52),(57,15,60),(56,13,69)],[7,5,.8],'#f0d8b8','q_l'),P([(41,16,55),(42,14,63),(49,12,69)],[4.6,3.6,.8],'#f0d8b8','j_l')]
    be=Beast(bones);sh=[E((0,0,30),(25,29,13),col),E((2,0,24),(22,25,9),'#ecc49a'),E((20,0,31),(5,14,5),col)]+[E((-6+12*c_(i*1.3),16*s_(i*2.4),41),(3.4,3.4,2),'#e8744a',op='paint',soft=2) for i in range(7)]+mir([C((22-i*7,20+i*3.4,33),(25-i*7,27+i*4,35),2.6,.3,'#e8b48a',k=1) for i in range(4)])
    be.soft(sh+mir(leg),'rock',1.05,2,lambda p:.8*fbm(p*.14)-.5*np.maximum(0,vnoise(p*.45)-.35),rough=.3,var=.4,bump=.25,bs=.9,sss=.08,Coat_Weight=.6,Coat_Roughness=.2)
    be.soft(mir([C((22,6,33),(25,7,44),1.7,1.5,'#a83018')])+eyes(25.4,7.2,46,4,'root','#201008',look=(1,-.3,0),white='#f0e4c0'),'skin',.55,.6,rough=.08,sss=0,var=.05,bump=0,Coat_Weight=1)
    be.soft([E((25,0,25),(3,7,3),'#2a0a08')]+mir([P([(25,4,26),(29,4,23),(28,1.5,20)],[1.6,1.4,.6],'#f0d8b8')]),'skin',.6,.8,rough=.3)
    def pose(f):
        p,w,s,h=cyc(f);o={'root':(RX(4*s_(p)*(f<10))@RY(10*w-10*s-14*h),(-7*w+12*s-5*h,0,1.6*s_(2*p)*(f<10)-4*w+2*s))}
        for i,a in enumerate((48,86,124)):
            for q,sg in(('_l',1),('_r',-1)): ph=p+i*2.1+(math.pi if sg>0 else 0);ax=np.cross([c_(math.radians(a)),sg*s_(math.radians(a)),0],[0,0,1]);o[f'a{i}{q}']=RZ(-sg*s_(ph)*14*(f<10))@rot(ax,max(0,c_(ph))*17*(f<10))
        for q,sg in(('_l',1),('_r',-1)): k=1 if sg<0 else .5;o['p'+q]=RZ(sg*10*w)@RY(3*s_(p+sg)*(f<10)+34*w*k-22*s*k);o['q'+q]=RY(24*w*k-46*s*k+3*s_(p));o['j'+q]=RY(24*w*k+(9*max(0,s_(2*p+sg)) if f<10 else 4)-6*s)
        return o
    return be,pose,dict(yaw=52,el=12)
Z={'m_spider':spider,'m_scorpion':scorpion,'m_crab':crab}
