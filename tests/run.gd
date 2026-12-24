extends SceneTree
## Kural testleri: godot --headless -s tests/run.gd
var fails := 0
var n := 0


func ok(cond: bool, name: String) -> void:
	n += 1
	if not cond:
		fails += 1
		print("HATA: ", name)


func blank(rows: Array, colors := 5) -> Board:
	var b := Board.new()
	b.setup({"colors": colors, "moves": 20, "goals": {"nazar": 99}, "map": ["ooooooo", "ooooooo", "ooooooo", "ooooooo", "ooooooo", "ooooooo", "ooooooo", "ooooooo"]}, 7)
	for i in Board.N:
		b.power[i] = 0
		b.kind[i] = int(rows[i / 7][i % 7])
	return b

# eslesmesiz zemin
const BASE := ["2323232", "3434343", "4242424", "2323232", "3434343", "4242424", "2323232", "3434343"]


func with(cells: Dictionary) -> Board:
	var rows := BASE.duplicate()
	for i in cells:
		var s: String = rows[i / 7]
		s[i % 7] = str(cells[i])
		rows[i / 7] = s
	return blank(rows)


func full(b: Board) -> bool:
	var seen := {}
	for i in Board.N:
		if b.mask[i] == 0: continue
		if b.block[i] != Board.FREE:
			if b.ids[i] != 0 or b.kind[i] >= 0: return false
			continue
		if b.kind[i] < 0 or b.ids[i] <= 0 or seen.has(b.ids[i]): return false
		seen[b.ids[i]] = true
	return true


func made(steps: Array) -> Array:
	for s in steps:
		if s.t == "clear": return s.made
	return []


