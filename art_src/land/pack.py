"""python pack.py <rendered dir> <assets/stage>: puts the finished pictures into the game"""
import sys,os,glob
from PIL import Image
src,dst=sys.argv[1:3]
for p in sorted(glob.glob(src+'/*.png')):
    n=os.path.basename(p)[:-4];a,b=n.split('_')
    if b in('far','mid') or b=='sky' and a in('cave','mine'): a,b=b,a      # <region>_<layer>
    if a not in('sky','far','mid','gnd'): sys.exit('bad name '+n)
    im=Image.open(p);im=im.convert('RGB' if a=='sky' else 'RGBA');im.save(f'{dst}/{a}_{b}.webp',quality=90,method=5);print(a,b,im.size)
