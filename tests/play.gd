extends SceneTree
## Uctan uca: oyunu gercek dokunma olaylariyla oynar, goruntu alir.
## xvfb-run godot -s tests/play.gd --resolution 780x1688 -- <klasor> [bolumler]
var out := ""
var save: Node
var main: Control
var errors := 0
var a_seed := "1"
var jitter: RandomNumberGenerator = null # "titrek": kare suresi 0-250 ms arasinda oynar (yuk altindaki telefon)


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 else "/tmp"
	_go.call_deferred(a)


func _go(a: PackedStringArray) -> void:
	await process_frame
	save = root.get_node("Save")
	root.get_node("Texts").lang = 1 if a.has("en") else 0
	save.d.merge({"level": 1, "coins": 100, "hammer": 3, "shuffle": 2, "story": false, "region1": false, "lang": 1 if a.has("en") else 0, "fails": {}, "ends": {}, "seen": {}, "paid": [], "starter": false, "gift": ""}, true)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(0.6)
	var mode := a[1] if a.size() > 1 else "tur"
	if mode == "tur": await tour()
	elif mode == "ek": await extras()
	elif mode == "dukkan": await store_tour()
	elif mode == "urun": await products()
	elif mode == "boy": await sizes(a[2])
	elif mode == "cok": await many(int(a[2]), int(a[3]), float(a[4]))
	elif mode == "bak": await look(a[2].split(","), int(a[3]) if a.size() > 3 and a[3].is_valid_int() else 3)
	elif mode == "diyar": await regions(a[2].split(","))
	elif mode == "vitrin": await vitrin(a[2].split(","))
	elif mode == "film":
		a_seed = a[2]
		await film()
	else: await levels(mode.split(","))
	print("SON hata=", errors)
	quit(1 if errors > 0 else 0)


func _process(_dt: float) -> bool:
	if jitter: OS.delay_msec(jitter.randi_range(0, 25) if jitter.randf() < 0.9 else jitter.randi_range(25, 60))
	return false


func wait(t: float) -> void:
	await create_timer(t).timeout


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless": return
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
			if b.power[i] != 0 and b.movable(i): power = i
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
		await check(v, id)
		if shots and guard == 3: await shot("b%02d_orta" % id)
	return v.board.over


## Ekrandaki taslar tahtayla ayni mi
func check(v: Control, id: int, still := false) -> void:
	var b = v.board
	if v.pieces.size() != b.piece_count():
		errors += 1
		print("HATA tas sayisi ", id, " ", v.pieces.size(), " / ", b.piece_count())
	var wrong := ""
	for i in 56:
		var kem: bool = b.block[i] == 4
		if v.block_nodes.has(i) != (b.block[i] != 0 and (not kem or b.root[i] == i)): wrong = "engel"
		if v.lock_nodes.has(i) != (b.lock[i] > 0): wrong = "kafes"
		if v.fog_nodes.has(i) != (b.fog[i] > 0): wrong = "sis"
		if v.ash_nodes.has(i) != (b.ash[i] > 0): wrong = "kul"
		if b.block[i] == 1 and v.block_nodes.has(i) and still and v.block_nodes[i].texture.resource_path.contains("saglam") != (b.hp[i] == 2): wrong = "mermer kati"
		if b.ids[i] > 0 and still and v.pieces.has(b.ids[i]):
			var m = v.pieces[b.ids[i]].material
			if (m != null and m.get_shader_parameter("fade") > 0.5) != (b.faded[i] == 1): wrong = "soluk"
	if still:
		var t := 0.0
		while t < 2.0 and main.screen._in_air.values().any(func(x): return x > 0): # karta ucan boncuklar insin
			await wait(0.1)
			t += 0.1
		for k in main.screen.goal_labels:
			if int(b.goals[k]) != int(main.screen.shown[k]): wrong = "sayac %s (%d yerine %d, havada %d)" % [k, b.goals[k], main.screen.shown[k], main.screen._in_air.get(k, 0)]
	if wrong != "":
		errors += 1
		print("HATA ekranda ", wrong, " farkli, bolum ", id)
	for i in 56:
		if b.ids[i] == 0: continue
		var s: Sprite2D = v.pieces.get(b.ids[i])
		if s != null and still and not s.scale.is_equal_approx(Vector2.ONE * v._base(b.power[i])):
			errors += 1
			print("HATA olcek bozuk ", id, " ", i, " ", s.scale)
			return
		if s == null or s.position.distance_to(Vector2((i % 7 + 0.5) * 100, (i / 7 + 0.5) * 100)) > 6.0:
			errors += 1
			print("HATA yer kaymis ", id, " ", i)
			return
		var want: String = v.art(b.kind[i], b.power[i])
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
	for i in 5: await click("Pill")
	await wait(0.5)
	if save.d.level != 101: errors += 1; print("HATA deneme kestirmesi")
	save.d.level = 2
	main.show_map(false)
	await wait(0.5)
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
	await check(v, 7)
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


