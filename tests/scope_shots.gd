extends SceneTree
## v0.12 telescope ending screenshots. Injects a W at level 09 (18,10) for the shoot only — the shipped level has no W.
const F := 1.0 / 60.0
const OUT := "D:/3DGame_New/work_lovefor_you/scope_shots_v12/"
var g
func _init() -> void: call_deferred("_run")
func sim(n: int) -> void:
	for i in n: g._process(F)
func shot(nm: String) -> void:
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + nm + ".png")
	print("SCOPE_SHOT ", nm, " state=", g.state, " stage=", g.scope_stage, " t=", snappedf(g.scope_t,0.01), " pt=", snappedf(g.scope_pt,0.01), " zoom=", snappedf(g.cam_zoom,0.01), " black=", snappedf(g.scope_black,0.01), " wh=", g.wh.round())
func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	DisplayServer.window_set_position(Vector2i(-2400, -500)); DisplayServer.window_set_size(Vector2i(1920, 1080))
	await create_timer(0.6).timeout
	g = load("res://scenes/love_you.tscn").instantiate(); root.add_child(g)
	await create_timer(0.7).timeout
	g.set_process(false)
	# inject W far from P for the shoot (shipped 09 has none)
	g.LEVELS[8][10] = "...P..............W....."
	g._load_level(8); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(20)
	g.wh = Vector2(322.0, 217.0); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(3)
	await shot("scope_00_near_world")
	g._key_down(KEY_D)
	for i in 40:
		sim(1)
		if g.state != g.St.PLAY: break
	g._key_up(KEY_D)
	print("TRIGGERED state=", g.state, " t=", g.scope_t, " wh=", g.wh, " to=", g.scope_wh_to)
	# phase 1: zoom in on WH
	while g.scope_t < 0.55 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_01_zoom_in")
	# phase 2: WH slowly walks toward the telescope
	while g.scope_t < 1.85 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_02_walk_toward")
	while g.scope_t < 2.9 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_03_at_telescope")
	# phase 3: fade to black
	while g.scope_t < 3.62 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_04_fade_black")
	# phase 4: switch to pixel POV
	for i in 90:
		sim(1)
		if g.scope_stage == 1: break
	await shot("scope_05_pixel_black")
	while g.scope_pt < 0.55 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_06_dot")
	while g.scope_pt < 1.25 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_07_rocket_reveal")
	while g.scope_pt < 2.05 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_08_rocket_growing")
	while g.scope_pt < 3.02 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_09_rocket_full")
	while g.scope_pt < 4.35 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_10_bl_appears")
	while g.scope_pt < 5.05 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_11_bl_looks_at_us")
	while g.scope_pt < 5.85 and g.state == g.St.TELESCOPE: sim(1)
	await shot("scope_12_bl_hearts")
	# finish -> ending screen
	for i in 300:
		sim(1)
		if g.state != g.St.TELESCOPE: break
	print("FINISHED state=", g.state, " tel_end=", g.telescope_ending, " rocket_end=", g.rocket_ending, " fade=", g._fade)
	sim(60)
	await shot("scope_13_ending")
	print("SCOPE_SHOTS_DONE")
	quit(0)
