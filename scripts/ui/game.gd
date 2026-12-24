class_name Game
extends Control
## Bolum ekrani

signal leave
signal next
var id: int
var level: Dictionary
var board := Board.new()
var view: BoardView
var bg: TextureRect
var stage: Control
var string_: Necklace
var goal_labels := {}
var goal_icons := {}
var goal_card: Panel
var moves_label: Label
var cat: Cat
var ham: PushButton
var shuf: PushButton
var shown := {}
var _reacted := 0
var _video_used := false # bir bolumde bir kez
var _low := false
var _in_air := {}


func setup(level_id: int, top: float) -> Game:
	id = level_id
	level = Levels.get_level(id)
	board.setup(level)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return build(top)


func build(top: float) -> Game:
	var vp := Main.view_size
	bg = Ui.image("places/bg_" + Journey.place(Journey.region_of(id)), 1268)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = Vector2(maxf(1268, vp.x), maxf(1688, vp.y))
	bg.position = (vp - bg.size) / 2
	bg.material = Ui.gray_material()
	add_child(bg)
	stage = Control.new()
	stage.size = Ui.SIZE
	var extra := maxf(0, (vp.y - Ui.SIZE.y) / 2)
	stage.position = Vector2((vp.x - Ui.SIZE.x) / 2, extra)
	stage.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(stage)
	var hy := 108.0 + clampf(top - 96.0 - extra, 0, 26)
	var pause := Ui.button("", 96, 104, Color.WHITE, Ui.SHADE).icon2("pause", 56)
	pause.name = "Pause"
	Ui.put(stage, pause, 32, hy)
	pause.pressed.connect(open_pause)
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", Ui.box(Color.WHITE, 44, 6))
	Ui.put(stage, pill, 246, hy + 6, 248, 88)
	Ui.put(pill, Ui.label(Texts.t("level") % id, 46, Ui.INK, true), 0, 5, 248, 88)
	var mv := Panel.new()
	mv.add_theme_stylebox_override("panel", Ui.box(Ui.INK, 36))
	Ui.put(stage, mv, 600, hy, 148, 112)
	moves_label = Ui.label(str(board.moves), 56, Color.WHITE, true)
	Ui.put(mv, moves_label, 0, 8, 148, 64)
	moves_label.pivot_offset = Vector2(74, 32)
	Ui.put(mv, Ui.label(Texts.t("moves"), 27, Color.WHITE), 0, 66, 148, 36)
	_goals()
	view = BoardView.new()
	view.name = "BoardView"
	stage.add_child(view)
	view.position = Vector2(40, 440)
	view.setup(board)
	view.goal_hit.connect(_goal_hit)
	view.goals_changed.connect(_goals_changed)
	view.moves_changed.connect(_moves)
	view.react.connect(_react)
	view.settled.connect(_settled)
	view.finished.connect(_finished)
	view.tutorial = level.has("board") or level.has("powers") and id == 6
	if view.tutorial: view._hint_after = 1.4
	var low := minf(extra, 60)
	cat = Cat.new().setup(284, Rect2(276, -96, 468, 124))
	Ui.put(stage, cat, 16, 1400 + low)
	ham = Ui.button(Texts.t("hammer"), 196, 152, Color.WHITE, Ui.SHADE, Ui.INK, 32).icon2("hammer", 72, true)
	shuf = Ui.button(Texts.t("shuffle"), 196, 152, Color.WHITE, Ui.SHADE, Ui.INK, 32).icon2("shuffle", 72, true)
	Ui.put(stage, ham, 330, 1470 + low * 0.7)
	Ui.put(stage, shuf, 548, 1470 + low * 0.7)
	ham.pressed.connect(_use_hammer)
	shuf.pressed.connect(_use_shuffle)
	_badges()
	Ui.set_fade(bg, fade_for(0.0))
	cat.say(Texts.t(level.tip), "", 3.0)
	return self


## Koy, onceki boncuklar kadar renkli baslar; bolum ilerledikce acilir
func fade_for(p: float) -> float:
	return (0.85 - 0.25 * Journey.done(Journey.region_of(id), id)) * (1.0 - p)


