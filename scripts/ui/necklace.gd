class_name Necklace
extends Control
## Ustteki kirmizi ip: hedef doldukca soluk boncuklar renklenir

var slots: Array = []   # {node, kind, share, on}
var _w := 0.0


func setup(goals: Dictionary, w: float) -> void:
	_w = w
	size = Vector2(w, 130)
	mouse_filter = MOUSE_FILTER_IGNORE
	var kinds := goals.keys().filter(func(k): return Board.KINDS.has(k))
	if kinds.is_empty(): kinds = ["nazar"]
	var n := maxi(3, int(w / 48.0))
	var each := {}
	for k in kinds: each[k] = 0
	for i in n: each[kinds[i % kinds.size()]] += 1
	var seen := {}
	for i in n:
		var k: String = kinds[i % kinds.size()]
		seen[k] = seen.get(k, 0) + 1
		var img := Ui.image("beads/" + k, 62)
		add_child(img)
		img.position = _at((i + 0.62) / n) - Vector2(31, 30)
		img.material = Ui.gray_material()
		Ui.set_fade(img, 1.0)
		img.modulate = Color(1.25, 1.25, 1.3, 0.85)
		slots.append({"node": img, "kind": k, "share": float(seen[k]) / each[k], "on": false})


func _at(u: float) -> Vector2:
	var a := Vector2(-16, 10)
	var b := Vector2(_w * 0.5, 138)
	var c := Vector2(_w + 10, 46)
	return a.lerp(b, u).lerp(b.lerp(c, u), u)


func _draw() -> void:
	var pts := PackedVector2Array()
	for i in 41: pts.append(_at(i / 40.0))
	draw_polyline(pts, Color(0.09, 0.13, 0.29, 0.18), 10, true)
	draw_polyline(pts, Ui.RED, 8, true)


func update(goals: Dictionary, start: Dictionary) -> void:
	# boncuk hedefi yoksa kolye butun hedeflerin toplamiyla dolar
	var all_ := 0.0
	var left := 0.0
	for k in start:
		all_ += start[k]
		left += clampf(goals.get(k, 0), 0, start[k])
	for s in slots:
		var total: float = start.get(s.kind, 0)
		var done: float = 1.0 - left / maxf(1.0, all_) if total == 0 else 1.0 - goals.get(s.kind, 0) / total
		if s.on or done + 0.001 < s.share: continue
		s.on = true
		var n: TextureRect = s.node
		Ui.set_fade(n, 0.0, 0.25)
		var t := n.create_tween().set_parallel()
		t.tween_property(n, "modulate", Color.WHITE, 0.2)
		t.tween_property(n, "scale", Vector2.ONE * 1.4, 0.12)
		t.chain().tween_property(n, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
