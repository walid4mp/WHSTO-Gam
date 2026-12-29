from dress import *
g=sys.argv[-2];start();bpy.ops.wm.open_mainfile(filepath=S+f'ch/kit_{g}.blend')
for o in list(bpy.data.objects):
    if o.name in PE: bpy.data.objects.remove(o)
studio();rig=bpy.data.objects['Rig'];pose(rig,A_POSE);rig.hide_render=True
c=camera((-2.0,-5.6,1.25),(0,0,.95),ortho=2.1)
for it in sys.argv[-1].split(','):
    p,l=it.split('/');dress(p,l);keys(p,smile=.5);render(S+f'ch/r_{p}_{l}.png',330,400,8)