func _init() -> void:
	var b := with({})
	ok(b.groups().is_empty(), "zemin eslesmesiz")
	ok(b.swap(0, 1).back().ok == false and b.moves == 20, "gecersiz hamle geri doner, hamle dusmez")
	ok(b.swap(0, 2).is_empty(), "komsu olmayan yer degismez")
	# uclu
	b = with({21: 0, 22: 0, 16: 0})
	var st := b.swap(16, 23)
	ok(st[0].ok and b.moves == 19 and b.goals.nazar <= 96, "uclu patlar, hedef sayilir")
	ok(full(b), "tahta dolu kalir")
	# dortlu yatay -> dikey cubuk
	b = with({21: 0, 22: 0, 16: 0, 24: 0})
	b = with({21: 0, 22: 0, 16: 0, 24: 0})
	var m := made(b.swap(16, 23))
	ok(m.size() == 1 and m[0].p == Board.COL and m[0].i == 23, "yatay dortlu dikey cubuk yapar")
	b = with({3: 0, 10: 0, 16: 0, 24: 0})
	m = made(b.swap(16, 17))
	ok(m.size() == 1 and m[0].p == Board.ROW, "dikey dortlu yatay cubuk yapar")
	# kare
	b = with({21: 0, 28: 0, 29: 0, 15: 0})
	m = made(b.swap(15, 22))
	ok(m.size() == 1 and m[0].p == Board.BIRD, "kare kirlangic yapar")
	# L
	b = with({21: 0, 22: 0, 16: 0, 30: 0, 37: 0})
	m = made(b.swap(16, 23))
	ok(m.size() == 1 and m[0].p == Board.KOR and m[0].i == 23, "L kor yapar")
	# besli
	b = with({21: 0, 22: 0, 16: 0, 24: 0, 25: 0})
	m = made(b.swap(16, 23))
	ok(m.size() == 1 and m[0].p == Board.PRISM, "besli prizma yapar")
	# guc taslari
	b = with({}); b.power[24] = Board.ROW
	st = b.tap(24)
	ok(st[0].t == "clear" and st[0].cells.size() == 7 and full(b), "yatay cubuk bir satir siler")
	b = with({}); b.power[24] = Board.COL
	ok(b.tap(24)[0].cells.size() == 8, "dikey cubuk bir sutun siler")
	b = with({}); b.power[24] = Board.KOR
	ok(b.tap(24)[0].cells.size() == 21, "kor 21 hucre siler")
	b = with({}); b.power[24] = Board.BIRD
	ok(b.tap(24)[0].cells.size() == 6, "kirlangic arti ve bir hedef siler")
	b = with({}); b.power[24] = Board.PRISM
	st = b.swap(24, 25)
	ok(st[1].fx[0].targets.size() == st[1].cells.size() - 1, "prizma bir rengi siler")
	b = with({}); b.power[24] = Board.ROW; b.power[22] = Board.COL
	ok(b.tap(24)[0].cells.size() == 14, "zincir: satir sutunu da patlatir")
	for p in [[1, 1], [1, 2], [1, 3], [2, 5], [3, 3], [3, 5], [4, 4], [4, 1], [4, 3], [4, 5], [5, 5]]:
		b = with({}); b.power[24] = p[0]; b.power[25] = p[1]
		st = b.swap(24, 25)
		var c := 0
		for s in st:
			if s.t == "clear":
				c = s.cells.size()
				break
		ok(c >= 7 and full(b) and b.moves == 19, "birlesim %s (%d hucre)" % [p, c])
		if p == [4, 4]: ok(c == 56, "iki prizma butun tahtayi siler")
	# kul: iki kat
	b = with({21: 0, 22: 0, 16: 0}); b.ash[21] = 2; b.ash[22] = 1; b.goals["kul"] = 3
	b.swap(16, 23)
	ok(b.ash[21] <= 1 and b.ash[22] == 0 and b.goals.kul <= 1, "kul bir kat kalkar")
	# cekic
	b = with({}); st = b.hammer(24)
	ok(b.moves == 20 and st[0].cells.size() == 1 and full(b), "cekic hamle harcamaz")
	# karistir
	b = with({}); b.shuffle()
	ok(b.groups().is_empty() and not b.legal_moves().is_empty() and full(b), "karistirinca hamle vardir")
	# kaybetme, +5 hamle
	b = with({21: 0, 22: 0, 16: 0}); b.moves = 1; st = b.swap(16, 23)
	ok(b.over == "lose" and st.back().r == "lose", "hamle bitince kaybeder")
	b.add_moves(5); ok(b.over == "" and b.moves == 5, "+5 hamle devam ettirir")
	# kazanma
	b = with({21: 0, 22: 0, 16: 0}); b.goals = {"nazar": 1}; st = b.swap(16, 23)
	ok(b.over == "win" and st.back().r == "win", "hedef bitince kazanir")
	obstacles()
	# butun bolumler: butunluk + kopyayla adim tutarliligi
	# "-- 0/3" verilirse bolumlerin ucte biri: parcalar ayni anda calisabilir
	var part := (OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "0/1").split("/")
	for id in range(1, Levels.count() + 1):
		if id % int(part[1]) != int(part[0]): continue
		for g in 25:
			b = Board.new(); b.setup(Levels.get_level(id), g + 1)
			ok(full(b) and b.groups().is_empty() and not b.legal_moves().is_empty(), "bolum %d baslangic" % id)
			var view := {}
			for i in Board.N:
				if b.ids[i] > 0: view[b.ids[i]] = i
			while b.over == "":
				var mv := b.find_move()
				var pw := -1
				for i in Board.N:
					if b.power[i] != 0 and b.movable(i): pw = i
				ok(pw >= 0 or not mv.is_empty(), "bolum %d hamle kalmadi" % id)
				if pw < 0 and mv.is_empty(): break
				st = b.tap(pw) if pw >= 0 and (b.rng.randf() < 0.5 or mv.is_empty()) else b.swap(mv[0], mv[1])
				for s in st: replay(view, s)
				var same := view.size() == b.piece_count()
				for k in view:
					if b.ids[view[k]] != k: same = false
				ok(same and full(b), "bolum %d adimlar tahtayla ayni" % id)
				if not same: break
	var ids := []
	for lv in Levels.all():
		ids.append(int(lv.id))
		ok(lv.map.size() == 8 and lv.map.all(func(x): return x.length() == 7), "harita olcusu %d" % lv.id)
	ok(ids == range(1, 101), "yuz bolum, numaralar sirali")
	content()
	print("%d kontrol, %d hata" % [n, fails])
	quit(1 if fails > 0 else 0)


