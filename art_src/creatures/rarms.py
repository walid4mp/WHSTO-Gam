import sys;sys.argv=sys.argv
from lib import *
from arms import *
import arms,hard
OUT='arms/';os.makedirs(OUT,exist_ok=True)
i,n=int(sys.argv[-2]),int(sys.argv[-1])
names=ALL[i::n] if n<90 else sys.argv[-3].split(',')
for w in names:
    bpy.ops.wm.read_factory_settings(use_empty=True);hard._m.clear();OBJ.clear();getattr(arms,w)();stage()
    o=camera((25,-300,40),(25,0,0),ortho=110);light('AREA',(-40,-90,110),190000,60,(1,.95,.88),(25,0,0));light('AREA',(90,60,80),160000,50,(.65,.8,1),(25,0,0));light('AREA',(40,-120,-60),30000,80,(.8,.85,1),(25,0,0))
    bpy.context.view_layer.update();render(OUT+w+'.png',660,264,48)
