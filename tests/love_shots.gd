extends SceneTree
## LOVE YOU v0.8 screenshots: menu + old 6 intro rooms + O/H tutorial + revised user final map (68×24, dark castle 40–59, new P/T) + ending.
const F := 1.0 / 60.0
const OUT := "D:/3DGame_New/work_lovefor_you/shots8/"
var g

func _init() -> void: call_deferred("_run")
func sim(n: int) -> void:
	for i in n: g._process(F)
func dn(k: int) -> void: g._key_down(k)
func up(k: int) -> void: g._key_up(k)
func snap_cam() -> void: g.cam = g._camera_target()
func shot(nm: String) -> void:
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + nm + ".png")
	print("SHOT ", nm, " lv=", g.level_i, " state=", g.state, " wh=", snappedf(g.wh.x,0.1), ",", snappedf(g.wh.y,0.1), " cam=", snappedf(g.cam.x,0.1), ",", snappedf(g.cam.y,0.1), " dark=", g.is_dark)
func loadlv(i: int) -> void:
	up(KEY_D); up(KEY_A); up(KEY_SPACE); up(KEY_B); up(KEY_N); up(KEY_M)
	g._load_level(i); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(24)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	DisplayServer.window_set_position(Vector2i(-2400, -500))
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await create_timer(0.5).timeout
	g = load("res://scenes/love_you.tscn").instantiate()
	root.add_child(g)
	await create_timer(1.3).timeout
	await shot("shot_01_menu")
	g.set_process(false)

	# old intro rooms 01–06
	loadlv(0); await shot("shot_02_room01_walk")
	loadlv(1); await shot("shot_03_room02_B_hint")
	loadlv(2); await shot("shot_04_room03_stairs_spikes")
	loadlv(3); await shot("shot_05_room04_glass_N")
	loadlv(4); await shot("shot_06_room05_glass_bridge")
	loadlv(5); dn(KEY_M); up(KEY_M); sim(26); await shot("shot_07_room06_dark_M")

	# tutorial 07
	loadlv(6); await shot("shot_08_tutorial_start")
	dn(KEY_A)
	for i in 80:
		sim(1)
		if g.launch: break
	up(KEY_A); sim(7)
	await shot("shot_09_tutorial_H_bounce")
	for i in 180:
		sim(1)
		if not g.launch and g.on_ground: break
	dn(KEY_D); dn(KEY_SPACE)
	for i in 80:
		sim(1)
		if i == 16: up(KEY_D); up(KEY_SPACE)
		if i > 25 and g.on_orange and g.on_ground: break
	dn(KEY_D); dn(KEY_SPACE)
	for i in 34: sim(1)
	await shot("shot_10_tutorial_O_jump")
	up(KEY_SPACE)
	for i in 120:
		sim(1)
		if g.state != g.St.PLAY: break
	up(KEY_D); sim(110)
	print("after tutorial → level ", g.level_i)

	# revised final 08
	loadlv(7); await shot("shot_11_final_start_P_well")
	# dark castle: before / after M at checkpoint (52,12)
	g.wh = Vector2(1050, 257); g.wh_v = Vector2.ZERO; g.on_ground = false; sim(3); snap_cam(); sim(1)
	await shot("shot_12_final_castle_dark_before_M")
	dn(KEY_M); up(KEY_M); sim(30)
	await shot("shot_13_final_castle_dark_after_M")
	# glass-ceiling checkpoint (56,4): stand on the wall top (1130,77) in glass state
	g.glass_state = true; g.glass_pass = true
	g.wh = Vector2(1130, 77); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(4); snap_cam(); dn(KEY_M); up(KEY_M); sim(6)
	await shot("shot_14_final_castle_top_glass")
	sim(100)   # let the 啦 bubble / ripples fade before the next clean shots
	# castle-west checkpoint (48,9) at (970,197) — col48 is lit
	g.glass_state = false; g.glass_pass = false
	g.wh = Vector2(970, 197); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(4); snap_cam(); sim(4)
	await shot("shot_15_final_castle_west_cp")
	sim(20)
	# left-field checkpoint (25,9) at (510,197)
	g.wh = Vector2(510, 197); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(4); snap_cam(); sim(4)
	await shot("shot_16_final_left_field_cp")
	# bottom-left field: H bumper at (21,21)
	g.wh = Vector2(390, 437); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(4); snap_cam(); sim(4)
	await shot("shot_17_final_H_bumper_ready")
	dn(KEY_D)
	for i in 80:
		sim(1)
		if g.launch: break
	up(KEY_D); sim(8)
	await shot("shot_18_final_H_bounce")
	for i in 180:
		sim(1)
		if not g.launch and g.on_ground: break
	await shot("shot_19_final_after_bounce")
	# new goal: top-middle ledge near T (32,3); walk left into BL
	g._load_level(7); g.state = g.St.PLAY; g._fade = 0.0
	g.wh = Vector2(690, 77); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(4); snap_cam(); sim(4)
	await shot("shot_20_final_goal_ledge")
	dn(KEY_A)
	for i in 100:
		sim(1)
		if g.state != g.St.PLAY: break
	up(KEY_A)
	print("final goal touch state=", g.state, " x=", g.wh.x, " y=", g.wh.y)
	await shot("shot_21_final_clear")
	sim(120)
	await shot("shot_22_ending")
	print("DONE")
	quit(0)
