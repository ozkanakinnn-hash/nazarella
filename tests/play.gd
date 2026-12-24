extends SceneTree
## Uctan uca: oyunu gercek dokunma olaylariyla oynar, goruntu alir.
## xvfb-run godot -s tests/play.gd --resolution 780x1688 -- <klasor> [bolumler]
var out := ""
var save: Node
var main: Control
var errors := 0
var a_seed := "1"


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 else "/tmp"
	_go.call_deferred(a)


func _go(a: PackedStringArray) -> void:
	await process_frame
	save = root.get_node("Save")
	root.get_node("Texts").lang = 1 if a.has("en") else 0
	save.d.merge({"level": 1, "coins": 100, "hammer": 3, "shuffle": 2, "story": false, "region1": false, "lang": 1 if a.has("en") else 0, "fails": {}}, true)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(0.6)
	var mode := a[1] if a.size() > 1 else "tur"
	if mode == "tur": await tour()
	elif mode == "ek": await extras()
	elif mode == "boy": await sizes(a[2])
	elif mode == "film":
		a_seed = a[2]
		await film()
	else: await levels(mode.split(","))
	print("SON hata=", errors)
	quit(1 if errors > 0 else 0)


func wait(t: float) -> void:
	await create_timer(t).timeout


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])


func touch(p: Vector2, to := Vector2.INF) -> void:
	var s := Vector2(root.size) / root.get_visible_rect().size
	var ev := func(pos: Vector2, down: bool) -> void:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		e.position = pos * s
		e.global_position = pos * s
		Input.parse_input_event(e)
	ev.call(p, true)
	await process_frame
	if to != Vector2.INF:
		for i in 3:
			var m := InputEventMouseMotion.new()
			m.position = p.lerp(to, (i + 1) / 3.0) * s
			m.global_position = m.position
			m.button_mask = MOUSE_BUTTON_MASK_LEFT
			Input.parse_input_event(m)
			await process_frame
	ev.call(to if to != Vector2.INF else p, false)
	await process_frame
	await process_frame


func find(name: String, n: Node = null) -> Node:
	return main.find_child(name, true, false)


func click(name: String) -> void:
	var c: Control = find(name)
	if c == null:
		errors += 1
		print("HATA bulunamadi: ", name)
		return
	await touch(c.get_global_rect().get_center())


## Karttaki n. dugme
func click_in(sheet: String, text: String) -> void:
	var s := find(sheet)
	if s == null:
		errors += 1
		print("HATA kart yok: ", sheet)
		return
	for b in s.find_children("*", "Control", true, false):
		if b.has_method("set_badge") and (b.text_label.text as String).begins_with(text):
			await touch(b.get_global_rect().get_center())
			return
	errors += 1
	print("HATA dugme yok: ", text)


func swipe(v: Control, a: int, b: int) -> void:
	var G := 100.0
	var p := func(i: int) -> Vector2: return v.global_position + Vector2((i % 7 + 0.5) * G, (i / 7 + 0.5) * G)
	await touch(p.call(a), p.call(b))


func settle(v: Control) -> void:
	var t := 0.0
	await wait(0.05)
	while is_instance_valid(v) and v.busy and t < 25.0:
		await wait(0.05)
		t += 0.05
	if t >= 25.0:
		errors += 1
		print("HATA takildi")


## Bolumu parmakla oynar; bitince kart gorunur
func play_level(id: int, shots := false) -> String:
	var v: Control = find("BoardView")
	var guard := 0
	while v.board.over == "" and guard < 60:
		guard += 1
		var b = v.board
		var power := -1
		for i in 56:
			if b.power[i] != 0: power = i
		var m: Array = b.find_move()
		var before: int = b.moves
		if power >= 0 and (guard % 2 == 0 or m.is_empty()):
			await touch(v.global_position + Vector2((power % 7 + 0.5) * 100, (power / 7 + 0.5) * 100))
			if shots and guard < 8:
				await wait(0.1)
				await shot("b%02d_guc" % id)
		else: await swipe(v, m[0], m[1])
		if b.moves != before - 1 and b.over == "":
			errors += 1
			print("HATA hamle sayilmadi, bolum ", id, " ", before, " -> ", b.moves)
		await settle(v)
		check(v, id)
		if shots and guard == 3: await shot("b%02d_orta" % id)
	return v.board.over


## Ekrandaki taslar tahtayla ayni mi
func check(v: Control, id: int) -> void:
	var b = v.board
	if v.pieces.size() != b.mask.count(1):
		errors += 1
		print("HATA tas sayisi ", id, " ", v.pieces.size())
	for i in 56:
		if b.mask[i] == 0: continue
		var s: Sprite2D = v.pieces.get(b.ids[i])
		if s == null or s.position.distance_to(Vector2((i % 7 + 0.5) * 100, (i / 7 + 0.5) * 100)) > 6.0:
			errors += 1
			print("HATA yer kaymis ", id, " ", i)
			return
		var want: String = v.TEX[b.power[i]] if b.power[i] else b.KINDS[b.kind[i]]
		if not s.texture.resource_path.ends_with(want + ".webp"):
			errors += 1
			print("HATA resim farkli ", id, " ", i, " ", want)
			return


