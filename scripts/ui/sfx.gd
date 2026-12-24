extends Node
## Sesler ve titresim

var _bank := {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _last := {}


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	var m: AudioStreamOggVorbis = load("res://assets/audio/music.ogg")
	m.loop = true
	_music.stream = m
	_music.volume_db = -15.0
	add_child(_music)
	apply()


func apply() -> void:
	if Save.d.music and not _music.playing: _music.play()
	elif not Save.d.music: _music.stop()


func play(sound: String, db := -4.0, pitch := 1.0) -> void:
	if not Save.d.sound: return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(sound, -999)) < 35: return
	_last[sound] = now
	if not _bank.has(sound): _bank[sound] = load("res://assets/audio/%s.ogg" % sound)
	for p in _players:
		if not p.playing:
			p.stream = _bank[sound]
			p.volume_db = db
			p.pitch_scale = pitch
			p.play()
			return


func buzz(ms := 12) -> void:
	if Save.d.haptics and OS.has_feature("mobile"): Input.vibrate_handheld(ms)
