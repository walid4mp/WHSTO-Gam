# usage: tex.py skin <ids..> | rest
import sys,os,json,numpy as np
from PIL import Image,ImageFilter
S=os.environ.get('WHSTO_ART','work/');D=S+'mh/x3/usr/share/makehuman/data/';HI=S+'ch/hi/';LO=S+'ch/lo/'
os.makedirs(HI,exist_ok=True);os.makedirs(LO,exist_ok=True)
P=json.load(open(S+'ch/people.json')) if sys.argv[1]=='rest' else {**json.load(open(S+'ch/people.json'))}
def save(im,name,lo,q=86):
    im.save(HI+name+'.png',compress_level=1);im.resize((lo,lo),Image.LANCZOS).save(LO+name+'.webp',quality=q,method=4)
def raster(T,n):
    out=np.zeros((n,n,6),'f4');hit=np.zeros((n,n),bool)
    for t in T:
        uv=t[:,:2].copy();uv[:,0]*=n;uv[:,1]=(1-uv[:,1])*n
        x0,y0=np.floor(uv.min(0)-1).astype(int);x1,y1=np.ceil(uv.max(0)+1).astype(int);x0=max(x0,0);y0=max(y0,0);x1=min(x1,n);y1=min(y1,n)
        if x1<=x0 or y1<=y0: continue
        X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5);a,b,c=uv
        d=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
        if abs(d)<1e-9: continue
        u=((b[1]-c[1])*(X-c[0])+(c[0]-b[0])*(Y-c[1]))/d;v=((c[1]-a[1])*(X-c[0])+(a[0]-c[0])*(Y-c[1]))/d;w=1-u-v
        m=(u>-.05)&(v>-.05)&(w>-.05)
        val=u[...,None]*t[0,2:]+v[...,None]*t[1,2:]+w[...,None]*t[2,2:]
        out[y0:y1,x0:x1][m]=val[m];hit[y0:y1,x0:x1]|=m
    return out,hit
rng=np.random.default_rng(7)
def blur(a,r): return np.asarray(Image.fromarray((np.clip(a,0,1)*255).astype('u1')).filter(ImageFilter.GaussianBlur(r)),'f4')/255
if sys.argv[1]=='skin':
    for pid in sys.argv[2:]:
        p=P[pid];im=np.asarray(Image.open(D+f"skins/textures/{p['skin']}.png").convert('RGB'),'f4')/255;n=im.shape[0]
        T=np.load(S+f'ch/mask_{pid}.npy');T=T[T[:,:,7].max(1)>1.35];M,h=raster(T,n)
        lip=blur(M[...,0],3);be=blur(M[...,1],9);ck=blur(M[...,2],8)
        im=im*np.array(p['tone'],'f4')
        # a touch more life: warmer mid tones
        g=im.mean(2,keepdims=True);im=g+(im-g)*1.12
        if p.get('lip'):
            L=np.array(p['lip'],'f4');lum=im.mean(2,keepdims=True)/max(.05,im[lip>.6].mean() if (lip>.6).any() else .5);k=(lip*.62)[...,None];im=im*(1-k)+np.clip(L*lum,0,1)*k
            k=(np.clip(ck,0,1)*.17)[...,None];im=im*(1-k)+np.array([.93,.42,.38],'f4')*k
        if p.get('freckles'):
            pts=rng.random((n,n))>.9975;f=blur(np.asarray(Image.fromarray((pts*255).astype('u1')).filter(ImageFilter.MaxFilter(5)),'f4')/255,1.4)*np.clip(ck*2,0,1);im=im*(1-(f*.35)[...,None]*np.array([.4,.8,1.]))
        if p['beard']>0:
            b=p['beard'];st=rng.random((n,n));st=blur(np.where(st>.55,1.,0.),.8);k=be*(b*.55+.42*b*(st>.40)) if b>.5 else be*b*(1.0+1.2*(st>.45)*.6);k=np.clip(k,0,.93)[...,None]
            hc=np.array([.075,.055,.045],'f4') if pid!='rogue' else np.array([.6,.6,.65],'f4');im=im*(1-k)+hc*k
        save(Image.fromarray((np.clip(im,0,1)*255).astype('u1')),'skin_'+pid,1024);print(pid,'ok')
