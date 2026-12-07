class_name UiStyle
extends RefCounted
## Shared look for menus: dark ink panels, bone-white text, teal spirit accents.
## Sizes are large enough for thumbs on phones (min button height 64 px at 720p).

const INK := Color(0.03, 0.04, 0.045, 0.88)
const BONE := Color(0.9, 0.88, 0.8)
const MUTED := Color(0.6, 0.62, 0.6)
const SPIRIT := Color(0.35, 0.95, 0.85)
const WARNING := Color(1.0, 0.7, 0.2)
const DANGER := Color(1.0, 0.25, 0.15)
const BUTTON_HEIGHT := 64


static func panel(bg: Color = INK, border: Color = Color(0.35, 0.95, 0.85, 0.22)) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(24)
	# A soft shadow lifts the panel off the backdrop.
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 10
	p.add_theme_stylebox_override("panel", sb)
	return p


static func label(text: String, size: int = 24, color: Color = BONE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func button(text: String, accent: Color = SPIRIT) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(280, BUTTON_HEIGHT)
	b.add_theme_font_size_override("font_size", 26)
	b.add_theme_color_override("font_color", BONE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", MUTED * Color(1, 1, 1, 0.6))
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
		sb.set_content_margin_all(12)
		sb.set_border_width_all(2)
		match state:
			"normal":
				sb.bg_color = Color(0.06, 0.08, 0.08, 0.95)
				sb.border_color = accent * Color(1, 1, 1, 0.55)
			"hover", "focus":
				sb.bg_color = Color(0.09, 0.13, 0.13, 0.95)
				sb.border_color = accent
			"pressed":
				sb.bg_color = accent * Color(0.35, 0.35, 0.35, 1.0)
				sb.border_color = accent
			"disabled":
				sb.bg_color = Color(0.05, 0.05, 0.05, 0.8)
				sb.border_color = Color(1, 1, 1, 0.08)
		b.add_theme_stylebox_override(state, sb)
	return b


## A thin glowing rule with a centre diamond, used under menu titles.
static func divider(color: Color = SPIRIT) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 14)
	c.draw.connect(func() -> void:
		var w := c.size.x
		var y := c.size.y * 0.5
		c.draw_polyline(PackedVector2Array([Vector2(0, y), Vector2(w * 0.5 - 12, y)]), color * Color(1, 1, 1, 0.5), 2.0)
		c.draw_polyline(PackedVector2Array([Vector2(w * 0.5 + 12, y), Vector2(w, y)]), color * Color(1, 1, 1, 0.5), 2.0)
		c.draw_colored_polygon(PackedVector2Array([Vector2(w * 0.5, y - 7), Vector2(w * 0.5 + 7, y), Vector2(w * 0.5, y + 7), Vector2(w * 0.5 - 7, y)]), color))
	return c


## Dim layer with a dark vignette (clearer centre) for in-hunt menus; also blocks input.
static func vignette_backdrop(alpha: float = 0.55) -> Control:
	var r := dim_backdrop(alpha * 0.8)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.35, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0.02, 0.03, 0.75)])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	var v := TextureRect.new()
	v.texture = tex
	v.stretch_mode = TextureRect.STRETCH_SCALE
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(v)
	return r


## Full-screen dim layer that blocks input to the game behind it.
static func dim_backdrop(alpha: float = 0.6) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0, 0, 0, alpha)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	return r


static func centered(child: Control) -> CenterContainer:
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(child)
	return c


static func uses_touch() -> bool:
	return DisplayServer.is_touchscreen_available() or Input.emulate_touch_from_mouse
