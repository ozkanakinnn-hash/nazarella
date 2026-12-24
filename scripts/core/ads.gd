extends Node
## Odullu video. Yalniz oyuncu dugmeye basinca acilir; odul video kapaninca verilir.
## data/ads.json bossa ya da eklenti yoksa offered() false doner, dugmeler hic gorunmez.
## Deneme surumunde sahte video (3 saniyelik kart).

const Bridge := preload("res://scripts/core/admob_bridge.gd")

var bridge: RefCounted
var load_limit := 25.0
var fake := false
var fake_time := 3.0
var fake_fail := false
var _id := 0
var _earned := false
var last := "" # son basarisizligin nedeni
var failed := false # video bulunamadi ya da hata (oyuncu vazgecmedi)
var _done: Callable
var _state := ""
var _clock := 0.0


func _ready() -> void:
	bridge = Bridge.new()
	fake = OS.is_debug_build() and not bridge.available()
	set_process(false)
	if bridge.available(): bridge.refresh_consent(func() -> void: pass)


func offered() -> bool:
	return fake or bridge.available()


func today() -> String:
	return Time.get_date_string_from_system()


func gift_ready() -> bool:
	return offered() and Save.d.gift != today()


## done(true): video sonuna kadar izlendi. done(false): vazgecti, video yok ya da hata.
func watch(done: Callable) -> void:
	if _state != "": return
	_id += 1
	_earned = false
	failed = false
	_done = done
	_state = "loading"
	_clock = 0.0
	set_process(true)
	if not fake:
		bridge.begin(_id, _on_event)
		return
	var me := _id
	await get_tree().create_timer(0.3).timeout
	if me != _id or _state == "": return
	if fake_fail:
		_on_event(me, "no_fill")
		return
	_on_event(me, "presenting")
	await get_tree().create_timer(fake_time).timeout
	if me != _id or _state == "": return
	_on_event(me, "earned")
	_on_event(me, "dismissed")


func _process(dt: float) -> void:
	if _state != "loading": return
	_clock += dt
	if _clock > load_limit:
		if not fake: bridge.timeout(_id)
		failed = true
		_end()


func _on_event(id: int, what: String) -> void:
	if id != _id or _state == "": return
	if not fake: print("REKLAM ", what)
	match what:
		"loading": _state = "loading"
		"form": _state = "form" # izin formu acikken sure sayilmaz
		"presenting", "showing":
			_state = "showing"
			AudioServer.set_bus_mute(0, true)
		"earned": _earned = true
		"dismissed": _end()
		_: # no_fill, unavailable, consent_*, show_error, background
			print("REKLAM yok: ", what, " ", bridge.detail)
			last = what
			_earned = false
			failed = true
			_end()


func cancel() -> void:
	if _state == "": return
	if not fake: bridge.cancel(_id)
	_end()


func _end() -> void:
	_state = ""
	set_process(false)
	AudioServer.set_bus_mute(0, false)
	var cb := _done
	_done = Callable()
	if cb.is_valid(): cb.call(_earned)


func showing() -> bool:
	return _state == "showing"


func privacy_required() -> bool:
	return bridge.privacy_required()


func open_privacy(done: Callable) -> void:
	bridge.open_privacy(done)


func _notification(what: int) -> void:
	if bridge == null: return
	if what == NOTIFICATION_APPLICATION_PAUSED: bridge.foreground = false
	elif what == NOTIFICATION_APPLICATION_RESUMED: bridge.foreground = true
