from dio import *
def scene():
    g=['#8fc46a','#7db85c','#9bcd74','#6fae58']
    box((0,8,-.5),(60,60,1),M('#93c86d',.95),bev=0)
    for i,(x,y,r,h) in enumerate([(-7,15,6,3.2),(5.5,17,7,4.2),(0,22,9,5.6),(-13,20,7,4.5),(13,21,7,4.6)]): ball((x,y,-.2),r,M(g[i%4],.95),(1,.8,h/r),seg=64)
    # atolye
    st=M('#fbeeda',.9); rf=M('#e0603c',.7); X,Y=1.35,5.6
    box((X,Y+1,1.15),(3.6,2.4,2.3),st,bev=.08); prism((X,Y+1,2.28),3.6,2.4,1.35,rf,.28)
    for i in range(5): box((X,Y-.47-.0,2.42+i*0),(.01,.01,.01),rf,bev=0) if 0 else None
    box((X+1.2,Y+1.5,3.6),(.6,.6,1.6),st,bev=.06); box((X+1.2,Y+1.5,4.45),(.78,.78,.18),rf,bev=.04)
    f=M('#ffffff',.95,sss=.3)
    for i,(dx,dz,r) in enumerate([(0,.35,.22),(.18,.75,.3),(.45,1.2,.4)]): ball((X+1.2+dx,Y+1.5,4.6+dz),r,f,(1.15,.8,.85))
    arch((X-.75,Y-.23,.02),1.4,1.7,M('#8a5236')); arch((X-.75,Y-.28,.02),1.12,1.48,M('#ff8a1e',.4,emit=2.4,ecol='#ff7a10'),t=.1)
    arch((X+.95,Y-.23,.95),.62,.9,M('#1746e0',.4)); box((X+.95,Y-.3,.9),(.86,.22,.1),M('#8a5a3c'))
    # boncuk agaci
    tr=M('#80634a'); tx,ty=-2.35,4.6
    tube([(tx,ty,0),(tx+.1,ty,1.1),(tx-.15,ty,2.1),(tx+.1,ty,3.1)],.24,tr,radii=[1.5,1,.85,.5])
    for a,b in (((tx-.05,ty,1.7),(tx+1.25,ty-.2,2.55)),((tx-.1,ty,1.9),(tx-1.2,ty-.2,2.6))): tube([a,((a[0]+b[0])/2,a[1]-.05,(a[2]+b[2])/2+.18),b],.12,tr)
    for x,z,r,c in((0,3.75,1.0,'#6fa04e'),(-1.15,3.15,.75,'#7fb05a'),(1.1,3.1,.7,'#77a854'),(-.5,4.35,.75,'#86b862'),(.65,4.2,.7,'#7fb05a')): subd(ico((tx+x,ty+(.3 if r>.9 else -.05),z),r,M(c),jit=.05,seed=int(x*10)+20),1)
    pass
    for x,y,s in((-4.6,9,1.5),(4.9,9.5,1.6),(-3.6,12,1.3),(3.2,12.5,1.2),(5.2,6.5,1.2)): cyl((x,y,.2),.1,.5,M('#6b4b34')); ball((x,y,1.3*s),.42*s,M('#4c8a4e'),(1,1,2.6))
    # yol
    q=R(3)
    for i in range(46):
        t=i/45; x=.6-1.1*t+math.sin(t*5)*.5; y=5.1-9.2*t; 
        for k in(-1,0,1): ico((x+k*.42+q.uniform(-.08,.08),y+q.uniform(-.1,.1),.0),q.uniform(.17,.25),M(q.choice(['#ead9ba','#dcc7a2','#f2e5cb']),.95),(1.2,1,.28))
    # on cayir: cicek ve boncuk sepeti
    for i in range(110):
        x=q.uniform(-3.4,3.4); y=q.uniform(-3.6,4)
        if abs(x-(.6-1.1*((5.1-y)/9.2)))<1.0: continue
        c=q.choice(['#ffffff','#ffd23c','#e0142f','#ffb0d8']); 
        for t in range(5): a=t*1.257; ball((x+math.cos(a)*.07,y+math.sin(a)*.07,.12),.055,M(c,.6),(1,1,.6),seg=8)
        ball((x,y,.14),.045,M('#ffab00',.6),seg=8)
reset(); scene()
w=D.worlds.new('w'); bpy.context.scene.world=w; w.use_nodes=True; nt=w.node_tree; b=next(n for n in nt.nodes if n.type=='BACKGROUND'); b.inputs[1].default_value=.75
tc=nt.nodes.new('ShaderNodeTexCoord'); sp=nt.nodes.new('ShaderNodeSeparateXYZ'); cr=nt.nodes.new('ShaderNodeValToRGB'); nt.links.new(tc.outputs['Generated'],sp.inputs[0]); nt.links.new(sp.outputs[2],cr.inputs[0]); nt.links.new(cr.outputs[0],b.inputs[0])
e=cr.color_ramp.elements; e[0].position=0; e[0].color=hexc('#d9f1ff'); e[1].position=.55; e[1].color=hexc('#4fb2f5')
s=D.lights.new('s','SUN'); s.energy=2.6; s.angle=.12; s.color=hexc('#fff0d2')[:3]; so=D.objects.new('s',s); bpy.context.collection.objects.link(so); so.rotation_euler=(math.radians(48),math.radians(-22),math.radians(-25))
c=cam((0,-9.5,4.4),(0,0.5,4.4-10*math.tan(math.radians(10))),fov=75); c.data.sensor_fit='VERTICAL'; c.data.sensor_height=c.data.sensor_width; c.data.shift_y=-.319
W,H,sp_=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3])
bpy.context.scene.render.film_transparent=False
import lib
src=render
sc=bpy.context.scene
def r2():
    sc.render.resolution_x=W; sc.render.resolution_y=H; sc.cycles.samples=sp_; sc.cycles.use_denoising=True; sc.view_settings.view_transform='Standard'; sc.render.threads_mode='FIXED'; sc.render.threads=3; sc.render.image_settings.file_format='PNG'; sc.render.filepath=os.path.abspath('out/bg_wide.png'); O.render.render(write_still=True)
r2()
