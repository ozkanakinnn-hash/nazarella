from lib import *
import time, bmesh
R=random.Random
def M(c,r=.7,**k): return mat(c,r,**k)
def prism(p,w,d,h,m,over=.12):
    v=[(-w/2-over,-d/2-over,0),(w/2+over,-d/2-over,0),(w/2+over,d/2+over,0),(-w/2-over,d/2+over,0),(0,-d/2-over,h),(0,d/2+over,h)]
    me=D.meshes.new('p'); me.from_pydata(v,[],[(0,3,2,1),(0,1,4),(2,3,5),(1,2,5,4),(3,0,4,5)]); o=D.objects.new('p',me); bpy.context.collection.objects.link(o); o.location=p; me.materials.append(m); return bevel(o,.04,3)
def hip(p,w,d,h,m,top=.25):
    o=cyl(p,.7071,h,m,(0,0,0),r2=.7071*top,v=4,smooth=False); o.rotation_euler=(0,0,math.pi/4); O.object.transform_apply(location=False,rotation=True,scale=False); o.scale=(w,d,1); O.object.transform_apply(location=False,rotation=False,scale=True); return bevel(o,.04,3)
def arch(p,w,h,m,rz=0,t=.08):
    e=Vector((math.sin(rz),-math.cos(rz),0))
    b=box((p[0],p[1],p[2]+(h-w/2)/2),(w,t,h-w/2),m,(0,0,rz),0); c=cyl((p[0],p[1],p[2]+h-w/2),w/2*.999,t*.94,m,(math.pi/2,0,rz),v=32,smooth=False); return b,c
def base(top,side='#c9b28f',water=None,r=3.1):
    cyl((0,0,-.28),r,.56,M(side,.85),bev=.12,v=96); cyl((0,0,.03),r-.1,.12,M(top,.85),bev=.05,v=96)
    if water: cyl((0,0,.07),r-.22,.08,cglass(*water,0,.12),bev=.03,v=96)
def tree(p,s=1,c='#5f8f4a',tr='#7a5a3e'):
    tube([p,(p[0]+.05*s,p[1],p[2]+.5*s),(p[0]-.03*s,p[1],p[2]+.95*s)],.08*s,M(tr))
    for i,(x,y,z,r) in enumerate([(0,0,1.25,.5),(-.35,.05,1.0,.34),(.36,-.05,1.05,.36),(.05,-.25,1.0,.33)]): subd(ico((p[0]+x*s,p[1]+y*s,p[2]+z*s),r*s,M(c)),1)
def ico(p,r,m,s=(1,1,1),sub=2,jit=0,seed=1):
    O.mesh.primitive_ico_sphere_add(subdivisions=sub,radius=r,location=p); o=cur(); o.scale=s
    if jit:
        q=R(seed)
        for v in o.data.vertices: v.co*=1+q.uniform(-jit,jit)
    return fin(o,m)
def cyp(p,h=1.4): cyl((p[0],p[1],p[2]+.1),.05,.2,M('#6b4b34')); ball((p[0],p[1],p[2]+h/2+.12),.2,M('#3e7246'),(1,1,h/.4*1.0))
def nz(p,r=.13):
    ball(p,r,cglass('#061a7a','#1746e0','#4f8bff',0,.3),(1,.5,1),seg=20); ball((p[0],p[1]-r*.36,p[2]),r*.62,M('#ffffff',.1),(1,.35,1),seg=16); ball((p[0],p[1]-r*.52,p[2]),r*.32,M('#0a1233',.1),(1,.35,1),seg=16)
