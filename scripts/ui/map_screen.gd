class_name MapScreen
extends Control
## Diyar haritasi: on boncuk ipte yukari dizilir; oklarla ya da kaydirarak diyar degisir

signal play_level(id: int)
signal story
var stage: Control
var path := PackedVector2Array()
var nodes: Array[Control] = []
var now := 1
var region := 1
var _from := Vector2.INF


func build(top: float, show_region := 0) -> MapScreen:
	var vp := Main.view_size
	now = mini(Save.d.level, Levels.count())
	region = show_region if show_region > 0 else Journey.region_of(now)
	var bg := Ui.image("places/bg_" + Journey.place(region), 1268)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = Vector2(maxf(1268, vp.x), maxf(1688, vp.y))
	bg.position = (vp - bg.size) / 2
	bg.material = Ui.gray_material()
	add_child(bg)
	Ui.set_fade(bg, (1.0 - Journey.done(region, Save.d.level)) * 0.85)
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
	var amount := Ui.label("", 42, Ui.INK, true)
	Ui.put(coins, amount, 78, 5, 104, 92)
	var recount := func() -> void:
		amount.add_theme_font_size_override("font_size", 42)
		amount.text = Texts.num(Save.d.coins)
		Ui.fit(amount, 98)
	recount.call()
	coins.name = "Coins"
	coins.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and not e.pressed and Shop.available(): ShopSheet.open(self, recount))
	var plus := Ui.label("+", 40, Color.WHITE, true)
	plus.add_theme_stylebox_override("normal", Ui.box(Ui.COBALT, 24))
	Ui.put(coins, plus, 156, -14, 48, 48)
	plus.visible = Shop.available()
	var on_shop := func() -> void:
		plus.visible = Shop.available()
		recount.call()
	Shop.changed.connect(on_shop)
	tree_exiting.connect(func() -> void: Shop.changed.disconnect(on_shop))
	if Ads.gift_ready():
		var g := Ui.button("", 116, 124, Color.WHITE, Ui.SHADE).icon2("gift", 78)
		g.name = "Gift"
		Ui.put(stage, g, 24, 1466)
		g.set_badge("1")
		g.pressed.connect(func() -> void: _gift(g, recount))
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", Ui.box(Color.WHITE, 46, 6))
	Ui.put(stage, pill, 152, hy, 382, 118)
	Ui.put(pill, Ui.fit(Ui.label(Texts.t("r%d_name" % region), 48, Ui.INK, true), 330), 0, 12, 382, 60)
	Ui.put(pill, Ui.label(Texts.t("beads") % Save.beads(), 28, Ui.MUTED), 0, 66, 382, 38)
	pill.name = "Pill"
	if OS.is_debug_build(): pill.gui_input.connect(_unlock) # magaza surumunde yok
	# ip ve boncuklar
	path = _spread(10)
	stage.draw.connect(_string)
	var first := (region - 1) * 10
	for i in 10:
		if first + i < Levels.count(): _bead(first + i + 1)
	if Journey.region_of(now) == region:
		var cat := Cat.new().setup(150)
		var spot := _free_spot(path[now - first - 1])
		Ui.put(stage, cat, spot.x, spot.y)
	for side in [-1, 1]:
		var to: int = region + side
		if to < 1 or to > Journey.region_of(Levels.count()): continue
		var a := Ui.button("", 96, 104, Color.WHITE, Ui.SHADE).icon2("next", 56)
		a.name = "Prev" if side < 0 else "NextRegion"
		Ui.put(stage, a, 32 if side < 0 else 652, 256)
		if side < 0: a.flip()
		a.pressed.connect(func() -> void: Main.me.show_map(true, to))
	var b := Ui.button(Texts.t("level") % now, 460, 132, Ui.AMBER, Ui.AMBER_D, Ui.INK, 54)
	b.name = "Play"
	Ui.put(stage, b, 160, 1462)
	b.pressed.connect(func() -> void: open_level(now))
	var pulse := b.create_tween().set_loops()
	pulse.tween_property(b, "scale", Vector2.ONE * 1.03, 0.7).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(b, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)
	if Save.d.level > Levels.count(): _soon()
	elif Save.d.level == first + 1 and region > 1 and not Save.d.seen.has(str(region)): ready.connect(_intro)
	return self


## Kedi, oynanacak boncugun yaninda hicbir boncugu ortmeden oturur
func _free_spot(here: Vector2) -> Vector2:
	var best := here
	var score := -INF
	for off in [Vector2(-216, -110), Vector2(58, -110), Vector2(-216, -30), Vector2(58, -30), Vector2(-240, -190), Vector2(80, -190)]:
		var p: Vector2 = here + off
		if p.x < 8 or p.x > 780 - 158: continue
		var room := INF
		for q in path: room = minf(room, (p + Vector2(75, 80)).distance_to(q))
		if room > score:
			score = room
			best = p
	return best


