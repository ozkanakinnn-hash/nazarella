"""Blender ciktilarini (out/) oyunun gorsellerine cevirir: python sprites.py <out klasoru> <assets klasoru>"""
import sys, os
from PIL import Image, ImageFilter, ImageDraw
O, A = sys.argv[1], sys.argv[2]
op = lambda n: Image.open(f'{O}/{n}.png').convert('RGBA')
box = lambda im: im.getchannel('A').point(lambda v: 255 if v > 8 else 0).getbbox()
trim = lambda im: im.crop(box(im))
def save(im, p):
    os.makedirs(os.path.dirname(f'{A}/{p}'), exist_ok=True); im.save(f'{A}/{p}.webp', quality=92, method=6)
GOLGE = dict(nazar=(23,70,224), nar=(224,20,47), kehribar=(255,150,0), yonca=(15,150,70), lale=(150,60,240), firuze=(18,170,175), cubuk=(70,80,110), kor=(255,90,0), prizma=(90,100,140), kirlangic=(23,70,224))
for n, c in GOLGE.items():
    a = trim(op('b_' + n)); S = 200; q = S * (.80 if n not in ('kor','prizma','kirlangic','cubuk') else .9)
    k = q / max(a.size); a = a.resize((round(a.width*k), round(a.height*k)), Image.LANCZOS)
    im = Image.new('RGBA', (S, S)); x, y = (S-a.width)//2, (S-a.height)//2-5
    al = Image.new('L', (S, S), 0); al.paste(a.getchannel('A'), (x, y+10)); al = al.filter(ImageFilter.GaussianBlur(7)).point(lambda v: int(v*.5))
    sh = Image.new('RGBA', (S, S), c+(0,)); sh.putalpha(al); im = Image.alpha_composite(im, sh); im.alpha_composite(a, (x, y)); save(im, 'beads/' + n)
k = trim(op('o_kul')); k = k.resize((200, 200), Image.LANCZOS); save(k, 'obstacles/kul')
for n in 'nazarkoy efes'.split():
    a = trim(op('d_' + n)); a.thumbnail((700, 700), Image.LANCZOS); save(a, 'places/' + n)
for n in 'ela nuri kem'.split():
    a = trim(op('c_' + n)); a.thumbnail((700, 700), Image.LANCZOS); save(a, 'characters/' + n)
b = box(op('c_cat'))
for n in ['cat', 'cat_happy', 'cat_shock', 'cat_sly']: save(op('c_' + n).resize((700, 700), Image.LANCZOS).crop(b), 'characters/' + n)
g = Image.open(f'{O}/bg_wide.png').convert('RGB').resize((1268, 1688), Image.LANCZOS); g.save(f'{A}/places/bg_nazarkoy.webp', quality=88, method=6)
# isik ve parca dokulari
r = Image.new('L', (128, 128)); r.putdata([int(255*max(0, 1-(((x-63.5)**2+(y-63.5)**2)**.5)/64)**2) for y in range(128) for x in range(128)])
w = Image.new('RGBA', (128, 128), (255,255,255,0)); w.putalpha(r); save(w, 'fx/glow')
s = Image.new('RGBA', (96, 96)); d = ImageDraw.Draw(s); d.polygon([(48,4),(84,40),(60,92),(18,66)], fill=(255,255,255,235)); d.polygon([(48,4),(60,92),(18,66)], fill=(255,255,255,150)); save(s.resize((48,48), Image.LANCZOS), 'fx/shard')
h = Image.new('RGBA', (256, 256)); d = ImageDraw.Draw(h); d.ellipse((14,14,242,242), outline=(255,255,255,255), width=18); save(h.filter(ImageFilter.GaussianBlur(3)), 'fx/ring')
# uygulama simgesi: kedi + nazar
N = 1024; ic = Image.new('RGB', (N, N)); px = ic.load()
for y in range(N):
    for x in range(N):
        t = min(1, (((x-512)**2+(y-430)**2)**.5)/760); px[x, y] = tuple(round(p+(q-p)*t) for p, q in zip((255,206,84),(255,150,0)))
c = op('c_cat_icon').resize((N, N), Image.LANCZOS); ic = ic.convert('RGBA')
al = Image.new('L', (N, N)); al.paste(c.getchannel('A').point(lambda v: v*80//255), (0, 30)); sh = Image.new('RGBA', (N, N), (120,50,0,0)); sh.putalpha(al.filter(ImageFilter.GaussianBlur(28)))
ic = Image.alpha_composite(Image.alpha_composite(ic, sh), c); ic.convert('RGB').save(f'{A}/icon.png')
print('tamam')