def nazarkoy():
    base('#a9c47c'); st=M('#e9dcc6',.9); rf=M('#c8553a',.7)
    box((.65,.5,.85),(2.6,1.9,1.6),st,bev=.06); prism((.65,.5,1.62),2.6,1.9,.95,rf,.2)
    for i in range(7): tube([(-.75+i*.0,-.62,1.66),(-.75,1.6,1.66)],.01,rf) if 0 else None
    box((1.5,.9,2.5),(.5,.5,1.3),st,bev=.05); box((1.5,.9,3.18),(.62,.62,.14),rf,bev=.03)
    arch((.15,-.47,.1),1.0,1.15,M('#7a4a34')); arch((.15,-.5,.1),.8,1.0,M('#ff8a1e',.4,emit=2.6,ecol='#ff7a10'),t=.1); ball((.15,-.62,.32),.24,M('#ffd23c',.3,emit=2.2,ecol='#ffb020'),(1,.4,1))
    arch((1.35,-.47,.75),.42,.6,M('#2f6fae',.4)); box((1.35,-.5,.7),(.6,.16,.08),M('#8a5a3c'))
    tube([(-1.75,-.4,.05),(-1.7,-.4,.8),(-1.95,-.4,1.5),(-1.6,-.4,2.1)],.15,M('#7d6248'),radii=[1.4,1,.8,.5]); 
    for a,b in (((-1.78,-.4,1.2),(-1.0,-.55,1.9)),((-1.85,-.4,1.35),(-2.55,-.5,1.8))): tube([a,((a[0]+b[0])/2,a[1]-.05,(a[2]+b[2])/2+.12),b],.08,M('#7d6248'))
    for x,y,z,r in((-1.6,-.2,2.45,.62),(-2.35,-.3,2.1,.45),(-1.05,-.3,2.2,.42),(-1.95,.2,2.7,.45)): subd(ico((x,y,z),r,M('#7ea062'),jit=.06),1)
    for x,z in((-2.5,1.35),(-2.1,1.55),(-1.45,1.6),(-1.0,1.4),(-.8,1.7)): tube([(x,-.75,z),(x,-.72,z+.5)],.012,M('#c4122d')); nz((x,-.78,z-.06),.17)
    for x,c in((-.75,'#1746e0'),(-.45,'#e0142f'),(-.2,'#ffa200')): cyl((x,-1.75,.25),.17,.32,M('#b98a5a'),r2=.2); ball((x,-1.75,.42),.15,cglass(c,c,'#ffffff',0,.2),(1,1,.7))
    cyp((2.4,.2,.08),1.5)
def efes():
    base('#d9c79c'); w=M('#efe6d4',.75); w2=M('#dccfb4',.8)
    for i in range(4): box((0,.15+i*.16,.15+i*.13),(5.0-i*.22,2.4-i*.3,.14),w2,bev=.03)
    y0=.75; box((0,y0+.45,2.0),(4.2,.3,3.0),w2,bev=.03)
    for lv,(z,h,n) in enumerate([(.62,1.35,4),(2.25,1.05,4)]):
        for i in range(n):
            x=-1.75+i*3.5/(n-1)
            for dx in(-.2,.2): cyl((x+dx,y0,z+h/2),.095,h,w,v=20); box((x+dx,y0,z+h+.04),(.26,.26,.1),w,bev=.02); box((x+dx,y0,z),(.26,.26,.1),w,bev=.02)
            box((x,y0+.02,z+h+.17),(.78,.5,.16),w,bev=.02)
            if lv==1: prism((x,y0+.02,z+h+.25),.72,.42,.26,w,.03)
        box((0,y0+.25,z+h+.17),(4.2,.35,.16),w,bev=.02)
        for i in range(3): arch((-1.17+i*1.17,y0+.29,z),.44 if lv else .55,h*.82,M('#6d5c49'))
    for x,h in((-2.5,1.1),(2.45,.7)): cyl((x,-.7,h/2+.08),.17,h,w,v=20); cyl((x,-.7,h+.1),.23,.12,w)
    cyl((1.4,-1.75,.24),.17,1.1,w,(0,math.pi/2,.5),v=20); 
    for i in range(12):
        q=R(i); a=q.uniform(3.4,6.0); r=q.uniform(2.0,2.75); x,y=math.cos(a)*r,math.sin(a)*r*.95; tube([(x,y,.05),(x,y,.3)],.012,M('#5a8a4a')); ball((x,y,.32),.09,M('#e0142f',.5),(1,1,.7),seg=12)
def pamukkale():
    base('#b9c3cf','#98a3b2'); w=M('#d3dbe6',.7)
    q=R(3); lev=[(0,1.35,2.1,1.5),(-1.0,.5,1.5,1.15),(1.1,.55,1.25,1.1),(0,-.1,1.0,1.05),(-1.65,-.55,.72,.9),(1.55,-.55,.6,.95),(-.45,-1.15,.45,.95),(.85,-1.55,.26,.8),(-1.5,-1.65,.22,.62)]
    for x,y,h,r in lev:
        cyl((x,y,h/2),r*1.12,h,w,r2=r,v=40); torus((x,y,h),r*.95,.1,w); cyl((x,y,h+.02),r*.9,.06,cglass('#1291b8','#2cbcd6','#7de8f2',0,.12),v=40)
        for i in range(int(r*13)):
            a=math.pi+i/(int(r*13)-1)*math.pi; ball((x+math.cos(a)*r*1.0,y+math.sin(a)*r*1.0,h*.62+.0),.1*r+.02,w,(1,1,h*2.6+.8),seg=12)
    for x,h in((-.5,.9),(.0,1.15),(.5,.7)): cyl((x,1.95,2.1+h/2),.1,h,M('#e2d3b2'),v=16); box((x,1.95,2.1+h+.04),(.26,.26,.1),M('#e2d3b2'),bev=.02)
