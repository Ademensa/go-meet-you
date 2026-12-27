extends Node
## Verification-only autoload for the EXPORTED LOVE YOU v0.25 build (12 levels; newest USER final map bottom redesign: 10784 rock, 91 O, 22 H, 14 V, 243 G, 27 L, 59 ^, 79 <, 70 >, 8 v, 6 N, 0 B; menu bottom version line removed; v0.24 captions + continuous playlist kept).
## Does nothing unless env LOVEYOU_SMOKE=1. Drives the real game scene, covers 09/10 + rocket 11 + final mountain 12 + telescope ending.
const F := 1.0 / 60.0
const OUT := "D:/3DGame_New/work_lovefor_you/exe_shots25/"
var g
var ok_count := 0
var fail_count := 0

func check(cond: bool, msg: String) -> void:
	if cond:
		ok_count += 1
		print("EXE_PASS ", msg)
	else:
		fail_count += 1
		print("EXE_FAIL ", msg)

func _ready() -> void:
	if OS.get_environment("LOVEYOU_SMOKE") != "1":
		return
	call_deferred("_run")

func sim(n: int) -> void:
	for i in n:
		g._process(F)

func tp(pos: Vector2) -> void:
	g.wh = pos; g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target(); g._keys.clear()
	for i in 10: await get_tree().process_frame

func shot(nm: String) -> void:
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + nm + ".png")
	print("EXE_SHOT ", nm, " lv=", g.level_i, " state=", g.state, " cut=", snappedf(g.cut_t, 0.01))

