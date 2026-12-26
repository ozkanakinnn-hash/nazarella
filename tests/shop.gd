extends SceneTree
## Satin alma ve odullu video kurallari: godot --headless -s tests/shop.gd
var n := 0
var fails := 0
var save: Node
var shop: Node
var ads: Node
var states: Array = []


## Eklentinin yerine gecer: istekleri yazar, yaniti test yollar
class Native:
	extends Object
	signal response(what: String, data: Dictionary)
	var asked: Array = []
	func request(what: String, data: Dictionary) -> int:
		asked.append([what, data])
		return 0


func ok(cond: bool, name: String) -> void:
	n += 1
	if not cond:
		fails += 1
		print("HATA: ", name)


func _init() -> void: _go.call_deferred()


func fresh() -> void:
	save.d.merge({"coins": 100, "hammer": 3, "shuffle": 2, "paid": [], "starter": false, "gift": ""}, true)
	save.store()


func _go() -> void:
	await process_frame
	save = root.get_node("Save")
	shop = root.get_node("Shop")
	ads = root.get_node("Ads")
	var keep: Dictionary = save.d.duplicate(true)
	shop.finished.connect(func(s: String) -> void: states.append(s))
	var Fake: GDScript = load("res://scripts/core/fake_store.gd")
	fresh()
	var kit: Object = Fake.new()
	shop.attach(kit)
	ok(shop.available() and shop.shelf().size() == 4, "dort paket rafta")
	# App Store Connect listesi oyundaki dukkanla ayni (kimlik sonradan degismez)
	var sold: Dictionary = {}
	for p in JSON.parse_string(FileAccess.get_file_as_string("res://ios/magaza/urunler.json")).urunler:
		sold[p.id] = p
		var pack: Dictionary = shop.PACKS.get(p.id, {})
		var digits: String = "".join(Array(p.metin["en-US"][1].split("")).filter(func(c: String) -> bool: return c in "0123456789 "))
		ok(int(digits.strip_edges().split(" ")[0]) == pack.get("coins", -1), "urun metni pakete uyar " + p.id)
		for l in ["tr", "en-US"]: ok(p.metin[l][0].length() <= 30 and p.metin[l][1].length() <= 45, "metin siniri " + p.id)
	ok(sold.keys().size() == 4 and sold.has_all(shop.PACKS.keys()), "urun kimlikleri ayni")
	# her paket tam karsiligini verir
	var want := {"akin.ai7.jeton300": [300, 0, 0], "akin.ai7.jeton1000": [1000, 0, 0], "akin.ai7.jeton4000": [4000, 0, 0], "akin.ai7.baslangic": [500, 5, 5]}
	for id in want:
		fresh()
		states.clear()
		ok(shop.buy(id), "satin alma basladi " + id)
		ok(not shop.buy(id), "ikinci basis yok sayilir " + id)
		await shop.finished
		ok(states == ["ok"] and save.d.coins == 100 + want[id][0] and save.d.hammer == 3 + want[id][1] and save.d.shuffle == 2 + want[id][2], "teslim " + id)
		ok(kit.last.finished == 1 and save.d.paid == [str(kit.last.transaction_id)], "islem bir kez kapandi " + id)
		# ayni islem yeniden gelirse (Apple tekrar yollar) jeton artmaz
		var c: int = save.d.coins
		kit.transaction_updated.emit(kit.last)
		ok(save.d.coins == c and kit.last.finished == 2, "tekrar gelen islem jeton vermez " + id)
	ok(not shop.shelf().has("akin.ai7.baslangic"), "baslangic paketi bir kez satilir")
	# vazgecme, veli onayi, hata: jeton ve odeme yok
	fresh()
	for pair in [[4, "cancelled"], [5, "pending"], [6, "error"], [1, "error"], [2, "error"], [3, "error"]]:
		states.clear()
		kit.next_status = pair[0]
		shop.buy("akin.ai7.jeton300")
		await shop.finished
		ok(states == [pair[1]] and save.d.coins == 100 and shop.buying == "", "durum %d" % pair[0])
	kit.next_status = 0
	# veli onayi sonradan gelir
	var late: Object = Fake.tx("akin.ai7.jeton1000", 77)
	kit.transaction_updated.emit(late)
	ok(save.d.coins == 1100 and late.finished == 1, "gec onay teslim edilir")
	# iade edilmis ve taninmayan urun
	var back: Object = Fake.tx("akin.ai7.jeton1000", 78)
	back.revocation_date = 5.0
	kit.transaction_updated.emit(back)
	ok(save.d.coins == 1100, "iade edilen islem jeton vermez")
	var odd: Object = Fake.tx("akin.ai7.bilinmeyen", 79)
	kit.transaction_updated.emit(odd)
	ok(save.d.coins == 1100 and odd.finished == 0, "taninmayan urun kapatilmaz")
	# uygulama odemeden hemen sonra kapandi: sonraki acilista gelir
	fresh()
	var kit2: Object = Fake.new()
	kit2.unfinished = [Fake.tx("akin.ai7.jeton300", 501), Fake.tx("akin.ai7.jeton300", 501)]
	shop.attach(kit2)
	ok(save.d.coins == 400, "yarim kalan odeme bir kez teslim edilir")
	# numara kayittan geri okununca da taninir (19 haneli numara bozulmaz)
	var big: Object = Fake.tx("akin.ai7.jeton300", 9007199254740993123)
	kit2.transaction_updated.emit(big)
	save.load_file()
	kit2.transaction_updated.emit(big)
	ok(save.d.coins == 700 and save.d.paid.has("9007199254740993123"), "kayittan sonra tekrar vermez")
	# disk yazilamazsa: jeton geri alinir, islem acik kalir
	fresh()
	var dir := DirAccess.open("user://")
	dir.make_dir("save.json.tmp") # ayni adda klasor: yazma basarisiz
	var stuck: Object = Fake.tx("akin.ai7.jeton4000", 900)
	kit2.transaction_updated.emit(stuck)
	ok(save.d.coins == 100 and stuck.finished == 0 and save.d.paid.is_empty(), "yazilamayan teslim geri alinir")
	dir.remove("save.json.tmp")
	kit2.transaction_updated.emit(stuck)
	ok(save.d.coins == 4100 and stuck.finished == 1, "disk duzelince teslim edilir")
	# iPhone baglantisi: eklentinin gercek yanit bicimiyle
	fresh()
	var nat := Native.new()
	shop.attach(load("res://scripts/core/ios_store.gd").new(nat))
	ok(nat.asked[0] == ["setAutoFinish", {"autoFinish": false}] and nat.asked[1][0] == "startUpdateTask" and nat.asked[2][0] == "proceedUnfinishedTransactions" and nat.asked[3][0] == "products", "baslangic sirasi")
	nat.response.emit("products", {"request": "products", "result": "error", "error": "internet yok"})
	await process_frame
	ok(shop.products.is_empty(), "liste gelmezse dukkan kapali")
	nat.response.emit("products", {"result": "success", "products": [{"id": "akin.ai7.jeton300", "displayPrice": "49,99 TL"}, {"id": "akin.ai7.jeton1000", "displayPrice": "149,99 TL"}]})
	await process_frame
	ok(shop.shelf().size() == 2 and shop.price("akin.ai7.jeton300") == "49,99 TL", "yalniz Apple'in verdigi urun ve fiyat")
	states.clear()
	shop.buy("akin.ai7.jeton300")
	ok(nat.asked[-1] == ["purchase", {"productID": "akin.ai7.jeton300"}], "satin alma istegi")
	nat.response.emit("purchase", {"result": "success", "productID": "akin.ai7.jeton1000", "transactionID": "2000001"})
	await process_frame
	ok(save.d.coins == 1100 and states.is_empty() and shop.buying != "", "araya giren eski islem bekleyeni bitirmez")
	nat.response.emit("purchase", {"result": "success", "productID": "akin.ai7.jeton300", "transactionID": "2000002"})
	await process_frame
	ok(save.d.coins == 1400 and states == ["ok"] and nat.asked[-1] == ["finishTransaction", {"transactionID": "2000002"}], "teslim sonra kapatma")
	for pair in [["userCancelled", "cancelled"], ["pending", "pending"], ["unverified", "error"], ["error", "error"], ["unknown", "error"]]:
		states.clear()
		shop.buy("akin.ai7.jeton300")
		nat.response.emit("purchase", {"result": pair[0], "productID": "akin.ai7.jeton300"})
		await process_frame
		ok(states == [pair[1]] and save.d.coins == 1400, "yanit " + pair[0])
	nat.response.emit("purchase", {"result": "revoked", "productID": "akin.ai7.jeton300", "transactionID": "2000003"})
	nat.response.emit("purchase", {"result": "success", "productID": "akin.ai7.jeton300"})
	await process_frame
	ok(save.d.coins == 1400, "iade ve numarasiz islem jeton vermez")
	# arka is parcacigindan gelen yanit
	var th := Thread.new()
	th.start(func() -> void: nat.response.emit("purchase", {"result": "success", "productID": "akin.ai7.jeton300", "transactionID": "2000004"}))
	th.wait_to_finish()
	await process_frame
	await process_frame
	ok(save.d.coins == 1700, "arka is parcacigi")
	# eski kayit (1.0) yeni alanlarla acilir
	var f := FileAccess.open("user://save.json", FileAccess.WRITE)
	f.store_string('{"level": 42, "coins": 310, "hammer": 1, "shuffle": 0, "story": true}')
	f.close()
	save.d.merge({"paid": [], "starter": false, "gift": ""}, true)
	save.load_file()
	ok(save.d.level == 42 and save.d.coins == 310 and save.d.paid == [] and not save.d.starter, "1.0 kaydi korunur")
	# video
	ads.fake_time = 0.2
	ok(ads.offered(), "deneme videosu var")
	var got: Array = []
	ads.watch(func(e: bool) -> void: got.append(e))
	ads.watch(func(e: bool) -> void: got.append("cift"))
	await create_timer(1.0).timeout
	ok(got == [true] and not ads.failed, "sonuna kadar izleyince odul")
	got.clear()
	ads.watch(func(e: bool) -> void: got.append(e))
	ads.cancel()
	await create_timer(1.0).timeout
	ok(got == [false] and not ads.failed, "vazgecince odul yok")
	got.clear()
	ads.fake_fail = true
	ads.watch(func(e: bool) -> void: got.append(e))
	await create_timer(0.8).timeout
	ok(got == [false] and ads.failed, "video yoksa odul yok")
	ok(not AudioServer.is_bus_mute(0), "ses geri acildi")
	ads.fake_fail = false
	ok(ads.gift_ready(), "hediye hazir")
	save.d.gift = ads.today()
	ok(not ads.gift_ready(), "hediye gunde bir kez")
	ads.fake = false
	ok(not ads.offered() and not ads.gift_ready(), "reklam yoksa dugme yok")
	# kimlik dosyasi: Google ornek birimi yayinda kabul edilmez
	var B: GDScript = ads.Bridge
	ok(B.rewarded_unit("ios", false, {"rewarded": B.IOS_REWARDED}) == "" and B.rewarded_unit("ios", false, {}) == "", "yayinda ornek birim yok")
	var ios: Dictionary = B.read_config("ios")
	ok(B.rewarded_unit("ios", false, ios) == ios.rewarded and ios.app_id.split("~")[0] == ios.rewarded.split("/")[0] and "~" in ios.app_id, "gercek iPhone kimlikleri")
	ok(B.rewarded_unit("ios", true, ios) == B.IOS_REWARDED, "denemede ornek birim")
	ok(not ios.has("ornek") and B.rewarded_unit("ios", false, {"ornek": true, "rewarded": ios.rewarded}) == B.IOS_REWARDED, "TestFlight ornek birimi depoya girmez")
	shop.kit = null
	nat.free()
	save.d = keep
	save.store()
	print("%d kontrol, %d hata" % [n, fails])
	quit(1 if fails else 0)
