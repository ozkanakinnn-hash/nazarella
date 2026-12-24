from lib import *
import beads, dio, time
beads_ok=1
def kul():
    m=mat('#9a9ea8',.95); o=box((0,0,0),(1.85,.5,1.85),m,bev=.22); q=random.Random(1)
    for i in range(26): ball((q.uniform(-.75,.75),-.27,q.uniform(-.75,.75)),q.uniform(.07,.2),mat(q.choice(['#868a95','#adb1ba','#7b7f8a']),.95),(1.2,.35,1),seg=16)
def mermer():
    box((0,0,0),(1.8,1,1.8),mat('#e9ecf1',.18,0,.6),bev=.16); v=mat('#9aa6ba',.3)
    for p in ([(-.8,-.5,.5),(-.3,-.51,.2),(-.05,-.51,.3),(.4,-.51,-.2),(.8,-.5,-.35)],[(-.05,-.51,.3),(.2,-.51,.8)],[(-.6,-.5,-.8),(-.25,-.51,-.35),(.4,-.51,-.2)]): tube(p,.022,v,kind='POLY')
def kirec():
    w=mat('#eef2f7',.6); os_=[ball((x,0,z),r,None,(1,.6,1)) for x,z,r in((0,0,.72),(.55,.3,.45),(-.55,.35,.42),(.5,-.45,.45),(-.5,-.42,.48),(0,.65,.38),(0,-.7,.36))]; remesh(os_,.03,w,8)
    ball((0,-.38,.05),.42,cglass('#1291b8','#2cbcd6','#7de8f2',0,.2),(1,.4,.9))
def balon(): dio.balloon((0,0,.32),.78,['#e0142f','#ffd23c'])
def tas(): dio.head((0,.1,-1.0),1.15,2,m=mat('#c9bfae',.85))
def telkari():
    s=mat('#d5dbe6',.18,metal=1); ball((0,0,0),.62,beads.gl('r'))
    for a in range(4): torus((0,0,0),.92,.055,s,(math.pi/2,0,a*math.pi/4))
    for z in(-.45,0,.45): torus((0,0,z),math.sqrt(.92**2-z*z),.055,s)
    for z in(-.95,.95): ball((0,0,z),.14,s)
def sis():
    f=mat('#e3e9f2',.95); os_=[ball((x,0,z),r,None,(1,.7,1)) for x,z,r in((0,.12,.6),(.55,-.05,.42),(-.58,-.08,.44),(.22,-.3,.42),(-.2,-.3,.42))]; remesh(os_,.03,f,4)
def kilit():
    torus((0,.05,.35),.48,.13,mat('#aab3c2',.25,metal=1),(math.pi/2,0,0),(1,1.25,1)); box((0,0,-.35),(1.5,.7,1.15),mat('#7a4a2c',.5,0,.5),bev=.16)
    for x in(-.62,.62): box((x,-.02,-.35),(.14,.74,1.17),mat('#d79a2b',.25,metal=1),bev=.04)
    ball((0,-.36,-.25),.17,mat('#1a1010',.5),(1,.3,1)); box((0,-.36,-.48),(.13,.06,.35),mat('#1a1010',.5),bev=.03)
A=dict(kul=kul,mermer=mermer,kirec=kirec,balon=balon,tas=tas,telkari=telkari,sis=sis,kilit=kilit)
t=time.time()
for n in A: reset(); A[n](); beads.studio(); render('o_'+n,200,spp=40,exposure=.1)
print('DONE obst',time.time()-t)
