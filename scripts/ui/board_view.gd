class_name BoardView
extends Control
## Board'un adimlarini ekranda oynatir ve parmak hareketlerini alir.

signal goal_hit(kind: String, from: Vector2, delay: float)
signal goals_changed(goals: Dictionary, progress: float)
signal react(what: String)
signal moves_changed(n: int)
signal settled
signal finished(result: String)

const G := 100.0
const TEX := {Board.ROW: "cubuk", Board.COL: "cubuk", Board.KOR: "kor", Board.PRISM: "prizma", Board.BIRD: "kirlangic"}
var board: Board
var busy := false
var _falling := 0
var mode := ""
var pieces := {}
var ash_nodes := {}
var head_nodes := {}
var block_nodes := {}
var lock_nodes := {}
var fog_nodes := {}
var kem_badge: Label
var head_layer := Control.new()
var over_layer := Control.new()   # taslarin ustunde duran engeller
var ash_layer := Control.new()
var piece_layer := Node2D.new()
var fx_layer := Node2D.new()
var shards := Shards.new()
var ring := Sprite2D.new()
var hand := Sprite2D.new()
var selected := -1
var _press := -1
var _press_at := Vector2.ZERO
var _idle := 0.0
var _hint: Tween
var _hint_after := 6.0
var tutorial := false


func setup(b: Board) -> void:
	board = b
	size = Vector2(Board.W * G, Board.H * G)
	for l in [head_layer, ash_layer, piece_layer, ring, over_layer, fx_layer, shards, hand]: add_child(l)
	for l in [head_layer, ash_layer, over_layer]: l.mouse_filter = MOUSE_FILTER_IGNORE
	over_layer.z_index = 2
	for l in [fx_layer, shards, hand]: l.z_index = 3
	ring.texture = load("res://assets/fx/ring.webp")
	ring.scale = Vector2.ONE * 0.44
	ring.modulate = Color(Ui.COBALT, 0.9)
	ring.hide()
	hand.texture = load("res://assets/icons/hand.svg")
	hand.scale = Vector2.ONE * 0.8
	hand.hide()
	for i in Board.N:
		if board.mask[i] == 0: continue
		if board.ash[i] > 0: _add_ash(i)
		if board.ids[i] > 0: _spawn(board.ids[i], board.kind[i], board.power[i], pos(i))
		if board.block[i] == Board.KEM and board.root[i] == i: _add_kem(i)
		elif board.block[i] != Board.FREE and board.block[i] != Board.KEM: _add_block(i)
		if board.lock[i] > 0: lock_nodes[i] = _over("obstacles/kafes", i, 104)
		if board.lock[i] > 1: lock_nodes[i].modulate = Color(0.55, 0.6, 0.78)
		if board.fog[i] > 0: fog_nodes[i] = _over("obstacles/sis", i, 128)
	for n in board.heads.size():
		var h := Ui.image("obstacles/bas", 150)
		head_layer.add_child(h)
		h.position = pos(board.heads[n].cells[0]) + Vector2(G, G) / 2 - h.size / 2
		head_nodes[n] = h
	queue_redraw()


func _over(art: String, i: int, w: float) -> TextureRect:
	var t := Ui.image(art, w)
	t.position = pos(i) - t.size / 2
	over_layer.add_child(t)
	return t


func _add_block(i: int) -> void:
	var art := "sandik"
	match board.block[i]:
		Board.MARBLE: art = "mermer" if board.hp[i] < 2 else "mermer_saglam"
		Board.LIME: art = "kirec"
	block_nodes[i] = _over("obstacles/" + art, i, 104 if art != "sandik" else 98)


func _add_kem(i: int) -> void:
	var t := Ui.image("characters/kem", 236)
	t.position = pos(i) + Vector2(G, G) / 2 - t.size / 2
	over_layer.add_child(t)
	block_nodes[i] = t
	var sway := t.create_tween().set_loops()
	sway.tween_property(t, "rotation", 0.05, 0.8).set_trans(Tween.TRANS_SINE)
	sway.tween_property(t, "rotation", -0.05, 0.8).set_trans(Tween.TRANS_SINE)
	kem_badge = Ui.label(str(board.kem_in()), 40, Color.WHITE, true)
	kem_badge.add_theme_stylebox_override("normal", Ui.box(Ui.RED, 32))
	Ui.put(over_layer, kem_badge, pos(i).x + G + 6, pos(i).y - 50, 62, 62)