def balloon(p,r,cs):
    n=16; O.mesh.primitive_uv_sphere_add(segments=n*2,ring_count=20,radius=r,location=p); o=cur()
    for c in cs: o.data.materials.append(M(c,.45,coat=.3))
    for f in o.data.polygons:
        a=(math.atan2(f.center.y,f.center.x)+math.pi)/(2*math.pi)*n; f.material_index=int(a)%len(cs); f.use_smooth=True
    for v in o.data.vertices:
        if v.co.z<0: k=-v.co.z/r; v.co.z*=1.32; v.co.x*=1-.28*k*k; v.co.y*=1-.28*k*k
    b=r*1.72; box((p[0],p[1],p[2]-b),(r*.42,r*.42,r*.32),M('#9a6a3c'),bev=.02)
    for sx in(-1,1):
        for sy in(-1,1): tube([(p[0]+sx*r*.2,p[1]+sy*r*.2,p[2]-b+r*.1),(p[0]+sx*r*.3,p[1]+sy*r*.3,p[2]-r*1.15)],.012,M('#6b4b34'))
def kapadokya():
    base('#e2c08d','#c99d6b')
    def ch(x,y,h,r,c='#e6bf92',cap=1):
        cyl((x,y,h*.5),r,h,M(c,.9),r2=r*.36,v=28,bev=.05)
        if cap: ico((x,y,h+r*.18),r*.62,M('#7a5a4c',.9),(1,1,.62),jit=.05,seed=int(x*9)+7)
    for a in((-1.7,.6,2.5,.72),(-.75,1.1,3.0,.75),(.35,.75,2.2,.62),(1.45,1.0,2.7,.75),(2.2,.1,1.5,.5),(-2.3,-.4,1.35,.46),(-.6,-.1,1.5,.5)): ch(*a)
    ch(1.0,-.45,1.7,.85,cap=0); arch((1.0,-1.16,.08),.36,.62,M('#6b4433')); arch((.72,-.92,.95),.17,.26,M('#6b4433')); arch((1.25,-.9,.9),.17,.26,M('#6b4433')); arch((-.6,-.56,.08),.26,.42,M('#6b4433'))
    balloon((-1.5,-.9,3.75),.72,['#e0142f','#ffd23c']); balloon((1.55,-.5,4.25),.62,['#1746e0','#f4f8ff','#12b5b8','#f4f8ff']); balloon((.1,1.6,4.7),.45,['#9a3df0','#ffb0d8'])
    for x,y in((-1.4,-1.7),(0,-2.0),(2.0,-1.4)): subd(ico((x,y,.2),.2,M('#8a9a55'),jit=.1),1)
def head(p,s,hat=0,m=None,rz=0):
    m=m or M('#c9bfae',.9); g=lambda x,y,z:(p[0]+(x*math.cos(rz)-y*math.sin(rz))*s,p[1]+(x*math.sin(rz)+y*math.cos(rz))*s,p[2]+z*s)
    r=(0,0,rz); d=M('#8f8574',.9)
    cyl(g(0,0,.2),.42*s,.4*s,m,bev=.03); o=box(g(0,0,.85),(.95*s,.85*s,1.15*s),m,r,.22*s); 
    box(g(0,-.45,.88),(.17*s,.24*s,.46*s),m,r,.05*s); box(g(0,-.42,1.13),(.8*s,.14*s,.1*s),m,r,.04*s)
    for q in(-1,1): ball(g(q*.23,-.42,.99),.1*s,d,(1.2,.5,.7),r,16); ball(g(q*.5,0,.9),.13*s,m,(.6,1,1.3),r,16)
    box(g(0,-.43,.55),(.34*s,.06*s,.06*s),d,r,.01)
    if hat==1: cyl(g(0,0,1.75),.45*s,.8*s,m,r2=.14*s,bev=.03)
    elif hat==2: cyl(g(0,0,1.5),.52*s,.3*s,m,bev=.05)
    elif hat==3: ball(g(0,-.1,.38),.45*s,m,(.95,.8,.8),r)
