class_name MapScreen
extends Control
## Nazarkoy haritasi: on boncuk ipte yukari, koye dogru dizilir

signal play_level(id: int)
signal story
var stage: Control
var path := PackedVector2Array()
var nodes: Array[Control] = []
var now := 1
var scroll_y := 0.0


func build(top: float) -> MapScreen:
	var vp := Main.view_size
	now = mini(Save.d.level, Levels.count())
	var bg := Ui.image("places/bg_nazarkoy", 1268)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = Vector2(maxf(1268, vp.x), maxf(1688, vp.y))
	bg.position = (vp - bg.size) / 2
	bg.material = Ui.gray_material()
	add_child(bg)
	var fade := 1.0 - Save.beads() / 10.0
	Ui.set_fade(bg, fade * 0.85)
	stage = Control.new()
	stage.size = Ui.SIZE
	var extra := maxf(0, (vp.y - 1688) / 2)
	stage.position = Vector2((vp.x - 780) / 2, extra)
	stage.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(stage)
	var hy := 108.0 + clampf(top - 96.0 - extra, 0, 26)
	# ust satir
	var gear := Ui.button("", 96, 104, Color.WHITE, Ui.SHADE).icon2("gear", 60)
	gear.name = "Gear"
	Ui.put(stage, gear, 32, hy)
	gear.pressed.connect(open_settings)
	var coins := Panel.new()
	coins.add_theme_stylebox_override("panel", Ui.box(Color.WHITE, 46, 6))
	Ui.put(stage, coins, 558, hy + 4, 190, 92)
	var c := TextureRect.new()
	c.texture = load("res://assets/icons/coin.svg")
	c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	Ui.put(coins, c, 14, 14, 64, 64)
	Ui.put(coins, Ui.label(str(Save.d.coins), 42, Ui.INK, true), 78, 5, 104, 92)
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", Ui.box(Color.WHITE, 46, 6))
	Ui.put(stage, pill, 152, hy, 382, 118)
	Ui.put(pill, Ui.label(Texts.t("region"), 48, Ui.INK, true), 0, 12, 382, 60)
	Ui.put(pill, Ui.label(Texts.t("beads") % Save.beads(), 28, Ui.MUTED), 0, 66, 382, 38)
	# ip ve boncuklar
	path = _spread(Levels.count())
	stage.draw.connect(_string)
	for i in Levels.count(): _bead(i + 1)
	var cat := Cat.new().setup(150)
	var here: Vector2 = path[now - 1]
	Ui.put(stage, cat, here.x + (58 if here.x < 390 else -216), here.y - 150)
	var b := Ui.button(Texts.t("level") % now, 460, 132, Ui.AMBER, Ui.AMBER_D, Ui.INK, 54)
	b.name = "Play"
	Ui.put(stage, b, 160, 1462)
	b.pressed.connect(func() -> void: open_level(now))
	var pulse := b.create_tween().set_loops()
	pulse.tween_property(b, "scale", Vector2.ONE * 1.03, 0.7).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(b, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)
	if Save.d.level > Levels.count(): _soon()
	return self


## Sag sol kivrilarak eve cikan ip
func _curve() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 161:
		var u := k / 160.0
		pts.append(Vector2(390 + (276 - 150 * u * u) * sin(u * PI * 3.0 - 0.35), 1352 - u * 830))
	return pts


## Ip uzerinde esit aralikli noktalar
func _spread(n: int) -> PackedVector2Array:
	var pts := _curve()
	var total := 0.0
	for i in pts.size() - 1: total += pts[i].distance_to(pts[i + 1])
	var out := PackedVector2Array()
	var run := 0.0
	var want := total * 0.045
	var gap := total * 0.925 / (n - 1)
	for i in pts.size() - 1:
		var d := pts[i].distance_to(pts[i + 1])
		while out.size() < n and run + d >= want:
			out.append(pts[i].lerp(pts[i + 1], (want - run) / d))
			want += gap
		run += d
	return out


