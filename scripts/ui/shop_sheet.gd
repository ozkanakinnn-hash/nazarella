class_name ShopSheet
extends RefCounted
## Jeton dukkani karti. Fiyatlari App Store verir (Shop.price).

static func open(host: Control, on_change := Callable()) -> Sheet:
	var shelf: Array = Shop.shelf()
	var s := Sheet.open(host, 262 + 164 * shelf.size() + 92)
	s.name = "ShopSheet"
	s.corner_close(s.close)
	s.title(Texts.t("shop"), 46, 52)
	var have := Ui.label("", 34, Ui.MUTED)
	Ui.put(s.card, have, 60, 128, s.card.size.x - 120, 50)
	var note := Ui.wrap(Ui.label(Texts.t("shop_note"), 26, Ui.MUTED), s.card.size.x - 90)
	Ui.put(s.card, note, 45, s.card.size.y - 116, s.card.size.x - 90, 80)
	var count := func() -> void: have.text = Texts.t("shop_have") % Texts.num(Save.d.coins)
	count.call()
	var y := 200.0
	var rows := {}
	for id in shelf:
		rows[id] = _row(s, id, y)
		y += 164
	var busy := func(on: bool) -> void:
		for id in rows:
			rows[id].disabled = on
			rows[id].modulate.a = 0.5 if on else 1.0
	for id in rows:
		rows[id].pressed.connect(func() -> void:
			if Shop.buy(id):
				busy.call(true)
				note.text = Texts.t("shop_wait"))
	var changed := func() -> void:
		count.call()
		if on_change.is_valid(): on_change.call()
	var finished := func(state: String) -> void:
		busy.call(false)
		note.text = Texts.t("shop_" + state)
		note.add_theme_color_override("font_color", Ui.RED if state == "error" else Ui.INK)
		if state == "ok":
			Sfx.play("coin")
			Sfx.buzz(30)
			if Save.d.starter and rows.has("akin.ai7.baslangic"):
				rows["akin.ai7.baslangic"].disabled = true
				rows["akin.ai7.baslangic"].modulate.a = 0.35
	Shop.changed.connect(changed)
	Shop.finished.connect(finished)
	s.tree_exiting.connect(func() -> void:
		Shop.changed.disconnect(changed)
		Shop.finished.disconnect(finished))
	return s


static func _row(s: Sheet, id: String, y: float) -> PushButton:
	var pack: Dictionary = Shop.PACKS[id]
	var row := Panel.new()
	row.add_theme_stylebox_override("panel", Ui.box(Color("fff3d6") if pack.get("once", false) else Color("e6ecf5"), 40))
	Ui.put(s.card, row, 40, y, s.card.size.x - 80, 148)
	var n := clampi(ceili(log(pack.coins / 100.0) / log(3.0)), 1, 4)
	for i in n:
		var c := _icon("coin", 64)
		Ui.put(row, c, 18 + i * 16, 64 - i * 14, 64, 64)
	Ui.put(row, Ui.label(Texts.num(pack.coins), 48, Ui.INK, true, HORIZONTAL_ALIGNMENT_LEFT), 150, 14 if pack.has("hammer") else 38, 210, 72)
	if pack.get("once", false):
		var tag := Ui.label(Texts.t("shop_once"), 24, Color.WHITE, true)
		tag.add_theme_stylebox_override("normal", Ui.box(Ui.COBALT, 20))
		Ui.put(row, tag, 18, -16, 170, 40)
	if pack.has("hammer"):
		Ui.put(row, _icon("hammer", 46), 150, 88, 46, 46)
		Ui.put(row, Ui.label("+%d" % pack.hammer, 32, Ui.INK, true, HORIZONTAL_ALIGNMENT_LEFT), 200, 88, 60, 48)
		Ui.put(row, _icon("shuffle", 46), 262, 88, 46, 46)
		Ui.put(row, Ui.label("+%d" % pack.shuffle, 32, Ui.INK, true, HORIZONTAL_ALIGNMENT_LEFT), 312, 88, 60, 48)
	var b := Ui.button(Shop.price(id), 196, 100, Ui.AMBER, Ui.AMBER_D, Ui.INK, 36)
	Ui.fit(b.text_label, 170)
	b.name = "Buy" + str(pack.coins)
	Ui.put(row, b, row.size.x - 216, 26)
	return b


static func _icon(what: String, w: float) -> TextureRect:
	var i := TextureRect.new()
	i.texture = load("res://assets/icons/%s.svg" % what)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.size = Vector2(w, w)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i
