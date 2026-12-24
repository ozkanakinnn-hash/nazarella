class_name VideoSheet
extends RefCounted
## Video yuklenirken bekleme karti. done(true) ancak video sonuna kadar izlenirse cagrilir.

static func watch(host: Control, done: Callable) -> void:
	var s := Sheet.open(host, 400)
	s.name = "VideoSheet"
	s.z_index = 70
	s.title(Texts.t("video_trial" if Ads.fake else "video_load"), 60, 48)
	var note := s.body(Texts.t("video_note"), 150, 80)
	var stop := s.action(Texts.t("cancel"), 262, Callable(func() -> void: pass), false)
	stop.pressed.connect(func() -> void:
		if Ads.failed: s.close()
		else: Ads.cancel())
	Ads.watch(func(earned: bool) -> void:
		if not is_instance_valid(s) or not s.is_inside_tree(): return
		if earned:
			s.close()
			done.call(true)
		elif Ads.failed:
			note.text = Texts.t("video_none") # kart acik kalir, oyuncu kapatir
			stop.text_label.text = Texts.t("close")
		else: s.close())
