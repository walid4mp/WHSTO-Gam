import sys,glob,os
from PIL import Image
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/')
if 'arms' in sys.argv:
    for f in glob.glob('arms/w_*.png'): Image.open(f).convert('RGBA').resize((440,176),Image.LANCZOS).save(A+'weapons/'+os.path.basename(f)[:-4]+'.webp',quality=92,alpha_quality=95,method=6)
n=0
for k in sorted({os.path.basename(f)[:-7] for f in glob.glob('full/*.png')}):
    fs=[f'full/{k}_{i:02d}.png' for i in range(16)]
    if not all(map(os.path.exists,fs)): continue
    im=[Image.open(f).convert('RGBA') for f in fs];w,h=im[0].size;W=Image.new('RGBA',(w*4,h*4))
    for i,q in enumerate(im): W.paste(q,(i%4*w,i//4*h))
    W.save(A+f'mobs/{k}.webp',quality=88,alpha_quality=92,method=5);n+=1
print(n)
