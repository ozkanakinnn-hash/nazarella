class_name RegionEnd
extends Control
## On bolum bitince: diyar renklenir, Kem Goz'un plani elinde patlar

signal done
var region := 1
var stage: Control
var shards := Shards.new()
var kem: TextureRect
const KEM := Rect2(225, 470, 330, 330)


func build(_top: float, which := 1) -> RegionEnd:
	region = which
	var vp := Main.view_size
	var bg := Ui.image("places/bg_" + Journey.place(region), 1268)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = Vector2(maxf(1268, vp.x), maxf(1688, vp.y))
	bg.position = (vp - bg.size) / 2
	bg.material = Ui.gray_material()
	add_child(bg)
	Ui.set_fade(bg, 0.7)
	stage = Control.new()
	stage.size = Ui.SIZE
	stage.position = Vector2((vp.x - 780) / 2, maxf(0, (vp.y - 1688) / 2))
	add_child(stage)
	shards.z_index = 10
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", Ui.box(Color.WHITE, 60, 8))
	Ui.put(stage, pill, 40, 130, 700, 120)
	Ui.put(pill, Ui.fit(Ui.label(Texts.t("r%d_done" % region), 54, Ui.INK, true), 620), 0, 8, 700, 116)
	kem = Ui.image("characters/kem", KEM.size.x)
	Ui.put(stage, kem, KEM.position.x, KEM.position.y)
	var cat := Cat.new().setup(330)
	Ui.put(stage, cat, 30, 700)
	cat.mood("happy", 60)
	Ui.put(stage, Ui.image("characters/" + ("nuri" if region == 10 else "ela"), 380), 390, 712)
	var bub := Panel.new()
	var sb := Ui.box(Color.WHITE, 40)
	sb.corner_radius_bottom_right = 8
	bub.add_theme_stylebox_override("panel", sb)
	Ui.put(stage, bub, 60, 318, 440, 150)
	Ui.put(bub, Ui.wrap(Ui.label(Texts.t("r%d_kem" % region), 35), 390), 25, 0, 390, 150)
	bub.modulate.a = 0.0
	var card := Ui.card(700, 520)
	Ui.put(stage, card, 40, 1110, 700, 520)
	Ui.put(card, Ui.wrap(Ui.label(Texts.t("r%d_text" % region), 38, Ui.INK), 610), 45, 28, 610, 170)
	Ui.put(card, Ui.label(Texts.t("region_gift"), 32, Ui.MUTED), 46, 230, 170, 80)
	var x := 222.0
	for g in [["hammer", 2], ["shuffle", 1], ["coin", 100]]:
		var ic := TextureRect.new()
		ic.texture = load("res://assets/icons/%s.svg" % g[0])
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		Ui.put(card, ic, x, 236, 66, 66)
		Ui.put(card, Ui.label("+%d" % g[1], 40, Ui.INK, true, HORIZONTAL_ALIGNMENT_LEFT), x + 72, 234, 90, 76)
		x += 142
	var b := Ui.button(Texts.t("next"), 600, 124)
	b.name = "Done"
	Ui.put(card, b, 50, 352)
	stage.add_child(shards)
	Save.end_region(region)
	b.pressed.connect(func() -> void: done.emit())
	ready.connect(func() -> void:
		Ui.set_fade(bg, 0.0, 1.6)
		Sfx.play("win")
		var t := create_tween()
		for i in 9:
			t.tween_callback(func() -> void:
				shards.burst(Vector2(randf_range(80, 700), randf_range(280, 800)), Shards.COLORS[i % 6], 22, 1.5)
				Sfx.play("pop%d" % (i % 8), -8.0))
			t.tween_interval(0.16)
		t.tween_callback(_joke)
		t.tween_property(bub, "modulate:a", 1.0, 0.2).set_delay(0.45))
	_before()
	return self


func _prop(path: String, w: float, at: Vector2, behind := false) -> TextureRect:
	var n := Ui.image(path, w)
	Ui.put(stage, n, at.x - w / 2, at.y - n.size.y / 2)
	if behind: stage.move_child(n, kem.get_index())
	else: stage.move_child(n, kem.get_index() + 1)
	return n


var _p: Array[TextureRect] = []


## Saka baslamadan once sahnede duranlar
func _before() -> void:
	var c := KEM.get_center()
	match region:
		2:
			kem.hide()
			_p.append(_prop("characters/heykel", 330, c))
		4: _p.append(_prop("obstacles/balon", 330, c - Vector2(0, 40), true))
		5:
			_p.append(_prop("obstacles/bas", 260, c + Vector2(-210, 0), true))
			_p.append(_prop("obstacles/bas", 260, c + Vector2(210, 0), true))
			kem.modulate = Color(0.8, 0.77, 0.7)
		9:
			_p.append(_prop("obstacles/sandik", 300, c + Vector2(0, 110)))
			kem.position.y -= 50


