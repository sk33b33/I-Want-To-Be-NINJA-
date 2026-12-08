extends SceneTree
## Art pass: gives each jungle's FloraConfig the imported CC0 fern (3D Tudor Tropical Environment
## Pack, converted by tools/art/convert_dae.py) and a per-jungle leaf tint. Run AFTER
## tools/generate_visual_pass.gd (which rewrites the flora configs).
##   godot --headless --path project -s ../tools/apply_fern_models.gd

const DIR := "res://assets/models/cc0/plants/"
const TINTS := {
	"verdant_canopy": Color(0.55, 0.72, 0.5),
	"emberwild": Color(0.75, 0.5, 0.3),
	"moonfen": Color(0.4, 0.62, 0.72),
	"stormcrag": Color(0.46, 0.62, 0.52),
}

func _initialize() -> void:
	for biome: String in TINTS:
		var path := "res://data/biomes/%s_flora.tres" % biome
		var cfg := load(path) as FloraConfig
		var models: Array[PackedScene] = [load(DIR + "tropicfern01.glb") as PackedScene]
		cfg.fern_models = models
		cfg.fern_atlas = load(DIR + "fern_atlas.png") as Texture2D
		cfg.fern_model_tint = TINTS[biome]
		ResourceSaver.save(cfg, path)
		print("fern model ", biome)
	quit()
