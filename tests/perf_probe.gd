extends SceneTree
## Performance probe for LOVE YOU v0.8 (source runtime). Not part of exports.
var g

func _init() -> void:
	call_deferred("_run")

func report(tag: String, n: int, t0: int) -> void:
	var ms: float = (Time.get_ticks_usec() - t0) / 1000.0 / n
	print("PERF %-12s frames=%d avg=%.2f ms  fps=%.1f  process=%.2f ms  draw_calls=%d  objects=%d  prims=%d" % [
		tag, n, ms, 1000.0 / ms,
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
	])

func measure(tag: String, n: int) -> void:
	# warmup
	for i in 20:
		await process_frame
	var t0: int = Time.get_ticks_usec()
	for i in n:
		await process_frame
	report(tag, n, t0)

func _run() -> void:
	await create_timer(0.4).timeout
	print("SETTINGS vsync=", DisplayServer.window_get_vsync_mode(), " size=", DisplayServer.window_get_size(), " driver=", RenderingServer.get_current_rendering_driver_name(), " method=", RenderingServer.get_current_rendering_method())
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	DisplayServer.window_set_position(Vector2i(40, 40))
	g = load("res://scenes/love_you.tscn").instantiate()
	root.add_child(g)
	await create_timer(1.2).timeout
	await measure("menu", 180)

	g._load_level(0); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	for i in 20: g._process(1.0 / 60.0)
	await measure("room01", 180)

	g._load_level(6); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	for i in 20: g._process(1.0 / 60.0)
	await measure("tutorial07", 180)

	g._load_level(7); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	for i in 20: g._process(1.0 / 60.0)
	await measure("final08", 240)

	# final08 with main _process disabled (render only, no game logic)
	g.set_process(false)
	await measure("final08_noproc", 120)
	g.set_process(true)

	# final08 at a right-side camera, where fewer walls may be visible
	g.wh = Vector2(1100, 300); g.wh_v = Vector2.ZERO; g.cam = g._camera_target()
	await measure("final08_right", 180)

	print("PROBE_DONE")
	quit(0)
