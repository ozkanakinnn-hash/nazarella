from lib import *
import time
def studio(o=2.35):
    world('#cfdcf5',.38)
    area((-2.4,-4,3.2),(0,0,0),1.3,190,sy=1.8)
    area((3,-3,-2),(0,0,-.3),1.2,45,'#dfe9ff')
    area((0,3,2),(0,0,0),3,120)
    cam((0,-8,1.0),(0,0,0),ortho=2.5)
G=dict(b=('#061a7a','#1746e0','#4f8bff'),r=('#7a0014','#e0142f','#ff5a4a'),y=('#c25a00','#ffa200','#ffd84a'),g=('#04592a','#0fa348','#6be36a'),p=('#4a0f9e','#9a3df0','#dc8bff'),t=('#056a78','#12b5b8','#7df5e2'))
def gl(k,t=.12,e=.22): return cglass(*G[k],t,e)
def lens(r,th,y,m): return ball((0,y,0),r,m,(1,th,1),seg=64)
def nazar():
    lens(1,.5,0,gl('b')); lens(.66,.42,-.27,cglass('#b9c9e6','#f4f8ff','#ffffff',0,.12)); lens(.44,.4,-.41,cglass('#1c86d6','#45b4f2','#9fe3ff',0,.15)); lens(.23,.4,-.51,mat('#0a1233',.05,0,1))
def nar():
    g=gl('r',.35,.2); ball((0,0,-.14),.86,g,(1.04,.7,.96),seg=64)
    ds=mat('#8f0016',.1,0,1,emit=.05); random.seed(4)
    for i in range(18):
        a=random.random()*6.28; r=random.random()**.5*.52; ball((math.cos(a)*r,-.18+random.uniform(-.12,.12),-.16+math.sin(a)*r),.11,ds,(1,.8,1.3),seg=16)
    extr([(-.2,-.12,1),(-.4,.27,1),(-.19,.14,1),(0,.33,1),(.19,.14,1),(.4,.27,1),(.2,-.12,1)],.1,.05,gl('r',0,.2),loc=(0,0,.72))
def kehribar():
    g=gl('y',.25,.25)
    pts=[(0,1.0),(.62,.52),(.86,0),(.62,-.52),(0,-1.0),(-.62,-.52),(-.86,0),(-.62,.52)]
    extr(pts,.16,.24,g,smooth_curve=False,seg=3); extr([(x*.5,y*.52) for x,y in pts],.05,.09,cglass('#e08600','#ffc22e','#fff0a0',.1,.25),loc=(0,-.36,0),smooth_curve=False,seg=2)
def yonca():
    g=gl('g'); r=.5; k=.43
    os_=[ball((sx*k,0,sz*k),r,None,(1,.75,1)) for sx in(-1,1) for sz in(-1,1)]+[ball((0,0,0),.5,None,(1,.75,1))]
    remesh(os_,.03,g,6); ball((0,-.36,0),.2,cglass('#b7cf00','#e6f53c','#ffffb0',0,.2),(1,.6,1))
def lale():
    pts=[(0,-.9),(.5,-.7),(.7,-.15),(.74,.35),(.8,.78,1),(.4,.46),(.28,.4,1),(.18,.58),(0,.9,1),(-.18,.58),(-.28,.4,1),(-.4,.46),(-.8,.78,1),(-.74,.35),(-.7,-.15),(-.5,-.7)]
    extr(pts,.1,.17,gl('p'),res=20,seg=10)
    extr([(0,-.55),(.2,-.1),(0,.5,1),(-.2,-.1)],.04,.08,cglass('#ff9ad8','#ffd0ee','#ffffff',0,.15),loc=(0,-.24,-.08))
def firuze():
    o=cyl((0,0,0),1.0,.75,gl('t'),(math.pi/2,0,0),v=6,smooth=False); o.rotation_euler=(math.pi/2,math.radians(30),0); bevel(o,.24,8)
    for p in o.data.polygons: p.use_smooth=True
    torus((0,-.4,0),.4,.1,mat('#eafffb',.05,0,1),(math.pi/2,0,0)); lens(.32,.3,-.36,mat('#0b6f78',.05,0,1))