func _goals() -> void:
	var keys := board.goals.keys()
	var w := 28.0 + keys.size() * 146.0
	goal_card = Panel.new()
	goal_card.add_theme_stylebox_override("panel", Ui.box(Color.WHITE, 32, 6))
	string_ = Necklace.new()
	Ui.put(stage, string_, 0, 252)
	string_.setup(board.goals, 756 - w)
	Ui.put(stage, goal_card, 748 - w, 262, w, 100)
	for i in keys.size():
		var k: String = keys[i]
		var ic := Ui.goal_image(k, 82)
		goal_card.add_child(ic)
		ic.position = Vector2(53 + i * 146, 51) - ic.size / 2
		var l := Ui.label(str(board.goals[k]), 46, Ui.INK, true)
		Ui.put(goal_card, l, 86 + i * 146, 8, 76, 92)
		l.pivot_offset = Vector2(38, 46)
		goal_labels[k] = l
		goal_icons[k] = ic
		shown[k] = int(board.goals[k])


func _badges() -> void:
	for x in [["hammer", ham], ["shuffle", shuf]]:
		var n: int = Save.d[x[0]]
		x[1].set_badge(str(n) if n > 0 else "+")
	ham.set_bg(Color("ffc64d") if view.mode == "hammer" else Color.WHITE)


