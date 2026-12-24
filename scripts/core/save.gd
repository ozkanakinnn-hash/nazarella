extends Node
## Kayit: user://save.json. Yeni alan eklerken varsayilan ver, ad degistirme.

const PATH := "user://save.json"
const PRICE := {"moves": 60, "hammer": 50, "shuffle": 30}
var d := {"level": 1, "coins": 100, "hammer": 3, "shuffle": 2, "story": false, "region1": false,
	"sound": true, "music": true, "haptics": true, "lang": -1, "fails": {}}


func _enter_tree() -> void:
	load_file()


func load_file() -> void:
	for p in [PATH, PATH + ".bak"]:
		if not FileAccess.file_exists(p): continue
		var j = JSON.parse_string(FileAccess.get_file_as_string(p))
		if j is Dictionary:
			for k in j:
				if d.has(k): d[k] = int(j[k]) if d[k] is int else j[k]
			break


func _ready() -> void:
	if d.lang < 0: d.lang = 0 if OS.get_locale_language() == "tr" else 1
	Texts.lang = d.lang


func store() -> void:
	var tmp := PATH + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify(d))
	f.close()
	var dir := DirAccess.open("user://")
	if FileAccess.file_exists(PATH): dir.copy(PATH, PATH + ".bak")
	dir.rename(tmp, PATH)


func put(key: String, v) -> void:
	d[key] = v
	store()


func beads() -> int:
	return clampi(d.level - 1, 0, Levels.count())


func spend(what: String) -> bool:
	if d.coins < PRICE[what]: return false
	d.coins -= PRICE[what]
	store()
	return true
