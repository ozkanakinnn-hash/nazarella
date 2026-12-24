class_name Sheet
extends Control
## Ekranin ortasinda acilan kart

signal closed
var card: Panel
var dim: ColorRect


static func open(host: Control, h: float, w := 660.0) -> Sheet:
	var s := Sheet.new()
	s.z_index = 60 # taslarin ve ucan boncuklarin ustunde
	host.add_child(s)
	s.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	s.dim = ColorRect.new()
	s.dim.color = Color(0.086, 0.133, 0.294, 0.62)
	s.add_child(s.dim)
	s.dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	s.card = Ui.card(w, h)
	s.add_child(s.card)
	s.card.position = (host.get_viewport_rect().size - s.card.size) / 2
	s.dim.modulate.a = 0.0
	s.card.scale = Vector2.ONE * 0.8
	s.card.modulate.a = 0.0
	var t := s.create_tween().set_parallel()
	t.tween_property(s.dim, "modulate:a", 1.0, 0.18)
	t.tween_property(s.card, "modulate:a", 1.0, 0.12)
	t.tween_property(s.card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return s


func close() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var t := create_tween().set_parallel()
	t.tween_property(self, "modulate:a", 0.0, 0.14)
	t.chain().tween_callback(queue_free)
	closed.emit()


func title(text: String, y: float, size_ := 60) -> Label:
	var l := Ui.wrap(Ui.label(text, size_, Ui.INK, true), card.size.x - 80)
	Ui.put(card, l, 40, y, card.size.x - 80, 80)
	return l


func body(text: String, y: float, h := 100.0) -> Label:
	var l := Ui.wrap(Ui.label(text, 34, Ui.MUTED), card.size.x - 110)
	Ui.put(card, l, 55, y, card.size.x - 110, h)
	return l


func action(text: String, y: float, cb: Callable, main := true) -> PushButton:
	var b := Ui.button(text, card.size.x - 100, 120 if main else 104, Ui.AMBER if main else Color("e6ecf5"), Ui.AMBER_D if main else Ui.SHADE, Ui.INK, 44 if main else 38)
	Ui.put(card, b, 50, y)
	b.pressed.connect(cb)
	return b


func corner_close(cb: Callable) -> void:
	var b := Ui.button("", 88, 92, Color("e6ecf5"), Ui.SHADE)
	b.icon2("close", 48)
	Ui.put(card, b, card.size.x - 112, 24)
	b.pressed.connect(cb)


## Ses / muzik / titresim / dil anahtari
func toggle(key: String, y: float, on_change := Callable()) -> void:
	var l := Ui.label(Texts.t(key), 38, Ui.INK, false, HORIZONTAL_ALIGNMENT_LEFT)
	Ui.put(card, l, 60, y, 260, 88)
	var val := func() -> String:
		return Texts.t("lang_name") if key == "language" else Texts.t("on" if Save.d[key] else "off")
	var b := Ui.button(val.call(), 230, 92, Color.WHITE, Ui.SHADE, Ui.COBALT, 34)
	Ui.put(card, b, card.size.x - 290, y)
	b.pressed.connect(func() -> void:
		if key == "language":
			Texts.lang = 1 - Texts.lang
			Save.put("lang", Texts.lang)
		else:
			Save.put(key, not Save.d[key])
			Sfx.apply()
		b.text_label.text = val.call()
		b.text_label.add_theme_color_override("font_color", Ui.COBALT if key == "language" or Save.d[key] else Ui.MUTED)
		if on_change.is_valid(): on_change.call())
	if key != "language" and not Save.d[key]: b.text_label.add_theme_color_override("font_color", Ui.MUTED)
