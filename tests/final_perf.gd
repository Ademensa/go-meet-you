extends SceneTree
## v0.20 final-map real-time performance probe (1920×1080; wind-eye V lift, short gallery, spike shafts, dark crown).
var g
func _init() -> void: call_deferred("_run")
func perf(tag: String, n: int) -> void:
	for i in 12: await process_frame
	var arr: Array = []
	var prev: int = Time.get_ticks_usec()
	for i in n:
		await process_frame
		var now: int = Time.get_ticks_usec()
		arr.append((now - prev) / 1000.0); prev = now
	arr.sort()
	var total := 0.0
	for x in arr: total += x
	var over := 0
	for x in arr:
		if x > 20.0: over += 1
	print("FINAL_PERF %-18s n=%d avg=%.2fms min=%.1f p95=%.1f p99=%.1f max=%.1f >20ms=%d drawcalls=%d objects=%d prims=%d" % [tag, n, total / n, arr[0], arr[int(n * 0.95)], arr[int(n * 0.99)], arr[n - 1], over, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))])
func tp(pos: Vector2) -> void:
	g.wh = pos; g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target(); g._keys.clear()
	for i in 8: await process_frame
func _run() -> void:
	DisplayServer.window_set_position(Vector2i(-2400, -500)); DisplayServer.window_set_size(Vector2i(1920, 1080))
	await create_timer(0.6).timeout
	g = load("res://scenes/love_you.tscn").instantiate(); root.add_child(g)
	await create_timer(0.8).timeout
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	await perf("final_entry", 100)
	await tp(Vector2(2280.0, 4797.0)); await perf("final_lower_h1", 90)
	await tp(Vector2(1500.0, 4797.0)); await perf("final_lower_v", 90)
	await tp(Vector2(1850.0, 4197.0)); await perf("final_lower_bridge", 90)
	await tp(Vector2(2500.0, 4097.0)); await perf("final_lower_h2", 90)
	await tp(Vector2(2020.0, 3997.0)); await perf("final_lower_o_tail", 90)
	await tp(Vector2(1690.0, 3237.0)); await perf("final_glass_cp1", 90)
	await tp(Vector2(1250.0, 3617.0)); await perf("final_glass_gallery", 90)
	await tp(Vector2(2253.7, 3156.9)); g._do_sonar(); await perf("final_dark_sonar", 100)
	await tp(Vector2(2330.0, 2376.9)); await perf("final_wind_H", 90)
	await tp(Vector2(2400.0, 2256.9)); await perf("final_wind_eye", 90)
	await tp(Vector2(2124.0, 1657.0)); await perf("final_crown_glasswall", 90)
	await tp(Vector2(2500.0, 1657.0)); await perf("final_crown_h1", 90)
	await tp(Vector2(1430.0, 1657.0)); await perf("final_crown_trap", 90)
	await tp(Vector2(1850.0, 1157.0)); await perf("final_crown_dark_bridge", 90)
	await tp(Vector2(2360.0, 1057.0)); await perf("final_crown_dark_o", 90)
	await tp(Vector2(1930.0, 296.9)); await perf("final_summit", 90)
	# walk left/right a bit at summit + dash into the ending (real time)
	g._key_down(KEY_A); await perf("final_summit_walk", 60); g._key_up(KEY_A)
	print("FINAL_PERF_DONE")
	quit(0)
