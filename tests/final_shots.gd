extends SceneTree
## v0.18 final-level showcase screenshots (baked level 12; short mixed gallery + restored O tail).
const F := 1.0 / 60.0
const OUT := "D:/3DGame_New/work_lovefor_you/final_shots/"
var g
func _init() -> void: call_deferred("_run")
func sim(n: int) -> void:
	for i in n: g._process(F)
func shot(nm: String) -> void:
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + nm + ".png")
	print("FINAL_SHOT ", nm, " wh=", g.wh.round(), " cam=", g.cam.round(), " dark=", g.is_dark)
func teleport(pos: Vector2) -> void:
	g.wh = pos; g.wh_v = Vector2.ZERO; g.on_ground = true; g.dash = false; g.launch = false
	g.cam = g._camera_target()
	for i in 10: g._process(F)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	DisplayServer.window_set_position(Vector2i(-2400, -500)); DisplayServer.window_set_size(Vector2i(1920, 1080))
	await create_timer(0.6).timeout
	g = load("res://scenes/love_you.tscn").instantiate(); root.add_child(g)
	await create_timer(0.7).timeout
	g.set_process(false)
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	await create_timer(0.15).timeout

	# 1 · entry
	g.wh = g.wh_start; g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target()
	for i in 12: g._process(F)
	await shot("final_01_entry")

	# 2 · 晶尘试炼 · r240 right platform + H1
	teleport(Vector2(2280.0, 4797.0)); await shot("final_02_lower_h1")
	# 3 · 晶尘试炼 · H1 landing + V(80,240)
	teleport(Vector2(1500.0, 4797.0)); await shot("final_03_lower_v")
	# 4 · 晶尘试炼 · V top (r210): N glass wall x99 + glass bridge over spikes
	teleport(Vector2(1850.0, 4197.0)); await shot("final_04_lower_bridge")
	# 5 · 晶尘试炼 · r205 right: H2
	teleport(Vector2(2500.0, 4097.0)); await shot("final_05_lower_h2")
	# 6 · 晶尘试炼 · restored O tail (r205→r200→r195→r190→r185)
	teleport(Vector2(2020.0, 3997.0)); await shot("final_06_lower_o_tail")

	# 7 · glass gallery cp1 ledge
	teleport(Vector2(1690.0, 3237.0)); await shot("final_07_glass_cp1")
	# 8 · new short gallery: g2 glass ledge + O pad (3 glass ledges + 3 O, not 8 steps)
	teleport(Vector2(1250.0, 3617.0)); g.glass_state = false; g.glass_pass = false
	for i in 4: g._process(F)
	await shot("final_08_glass_gallery")
	# 9 · old dark cave with M sonar + lamps
	teleport(Vector2(2253.7, 3156.9)); g._do_sonar()
	for i in 16: g._process(F)
	await shot("final_09_dark_sonar")
	# 10 · wind gallery H3 (r119)
	teleport(Vector2(2330.0, 2376.9)); await shot("final_10_wind_H")
	# 11 · wind gallery H2/B2 (r125)
	teleport(Vector2(2450.0, 2496.9)); await shot("final_11_wind_H2")
	# 11b · wind-eye: wind gallery tail is now O→r113 → V(110,113) lift → cp2 (old 6-O chain removed)
	g.bubbles.clear(); g.ripples.clear(); teleport(Vector2(2260.0, 2256.9)); await shot("final_11b_wind_eye")

	# 12 · cp2 — entrance to crown gauntlet
	teleport(Vector2(2250.0, 1756.9)); await shot("final_12_cp2")

	# 13 · 冠冕试炼 · O r88→r83 right: NEW glass wall (x96) + N marker; press N before H1
	teleport(Vector2(2124.0, 1657.0)); await shot("final_13_crown_glasswall")
	# 14 · 冠冕试炼 · r83 right end H1 (launches left; flies through the N-opened glass wall)
	teleport(Vector2(2500.0, 1657.0)); await shot("final_14_crown_h1")
	# 15 · 冠冕试炼 · H1 landing + 1-cell N trapdoor over V(71,84)
	teleport(Vector2(1430.0, 1657.0)); await shot("final_15_crown_trapdoor")
	# 16 · 冠冕试炼 · dark crown: V top (r58), M sonar → glass bridge over spikes → O
	teleport(Vector2(1850.0, 1157.0)); g._do_sonar()
	for i in 14: g._process(F)
	await shot("final_16_crown_dark_bridge")
	# 17 · 冠冕试炼 · dark O chain (r53 → r48 → r43 → r38)
	teleport(Vector2(2360.0, 1057.0)); g._do_sonar()
	for i in 14: g._process(F)
	await shot("final_17_crown_dark_o")
	# 18 · cp3 / V chimney (r38)
	teleport(Vector2(1890.0, 756.9)); await shot("final_18_v_chimney")
	# 19 · summit: left ledge, NO BL; W is the B anchor; dashed B hint points at W
	teleport(Vector2(1930.0, 296.9))
	for i in 6: g._process(F)
	await shot("final_19_summit_b_dash")

	print("FINAL_SHOTS_DONE")
	quit(0)
