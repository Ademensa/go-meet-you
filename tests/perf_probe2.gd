extends SceneTree
## Frame-time distribution probe for LOVE YOU v0.8 (source runtime).
var g

func _init() -> void:
	call_deferred("_run")

func measure(tag: String, n: int) -> void:
	for i in 12:
		await process_frame
	var arr: Array = []
	var prev: int = Time.get_ticks_usec()
	for i in n:
		await process_frame
		var now: int = Time.get_ticks_usec()
		arr.append((now - prev) / 1000.0)
		prev = now
	arr.sort()
	var sum := 0.0
	for x in arr: sum += x
	var avg: float = sum / n
	var over20 := 0; var over30 := 0; var over50 := 0
	for x in arr:
		if x > 20.0: over20 += 1
		if x > 30.0: over30 += 1
		if x > 50.0: over50 += 1
	print("PERF %-18s n=%d avg=%.2fms min=%.1f p50=%.1f p95=%.1f p99=%.1f max=%.1f  >20ms:%d >30ms:%d >50ms:%d  drawcalls=%d objects=%d prims=%d" % [
		tag, n, avg, arr[0], arr[int(n * 0.5)], arr[int(n * 0.95)], arr[int(n * 0.99)], arr[n - 1],
		over20, over30, over50,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))])

func _run() -> void:
	await create_timer(0.4).timeout
	print("SETTINGS size=", DisplayServer.window_get_size(), " vsync=", DisplayServer.window_get_vsync_mode(), " driver=", RenderingServer.get_current_rendering_driver_name(), " method=", RenderingServer.get_current_rendering_method(), " max_fps=", Engine.max_fps)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	DisplayServer.window_set_position(Vector2i(40, 40))
	g = load("res://scenes/love_you.tscn").instantiate()
	root.add_child(g)
	await create_timer(1.2).timeout
	await measure("menu", 120)

	g._load_level(0); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	for i in 20: g._process(1.0 / 60.0)
	await measure("room01_idle", 120)

	g._load_level(7); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	for i in 20: g._process(1.0 / 60.0)
	await measure("final08_idle", 120)

	g._key_down(KEY_D)
	await measure("final08_walkD", 150)
	g._key_up(KEY_D)

	g._key_down(KEY_A)
	await measure("final08_walkA", 150)
	g._key_up(KEY_A)

	# dark region at castle checkpoint, with and without sonar
	g.wh = Vector2(1050, 257); g.wh_v = Vector2.ZERO; g.on_ground = false; g.cam = g._camera_target()
	for i in 5: g._process(1.0 / 60.0)
	await measure("final08_dark_idle", 90)
	g._key_down(KEY_M); g._key_up(KEY_M)
	await measure("final08_dark_M", 120)
	await measure("final08_dark_M_fade", 120)

	# playroom 07 movement
	g._load_level(6); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	for i in 20: g._process(1.0 / 60.0)
	g._key_down(KEY_A)
	await measure("tut07_walkA", 120)
	g._key_up(KEY_A)

	print("PROBE2_DONE")
	quit(0)
