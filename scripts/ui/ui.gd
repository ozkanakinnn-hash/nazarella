class_name Ui
extends RefCounted
## Renkler, yazi tipleri ve ortak parcalar

const INK := Color("16224b")
const COBALT := Color("1746e0")
const COBALT_D := Color("0d2f9f")
const AMBER := Color("ffb21a")
const AMBER_D := Color("c97a00")
const RED := Color("c4122d")
const SHADE := Color("b9c4d6")
const PAPER := Color("f8fafd")
const GROUND := Color("dfe5ee")
const MUTED := Color("55618a")
const SIZE := Vector2(780, 1688)

static var _fonts := {}


static func font(display := false, w := 0) -> Font:
	var key := "%s%d" % [display, w]
	if not _fonts.has(key):
		var v := FontVariation.new()
		v.base_font = load("res://assets/fonts/%s.ttf" % ("Grandstander" if display else "Rubik"))
		v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w if w > 0 else (850 if display else 450)}
		_fonts[key] = v
	return _fonts[key]


static func box(bg: Color, radius := 28, drop := 0, shade := SHADE, blur := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.corner_detail = 12
	if drop > 0 or blur > 0:
		s.shadow_color = shade
		s.shadow_size = maxi(1, blur)
		s.shadow_offset = Vector2(0, drop)
	return s


static func label(text: String, size: int, color := INK, display := false, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(display))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Tek satirlik yaziyi genislige sigana kadar kucultur
static func fit(l: Label, width: float) -> Label:
	var s := l.get_theme_font_size("font_size")
	while s > 20 and l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > width: s -= 2
	l.add_theme_font_size_override("font_size", s)
	return l


static func wrap(l: Label, width: float) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	l.size.x = width
	return l


static func put(parent: Node, c: Control, x: float, y: float, w := -1.0, h := -1.0) -> Control:
	parent.add_child(c)
	c.position = Vector2(x, y)
	if w >= 0: c.size = Vector2(w, h)
	return c


static func image(path: String, w: float, h := -1.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/%s.webp" % path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var s := t.texture.get_size()
	t.size = Vector2(w, h if h > 0 else w * s.y / s.x)
	t.custom_minimum_size = t.size
	t.pivot_offset = t.size / 2
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Alti kalin, basinca inen dugme
static func button(text: String, w: float, h := 116.0, bg := AMBER, shade := AMBER_D, fg := INK, size := 44) -> PushButton:
	return PushButton.new().setup(text, w, h, bg, shade, fg, size)


## Beyaz kart; alt golgeli
static func card(w: float, h: float, radius := 56) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", box(PAPER, radius))
	p.size = Vector2(w, h)
	p.custom_minimum_size = p.size
	p.pivot_offset = p.size / 2
	return p


static func gray_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/ui/fade.gdshader")
	return m


## Renk kaybini 0..1 arasinda degistirir
static func set_fade(node: CanvasItem, v: float, time := 0.0) -> void:
	var m := node.material as ShaderMaterial
	if time <= 0.0: m.set_shader_parameter("fade", v)
	else:
		var from: float = m.get_shader_parameter("fade") if m.get_shader_parameter("fade") != null else 0.0
		node.create_tween().tween_method(func(x: float) -> void: m.set_shader_parameter("fade", x), from, v, time)


## Hedef resmini w genisligindeki kutunun ortasina koyar (engeller biraz kucuk)
static func goal_image(k: String, w: float) -> TextureRect:
	var kk := w if Board.KINDS.has(k) else w * 0.82
	var t := image(Journey.goal_art(k), kk, kk)
	return t
