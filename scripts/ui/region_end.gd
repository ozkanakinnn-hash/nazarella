class_name RegionEnd
extends Control
## On bolum bitince: koy renklenir, Kem Goz'un plani elinde patlar

signal done


func build(_top: float) -> RegionEnd:
	var vp := Main.view_size
	var bg := Ui.image("places/bg_nazarkoy", 1268)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = Vector2(maxf(1268, vp.x), maxf(1688, vp.y))
	bg.position = (vp - bg.size) / 2
	bg.material = Ui.gray_material()
	add_child(bg)
	Ui.set_fade(bg, 0.7)
	var stage := Control.new()
	stage.size = Ui.SIZE
	stage.position = Vector2((vp.x - 780) / 2, maxf(0, (vp.y - 1688) / 2))
	add_child(stage)
	var shards := Shards.new()
	shards.z_index = 10
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", Ui.box(Color.WHITE, 60, 8))
	Ui.put(stage, pill, 40, 130, 700, 120)
	Ui.put(pill, Ui.label(Texts.t("region_done"), 54, Ui.INK, true), 0, 8, 700, 116)
	var kem := Ui.image("characters/kem", 330)
	Ui.put(stage, kem, 225, 470)
	var cat := Cat.new().setup(330)
	Ui.put(stage, cat, 30, 700)
	cat.mood("happy", 60)
	Ui.put(stage, Ui.image("characters/ela", 380), 390, 712)
	var bub := Panel.new()
	var sb := Ui.box(Color.WHITE, 40)
	sb.corner_radius_bottom_right = 8
	bub.add_theme_stylebox_override("panel", sb)
	Ui.put(stage, bub, 60, 318, 440, 150)
	Ui.put(bub, Ui.wrap(Ui.label(Texts.t("region_kem"), 35), 390), 25, 0, 390, 150)
	bub.modulate.a = 0.0
	var card := Ui.card(700, 520)
	Ui.put(stage, card, 40, 1110, 700, 520)
	Ui.put(card, Ui.wrap(Ui.label(Texts.t("region_text"), 38, Ui.INK), 610), 45, 28, 610, 170)
	Ui.put(card, Ui.label(Texts.t("region_gift"), 32, Ui.MUTED), 60, 230, 200, 80)
	var x := 250.0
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
	if not Save.d.region1:
		Save.d.region1 = true
		Save.d.hammer += 2
		Save.d.shuffle += 1
		Save.d.coins += 100
		Save.store()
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
		t.tween_callback(func() -> void: Sfx.play("kem", -7.0))
		t.tween_property(bub, "modulate:a", 1.0, 0.2)
		t.parallel().tween_property(kem, "rotation", 0.5, 0.4).set_trans(Tween.TRANS_BACK)
		t.parallel().tween_property(kem, "modulate", Color(0.7, 0.7, 0.75), 0.4))
	return self