## Engele dokununca sallanir, kedi ne yapilacagini soyler
func _stuck(i: int) -> void:
	var n: Control = null
	var what := ""
	if board.fog[i] > 0:
		n = fog_nodes.get(i)
		what = "sis"
	elif board.block[i] != Board.FREE:
		n = block_nodes.get(board.root[i] if board.block[i] == Board.KEM else i)
		what = ["", "mermer", "kirec", "sandik", "kem"][board.block[i]]
	elif board.lock[i] > 0:
		n = lock_nodes.get(i)
		what = "telkari"
	elif board.kind[i] >= Board.ITEM:
		what = Board.ITEMS[board.kind[i]]
	Sfx.play("no", -10.0)
	if n:
		var t := n.create_tween()
		for a in [0.09, -0.09, 0.05, 0.0]: t.tween_property(n, "rotation", a, 0.05)
	react.emit("how_" + what)


static func pos(i: int) -> Vector2:
	return Vector2((i % Board.W + 0.5) * G, (i / Board.W + 0.5) * G)


func _add_ash(i: int) -> void:
	var t := Ui.image("obstacles/" + (("toprak_sert" if board.ash[i] > 1 else "toprak") if board.soil else "kul"), G)
	t.position = pos(i) - Vector2(G, G) / 2
	if board.ash[i] > 1 and not board.soil: t.modulate = Color(0.5, 0.52, 0.6)
	ash_layer.add_child(t)
	ash_nodes[i] = t


