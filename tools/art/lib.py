import bpy, math, sys, os, random
from mathutils import Vector, Euler
import addon_utils; addon_utils.enable("cycles")
D=bpy.data; O=bpy.ops
def hexc(h,a=1):
    h=h.lstrip('#'); c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return tuple((x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4) for x in c)+(a,)
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    addon_utils.enable("cycles"); _m.clear()
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.device='CPU'
    return s
_m={}
def mat(col,rough=.35,trans=0,coat=0,metal=0,emit=0,ior=1.45,sss=0,name=None,ecol=None):
    k=(col,rough,trans,coat,metal,emit,ior,sss,ecol)
    if k in _m: return _m[k]
    m=D.materials.new('m'); m.use_nodes=True
    b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'); i=b.inputs
    i['Base Color'].default_value=hexc(col); i['Roughness'].default_value=rough
    i['Transmission Weight'].default_value=trans; i['Coat Weight'].default_value=coat
    i['Coat Roughness'].default_value=.03; i['Metallic'].default_value=metal; i['IOR'].default_value=ior
    if sss: i['Subsurface Weight'].default_value=sss; i['Subsurface Radius'].default_value=(.3,.2,.15); i['Subsurface Scale'].default_value=.2
    if emit: i['Emission Color'].default_value=hexc(ecol or col); i['Emission Strength'].default_value=emit
    _m[k]=m; return m
def fin(o,m=None,smooth=True,parent=None):
    if m: o.data.materials.clear(); o.data.materials.append(m)
    if smooth and o.type=='MESH':
        for p in o.data.polygons: p.use_smooth=True
    if parent: o.parent=parent
    return o
def cur(): return bpy.context.object
def ball(p,r,m,s=(1,1,1),rot=(0,0,0),seg=48):
    O.mesh.primitive_uv_sphere_add(segments=seg,ring_count=seg//2,radius=r,location=p,rotation=rot)
    o=cur(); o.scale=s; return fin(o,m)
def cyl(p,r,h,m,rot=(0,0,0),r2=None,v=48,bev=0,smooth=True):
    if r2 is None: O.mesh.primitive_cylinder_add(vertices=v,radius=r,depth=h,location=p,rotation=rot)
    else: O.mesh.primitive_cone_add(vertices=v,radius1=r,radius2=r2,depth=h,location=p,rotation=rot)
    o=cur(); fin(o,m,False)
    if bev: bevel(o,bev)
    if smooth and v>10: shade(o)
    return o
def shade(o,ang=40):
    for p in o.data.polygons: p.use_smooth=True
    a=math.radians(ang)
    bm=__import__('bmesh').new(); bm.from_mesh(o.data)
    for e in bm.edges:
        if len(e.link_faces)==2 and e.calc_face_angle(0)>a: e.smooth=False
    bm.to_mesh(o.data); bm.free()
def bevel(o,w,seg=4):
    b=o.modifiers.new('b','BEVEL'); b.width=w; b.segments=seg; b.limit_method='ANGLE'; b.angle_limit=math.radians(35); b.harden_normals=False; return o
def box(p,s,m,rot=(0,0,0),bev=.03):
    O.mesh.primitive_cube_add(size=1,location=p,rotation=rot); o=cur(); o.scale=s
    O.object.transform_apply(location=False,rotation=False,scale=True); fin(o,m,False)
    if bev: bevel(o,bev,3)
    return o
def torus(p,R,r,m,rot=(0,0,0),s=(1,1,1)):
    O.mesh.primitive_torus_add(major_radius=R,minor_radius=r,location=p,rotation=rot,major_segments=64,minor_segments=20)
    o=cur(); o.scale=s; return fin(o,m)
def tube(pts,r,m,cyc=False,res=8,radii=None,kind='NURBS'):
    c=D.curves.new('c','CURVE'); c.dimensions='3D'; c.bevel_depth=r; c.bevel_resolution=6; c.use_fill_caps=True
    sp=c.splines.new(kind); sp.points.add(len(pts)-1)
    for i,p in enumerate(pts):
        sp.points[i].co=(*p,1)
        if radii: sp.points[i].radius=radii[i]
    sp.use_cyclic_u=cyc
    if kind=='NURBS': sp.order_u=min(4,len(pts)); sp.use_endpoint_u=not cyc
    sp.resolution_u=res
    o=D.objects.new('c',c); bpy.context.collection.objects.link(o); c.materials.append(m); return o
def extr(pts,depth,bev,m,loc=(0,0,0),rot=(math.pi/2,0,0),smooth_curve=True,res=16,seg=6):
    """kapali 2B sekli kalinlastir (XZ duzleminde, kameraya bakar)"""
    c=D.curves.new('e','CURVE'); c.dimensions='2D'; c.fill_mode='BOTH'; c.extrude=depth; c.bevel_depth=bev; c.bevel_resolution=seg
    if smooth_curve:
        sp=c.splines.new('BEZIER'); sp.bezier_points.add(len(pts)-1)
        for i,p in enumerate(pts):
            b=sp.bezier_points[i]; b.co=(p[0],p[1],0); t='VECTOR' if len(p)>2 and p[2] else 'AUTO'
            b.handle_left_type=b.handle_right_type=t
    else:
        sp=c.splines.new('POLY'); sp.points.add(len(pts)-1)
        for i,p in enumerate(pts): sp.points[i].co=(p[0],p[1],0,1)
    sp.use_cyclic_u=True; sp.resolution_u=res
    o=D.objects.new('e',c); bpy.context.collection.objects.link(o); c.materials.append(m); o.location=loc; o.rotation_euler=rot; return o
def subd(o,l=2):
    s=o.modifiers.new('s','SUBSURF'); s.levels=l; s.render_levels=l
    for p in o.data.polygons: p.use_smooth=True
    return o
def remesh(objs,vox,m,sm=8):
    O.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
    O.object.join(); o=cur(); r=o.modifiers.new('r','REMESH'); r.mode='VOXEL'; r.voxel_size=vox; r.use_smooth_shade=True
    q=o.modifiers.new('q','SMOOTH'); q.factor=.5; q.iterations=sm
    o.data.materials.clear(); o.data.materials.append(m); return o
def area(p,target,size,power,col='#ffffff',sy=None):
    l=D.lights.new('a','AREA'); l.energy=power; l.color=hexc(col)[:3]; l.size=size
    if sy: l.shape='RECTANGLE'; l.size_y=sy
    o=D.objects.new('a',l); bpy.context.collection.objects.link(o); o.location=p
    o.rotation_euler=(Vector(target)-Vector(p)).to_track_quat('-Z','Y').to_euler(); return o
def world(col='#dfe8f5',strength=.8):
    w=D.worlds.new('w'); bpy.context.scene.world=w; w.use_nodes=True
    b=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); b.inputs[0].default_value=hexc(col); b.inputs[1].default_value=strength