def nemrut():
    base('#b9a27c','#93795a'); o=cyl((0,1.0,1.55),2.35,3.0,M('#cdbb98',.95),r2=.12,v=56)
    q=R(2)
    for i in range(70):
        a=q.uniform(3.2,6.2); t=q.random(); r=2.35*(1-t)+.05; ico((math.cos(a)*r*.98,1.0+math.sin(a)*r*.98,.1+t*2.95),q.uniform(.05,.12),M(q.choice(['#d8c8a6','#bda986','#c9b793']),.95),sub=1)
    box((0,-1.0,.25),(5.0,1.0,.4),M('#b7a88e',.9),bev=.06)
    head((-1.75,-.95,.4),.85,1,rz=-.12); head((-.6,-1.0,.4),.95,2); head((.62,-1.0,.4),.9,3); head((1.75,-.95,.4),.8,1,rz=.15); head((-1.3,-2.15,.05),.5,2,rz=.35)
    ball((1.7,2.2,3.0),.55,M('#ffb02e',.5,emit=1.3,ecol='#ff9a1e'))
def mardin():
    base('#d3b987','#b89766'); cs=['#e8c88e','#dfb878','#edd3a0','#d8ae6c']; q=R(8); k=M('#6a4a30')
    for lv in range(4):
        n=5-lv; y=-1.3+lv*.85; z=.08+lv*.72
        for i in range(n):
            x=(i-(n-1)/2)*1.0; h=q.uniform(.85,1.15); m=M(cs[(i+lv)%4],.88); box((x,y,z/2+h/2),(.95,.95,z+h),m,bev=.04); box((x,y,z+h),(1.02,1.02,.08),M('#f2deb4',.85),bev=.02)
            if (i+lv)%2: 
                for d in(-.2,.2): arch((x+d,y-.47,z+.25),.22,.45,k)
            else: arch((x,y-.47,z+.12),.36,.62,k)
    x,y=.75,1.65; cyl((x,y,2.4),.2,4.4,M('#edd3a0'),v=24); cyl((x,y,3.7),.32,.14,M('#dfb878'),v=24); cyl((x,y,4.2),.16,.8,M('#edd3a0'),v=24); cyl((x,y,4.8),.19,.5,M('#8d97a8',.4),r2=.01,v=24)
    ball((-.55,1.45,3.2),.5,M('#e8c88e'),(1,1,1.0)); cyp((-2.5,-.3,.05),1.2); cyp((2.55,-.3,.05),1.0)
W=('#0b5f9e','#1f9ed6','#8fe3ff')
def van():
    base('#a9bd84','#8d7a62',W); s=M('#f8fbff',.6)
    for x,y,h,r in((-1.3,1.7,2.6,1.25),(.5,1.95,3.3,1.4),(1.9,1.5,2.1,1.0)): cyl((x,y,h/2),r,h,M('#7f8fae',.9),r2=.03,v=9,smooth=False); cyl((x,y,h*.81),r*.4,h*.4,s,r2=.02,v=9,smooth=False)
    ico((.1,-.5,.05),1.5,M('#b7a27c',.9),(1.1,.8,.28),sub=3,jit=.03); st=M('#d59a6a',.85); st2=M('#b9774a',.8)
    box((0,-.45,.9),(.75,1.3,1.0),st,bev=.03); box((0,-.45,.85),(1.4,.7,.9),st,bev=.03); prism((0,-.45,1.38),.75,1.3,.32,st2,.05); 
    cyl((0,-.45,1.85),.42,.8,st,v=16,smooth=False); cyl((0,-.45,2.62),.52,.8,st2,r2=.02,v=16,smooth=False); arch((0,-1.12,.42),.26,.5,M('#5b3524')); 
    for a in(-.2,.2): arch((a,-.86,1.7),.1,.36,M('#5b3524'),t=.05)
    for x,y in((-1.0,-.7),(1.05,-.4),(.8,-1.05)): tree((x,y,.25),.5,'#e9a9c0')
    b=box((-1.55,-1.95,.2),(.75,.3,.16),M('#f4f8ff'),(0,0,.3),.06); tube([(-1.55,-1.95,.25),(-1.55,-1.95,1.0)],.02,M('#6b4b34')); o=extr([(0,0,1),(0,.62,1),(.42,.04,1)],.01,.01,M('#e0142f'),loc=(-1.53,-1.95,.32))