func want(cond: bool, name: String) -> void:
	if cond: return
	errors += 1
	print("HATA ", name, " jeton=", save.d.coins, " cekic=", save.d.hammer)


## App Store Connect urun gorseli: dukkan, magazadaki dolar fiyatlariyla
func products() -> void:
	save.d.story = true
	save.d.level = 7
	var shop: Node = root.get_node("Shop")
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://ios/magaza/urunler.json"))
	for p in j.urunler: shop.products[p.id].display_price = "$" + p.fiyat
	main.show_map(false)
	await wait(0.6)
	await click("Coins")
	await wait(0.8)
	await shot("urunler")


## Dukkan, gunun hediyesi, videoyla devam ve iki kat jeton: gercek dokunusla
func store_tour() -> void:
	var ads: Node = root.get_node("Ads")
	var shop: Node = root.get_node("Shop")
	var en: bool = save.d.lang == 1
	ads.fake_time = 0.4
	save.d.story = true
	save.d.level = 7
	main.show_map(false)
	await wait(0.6)
	await shot("60_harita")
	await click("Gift")
	await wait(0.6)
	await shot("61_hediye")
	await click_in("GiftSheet", "Watch" if en else "Videoyu")
	await wait(0.45)
	await shot("62_video")
	await wait(1.2)
	want(save.d.coins == 150 and save.d.hammer == 4, "gunluk hediye")
	await shot("63_hediye_alindi")
	await click_in("GiftSheet", "Close" if en else "Kapat")
	await wait(0.5)
	want(find("GiftSheet") == null and not find("Gift").visible, "hediye bir kez")
	await click("Coins")
	await wait(0.6)
	await shot("64_dukkan")
	await click("Buy1000")
	await wait(0.3)
	await shot("65_bekliyor")
	await wait(0.8)
	want(save.d.coins == 1150, "jeton paketi")
	await click("Buy500")
	await wait(1.1)
	want(save.d.coins == 1650 and save.d.hammer == 9 and save.d.shuffle == 7, "baslangic paketi")
	await shot("66_alindi")
	shop.kit.next_status = 4
	await click("Buy300")
	await wait(1.1)
	want(save.d.coins == 1650, "vazgecince jeton yok")
	await shot("67_vazgecti")
	shop.kit.next_status = 0
	save.d.coins = 10
	main.start_level(7)
	await wait(0.9)
	var v: Control = find("BoardView")
	v.board.moves = 1
	var m: Array = v.board.find_move()
	await swipe(v, m[0], m[1])
	await settle(v)
	await wait(1.4)
	await shot("68_kaybetti")
	await click_in("LoseSheet", "+5") # jeton yetmiyor: dukkan acilir
	await wait(0.6)
	want(find("ShopSheet") != null and v.board.moves == 0, "jeton yetmeyince dukkan")
	await shot("69_oyunda_dukkan")
	await click("Buy300")
	await wait(1.1)
	main.find_child("ShopSheet", true, false).close()
	await wait(0.4)
	await click_in("LoseSheet", "Watch" if en else "Video")
	await wait(1.6)
	want(v.board.moves == 5 and save.d.coins == 310 and find("LoseSheet") == null, "videoyla devam")
	v.board.moves = 1
	m = v.board.find_move()
	await swipe(v, m[0], m[1])
	await settle(v)
	await wait(1.4)
	await shot("70_ikinci_kayip")
	await click_in("LoseSheet", "+5")
	await wait(0.6)
	want(v.board.moves == 5 and save.d.coins == 250, "jetonla devam")
	# kazanma karti: iki kat
	v.board.moves = 4
	main.screen._win()
	await wait(0.8)
	await shot("71_kazandi")
	want(save.d.coins == 290, "bolum jetonu")
	await click_in("WinSheet", "Watch" if en else "Video")
	await wait(1.6)
	want(save.d.coins == 330, "iki kat jeton")
	await shot("72_iki_kat")
	# video yok: kart aciklar, odul yok
	ads.fake_fail = true
	save.d.gift = ""
	main.show_map(false)
	await wait(0.6)
	await click("Gift")
	await wait(0.5)
	await click_in("GiftSheet", "Watch" if en else "Videoyu")
	await wait(0.8)
	await shot("73_video_yok")
	want(save.d.gift == "" and save.d.coins == 330, "video yoksa odul yok")
	await click_in("VideoSheet", "Close" if en else "Kapat")
	await wait(0.5)
	want(find("VideoSheet") == null, "video karti kapanmadi")
	ads.fake_fail = false
	# reklam ve dukkan yoksa ekranlar 1.0'daki gibi
	ads.fake = false
	shop.products = {}
	shop.kit = null
	main.show_map(false)
	await wait(0.6)
	want(find("Gift") == null, "reklamsiz hediye dugmesi")
	await click("Coins")
	await wait(0.4)
	want(find("ShopSheet") == null, "dukkan yokken acildi")
	await shot("74_sade_harita")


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