def cam(p,target,ortho=None,fov=30):
    c=D.cameras.new('c'); o=D.objects.new('c',c); bpy.context.collection.objects.link(o); o.location=p
    o.rotation_euler=(Vector(target)-Vector(p)).to_track_quat('-Z','Y').to_euler()
    if ortho: c.type='ORTHO'; c.ortho_scale=ortho
    else: c.angle=math.radians(fov)
    bpy.context.scene.camera=o; return o
def render(name,w,h=None,spp=64,view='Standard',look=None,exposure=0):
    s=bpy.context.scene; s.render.resolution_x=w; s.render.resolution_y=h or w; s.render.film_transparent=True
    s.cycles.samples=spp; s.cycles.use_adaptive_sampling=True; s.cycles.adaptive_threshold=.03
    try: s.cycles.use_denoising=True
    except Exception as e: print('dn',e)
    s.cycles.max_bounces=10; s.cycles.transmission_bounces=8; s.cycles.caustics_reflective=False; s.cycles.caustics_refractive=False
    s.view_settings.view_transform=view; s.view_settings.exposure=exposure
    s.render.image_settings.file_format='PNG'; s.render.image_settings.color_mode='RGBA'
    s.render.threads_mode='FIXED'; s.render.threads=int(os.environ.get('TH','2'))
    s.render.filepath=os.path.abspath(f'out/{name}.png'); O.render.render(write_still=True)
def cglass(dark,midc,light,t=.18,emit=.25,rough=.05,ior=1.35):
    """cam boncuk: kenar koyu, alt taraf isikli (camin icinden gecen isik)"""
    k=('cg',dark,midc,light,t,emit)
    if k in _m: return _m[k]
    m=D.materials.new('g'); m.use_nodes=True; nt=m.node_tree; N=nt.nodes; L=nt.links
    b=next(n for n in N if n.type=='BSDF_PRINCIPLED')
    geo=N.new('ShaderNodeNewGeometry'); sep=N.new('ShaderNodeSeparateXYZ'); L.new(geo.outputs['Normal'],sep.inputs[0])
    mr=N.new('ShaderNodeMapRange'); mr.inputs[1].default_value=.85; mr.inputs[2].default_value=-.85; L.new(sep.outputs[2],mr.inputs[0])
    r=N.new('ShaderNodeValToRGB'); L.new(mr.outputs[0],r.inputs[0]); e=r.color_ramp.elements
    e[0].position=0; e[0].color=hexc(midc); e[1].position=1; e[1].color=hexc(light); q=e.new(.5); q.color=hexc(midc); q=e.new(.22); q.color=hexc(dark)
    lw=N.new('ShaderNodeLayerWeight'); lw.inputs[0].default_value=.35
    r2=N.new('ShaderNodeValToRGB'); L.new(lw.outputs['Facing'],r2.inputs[0]); r2.color_ramp.elements[0].position=.45; r2.color_ramp.elements[0].color=(0,0,0,1); r2.color_ramp.elements[1].position=.95; r2.color_ramp.elements[1].color=(1,1,1,1)
    mx=N.new('ShaderNodeMix'); mx.data_type='RGBA'; L.new(r2.outputs[0],mx.inputs[0]); L.new(r.outputs[0],mx.inputs[6]); mx.inputs[7].default_value=hexc(dark)
    L.new(mx.outputs[2],b.inputs['Base Color']); L.new(mx.outputs[2],b.inputs['Emission Color'])
    b.inputs['Emission Strength'].default_value=emit; b.inputs['Roughness'].default_value=rough; b.inputs['Transmission Weight'].default_value=t
    b.inputs['Coat Weight'].default_value=1; b.inputs['Coat Roughness'].default_value=.02; b.inputs['IOR'].default_value=ior
    _m[k]=m; return m
