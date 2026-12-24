extends SceneTree
## Otomatik oyuncu: godot --headless -s tests/bot.gd -- <oyun> <bolum,bolum..> [hamle]
## %15 dikkatsiz oynar (en iyi yerine rastgele hamle), boylece gercek oyuncuya yaklasir.

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var games := int(a[0]) if a.size() > 0 else 100
	var list: Array = Array(a[1].split(",")).map(func(x): return int(x)) if a.size() > 1 else range(1, Levels.count() + 1)
	for id in list:
		var lv := Levels.get_level(id).duplicate(true)
		if a.size() > 2: lv.moves = int(a[2])
		var win := 0
		var left := 0
		var close := 0
		for g in games:
			var b := Board.new()
			b.setup(lv, g + 1)
			var guard := 0
			while b.over == "" and guard < 80:
				guard += 1
				play(b)
			if b.over == "win":
				win += 1
				left += b.moves
			else:
				if b.progress() > 0.85: close += 1
		print("bolum %2d  hamle %2d  kazanma %%%3d  kalan %.1f  kil payi kayip %%%d" % [id, lv.moves, roundi(100.0 * win / games), float(left) / maxi(1, win), roundi(100.0 * close / games)])
	quit()


func play(b: Board) -> void:
	var careless := b.rng.randf() < 0.15
	var moves := b.legal_moves()
	var powers := []
	for i in Board.N:
		if b.power[i] != Board.NONE: powers.append(i)
	# iki guc tasi yan yanaysa birlestir
	if not careless:
		for i in powers:
			for d in [1, Board.W]:
				var j: int = i + d
				if j < Board.N and b.adjacent(i, j) and b.mask[j] and b.power[j] != Board.NONE:
					b.swap(i, j)
					return
	var best := -1.0
	var act := func() -> void: pass
	if careless and not moves.is_empty():
		var m: Array = moves[b.rng.randi() % moves.size()]
		b.swap(m[0], m[1])
		return
	for m in moves:
		var s := b.score_cells(m[2], m[0], m[1])
		if s > best:
			best = s
			act = func() -> void: b.swap(m[0], m[1])
	for i in powers:
		var cells := []
		match b.power[i]:
			Board.ROW: cells = b._row(i / Board.W)
			Board.COL: cells = b._col(i % Board.W)
			Board.KOR: cells = b._disk(i, 2, 3)
			Board.BIRD: cells = b._disk(i, 1, 1)
			Board.PRISM: cells = b._of_kind(b._top_kind())
		var s := 0.0
		for q in cells:
			if b.ash[q] > 0: s += 1.6
			if b.power[q] == Board.NONE and b.kind[q] >= 0 and b.goals.get(Board.KINDS[b.kind[q]], 0) > 0: s += 1.0
		if b.power[i] == Board.BIRD: s += 1.6
		if s > best + 1.0:
			best = s
			act = func() -> void: b.tap(i)
	act.call()