## Magaza goruntuleri. "vitrin 5:3:0.7,35:1:0.6p" = bolum:tohum:ilerleme (p: guc patlarken art arda kareler), "h3" harita, "s7" diyar sonu
func vitrin(list: PackedStringArray) -> void:
	save.d.merge({"story": true, "coins": 340, "seen": {}}, true)
	for r in range(1, 11): save.d.seen[str(r)] = true
	for x in list:
		if x[0] == "h":
			save.d.level = int(x.substr(1)) * 10 - 1
			main.show_map(false)
			await wait(2.0)
			await shot("v_" + x)
			continue
		if x[0] == "s":
			save.d.level = int(x.substr(1)) * 10 + 1
			save.d.ends = {}
			main.show_region(int(x.substr(1)))
			await wait(3.6)
			await shot("v_" + x)
			continue
		var p := x.split(":")
		var burst := p[2].ends_with("p")
		save.d.level = int(p[0])
		seed(int(p[1]))
		main.start_level(int(p[0]))
		await wait(0.9)
		var v: Control = find("BoardView")
		Engine.time_scale = 5.0
		while v.board.over == "" and v.board.progress() < float(p[2].trim_suffix("p")):
			var m: Array = v.board.find_move()
			if m.is_empty(): break
			await swipe(v, m[0], m[1])
			await settle(v)
		await wait(4.0)
		Engine.time_scale = 1.0
		await shot("v_%s_%s" % [p[0], p[1]])
		if burst:
			Engine.time_scale = 0.35
			var best := [0, 0, 0]
			for i in 56:
				for j in [i + 1, i + 7]:
					if j < 56 and (j == i + 7 or i % 7 < 6) and v.board.movable(i) and v.board.movable(j) and mini(v.board.power[i], v.board.power[j]) > 0 and v.board.power[i] + v.board.power[j] > best[0]:
						best = [v.board.power[i] + v.board.power[j], i, j]
			if best[0] > 0: swipe(v, best[1], best[2])
			for k in 22:
				await wait(0.06)
				await shot("v_%s_%s_%02d" % [p[0], p[1], k])
			Engine.time_scale = 1.0


## Cizimsiz, hizli: --headless --fixed-fps 60 ile SANIYE boyunca rastgele bolum oynar; hata cikan tohumu yazar.
func many(first: int, step: int, secs: float) -> void:
	if OS.get_cmdline_user_args().has("titrek"):
		jitter = RandomNumberGenerator.new()
		jitter.seed = first + 1
		Engine.time_scale = 4.0
	var start := Time.get_ticks_msec()
	var s := first
	var n := 0
	var count: int = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json")).size()
	while Time.get_ticks_msec() - start < secs * 1000.0:
		var before := errors
		seed(s)
		var id := s % count + 1
		await levels(PackedStringArray([str(id)]))
		if errors > before: print("TOHUM ", s, " bolum ", id)
		s += step
		n += 1
	print("OYUN ", n)