def rize():
    base('#5fa04c','#7a6247'); g=['#4f9a45','#5fae4e','#3f8a40']
    for j,(x,y,r,h) in enumerate([(-1.3,1.2,1.5,2.1),(1.2,1.4,1.4,2.6),(.0,1.9,1.3,3.0),(-2.0,-.2,.8,.9),(2.0,-.1,.85,1.1)]):
        ball((x,y,0),r,M(g[j%3],.9),(1,1,h/r))
        for t in range(1,7):
            z=h*t/7.4; rr=r*math.sqrt(1-(z/h)**2); n=int(rr*14)
            for i in range(n):
                a=math.pi*1.0+math.pi*i/(n-1); ball((x+math.cos(a)*rr,y+math.sin(a)*rr,z),.11,M(g[(j+1)%3],.95),(1.25,1.1,.9),seg=8)
    wd=M('#8a5a38'); 
    for sx in(-.5,.5):
        for sy in(-.35,.35): cyl((-.1+sx,-.35+sy,.4),.07,.8,wd,v=12)
    box((-.1,-.35,1.15),(1.4,1.0,.75),M('#a56d42'),bev=.03); 
    for i in range(5): box((-.1,-.87,.86+i*.14),(1.42,.03,.02),M('#6f4527'),bev=0)
    prism((-.1,-.35,1.5),1.4,1.0,.6,M('#b5503a'),.2); arch((-.1,-.86,.9),.3,.5,M('#4a2d1a')); 
    tube([(1.1,.1,.12),(1.0,-1.0,.12),(1.5,-1.7,.12),(1.3,-2.6,.12)],.3,cglass(*W,0,.15)); st=M('#b9b3a6',.9)
    pts=[(.35+1.7*i/12,-1.5,.15+.62*math.sin(math.pi*i/12)) for i in range(13)]; 
    for p_ in pts: box(p_,(.24,.5,.2),st,bev=.03)
    f=M('#ffffff',.9,sss=.3)
    for x,y,z,r in((-1.6,-.2,1.75,.3),(-1.25,-.25,1.85,.4),(-.85,-.2,1.75,.28),(1.3,.0,2.0,.33),(1.7,-.05,2.12,.42),(2.1,0,2.0,.3)): ball((x,y,z),r,f,(1.25,.8,.75))
    for x in(-2.2,-1.5,-.9): subd(ico((x,-1.7,.2),.26,M(g[1]),(1.2,1,.8),jit=.06),1)
def safranbolu():
    base('#a8b878','#a08262'); wl=M('#f7f2e6',.85); tm=M('#6a4028',.75); rf=M('#bf5238',.75); st=M('#c8b89c',.9); gl=M('#3f6c94',.3)
    def ev(x,y,w,d,s=1):
        h=.75*s; box((x,y,h/2+.05),(w*.86,d*.86,h),st,bev=.03); z=h+.05
        for f in range(2):
            fh=.8*s; box((x,y,z+fh/2),(w,d,fh),wl,bev=.02); box((x,y,z),(w+.08,d+.08,.08),tm,bev=.01)
            n=3
            for i in range(n):
                xx=x+(i-1)*w*.31; box((xx,y-d/2-.01,z+fh*.52),(w*.19,.06,fh*.56),tm,bev=.01); box((xx,y-d/2-.03,z+fh*.52),(w*.12,.06,fh*.44),gl,bev=0)
                yy=y+(i-1)*d*.31; box((x+w/2+.01,yy,z+fh*.52),(.06,d*.19,fh*.56),tm,bev=.01); box((x+w/2+.03,yy,z+fh*.52),(.06,d*.12,fh*.44),gl,bev=0)
            for sx in(-1,1): box((x+sx*(w/2-.03),y-d/2,z+fh/2),(.09,.08,fh),tm,bev=.01)
            z+=fh
        hip((x,y,z+.24*s),w+.55,d+.55,.48*s,rf,.22); arch((x,y-d*.43-.02,.08),.34*s,.55*s,tm)
    ev(-1.15,.9,1.7,1.5,1.05); ev(1.2,1.0,1.55,1.4,.9); ev(.35,-.75,1.5,1.25,.72)
    q=R(6)
    for i in range(26):
        a=q.uniform(3.3,6.1); r=q.uniform(1.95,2.8); x,y=math.cos(a)*r,math.sin(a)*r
        if abs(x-.35)<.8 and y>-1.6: continue
        for t in range(4): b=t*1.57; ball((x+math.cos(b)*.05,y+math.sin(b)*.05,.24),.07,M('#8a4be0',.5),(.7,.7,1.5),seg=10)
        ball((x,y,.32),.03,M('#ff7a1e',.5),seg=8); tube([(x,y,.05),(x,y,.2)],.015,M('#5a8a4a'))
    tree((-2.3,-.5,.05),.9); cyp((2.6,.1,.05),1.3)