else:
    def fill(a,al):   # bleed colour under the transparent texels
        im=Image.fromarray((np.dstack([a*al[...,None],al])*255).astype('u1'),'RGBA');acc=a*al[...,None];w=al.copy()
        for r in (4,16,64): 
            c=np.dstack([blur(acc[...,i],r) for i in range(3)]);ww=blur(al,r);k=np.clip(1-w,0,1);acc+=c*k[...,None];w=np.clip(w+ww*k,1e-4,None)
        return acc/w[...,None]
    def hair(src,name,col,lo=512):
        im=Image.open(src).convert('RGBA');n=im.size[0];im=im if n<=1024 else im.resize((1024,1024),Image.LANCZOS);a=np.asarray(im,'f4')/255;al=a[...,3];rgb=a[...,:3];l=rgb.mean(2);m=max(.01,(l*al).sum()/max(1,al.sum()));l=(l/m-1)*(.45 if max(col)>.6 or max(col)>4*min(col) else 1.25)+1
        c=np.array(col,'f4');out=np.clip(c*np.clip(l,0.12,2.6)[...,None],0,1);out=fill(out,al)
        im=Image.fromarray((np.dstack([np.clip(out,0,1),al])*255).astype('u1'),'RGBA');save(im,name,lo)
    HC=dict(hero=(.052,.05,.062),zaki=(.10,.068,.05),khaled=(.085,.062,.05),rogue=(.72,.75,.82),sara=(.20,.115,.072),reem=(.46,.105,.045),nini=(.045,.045,.075),archer=(.36,.21,.11),mage=(.29,.14,.50))
    for pid,p in P.items():
        h=p['hair'];hair(D+f'hair/{h}/{h}_diffuse.png','hair_'+pid,HC[pid]);u='short04' if p['g']=='m' else 'ponytail01';hair(D+f'hair/{u}/{u}_diffuse.png','under_'+pid,HC[pid],256)
        if p['g']=='f': hair(D+'hair/short04/short04_diffuse.png','capt_'+pid,HC[pid],256)
        b=p['brow'];c=tuple(min(1,x*.85) for x in HC[pid]);hair(D+f'eyebrows/{b}/{b}.png','brow_'+pid,c if pid!='rogue' else (.5,.5,.55),128)
    for n in ('eyelashes01','eyelashes04'): hair(D+f'eyelashes/{n}/{n}.png','lash_'+n[-2:],(.02,.015,.02),128)
    for e in set(p['eye'] for p in P.values()): im=Image.open(D+f'eyes/materials/{e}_eye.png').convert('RGBA');save(im.resize((1024,1024)),'eye_'+e,256,92)
    def cloth(name,diff,nor,ao=None,lo=512,flat=False):
        g=np.asarray(Image.open(diff).convert('L').resize((1024,1024),Image.LANCZOS),'f4')/255
        if ao: g=(g if not flat else 1)*(np.asarray(Image.open(ao).convert('L').resize((1024,1024)),'f4')/255)**1.0
        used=g[(g>.04)&(g<.97)];m=np.median(used) if used.size else .7;g=np.clip(g/m*.80,0,1);save(Image.fromarray((g*255).astype('u1')).convert('RGB'),'c_'+name,lo)
        if nor: save(Image.open(nor).convert('RGB').resize((1024,1024),Image.LANCZOS),'n_'+name,lo,90)
    C=D+'clothes/'
    pp=lambda n,k:next((C+f'{n}/{f}' for f in sorted(os.listdir(C+n)) if f.endswith('.png') and k in f),None)
    for nm,src in (('field','male_casualsuit05'),('suit','male_elegantsuit01'),('teem','male_casualsuit06'),('teef','female_casualsuit01'),('ele','female_elegantsuit01'),('sneakers','shoes05'),('oxfords','shoes01'),('boots','shoes03')):
        d=pp(src,'diffuse') or pp(src,'');print(nm,d,pp(src,'normal'),pp(src,'_ao'));cloth(nm,d,pp(src,'normal'),pp(src,'_ao'),flat=nm.startswith('tee'))
    # tiling surface details, height -> normal
    N=512;yy,xx=np.mgrid[0:N,0:N]/N*np.pi*2
    def noise(sc,seed): r=np.random.default_rng(seed).normal(size=(N,N));f=np.fft.fft2(r);k=np.hypot(np.fft.fftfreq(N)[:,None]*N,np.fft.fftfreq(N)[None]*N);f*=np.exp(-(k/sc)**2);o=np.real(np.fft.ifft2(f));return (o-o.min())/(o.max()-o.min())
    def nrm(h,s): gx=(np.roll(h,-1,1)-np.roll(h,1,1))*s;gy=(np.roll(h,-1,0)-np.roll(h,1,0))*s;z=np.ones_like(h);l=np.sqrt(gx*gx+gy*gy+1);return Image.fromarray((np.dstack([-gx/l*.5+.5,gy/l*.5+.5,z/l*.5+.5])*255).astype('u1'))
    k=48;weave=np.where((np.floor(xx/(np.pi*2)*k)+np.floor(yy/(np.pi*2)*k))%2>0,np.abs(np.sin(xx*k/2)),np.abs(np.sin(yy*k/2)))
    from numpy.random import default_rng
    pt=default_rng(4).random((420,2));best=np.full((N,N),9.);sec=best.copy();X=xx/(2*np.pi);Y=yy/(2*np.pi)
    for q in pt:
        dx=np.abs(X-q[0]);dx=np.minimum(dx,1-dx);dy=np.abs(Y-q[1]);dy=np.minimum(dy,1-dy);d=np.hypot(dx,dy);sec=np.minimum(sec,np.maximum(d,best));best=np.minimum(best,d)
    cell=np.clip((sec-best)*60,0,1);wr=noise(9,1)
    H=dict(cloth=(weave*.5+wr*3,1.6),leather=(cell*.6+wr*3,2.2),metal=(noise(120,2)*.35+noise(14,3)*2.2,1.5),fur=(noise(60,5)*1.0+np.roll(noise(60,5),6,0)*.8,9.0),knit=(np.abs(np.sin(xx*20+np.abs(np.sin(yy*20))*1.2)),1.6),scale=(np.maximum(0,np.cos(xx*12+(np.floor(yy*12/np.pi)%2)*np.pi)*.5+.5-((yy*12/np.pi)%1)*.9),2.6))
    for n,(h,s) in H.items():
        nrm(h,s).save(HI+'d_'+n+'.png');nrm(h,s).resize((256,256),Image.LANCZOS).save(LO+'d_'+n+'.webp',quality=92)
        a=(h-h.min())/(h.max()-h.min());a=.55+.45*a if n=='fur' else .94+.06*np.clip(weave,0,1) if n=='cloth' else .80+.20*a;Image.fromarray((a*255).astype('u1')).convert('RGB').save(HI+'a_'+n+'.png');Image.open(HI+'a_'+n+'.png').resize((256,256),Image.LANCZOS).save(LO+'a_'+n+'.webp',quality=88)
