extends SceneTree
## Verification-only: drives the EXPORTED LOVE YOU v0.8 binary and captures its own frames.
const F := 1.0 / 60.0
const OUT := "D:/3DGame_New/work_lovefor_you/exe_shots/"
var g

func _init() -> void:
	call_deferred("_run")

func sim(n: int) -> void:
	for i in n:
		g._process(F)

func shot(nm: String) -> void:
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + nm + ".png")
	print("EXE_SHOT ", nm, " lv=", g.level_i, " state=", g.state)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	DisplayServer.window_set_position(Vector2i(-2400, -500))
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await create_timer(0.5).timeout
	g = load("res://scenes/love_you.tscn").instantiate()
	root.add_child(g)
	await create_timer(1.3).timeout
	await shot("exe_01_menu")
	g.set_process(false)
	g._load_level(0); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(24)
	await shot("exe_02_room01")
	g._key_down(KEY_D)
	for i in 150:
		sim(1)
		if g.state != g.St.PLAY:
			break
	g._key_up(KEY_D)
	print("after walking room01: state=", g.state, " level=", g.level_i, " wh=", g.wh)
	await shot("exe_03_after_walk")
	g._load_level(6); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(24)
	await shot("exe_04_tutorial07")
	g._load_level(7); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(24)
	await shot("exe_05_final08_start")
	print("EXE_SMOKE_DONE level=", g.level_i)
	quit(0)
