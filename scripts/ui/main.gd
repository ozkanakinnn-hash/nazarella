class_name Main
extends Control
## Ekranlar arasi gecis

static var me: Main
static var view_size := Vector2(780, 1688)
var top := 0.0
var screen: Control
var veil: ColorRect


func _ready() -> void:
	me = self
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_measure()
	get_tree().root.size_changed.connect(_measure)
	veil = ColorRect.new()
	veil.color = Ui.PAPER
	veil.z_index = 100
	veil.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(veil)
	veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	create_tween().tween_property(veil, "color:a", 0.0, 0.4)
	print("NAZARELLA ", ProjectSettings.get_setting("application/config/version"), " ekran ", view_size, " ust ", roundi(top))
	if OS.has_environment("NAZARELLA_DENEME"): add_child(Demo.new()) # yalniz simulator/masaustu: telefonda ortam degiskeni verilemez
	if Save.d.story: show_map(false)
	else: show_story()


func _measure() -> void:
	view_size = get_viewport_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	if OS.has_feature("mobile") and win.y > 0:
		top = DisplayServer.get_display_safe_area().position.y * view_size.y / win.y


func go(next: Control, fade := true) -> void:
	var old := screen
	if fade and old:
		veil.mouse_filter = MOUSE_FILTER_STOP
		var t := create_tween()
		t.tween_property(veil, "color:a", 1.0, 0.16)
		await t.finished
		veil.mouse_filter = MOUSE_FILTER_IGNORE
	if old: old.queue_free()
	screen = next
	add_child(next)
	move_child(next, 0)
	next.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if fade: create_tween().tween_property(veil, "color:a", 0.0, 0.22)


func show_story() -> void:
	var s := Story.new()
	s.done.connect(func() -> void:
		var first: bool = not Save.d.story
		Save.put("story", true)
		if first and Save.d.level == 1: start_level(1)
		else: show_map())
	go(s.build(top), screen != null)


func show_map(fade := true, region := 0) -> void:
	var m := MapScreen.new()
	m.play_level.connect(start_level)
	m.story.connect(show_story)
	go(m.build(top, region), fade)


func start_level(id: int) -> void:
	var g := Game.new()
	g.leave.connect(func() -> void: show_map(true, Journey.region_of(id)))
	g.next.connect(func() -> void:
		if id % 10 == 0 and not Save.ended(Journey.region_of(id)): show_region(Journey.region_of(id))
		else: show_map())
	go(g.setup(id, top))


func show_region(region := 1) -> void:
	var r := RegionEnd.new()
	r.done.connect(show_map)
	go(r.build(top, region))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if screen is Game:
			for c in screen.get_children():
				if c is Sheet and c.name == "PauseSheet":
					c.close()
					return
			(screen as Game).open_pause()
		elif screen is MapScreen: get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST: Save.store()
