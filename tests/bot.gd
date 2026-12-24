extends SceneTree
## Otomatik oyuncu: godot --headless -s tests/bot.gd -- <oyun> <bolum,bolum..> [hamle]
## %15 dikkatsiz oynar (en iyi yerine rastgele hamle), boylece gercek oyuncuya yaklasir.

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0 and a[0] == "olc":
		_measure(int(a[1]), a[2])
		return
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


## Hamle siniri yokken kacinci hamlede kazaniyor: hamle sayisi bu dagilimdan secilir (tools/levels/yap.py)
func _measure(games: int, list: String) -> void:
	for x in list.split(","):
		var out := []
		for g in games:
			var b := Board.new()
			b.party = false
			b.setup(Levels.get_level(int(x)), g + 1)
			b.moves = 60
			var n := 0
			while b.over == "" and n < 60:
				play(b)
				n += 1
			out.append(str(n if b.over == "win" else 99))
		print("OLC ", x, " ", ",".join(out))
	quit()


func play(b: Board) -> void:
	var careless := b.rng.randf() < 0.15
	var moves := b.legal_moves()
	var powers := []
	for i in Board.N:
		if b.power[i] != Board.NONE and b.movable(i): powers.append(i)
	# iki guc tasi yan yanaysa birlestir
	if not careless:
		for i in powers:
			for d in [1, Board.W]:
				var j: int = i + d
				if j < Board.N and b.adjacent(i, j) and b.movable(j) and b.power[j] != Board.NONE:
					b.swap(i, j)
					return
	var best := -1.0
	var act := func() -> void: pass
	if moves.is_empty() and powers.is_empty():
		b.moves -= 1 # olmamali: _resolve karistirir
		return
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
		var s := b.score_power(i)
		if s > best + 1.0:
			best = s
			act = func() -> void: b.tap(i)
	act.call()
