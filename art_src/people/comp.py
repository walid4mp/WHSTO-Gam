# puts the rendered people into the game's pictures. usage: comp.py <renders> <game assets>
import sys;from PIL import Image,ImageFilter,ImageDraw
import numpy as np
A,G=sys.argv[1]+'/',sys.argv[2]+'/'
o=lambda n:Image.open(A+n+'.png').convert('RGBA')
def bright(q,k=1.08,c=1.05):
    a=np.asarray(q,'f4').copy();a[...,:3]=np.clip((a[...,:3]-110)*c+110*k+6,0,255);return Image.fromarray(a.astype('u1'),'RGBA')
def clean(q):   # colour under transparent texels, against dark fringes
    a=np.asarray(q).copy();b=np.asarray(q.filter(ImageFilter.MaxFilter(5)));m=a[...,3]<20;a[m,:3]=b[m,:3];return Image.fromarray(a,'RGBA')
for p in 'hero sara zaki reem khaled nini archer mage rogue'.split(): bright(o('head_'+p)).save(G+f'heads/{p}.png')
bright(o('hero_full')).save(G+'art/hero_full.png');bright(o('sara_full')).save(G+'art/sara_full.png');bright(o('zayd')).save(G+'art/zayd.png')
def grad(w,h,top,bot):
    y=np.linspace(0,1,h)[:,None,None];x=np.linspace(-1,1,w)[None,:,None];r=np.exp(-((x*1.1)**2+((y-.38)*2.1)**2)*1.6)
    c=np.array(top)*(1-y)+np.array(bot)*y;c=c*(.55+.75*r);return Image.fromarray(np.clip(np.broadcast_to(c,(h,w,3)),0,255).astype('u1')).convert('RGBA')
for p,n,t,b in (('hero','warrior',(70,120,230),(24,34,96)),('archer','archer',(120,190,90),(18,70,44)),('mage','mage',(168,104,240),(52,20,110)),('rogue','rogue',(214,84,70),(48,16,40))):
    q=bright(o('c_'+p));im=grad(584,912,t,b);d=ImageDraw.Draw(im,'RGBA')
    im.alpha_composite(q);im.convert('RGB').save(G+f'art/c_{n}.jpg',quality=90)
h,s=bright(o('couple_hero')),bright(o('couple_sara'));W=Image.new('RGBA',(1271,589))
h=h.resize((760,760),Image.LANCZOS);s=s.resize((740,740),Image.LANCZOS)
print('bbox',h.getbbox(),s.getbbox())
W.alpha_composite(s,(395,0),(0,20,740,609));W.alpha_composite(h,(110,0),(0,5,760,594));W.save(G+'art/couple.png')
# launcher icon
logo=Image.open(G+'art/logo.png').convert('RGBA')
def icon(n,k):
    im=Image.new('RGBA',(n,n));hh=o('head_hero');ss=o('head_sara');z=int(n*.80*k)
    ss=ss.resize((int(z*.92),)*2,Image.LANCZOS);hh=hh.resize((z,z),Image.LANCZOS);c=n//2
    im.alpha_composite(bright(ss),(c-int(z*.16),c-int(z*.62)));im.alpha_composite(bright(hh),(c-int(z*.80),c-int(z*.66)))
    a=np.asarray(im).copy();y=np.arange(n)[:,None];a[...,3]=(a[...,3]*np.clip((c+z*.36-y)/(z*.10),0,1)).astype('u1');im=Image.fromarray(a,'RGBA')
    lw=int(z*1.06);l=logo.resize((lw,lw*logo.height//logo.width),Image.LANCZOS);im.alpha_composite(l,(c-lw//2,c-int(z*.02)));return im
bg=grad(512,512,(96,70,214),(56,26,150));bg.alpha_composite(icon(512,1.12));bg.convert('RGB').save(G+'icon.png');icon(432,.80).save(G+'icon_fg.png')
