extends SceneTree
## Art pass: gives each jungle's FloraConfig its imported (CC0) boulder models. Run AFTER
## tools/generate_visual_pass.gd (which rewrites the flora configs).
##   godot --headless --path project -s ../tools/apply_rock_models.gd

const DIR := "res://assets/models/cc0/rocks/"
const MODELS := ["smallstone01", "stone01", "squarerock01", "grouprocks01"]

func _initialize() -> void:
	for biome: String in ["verdant_canopy", "emberwild", "moonfen", "stormcrag"]:
		var path := "res://data/biomes/%s_flora.tres" % biome
		var cfg := load(path) as FloraConfig
		var models: Array[PackedScene] = []
		for m: String in MODELS:
			models.append(load(DIR + m + ".glb") as PackedScene)
		cfg.rock_models = models
		ResourceSaver.save(cfg, path)
		print("rock models ", biome, " x", models.size())
	quit()
