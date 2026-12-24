class_name PushButton
extends Control
## Oyunun dugmesi: beyaz ya da renkli yuz, altinda kalin kenar, basinca iner.

signal pressed
var face: Panel
var base: Panel
var text_label: Label
var badge: Label
var depth := 10.0
var disabled := false
var _down := false


func setup(text: String, w: float, h: float, bg: Color, shade: Color, fg: Color, fs: int) -> PushButton:
	size = Vector2(w, h)
	custom_minimum_size = size
	pivot_offset = size / 2
	var r := int(minf(h / 2, 44))
	base = Panel.new()
	base.add_theme_stylebox_override("panel", Ui.box(shade, r))
	base.mouse_filter = MOUSE_FILTER_IGNORE
	Ui.put(self, base, 0, depth, w, h - depth)
	face = Panel.new()
	face.add_theme_stylebox_override("panel", Ui.box(bg, r))
	face.mouse_filter = MOUSE_FILTER_IGNORE
	Ui.put(self, face, 0, 0, w, h - depth)
	text_label = Ui.label(text, fs, fg, true)
	Ui.put(face, text_label, 0, 4, w, h - depth)
	return self


## assets/icons icinden simge; top: yazinin ustunde
func icon2(name_: String, w: float, top := false) -> PushButton:
	var i := TextureRect.new()
	i.texture = load("res://assets/icons/%s.svg" % name_)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.size = Vector2(w, w)
	i.mouse_filter = MOUSE_FILTER_IGNORE
	face.add_child(i)
	i.position = Vector2((size.x - w) / 2, 14.0 if top else (size.y - depth - w) / 2)
	if top:
		text_label.position.y = size.y - depth - 54
		text_label.size.y = 44
	return self


## Simgeyi sola cevirir
func flip() -> void:
	(face.get_child(face.get_child_count() - 1) as TextureRect).flip_h = true


func set_badge(text: String, wide := false) -> void:
	if badge == null:
		badge = Ui.label(text, 30, Color.WHITE, true)
		badge.add_theme_stylebox_override("normal", Ui.box(Ui.COBALT, 28))
		add_child(badge)
	badge.text = text
	var w := 96.0 if wide else 56.0
	badge.size = Vector2(w, 56)
	badge.position = Vector2(size.x - w + 10, -16)


func set_bg(c: Color) -> void:
	(face.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = c


func _gui_input(e: InputEvent) -> void:
	if disabled or not (e is InputEventMouseButton) or e.button_index != MOUSE_BUTTON_LEFT: return
	if e.pressed:
		_down = true
		face.position.y = depth - 2
	elif _down:
		_down = false
		create_tween().tween_property(face, "position:y", 0.0, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if Rect2(Vector2(-20, -20), size + Vector2(40, 40)).has_point(e.position):
			Sfx.play("tap")
			Sfx.buzz(8)
			pressed.emit()
	accept_event()
