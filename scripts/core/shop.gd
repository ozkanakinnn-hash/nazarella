extends Node
## Jeton dukkani. Iki kural: (1) jeton diske yazilmadan islem kapatilmaz (finish),
## (2) ayni islem numarasi iki kez jeton vermez. Fiyat her zaman App Store'dan gelir, koda yazilmaz.
## iPhone: IosStore (StoreKit 2). Deneme surumunde sahte dukkan (FakeStore).

signal changed # urunler geldi ya da jeton eklendi
signal finished(state: String) # ok | cancelled | pending | error

const PACKS := {
	"akin.ai7.baslangic": {"coins": 500, "hammer": 5, "shuffle": 5, "once": true},
	"akin.ai7.jeton300": {"coins": 300},
	"akin.ai7.jeton1000": {"coins": 1000},
	"akin.ai7.jeton4000": {"coins": 4000},
}
const OK_ := 0
const USER_CANCELLED := 4
const PENDING := 5
const KEEP := 300

var kit: Object
var products := {}
var buying := ""
var _asked := 0


func _ready() -> void:
	if OS.get_name() == "iOS":
		if Engine.has_singleton(IosStore.NAME): attach(IosStore.new(Engine.get_singleton(IosStore.NAME)))
	elif OS.is_debug_build(): attach(FakeStore.new())


## Baglantilar start()'tan once kurulur: yarim kalan odemeler hemen gelir
func attach(k: Object) -> void:
	kit = k
	products = {}
	buying = ""
	kit.connect("products_request_completed", _on_products)
	kit.connect("purchase_completed", _on_purchase)
	kit.connect("transaction_updated", _on_transaction)
	kit.call("start")
	refresh()


func refresh() -> void:
	if kit == null or not products.is_empty(): return
	_asked = Time.get_ticks_msec()
	kit.call("request_products", PackedStringArray(PACKS.keys()))


func available() -> bool:
	if products.is_empty() and Time.get_ticks_msec() - _asked > 20000: refresh() # internet sonradan gelmis olabilir
	return not products.is_empty()


## Dukkanda gosterilecek paketler, sirayla
func shelf() -> Array:
	return PACKS.keys().filter(func(id): return products.has(id) and not (PACKS[id].get("once", false) and Save.d.starter))


func price(id: String) -> String:
	return products[id].get("display_price") if products.has(id) else ""


func buy(id: String) -> bool:
	if buying != "" or not products.has(id): return false
	buying = id
	kit.call("purchase", products[id])
	return true


func _on_products(list: Array, _status := 0) -> void:
	for p in list:
		if p != null and PACKS.has(p.get("product_id")): products[p.get("product_id")] = p
	print("DUKKAN urun ", products.size())
	changed.emit()


func _on_purchase(tx: Object, status: int, message := "") -> void:
	buying = ""
	if status == OK_ and tx != null: finished.emit("ok" if deliver(tx) else "error")
	elif status == USER_CANCELLED: finished.emit("cancelled")
	elif status == PENDING: finished.emit("pending") # veli onayi: gelince transaction_updated haber verir
	else:
		print("DUKKAN hata ", status, " ", message)
		finished.emit("error")


func _on_transaction(tx: Object) -> void:
	if tx != null: deliver(tx)


## Jetonu ver, diske yaz, sonra kapat. Yazilamazsa geri al ve kapatma: Apple islemi sonraki acilista yeniden yollar.
func deliver(tx: Object) -> bool:
	var id: String = tx.get("product_id")
	if not PACKS.has(id): return false
	var number := str(tx.get("transaction_id"))
	if Save.d.paid.has(number) or float(tx.get("revocation_date")) > 0.0: # verilmis ya da iade edilmis
		tx.call("finish")
		return Save.d.paid.has(number)
	var old: Dictionary = Save.d.duplicate(true)
	var pack: Dictionary = PACKS[id]
	for k in ["coins", "hammer", "shuffle"]: Save.d[k] += int(pack.get(k, 0))
	if pack.get("once", false): Save.d.starter = true
	Save.d.paid.append(number)
	if Save.d.paid.size() > KEEP: Save.d.paid = Save.d.paid.slice(-KEEP)
	if not Save.store():
		Save.d = old
		return false
	tx.call("finish")
	changed.emit()
	return true
