class_name Story
extends Control
## Giris hikayesi: dokununca ilerleyen bes sahne

signal done
const SKY := [Color("bfe0f7"), Color("cfe6f5"), Color("cdd3dc"), Color("aab2c2"), Color("ffe2a6")]
var stage: Control
var bg: ColorRect
var step := -1
var scene: Control
var caption: Label
var cap_card: Panel
var dots: Array[Panel] = []
var _lock := false


func build(top: float) -> Story:
	var vp := Main.view_size
	bg = ColorRect.new()
	bg.color = SKY[0]
	add_child(bg)
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	stage = Control.new()
	stage.size = Ui.SIZE
	stage.position = Vector2((vp.x - 780) / 2, maxf(0, (vp.y - 1688) / 2))
	stage.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(stage)
	cap_card = Ui.card(700, 250, 48)
	cap_card.mouse_filter = MOUSE_FILTER_IGNORE
	Ui.put(stage, cap_card, 40, 1180, 700, 250)
	caption = Ui.wrap(Ui.label("", 42, Ui.INK), 610)
	Ui.put(cap_card, caption, 45, 0, 610, 216)
	var skip := Ui.button(Texts.t("skip"), 170, 92, Color.WHITE, Ui.SHADE, Ui.INK, 36)
	skip.name = "Skip"
	Ui.put(stage, skip, 578, 108 + clampf(top - 96.0, 0, 26))
	skip.pressed.connect(_finish)
	var nx := Ui.button(Texts.t("next"), 420, 124)
	nx.name = "Next"
	Ui.put(stage, nx, 180, 1476)
	nx.pressed.connect(advance)
	for i in 5:
		var d := Panel.new()
		d.mouse_filter = MOUSE_FILTER_IGNORE
		Ui.put(stage, d, 304 + i * 36, 1390, 18, 18)
		dots.append(d)
	advance()
	return self


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed: advance()


func _finish() -> void:
	if _lock: return
	_lock = true
	done.emit()


