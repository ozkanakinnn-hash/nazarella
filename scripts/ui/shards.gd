class_name Shards
extends Node2D
## Cam kiriklari: tek dugumde yuzlerce parca (telefonda hafif)

const COLORS := [Color("2f6bff"), Color("ff3350"), Color("ffb020"), Color("22b45f"), Color("a24dff"), Color("18c2c8")]
var tex: Texture2D = preload("res://assets/fx/shard.webp")
var bits: Array = []


func burst(at: Vector2, color: Color, n := 6, power := 1.0) -> void:
	if bits.size() > 360: n = 2
	for i in n:
		var a := randf() * TAU
		var v := Vector2(cos(a), sin(a)) * randf_range(120, 420) * power
		v.y -= 160.0 * power
		bits.append({"p": at + v * 0.03, "v": v, "r": randf() * TAU, "w": randf_range(-9, 9), "s": randf_range(0.28, 0.62), "l": 1.0, "d": randf_range(1.5, 2.4), "c": color.lerp(Color.WHITE, randf() * 0.35)})
	set_process(true)


func _process(dt: float) -> void:
	for b in bits:
		b.v.y += 1500.0 * dt
		b.p += b.v * dt
		b.r += b.w * dt
		b.l -= b.d * dt
	bits = bits.filter(func(b): return b.l > 0.0)
	queue_redraw()
	if bits.is_empty(): set_process(false)


func _draw() -> void:
	for b in bits:
		draw_set_transform(b.p, b.r, Vector2.ONE * b.s)
		var c: Color = b.c
		c.a = minf(1.0, b.l * 2.0)
		draw_texture(tex, Vector2(-24, -24), c)
