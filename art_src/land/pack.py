"""python pack.py <rendered dir> <assets/stage>: puts the finished pictures into the game"""
import sys,os,glob
from PIL import Image
src,dst=sys.argv[1:3]
MIST=dict(forest=('#a8c8d0',.2),swamp=('#98a878',.18),grave=('#5870a0',.18),jungle=('#a8c8a0',.14),city=('#8878a8',.13),fortress=('#9080b0',.1),mine=('#a08060',.12))  # keeps dark fighters readable in front of the scenery
for p in sorted(glob.glob(src+'/*.png')):
    n=os.path.basename(p)[:-4];a,b=n.split('_')
    if b in('far','mid') or b=='sky' and a in('cave','mine'): a,b=b,a      # <region>_<layer>
    if a not in('sky','far','mid','gnd'): sys.exit('bad name '+n)
    im=Image.open(p);im=im.convert('RGB' if a=='sky' else 'RGBA')
    if a=='mid' and b in MIST: c,k=MIST[b];q=Image.blend(im.convert('RGB'),Image.new('RGB',im.size,c),k);q.putalpha(im.getchannel('A'));im=q
    im.save(f'{dst}/{a}_{b}.webp',quality=90,method=5);print(a,b,im.size)
