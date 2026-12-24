class_name Levels
extends RefCounted
## data/levels.json okuyucusu

static var _all: Array = []


static func all() -> Array:
	if _all.is_empty():
		_all = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
	return _all


static func count() -> int:
	return all().size()


static func get_level(id: int) -> Dictionary:
	return all()[clampi(id, 1, count()) - 1]
