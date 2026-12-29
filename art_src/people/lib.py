import bpy, sys, os, shutil, math, time
S=os.environ.get('WHSTO_ART','work/')
MH=S+'mh/x3/usr/share/makehuman/data/'
def start():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ext=bpy.utils.user_resource('EXTENSIONS',path='user_default',create=True)
    if not os.path.exists(ext+'/mpfb'): shutil.copytree(S+'mh/mpfb2/src/mpfb',ext+'/mpfb')
    import addon_utils; addon_utils.enable('bl_ext.user_default.mpfb',default_set=True)
def svc(mod,key):
    import importlib
    return getattr(importlib.import_module('bl_ext.user_default.mpfb.'+mod),key)
def human(macro,targets,scale=0.1):
    H=svc('services.humanservice','HumanService');T=svc('services.targetservice','TargetService')
    m=T.get_default_macro_info_dict()
    for k,v in macro.items(): m[k]=v
    b=H.create_human(macro_detail_dict=m,scale=scale)
    for t,v in targets.items():
        p=T.target_full_path(t)
        assert p,t
        T.load_target(b,p,weight=v,name=t)
    return b
def link_img(nt,path,cs='sRGB'):
    n=nt.nodes.new('ShaderNodeTexImage');n.image=bpy.data.images.load(path,check_existing=True);n.image.colorspace_settings.name=cs;return n
def mat(name,diff=None,col=(1,1,1),rough=.6,metal=0,normal=None,alpha=False,sss=0,emit=None,nstr=1):
    m=bpy.data.materials.new(name);m.use_fake_user=True;m.use_nodes=True;nt=m.node_tree;p=nt.nodes['Principled BSDF']
    p.inputs['Roughness'].default_value=rough;p.inputs['Metallic'].default_value=metal
    if diff:
        t=link_img(nt,diff);mx=nt.nodes.new('ShaderNodeMix');mx.data_type='RGBA';mx.blend_type='MULTIPLY';mx.inputs[0].default_value=1
        nt.links.new(t.outputs[0],mx.inputs[6]);mx.inputs[7].default_value=(*col,1);nt.links.new(mx.outputs[2],p.inputs['Base Color'])
        if alpha: nt.links.new(t.outputs[1],p.inputs['Alpha'])
    else: p.inputs['Base Color'].default_value=(*col,1)
    if normal:
        t=link_img(nt,normal,'Non-Color');n=nt.nodes.new('ShaderNodeNormalMap');n.inputs[0].default_value=nstr;nt.links.new(t.outputs[0],n.inputs[1]);nt.links.new(n.outputs[0],p.inputs['Normal'])
    if sss: p.inputs['Subsurface Weight'].default_value=sss;p.inputs['Subsurface Radius'].default_value=(.01,.004,.002);
    if emit: p.inputs['Emission Color'].default_value=(*emit,1);p.inputs['Emission Strength'].default_value=2
    return m
def setmat(o,m): o.data.materials.clear();o.data.materials.append(m)
def asset(path,base,typ,m=None):
    H=svc('services.humanservice','HumanService')
    o=H.add_mhclo_asset(path,base,asset_type=typ,subdiv_levels=0,material_type='NONE')
    if m: setmat(o,m)
    return o
def light(kind,loc,e,size=1,col=(1,1,1),tgt=(0,0,1)):
    l=bpy.data.lights.new('l',kind);l.energy=e;l.color=col
    if kind=='AREA': l.size=size
    o=bpy.data.objects.new('l',l);bpy.context.collection.objects.link(o);o.location=loc
    from mathutils import Vector
    o.rotation_euler=(Vector(tgt)-Vector(loc)).to_track_quat('-Z','Y').to_euler();return o
def camera(loc,tgt,ortho=None,lens=70):
    from mathutils import Vector
    c=bpy.data.cameras.new('c');o=bpy.data.objects.new('c',c);bpy.context.collection.objects.link(o);o.location=loc
    o.rotation_euler=(Vector(tgt)-Vector(loc)).to_track_quat('-Z','Y').to_euler();c.lens=lens
    if ortho: c.type='ORTHO';c.ortho_scale=ortho
    bpy.context.scene.camera=o;return o
def render(path,w,h,samples=32):
    s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=samples;s.cycles.use_denoising=True;s.cycles.device='CPU';s.render.resolution_x=w;s.render.resolution_y=h;s.render.film_transparent=True;s.render.filepath=path;s.render.image_settings.file_format='PNG';s.view_settings.view_transform='AgX'
    s.view_settings.look='AgX - Medium High Contrast'
    bpy.ops.render.render(write_still=True)
