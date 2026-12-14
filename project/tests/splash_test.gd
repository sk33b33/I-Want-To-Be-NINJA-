extends TestCase
## Start-up sequence: SK33B33 → Godot → Claude logo cards (fade in, hold, fade out), then the title
## art with "TAP TO ENTER"; the icon set exists for the app, Android and Windows builds.


func _splash() -> SplashScreen:
	Engine.set_meta("splash_test", true)
	var sp := (load("res://scenes/ui/splash.tscn") as PackedScene).instantiate() as SplashScreen
	sp.manual = true
	add_node(sp)
	return sp


func test_card_fades_in_holds_and_fades_out() -> void:
	check_near(SplashScreen.card_alpha(0.0, 1.0, 2.0, 1.0), 0.0, 0.001, "starts invisible")
	check_near(SplashScreen.card_alpha(0.5, 1.0, 2.0, 1.0), 0.5, 0.001, "fading in")
	check_near(SplashScreen.card_alpha(2.0, 1.0, 2.0, 1.0), 1.0, 0.001, "held")
	check_near(SplashScreen.card_alpha(3.5, 1.0, 2.0, 1.0), 0.5, 0.001, "fading out")
	check_near(SplashScreen.card_alpha(9.0, 1.0, 2.0, 1.0), 0.0, 0.001, "gone")
	for card in SplashScreen.LOGOS:
		check(float(card["fade_in"]) > 0.0 and float(card["fade_out"]) > 0.0, "%s really fades both ways" % card["file"])
		check(ResourceLoader.exists(SplashScreen.SPLASH_DIR + String(card["file"])), "%s ships" % card["file"])
	check(ResourceLoader.exists(SplashScreen.SPLASH_DIR + "title.jpg"), "title art ships")
	Engine.remove_meta("splash_test")


func test_logos_run_in_order_then_the_title_waits_for_a_tap() -> void:
	var sp := _splash()
	await process_frames(2)
	var order: Array[String] = []
	var guard := 0
	while sp.phase == SplashScreen.Phase.LOGOS and guard < 5000:
		if order.is_empty() or order[-1] != SplashScreen.LOGOS[sp.logo_index]["file"]:
			order.append(SplashScreen.LOGOS[sp.logo_index]["file"])
		sp.advance(0.1)
		guard += 1
	check(order == ["sk33b33.png", "godot.jpg", "claude.png"], "SK33B33, then Godot, then Claude (%s)" % [order])
	check(sp.phase == SplashScreen.Phase.TITLE, "then the title screen")
	sp.advance(5.0)
	check(sp.phase == SplashScreen.Phase.TITLE, "the title waits for the player")
	var entered := [false]
	sp.entered.connect(func() -> void: entered[0] = true)
	sp.press()
	check(sp.phase == SplashScreen.Phase.LEAVING, "a tap starts leaving")
	sp.advance(SplashScreen.ENTER_FADE_OUT + 0.1)
	check(entered[0], "and then enters the dojo")
	Engine.remove_meta("splash_test")


func test_a_tap_skips_a_logo_only_after_the_grace_and_not_during_fade_out() -> void:
	var sp := _splash()
	await process_frames(2)
	sp.advance(0.1)
	sp.press()
	check_near(sp.logo_time, 0.1, 0.001, "too early: ignored")
	sp.advance(SplashScreen.SKIP_GRACE)
	sp.press()
	var card := SplashScreen.LOGOS[0]
	check(sp.logo_time >= float(card["fade_in"]) + float(card["hold"]), "skipped to the fade-out")
	sp.advance(0.4)
	sp.press()
	check(sp.logo_index == 0, "pressing during the fade-out does not skip the next logo")
	Engine.remove_meta("splash_test")


func test_the_prompt_says_tap_on_touch_and_click_on_pc() -> void:
	check(SplashScreen.prompt_text(true) == "TAP TO ENTER", "touch")
	check(SplashScreen.prompt_text(false).contains("CLICK"), "pc")


func test_the_game_boots_into_the_splash_and_the_icon_set_exists() -> void:
	check(String(ProjectSettings.get_setting("application/run/main_scene")) == "res://scenes/ui/splash.tscn", "boot scene is the splash")
	var icon := load("res://assets/icon.png") as Texture2D
	check(icon != null and icon.get_width() == 512, "512 px app icon")
	check(String(ProjectSettings.get_setting("application/config/icon")) == "res://assets/icon.png", "project icon set")
	for f in ["icon_192.png", "icon_adaptive_foreground.png", "icon_adaptive_background.png", "icon_adaptive_monochrome.png"]:
		check(ResourceLoader.exists("res://assets/" + f), "%s exists" % f)
	var fg := load("res://assets/icon_adaptive_foreground.png") as Texture2D
	check(fg != null and fg.get_width() == 432 and fg.get_height() == 432, "adaptive layers are 432 px")
	var cfg := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(cfg.contains("adaptive_foreground_432x432=\"res://assets/icon_adaptive_foreground.png\""), "Android preset uses the adaptive icon")
	check(cfg.contains("application/icon=\"res://assets/icon.ico\""), "Windows preset uses the icon")