## Yeni diyara ilk gelis: Kem Goz bu kez ne yapmis?
func _intro() -> void:
	Save.d.seen[str(region)] = true
	Save.store()
	var s := Sheet.open(self, 990)
	s.name = "IntroSheet"
	var art := Ui.image("places/" + Journey.place(region), 440, 440)
	Ui.put(s.card, art, 110, 40)
	var kem := Ui.image("characters/kem", 170)
	Ui.put(s.card, kem, 440, 300)
	var t := kem.create_tween().set_loops()
	t.tween_property(kem, "rotation", 0.08, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_property(kem, "rotation", -0.08, 0.5).set_trans(Tween.TRANS_SINE)
	s.title(Texts.t("r%d_name" % region), 500, 64)
	s.body(Texts.t("r%d_intro" % region), 592, 190)
	s.action(Texts.t("region_go"), 822, s.close)
	Sfx.play("kem", -10.0)


var _taps := 0


## Deneme surumu: diyar adina bes kez dokununca butun bolumler acilir
func _unlock(e: InputEvent) -> void:
	if not (e is InputEventMouseButton) or e.pressed: return
	_taps += 1
	if _taps == 5:
		Save.put("level", Levels.count() + 1)
		Sfx.play("make")
		Main.me.show_map(false, region)


## Parmakla saga sola kaydirinca komsu diyar
func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton) or e.button_index != MOUSE_BUTTON_LEFT: return
	if e.pressed: _from = e.position
	elif _from != Vector2.INF:
		var d: Vector2 = e.position - _from
		_from = Vector2.INF
		var to := region - int(signf(d.x))
		if absf(d.x) > 140.0 and absf(d.x) > absf(d.y) * 1.6 and to >= 1 and to <= Journey.region_of(Levels.count()): Main.me.show_map(true, to)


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
	var at := path[(id - 1) % 10]
	Ui.put(stage, b, at.x - 56, at.y - 56, 112, 112)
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
		Ui.put(b, tag, 66 if id > 9 else 70, 72, 52 if id > 9 else 44, 40)
	else:
		Ui.put(b, Ui.label(str(id), 50 if id < 100 else 42, Ui.INK if open_ else Color("5d6780"), true), 8, 12, 96, 96)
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
	Ui.put(stage, p, 170, 1600, 440, 62)
	Ui.put(p, Ui.label(Texts.t("soon" if Levels.count() < 100 else "all_done"), 30, Color.WHITE, false), 0, 0, 440, 62)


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
		var ic := Ui.goal_image(k, 140)
		plate.add_child(ic)
		ic.position = Vector2(97, 82) - ic.size / 2
		Ui.put(plate, Ui.label(str(board.goals[k]), 54, Ui.INK, true), 0, 146, 194, 66)
		x += 210
	s.action(Texts.t("start"), 490, func() -> void: play_level.emit(id))


## Gunluk hediye: video sonuna kadar izlenince 50 jeton ve bir cekic
func _gift(button: Control, recount: Callable) -> void:
	var s := Sheet.open(self, 610)
	s.name = "GiftSheet"
	s.corner_close(s.close)
	Ui.put(s.card, ShopSheet._icon("gift", 170), 245, 40, 170, 170)
	s.title(Texts.t("gift_title"), 220, 54)
	var text := s.body(Texts.t("gift_text"), 304, 110)
	var go := s.action(Texts.t("gift_go"), 446, Callable(func() -> void: pass))
	go.pressed.connect(func() -> void:
		if not Ads.gift_ready():
			s.close()
			return
		VideoSheet.watch(self, func(_ok: bool) -> void:
			Save.d.gift = Ads.today()
			Save.d.coins += 50
			Save.d.hammer += 1
			Save.store()
			Sfx.play("coin")
			recount.call()
			button.visible = false
			text.text = Texts.t("gift_ok")
			go.text_label.text = Texts.t("close")))


func open_settings() -> void:
	var s := Sheet.open(self, 870 + (124 if Ads.privacy_required() else 0))
	s.name = "SettingsSheet"
	s.title(Texts.t("settings"), 50)
	s.toggle("sound", 150)
	s.toggle("music", 260)
	s.toggle("haptics", 370)
	s.toggle("language", 480)
	s.action(Texts.t("close"), 604, func() -> void:
		s.close()
		Main.me.show_map(false, region))
	s.action(Texts.t("story_again"), 738, func() -> void: story.emit(), false)
	if Ads.privacy_required(): s.action(Texts.t("ad_privacy"), 854, func() -> void: Ads.open_privacy(func() -> void: pass), false)