def cubuk():
    cyl((0,0,0),.4,1.7,mat('#f4f8ff',.05,0,1),(0,math.pi/2,0),bev=.1)
    cols=['r','y','b','g']
    for j,c in enumerate(cols):
        pts=[(-.78+1.56*i/40,.33*math.sin(i*.36+j*1.571),.33*math.cos(i*.36+j*1.571)) for i in range(41)]
        tube(pts,.125,gl(c,0,.2))
    for s in(-1,1): cyl((s*.88,0,0),.47,.2,mat('#f0a020',.18,0,1,1),(0,math.pi/2,0),bev=.07)
def kor():
    ball((0,0,0),.92,cglass('#a81400','#ff4a00','#ffb02e',0,.9)); ball((0,-.3,0),.7,cglass('#ff6a00','#ff9d00','#ffe45a',0,.9)); ball((-.03,-.56,.03),.45,cglass('#ffc400','#ffe45a','#fffbe0',0,.9))
    random.seed(9); d=mat('#3a1420',.45,0,.6)
    for i in range(8):
        a=i*.785+.2; x,z=math.cos(a)*.84,math.sin(a)*.84; ball((x,-.25,z),.2,d,(1.15,.5,.7),(0,-a+math.pi/2,0),16)
def prizma():
    ball((0,0,0),.97,cglass('#8fa3cc','#eef3ff','#ffffff',0,.1),seg=64); cols='rygtbp'
    for ring,(n,R,r) in enumerate([(1,0,.27),(6,.47,.23),(12,.82,.18)]):
        for i in range(n):
            a=i/n*6.28+ring*.3; y=-math.sqrt(max(0,.97**2-R*R)); nrm=Vector((math.cos(a)*R,y,math.sin(a)*R)); q=nrm.to_track_quat('-Y','Z').to_euler(); c=cols[(i+ring)%6]
            ball(nrm,r,gl(c,0,.2),(1,.35,1),q,24); ball(nrm*1.07,r*.42,mat('#ffffff',.05,0,1),(1,.35,1),q,16)
def kirlangic():
    b=gl('b',0,.2); w=cglass('#c3d0ea','#f4f8ff','#ffffff',0,.1)
    extr([(-.05,-.3),(.3,.2),(.95,.72,1),(.98,.5),(.66,-.05),(.22,-.42)],.03,.08,b,loc=(.02,.05,.1)); extr([(.05,-.3),(-.3,.2),(-.95,.72,1),(-.98,.5),(-.66,-.05),(-.22,-.42)],.03,.08,b,loc=(-.02,.05,.1))
    extr([(-.16,.1),(-.34,-.62,1),(-.06,-.28),(.06,-.28),(.34,-.62,1),(.16,.1)],.03,.06,b,loc=(0,.02,-.38))
    ball((0,-.1,0),.4,b,(.95,.8,1.25)); ball((0,-.27,-.08),.3,w,(.9,.7,1.2)); ball((0,-.16,.5),.36,b); ball((0,-.34,.38),.2,cglass('#a30019','#e3122d','#ff7a5a',0,.15),(1.1,.7,.8))
    for s in(-1,1): ball((s*.15,-.44,.58),.085,mat('#ffffff',.05,0,1),seg=16); ball((s*.14,-.51,.58),.05,mat('#0a1233',.05,0,1),seg=16)
    cyl((0,-.6,.48),.075,.22,mat('#ffab00',.2,0,1),(math.pi/2,0,0),r2=0,v=16)
A=dict(nazar=nazar,nar=nar,kehribar=kehribar,yonca=yonca,lale=lale,firuze=firuze,cubuk=cubuk,kor=kor,prizma=prizma,kirlangic=kirlangic)
if __name__=='__main__':
  for n in sys.argv[1].split(','):
      t=time.time(); reset(); A[n](); studio(); render('b_'+n,int(sys.argv[2]) if len(sys.argv)>2 else 256,spp=48,exposure=.35); print('DONE',n,round(time.time()-t,1))