## Her diyarin sonunda plan baska turlu patlar
func _joke() -> void:
	var c := KEM.get_center()
	var t := create_tween()
	Sfx.play("kem", -7.0)
	match region:
		2: # heykel burnunun ustune duser
			var h := _p[0]
			h.z_index = 5
			t.tween_property(h, "rotation", 0.12, 0.25).set_trans(Tween.TRANS_SINE)
			t.tween_property(h, "rotation", -1.35, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(h, "position:y", h.position.y - 20, 0.5)
			t.parallel().tween_callback(func() -> void:
				Sfx.play("stone")
				shards.burst(c + Vector2(-100, 120), Color("f3f0ea"), 30, 1.6)).set_delay(0.2)
		3: # kirec tutar
			for i in 7:
				var k := _prop("obstacles/kirec", 130, c + Vector2.from_angle(i * TAU / 7.0) * 118)
				k.scale = Vector2.ZERO
				t.tween_property(k, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_property(kem, "modulate", Color(1.25, 1.3, 1.35), 0.3)
		4: # balon patlar
			t.tween_callback(func() -> void:
				Sfx.play("boom", -8.0)
				shards.burst(c - Vector2(0, 90), Color("e0142f"), 36, 1.8)
				_p[0].hide()).set_delay(0.25)
			t.tween_property(kem, "position:y", kem.position.y + 60, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(kem, "rotation", 0.7, 0.35)
		5: # turistler fotograf ceker
			for i in 4:
				t.tween_callback(func() -> void: Sfx.play("tap"))
				t.tween_property(self, "modulate", Color(1.7, 1.7, 1.7), 0.04)
				t.tween_property(self, "modulate", Color.WHITE, 0.16)
				t.tween_interval(0.1)
		6: # kafeste kalir
			var k := _prop("obstacles/kafes", 400, c - Vector2(0, 500))
			t.tween_property(k, "position:y", c.y - k.size.y / 2, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			t.tween_callback(func() -> void: Sfx.play("lock"))
			for a in [0.12, -0.12, 0.08, 0.0]: t.tween_property(kem, "rotation", a, 0.09)
		7: # kediler gelir, hapsirir
			for i in 3:
				var k := _prop("obstacles/kedi", 170, c + Vector2(-270 + i * 270, 190 if i != 1 else 230))
				k.scale = Vector2.ZERO
				t.tween_property(k, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			for i in 3:
				t.tween_property(kem, "scale", Vector2(0.88, 1.1), 0.2)
				t.tween_callback(func() -> void:
					Sfx.play("puff", 0.0)
					for q in 3: shards.burst(c + Vector2(randf_range(-60, 60), 0), Shards.COLORS[(i * 3 + q) % 6], 16, 2.0))
				t.tween_property(kem, "scale", Vector2(1.12, 0.9), 0.06)
				t.tween_property(kem, "scale", Vector2.ONE, 0.16)
		8: # siste kaybolur
			for i in 5:
				var k := _prop("obstacles/sis", 240, c + Vector2(-190 + i * 95, 60 - 70 * (i % 2)))
				k.modulate.a = 0.0
				t.parallel().tween_property(k, "modulate:a", 0.92, 0.5)
				var w := k.create_tween().set_loops()
				w.tween_property(k, "position:x", k.position.x + 26, 1.4).set_trans(Tween.TRANS_SINE)
				w.tween_property(k, "position:x", k.position.x - 26, 1.4).set_trans(Tween.TRANS_SINE)
			var w2 := kem.create_tween().set_loops()
			w2.tween_property(kem, "position:x", KEM.position.x + 70, 1.2).set_trans(Tween.TRANS_SINE)
			w2.tween_property(kem, "position:x", KEM.position.x - 70, 1.2).set_trans(Tween.TRANS_SINE)
		9: # sandikta pudra sekeri
			t.tween_callback(func() -> void:
				Sfx.play("puff")
				shards.burst(c, Color.WHITE, 60, 1.5))
			t.tween_property(kem, "modulate", Color(1.5, 1.45, 1.5), 0.25)
			for a in [0.1, -0.1, 0.0]: t.tween_property(kem, "rotation", a, 0.1)
		10: # catlagi altinla onarilir
			var k := _prop("characters/kem_iyi", KEM.size.x, c)
			k.modulate.a = 0.0
			t.tween_callback(func() -> void:
				Sfx.play("make", 0.0)
				shards.burst(c, Color("ffcf4a"), 60, 2.0))
			t.tween_property(k, "modulate:a", 1.0, 0.5)
			t.parallel().tween_property(kem, "modulate:a", 0.0, 0.5)
			t.tween_property(k, "scale", Vector2.ONE * 1.1, 0.14)
			t.tween_property(k, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_:
			t.tween_property(kem, "rotation", 0.5, 0.4).set_trans(Tween.TRANS_BACK)
			t.parallel().tween_property(kem, "modulate", Color(0.7, 0.7, 0.75), 0.4)
