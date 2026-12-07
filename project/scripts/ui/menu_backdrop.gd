class_name MenuBackdrop
extends Control
## Painted night-jungle backdrop for the dojo and menus (art pass 5D): the menu_backdrop shader plus
## a few drifting fireflies (CPU particles, fewer on Low). Sits behind everything, ignores input.

const FIREFLIES_LOW := 8
const FIREFLIES_HIGH := 24


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sky := ColorRect.new()
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/menu_backdrop.gdshader") as Shader
	sky.material = mat
	add_child(sky)
	var flies := CPUParticles2D.new()
	flies.name = "Fireflies"
	flies.amount = FIREFLIES_LOW if QualityProfile.tier() == &"low" else FIREFLIES_HIGH
	flies.lifetime = 9.0
	flies.preprocess = 9.0
	flies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	flies.emission_rect_extents = Vector2(700, 160)
	flies.position = Vector2(640, 520)
	flies.direction = Vector2(0, -1)
	flies.spread = 70.0
	flies.initial_velocity_min = 6.0
	flies.initial_velocity_max = 18.0
	flies.gravity = Vector2.ZERO
	flies.scale_amount_min = 1.5
	flies.scale_amount_max = 3.2
	flies.color = Color(0.55, 1.0, 0.8, 0.8)
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	flies.color_ramp = fade
	add_child(flies)