func _spawn(id: int, k: int, p: int, at: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.position = at
	piece_layer.add_child(s)
	pieces[id] = s
	_dress(s, k, p)
	return s


func _dress(s: Sprite2D, k: int, p: int) -> void:
	s.texture = load("res://assets/%s.webp" % art(k, p))
	s.rotation = PI / 2 if p == Board.COL else 0.0
	s.scale = Vector2.ONE * _base(p)
	s.z_index = 1 if p != Board.NONE else 0
	s.set_meta("power", p)


static func art(k: int, p: int) -> String:
	if k >= Board.ITEM: return "obstacles/" + Board.ITEMS[k]
	return "beads/" + (TEX[p] if p != Board.NONE else Board.KINDS[k])


## Kem Goz'un soldurdugu boncuk: gri camdan bakar, bicimi belli olur
func _gray(s: Sprite2D, on: bool, time := 0.3) -> void:
	if on and s.material == null: s.material = Ui.gray_material()
	if s.material == null: return
	Ui.set_fade(s, 1.0 if on else 0.0, time)
	s.create_tween().tween_property(s, "modulate", Color(0.86, 0.88, 0.94) if on else Color.WHITE, time)


func _base(p: int) -> float:
	return 0.54 if p != Board.NONE else 0.5


func _draw() -> void:
	if board == null: return
	var soft := Ui.box(Color(0.086, 0.133, 0.294, 0.0), 40, 26, Color(0.086, 0.133, 0.294, 0.07), 34)
	var cell := Ui.box(Color("e1e8f2"), 24)
	var rects: Array[Rect2] = []
	var edges: Array[StyleBoxFlat] = []
	var papers: Array[StyleBoxFlat] = []
	for i in Board.N:
		if board.mask[i] == 0: continue
		rects.append(Rect2(pos(i) - Vector2(G, G) / 2, Vector2(G, G)))
		# yalniz dis koseler yuvarlak: kenar dalgalanmaz
		var r := i / Board.W
		var c := i % Board.W
		var up := board.inside(r - 1, c)
		var down := board.inside(r + 1, c)
		var left := board.inside(r, c - 1)
		var right := board.inside(r, c + 1)
		for x in [[edges, Ui.SHADE], [papers, Ui.PAPER]]:
			var b := Ui.box(x[1], 0)
			b.corner_radius_top_left = 0 if up or left else 46
			b.corner_radius_top_right = 0 if up or right else 46
			b.corner_radius_bottom_left = 0 if down or left else 46
			b.corner_radius_bottom_right = 0 if down or right else 46
			x[0].append(b)
	for r in rects: draw_style_box(soft, r.grow(8))
	for k in rects.size(): draw_style_box(edges[k], Rect2(rects[k].grow(18).position + Vector2(0, 16), rects[k].grow(18).size))
	for k in rects.size(): draw_style_box(papers[k], rects[k].grow(18))
	for r in rects: draw_style_box(cell, r.grow(-4))


# ------------------------------------------------------------------ parmak

func _cell(p: Vector2) -> int:
	if p.x < 0 or p.y < 0 or p.x >= size.x or p.y >= size.y: return -1
	var i := int(p.y / G) * Board.W + int(p.x / G)
	return i if board.mask[i] else -1


func _gui_input(e: InputEvent) -> void:
	if board == null or board.over != "": return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_wake()
			if busy: return
			_press = _cell(e.position)
			_press_at = e.position
			if _press >= 0 and mode == "" and not board.movable(_press):
				_stuck(_press)
				_press = -1
			if _press >= 0 and mode == "":
				var s: Sprite2D = pieces[board.ids[_press]]
				s.create_tween().tween_property(s, "scale", Vector2.ONE * _base(board.power[_press]) * 1.12, 0.07)
		elif _press >= 0:
			var i := _press
			_press = -1
			if busy: return
			_rest(i)
			_tap(i)
	elif e is InputEventMouseMotion and _press >= 0 and not busy and mode == "":
		var d: Vector2 = e.position - _press_at
		if maxf(absf(d.x), absf(d.y)) < 34.0: return
		var a := _press
		_press = -1
		_rest(a)
		var c := a % Board.W + (int(signf(d.x)) if absf(d.x) >= absf(d.y) else 0)
		var r := a / Board.W + (int(signf(d.y)) if absf(d.y) > absf(d.x) else 0)
		if board.inside(r, c):
			if board.movable(Board.at(r, c)): _swap(a, Board.at(r, c))
			else: _stuck(Board.at(r, c))


func _rest(i: int) -> void:
	var s: Sprite2D = pieces.get(board.ids[i])
	if s: s.create_tween().tween_property(s, "scale", Vector2.ONE * _base(board.power[i]), 0.1)


func _tap(i: int) -> void:
	if mode == "hammer":
		mode = ""
		_select(-1)
		await _hammer_fx(i)
		react.emit("hammered")
		_run(board.hammer(i))
	elif board.power[i] != Board.NONE and selected < 0:
		_run(board.tap(i))
	elif selected >= 0 and board.adjacent(selected, i):
		var a := selected
		_select(-1)
		_swap(a, i)
	elif selected == i:
		_select(-1)
	else:
		_select(i)
		Sfx.play("tap", -8.0)


func _swap(a: int, b: int) -> void:
	_select(-1)
	_run(board.swap(a, b))


func _select(i: int) -> void:
	selected = i
	ring.visible = i >= 0
	if i >= 0: ring.position = pos(i)


func use_shuffle() -> void:
	_run(board.shuffle())


# ------------------------------------------------------------------ ipucu

func _process(dt: float) -> void:
	if board == null or busy or board.over != "" or mode != "": return
	_idle += dt
	if _idle > _hint_after:
		_idle = -INF
		show_hint()


func _wake() -> void:
	_idle = 0.0
	if _hint: _hint.kill()
	_hint = null
	hand.hide()
	for id in pieces: pieces[id].offset = Vector2.ZERO


func show_hint() -> void:
	var m := board.find_move()
	if m.is_empty(): return
	var a: Sprite2D = pieces[board.ids[m[0]]]
	var dir := pos(m[1]) - pos(m[0])
	# parmak, tasi digerlerinin yanina goturen yonu gosterir
	var start: int = m[0]
	var others: int = (m[2] as Array).filter(func(q): return q / Board.W == m[1] / Board.W if dir.y != 0 else q % Board.W == m[1] % Board.W).size()
	if others < 3 and not (m[2] as Array).has(m[1]):
		start = m[1]
		dir = -dir
		a = pieces[board.ids[m[1]]]
	_hint = create_tween().set_loops(0)
	if tutorial:
		hand.show()
		hand.modulate.a = 0.0
		_hint.tween_callback(func() -> void: hand.position = pos(start) + Vector2(26, 52))
		_hint.tween_property(hand, "modulate:a", 1.0, 0.2)
		_hint.tween_property(hand, "position", pos(start) + Vector2(26, 52) + dir, 0.6).set_trans(Tween.TRANS_SINE)
		_hint.parallel().tween_property(a, "offset", (dir * 0.32 / 0.5).rotated(-a.rotation), 0.6).set_trans(Tween.TRANS_SINE)
		_hint.tween_property(hand, "modulate:a", 0.0, 0.25)
		_hint.parallel().tween_property(a, "offset", Vector2.ZERO, 0.25)
		_hint.tween_interval(0.5)
	else:
		react.emit("idle")
		for k in 2:
			_hint.tween_property(a, "offset", (dir * 0.28).rotated(-a.rotation), 0.22).set_trans(Tween.TRANS_SINE)
			_hint.tween_property(a, "offset", Vector2.ZERO, 0.22).set_trans(Tween.TRANS_SINE)
		_hint.tween_interval(1.6)


# ------------------------------------------------------------------ adimlar

func _run(steps: Array) -> void:
	if steps.is_empty(): return
	busy = true
	_wake()
	if steps[0].t != "swap": moves_changed.emit(board.moves)
	for s in steps:
		match s.t:
			"swap": await _do_swap(s)
			"combo": await _do_combo(s)
			"convert": await _do_convert(s.made, 0.03)
			"clear": await _do_clear(s)
			"fall": await _do_fall(s)
			"shuffle": await _do_shuffle(s)
			"fiesta": await _do_fiesta(s)
			"spread": await _do_spread(s)
			"jump": await _do_jump(s)
			"fade": await _do_fade(s)
	if is_instance_valid(kem_badge): kem_badge.text = str(board.kem_in())
	busy = false
	settled.emit()
	if board.over != "": finished.emit(board.over)


func _wait(t: float) -> void:
	await get_tree().create_timer(t, false).timeout


func _do_swap(s: Dictionary) -> void:
	var pa := pos(s.a)
	var pb := pos(s.b)
	var a := _near(pa)
	var b := _near(pb)
	Sfx.play("swap", -6.0)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(a, "position", pb, 0.15)
	t.tween_property(b, "position", pa, 0.15)
	await t.finished
	if s.ok:
		moves_changed.emit(board.moves)
	else:
		Sfx.play("no", -8.0)
		Sfx.buzz(20)
		react.emit("no")
		t = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(a, "position", pa, 0.2)
		t.tween_property(b, "position", pb, 0.2)
		await t.finished


## Ekranda o noktada duran tas (tahta coktan ilerlemis olabilir)
func _near(p: Vector2) -> Sprite2D:
	var best: Sprite2D = null
	var d := INF
	for id in pieces:
		var q: float = pieces[id].position.distance_squared_to(p)
		if q < d:
			d = q
			best = pieces[id]
	return best


func _do_combo(s: Dictionary) -> void:
	var a := _near(pos(s.a))
	var b := _near(pos(s.b))
	a.z_index = 5
	b.z_index = 5
	Sfx.play("make")
	react.emit("power")
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(a, "position", pos(s.b), 0.18)
	t.tween_property(b, "scale", b.scale * 1.35, 0.18)
	await t.finished
	_flash(pos(s.b), 3.2, Color.WHITE)


func _do_convert(made: Array, gap: float) -> void:
	Sfx.play("prism")
	for m in made:
		var s := _near(pos(m.i))
		_dress(s, 0, m.p)
		var k := s.scale
		s.scale = k * 0.3
		s.create_tween().tween_property(s, "scale", k, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_flash(pos(m.i), 1.3, Color("fff0b0"))
		await _wait(gap)
	await _wait(0.2)


func _do_fiesta(s: Dictionary) -> void:
	react.emit("fiesta")
	var left: int = s.left
	for m in s.made:
		left -= 1
		moves_changed.emit(maxi(left, 0))
		var p := _near(pos(m.i))
		_dress(p, 0, m.p)
		p.scale *= 0.3
		p.create_tween().tween_property(p, "scale", Vector2.ONE * _base(m.p), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_flash(pos(m.i), 1.3, Color("fff0b0"))
		Sfx.play("coin", -8.0, 1.0 + 0.04 * (s.left - left))
		await _wait(0.07)
	moves_changed.emit(0)
	await _wait(0.22)


func _do_clear(s: Dictionary) -> void:
	var delay := {}
	var chain: int = s.get("chain", 0)
	for f in s.fx: _fx(f, delay)
	var longest := 0.0
	if chain > 0:
		Sfx.play("pop%d" % clampi(chain - 1, 0, 7), -3.0)
		Sfx.buzz(10)
		if chain == 3: react.emit("chain")
	elif not s.fx.is_empty():
		react.emit("power")
		Sfx.buzz(30)
	for c in s.cells:
		var node: Sprite2D = pieces.get(c.id)
		if node == null: continue
		pieces.erase(c.id)
		var d: float = delay.get(c.i, 0.0)
		longest = maxf(longest, d)
		var col: Color = Shards.COLORS[c.k] if c.p == Board.NONE else Color("ffd05e")
		if c.goal: goal_hit.emit(Board.KINDS[c.k], node.global_position, d)
		var t := node.create_tween()
		if d > 0.0: t.tween_interval(d)
		t.tween_callback(func() -> void: shards.burst(node.position, col, 5))
		t.tween_property(node, "scale", node.scale * 1.18, 0.06)
		t.tween_property(node, "scale", Vector2.ZERO, 0.1)
		t.tween_callback(node.queue_free)
	for a in s.ash:
		var n: TextureRect = ash_nodes.get(a.i)
		if n == null: continue
		var d: float = delay.get(a.i, 0.0)
		longest = maxf(longest, d)
		var t := n.create_tween()
		if d > 0.0: t.tween_interval(d)
		t.tween_callback(func() -> void:
			shards.burst(pos(a.i), Color("8b93a5"), 5, 0.7)
			Sfx.play("ash", -7.0))
		if a.left > 0:
			if board.soil: t.tween_callback(func() -> void: n.texture = load("res://assets/obstacles/toprak.webp"))
			t.tween_property(n, "modulate", Color.WHITE, 0.2)
		else:
			ash_nodes.erase(a.i)
			t.tween_property(n, "modulate:a", 0.0, 0.18)
			t.parallel().tween_property(n, "scale", Vector2.ONE * 1.3, 0.18)
			t.tween_callback(n.queue_free)
	for b in s.block: longest = maxf(longest, _hit_block(b, delay.get(b.i, 0.0)))
	for b in s.lock:
		longest = maxf(longest, delay.get(b.i, 0.0))
		_break(lock_nodes, b.i, delay.get(b.i, 0.0), Color("dfe6f2"), "lock", b.left > 0)
	for i in s.fog:
		longest = maxf(longest, delay.get(i, 0.0))
		_break(fog_nodes, i, delay.get(i, 0.0), Color.WHITE, "puff")
	for b in s.color:
		if pieces.has(b.id): _gray(pieces[b.id], false)
	for b in s.items: longest = maxf(longest, _take(b, delay.get(b.i, 0.0)))
	for n in s.heads:
		var h: TextureRect = head_nodes[n]
		h.z_index = 4
		Sfx.play("make", -2.0)
		_flash(h.position + h.size / 2, 3.4, Color("ffe0a0"))
		var t := h.create_tween()
		t.tween_property(h, "scale", Vector2.ONE * 1.25, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_callback(func() -> void: goal_hit.emit("bas", h.global_position + h.size / 2, 0.0))
		t.tween_property(h, "scale", Vector2.ZERO, 0.16)
		t.tween_callback(h.queue_free)
		longest = maxf(longest, 0.3)
	if not s.made.is_empty(): Sfx.play("make", -5.0)
	for m in s.made:
		var node: Sprite2D = pieces[m.id]
		_dress(node, 0, m.p)
		var k := node.scale
		node.scale = k * 0.4
		node.create_tween().tween_property(node, "scale", k, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_flash(pos(m.i), 1.6, Color("fff0b0"))
	goals_changed.emit(s.goals, s.progress)
	await _wait(longest + 0.16)


## Uste konan engeli kirar ya da bir kat inceltir
func _break(nodes: Dictionary, i: int, d: float, c: Color, sound: String, stays := false) -> void:
	var n: TextureRect = nodes.get(i)
	if n == null: return
	if not stays: nodes.erase(i)
	var t := n.create_tween()
	if d > 0.0: t.tween_interval(d)
	t.tween_callback(func() -> void:
		shards.burst(pos(i), c, 5 if stays else 9, 0.8)
		Sfx.play(sound, -6.0))
	if stays:
		t.tween_property(n, "modulate", Color.WHITE, 0.15)
		t.parallel().tween_property(n, "scale", Vector2.ONE * 1.12, 0.07)
		t.tween_property(n, "scale", Vector2.ONE, 0.12)
	else:
		t.tween_property(n, "scale", Vector2.ONE * 1.25, 0.14)
		t.parallel().tween_property(n, "modulate:a", 0.0, 0.16)
		t.tween_callback(n.queue_free)


func _hit_block(b: Dictionary, d: float) -> float:
	var i: int = b.i
	match int(b.type):
		Board.MARBLE:
			_break(block_nodes, i, d, Color("f3f6fb"), "stone", b.left > 0)
			if b.left > 0: _later(d, func() -> void: if block_nodes.has(i): block_nodes[i].texture = load("res://assets/obstacles/mermer.webp"))
		Board.LIME: _break(block_nodes, i, d, Color("dff6fb"), "ash")
		Board.CHEST:
			_break(block_nodes, i, d + 0.1, Color("ffcf4a"), "chest")
			var s := _spawn(b.id, 0, b.p, pos(i))
			var k := s.scale
			s.scale = Vector2.ZERO
			var t := s.create_tween()
			t.tween_interval(d + 0.16)
			t.tween_property(s, "scale", k, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_later(d + 0.12, func() -> void: _flash(pos(i), 2.6, Color("ffe08a")))
			return d + 0.34
		Board.KEM:
			var n: TextureRect = block_nodes.get(i)
			if n == null: return d
			var mid := pos(i) + Vector2(G, G) / 2
			_later(d, func() -> void:
				shards.burst(mid, Color("8b93a5"), 8)
				Sfx.play("stone", -8.0))
			var t := n.create_tween()
			if d > 0.0: t.tween_interval(d)
			t.tween_property(n, "scale", Vector2(1.14, 0.84), 0.06)
			t.tween_property(n, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if b.left <= 0:
				block_nodes.erase(i)
				kem_badge.hide()
				t.tween_callback(func() -> void:
					shards.burst(mid, Color("8b93a5"), 30, 1.5)
					Sfx.play("kem", -4.0)
					Sfx.play("boom", -4.0))
				t.tween_property(n, "scale", Vector2.ZERO, 0.2)
				t.tween_callback(n.queue_free)
				return d + 0.4
	return d


## Balon ucar, kedi mamasina kosar, anahtar sandiga gider
func _take(b: Dictionary, d: float) -> float:
	var n: Sprite2D = pieces.get(b.id)
	if n == null: return d
	pieces.erase(b.id)
	n.z_index = 5
	var t := n.create_tween()
	if d > 0.0: t.tween_interval(d)
	match int(b.k):
		Board.BALLOON:
			t.tween_callback(func() -> void: Sfx.play("puff", -5.0))
			t.tween_property(n, "position:y", n.position.y - 190.0, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			t.tween_callback(func() -> void: goal_hit.emit("balon", n.global_position, 0.0))
			t.tween_callback(n.queue_free)
			return d + 0.12
		Board.CAT:
			t.tween_callback(func() -> void:
				Sfx.play("meow_short", -8.0)
				goal_hit.emit("kedi", n.global_position, 0.0))
			t.tween_property(n, "scale", Vector2.ONE * 0.7, 0.1)
			t.tween_property(n, "scale", Vector2.ZERO, 0.12)
			t.tween_callback(n.queue_free)
		Board.KEY:
			t.tween_callback(func() -> void: Sfx.play("coin", -6.0))
			t.tween_property(n, "scale", Vector2.ONE * 0.75, 0.1)
			t.parallel().tween_property(n, "rotation", 1.2, 0.2)
			t.tween_property(n, "scale", Vector2.ZERO, 0.1)
			t.tween_callback(n.queue_free)
	return d


## Kirec komsu boncugu kaplar
func _do_spread(s: Dictionary) -> void:
	var n: Sprite2D = pieces.get(s.id)
	pieces.erase(s.id)
	Sfx.play("puff", -4.0)
	if n:
		var t := n.create_tween()
		t.tween_property(n, "scale", Vector2.ZERO, 0.18)
		t.tween_callback(n.queue_free)
	block_nodes[s.i] = _over("obstacles/kirec", s.i, 104)
	block_nodes[s.i].scale = Vector2.ZERO
	var g := create_tween()
	g.tween_property(block_nodes[s.i], "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	react.emit("spread")
	goals_changed.emit(s.goals, board.progress())
	await g.finished


func _do_jump(s: Dictionary) -> void:
	Sfx.play("meow_short", -16.0, 1.25)
	var t := create_tween().set_parallel()
	for q in s.moves:
		var c: Sprite2D = pieces[q.id]
		var o: Sprite2D = pieces[q.id2]
		var a := pos(q.from)
		var b := pos(q.to)
		c.z_index = 6
		t.tween_method(func(u: float) -> void: c.position = a.lerp(b, u) - Vector2(0, sin(u * PI) * 130.0), 0.0, 1.0, 0.34)
		t.tween_property(o, "position", a, 0.34).set_trans(Tween.TRANS_SINE)
	await t.finished
	for q in s.moves:
		pieces[q.id].position = pos(q.to)
		pieces[q.id].z_index = 0


func _do_fade(s: Dictionary) -> void:
	Sfx.play("kem", -7.0)
	react.emit("fade")
	var from := size / 2
	for i in Board.N:
		if board.block[i] == Board.KEM: from = pos(board.root[i]) + Vector2(G, G) / 2
	for c in s.cells:
		_ray(from, pos(c.i))
		_gray(pieces[c.id], true)
	await _wait(0.35)


func _fx(f: Dictionary, delay: Dictionary) -> void:
	var i: int = f.i
	var at := pos(i)
	var start: float = delay.get(i, 0.0)
	var mark := func(q: int, d: float) -> void:
		if not delay.has(q) or delay[q] > d: delay[q] = d
	match int(f.p):
		Board.ROW, Board.COL:
			for q in (board._row(i / Board.W) if f.p == Board.ROW else board._col(i % Board.W)):
				mark.call(q, start + pos(q).distance_to(at) / G * 0.035)
			_later(start, func() -> void:
				Sfx.play("line", -4.0)
				_beam(at, f.p == Board.ROW))
		Board.KOR:
			for q in board._disk(i, 2, 3): mark.call(q, start + 0.06 + pos(q).distance_to(at) / G * 0.03)
			_later(start, func() -> void:
				Sfx.play("boom", -3.0)
				_flash(at, 5.2, Color("ffb347"))
				_wave(at, 5.6)
				shake(9.0))
		Board.PRISM:
			var n := 0
			for q in f.targets:
				n += 1
				var d: float = start + 0.12 + minf(n * 0.022, 0.6)
				mark.call(q, d)
				_later(d - 0.1, func() -> void: _ray(at, pos(q)))
			_later(start, func() -> void:
				Sfx.play("prism", -3.0)
				_flash(at, 3.4, Color.WHITE))
		Board.BIRD, 100 + Board.BIRD:
			if f.has("to"):
				mark.call(f.to, start + 0.42)
				_later(start, func() -> void: _bird(at, pos(f.to)))
			for q in board._disk(i, 1, 1): mark.call(q, start)
		_:
			if f.p is String:
				_flash(at, 2.0, Color.WHITE)


func _later(d: float, what: Callable) -> void:
	if d <= 0.01: what.call()
	else: create_tween().tween_callback(what).set_delay(d)


func _glow(at: Vector2, c: Color) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/fx/glow.webp")
	s.position = at
	s.modulate = c
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = m
	fx_layer.add_child(s)
	return s


func _flash(at: Vector2, k: float, c: Color) -> void:
	var s := _glow(at, c)
	s.scale = Vector2.ONE * k * 0.3
	var t := s.create_tween()
	t.tween_property(s, "scale", Vector2.ONE * k, 0.14).set_ease(Tween.EASE_OUT)
	t.tween_property(s, "modulate:a", 0.0, 0.22)
	t.tween_callback(s.queue_free)


func _wave(at: Vector2, cells: float) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://assets/fx/ring.webp")
	s.position = at
	s.scale = Vector2.ONE * 0.2
	s.modulate = Color(1, 0.85, 0.5)
	fx_layer.add_child(s)
	var t := s.create_tween().set_parallel()
	t.tween_property(s, "scale", Vector2.ONE * cells * G / 256.0, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_property(s, "modulate:a", 0.0, 0.32)
	t.chain().tween_callback(s.queue_free)


func _beam(at: Vector2, row: bool) -> void:
	for c in [Color("6aa0ff"), Color.WHITE]:
		var s := _glow(at, c)
		var thick := 1.1 if c != Color.WHITE else 0.5
		s.scale = Vector2(1, thick) if row else Vector2(thick, 1)
		var t := s.create_tween()
		t.tween_property(s, "scale", Vector2(16, thick) if row else Vector2(thick, 16), 0.16).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "modulate:a", 0.0, 0.2)
		t.tween_callback(s.queue_free)


func _ray(a: Vector2, b: Vector2) -> void:
	var l := Line2D.new()
	l.points = [a, b]
	l.width = 9
	l.default_color = Color.from_hsv(randf(), 0.45, 1.0)
	l.begin_cap_mode = Line2D.LINE_CAP_ROUND
	l.end_cap_mode = Line2D.LINE_CAP_ROUND
	fx_layer.add_child(l)
	_flash(b, 1.5, Color.WHITE)
	var t := l.create_tween()
	t.tween_property(l, "width", 0.0, 0.25)
	t.tween_callback(l.queue_free)


func _bird(a: Vector2, b: Vector2) -> void:
	Sfx.play("bird", -5.0)
	var s := Sprite2D.new()
	s.texture = load("res://assets/beads/kirlangic.webp")
	s.position = a
	s.scale = Vector2.ONE * 0.55
	fx_layer.add_child(s)
	var mid := (a + b) / 2 + Vector2(0, -170)
	var t := s.create_tween()
	t.tween_method(func(u: float) -> void:
		s.position = a.lerp(mid, u).lerp(mid.lerp(b, u), u)
		s.scale = Vector2.ONE * (0.55 + 0.3 * sin(u * PI))
		s.rotation = sin(u * PI * 2) * 0.35, 0.0, 1.0, 0.42).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void:
		_flash(b, 1.8, Color("9fd0ff"))
		s.queue_free())


func _hammer_fx(i: int) -> void:
	busy = true
	var s := Sprite2D.new()
	s.texture = load("res://assets/icons/hammer.svg")
	s.position = pos(i) + Vector2(50, -60)
	s.scale = Vector2.ONE * 1.3
	s.rotation = 0.7
	fx_layer.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "rotation", 1.0, 0.12)
	t.tween_property(s, "rotation", -0.5, 0.1).set_ease(Tween.EASE_IN)
	await t.finished
	Sfx.play("hammer")
	Sfx.buzz(35)
	shake(7.0)
	s.create_tween().tween_property(s, "modulate:a", 0.0, 0.15)
	create_tween().tween_callback(s.queue_free).set_delay(0.2)
	busy = false


func shake(power: float) -> void:
	var home := Vector2(get_meta("home")) if has_meta("home") else position
	set_meta("home", home)
	var t := create_tween()
	for k in 5: t.tween_property(self, "position", home + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * power * (1.0 - k / 5.0), 0.03)
	t.tween_property(self, "position", home, 0.03)


func _do_fall(s: Dictionary) -> void:
	_falling = 0
	for q in s.spawned:
		var n := _spawn(q.id, q.k, Board.NONE, Vector2.ZERO)
		var top := int(q.to) % Board.W
		while board.mask[top] == 0: top += Board.W
		n.position = pos(top) - Vector2(0, G * q.up)
		n.modulate.a = 0.0
		_drop(n, pos(q.to), true, Board.NONE)
	for q in s.moved: _drop(pieces[q.id], pos(q.to), false, pieces[q.id].get_meta("power", Board.NONE))
	# Sureyle degil, taslarin inmesiyle bekle: takilan telefonda ayri saat once dolar, tas havada kalir.
	while _falling > 0: await get_tree().process_frame
	await _wait(0.03)


func _drop(n: Sprite2D, to: Vector2, fresh: bool, p: int) -> void:
	var cells := absf(to.y - n.position.y) / G
	var d := 0.1 + 0.105 * sqrt(maxf(cells, 0.2)) * 1.25
	var rising := to.y < n.position.y
	var k := Vector2.ONE * _base(p) # o anki olcek degil: ezilme efekti surerken alinirsa kalici olur
	var old: Tween = n.get_meta("drop") if n.has_meta("drop") else null
	if old: old.kill()
	n.scale = k
	_falling += 1
	var t := n.create_tween()
	n.set_meta("drop", t)
	t.tween_property(n, "position", to, d).set_trans(Tween.TRANS_SINE if rising else Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT if rising else Tween.EASE_IN)
	t.tween_callback(func() -> void: _falling -= 1)
	if rising: return
	t.tween_property(n, "scale", k * Vector2(1.1, 0.88), 0.05)
	t.tween_property(n, "scale", k, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if fresh: n.create_tween().tween_property(n, "modulate:a", 1.0, d * 0.5).set_delay(d * 0.35)


func _do_shuffle(s: Dictionary) -> void:
	Sfx.play("shuffle")
	react.emit("shuffle")
	var mid := size / 2
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for q in s.state:
		if not board.movable(q.i): continue # kafesteki, sisteki ve yolcular yerinde kalir
		var n: Sprite2D = pieces.get(q.id)
		if n: t.tween_property(n, "position", mid + (n.position - mid).rotated(1.2) * 0.25, 0.26)
	t.tween_interval(0.01)
	await t.finished
	t = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for q in s.state:
		var n: Sprite2D = pieces.get(q.id)
		if n == null: n = _spawn(q.id, q.k, q.p, mid)
		if board.movable(q.i): _dress(n, q.k, q.p)
		t.tween_property(n, "position", pos(q.i), 0.34)
	await t.finished
