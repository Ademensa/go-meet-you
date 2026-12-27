extends SceneTree
## LOVE YOU v0.9 screenshots: menu, new V tutorial 09, H+V combo 10, rocket finale 11 + launch cutscene + ending.
const F := 1.0 / 60.0
const OUT := "D:/3DGame_New/work_lovefor_you/shots9/"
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
	print("SHOT ", nm, " lv=", g.level_i, " state=", g.state, " wh=", snappedf(g.wh.x,0.1), ",", snappedf(g.wh.y,0.1), " cam=", snappedf(g.cam.x,0.1), ",", snappedf(g.cam.y,0.1), " zoom=", snappedf(g.cam_zoom,0.01), " cut=", snappedf(g.cut_t,0.01))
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
	await shot("shot_01_menu_v09")
	g.set_process(false)

	# ---- 09 V tutorial ----
	loadlv(8); await shot("shot_02_v09_level09_start")
	dn(KEY_D)
	for i in 240:
		sim(1)
		if g.launch_vert: break
	up(KEY_D); sim(11)
	await shot("shot_03_v09_level09_V_launch")
	for i in 100:
		sim(1)
		if g.state != g.St.PLAY: break
	sim(14); await shot("shot_04_v09_level09_clear")
	sim(110)

	# ---- 10 H + V combo (32x14) ----
	loadlv(9); await shot("shot_05_v09_level10_start")
	dn(KEY_A)
	for i in 200:
		sim(1)
		if g.launch and not g.launch_vert: break
	up(KEY_A); sim(20)
	await shot("shot_06_v09_level10_H_flight")
	for i in 200:
		sim(1)
		if not g.launch and g.on_ground: break
	sim(12); await shot("shot_07_v09_level10_landed_right")
	dn(KEY_A)
	for i in 240:
		sim(1)
		if g.launch_vert: break
	up(KEY_A); sim(26)
	await shot("shot_08_v09_level10_V_flight")
	for i in 120:
		sim(1)
		if g.state != g.St.PLAY: break
	sim(20); await shot("shot_09_v09_level10_clear")
	sim(110)

	# ---- 11 rocket finale: real play path ----
	loadlv(10); await shot("shot_10_v09_level11_start")
	dn(KEY_A)
	for i in 240:
		sim(1)
		if g.launch_vert: break
	up(KEY_A); sim(14)
	await shot("shot_11_v09_level11_V_launch_in_tower")
	dn(KEY_D)
	for i in 240:
		sim(1)
		if g.on_ground and not g.launch: break
	sim(8); await shot("shot_12_v09_level11_on_ledge")
	dn(KEY_SPACE)
	for i in 16: sim(1)
	dn(KEY_D)
	for i in 10: sim(1)
	up(KEY_SPACE)
	for i in 120:
		sim(1)
		if g.on_ground: break
	sim(10); await shot("shot_13_v09_level11_on_bridge")
	dn(KEY_D)
	for i in 480:
		sim(1)
		if g.state != g.St.PLAY: break
	up(KEY_D)
	print("reached goal: state=", g.state, " cut_t=", g.cut_t)
	# cutscene keyframes
	sim(28)        # ~t=0.47: BL moved into rocket, WH starts to get pushed
	await shot("shot_14_v09_cut_BL_right")
	for i in 60: sim(1)   # t≈1.47: glass shattering, camera starting to pan
	await shot("shot_15_v09_cut_push_glass")
	for i in 30: sim(1)   # t≈1.97: all glass gone, panning right/zoom out
	await shot("shot_16_v09_cut_view_pan")
	for i in 42: sim(1)   # t≈2.67: rocket lifting
	await shot("shot_17_v09_cut_liftoff")
	for i in 45: sim(1)   # t≈3.42: rocket rising
	await shot("shot_18_v09_cut_rocket_up")
	for i in 42: sim(1)   # t≈4.12: fading
	await shot("shot_19_v09_cut_rocket_fade")
	for i in 70:
		sim(1)
		if g.state != g.St.LAUNCH: break
	sim(30); await shot("shot_20_v09_ending_rocket")
	print("SHOTS09_DONE")
	quit(0)