func _bump(n: Control, k := 1.25) -> void:
	var t := n.create_tween()
	t.tween_property(n, "scale", Vector2.ONE * k, 0.07)
	t.tween_property(n, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _set_goal(k: String, v: int) -> void:
	if not goal_labels.has(k) or shown[k] == v: return
	shown[k] = v
	var l: Label = goal_labels[k]
	l.text = str(v) if v > 0 else "✓"
	if v <= 0: l.add_theme_color_override("font_color", Color("1c8a45"))
	_bump(l)


## Hedef boncugu tahtadan karta ucar
func _goal_hit(k: String, from: Vector2, delay: float) -> void:
	if not goal_icons.has(k): return
	_in_air[k] = _in_air.get(k, 0) + 1
	var s := Sprite2D.new()
	s.texture = load("res://assets/%s.webp" % Journey.goal_art(k))
	s.scale = Vector2.ONE * 0.46
	s.z_index = 20
	s.visible = false
	stage.add_child(s)
	var a := from - stage.global_position
	var b: Vector2 = goal_card.position + goal_icons[k].position + goal_icons[k].size / 2
	var mid := (a + b) / 2 + Vector2(randf_range(-160, 120), randf_range(20, 160))
	var t := s.create_tween()
	t.tween_interval(delay + 0.05 + 0.03 * (_in_air[k] % 6))
	t.tween_callback(s.show)
	t.tween_method(func(u: float) -> void:
		s.position = a.lerp(mid, u).lerp(mid.lerp(b, u), u)
		s.scale = Vector2.ONE * lerpf(0.5, 0.36, u), 0.0, 1.0, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void:
		_in_air[k] -= 1
		_set_goal(k, maxi(shown[k] - 1, int(board.goals[k])) if _in_air[k] > 0 else int(_latest.get(k, board.goals[k])))
		string_.update(shown, board.goals_start)
		Sfx.play("goal", -14.0)
		s.queue_free())


var _latest := {}
const FLYING := ["balon", "kedi", "bas"]   # sayaci, karta ucan resim yerine varinca duser


func _goals_changed(g: Dictionary, p: float) -> void:
	_latest = g
	# guc tasina donusen boncuk da sayilir ama karta ucmaz: havada boncuk yoksa sayaci burada esitle
	for k in g:
		if not k in FLYING and _in_air.get(k, 0) == 0: _set_goal(k, g[k])
	string_.update(shown, board.goals_start)
	Ui.set_fade(bg, fade_for(p), 0.7)


func _moves(n: int) -> void:
	moves_label.text = str(n)
	_bump(moves_label, 1.15)
	if n <= 3 and board.over == "":
		moves_label.add_theme_color_override("font_color", Color("ffd05e"))
		if not _low:
			_low = true
			cat.say(Texts.any("c_low"), "shock", 2.6)
			_reacted = Time.get_ticks_msec()


func _react(what: String) -> void:
	var now := Time.get_ticks_msec()
	match what:
		"no":
			if now - _reacted > 2500: cat.say(Texts.any("c_no"), "sly")
			else: return
		"chain":
			cat.say(Texts.any("c_chain"), "shock")
			cat.hop()
		"power":
			cat.mood("shock", 1.0)
			if now - _reacted < 2600: return
			cat.say(Texts.any("c_power"), "shock")
			cat.hop()
		"fiesta":
			cat.say(Texts.any("c_good"), "happy", 5.0)
			cat.hop()
		"shuffle": cat.say(Texts.t("c_shuffle"), "sly")
		"idle": cat.say(Texts.any("c_idle"), "sly")
		"hammered":
			Save.put("hammer", maxi(0, Save.d.hammer - 1))
			_badges()
			return
		"spread", "fade":
			if now - _reacted < 2600: return
			cat.say(Texts.any("c_" + what), "shock")
		_:
			if what.begins_with("how_"): cat.say(Texts.t(what), "sly", 3.0)
	_reacted = now


func _settled() -> void:
	view.tutorial = false
	view._hint_after = 7.0
	if randf() < 0.16 and Time.get_ticks_msec() - _reacted > 6000 and board.over == "":
		cat.say(Texts.any("c_good"), "happy")
		_reacted = Time.get_ticks_msec()


func _use_hammer() -> void:
	if view.busy or board.over != "": return
	if Save.d.hammer <= 0:
		_offer("hammer")
		return
	view.mode = "" if view.mode == "hammer" else "hammer"
	view._select(-1)
	view._wake()
	_badges()
	if view.mode == "hammer": cat.say(Texts.t("c_hammer"))


func _use_shuffle() -> void:
	if view.busy or board.over != "": return
	if Save.d.shuffle <= 0:
		_offer("shuffle")
		return
	Save.put("shuffle", Save.d.shuffle - 1)
	view.mode = ""
	_badges()
	view.use_shuffle()


func _offer(what: String) -> void:
	var shop: bool = Save.d.coins < Save.PRICE[what] and Shop.available()
	var s := Sheet.open(self, 546 if Save.d.coins >= Save.PRICE[what] or shop else 420)
	s.name = "Offer"
	s.title(Texts.t(what), 56)
	s.body(Texts.t("buy_" + what) if Save.d.coins >= Save.PRICE[what] else Texts.t("need_coins"), 140, 110)
	if Save.d.coins >= Save.PRICE[what]:
		var b := s.action("%s    %d" % [Texts.t("buy"), Save.PRICE[what]], 270, func() -> void:
			if Save.spend(what):
				Save.put(what, Save.d[what] + 1)
				Sfx.play("coin")
				_badges()
			s.close())
		coin_on(b)
	if shop:
		s.action(Texts.t("get_coins"), 270, func() -> void:
			s.close()
			ShopSheet.open(self))
	s.action(Texts.t("cancel"), 402 if Save.d.coins >= Save.PRICE[what] or shop else 276, s.close, false)


static func coin_on(b: PushButton) -> void:
	var c := TextureRect.new()
	c.texture = load("res://assets/icons/coin.svg")
	c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c.mouse_filter = MOUSE_FILTER_IGNORE
	var w := Ui.font(true).get_string_size(b.text_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.text_label.get_theme_font_size("font_size")).x
	var x := (b.size.x + w) / 2 - 8
	var disc := Panel.new()
	disc.add_theme_stylebox_override("panel", Ui.box(Color.WHITE, 34))
	disc.mouse_filter = MOUSE_FILTER_IGNORE
	Ui.put(b.face, disc, x, 21, 68, 68)
	Ui.put(b.face, c, x + 5, 26, 58, 58)
	b.text_label.position.x -= 26


static func video_on(b: PushButton) -> void:
	var fs := b.text_label.get_theme_font_size("font_size")
	Ui.fit(b.text_label, b.size.x - 150)
	var w := Ui.font(true).get_string_size(b.text_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, mini(fs, b.text_label.get_theme_font_size("font_size"))).x
	Ui.put(b.face, ShopSheet._icon("video", 64), (b.size.x - w) / 2 - 42, (b.size.y - b.depth - 64) / 2, 64, 64)
	b.text_label.position.x += 34


func open_pause() -> void:
	if board.over != "": return
	var s := Sheet.open(self, 884)
	s.name = "PauseSheet"
	s.title(Texts.t("paused"), 50)
	s.toggle("sound", 150)
	s.toggle("music", 260)
	s.toggle("haptics", 370)
	s.action(Texts.t("resume"), 490, s.close)
	s.action(Texts.t("retry"), 622, func() -> void: restart(), false)
	s.action(Texts.t("map"), 738, func() -> void: leave.emit(), false)


func restart() -> void:
	Main.me.start_level(id)


func _finished(r: String) -> void:
	await get_tree().create_timer(0.55).timeout
	if r == "win": _win()
	else: _lose()


func _win() -> void:
	var gain := 20 + 5 * mini(board.moves, 10)
	Save.d.coins += gain
	if Save.d.level == id: Save.d.level = id + 1
	Save.d.fails.erase(str(id))
	Save.store()
	Sfx.play("win")
	Sfx.buzz(40)
	cat.mood("happy", 60)
	var twice: bool = Ads.offered()
	var s := Sheet.open(self, 1080 if twice else 960)
	s.name = "WinSheet"
	var region := Journey.region_of(id)
	var art := Ui.image("places/" + Journey.place(region), 420, 410)
	art.material = Ui.gray_material()
	Ui.put(s.card, art, 120, 46)
	Ui.set_fade(art, 1.0 - Journey.done(region, id))
	Ui.set_fade(art, 1.0 - Journey.done(region, id + 1), 1.2)
	s.title(Texts.t("win_title"), 470, 58)
	s.body(Texts.t("r%d_win" % region) if randf() < 0.4 else Texts.any("win_text"), 560, 110)
	var row := Ui.label("+%d" % gain, 56, Ui.INK, true)
	Ui.put(s.card, row, 190, 684, 200, 80)
	var c := TextureRect.new()
	c.texture = load("res://assets/icons/coin.svg")
	c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	Ui.put(s.card, c, 372, 684, 72, 72)
	Sfx.play("coin")
	s.action(Texts.t("next"), 800, func() -> void: next.emit())
	if not twice: return
	var v := s.action(Texts.t("video_double"), 930, Callable(func() -> void: pass), false)
	video_on(v)
	v.pressed.connect(func() -> void: VideoSheet.watch(self, func(_ok: bool) -> void:
		v.disabled = true
		v.modulate.a = 0.0
		Save.put("coins", Save.d.coins + gain)
		row.text = "+%d" % (gain * 2)
		_bump(row, 1.4)
		Sfx.play("coin")))


func _lose() -> void:
	Save.d.fails[str(id)] = int(Save.d.fails.get(str(id), 0)) + 1
	Save.store()
	Sfx.play("lose")
	Sfx.play("kem", -10.0)
	cat.mood("shock", 60)
	var can: bool = Save.d.coins >= Save.PRICE.moves or Shop.available()
	var video: bool = Ads.offered() and not _video_used
	var s := Sheet.open(self, (1110 if can else 996) + (132 if video else 0))
	s.name = "LoseSheet"
	var art := Ui.image("characters/kem", 330)
	Ui.put(s.card, art, 165, 40)
	var t := art.create_tween().set_loops()
	t.tween_property(art, "rotation", 0.06, 0.18)
	t.tween_property(art, "rotation", -0.06, 0.18)
	s.title(Texts.t("lose_title"), 392, 62)
	s.body(Texts.any("lose_text"), 474, 120)
	var x := 330.0 - 0.5 * 170 * goal_labels.size()
	for k in goal_labels:
		var left := int(board.goals[k])
		var ic := Ui.goal_image(k, 72)
		Ui.put(s.card, ic, x + 44 - ic.size.x / 2, 648 - ic.size.y / 2)
		var l := Ui.label(str(left) if left > 0 else "✓", 46, Ui.RED if left > 0 else Color("1c8a45"), true, HORIZONTAL_ALIGNMENT_LEFT)
		Ui.put(s.card, l, x + 90, 606, 80, 84)
		x += 170
	var y := 720.0
	var more := func() -> void:
		board.add_moves(Board.BONUS_MOVES)
		_low = false
		moves_label.add_theme_color_override("font_color", Color.WHITE)
		_moves(board.moves)
		Sfx.play("coin")
		cat.say(Texts.any("c_good"), "happy")
		s.close()
	if video:
		var v := s.action(Texts.t("video_moves"), y, func() -> void: VideoSheet.watch(self, func(_ok: bool) -> void:
			_video_used = true
			more.call()))
		video_on(v)
		y += 132
	if can:
		var b := s.action("%s    %d" % [Texts.t("more_moves"), Save.PRICE.moves], y, func() -> void:
			if Save.spend("moves"): more.call()
			elif Shop.available(): ShopSheet.open(self))
		coin_on(b)
		y += 132
	s.action(Texts.t("retry"), y, func() -> void: restart(), not can and not video)
	s.action(Texts.t("map"), y + (116 if can or video else 132), func() -> void: leave.emit(), false)