func perf(tag: String, n: int) -> void:
	for i in 15:
		await get_tree().process_frame
	var arr: Array = []
	var prev: int = Time.get_ticks_usec()
	for i in n:
		await get_tree().process_frame
		var now: int = Time.get_ticks_usec()
		arr.append((now - prev) / 1000.0)
		prev = now
	arr.sort()
	var total := 0.0
	for x in arr:
		total += x
	var over20 := 0
	for x in arr:
		if x > 20.0:
			over20 += 1
	print("EXE_PERF %-16s n=%d avg=%.2fms min=%.1f p95=%.1f p99=%.1f max=%.1f >20ms=%d drawcalls=%d objects=%d prims=%d" % [
		tag, n, total / n, arr[0], arr[int(n * 0.95)], arr[int(n * 0.99)], arr[n - 1], over20,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))])

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	DisplayServer.window_set_position(Vector2i(-2400, -500))
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await get_tree().create_timer(2.2).timeout
	g = get_tree().current_scene
	print("EXE_SMOKE scene=", g)
	if g == null:
		print("EXE_FAIL no current scene")
		get_tree().quit(1)
		return
	check(g.level_i == 0 and g.state == g.St.MENU, "boots to menu")
	check(g.LEVELS.size() == 12, "12 levels in exported build (11 rocket restored + 12 final mountain)")
	await shot("exe_01_menu_v09")
	await perf("menu", 90)
	g.set_process(false)

	# room 01 still playable
	g._load_level(0); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(24)
	g._key_down(KEY_D)
	for i in 480:
		sim(1)
		if g.state != g.St.PLAY:
			break
	g._key_up(KEY_D)
	check(g.state == g.St.CLEAR, "room 01 still clears in exported build")
	sim(120)
	check(g.level_i == 1, "level auto-advance works")

	# v0.10 dark overlay: 06 whole-room mask + 08 column block converted to per-cell cells
	g._load_level(5); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(24)
	check(g.dark_cells.size() == 312 and g.is_dark, "06 whole-room dark overlay loads (312 cells)")
	g._load_level(7); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(24)
	check(g.dark_cells.size() == 264 and g._in_dark(Vector2i(49, 10)) and not g._in_dark(Vector2i(48, 10)), "08 dark overlay mask loads (264 cells, cols 49–59)")
	check(not g.walls.has(Vector2i(2, 9)) and g.LEVELS[7][8].substr(2, 1) == "O" and g.LEVELS[7][9].substr(0, 4) == "....", "v0.22: 08 block (2,9) deleted; O(2,8) remains; row9 starts with 4 dots")

	# 09 V tutorial: walk onto V → straight up → BL
	g._load_level(8); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(24)
	await shot("exe_02_v09_level09_start")
	check(g.gc == 24 and g.gr == 13 and g.v_orange.has(Vector2i(8, 11)), "loads new 09 V tutorial (24×13, V at 8,11)")
	check(g.telescopes.is_empty(), "09 has no W; the only built-in telescope is on the final mountain summit")
	g._key_down(KEY_D)
	for i in 240:
		sim(1)
		if g.launch_vert:
			break
	g._key_up(KEY_D)
	check(g.launch_vert and absf(g.wh.x - 170.0) <= 2.2, "V launcher fires straight up at its centre (x=%.1f)" % g.wh.x)
	sim(11)
	await shot("exe_03_v09_V_flight")
	for i in 120:
		sim(1)
		if g.state == g.St.CLEAR:
			break
	check(g.state == g.St.CLEAR, "V vertical flight passes BL → CLEAR")
	sim(120)
	check(g.level_i == 9, "09 → 10 auto-advance")

	# 10 combo 32x14: H left → land right → V → BL
	check(g.gc == 32 and g.gr == 14, "loads 10 combo 32×14")
	await shot("exe_04_v09_level10_start")
	g._key_down(KEY_A)
	for i in 200:
		sim(1)
		if g.launch and not g.launch_vert:
			break
	g._key_up(KEY_A)
	check(g.launch and g.launch_dir > 0.0, "H bumper launches right")
	sim(20)
	await shot("exe_05_v09_level10_H_flight")
	for i in 220:
		sim(1)
		if not g.launch and g.on_ground:
			break
	check(g.on_ground and g.wh.x > 530.0, "H flight lands right of the 12-cell pit (x=%.1f)" % g.wh.x)
	g._key_down(KEY_A)
	for i in 240:
		sim(1)
		if g.launch_vert:
			break
	g._key_up(KEY_A)
	check(g.launch_vert and absf(g.wh.x - 490.0) <= 2.2, "step onto V → vertical launch (x=%.1f)" % g.wh.x)
	for i in 150:
		sim(1)
		if g.state == g.St.CLEAR:
			break
	check(g.state == g.St.CLEAR, "V flight reaches BL above → CLEAR")
	sim(120)
	check(g.level_i == 10 and g.gc == 68 and g.gr == 24, "10 → 11 升空 · 火箭 loads (restored 68×24 story level)")
	await shot("exe_06_v025_rocket_start")
	check(g.v_orange.has(Vector2i(3, 23)) and g.glass.size() == 40 and g.h_orange.size() == 4 and g.orange.size() == 18 and g.dark_cells.size() == 264, "rocket level restored: V(3,23), 40 glass, 4 H, 18 O, 264-cell dark overlay")
	check(g.checkpoint_done == [true, false, false, false] and g.checkpoints.size() == 4 and g.checkpoint_spawn.distance_to(g.wh_start) < 1.0, "rocket: original checkpoint rule restored (cp0 auto-active; top-row CHECKPOINT_CELLS; respawn at P)")
	# old rocket flow: V tower → D ledge → jump+D glass bridge → walk to T → special cutscene → rocket ending
	g._key_down(KEY_A)
	for i in 220:
		sim(1)
		if g.launch_vert: break
	g._key_up(KEY_A)
	check(g.launch_vert, "rocket: V fires up the left-tower shaft")
	g._key_down(KEY_D)
	for i in 240:
		sim(1)
		if g.on_ground and not g.launch: break
	check(g.on_ground and g.wh.y < 180.0 and g.wh.x > 80.0, "rocket: holding D lands WH on the right ledge (x=%.1f, y=%.1f)" % [g.wh.x, g.wh.y])
	sim(10)
	g._key_down(KEY_SPACE)
	for i in 16: sim(1)
	g._key_down(KEY_D)
	for i in 10: sim(1)
	g._key_up(KEY_SPACE)
	for i in 120:
		sim(1)
		if g.on_ground: break
	check(g.on_ground and g.wh.y < 145.0 and g.wh.x > 100.0 and g.glass_state == false, "rocket: jump + D lands on the glass bridge (x=%.1f, y=%.1f)" % [g.wh.x, g.wh.y])
	await shot("exe_07_v025_rocket_bridge")
	for i in 480:
		sim(1)
		if g.state != g.St.PLAY: break
	g._key_up(KEY_D)
	check(g.state == g.St.LAUNCH and g.rocket_cut, "rocket: walking to T starts the special launch cutscene")
	sim(150)
	await shot("exe_08_v025_rocket_cut")
	for i in 300:
		sim(1)
		if g.state != g.St.LAUNCH: break
	check(g.state == g.St.ENDING and g.rocket_ending and g.rocket_off <= -555.0, "rocket cutscene ends at the rocket ending: BL (and the rocket) left Earth")
	sim(30)
	await shot("exe_09_v025_rocket_ending")
	g._key_down(KEY_ENTER); g._key_up(KEY_ENTER); sim(30)
	check(g.state == g.St.PLAY and g.level_i == 11 and g.gc == 200 and g.gr == 256 and not g.has_bl and g.telescopes == [Vector2i(104, 14)], "Enter on rocket ending → 终章「山心」 (level 12, 200×256): BL is gone, W=(104,14) replaces BL")
	check(g.checkpoint_done == [false, false, false, false] and g.bl == Vector2(2090.0, 297.0) and g.LEVELS[11][14].substr(101, 1) == ".", "final: 4 unvisited checkpoints; no T/BL at (101,14); B anchor is the telescope at (2090,297)")
	await shot("exe_10_v025_mountain_entry")
	check(g.walls.size() == 10784 and g.telescopes == [Vector2i(104, 14)] and g.checkpoints.size() == 4 and g.checkpoint_done == [false, false, false, false], "final mountain v0.25 USER MAP: 10,784 rock cells · W at (104,14) · 4 unvisited checkpoints")
	check(g.FINAL_WALL_TEXT == "去山顶找望远镜" and g.FAST_PATH_TEXT == "快速上山通道左转" and g.FINAL_WALL_CENTER == Vector2(460.0, 4950.0) and g.walls.has(Vector2i(23, 247)), "v0.23: spawn wall plaque = 去山顶找望远镜 + 快速上山通道左转 (world 460,4950 on rock cell 23,247), no top HUD banner")
	check(g.KEY_HINT_TITLE == "操作键位" and ("A / D" in g.KEY_HINT_LINE1) and ("空格" in g.KEY_HINT_LINE1) and ("B" in g.KEY_HINT_LINE2) and ("Esc" in g.KEY_HINT_LINE2), "v0.24 level 01 key legend: 操作键位 — A/D or ←/→ move; Space/W/↑ jump; B/N/M/R/Esc")
	check(g.SPAWN_QUOTE_LEVELS == [1, 3, 5] and g.SPAWN_QUOTE_TEXTS[0] == "只要能够见到你，便没有事物能阻挡我来到你身边" and g.SPAWN_QUOTE_TEXTS[1] == "我对你的爱，让我穿过阻碍" and g.SPAWN_QUOTE_TEXTS[2] == "你的声音穿过黑暗给我带来光明", "v0.24 spawn quotes: 02/04/06 exact sentences")
	check(g.BGM_PLAYLIST == ["title", "day", "night", "battle"] and not g._bgm_cache["title"].loop and not g._bgm_cache["day"].loop and not g._bgm_cache["night"].loop and not g._bgm_cache["battle"].loop and g.bgm.finished.is_connected(g._on_bgm_finished), "v0.24 music: continuous playlist title→day→night→battle; loop=false; advances only on finished (no per-level / dark / height switching)")
	check(g.v_orange.has(Vector2i(98, 250)) and g.v_orange.has(Vector2i(103, 245)) and g.v_orange.has(Vector2i(59, 254)) and g.h_orange.has(Vector2i(120, 239)) and g.h_orange.has(Vector2i(52, 243)) and g.h_orange.has(Vector2i(69, 246)) and g.h_orange.has(Vector2i(70, 250)) and g.orange.has(Vector2i(48, 253)) and g.orange.has(Vector2i(57, 251)) and g.orange.has(Vector2i(61, 248)) and g.glass.has(Vector2i(59, 238)) and g.spikes_l.has(Vector2i(99, 232)) and g.spikes_v.has(Vector2i(98, 231)), "v0.25 newest bottom: V(98,250)(103,245)(59,254); H(120..123,239)(52,243)(69,246)(70,250); O(48,253)(57,251)(61,248); G x59 column; spikes")
	check(g.v_orange.has(Vector2i(38, 196)) and g.v_orange.has(Vector2i(51, 147)) and g.v_orange.has(Vector2i(53, 215)) and g.v_orange.has(Vector2i(11, 254)) and g.v_orange.has(Vector2i(12, 255)) and g.h_orange.has(Vector2i(45, 12)) and g.h_orange.has(Vector2i(45, 13)) and g.h_orange.has(Vector2i(48, 14)) and g.h_orange.has(Vector2i(35, 147)) and g.h_orange.has(Vector2i(12, 215)) and g.glass.has(Vector2i(51, 6)) and g.glass.has(Vector2i(37, 149)) and g.glass.has(Vector2i(48, 196)) and g.spikes_v.has(Vector2i(11, 218)), "v0.23 USER fast path elements: new V(38,196) V(51,147) V(53,215) V(11/12,254..255); new H(45,12/13) H(48,14) H(35,147) H(12,215); top G(51,6), left glass zigzag (37,149), G block (48,196..199); v(11,218)")
	var f11s := ""
	for row in g.LEVELS[11]: f11s += str(row)
	check(f11s.count("O") == 91 and f11s.count("H") == 22 and f11s.count("V") == 14 and f11s.count("G") == 243 and f11s.count("L") == 27 and f11s.count("^") == 59 and f11s.count("<") == 79 and f11s.count(">") == 70 and f11s.count("v") == 8 and f11s.count("N") == 6 and f11s.count("B") == 0, "v0.23 USER MAP counts: 88 O · 17 H · 11 V · 187 glass · 28 lamps · 58 ^ · 70 < · 68 > · 5 v · 6 N · 0 B")
	check(g.LEVELS[11][240].substr(80, 1) == "V" and g.LEVELS[11][113].substr(110, 1) == "V" and g.LEVELS[11][200].substr(98, 1) == "<" and g.LEVELS[11][83].substr(70, 3) == "#G#" and g.LEVELS[11][84].substr(71, 1) == "V", "v0.20: lower V(80,240), wind-eye V(110,113), crown trapdoor V(71,84); old V(98,200) = corner side spike")
	check(g.LEVELS[11][239].substr(122, 2) == "HH" and g.LEVELS[11][204].substr(132, 2) == "HH" and g.LEVELS[11][82].substr(127, 2) == "HH", "new gauntlets: lower H1(122..123,239) + lower H2(132..133,204) + crown H1(127..128,82)")
	check(g.LEVELS[11][206].substr(99, 1) == "G" and g.LEVELS[11][209].substr(99, 1) == "G" and g.LEVELS[11][58].substr(100, 12) == "GGGGGGGGGGGG" and g.LEVELS[11][210].substr(100, 12) == "GGGGGGGGGGGG" and g.LEVELS[11][59].substr(100, 12) == "^^^^^^^^^^^^" and g.LEVELS[11][211].substr(100, 12) == "^^^^^^^^^^^^", "new gauntlets: N glass wall (x99) + glass bridges r58/r210 with spike pits (r59/r211) underneath")
	check(g.LEVELS[11][160].substr(81, 1) == "M" and g.LEVELS[11][161].substr(82, 1) == "M" and g.LEVELS[11].size() == 256 and g.gc == 200, "user edit baked in: 200×256, M markers added at (81,160) & (82,161)")
	check(g.spikes_l.size() == 79 and g.spikes_r.size() == 70 and g.spikes_v.size() == 8, "v0.25 directional spikes loaded: 79 '<' + 70 '>' + 8 'v'")
	check(g.spikes_r.has(Vector2i(88, 19)) and g.spikes_l.has(Vector2i(90, 19)) and g.spikes_r.has(Vector2i(88, 36)) and g.spikes_l.has(Vector2i(90, 36)) and g.LEVELS[11][19].substr(87, 7) == "#>.<###" and g.LEVELS[11][36].substr(87, 7) == "#>.<###", "v0.21 summit spike shaft: walls x87..93 rows13..36, side spikes x88 '>' / x90 '<' rows19..36")
	check(g.spikes_r.has(Vector2i(70, 59)) and g.spikes_l.has(Vector2i(72, 59)) and g.spikes_r.has(Vector2i(79, 213)) and g.spikes_l.has(Vector2i(81, 213)) and g.spikes_l.has(Vector2i(98, 200)) and g.spikes_l.has(Vector2i(61, 176)) and g.spikes_l.has(Vector2i(115, 53)) and g.spikes_v.has(Vector2i(101, 161)), "v0.19 wall-spike shafts (crown 70>/72< rows59..79, lower 79>/81< rows213..238) + corner side spikes + ceiling spikes present")
	g._load_level(11); g.state = g.St.PLAY; g.hurt_cd = 0.0; g.hurt_count = 0
	g.wh = Vector2(1586.0, 4275.0); g._check_spikes()
	check(g.hurt_count == 1, "v0.19 exported build: '>' side-spike hazard rect works")
	g.hurt_cd = 0.0; g.hurt_count = 0; g.wh = Vector2(1454.0, 1595.0); g._check_spikes()
	check(g.hurt_count == 1, "v0.19 exported build: '<' side-spike hazard rect works")
	check(g.LEVELS[11][79].substr(96, 1) == "G" and g.LEVELS[11][82].substr(96, 1) == "G" and g.LEVELS[11][87].substr(93, 6) == "^^^^^^" and g.LEVELS[11][183].substr(62, 13) == "GGGGGGGGGGGGG" and g.LEVELS[11][181].substr(57, 4) == "OOOO" and g.LEVELS[11][176].substr(63, 4) == "OOOO" and g.LEVELS[11][169].substr(70, 4) == "OOOO", "v0.19: N-gated H glass wall + fall spikes; gallery = 3 glass ledges (r183/r181/r169) + 3 O pads, old 8-step stair & V(98,200) removed")
	check(g.LEVELS[11][113].substr(95, 15) == "###############" and g.LEVELS[11][88].substr(110, 1) == "." and g.LEVELS[11][88].substr(111, 6) == "######" and g.LEVELS[11][88].substr(99, 4) == "OOOO" and g.LEVELS[11][119].substr(129, 4) == "OOOO" and g.LEVELS[11][108].substr(110, 4) != "OOOO" and g.LEVELS[11][93].substr(119, 4) != "OOOO", "v0.20 wind-eye: r113 floor x95..109+V at 110; cp2 floor hole x110; restored r88 O(99..102) + moved B3 O(129..132); old r108/r93 O pads gone")
	check(g.dark_cells.size() == 3809 and g._in_dark(Vector2i(110, 150)) and not g._in_dark(Vector2i(110, 130)) and g._in_dark(Vector2i(100, 50)) and g._in_dark(Vector2i(110, 58)) and not g._in_dark(Vector2i(110, 40)), "v0.17 final: two dark zones — M cave 2093 + dark crown 1716 = 3809 cells (M sonar needed on the crown bridge/O chain)")
	# glass gallery (N) — state checks + screenshot inside the chamber
	g._toggle_glass()
	check(g.glass_pass and not g._collides(g._center_of(Vector2i(76, 183)), g.wh), "final glass gallery: N makes the glass wall passable")
	g._toggle_glass()
	check(not g.glass_pass and g._collides(g._center_of(Vector2i(76, 183)), g.wh), "final glass gallery: N again makes the glass ledges solid")
	g.wh = Vector2(1250.0, 3617.0); g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target(); sim(12)
	await shot("exe_11_v025_glass_chamber")

	# dark M cave
	g.wh = Vector2(2253.7, 3156.9); g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target(); sim(8)
	g._do_sonar(); sim(16)
	check(g.is_dark and g.wall_rev.size() > 0 and g.ripples.size() > 0, "final dark cave: M sonar reveals walls (%d lit)" % g.wall_rev.size())
	await shot("exe_12_v025_dark_sonar")

	# H wind gallery: A3 (r119) → walk left into H → fly right → B3
	g.wh = Vector2(2330.0, 2376.9); g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target(); sim(8)
	await shot("exe_13_v025_wind_H")
	g._key_down(KEY_A)
	var hl := false
	for i in 220:
		sim(1)
		if g.launch: hl = true; break
	g._key_up(KEY_A)
	check(hl and g.launch_dir > 0.0 and not g.launch_vert, "final H: walking left into H launches WH right")
	for i in 400:
		sim(1)
		if not g.launch and g.on_ground: break
	check(g.on_ground and absf(g.wh.x - 2812.0) < 12.0 and absf(g.wh.y - 2376.9) < 2.0, "final H: flight crosses the gap, stops at far wall and lands on B3 (x=%.1f)" % g.wh.x)

	# V chimney → summit-left ledge → B dash → telescope ending
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(10)
	g.wh = Vector2(1890.0, 756.9); g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target(); sim(2)
	g._key_down(KEY_A)
	var vv := false
	for i in 200:
		sim(1)
		if g.launch_vert: vv = true; break
	g._key_up(KEY_A)
	check(vv, "final V chimney fires straight up from the r38 ledge")
	for i in 200:
		sim(1)
		if not g.launch: break
	g._key_down(KEY_D)
	for i in 200:
		sim(1)
		if g.on_ground: break
	g._key_up(KEY_D)
	check(g.state == g.St.PLAY and g.on_ground and g.wh.y < 310.0 and g.wh.x > 1799.0 and g.wh.x < 1880.0, "final V ride stops under the rock cap; D lands WH on the summit-left ledge (x=%.1f, y=%.1f)" % [g.wh.x, g.wh.y])
	for i in 160:
		g._key_down(KEY_D); sim(1); g._key_up(KEY_D)
		if g.wh.x >= 1925.0: break
	sim(4)
	check(g.wh.x >= 1925.0 and g._aligned() and g.sight_vis and g._b_hint_allowed() and not g._bl_visible(), "final: telescope W is same-height & visible (no BL drawn) → B dash is aimed at W")
	await shot("exe_14_v025_summit_b_dash")
	g._key_down(KEY_B); g._key_up(KEY_B)
	for i in 80:
		sim(1)
		if g.state != g.St.PLAY: break
	check(g.state == g.St.TELESCOPE and g.scope_stage == 0 and absf(g.scope_wh_from.x - 2022.0) < 2.0, "final: B dash to the telescope stops at x≈2022 (3.4 cells short) → telescope ending")
	check(g.scope_tex != null and g.scope_tex.get_width() == 2880 and g.scope_tex.get_height() == 945, "final: telescope POV pixel atlas present in exported build (240×135 × 84 frames)")
	sim(30); await shot("exe_15_v025_scope_zoom")
	check(g.cam_zoom > 1.1 and g.scope_black < 0.01, "final telescope: camera zooms in on WH at the summit (zoom %.2f)" % g.cam_zoom)
	while g.scope_t < 1.9 and g.state == g.St.TELESCOPE: sim(1)
	await shot("exe_16_v025_scope_walk")
	check(g.wh.distance_to(g.scope_wh_from) > 3.0 and g.cam_zoom > 2.1, "final telescope: WH slowly walks toward the telescope (camera %.2f)" % g.cam_zoom)
	while g.scope_t < 2.95 and g.state == g.St.TELESCOPE: sim(1)
	while g.scope_t < 3.62 and g.state == g.St.TELESCOPE: sim(1)
	check(g.scope_black > 0.05 and g.scope_black < 0.99, "final telescope: screen gradually fades to black (%.2f)" % g.scope_black)
	for i in 90:
		sim(1)
		if g.scope_stage == 1: break
	check(g.scope_stage == 1 and g.scope_black >= 0.99, "final telescope: after black → high-pixel telescope POV")
	while g.scope_pt < 0.55 and g.state == g.St.TELESCOPE: sim(1)
	await shot("exe_17_v025_scope_dot")
	while g.scope_pt < 1.30 and g.state == g.St.TELESCOPE: sim(1)
	while g.scope_pt < 3.05 and g.state == g.St.TELESCOPE: sim(1)
	await shot("exe_18_v025_scope_rocket")
	while g.scope_pt < 4.40 and g.state == g.St.TELESCOPE: sim(1)
	while g.scope_pt < 5.10 and g.state == g.St.TELESCOPE: sim(1)
	await shot("exe_19_v025_scope_bl")
	while g.scope_pt < 5.90 and g.state == g.St.TELESCOPE: sim(1)
	await shot("exe_20_v025_scope_hearts")
	for i in 220:
		sim(1)
		if g.state != g.St.TELESCOPE: break
	check(g.state == g.St.ENDING and g.telescope_ending and not g.rocket_ending, "final telescope POV ends at the telescope ending screen")
	sim(50); await shot("exe_21_v025_ending")
	g._key_down(KEY_ENTER); g._key_up(KEY_ENTER); sim(30)
	check(g.state == g.St.PLAY and g.level_i == 0 and g.telescope_ending == false, "Enter after the final ending restarts at room 01")

	# W proximity trigger on the real summit (without BL dash)
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(3)
	g.wh = Vector2(2070.0, 297.0); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(2)
	check(g.state == g.St.TELESCOPE and g.scope_stage == 0, "final: walking into the 46px W band on the summit triggers the ending — no BL needed")
	g._load_level(0); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(2)

	# perf with the real process loop (1920×1080): 09/10 + the 200×256 mountain rooms
	g.set_process(true)
	g._load_level(8); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	await perf("v09_level09_idle", 80)
	g._load_level(9); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	await perf("v09_level10_idle", 80)
	g._load_level(10); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); g.cam = g._camera_target()
	await perf("rocket11_idle", 90)
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); g.cam = g._camera_target()
	await perf("final_entry", 100)
	await tp(Vector2(2280.0, 4797.0)); await perf("final_lower_h1", 90)
	await tp(Vector2(1500.0, 4797.0)); await perf("final_lower_v", 90)
	await tp(Vector2(1850.0, 4197.0)); await perf("final_lower_bridge", 90)
	await tp(Vector2(2500.0, 4097.0)); await perf("final_lower_h2", 90)
	await tp(Vector2(2020.0, 3997.0)); await perf("final_lower_o_tail", 90)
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
	print("EXE_SMOKE_DONE ok=%d fail=%d" % [ok_count, fail_count])
	get_tree().quit(1 if fail_count > 0 else 0)
