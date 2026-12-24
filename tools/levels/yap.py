"""11-100. bolumlerin tasarimi ve hamle ayari.
python tools/levels/yap.py 11-20,38 [oyun]  -> haritalari data/levels.json'a yazar, otomatik oyuncuyla olcer, hedef kazanma oranina gore hamle verir.
Harita: o boncuk, . bosluk, a/A kul (Nemrut'ta toprak), m/M mermer, l kirec, b balon, t/T kafes, c kedi, s sis, x sandik, y anahtar, Kk/kk Kem Goz."""
import json, os, re, subprocess, sys
KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')); DOSYA = KOK + '/data/levels.json'
GODOT = os.environ.get('GODOT', '/opt/godot/godot')
O = 'ooooooo'
KINDS = 'nazar nar kehribar yonca lale firuze'.split()
# bolge -> (acilis, yedinci, final) kazanma hedefi %
HEDEF = {2:(95,78,58),3:(95,78,58),4:(92,72,50),5:(92,72,50),6:(90,70,50),7:(88,65,44),8:(86,63,43),9:(85,62,42),10:(82,57,36)}
def hedef(i):
    a, y, f = HEDEF[(i-1)//10+1]; p = (i-1)%10+1; m = (a+y)//2
    return {1:a,2:a-2,3:a-5,4:m,5:m-3,6:a-4,7:y,8:a-1,9:(m+y)//2,10:f}[p]
B = {}
def b(i, renk, harita, hedefler='', guc=(), ust=None, bas=(), tahta=None, kem=0):
    h = harita.split('/'); assert len(h) == 8 and all(len(r) == 7 for r in h), (i, [len(r) for r in h], len(h))
    d = {'id': i, 'colors': renk, 'moves': 60, 'goals': {}, 'tip': f'tip_{i}', 'map': h}
    for x in hedefler.split(): k, n = x.split(':'); d['goals'][k] = int(n)
    if kem: d['goals']['kem'] = kem
    if ust: d['over'] = ust.split('/'); assert len(d['over']) == 8 and all(len(r) == 7 for r in d['over']), i
    if bas: d['heads'] = [list(x) for x in bas]
    if guc: d['powers'] = [list(x) for x in guc]
    if tahta: d['board'] = tahta.split('/'); assert len(d['board']) == 8 and all(len(r) == 7 for r in d['board']), i
    B[i] = d
Q = '???????'
# 2 EFES: mermer
b(11,4,f'{O}/{O}/oomomoo/{O}/{O}/oommmoo/{O}/{O}','nazar:16',tahta=f'{Q}/{Q}/{Q}/?00????/???0???/{Q}/{Q}/{Q}')
b(12,4,f'.ooooo./{O}/oMoooMo/{O}/{O}/oMoooMo/{O}/.ooooo.','nar:20')
b(13,4,f'{O}/{O}/mmooomm/{O}/oommmoo/{O}/{O}/{O}','yonca:18',guc=[(3,3,'cubuk_d'),(6,3,'kor')])
b(14,5,f'oo...oo/{O}/omooomo/omooomo/omooomo/{O}/{O}/oo...oo','kehribar:22 lale:22')
b(15,5,f'{O}/oaaaaao/oamomao/oaaaaao/{O}/ommommo/{O}/{O}','nar:14')
b(16,5,f'{O}/mooooom/mmooomm/ommmmmo/{O}/{O}/{O}/{O}','nazar:20',guc=[(6,2,'cubuk_d'),(6,4,'kor')])
b(17,5,f'{O}/ooMMMoo/oMmmmMo/oMmamMo/oMMMMMo/{O}/{O}/{O}')
b(18,4,f'.ooooo./{O}/ooomooo/oomomoo/ooomooo/{O}/{O}/.ooooo.','nazar:24 kehribar:24')
b(19,5,f'{O}/{O}/MoMoMoM/{O}/moaoaom/oaaaaao/{O}/{O}','yonca:14')
b(20,5,f'oMMMMMo/oMmmmMo/oomMmoo/ooMMMoo/oaaaaao/oaaaaao/{O}/{O}')
# 3 PAMUKKALE: kirec
b(21,4,f'{O}/{O}/{O}/{O}/{O}/{O}/oollloo/{O}','nazar:22',tahta=f'{Q}/{Q}/{Q}/{Q}/???2???/?22????/{Q}/{Q}')
b(22,4,f'{O}/{O}/lloooll/{O}/{O}/{O}/{O}/{O}','nar:26')
b(23,5,f'..ooo../.ooooo./{O}/ooolooo/oollloo/ooolooo/{O}/.ooooo.','kehribar:20')
b(24,5,f'{O}/{O}/oaaaaao/oalalao/oaaaaao/{O}/oololoo/{O}','yonca:12')
b(25,5,f'{O}/omooomo/{O}/oolmloo/{O}/omooomo/{O}/{O}','nazar:20')
b(26,5,f'{O}/{O}/{O}/lllllll/{O}/{O}/{O}/{O}','nar:18',guc=[(5,2,'cubuk_d'),(5,4,'kor')])
b(27,5,f'lloooll/loooool/{O}/{O}/{O}/{O}/loooool/lloooll')
b(28,4,f'{O}/.ooooo./{O}/ooolooo/{O}/ooolooo/.ooooo./{O}','kehribar:26 yonca:26')
b(29,5,f'{O}/{O}/oMMMMMo/oMlllMo/oMMMMMo/{O}/{O}/{O}','nazar:14')
b(30,5,f'{O}/olooolo/ollollo/oolMloo/ollollo/olooolo/{O}/aaaaaaa')
# 4 KAPADOKYA: balon
b(31,4,f'{O}/{O}/{O}/{O}/ooboboo/{O}/{O}/{O}','nazar:18',tahta=f'{Q}/{Q}/?????3?/???33??/{Q}/{Q}/{Q}/{Q}')
b(32,4,f'.ooooo./{O}/{O}/obooobo/{O}/ooobooo/{O}/.ooooo.','nar:22')
b(33,5,f'ooo.ooo/{O}/{O}/{O}/{O}/{O}/obobobo/{O}','kehribar:16',guc=[(4,3,'cubuk_d'),(4,1,'cubuk_d')])
b(34,5,f'oaoaoao/oaoaoao/oaoaoao/{O}/{O}/obooobo/{O}/{O}','lale:14')
b(35,5,f'{O}/ommommo/{O}/{O}/oommmoo/{O}/obobobo/{O}','yonca:12')
b(36,5,f'{O}/{O}/{O}/oaaaaao/{O}/{O}/{O}/obobobo','nazar:14',guc=[(4,1,'cubuk_d'),(4,5,'kor')])
b(37,5,f'oo.o.oo/{O}/{O}/oMoooMo/{O}/{O}/{O}/obobobo')
b(38,5,f'{O}/{O}/{O}/{O}/obooobo/{O}/{O}/{O}','nar:26 yonca:26')
b(39,5,f'{O}/{O}/lloooll/{O}/{O}/{O}/obobobo/{O}','lale:14')
b(40,5,f'oMoooMo/{O}/ommmmmo/{O}/oaaaaao/oaaaaao/{O}/bobobob')
# 5 NEMRUT: toprak altinda tas bas
b(41,4,f'{O}/{O}/oaaoooo/oaaoooo/{O}/ooooaao/ooooaao/{O}','nazar:16',bas=[(2,1),(5,4)],tahta=f'{Q}/?1?????/??1????/?1?????/{Q}/{Q}/{Q}/{Q}')
b(42,4,f'{O}/oaaaaao/oaaaaao/oaaaaao/oaaaaao/{O}/{O}/{O}','nar:16',bas=[(1,1),(3,4)])
b(43,5,f'{O}/{O}/oAAoAAo/oAAoAAo/{O}/{O}/{O}/{O}','lale:22',bas=[(2,1),(2,4)])
b(44,5,f'..ooo../{O}/oaaaaao/oaaaaao/oaaaaao/oaaaaao/{O}/{O}','kehribar:18',bas=[(2,1),(4,4)])
b(45,5,f'{O}/omaaamo/omaaamo/{O}/omaaamo/omaaamo/{O}/{O}','yonca:12',bas=[(1,2),(4,3)])
b(46,5,f'{O}/aaoooaa/aaoooaa/{O}/aaoooaa/aaoooaa/{O}/{O}','nazar:14',bas=[(1,0),(1,5),(4,0),(4,5)],guc=[(3,3,'kor'),(6,3,'cubuk_d')])
b(47,5,f'{O}/oAAAAAo/oAAAAAo/oAAAAAo/oAAAAAo/{O}/{O}/{O}',bas=[(1,1),(1,4),(3,2)])
b(48,5,f'.ooooo./{O}/ooaaaoo/ooaaaoo/ooaaaoo/{O}/{O}/.ooooo.','nazar:24 kehribar:24',bas=[(2,2)])
b(49,5,f'{O}/{O}/laaoaal/oaaoaao/{O}/oololoo/{O}/{O}','nar:14',bas=[(2,1),(2,4)])
b(50,5,f'AAoooAA/AAoooAA/oooMooo/ooMMMoo/oooMooo/AAoooAA/AAoooAA/{O}',bas=[(0,0),(0,5),(5,0),(5,5)])
# 6 MARDIN: telkari kafes
b(51,4,f'{O}/{O}/{O}/oototoo/{O}/{O}/ootttoo/{O}','nazar:20',tahta=f'{Q}/{Q}/???3???/??3?3??/{Q}/{Q}/{Q}/{Q}')
b(52,4,f'{O}/tototot/{O}/{O}/{O}/tototot/{O}/{O}','kehribar:22',guc=[(3,3,'cubuk_d')])
b(53,5,f'.ooooo./{O}/oToooTo/{O}/ooTTToo/{O}/{O}/.ooooo.','nar:20')
b(54,5,f'{O}/ttooooo/oottooo/ooootto/ooooott/{O}/{O}/{O}','yonca:20 lale:20')
b(55,5,f'{O}/{O}/oaaaaao/oaaaaao/oaaaaao/{O}/{O}/{O}','nazar:12',ust='......./......./.t.t.t./..t.t../.t.t.t./......./......./.......')
b(56,5,f'{O}/{O}/ttttttt/{O}/{O}/ttttttt/{O}/{O}','kehribar:14',guc=[(3,3,'kor'),(6,3,'cubuk_d')])
b(57,5,f'{O}/{O}/{O}/TTTTTTT/{O}/oaaaaao/oaaaaao/{O}')
b(58,5,f'oo.o.oo/{O}/{O}/otoooto/{O}/{O}/{O}/oo.o.oo','nar:26 yonca:26')
b(59,5,f'{O}/{O}/ottttto/{O}/{O}/{O}/obobobo/{O}','lale:12')
b(60,5,f'{O}/TtoTotT/{O}/oMtttMo/{O}/TtoTotT/aaaaaaa/{O}')
# 7 VAN: kedi
b(61,4,f'{O}/{O}/{O}/ocoooco/{O}/{O}/{O}/{O}','nazar:22')
b(62,5,f'.ooooo./{O}/ooocooo/{O}/ocoooco/{O}/{O}/.ooooo.','kehribar:24')
b(63,5,f'{O}/ocoooco/{O}/oo...oo/oo...oo/{O}/ooocooo/{O}','lale:20')
b(64,5,f'{O}/oaoaoao/aoaoaoa/oaoaoao/{O}/ocoooco/{O}/{O}','nar:12')
b(65,5,f'{O}/omooomo/ooocooo/ommommo/{O}/ocoooco/omooomo/{O}','yonca:10')
b(66,5,f'{O}/ocococo/{O}/ooaaaoo/ooaaaoo/{O}/{O}/{O}','nazar:18',guc=[(5,2,'cubuk_d'),(5,4,'kor')])
b(67,5,f'coooooc/{O}/oMoooMo/{O}/{O}/oMoooMo/{O}/coooooc','kehribar:12')
b(68,5,f'{O}/{O}/oo...oo/oo...oo/{O}/{O}/ocoooco/{O}','nar:22 yonca:22')
b(69,5,f'{O}/otoooto/ooocooo/otoooto/{O}/oototoo/ocoooco/{O}','lale:14')
b(70,5,f'coooooc/oAAAAAo/oAAAAAo/oAAAAAo/{O}/oMMoMMo/{O}/oococoo')
# 8 RIZE: sis
b(71,4,f'{O}/{O}/{O}/oosssoo/oosssoo/{O}/{O}/{O}','nazar:22')
b(72,5,f'sssosss/{O}/{O}/{O}/{O}/{O}/{O}/sssosss','yonca:24')
b(73,5,f'{O}/{O}/sssssss/{O}/{O}/sssssss/{O}/{O}','nar:18',guc=[(3,3,'cubuk_d')])
b(74,5,f'.ooooo./osososo/{O}/osososo/{O}/osososo/{O}/.ooooo.','yonca:18 kehribar:18')
b(75,5,f'{O}/{O}/oaaaaao/oaaaaao/oaaaaao/{O}/{O}/{O}','nazar:12',ust='......./......./.sssss./.sssss./.sssss./......./......./.......')
b(76,5,f'{O}/ssoooss/ssoooss/{O}/{O}/ssoooss/ssoooss/{O}','lale:18',guc=[(3,3,'kor'),(4,3,'cubuk_d')])
b(77,5,'sssssss/sssssss/ssoooss/sooooos/sooooos/ssoooss/sssssss/sssssss','nazar:10')
b(78,5,f'{O}/osoooso/{O}/ooosooo/{O}/osoooso/{O}/{O}','kehribar:28 nar:28')
b(79,5,f'{O}/{O}/ossssso/ossssso/{O}/ocoooco/{O}/{O}','yonca:12')
b(80,5,'sssssss/sMoooMs/sooooos/sAAAAAs/sAAAAAs/sooooos/sMoooMs/sssssss')
# 9 SAFRANBOLU: sandik ve anahtar
b(81,4,f'{O}/ooyoyoo/{O}/{O}/{O}/ooxoxoo/{O}/{O}','nazar:20')
b(82,5,f'.ooooo./ooxxxoo/{O}/{O}/oyoyoyo/{O}/{O}/.ooooo.','nar:20')
b(83,5,f'xooooox/{O}/ooaaaoo/ooaaaoo/ooaaaoo/{O}/oyoooyo/{O}','kehribar:14')
b(84,5,f'...o.../..ooo../.ooooo./{O}/oxoooxo/{O}/oyoooyo/{O}','lale:16 yonca:16')
b(85,5,f'{O}/oxoooxo/{O}/ommommo/omyoymo/ommommo/{O}/{O}','nazar:10')
b(86,5,f'{O}/oaaaaao/oxoxoxo/{O}/oyoyoyo/{O}/oaaaaao/{O}','nar:12',guc=[(5,3,'kor')])
b(87,5,f'xooooox/oMoooMo/oyoooyo/{O}/{O}/oyoooyo/oMoooMo/xooooox','yonca:12')
b(88,5,f'{O}/{O}/oyoooyo/{O}/ooxoxoo/{O}/{O}/{O}','kehribar:26 nazar:26')
b(89,5,f'{O}/ooxoxoo/{O}/oyoooyo/{O}/{O}/{O}/{O}','lale:14',ust='......./......./sss.sss/sss.sss/sss.sss/......./......./.......')
b(90,5,f'xooooox/oMoooMo/oyMoMyo/{O}/ooxoxoo/oAAAAAo/oyoooyo/AAAAAAA')
# 10 ISTANBUL: Kem Goz
b(91,4,f'{O}/{O}/{O}/ooKkooo/ookkooo/{O}/{O}/{O}','nazar:16',kem=6)
b(92,4,f'.ooooo./{O}/{O}/ooKkooo/ookkooo/{O}/{O}/.ooooo.','kehribar:18 yonca:18',kem=6)
b(93,5,f'Kkooooo/kkooooo/{O}/ooaaaoo/ooaaaoo/ooaaaoo/{O}/{O}','lale:12',kem=6)
b(94,5,f'{O}/oaaaaao/oaKkaao/oakkaao/oaaaaao/{O}/{O}/{O}','nar:10',kem=8)
b(95,5,f'oMoooMo/{O}/ooKkooo/ookkooo/{O}/oMoooMo/{O}/{O}','nazar:12',kem=8)
b(96,5,f'{O}/{O}/ooKkooo/ookkooo/{O}/{O}/{O}/{O}','yonca:16',guc=[(5,1,'cubuk_d'),(5,3,'kor'),(5,5,'cubuk_y')],kem=12)
b(97,5,f'sssssss/sooooos/soKkoos/sokkoos/sooooos/sssssss/{O}/{O}',kem=11)
b(98,5,f'{O}/oxoooxo/{O}/oyoooyo/{O}/{O}/{O}/{O}','nar:26 kehribar:26')
b(99,5,f'{O}/ocoooco/{O}/ooKkooo/ookkooo/ottttto/{O}/{O}',kem=9)
b(100,5,f'{O}/oAAAAAo/oAKkAAo/oAkkAAo/oAAAAAo/{O}/{O}/obooobo',kem=20)
def yaz(hepsi):
    sat = []
    for d in hepsi:
        ust = {k: d[k] for k in ('id','colors','moves','goals','tip')}; s = ' ' + json.dumps(ust, separators=(',',':'), ensure_ascii=False)[:-1]
        s += ',\n  "map":' + json.dumps(d['map'], separators=(',',':'))
        for k in ('over','board','heads','powers'):
            if k in d: s += f',\n  "{k}":' + json.dumps(d[k], separators=(',',':'))
        sat.append(s + '}')
    open(DOSYA, 'w').write('[\n' + ',\n'.join(sat) + '\n]\n')
HAMLE = {1:15,2:17,3:17,4:19,5:19,6:16,7:21,8:19,9:20,10:24} # bolgedeki siraya gore istenen hamle
def olc(idl, oyun):
    N = int(os.environ.get('SUREC', 3)); gr = [idl[k::N] for k in range(N)]
    ps = [subprocess.Popen([GODOT,'--headless','--path',KOK,'-s','tests/bot.gd','--','olc',str(oyun),','.join(map(str,g))], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True) for g in gr if g]
    r = {}
    for p in ps:
        for l in p.communicate()[0].splitlines():
            m = re.match(r'OLC (\d+) (.*)', l)
            if m: r[int(m[1])] = sorted(int(x) for x in m[2].split(','))
            elif 'ERROR' in l and 'resources' not in l: print(l)
    return r
def sec(t, i): return t[min(len(t)-1, max(0, round(len(t)*hedef(i)/100)-1))]
if __name__ == '__main__':
    secim = []
    for q in sys.argv[1].split(','): a, z = map(int, (q+'-'+q).split('-')[:2]); secim += range(a, z+1)
    oyun = int(sys.argv[2]) if len(sys.argv) > 2 else 200
    eski = {d['id']: d for d in json.load(open(DOSYA))}; assert min(eski) == 1 and max(eski)+1 >= min(secim), 'bolumler sirayla eklenir'
    for i in secim: eski[i] = json.loads(json.dumps(B[i]))
    hep = lambda: yaz([eski[i] for i in sorted(eski)])
    kalan = [i for i in secim if any(k in KINDS for k in B[i]['goals'])]
    for tur in range(5): # boncuk sayisini istenen hamleye yaklastir
        if not kalan: break
        hep(); r = olc(kalan, 60); yeni = []
        for i in kalan:
            mv = sec(r[i], i); ist = HAMLE[(i-1)%10+1]
            if abs(mv-ist) <= 1: continue
            g = eski[i]['goals']
            for k in g:
                if k in KINDS: g[k] = max(10, min(60, round(g[k]*(1+.85*(ist/mv-1)))))
            yeni.append(i)
        kalan = yeni
    hep(); r = olc(secim, oyun)
    for i in secim:
        t = r[i]; mv = sec(t, i); eski[i]['moves'] = mv
        print(f"{i:3d} hedef %{hedef(i)} olculen %{100*sum(x <= mv for x in t)/len(t):.0f} hamle {mv:2d} ortanca {t[len(t)//2]} bitmeyen {sum(x>=99 for x in t)} {eski[i]['goals']}" + ('' if 13 <= mv <= 32 else '  <-- hamle araligi disinda'))
    hep()
