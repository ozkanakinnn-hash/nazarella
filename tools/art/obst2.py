"""Engellerin kalan gorselleri: python obst2.py [ad,ad] -> out/o_<ad>.png"""
from lib import *
import beads, dio, time
ST=lambda c='#e9ecf1': mat(c,.18,0,.6)
GOLD=lambda: mat('#e0a030',.25,metal=1)
def mermer_saglam():
    box((0,0,0),(1.8,1,1.8),ST('#f1f3f7'),bev=.16); g=GOLD()
    for p,s in (((0,-.5,.68),(1.36,.08,.09)),((0,-.5,-.68),(1.36,.08,.09)),((.68,-.5,0),(.09,.08,1.36)),((-.68,-.5,0),(.09,.08,1.36))): box(p,s,g,bev=.03)
    # ortada Kem Goz kabartmasi: kendini her yere kazitmis
    ball((0,-.5,0),.42,ST('#c9d0dc'),(1,.3,1)); ball((0,-.6,0),.25,ST('#8f9aad'),(1,.3,1)); ball((0,-.66,0),.11,mat('#3a4256',.3),(1,.4,1))
    box((0,-.6,.36),(.9,.1,.12),ST('#aab4c4'),(0,.12,0),.04)
def toprak():
    m=mat('#b98a58',.95); box((0,0,0),(1.85,.5,1.85),m,bev=.22); q=random.Random(4)
    for i in range(22): ball((q.uniform(-.72,.72),-.27,q.uniform(-.72,.72)),q.uniform(.06,.17),mat(q.choice(['#a5764a','#c99a68','#94673e','#d8b184']),.95),(1.2,.4,1),seg=14)
def toprak_sert():
    m=mat('#8a5f3a',.95); box((0,0,0),(1.85,.6,1.85),m,bev=.2); q=random.Random(9)
    for i in range(12): dio.ico((q.uniform(-.68,.68),-.3,q.uniform(-.68,.68)),q.uniform(.14,.27),mat(q.choice(['#7a5230','#9a6d44','#6b4728','#b08256']),.95),(1.1,.5,1),jit=.12,seed=i,sub=1)
def kafes():
    s=mat('#e3e8f2',.2,metal=.9)
    for a in range(4): torus((0,0,0),.95,.05,s,(math.pi/2,0,a*math.pi/4))
    for z in(-.48,0,.48): torus((0,0,z),math.sqrt(.95**2-z*z),.05,s)
    for z in(-1.0,1.0): ball((0,0,z),.13,s)
def sandik():
    w=mat('#8a4b25',.55,0,.4); g=GOLD(); box((0,0,-.32),(1.7,1.0,.95),w,bev=.08)
    o=cyl((0,0,.16),.5,1.7,w,(0,math.pi/2,0),v=40); o.scale=(1.05,1,1)
    for x in(-.68,.68,0): 
        box((x,-.02,-.32),(.16,1.04,.97),g,bev=.03); o=cyl((x,0,.16),.53,.16,g,(0,math.pi/2,0),v=40); o.scale=(1.05,1,1)
    box((0,-.53,.1),(1.72,.06,.1),g,bev=.02); box((0,-.58,-.02),(.42,.12,.5),g,bev=.06); ball((0,-.65,.02),.09,mat('#2a1508',.5),(1,.4,1)); box((0,-.65,-.11),(.07,.05,.2),mat('#2a1508',.5),bev=.02)
def anahtar():
    g=mat('#ffc21e',.22,metal=.85); r=(0,.6,0); torus((-.36,0,.48),.36,.13,g,(math.pi/2,0,0)); ball((-.36,-.05,.48),.2,cglass('#7a0014','#e0142f','#ff5a4a',0,.3),(1,.5,1))
    d=Vector((.66,0,-.75)).normalized(); a=Vector((-.1,0,.2))
    e=a+d*1.35; tube([tuple(a),tuple(a+d*.6),tuple(e)],.11,g,kind='POLY'); n=Vector((-d.z,0,d.x))*-1
    for k,l in((1.28,.42),(.98,.32)): p=a+d*k; tube([tuple(p),tuple(p-n*l)],.09,g,kind='POLY')