func replay(view: Dictionary, s: Dictionary) -> void:
	match s.t:
		"swap":
			if s.ok:
				var ka = view.find_key(s.a)
				var kb = view.find_key(s.b)
				view[ka] = s.b
				view[kb] = s.a
		"clear":
			for c in s.cells: view.erase(c.id)
			for c in s.items: view.erase(c.id)
			for c in s.block:
				if c.has("id"): view[c.id] = c.i
		"spread": view.erase(s.id)
		"jump":
			for q in s.moves:
				view[q.id] = q.to
				view[q.id2] = q.from
		"fall":
			for q in s.moved: view[q.id] = q.to
			for q in s.spawned: view[q.id] = q.to
		"shuffle":
			view.clear()
			for q in s.state: view[q.id] = q.i


## Zemin + tek engel. put: {hucre: harf}
func odd(put: Dictionary, cells := {}, extra := {}) -> Board:
	var map := []
	for r in 8: map.append("ooooooo")
	for i in put:
		var t: String = map[i / 7]
		t[i % 7] = put[i]
		map[i / 7] = t
	var lv := {"colors": 5, "moves": 20, "goals": {"nazar": 99}, "map": map}
	lv.merge(extra, true)
	var b := Board.new()
	b.setup(lv, 7)
	var src := with(cells)
	for i in Board.N:
		if b.is_bead(i):
			b.kind[i] = src.kind[i]
			b.power[i] = 0
	return b

# 16<->23 kaydirinca 21,22,23 uclusu (sira 3)
const TRIO := {21: 0, 22: 0, 16: 0}


