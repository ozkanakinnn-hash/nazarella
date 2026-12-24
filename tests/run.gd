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
	# butun bolumler: butunluk + kopyayla adim tutarliligi
	for id in range(1, Levels.count() + 1):
		for g in 25:
			b = Board.new(); b.setup(Levels.get_level(id), g + 1)
			ok(full(b) and b.groups().is_empty() and not b.legal_moves().is_empty(), "bolum %d baslangic" % id)
			var view := {}
			for i in Board.N:
				if b.mask[i]: view[b.ids[i]] = i
			while b.over == "":
				var mv := b.find_move()
				var pw := -1
				for i in Board.N:
					if b.power[i] != 0: pw = i
				st = b.tap(pw) if pw >= 0 and (b.rng.randf() < 0.5 or mv.is_empty()) else b.swap(mv[0], mv[1])
				for s in st: replay(view, s)
				var same := view.size() == b.mask.count(1)
				for k in view:
					if b.ids[view[k]] != k: same = false
				ok(same and full(b), "bolum %d adimlar tahtayla ayni" % id)
				if not same: break
	var ids := []
	for lv in Levels.all():
		ids.append(int(lv.id))
		ok(lv.map.size() == 8 and lv.map.all(func(x): return x.length() == 7), "harita olcusu %d" % lv.id)
	ok(ids == range(1, ids.size() + 1), "bolum numaralari sirali")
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
		"fall":
			for q in s.moved: view[q.id] = q.to
			for q in s.spawned: view[q.id] = q.to
		"shuffle":
			view.clear()
			for q in s.state: view[q.id] = q.i
