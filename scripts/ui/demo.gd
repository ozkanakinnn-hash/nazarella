class_name Demo
extends Node
## Simulator denemesi: NAZARELLA_DENEME=bolum verilince hikayeyi gecer, bolumu kendi oynar,
## ekranla tahtayi karsilastirir ve sonucu gunluge yazar.

func _ready() -> void:
	Save.d.story = false
	_run()


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


## NAZARELLA_DENEME=reklam (yalniz hata ayiklama paketi): Google'in ornek odullu reklamini acar.
## Simulator saniyede 1-3 kare cizer: sure uzatilir, olmazsa yeniden istenir.
func _ad() -> void:
	Save.d.story = true
	Save.d.level = 7
	Save.d.gift = ""
	Main.me.show_map(false)
	await _wait(6.0)
	print("REKLAM hazir ", Ads.offered(), " sahte ", Ads.fake, " hediye ", Ads.gift_ready())
	Ads.load_limit = 300.0
	for k in 8:
		var got: Array = []
		var done := func(earned: bool) -> void: got.append(earned)
		print("REKLAM istek ", k + 1)
		if not Ads.last.begins_with("consent"): Ads.watch(done)
		else: # ornek uygulama kimliginde izin formu yoksa bu adim yalniz burada atlanir
			print("REKLAM izin adimi atlandi")
			Ads.bridge.mobile = load(Ads.bridge.SRC + "api/MobileAds.gd")
			Ads._id += 1
			Ads._state = "loading"
			Ads._clock = 0.0
			Ads._done = done
			Ads.set_process(true)
			Ads.bridge.only_prepare = false
			Ads.bridge.active = Ads._id
			Ads.bridge.callback = Ads._on_event
			Ads.bridge._start(Ads._id)
		while got.is_empty(): await _wait(0.5)
		print("REKLAM sonuc ", got[0], " ", Ads.last)
		if got[0]: return
		await _wait(3.0)


func _run() -> void:
	if OS.get_environment("NAZARELLA_DENEME") == "reklam":
		if OS.is_debug_build(): _ad()
		return
	var id := clampi(int(OS.get_environment("NAZARELLA_DENEME")), 1, Levels.count())
	await _wait(14.0)
	print("DENEME hikaye")
	(Main.me.screen as Story).advance()
	await _wait(8.0)
	Save.d.story = true
	Save.d.level = id
	Main.me.show_map()
	await _wait(8.0)
	print("DENEME harita")
	Main.me.start_level(id)
	await _wait(6.0)
	var g := Main.me.screen as Game
	print("DENEME bolum ", id)
	while g.board.over == "":
		while g.view.busy: await _wait(0.2)
		if g.board.over != "": break
		var m := g.board.find_move()
		var before := g.board.moves
		var power := -1
		for i in Board.N:
			if g.board.power[i] != Board.NONE and g.board.movable(i): power = i
		if power >= 0 and (before % 2 == 0 or m.is_empty()): g.view._tap(power)
		else: g.view._swap(m[0], m[1])
		await _wait(0.3)
		while g.view.busy: await _wait(0.2)
		var same := g.view.pieces.size() == g.board.piece_count()
		for i in Board.N:
			if g.board.ids[i] > 0 and (not g.view.pieces.has(g.board.ids[i]) or g.view.pieces[g.board.ids[i]].position.distance_to(BoardView.pos(i)) > 6.0): same = false
		print("DENEME hamle ", before, " -> ", g.board.moves, " tahta ", "ayni" if same else "FARKLI")
	print("DENEME sonuc ", g.board.over, " kare/sn ", Engine.get_frames_per_second())
