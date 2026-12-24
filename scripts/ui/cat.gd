class_name Cat
extends Control
## Boncuk: konusan, nefes alan, yuz degistiren kedi

var img: TextureRect
var bubble: Panel
var text: Label
var _mood_until := 0
var _w: float


func setup(w: float, bubble_rect := Rect2()) -> Cat:
	_w = w
	mouse_filter = MOUSE_FILTER_IGNORE
	img = Ui.image("characters/cat", w)
	img.pivot_offset = Vector2(w / 2, img.size.y)
	add_child(img)
	size = img.size
	var t := create_tween().set_loops()
	t.tween_property(img, "scale", Vector2(1.012, 0.985), 1.1).set_trans(Tween.TRANS_SINE)
	t.tween_property(img, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_SINE)
	if bubble_rect.size.x > 0:
		bubble = Panel.new()
		var b := Ui.box(Color.WHITE, 36)
		b.corner_radius_bottom_left = 8
		bubble.add_theme_stylebox_override("panel", b)
		bubble.mouse_filter = MOUSE_FILTER_IGNORE
		Ui.put(self, bubble, bubble_rect.position.x, bubble_rect.position.y, bubble_rect.size.x, bubble_rect.size.y)
		bubble.pivot_offset = Vector2(0, bubble_rect.size.y)
		text = Ui.wrap(Ui.label("", 29, Ui.INK, false, HORIZONTAL_ALIGNMENT_LEFT), bubble_rect.size.x - 48)
		text.add_theme_constant_override("line_spacing", -2)
		Ui.put(bubble, text, 26, 0, bubble_rect.size.x - 48, bubble_rect.size.y)
	return self


func mood(m: String, secs := 1.6) -> void:
	img.texture = load("res://assets/characters/%s.webp" % ("cat" if m == "" else "cat_" + m))
	_mood_until = Time.get_ticks_msec() + int(secs * 1000) if m != "" else 0


func say(line: String, m := "", secs := 2.2) -> void:
	mood(m, secs)
	if bubble == null: return
	text.text = line
	text.add_theme_font_size_override("font_size", 29)
	for s in [29, 27, 25, 23]:
		text.add_theme_font_size_override("font_size", s)
		if Ui.font().get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, text.custom_minimum_size.x, s).y <= bubble.size.y - 18: break
	bubble.scale = Vector2.ONE * 0.7
	bubble.create_tween().tween_property(bubble, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hop() -> void:
	var t := create_tween()
	t.tween_property(img, "position:y", -34.0, 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_property(img, "position:y", 0.0, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func _process(_dt: float) -> void:
	if _mood_until > 0 and Time.get_ticks_msec() > _mood_until: mood("")