func obstacles() -> void:
	# mermer
	var b := odd({28: "m", 14: "M", 40: "m"}, TRIO)
	ok(b.goals.mermer == 4 and full(b), "mermer sayilir, yuvasi bos")
	ok(b.swap(27, 28).is_empty() and b.moves == 20, "mermer kaydirilmaz")
	var st := b.swap(16, 23)
	ok(b.block[28] == Board.FREE and b.hp[14] == 1 and b.block[40] == Board.MARBLE and full(b), "mermer yaninda eslesince kirilir")
	b = odd({24: "M"}); b.power[21] = Board.ROW; b.tap(21)
	ok(b.hp[24] == 1, "cubuk mermeri bir kat kirar")
	b = odd({24: "m"}); b.hammer(24)
	ok(b.block[24] == Board.FREE and b.moves == 20 and full(b), "cekic mermeri kirar")
	b = odd({14: "m", 15: "m", 16: "m", 17: "m", 18: "m", 19: "m", 20: "m"})
	ok(full(b), "mermer duvarinin alti da dolar")
	# kirec
	b = odd({55: "l"}, TRIO); st = b.swap(16, 23)
	ok(b.goals.kirec == 2 and st.any(func(x): return x.t == "spread") and full(b), "kirec temizlenmezse yayilir")
	b = odd({28: "l", 55: "l"}, TRIO); st = b.swap(16, 23)
	ok(b.goals.kirec == 1 and not st.any(func(x): return x.t == "spread"), "kirec temizlenince o hamle yayilmaz")
	# balon
	b = odd({37: "b"}, TRIO); st = b.swap(16, 23)
	var first: Dictionary = st.filter(func(x): return x.t == "fall")[0]
	var opened: int = st.filter(func(x): return x.t == "clear")[0].cells.filter(func(c): return c.i % 7 == 2 and c.i < 37).size()
	ok(opened == 2 and first.moved.any(func(q): return q.from == 37 and q.to == 37 - 7 * opened) and full(b), "balon ustunde acilan yer kadar yukselir")
	b = odd({9: "b"}); b.power[2] = Board.ROW; st = b.tap(2)
	ok(b.goals.balon == 0 and st.any(func(x): return x.t == "clear" and x.items.size() == 1) and full(b), "tepeye varan balon ucar")
	b = odd({37: "b"}); b.power[35] = Board.ROW; st = b.tap(35)
	ok(st[0].items.is_empty() and st[0].cells.size() == 6 and not st[1].moved.any(func(q): return q.from == 37) and full(b), "balon patlamaz")
	b = odd({37: "b"}); b.hammer(37)
	ok(b.goals.balon == 0 and full(b), "cekic balonu ucurur")
	b = odd({30: "b", 44: "b"}); b.power[2] = Board.COL; b.tap(2)
	ok(b.goals.balon <= 1 and full(b), "ust uste balonlar yukselir")
	# tas bas
	b = odd({21: "a", 22: "a", 28: "a", 29: "a"}, TRIO, {"heads": [[3, 0]]})
	ok(b.goals.bas == 1 and not b.goals.has("kul"), "tas bas topragin altinda")
	b.swap(16, 23)
	ok(b.ash[21] == 0 and b.goals.bas == 1, "topragin yarisi kazildi")
	b.power[28] = Board.ROW; b.kind[28] = 0; st = b.tap(28)
	ok(b.goals.bas == 0 and st.any(func(x): return x.t == "clear" and x.heads.size() == 1), "topragin tamami kalkinca bas cikar")
	# telkari
	b = odd({21: "t", 22: "T"}, TRIO)
	ok(b.swap(21, 14).is_empty(), "kafesteki boncuk kaymaz")
	b.swap(16, 23)
	ok(b.lock[21] == 0 and b.lock[22] <= 1 and full(b), "eslesince kafes acilir, boncuk kalir")
	b = odd({35: "t"}); b.power[0] = Board.COL; var was := b.ids[35]; b.tap(0)
	ok(b.lock[35] == 0 and full(b), "cubuk kafesi acar")
	b = odd({35: "t"}); was = b.ids[35]; b.power[42] = Board.ROW; b.tap(42)
	ok(b.ids[35] == was and full(b), "kafesteki boncuk dusmez")
	# kedi
	b = odd({28: "c"}, TRIO); b.swap(16, 23)
	ok(b.goals.kedi == 0 and full(b), "kedi yaninda eslesince gelir")
	b = odd({55: "c"}, TRIO); st = b.swap(16, 23)
	ok(b.goals.kedi == 1 and b.kind[55] != Board.CAT and st.any(func(x): return x.t == "jump") and full(b) and b.groups().is_empty(), "kedi her hamlede ziplar")
	# sis
	b = odd({28: "s", 55: "s"}, TRIO)
	ok(b.swap(28, 35).is_empty(), "sisteki boncuk oynatilmaz")
	b.swap(16, 23)
	ok(b.fog[28] == 0 and b.fog[55] == 1 and b.goals.sis == 1 and full(b), "sis yaninda eslesince dagilir")
	# sandik
	b = odd({28: "y", 55: "x"}, TRIO)
	ok(b.goals.sandik == 1 and not b.goals.has("anahtar"), "sandik hedef, anahtar degil")
	st = b.swap(16, 23)
	ok(b.goals.sandik == 0 and full(b), "anahtar sandigi acar")
	b = odd({55: "x"}); b.power[49] = Board.ROW; b.tap(49)
	ok(b.goals.sandik == 1 and b.block[55] == Board.CHEST, "sandik anahtarsiz acilmaz")
	# Kem Goz
	b = odd({28: "K"}, TRIO, {"goals": {"kem": 2}}); b.swap(16, 23)
	ok(b.goals.kem == 1 and b.block[36] == Board.KEM and full(b), "Kem Goz bir eslesmede bir can kaybeder")
	b.power[34] = Board.ROW; b.kind[34] = 1; b.tap(34)
	ok(b.goals.kem == 0 and b.over == "win", "cani bitince yenilir")
	b = odd({40: "K"}, TRIO, {"goals": {"kem": 9}}); b.turn = 2; st = b.swap(16, 23)
	ok(st.any(func(x): return x.t == "fade" and x.cells.size() == 4) and b.faded.count(1) == 4, "Kem Goz ucuncu hamlede dort renk soldurur")
	b = odd({}, TRIO); b.faded[28] = 1; b.faded[55] = 1
	ok(b._plain(4, 0) == -9, "soluk boncuk eslesmez")
	b.swap(16, 23)
	ok(b.faded[28] == 0 and b.faded.count(1) == 1, "yaninda eslesince renklenir")
	# hepsi bir arada, uzun rastgele oyun
	for g in 60:
		b = Board.new()
		b.setup({"colors": 5, "moves": 40, "goals": {"nar": 200, "kem": 60}, "map": ["ooooooo", "omobomo", "ocosoto", "lomooKk", "oyoTokk", "xobocoo", "aAaosol", "ooaoxoy"]}, g + 1)
		var view := {}
		for i in Board.N:
			if b.ids[i] > 0: view[b.ids[i]] = i
		while b.over == "":
			var mv := b.find_move()
			var pw := -1
			for i in Board.N:
				if b.power[i] != 0 and b.movable(i): pw = i
			if mv.is_empty() and pw < 0:
				ok(false, "karisik oyunda hamle kalmadi")
				break
			for x in (b.tap(pw) if pw >= 0 and (b.rng.randf() < 0.5 or mv.is_empty()) else b.swap(mv[0], mv[1])): replay(view, x)
			var same := view.size() == b.piece_count()
			for k in view:
				if b.ids[view[k]] != k: same = false
			ok(same and full(b), "karisik oyun adimlari tahtayla ayni")
			if not same: break