def kedi():
    f=mat('#ffffff',.7,sss=.15); pk=mat('#f2a3ab',.5); dk=mat('#2a1a1a',.5); ball((0,0,-.08),.8,f,(1.1,.8,.92))
    for s in(-1,1):
        o=cyl((s*.52,.05,.62),.32,.66,f,(0,s*.3,0),r2=.04,v=32); o.scale=(1,.5,1); o=cyl((s*.51,-.09,.58),.2,.44,pk,(.05,s*.3,0),r2=.03,v=32); o.scale=(1,.35,1)
        c=(('#8a3b00','#f09a10','#ffe07a'),('#0a2f9e','#2f7df5','#9fd6ff'))[s>0]
        ball((s*.36,-.56,.04),.23,mat('#ffffff',.05,0,1),(1,.55,1.1)); ball((s*.35,-.65,.04),.17,cglass(*c,0,.25),(1,.4,1.05)); ball((s*.35,-.71,.04),.085,dk,(1,.4,1.3))
        ball((s*.17,-.66,-.33),.19,f,(1.1,.7,.85))
        for k in range(3): tube([(s*.3,-.76,-.33+.05*(k-1)),(s*.7,-.78,-.3+.11*(k-1)),(s*1.0,-.7,-.33+.17*(k-1))],.014,mat('#c8cfdb',.4))
    ball((0,-.82,-.2),.08,pk,(1.3,.7,.8)); tube([(-.12,-.83,-.38),(-.05,-.85,-.42),(0,-.85,-.34),(.05,-.85,-.42),(.12,-.83,-.38)],.018,dk)
def soluk():
    ball((0,0,0),.88,cglass('#5c6472','#9ba3b2','#cfd5df',.1,.1),(1,.7,1),seg=64); ball((0,-.42,0),.42,mat('#b9c0cc',.3,0,1),(1,.4,1)); ball((0,-.58,0),.2,mat('#8a93a3',.3,0,1),(1,.35,1))
def heykel():
    import chars
    real=lib.cglass; chars.cglass=lambda d,m,l,*a,**k: mat('#f3f0ea',.25,0,.5) if m in('#565d6d',) else mat('#dcd9d2',.3,0,.5) if m!='#7c8598' else mat('#b9b6ae',.35)
    old=chars.studio; chars.studio=lambda *a,**k:None; chars.kem(); chars.studio=old; chars.cglass=real
    box((0,0,-1.45),(1.5,.9,.7),mat('#efe6d4',.6),bev=.06); box((0,0,-1.12),(1.75,1.05,.12),mat('#f7f0e2',.6),bev=.03); box((0,-.47,-1.45),(.9,.04,.26),GOLD(),bev=.02); studio_h()
def studio_h():
    world('#dfe8fb',.45); area((-3,-5,5),(0,0,0),2.5,420); area((4,-4,1),(0,0,0),2.5,130,'#ffe2c0'); area((1,4,4),(0,0,0),3,380,'#cfe0ff'); cam((0,-12,.2),(0,0,-.3),fov=2*math.degrees(math.atan(3.9/2/12)))
import lib
A=dict(mermer_saglam=mermer_saglam,toprak=toprak,toprak_sert=toprak_sert,kafes=kafes,sandik=sandik,anahtar=anahtar,kedi=kedi,soluk=soluk,heykel=heykel)
if __name__=='__main__':
    for n in (sys.argv[1].split(',') if len(sys.argv)>1 else A):
        t=time.time(); reset(); A[n]()
        if n!='heykel': beads.studio()
        render('o_'+n,480 if n=='heykel' else 220,spp=40,exposure=.1); print('DONE',n,round(time.time()-t,1),flush=True)
