"""Diyarlarin oyun arka plani: dio.py'deki diyorama, genis bir manzaranin icine yerlesir.
python bg_diyar.py efes,van GENISLIK YUKSEKLIK ORNEK  -> out/bg_<ad>.png"""
import dio
from dio import *
# zemin, tepeler, yol taslari, gokyuzu (ufuk, tepe), diyoramanin olcegi, suslu cicek renkleri
P=dict(
 efes=('#d8cf94',['#b9c07a','#a9b56c','#c6c988'],['#efe6d4','#e2d6bd','#f7f0e2'],('#fff0d6','#5bb6f0'),1.3,['#e0142f','#ff4a3a','#ffd23c']),
 pamukkale=('#dfe9f2',['#c3d3e4','#d3dfec','#b3c8de'],['#ffffff','#eaf2fa','#d8e6f3'],('#eafaff','#4cb4ee'),1.35,['#7de8f2','#ffffff']),
 kapadokya=('#e8c793',['#dba970','#e6b985','#cf9a63'],['#f3dcb4','#e4c391','#f8e6c6'],('#ffe6d2','#7cc0f0'),1.08,['#9a55d8','#ffd23c']),
 nemrut=('#cdb68c',['#b79c70','#c4aa7e','#a78c62'],['#dfcfae','#cdb993','#ead9b8'],('#ffd9a8','#6fa6e0'),1.3,['#ffb020','#f5efe0']),
 mardin=('#e2c98f',['#cfb274','#dabf84','#bfa267'],['#f3e2b8','#e3cd98','#faecc8'],('#ffe9c4','#63b4ec'),1.06,['#e0142f','#ffffff']),
 van=('#9cc27a',['#86ad68','#a6c98a','#789f5c'],['#e6e0d2','#d3cab6','#f2ecdf'],('#dff4ff','#46a4ec'),1.3,['#e9a9c0','#ffffff']),
 rize=('#6fb457',['#4f9a45','#5fae4e','#3f8a40'],['#cfd3c4','#bcc2b0','#dfe2d6'],('#e6f4f4','#6fbbe6'),1.3,['#ffffff','#ffd23c']),
 safranbolu=('#a9c47a',['#8eb062','#9bbb70','#7ea254'],['#e2d3b8','#cfbd9c','#efe3cb'],('#eaf6ff','#55b2f0'),1.2,['#8a4be0','#a86cf0','#ff7a1e']),
 istanbul=('#9ec381',['#86ad68','#93b976','#789f5c'],['#e8e2d4','#d6cdbb','#f3eee2'],('#ffe4d6','#4aa6ee'),1.0,['#e05a9a','#ff9ac8','#ffffff']))
def scene(n):
    g,hills,stones,sky,k,fl=P[n]
    old=dio.base; dio.base=lambda *a,**w: (cyl((0,0,.06),3.6,.1,cglass(*a[2],0,.12),v=96) if len(a)>2 and a[2] else None)
    dio.A[n](); dio.base=old
    for o in list(bpy.context.scene.objects):
        o.location=Vector((o.location.x*k,o.location.y*k+6.6,o.location.z*k)); o.scale=o.scale*k
    box((0,8,-.5),(60,60,1),M(g,.95),bev=0)
    for i,(x,y,r,h) in enumerate([(-8,17,6,2.6),(7,19,7,3.4),(0,25,9,4.6),(-14,22,7,3.9),(14,23,7,4.0)]): ball((x,y,-.2),r,M(hills[i%3],.95),(1,.8,h/r),seg=64)
    q=R(len(n)+3)
    for i in range(46):
        t=i/45; x=.6-1.1*t+math.sin(t*5)*.5; y=3.4-7.6*t
        for j in(-1,0,1): ico((x+j*.42+q.uniform(-.08,.08),y+q.uniform(-.1,.1),0),q.uniform(.17,.25),M(q.choice(stones),.95),(1.2,1,.28))
    for i in range(90):
        x=q.uniform(-3.4,3.4); y=q.uniform(-3.6,2.6)
        if abs(x-(.6-1.1*((3.4-y)/7.6)))<1.0: continue
        c=q.choice(fl)
        for t in range(5): a=t*1.257; ball((x+math.cos(a)*.07,y+math.sin(a)*.07,.12),.055,M(c,.6),(1,1,.6),seg=8)
        ball((x,y,.14),.045,M('#ffab00',.6),seg=8)
def light(sky):
    w=D.worlds.new('w'); bpy.context.scene.world=w; w.use_nodes=True; nt=w.node_tree; b=next(n for n in nt.nodes if n.type=='BACKGROUND'); b.inputs[1].default_value=.75
    tc=nt.nodes.new('ShaderNodeTexCoord'); sp=nt.nodes.new('ShaderNodeSeparateXYZ'); cr=nt.nodes.new('ShaderNodeValToRGB'); nt.links.new(tc.outputs['Generated'],sp.inputs[0]); nt.links.new(sp.outputs[2],cr.inputs[0]); nt.links.new(cr.outputs[0],b.inputs[0])
    e=cr.color_ramp.elements; e[0].position=0; e[0].color=hexc(sky[0]); e[1].position=.55; e[1].color=hexc(sky[1])
    s=D.lights.new('s','SUN'); s.energy=2.6; s.angle=.12; s.color=hexc('#fff0d2')[:3]; so=D.objects.new('s',s); bpy.context.collection.objects.link(so); so.rotation_euler=(math.radians(48),math.radians(-22),math.radians(-25))
    c=cam((0,-9.5,4.4),(0,0.5,4.4-10*math.tan(math.radians(10))),fov=75); c.data.sensor_fit='VERTICAL'; c.data.sensor_height=c.data.sensor_width; c.data.shift_y=-.319
if __name__=='__main__':
    W,H,spp=(int(x) for x in sys.argv[2:5])
    for n in sys.argv[1].split(','):
        t=time.time(); reset(); scene(n); light(P[n][3]); sc=bpy.context.scene
        sc.render.film_transparent=False; sc.render.resolution_x=W; sc.render.resolution_y=H; sc.cycles.samples=spp; sc.cycles.use_denoising=True; sc.view_settings.view_transform='Standard'
        sc.render.threads_mode='FIXED'; sc.render.threads=int(os.environ.get('TH','2')); sc.render.image_settings.file_format='PNG'; sc.render.filepath=os.path.abspath(f'out/bg_{n}.png'); O.render.render(write_still=True)
        print('DONE',n,round(time.time()-t),flush=True)
