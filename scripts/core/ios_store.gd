class_name IosStore
extends RefCounted
## godot_ios_plugin_iap 0.5.0 (StoreKit 2, MIT) baglantisi; FakeStore ile ayni arayuz.
## Eklenti yanitlari arka is parcacigindan yollar: CONNECT_DEFERRED sart.
## autoFinish kapali: islem ancak jeton diske yazildiktan sonra kapatilir.

signal products_request_completed(products: Array, status: int)
signal purchase_completed(tx: Object, status: int, message: String)
signal transaction_updated(tx: Object)

const NAME := "IOSInAppPurchase"
const STATUS := {"userCancelled": 4, "pending": 5, "unverified": 3}

class Product:
	extends RefCounted
	var product_id := ""
	var display_price := ""

class Tx:
	extends RefCounted
	var native: Object
	var product_id := ""
	var transaction_id := ""
	var revocation_date := 0.0
	func finish() -> void: native.request("finishTransaction", {"transactionID": transaction_id})

var native: Object
var _buying := ""


func _init(singleton: Object) -> void:
	native = singleton
	native.connect("response", _on_response, CONNECT_DEFERRED)


func start() -> void:
	native.request("setAutoFinish", {"autoFinish": false})
	native.request("startUpdateTask", {})
	native.request("proceedUnfinishedTransactions", {})
	print("DUKKAN baglandi")


func request_products(ids: PackedStringArray) -> void:
	native.request("products", {"productIDs": Array(ids)})


func purchase(p: Object) -> void:
	_buying = p.product_id
	if native.request("purchase", {"productID": _buying}) != 0: _end.call_deferred(null, 6, "istek kabul edilmedi")


func _end(tx: Object, status: int, message := "") -> void:
	_buying = ""
	purchase_completed.emit(tx, status, message)


func _on_response(what: String, data: Dictionary) -> void:
	var result := str(data.get("result", ""))
	if what == "products":
		var out := []
		for p in data.get("products", []):
			var q := Product.new()
			q.product_id = str(p.get("id", ""))
			q.display_price = str(p.get("displayPrice", ""))
			if q.product_id != "" and q.display_price != "": out.append(q)
		if result != "success": print("DUKKAN urun listesi: ", data.get("error", ""))
		products_request_completed.emit(out, 0 if result == "success" else 6)
	elif what == "purchase":
		if result in ["success", "revoked"]:
			var tx := Tx.new()
			tx.native = native
			tx.product_id = str(data.get("productID", ""))
			tx.transaction_id = str(data.get("transactionID", ""))
			tx.revocation_date = 1.0 if result == "revoked" else 0.0
			if tx.transaction_id == "": return # numarasiz islem teslim edilmez
			# yarim kalan ya da sonradan onaylanan islem de ayni kanaldan gelir
			if result == "success" and tx.product_id == _buying: _end(tx, 0)
			else: transaction_updated.emit(tx)
		elif _buying != "": _end(null, STATUS.get(result, 6), str(data.get("error", result)))