func tour() -> void:
	await wait(0.9)
	await shot("01_hikaye1")
	await click("Next")
	await wait(3.0)
	await shot("02_hikaye2")
	await click("Next")
	await wait(1.4)
	await shot("03_hikaye3")
	await click("Next")
	await wait(1.3)
	await shot("04_hikaye4")
	await click("Next")
	await wait(2.2)
	await shot("05_hikaye5")
	await click("Next")
	await wait(2.6)
	await shot("06_bolum1")
	print("bolum1 ", await play_level(1, true))
	await wait(2.2)
	await shot("07_kazandi")
	await click_in("WinSheet", "Devam" if save.d.lang == 0 else "Continue")
	await wait(1.0)
	await shot("08_harita")
	if save.d.level != 2: errors += 1
	await click("Play")
	await wait(0.6)
	await shot("09_hedef")
	await click_in("LevelSheet", "Başla" if save.d.lang == 0 else "Start")
	await wait(1.0)
	await shot("10_bolum2")
	# mola karti
	await click("Pause")
	await wait(0.5)
	await shot("11_mola")
	await click_in("PauseSheet", "Haritaya" if save.d.lang == 0 else "Back")
	await wait(0.8)
	await click("Gear")
	await wait(0.5)
	await shot("12_ayarlar")


## Kaybetme, +5 hamle, ipucu eli, satin alma karti
func extras() -> void:
	save.d.story = true
	main.start_level(1)
	await wait(3.6)
	if not find("BoardView").hand.visible: errors += 1; print("HATA ipucu eli yok")
	await shot("30_ipucu")
	save.d.level = 7
	main.start_level(7)
	await wait(0.8)
	var v: Control = find("BoardView")
	# gecersiz kaydirma: hamle dusmez
	var bad := -1
	for i in 40:
		if i % 7 < 6 and v.board.power[i] == 0 and v.board.power[i + 1] == 0 and not v.board.legal_moves().any(func(m): return m[0] == i and m[1] == i + 1):
			bad = i
			break
	await swipe(v, bad, bad + 1)
	await settle(v)
	if v.board.moves != 15: errors += 1; print("HATA gecersiz hamle sayildi")
	check(v, 7)
	await shot("31_olmadi")
	v.board.moves = 1
	var m: Array = v.board.find_move()
	await swipe(v, m[0], m[1])
	await settle(v)
	await wait(1.4)
	await shot("32_kaybetti")
	await click_in("LoseSheet", "+5")
	await wait(0.6)
	if v.board.moves != 5 or save.d.coins != 40: errors += 1; print("HATA devam ", v.board.moves, " ", save.d.coins)
	m = v.board.find_move()
	await swipe(v, m[0], m[1])
	await settle(v)
	if v.board.moves != 4: errors += 1; print("HATA devamdan sonra oynanmiyor")
	save.d.hammer = 0
	save.d.coins = 80
	main.screen._badges()
	await touch(main.screen.ham.get_global_rect().get_center())
	await wait(0.5)
	await shot("33_cekic_al")
	await click_in("Offer", "Al" if save.d.lang == 0 else "Get")
	await wait(0.4)
	if save.d.hammer != 1 or save.d.coins != 30: errors += 1; print("HATA satin alma ", save.d.hammer, " ", save.d.coins)
	v.board.moves = 1
	m = v.board.find_move()
	await swipe(v, m[0], m[1])
	await settle(v)
	await wait(1.4)
	await shot("34_kaybetti_jetonsuz")
	await click_in("LoseSheet", "Yeniden" if save.d.lang == 0 else "Try")
	await wait(1.0)
	if find("BoardView").board.moves != 15: errors += 1; print("HATA yeniden baslamadi")


func sizes(tag: String) -> void:
	await wait(0.6)
	await shot("boy_%s_1" % tag)
	save.d.story = true
	save.d.level = 7
	main.show_map(false)
	await wait(0.6)
	await shot("boy_%s_2" % tag)
	main.start_level(7)
	await wait(0.9)
	await shot("boy_%s_3" % tag)
	main.screen.open_pause()
	await wait(0.6)
	await shot("boy_%s_4" % tag)


## Tanitim kaydi: godot --write-movie dosya.avi --fixed-fps 30 ...
func film() -> void:
	save.d.story = true
	seed(int(a_seed))
	save.d.level = 7
	main.start_level(7)
	await wait(1.6)
	print("film ", a_seed, " ", await play_level(7))
	await wait(3.0)
	save.d.level = 11
	main.show_region()
	await wait(4.5)


func levels(list: PackedStringArray) -> void:
	save.d.story = true
	for x in list:
		var id := int(x)
		save.d.level = id
		main.start_level(id)
		await wait(1.0)
		await shot("b%02d_bas" % id)
		var v: Control = find("BoardView")
		# cekic
		await touch(main.screen.ham.get_global_rect().get_center())
		await touch(v.global_position + Vector2(350, 350))
		await wait(0.4)
		await settle(v)
		if save.d.hammer != 2: 
			errors += 1
			print("HATA cekic ", save.d.hammer)
		save.d.hammer = 3
		await touch(main.screen.shuf.get_global_rect().get_center())
		await settle(v)
		save.d.shuffle = 2
		check(v, id)
		var r := await play_level(id, true)
		print("bolum %d %s hamle %d" % [id, r, v.board.moves])
		await wait(2.0)
		await shot("b%02d_son_%s" % [id, r])
		if r == "lose":
			await click_in("LoseSheet", "+5")
			await wait(0.6)
			if v.board.moves != 5:
				errors += 1
				print("HATA +5 hamle ", v.board.moves)
			save.d.coins = 100
			print("  devam: ", await play_level(id))
			await wait(1.4)
		if id == 10:
			save.d.level = 11
			main.show_region()
			await wait(3.4)
			await shot("20_koy_bitti")
			await click("Done")
			await wait(1.0)
			await shot("21_harita_son")