func levels(list: PackedStringArray) -> void:
	save.d.story = true
	for x in list:
		var id := int(x)
		save.d.level = id
		main.start_level(id)
		save.d.hammer = 3
		await wait(1.0)
		await shot("b%02d_bas" % id)
		var v: Control = find("BoardView")
		var first_moves: int = v.board.moves
		# cekic
		await touch(main.screen.ham.get_global_rect().get_center())
		await touch(v.global_position + Vector2(350, 350))
		# cekic inerken kaydirma: tahta kilitli olmali, hamle sayilmamali
		var early: Array = v.board.find_move()
		if not early.is_empty():
			await swipe(v, early[0], early[1])
			if v.board.moves != first_moves:
				errors += 1
				print("HATA cekic inerken hamle yapildi ", id)
		await wait(0.4)
		await settle(v)
		await check(v, id)
		if save.d.hammer != 2: 
			errors += 1
			print("HATA cekic ", save.d.hammer)
		save.d.hammer = 3
		await touch(main.screen.shuf.get_global_rect().get_center())
		await settle(v)
		save.d.shuffle = 2
		await check(v, id)
		await wait(0.5) # ezilme efekti de bitsin
		await check(v, id, true)
		var r := await play_level(id, true)
		print("bolum %d %s hamle %d" % [id, r, v.board.moves])
		await wait(2.0)
		await check(v, id, true)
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
		if id == 10: await region_end(1)


## Diyar sonu, sonraki diyarin tanitimi ve haritalar arasi gecis
func region_end(r: int) -> void:
	save.d.merge({"region1": false, "ends": {}, "seen": {}}, true)
	save.d.level = r * 10 + 1
	var coins: int = save.d.coins
	main.show_region(r)
	await wait(3.4)
	await shot("s%02d_son" % r)
	if not save.ended(r) or save.d.coins != coins + 100 and coins > 0: errors += 1; print("HATA diyar hediyesi ", r)
	await click("Done")
	await wait(1.2)
	var last: bool = save.d.level > JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json")).size()
	if last:
		await shot("s%02d_harita" % r)
		return
	if find("IntroSheet") == null: errors += 1; print("HATA tanitim yok ", r + 1)
	elif not main.get_global_rect().encloses(find("IntroSheet").card.get_global_rect()): errors += 1; print("HATA tanitim karti ekran disinda ", r + 1)
	await shot("s%02d_tanitim" % r)
	await click_in("IntroSheet", "Yola" if save.d.lang == 0 else "Let")
	await wait(0.6)
	if main.screen.region != r + 1: errors += 1; print("HATA harita diyari ", main.screen.region)
	await shot("s%02d_harita" % r)
	await click("Prev")
	await wait(1.0)
	if main.screen.region != r: errors += 1; print("HATA onceki diyar ", main.screen.region)
	var y: float = main.screen.size.y * 0.8
	await touch(Vector2(620, y), Vector2(200, y))
	await wait(1.0)
	if main.screen.region != r + 1: errors += 1; print("HATA kaydirarak gecis ", main.screen.region)
	await click("Play")
	await wait(0.6)
	if find("LevelSheet") == null: errors += 1; print("HATA bolum karti yok")
	await shot("s%02d_kart" % r)


func regions(list: PackedStringArray) -> void:
	save.d.story = true
	for x in list: await region_end(int(x))


## Yalniz bakmak icin: her bolumde birkac hamle ve iki goruntu. "bak 21,35,93 3"
func look(list: PackedStringArray, count: int) -> void:
	save.d.story = true
	for x in list:
		var id := int(x)
		save.d.level = id
		main.start_level(id)
		await wait(0.9)
		await shot("k%03d_bas" % id)
		var v: Control = find("BoardView")
		for n in count:
			var m: Array = v.board.find_move()
			if v.board.over != "" or m.is_empty(): break
			await swipe(v, m[0], m[1])
			await settle(v)
		await wait(0.4)
		await check(v, id, true)
		await shot("k%03d_orta" % id)