func advance() -> void:
	if _lock: return
	step += 1
	if step >= 5:
		_finish()
		return
	if scene: scene.queue_free()
	scene = Control.new()
	scene.size = Vector2(780, 1130)
	scene.mouse_filter = MOUSE_FILTER_IGNORE
	stage.add_child(scene)
	stage.move_child(scene, 0)
	create_tween().tween_property(bg, "color", SKY[step], 0.3)
	for i in 5: dots[i].add_theme_stylebox_override("panel", Ui.box(Ui.COBALT if i == step else Color("cfd8e6"), 10))
	caption.text = Texts.t(["s1", "s2", "s3", "s4b", "s5"][step])
	cap_card.scale = Vector2.ONE * 0.94
	cap_card.create_tween().tween_property(cap_card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	call("_scene%d" % (step + 1))


func _pop(n: Control, x: float, y: float, delay := 0.0) -> Control:
	scene.add_child(n)
	n.position = Vector2(x, y)
	n.scale = Vector2.ZERO
	var t := n.create_tween()
	t.tween_interval(delay + 0.01)
	t.tween_property(n, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return n


func _bubble(key: String, x: float, y: float, w: float, delay: float, left := true, sound := "meow_short") -> void:
	var fs := 38
	var h := Ui.font().get_multiline_string_size(Texts.t(key), HORIZONTAL_ALIGNMENT_LEFT, w - 64, fs).y + 48
	var p := Panel.new()
	var b := Ui.box(Color.WHITE, 40)
	if left: b.corner_radius_bottom_left = 8
	else: b.corner_radius_bottom_right = 8
	p.add_theme_stylebox_override("panel", b)
	p.size = Vector2(w, h)
	p.pivot_offset = Vector2(0 if left else w, h)
	Ui.put(p, Ui.wrap(Ui.label(Texts.t(key), fs), w - 64), 32, 0, w - 64, h)
	_pop(p, x, y - h, delay)
	get_tree().create_timer(delay).timeout.connect(func() -> void: Sfx.play(sound, -6.0)) if is_inside_tree() else null


## Yarim daire kolye: n boncuk
func _necklace(c: Vector2, rx: float, ry: float, n: int, gray := false) -> Control:
	var k := Control.new()
	k.size = Vector2(780, 700)
	var pts := PackedVector2Array()
	for i in 41:
		var a := PI * i / 40.0
		pts.append(c + Vector2(-cos(a) * rx, sin(a) * ry))
	k.draw.connect(func() -> void: k.draw_polyline(pts, Ui.RED, 11, true))
	for i in n:
		var a := PI * (i + 0.5) / n
		var im := Ui.image("beads/" + Board.KINDS[i % 5], 104)
		k.add_child(im)
		im.position = c + Vector2(-cos(a) * rx, sin(a) * ry) - Vector2(52, 50)
		if gray:
			im.material = Ui.gray_material()
			Ui.set_fade(im, 1.0)
	return k


func _scene1() -> void:
	_pop(Ui.image("characters/ela", 560), 110, 600, 0.1)
	var n := _necklace(Vector2(390, 260), 290, 230, 11)
	n.pivot_offset = Vector2(390, 200)
	_pop(n, 0, 0, 0.3)
	var glow := n.create_tween().set_loops(8)
	glow.tween_property(n, "rotation", 0.025, 0.8).set_trans(Tween.TRANS_SINE)
	glow.tween_property(n, "rotation", -0.025, 0.8).set_trans(Tween.TRANS_SINE)


func _scene2() -> void:
	var n := _necklace(Vector2(390, 250), 280, 170, 10)
	_pop(n, 0, 0)
	n.pivot_offset = Vector2(390, 250)
	var cat := Ui.image("characters/cat", 480)
	_pop(cat, 190, 500, 0.1)
	var t := cat.create_tween()
	t.tween_interval(0.9)
	t.tween_property(cat, "position:y", 330.0, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func() -> void:
		Sfx.play("rip")
		cat.texture = load("res://assets/characters/cat_shock.webp")
		for c in n.get_children():
			var to := Vector2(randf_range(-500, 1200), randf_range(-400, 1300))
			var q := c.create_tween().set_parallel()
			q.tween_property(c, "position", to, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			q.tween_property(c, "rotation", randf_range(-6, 6), 0.9)
			q.tween_property(c, "modulate:a", 0.0, 0.3).set_delay(0.6)
		n.self_modulate.a = 0.0)
	t.tween_property(cat, "position:y", 500.0, 0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_interval(0.9)
	t.tween_callback(func() -> void: cat.texture = load("res://assets/characters/cat_sly.webp"))
	_bubble("s2b", 300, 420, 430, 2.3)


func _scene3() -> void:
	var a := Ui.image("places/nazarkoy", 480)
	var b := Ui.image("places/efes", 430)
	_pop(a, 20, 240)
	_pop(b, 330, 610, 0.15)
	for x in [a, b]:
		x.material = Ui.gray_material()
		Ui.set_fade(x, 0.0)
		var t: Tween = x.create_tween()
		t.tween_interval(0.7)
		t.tween_method(func(v: float) -> void: (x.material as ShaderMaterial).set_shader_parameter("fade", v), 0.0, 1.0, 1.4)
	for i in 14:
		var im := Ui.image("beads/" + Board.KINDS[i % 5], 74)
		scene.add_child(im)
		im.position = Vector2(randf_range(0, 700), -120)
		var t := im.create_tween()
		t.tween_interval(i * 0.09)
		t.tween_property(im, "position", Vector2(im.position.x + randf_range(-120, 120), 1250), 1.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.parallel().tween_property(im, "rotation", randf_range(-7, 7), 1.1)


func _scene4() -> void:
	var k := Ui.image("characters/kem", 560)
	_pop(k, 110, 520, 0.1)
	var t := k.create_tween().set_loops(20)
	t.tween_property(k, "rotation", 0.07, 0.16)
	t.tween_property(k, "rotation", -0.07, 0.16)
	_bubble("s4", 90, 480, 620, 0.6, true, "kem")


func _scene5() -> void:
	var ela := Ui.image("characters/ela", 520)
	ela.flip_h = true
	_pop(ela, 0, 640, 0.05)
	_pop(Ui.image("characters/cat", 330), 430, 770, 0.3)
	_bubble("s5a", 60, 560, 560, 0.5, true, "tap")
	_bubble("s5b", 410, 740, 330, 1.5, false)
