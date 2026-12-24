class_name FakeStore
extends RefCounted
## Deneme ve test icin IosStore taklidi. Gercek para yok; magaza surumunde calismaz.

signal products_request_completed(products: Array, status: int)
signal purchase_completed(tx: Object, status: int, message: String)
signal transaction_updated(tx: Object)

class Product:
	extends RefCounted
	var product_id := ""
	var display_price := ""

class Tx:
	extends RefCounted
	var product_id := ""
	var transaction_id := 0
	var revocation_date := 0.0
	var finished := 0
	func finish() -> void: finished += 1

var next_status := 0 # testte: 4 vazgecti, 5 onay bekliyor, 6 hata
var unfinished: Array = [] # start() ile yeniden gelecek islemler
var last: Tx


func start() -> void:
	for t in unfinished: transaction_updated.emit(t)


func request_products(ids: PackedStringArray) -> void:
	var out := []
	for id in ids:
		var p := Product.new()
		p.product_id = id
		p.display_price = Texts.t("shop_trial")
		out.append(p)
	products_request_completed.emit(out, 0)


static func tx(id: String, number := 0) -> Tx:
	var t := Tx.new()
	t.product_id = id
	t.transaction_id = number if number else 9000000000000000000 + Time.get_ticks_usec()
	return t


func purchase(p: Object) -> void:
	await Engine.get_main_loop().create_timer(0.6).timeout
	last = tx(p.product_id) if next_status == 0 else null
	purchase_completed.emit(last, next_status, "")
