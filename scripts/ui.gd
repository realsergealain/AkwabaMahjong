extends RefCounted
## Petites fabriques d'éléments d'interface.

const CREAM := Color("fff4da")
const GOLD := Color("ffd257")
const BROWN := Color("4a2208")

static var _bold: FontVariation


static func font() -> Font:
	if _bold == null:
		_bold = FontVariation.new()
		_bold.base_font = ThemeDB.fallback_font
		_bold.variation_embolden = 0.9
	return _bold


static func label(text: String, size: int, color := CREAM, outline := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_override("font", font())
	if outline > 0:
		l.add_theme_constant_override("outline_size", outline)
		l.add_theme_color_override("font_outline_color", Color("2a1003"))
	return l


static func image(name: String, size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/%s.png" % name)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put(t, Vector2.ZERO, size)
	return t


static func put(c: Control, pos: Vector2, size: Vector2) -> void:
	c.position = pos
	c.size = size
	c.pivot_offset = size / 2.0


## Bouton image avec effet d'enfoncement.
static func button(name: String, size: Vector2, action: Callable, text := "", font_size := 54) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = load("res://assets/%s.png" % name)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.focus_mode = Control.FOCUS_NONE
	put(b, Vector2.ZERO, size)
	if text != "":
		var l := label(text, font_size, Color.WHITE, 12)
		l.name = "Text"
		put(l, Vector2(0, -size.y * 0.08), size)
		b.add_child(l)
	b.button_down.connect(func() -> void: b.create_tween().tween_property(b, "scale", Vector2.ONE * 0.9, 0.07))
	b.button_up.connect(func() -> void: b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	b.pressed.connect(action)
	return b