## Her bolumun ve diyarin metni iki dilde, resmi yerinde; hedefler karta sigar
func content() -> void:
	var keys := []
	for lv in Levels.all(): keys.append(lv.tip)
	for r in range(1, 11):
		for k in ["name", "done", "text", "kem", "win"] + ([] if r == 1 else ["intro"]): keys.append("r%d_%s" % [r, k])
		for f in ["places/", "places/bg_"]: ok(ResourceLoader.exists("res://assets/%s%s.webp" % [f, Journey.place(r)]), "resim %s%s" % [f, Journey.place(r)])
	for k in keys: ok(Journey.T.has(k) and Journey.T[k].size() == 2 and Journey.T[k][0] != "" and Journey.T[k][1] != "" and Journey.T[k][0] != Journey.T[k][1] or k.ends_with("_name"), "metin " + k)
	for lv in Levels.all():
		var b := Board.new()
		b.setup(lv, 1)
		ok(b.goals.size() >= 1 and b.goals.size() <= 3, "bolum %d hedef sayisi %d" % [lv.id, b.goals.size()])
		for k in b.goals:
			ok(ResourceLoader.exists("res://assets/%s.webp" % Journey.goal_art(k)), "hedef resmi " + k)
			ok(b.goals[k] > 0, "bolum %d hedef %s sifir" % [lv.id, k])
		var keys_ := b.kind.count(Board.KEY)
		ok(keys_ == b.block.count(Board.CHEST), "bolum %d anahtar %d sandik %d" % [lv.id, keys_, b.block.count(Board.CHEST)])
		for h in b.heads: ok(h.cells.all(func(i): return b.ash[i] > 0), "bolum %d basin ustu toprakla ortulu" % lv.id)
