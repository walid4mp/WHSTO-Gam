from dress import *
g=sys.argv[-1];start();bpy.ops.wm.open_mainfile(filepath=S+f'ch/kit_{g}.blend')
for o in list(bpy.data.objects):
    if o.name in PE: bpy.data.objects.remove(o)
studio((0,0,1.5));rig=bpy.data.objects['Rig'];rig.hide_render=True;hd=rig.data.bones['head'].head_local;hz=hd.z+.03
camera((-.55,-1.5,hz+.05),(0,hd.y-.02,hz),ortho=.42)
for p in PE:
    if PE[p]['g']==g: dress(p,p);keys(p,smile=.6);render(S+f'ch/f_{p}.png',400,400,12)
