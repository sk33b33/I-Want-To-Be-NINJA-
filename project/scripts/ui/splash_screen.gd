class_name SplashScreen
extends Control
## Start-up sequence: three logo cards (SK33B33 production, Godot, Claude) that each fade in, hold and
## fade out, then the game's title art with a pulsing "TAP TO ENTER". Any tap / click / key / pad
## button skips the current logo (after a short grace) or enters from the title. The dojo
## (hunt board) follows. Only the boot scene shows this; coming back from a hunt goes straight to the dojo.

signal entered

const HUNT_BOARD := "res://scenes/ui/hunt_board.tscn"
const SPLASH_DIR := "res://assets/ui/splash/"
## Seconds of a logo before a tap may skip it.
const SKIP_GRACE := 0.5
const TITLE_FADE_IN := 0.9
const ENTER_FADE_OUT := 0.45

## Logo cards in order. `cover` = the art fills the screen (cropping a little on other shapes);
## otherwise it is centred on `bg` (a logo on a flat colour).
const LOGOS: Array[Dictionary] = [
	{"file": "sk33b33.png", "bg": Color(0, 0, 0), "cover": false, "fade_in": 0.8, "hold": 1.8, "fade_out": 0.8},
	{"file": "godot.jpg", "bg": Color(0.27, 0.28, 0.46), "cover": true, "fade_in": 0.8, "hold": 1.5, "fade_out": 0.8},
	{"file": "claude.png", "bg": Color(0.035, 0.055, 0.067), "cover": false, "fade_in": 0.8, "hold": 1.5, "fade_out": 0.8},
]

enum Phase { LOGOS, TITLE, LEAVING }

## Tests drive the sequence by hand with advance(); the game lets _process do it.
var manual: bool = false
var phase: Phase = Phase.LOGOS
var logo_index: int = 0
var logo_time: float = 0.0
var title_time: float = 0.0
var leave_time: float = 0.0

var _bg: ColorRect
var _picture: TextureRect
var _prompt: Label
var _fade: ColorRect  # Black veil for leaving the title.
var _textures: Dictionary = {}


## Opacity 0..1 of a card `t` seconds in: fade in, hold, fade out (pure; tested).
static func card_alpha(t: float, fade_in: float, hold: float, fade_out: float) -> float:
	if t < 0.0:
		return 0.0
	if t < fade_in:
		return t / maxf(fade_in, 0.001)
	if t < fade_in + hold:
		return 1.0
	var out := t - fade_in - hold
	return clampf(1.0 - out / maxf(fade_out, 0.001), 0.0, 1.0)


static func card_duration(card: Dictionary) -> float:
	return float(card["fade_in"]) + float(card["hold"]) + float(card["fade_out"])


## The prompt line for this device.
static func prompt_text(touch: bool) -> String:
	return "TAP TO ENTER" if touch else "CLICK OR PRESS ANY KEY TO ENTER"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless" and not Engine.has_meta("splash_test"):
		# Automated checks boot straight into the dojo.
		call_deferred("_enter")
		return
	_build()
	_show_logo()
	get_viewport().size_changed.connect(_refit)


func _build() -> void:
	_bg = ColorRect.new()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_picture = TextureRect.new()
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	_prompt = UiStyle.label(prompt_text(UiStyle.uses_touch()), 40)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_prompt.offset_top = -68.0
	_prompt.offset_bottom = -16.0
	_prompt.add_theme_font_size_override("font_size", 34)
	_prompt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_prompt.add_theme_constant_override("outline_size", 10)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.visible = false
	add_child(_prompt)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)


func _texture(file: String) -> Texture2D:
	if not _textures.has(file):
		_textures[file] = load(SPLASH_DIR + file) as Texture2D
	return _textures[file]


func _show_logo() -> void:
	var card := LOGOS[logo_index]
	_bg.color = card["bg"]
	_picture.texture = _texture(card["file"])
	_picture.modulate.a = 0.0
	_refit()


func _show_title() -> void:
	_bg.color = Color(0, 0, 0)
	_picture.texture = _texture("title.jpg")
	_picture.modulate.a = 0.0
	_prompt.visible = true
	_prompt.modulate.a = 0.0
	_refit()


## Full-bleed art covers the screen when it is at least 16:9 (crops top/bottom a little); on squarer
## screens it is centred with bars so no title or logo is cut off.
func _refit() -> void:
	if _picture == null:
		return
	var size := get_viewport_rect().size
	var wide := size.x / maxf(size.y, 1.0) >= 1.7
	var cover := true
	if phase == Phase.LOGOS:
		cover = bool(LOGOS[logo_index]["cover"])
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if (cover and wide) else TextureRect.STRETCH_KEEP_ASPECT_CENTERED


func _process(delta: float) -> void:
	if not manual:
		advance(delta)


func advance(delta: float) -> void:
	match phase:
		Phase.LOGOS:
			logo_time += delta
			var card := LOGOS[logo_index]
			if _picture:
				_picture.modulate.a = card_alpha(logo_time, card["fade_in"], card["hold"], card["fade_out"])
			if logo_time >= card_duration(card):
				_next_logo()
		Phase.TITLE:
			title_time += delta
			if _picture:
				_picture.modulate.a = clampf(title_time / TITLE_FADE_IN, 0.0, 1.0)
				# Pulses once the art is up.
				var pulse := 0.55 + 0.45 * sin(title_time * 3.2)
				_prompt.modulate.a = clampf((title_time - TITLE_FADE_IN * 0.7) / 0.5, 0.0, 1.0) * pulse
		Phase.LEAVING:
			leave_time += delta
			if _fade:
				_fade.color.a = clampf(leave_time / ENTER_FADE_OUT, 0.0, 1.0)
			if leave_time >= ENTER_FADE_OUT:
				_enter()


func _next_logo() -> void:
	logo_index += 1
	logo_time = 0.0
	if logo_index >= LOGOS.size():
		phase = Phase.TITLE
		title_time = 0.0
		if _picture:
			_show_title()
	elif _picture:
		_show_logo()


## A tap / click / key / pad button. Skips a logo (after the grace), or enters from the title.
func press() -> void:
	match phase:
		Phase.LOGOS:
			var card := LOGOS[logo_index]
			var out_start := float(card["fade_in"]) + float(card["hold"])
			if logo_time >= SKIP_GRACE and logo_time < out_start:
				logo_time = out_start  # Straight to the fade-out.
		Phase.TITLE:
			if title_time >= 0.35:
				phase = Phase.LEAVING
				leave_time = 0.0


func _input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventScreenTouch:
		pressed = (event as InputEventScreenTouch).pressed
	elif event is InputEventMouseButton:
		pressed = (event as InputEventMouseButton).pressed
	elif event is InputEventKey:
		pressed = (event as InputEventKey).pressed and not (event as InputEventKey).echo
	elif event is InputEventJoypadButton:
		pressed = (event as InputEventJoypadButton).pressed
	if pressed:
		press()
		get_viewport().set_input_as_handled()


func _enter() -> void:
	entered.emit()
	if is_inside_tree() and not Engine.has_meta("splash_test"):
		get_tree().change_scene_to_file(HUNT_BOARD)