def istanbul():
    base('#b9c48e','#8d7a62',W); st=M('#e6d8bd',.85); k=M('#5b4a3e'); 
    ico((-.7,.75,0),1.9,M('#9db574',.9),(1.15,.85,.42),sub=3,jit=.02); x,y=-.8,.5
    cyl((x,y,2.0),.72,2.9,st,v=40,bev=.03); cyl((x,y,3.5),.84,.14,M('#cdbb98'),v=40); cyl((x,y,3.85),.68,.6,st,v=40); cyl((x,y,4.2),.8,.12,M('#cdbb98'),v=40); cyl((x,y,4.95),.78,1.45,M('#4d6a8f',.5),r2=.02,v=40); ball((x,y,5.72),.07,M('#f0a020',.2,metal=1))
    for i in range(7):
        a=math.pi+.25+i*.44; arch((x+math.cos(a)*.66,y+math.sin(a)*.66,3.62),.17,.42,k,a+math.pi/2,t=.08)
    for z in(1.3,2.2): 
        for a in(4.3,4.95): arch((x+math.cos(a)*.7,y+math.sin(a)*.7,z),.15,.34,k,a+math.pi/2,t=.08)
    cs=['#e58a5a','#f0c25a','#d96a6a','#8fb8c9','#f2e0c0']; q=R(4)
    for i,(hx,hy) in enumerate([(-2.1,.1),(-1.75,-.45),(-1.15,-.65),(-.5,-.7),(.1,-.4),(.45,.2),(.75,.85)]):
        h=q.uniform(.7,1.05); box((hx,hy,.35+h/2),(.55,.5,h),M(cs[i%5],.85),bev=.03); hip((hx,hy,.35+h+.12),.66,.62,.24,M('#bf5238'),.2)
        for d in(-.12,.12): box((hx+d,hy-.26,.4+h*.55),(.12,.04,.2),k,bev=0)
    hx,hy=1.05,-1.75; hull=box((hx,hy,.28),(2.0,.55,.32),M('#f4f6fa',.5),(0,0,.12),.12); box((hx,hy,.17),(1.98,.54,.12),M('#26324f',.5),(0,0,.12),.05); box((hx,hy,.55),(1.35,.42,.26),M('#f4f6fa',.5),(0,0,.12),.05); box((hx+.05,hy,.78),(.85,.36,.2),M('#f4f6fa',.5),(0,0,.12),.04)
    for i in range(5): box((hx-.45+i*.22,hy-.22+(-.45+i*.22)*.12,.56),(.12,.03,.11),M('#3f6c94',.3),(0,0,.12),0)
    cyl((hx-.05,hy,1.08),.13,.45,M('#f0b020',.5)); cyl((hx-.05,hy,1.2),.135,.1,M('#26324f',.5))
    ico((2.15,.2,.05),.42,M('#b7a88e',.9),(1,1,.35),jit=.05); box((2.15,.2,.45),(.42,.42,.6),st,bev=.03); cyl((2.15,.2,1.1),.17,.75,st,v=20); cyl((2.15,.2,1.65),.22,.4,M('#4d6a8f',.5),r2=.02,v=20)
    for a,b,c in((.6,-1.2,2.5),(1.5,-.6,3.1),(.9,.2,3.7)): tube([(a-.22,b,c+.12),(a-.08,b,c+.13),(a,b,c),(a+.08,b,c+.13),(a+.22,b,c+.12)],.03,M('#ffffff'))
A={f.__name__:f for f in (nazarkoy,efes,pamukkale,kapadokya,nemrut,mardin,van,rize,safranbolu,istanbul)}
if __name__=='__main__':
  px=int(sys.argv[2]); spp=int(sys.argv[3])
  for n in sys.argv[1].split(','):
    t=time.time(); reset(); A[n]()
    world('#dfe9fb',.55); area((-6,-7,10),(0,0,1),3,1700,'#fff0da'); area((8,-4,4),(0,0,1),5,350,'#cfe0ff'); area((2,8,8),(0,0,1),5,700,'#e4ecff')
    cam((0,-17,10.5),(0,0,1.75),fov=26.5); render('d_'+n,px,int(px*1.0),spp=spp); print('DONE',n,round(time.time()-t,1),flush=True)