func _string() -> void:
	var pts := _curve()
	stage.draw_polyline(pts, Color(0.09, 0.13, 0.29, 0.16), 18, true)
	stage.draw_polyline(pts, Ui.RED, 12, true)


func _bead(id: int) -> void:
	var open_: bool = id <= Save.d.level
	var done: bool = id < Save.d.level
	var b := Control.new()
	b.name = "Bead%d" % id
	b.size = Vector2(112, 112)
	b.pivot_offset = b.size / 2
	Ui.put(stage, b, path[id - 1].x - 56, path[id - 1].y - 56, 112, 112)
	var kinds := ["nazar", "nar", "kehribar", "yonca", "lale"]
	var disc := Panel.new()
	disc.add_theme_stylebox_override("panel", Ui.box(Color.WHITE if open_ else Color("c9d0dc"), 50, 5, Color(0.09, 0.13, 0.29, 0.25)))
	disc.mouse_filter = MOUSE_FILTER_IGNORE
	Ui.put(b, disc, 8, 8, 96, 96)
	if done:
		b.add_child(Ui.image("beads/" + kinds[(id - 1) % 5], 116))
		b.get_child(1).position = Vector2(-2, 0)
		var tag := Ui.label(str(id), 26, Color.WHITE, true)
		tag.add_theme_stylebox_override("normal", Ui.box(Ui.INK, 20))
		Ui.put(b, tag, 70, 72, 44, 40)
	else:
		Ui.put(b, Ui.label(str(id), 50, Ui.INK if open_ else Color("5d6780"), true), 8, 12, 96, 96)
		if id == now:
			var t := b.create_tween().set_loops()
			t.tween_property(b, "scale", Vector2.ONE * 1.12, 0.6).set_trans(Tween.TRANS_SINE)
			t.tween_property(b, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
	if open_:
		b.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
				Sfx.play("tap")
				open_level(id))
	else: b.mouse_filter = MOUSE_FILTER_IGNORE
	nodes.append(b)


func _soon() -> void:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", Ui.box(Ui.INK, 40))
	Ui.put(stage, p, 190, 1600, 400, 62)
	Ui.put(p, Ui.label(Texts.t("soon"), 30, Color.WHITE, false), 0, 0, 400, 62)


func open_level(id: int) -> void:
	var lv := Levels.get_level(id)
	var s := Sheet.open(self, 660)
	s.name = "LevelSheet"
	s.corner_close(s.close)
	s.title(Texts.t("level") % id, 50, 72)
	var board := Board.new()
	board.setup(lv, 1)
	s.body("%s · %d %s" % [Texts.t("goal"), int(lv.moves), Texts.t("moves")], 142, 50)
	var n := board.goals.size()
	var x := 330.0 - n * 105.0
	for k in board.goals:
		var plate := Panel.new()
		plate.add_theme_stylebox_override("panel", Ui.box(Color("e6ecf5"), 40))
		Ui.put(s.card, plate, x + 8, 220, 194, 220)
		var ic := Ui.image("obstacles/kul" if k == "kul" else "beads/" + k, 110 if k == "kul" else 140)
		plate.add_child(ic)
		ic.position = Vector2((194 - ic.size.x) / 2, 24 if k == "kul" else 12)
		Ui.put(plate, Ui.label(str(board.goals[k]), 54, Ui.INK, true), 0, 146, 194, 66)
		x += 210
	s.action(Texts.t("start"), 490, func() -> void: play_level.emit(id))


func open_settings() -> void:
	var s := Sheet.open(self, 870)
	s.name = "SettingsSheet"
	s.title(Texts.t("settings"), 50)
	s.toggle("sound", 150)
	s.toggle("music", 260)
	s.toggle("haptics", 370)
	s.toggle("language", 480)
	s.action(Texts.t("close"), 604, func() -> void:
		s.close()
		Main.me.show_map(false))
	s.action(Texts.t("story_again"), 738, func() -> void: story.emit(), false)
