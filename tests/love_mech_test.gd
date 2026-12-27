extends SceneTree
## LOVE YOU v0.16 mechanics + 12-level playthrough test (final mountain: 协同试炼版).
## 01–06 old intro rooms (no cart) · 07 O/H tutorial · 08 hand-drawn 68×24 · 09 V tutorial · 10 H+V combo 32×14
## 11 升空 · 火箭 (old 68×24 story level restored) · 12 终章「山心」200×256 (BL gone; the telescope W replaces BL)
## Run: godot --headless --path <project> --script res://tests/love_mech_test.gd
const F := 1.0 / 60.0
var g
var pass_n := 0
var fail_n := 0

func _init() -> void:
	call_deferred("_run")

func ok(cond: bool, msg: String) -> void:
	if cond:
		pass_n += 1
		print("  PASS  ", msg)
	else:
		fail_n += 1
		print("  FAIL  ", msg)

func sim(n: int) -> void:
	for i in n:
		g._process(F)

func down(k: int) -> void:
	g._key_down(k)
func up(k: int) -> void:
	g._key_up(k)

func maxrev() -> float:
	var r := 0.0
	for k in g.wall_rev.keys():
		r = maxf(r, float(g.wall_rev[k]))
	return r

func wait_level(i: int) -> void:
	for k in 400:
		if g.state == g.St.PLAY and g.level_i == i:
			return
		sim(1)

func loadlv(i: int) -> void:
	g._load_level(i)
	g.state = g.St.PLAY
	g._fade = 0.0
	sim(3)

## hold a direction, jump whenever on the ground and a wall/step is right ahead
func climb(dir: int, limit: int, stop: Callable) -> bool:
	var k: int = KEY_D if dir > 0 else KEY_A
	down(k)
	var hold := 0
	var last := -100
	for i in limit:
		var blocked: bool = g._collides(Vector2(g.wh.x + dir * 11.0, g.wh.y), g.wh)
		if g.on_ground and blocked:
			down(KEY_SPACE); hold = 16; last = i
		if hold > 0:
			hold -= 1
			if hold == 0:
				up(KEY_SPACE)
		sim(1)
		if g.state != g.St.PLAY:
			break
		if stop.call(i):
			break
	up(k); up(KEY_SPACE)
	sim(6)
	return bool(stop.call(-1))


func _run() -> void:
	var sc = load("res://scenes/love_you.tscn").instantiate()
	root.add_child(sc)
	g = sc
	await process_frame
	g.set_process(false)
	await process_frame

	print("[0] structure: 12 levels = old 01–06 · 07 O/H tutorial · 08 hand-drawn · 09 V tutorial · 10 H+V combo · 11 rocket 升空 · 12 终章「山心」200×256")
	ok(g.LEVELS.size() == 12, "12 levels: old 01–06 · 07 O/H tutorial · 08 hand-drawn · 09 V tutorial · 10 H+V combo · 11 rocket · 12 mountain finale")
	var d05: Array = g.LEVEL_DARK[5]; var d07: Array = g.LEVEL_DARK[7]; var d10: Array = g.LEVEL_DARK[10]; var d11: Array = g.LEVEL_DARK[11]
	var dshapes: bool = d05.size() == 13 and d05[0].length() == 24 and d07.size() == 24 and d07[0].length() == 68 and d10.size() == 24 and d10[0].length() == 68 and d11.size() == 256 and d11[0].length() == 200
	var dcounts: int = 0; for r in d05: dcounts += str(r).count("1")
	var dcounts7: int = 0; for r in d07: dcounts7 += str(r).count("1")
	var dcounts10: int = 0; for r in d10: dcounts10 += str(r).count("1")
	var dcounts11: int = 0; for r in d11: dcounts11 += str(r).count("1")
	var dempty: int = 0; for i in [0,1,2,3,4,6,8,9]: if g.LEVEL_DARK[i].is_empty(): dempty += 1
	ok(dshapes and dcounts == 312 and dcounts7 == 264 and dcounts10 == 264 and dcounts11 == 3809 and dempty == 8, "dark is a per-cell overlay: 06 whole room (312), 08 & 11 rocket (264), 12 cave 2093 + dark crown 1716 = 3809; others empty")
	ok(str(d07[10]).substr(49, 11) == "11111111111" and str(d07[10]).substr(48, 1) == "0" and str(d07[10]).substr(60, 1) == "0", "08 overlay: row 10 marks exactly cols 49–59 dark, col 48/60 lit")
	ok(g.LEVEL_START_GLASS == [false, false, false, false, true, false, false, false, false, false, false, false, false], "old 05 starts in glass state; every other level (incl. restored 11 rocket & 12 mountain) starts normal")
	ok(g.LEVEL_CHECKPOINTS.size() == 12 and g.LEVEL_CHECKPOINTS[7].size() == 4 and g.LEVEL_CHECKPOINTS[8].size() == 1 and g.LEVEL_CHECKPOINTS[9].size() == 2 and g.LEVEL_CHECKPOINTS[10].size() == 4 and g.LEVEL_CHECKPOINTS[11].size() == 4, "checkpoint sets: 1 per room, 4 old 08, 1 V tutorial, 2 combo, 4 rocket, 4 mountain")
	ok(g.LEVEL_CHECKPOINTS[10] == [Vector2i(9, 0), Vector2i(10, 0), Vector2i(11, 0), Vector2i(12, 0)], "11 rocket: original top-row CHECKPOINT_CELLS = (9..12, 0) restored")
	var dims_ok := true
	for i in [0, 1, 2, 3, 4, 5, 6, 8]:
		if str(g.LEVELS[i][0]).length() != 24 or g.LEVELS[i].size() != 13: dims_ok = false
	ok(dims_ok, "01–07 + 09 V tutorial are 24×13 (single-screen rooms)")
	ok(str(g.LEVELS[7][0]).length() == 68 and g.LEVELS[7].size() == 24, "08 hand-drawn map is 68×24 (1360×480 world, scrolling camera)")
	ok(str(g.LEVELS[9][0]).length() == 32 and g.LEVELS[9].size() == 14, "10 combo map uses a new 32×14 size (variable-size maps supported)")
	ok(str(g.LEVELS[10][0]).length() == 68 and g.LEVELS[10].size() == 24, "11 rocket level restored: 68×24 — the important story chapter is back")
	ok(str(g.LEVELS[11][0]).length() == 200 and g.LEVELS[11].size() == 256, "12 final mountain map is 200×256 (51,200 cells, inside-the-mountain parkour)")
	var one_p := true; var one_t := true; var no_c := true
	for li in g.LEVELS.size():
		var lv: Array = g.LEVELS[li]
		var pc := 0; var tc := 0
		for row in lv:
			pc += str(row).count("P"); tc += str(row).count("T"); no_c = no_c and str(row).count("C") == 0
		if pc != 1: one_p = false
		if li < 11 and tc != 1: one_t = false
		if li == 11 and tc != 0: one_t = false
	ok(one_p and one_t, "every level has one WH (P); 01–11 each have one BL (T); 12 has NO BL — BL is already off Earth")
	ok(no_c, "no cart tiles C anywhere (cart stays removed)")
	var flatf := ""
	for row in g.LEVELS[7]: flatf += str(row)
	ok(flatf.count("O") == 7 and flatf.count("H") == 7 and flatf.count("N") == 2 and flatf.count("M") == 1 and flatf.count("^") == 10, "08 hand-drawn map: 7 O jump blocks, 7 H solid bumpers, 2 N + 1 M letters, 10 spike cells")
	ok(str(g.LEVELS[7][9]).substr(0, 4) == "...." and str(g.LEVELS[7][8]).substr(2, 1) == "O", "v0.22: 08 block (2,9) below O(2,8) deleted; row9 starts '....GGG'")
	var src22 := FileAccess.get_file_as_string("res://scripts/love/love_you.gd")
	ok(("它乘着火箭，去了星星那里。" in src22) and not ("他乘着火箭" in src22), "v0.22: rocket ending now says 它乘着火箭，去了星星那里。")
	ok(not ("手绘大图 · 08：R 回到最近检查点；暗区按 M 显形" in src22), "v0.22: 08 top HUD banner deleted")
	ok(not ("同高、看得见望远镜时按 B 冲过去" in src22) and g.FINAL_WALL_TEXT == "去山顶找望远镜" and g.FAST_PATH_TEXT == "快速上山通道左转" and g.FINAL_WALL_CENTER.x < 1000.0 and g.FINAL_WALL_CENTER.y > 4800.0, "v0.22: final top HUD banner removed; goal hint is a world-space inscription 去山顶找望远镜 on the entry wall")
	ok(g.LEVELS[6][9].count("O") == 1 and g.LEVELS[6][9].count("H") == 1, "tutorial has 1 O jump block + 1 H bumper")
	var f8 := ""; for row in g.LEVELS[8]: f8 += str(row)
	var f9 := ""; for row in g.LEVELS[9]: f9 += str(row)
	var f10 := ""; for row in g.LEVELS[10]: f10 += str(row)
	var f11 := ""; for row in g.LEVELS[11]: f11 += str(row)
	ok(f8.count("V") == 1 and g.LEVELS[8][11].substr(8, 1) == "V" and g.LEVELS[8][4].substr(8, 1) == "T", "09 V tutorial: one V flush in the floor at (8,11), BL straight above at (8,4)")
	ok(f10.count("#") == 160 and f10.count("H") == 4 and f10.count("O") == 18 and f10.count("G") == 40 and f10.count("L") == 2 and f10.count("V") == 1 and f10.count("T") == 1, "11 rocket: 160 walls, 4 H, 18 O, 40 glass, 2 lamps, 1 V, 1 BL (the old 68×24 story level, restored)")
	var wtot: int = 0
	for lv in g.LEVELS:
		for row in lv: wtot += str(row).count("W")
	ok(f8.count("W") == 0 and g.LEVELS[8][10].substr(3, 1) == "P" and wtot == 1 and g.LEVELS[11][14].substr(104, 1) == "W" and f11.count("W") == 1, "the only telescope W is on the final mountain summit (104,14); rocket/other levels have none")
	ok(f9.count("H") == 1 and f9.count("V") == 1 and g.LEVELS[9][11].substr(1, 1) == "H" and g.LEVELS[9][12].substr(24, 1) == "V", "10 combo: H at (1,11) and V flush at (24,12)")
	ok(f11.count("V") == 14 and f11.count("H") == 25 and f11.count("O") == 101 and f11.count("G") == 270 and f11.count("L") == 27 and f11.count("^") == 81 and f11.count("<") == 57 and f11.count(">") == 47 and f11.count("v") == 23 and f11.count("N") == 6 and f11.count("T") == 0, "12 mountain v1.0.1 NEWEST map: #10552 · V14 · H25 · O101 · G270 · L27 · ^81 · <57 · >47 · v23 · N6 · T0 · W1")
	ok(g.LEVEL_CHECKPOINTS[11] == [Vector2i(67, 239), Vector2i(84, 161), Vector2i(112, 87), Vector2i(94, 37)], "12 mountain checkpoints v1.0.1: (67,239) new first cp, glass exit (84,161), wind top (112,87), V corridor (94,37)")
	ok(g.PIX.has("B") and g.PIX.has("N") and g.PIX.has("M"), "guide letters B / N / M still exist")
	ok(g.state == g.St.MENU, "starts at minimal menu")
	ok(g._start_rect().has_point(Vector2(240, 207)), "开始 button under the two blocks")
	down(KEY_ENTER); up(KEY_ENTER)
	ok(g.state == g.St.PLAY and g.level_i == 0, "ENTER starts room 01")
	sim(40)
	ok(g.bubbles.is_empty() and g.ripples.is_empty() and g._la_t <= 0.0, "no 啦 at level start — only M makes 啦")
	ok(g.is_dark == false and g.sight_vis and g._aligned(), "room 01 is lit, WH & BL see each other at the same height")
	ok(not g._b_hint_allowed(), "room 01 is walk-only: no B hint yet (B is introduced by the letter in room 02)")
	ok(g.cam == Vector2.ZERO and g.gc == 24 and g.gr == 13, "small intro room: camera fixed at (0,0), 24×13")

	print("[1] room 1 — just walk across to BL")
	ok(g.markers.is_empty(), "room 1 has no guide letters")
	down(KEY_D)
	for i in 300:
		sim(1)
		if g.state != g.St.PLAY: break
	up(KEY_D); sim(2)
	ok(g.state == g.St.CLEAR, "walking straight into BL clears room 1")
	sim(110)
	ok(g.state == g.St.PLAY and g.level_i == 1, "auto-advances to room 2")

	print("[2] room 2 — U-shaped pit with letter B above it")
	ok(g.is_dark == false, "room 2 is lit so the 凹 shape is visible")
	ok(g._aligned() and g.sight_vis and g._b_hint_allowed(), "same height + visible -> dashed line + B hint allowed")
	var has_b := false
	for m in g.markers:
		if str(m["ch"]) == "B": has_b = true
	ok(has_b, "fixed guide letter B sits above the dip")
	# walking right drops WH into the U pit
	down(KEY_D); sim(130); up(KEY_D); sim(20)
	ok(g.state == g.St.PLAY and g.wh.y > 140.0, "walking off the ledge drops WH into the pit (B is needed)")
	down(KEY_R); up(KEY_R); sim(10)
	ok(g.wh.distance_to(g.wh_start) < 1.0 and g.state == g.St.PLAY, "R restarts the room")
	down(KEY_B); up(KEY_B); sim(110)
	ok(g.state == g.St.CLEAR, "B at same height dashes across the 凹 to BL")
	sim(110)

	print("[3] room 3 — same height required; high start, spikes in pit, walk right & down")
	ok(g.level_i == 2, "now on room 3")
	ok(not g._aligned() and not g.sight_vis and not g._b_hint_allowed(), "high start: not aligned, BL not in sight, no hint")
	ok(not g._bl_visible(), "BL is hidden while WH cannot see it (no position leak)")
	down(KEY_B); up(KEY_B); sim(2)
	ok(g.state == g.St.PLAY and g.b_fail_t > 0.0 and g.dash == false, "B at unequal height does nothing (deny only)")
	ok(not g.sight_vis, "and because BL is not visible, no height guide is drawn (position not exposed)")
	# aligned but hidden behind the stairs -> still no hint
	var keep: Vector2 = g.wh
	g.wh = Vector2(50.0, g.bl.y); g.wh_v = Vector2.ZERO; sim(3)
	ok(g._aligned() and not g.sight_vis and not g._b_hint_allowed(), "aligned but BL hidden -> hint still off (no accidental reveal)")
	g.wh = keep; g.wh_v = Vector2.ZERO; sim(2)
	# walk right/down to the low ledge
	down(KEY_D)
	var aligned_low := false
	for i in 300:
		sim(1)
		if g.on_ground and g._aligned() and g.wh.x > 170.0:
			aligned_low = true
			break
	up(KEY_D); sim(4)
	ok(aligned_low, "walking right/down reaches a low ledge at BL's height (x=%.1f y=%.1f)" % [g.wh.x, g.wh.y])
	ok(g.sight_vis and g._bl_visible() and g._b_hint_allowed(), "now BL is visible -> same-height hint appears")
	down(KEY_B); up(KEY_B); sim(100)
	ok(g.state == g.St.CLEAR, "B now dashes over the spike pit to BL")
	sim(110)

	print("[4] room 4 — glass wall, N toggles WH into glass state (switch, not hold)")
	ok(g.level_i == 3 and not g.glass_state, "room 4 starts in normal state")
	down(KEY_B); up(KEY_B); sim(70)
	ok(g.state == g.St.PLAY and absf(g.wh.x - 208.67) < 4.0, "normal B is stopped by the glass wall (x=%.1f)" % g.wh.x)
	down(KEY_N); up(KEY_N); sim(3)
	ok(g.glass_state and g.glass_pass, "N toggles glass state ON (press once, stays on)")
	down(KEY_N); up(KEY_N); sim(3)
	ok(not g.glass_state and not g.glass_pass, "N toggles glass state OFF again")
	down(KEY_N); up(KEY_N); sim(3)
	ok(g.glass_state, "N toggles ON again; no need to hold")
	down(KEY_D)
	var cleared4 := false
	for i in 320:
		sim(1)
		if g.state == g.St.CLEAR:
			cleared4 = true
			break
		if g.state == g.St.PLAY and g.level_i == 4:
			cleared4 = true
			break
	up(KEY_D); sim(2)
	ok(cleared4, "while glass-coloured WH walks straight through the glass wall to BL")
	wait_level(4)

	print("[5] room 5 — starts glass, glass bridge falls, left stairs, N back to normal, bridge + steps")
	ok(g.level_i == 4 and g.glass_state, "room 5 starts in glass state")
	ok(g._aligned() == false, "WH starts on the upper left, BL up on the right")
	down(KEY_D); sim(150); up(KEY_D); sim(20)
	ok(g.on_ground and g.wh.y > 210.0 and g.glass_state, "walking onto the glass bridge in glass state drops WH to the basin floor (y=%.1f)" % g.wh.y)
	# climb the left stairs: hold A, jump at steps
	down(KEY_A)
	var hold := 0
	var last := -100
	for i in 300:
		var blocked: bool = g._collides(Vector2(g.wh.x - 11.0, g.wh.y), g.wh)
		if g.on_ground and blocked:
			down(KEY_SPACE); hold = 16; last = i
		if hold > 0:
			hold -= 1
			if hold == 0: up(KEY_SPACE)
		sim(1)
		if g.on_ground and g.wh.x < 26 and g.wh.y < 175:
			break
	up(KEY_A); up(KEY_SPACE); sim(6)
	ok(g.wh.x < 26 and g.wh.y < 175, "climbs the left staircase (x=%.1f y=%.1f)" % [g.wh.x, g.wh.y])
	down(KEY_D); down(KEY_SPACE); sim(38); up(KEY_SPACE); sim(20); up(KEY_D); sim(6)
	ok(g.on_ground and g.wh.y < 142.0 and g.wh.x > 60.0, "jumps back onto the start ledge (x=%.1f y=%.1f)" % [g.wh.x, g.wh.y])
	down(KEY_N); up(KEY_N); sim(6)
	ok(not g.glass_state, "N turns WH back to normal (white) state")
	var got_clear := false
	down(KEY_D)
	hold = 0; last = -100
	for i in 600:
		var blocked2: bool = g._collides(Vector2(g.wh.x + 11.0, g.wh.y), g.wh)
		if g.on_ground and blocked2:
			down(KEY_SPACE); hold = 16; last = i
		if hold > 0:
			hold -= 1
			if hold == 0: up(KEY_SPACE)
		sim(1)
		if g.state != g.St.PLAY:
			got_clear = true
			break
	up(KEY_D); up(KEY_SPACE); sim(6)
	ok(got_clear and g.state == g.St.CLEAR, "normal state walks across the bridge, jumps the steps and reaches BL")
	sim(110)

	print("[6] room 6 — dark room, lamp over M, sound reveals hidden stairs")
	ok(g.level_i == 5 and g.is_dark, "room 6 is a dark room")
	ok(g.lamps.size() == 1 and g.markers.size() == 1 and str(g.markers[0]["ch"]) == "M", "one lamp + the letter M below it")
	ok(maxrev() < 0.01, "walls are hidden at room start")
	ok(g._lamp_light(Vector2i(3, 8)) > 0.25 and g._lamp_light(Vector2i(22, 3)) < 0.01, "the lamp lights only the start area")
	ok(not g.sight_vis and not g._bl_visible(), "BL is not in sight at room start (hidden in the dark)")
	down(KEY_M); up(KEY_M); sim(2)
	ok(g.bubbles.size() == 2 and g._la_t > 0.0, "M makes both say 啦")
	sim(40)
	ok(maxrev() > 0.8, "sound reveals the hidden staircase & walls (max rev %.2f)" % maxrev())
	ok(not g._bl_visible(), "M reveals walls by sound, not BL: the line of sight is still blocked")
	down(KEY_D)
	hold = 0; last = -100
	for i in 520:
		var blocked3: bool = g._collides(Vector2(g.wh.x + 11.0, g.wh.y), g.wh)
		if g.on_ground and blocked3:
			down(KEY_SPACE); hold = 16; last = i
		if hold > 0:
			hold -= 1
			if hold == 0: up(KEY_SPACE)
		sim(1)
		if g.on_ground and g.wh.x > 300.0 and g.wh.y < 62.0:
			break
	up(KEY_D); up(KEY_SPACE); sim(8)
	ok(g.on_ground and g.wh.y < 62.0, "climbs the revealed stairs to the high platform (x=%.1f y=%.1f)" % [g.wh.x, g.wh.y])
	ok(g._aligned() and g.sight_vis and g._bl_visible() and g._b_hint_allowed(), "same height + BL visible -> BL appears and the B hint is back")
	down(KEY_B); up(KEY_B); sim(90)
	ok(g.state == g.St.CLEAR, "B crosses the last gap onto BL")
	sim(110)


	print("[7] tutorial 07 — orange jump block O + solid horizontal bumper H")
	ok(g.level_i == 6, "after old 06 the tutorial level is next (level index 6)")
	ok(g.gc == 24 and g.gr == 13 and g.wh_start == Vector2(50.0, 197.0) and g.bl == Vector2(430.0, 77.0), "tutorial: 24×13, P=(50,197) bottom-left, BL=(430,77) top-right")
	ok(g.orange.size() == 1 and g.orange.has(Vector2i(14, 9)), "orange jump block O at (14,9) on the floor")
	ok(g.h_orange.size() == 1 and g.h_orange.has(Vector2i(1, 9)), "solid horizontal orange bumper H at (1,9) on the floor")
	ok(g._collides(g._center_of(Vector2i(1, 9)), g.wh), "H is a solid orange block (not a trigger plate)")
	ok(g.markers.is_empty() and g.lamps.is_empty(), "tutorial uses HUD captions instead of letter/lamp clutter")
	# 1) walk left into H → it launches WH straight right (reverse of incoming direction), B-style, no gravity
	down(KEY_A)
	var saw_launch := false
	var min_vy := 99.0
	for i in 120:
		g._process(F)
		if g.launch:
			saw_launch = true
			min_vy = minf(min_vy, absf(g.wh_v.y))
			if i > 3: break
	up(KEY_A)
	ok(saw_launch and g.launch_dir > 0.0, "H: walking left into the block → launched right (direction reversed, dir=+1)")
	ok(min_vy < 0.01, "H flight is straight horizontal (vy=0, gravity off, like B)")
	var launch_x0: float = g.wh.x
	for i in 180:
		g._process(F)
		if g.launch: min_vy = minf(min_vy, absf(g.wh_v.y))
		if not g.launch and g.on_ground: break
	ok(min_vy < 0.01, "H flight stays gravity-free the whole way")
	ok(g.wh.x > launch_x0 + 100.0, "H flight carried WH across the wide gap (from x=%.0f to x=%.0f)" % [launch_x0, g.wh.x])
	ok(g.wh.x > 250.0 and g.wh.x < 300.0 and g.on_ground and g.state == g.St.PLAY, "flight stops at the O block and WH lands just left of it (x=%.1f)" % g.wh.x)
	ok(g.hurt_count == 0, "H flight left WH unhurt")
	# 2) jump onto O (normal jump), then orange jump: much higher
	var floor_y: float = g.wh.y
	down(KEY_D); down(KEY_SPACE)
	var normal_min: float = floor_y
	for i in 80:
		g._process(F)
		normal_min = minf(normal_min, g.wh.y)
		if i == 16: up(KEY_D); up(KEY_SPACE)
		if i > 25 and g.on_orange and g.on_ground: break
	ok(g.on_orange and g.on_ground, "jumped onto the O block: on_orange becomes true")
	ok(floor_y - normal_min > 35.0 and floor_y - normal_min < 60.0, "a normal jump only rises about 46 px (got %.1f)" % (floor_y - normal_min))
	ok(not g.on_ground or g.on_orange, "standing on the orange block is tracked")
	var oy0: float = g.wh.y
	down(KEY_D); down(KEY_SPACE)
	var orange_min: float = oy0
	for i in 160:
		g._process(F)
		orange_min = minf(orange_min, g.wh.y)
		if i == 55: up(KEY_SPACE)
		if g.state != g.St.PLAY: break
	up(KEY_D); up(KEY_SPACE)
	var orise: float = oy0 - orange_min
	ok(orise > 105.0, "orange jump from O rises much higher: ≈129 px (got %.1f)" % orise)
	ok(orise > (floor_y - normal_min) * 2.3, "orange jump > 2.3× normal jump height")
	ok(g.state == g.St.CLEAR, "orange jump + walk right onto BL clears the tutorial")
	sim(110)
	ok(g.state == g.St.PLAY and g.level_i == 7 and g.gc == 68 and g.gr == 24, "auto-advance from tutorial to the user-drawn final map (68×24)")

	print("[8] final map (v0.8) — user's 68×24 drawing: markers, 4 checkpoints, dark 49–59, camera, H, new goal")
	ok(g.wh_start == Vector2(70.0, 437.0), "final P (WH start) at the bottom-left well face: cell (3,21) → (70,437)")
	ok(g.bl == Vector2(650.0, 77.0), "final BL at the top-middle face: cell (32,3) → (650,77)")
	ok(g.cam == Vector2(0.0, 215.0), "camera starts at bottom-left (0,215) on the 1360×480 world")
	ok(g.checkpoints[0].distance_to(Vector2(70.0, 437.0)) < 1.0 and g.checkpoint_spawn.distance_to(Vector2(70.0, 437.0)) < 1.0, "checkpoint 0 = new P (bottom-left well); spawn records it")
	ok(g.checkpoints.size() == 4 and g.checkpoint_done.size() == 4 and g.checkpoint_done[0], "4 checkpoints (user's list); the start one is auto-active")
	ok(g.checkpoints[1].distance_to(Vector2(510.0, 197.0)) < 1.0 and g.checkpoints[2].distance_to(Vector2(970.0, 197.0)) < 1.0 and g.checkpoints[3].distance_to(Vector2(1130.0, 97.0)) < 1.0, "checkpoints: (25,9)→(510,197) left field, (48,9)→(970,197) castle west, (56,4)→(1130,97) glass ceiling")
	ok(g.h_orange.has(Vector2i(21, 21)) and g._collides(g._center_of(Vector2i(21, 21)), g.wh), "bottom-left field H bumper (21,21) is solid")
	ok(g.h_orange.has(Vector2i(5, 13)) and g.h_orange.has(Vector2i(0, 2)), "left-field H bumpers placed as drawn")
	ok(g.h_orange.has(Vector2i(34, 12)) and g.h_orange.has(Vector2i(39, 22)) and not g.h_orange.has(Vector2i(35, 12)) and not g.h_orange.has(Vector2i(40, 22)), "H blocks at (34,12) and (39,22) as revised")
	ok(g.orange.has(Vector2i(27, 10)) == false and g.glass.has(Vector2i(27, 10)) and g.glass.has(Vector2i(28, 10)), "v0.8: two new glass cells at (27,10),(28,10)")
	var ncnt := 0; var mcnt := 0
	for mk in g.markers:
		if str(mk["ch"]) == "N": ncnt += 1
		if str(mk["ch"]) == "M": mcnt += 1
	ok(g.markers.size() == 3 and ncnt == 2 and mcnt == 1, "v0.8 final map: two N guide letters + the new M letter at (36,5) (no B letters)")
	ok(g.lamps.is_empty(), "final map has no lamps — dark areas are read with M sound")
	ok(g.dark_cells.size() == 264, "08: dark overlay load builds 264 dark cells")
	ok(g._in_dark(Vector2i(49, 10)) and g._in_dark(Vector2i(59, 10)) and not g._in_dark(Vector2i(48, 10)) and not g._in_dark(Vector2i(60, 10)), "dark overlay covers cols 49–59 only (cp2 at col48 is lit)")
	ok(g._in_dark(Vector2i(49, 0)) and g._in_dark(Vector2i(59, 23)) and not g._in_dark(Vector2i(48, 23)) and not g._in_dark(Vector2i(60, 0)), "overlay is cell-based, not a column-range shortcut")
	ok(not g.is_dark, "start (bottom-left, col 3) is outside the dark zone")
	# any-order checkpoint 2 at (48,9) → (970,197); fall out → respawn at the recorded safe spot
	g.wh = Vector2(970.0, 197.0); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(3)
	ok(g.checkpoint_i == 2 and g.checkpoint_done[2], "touching the castle-west checkpoint (48,9) activates it (any order supported)")
	g.wh = Vector2(700.0, 600.0); g.on_ground = false; g.wh_v = Vector2.ZERO; sim(3)
	ok(g.wh.distance_to(Vector2(970.0, 197.0)) < 2.0 and g.checkpoint_i == 2, "falling out of the world respawns at the last touched checkpoint's recorded safe spot")
	# glass-ceiling checkpoint (56,4): its cell centre (1130,97) is inside the wall; trigger from the wall top (1130,77) in glass state
	g.glass_state = true; g.glass_pass = true
	g.wh = Vector2(1130.0, 77.0); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(3)
	ok(g.checkpoint_i == 3 and g.checkpoint_done[3] and g.checkpoint_glass, "glass-ceiling checkpoint (56,4) activates while standing at (1130,77) on the wall top; remembers glass ON")
	down(KEY_R); up(KEY_R); sim(3)
	ok(g.wh.distance_to(Vector2(1130.0, 77.0)) < 2.0 and g.glass_state, "R respawns at the recorded safe spot (1130,77) with glass ON")
	ok(not g._collides(g.wh, g.wh), "recorded spawn (1130,77) is a free position — not trapped inside the wall cell (56,4)")
	# checkpoint 1 at (25,9) → (510,197)
	g.glass_state = false; g.glass_pass = false
	g.wh = Vector2(510.0, 197.0); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(3)
	ok(g.checkpoint_i == 1 and g.checkpoint_done[1], "left-field checkpoint (25,9) at (510,197) activates")
	# dark zone: M reveals hidden walls; music switches to night; reveal fades
	g._load_level(7); g.state = g.St.PLAY; g._fade = 0.0
	var pre_dark_song: int = g._bgm_song_i
	var pre_dark_track: String = g._bgm_track
	g.wh = Vector2(1050.0, 257.0); g.wh_v = Vector2.ZERO; g.on_ground = false; sim(4)
	ok(g.is_dark and g._in_dark(g._cell_at(g.wh)), "inside the dark band (col 52) is_dark is true")
	ok(g._bgm_song_i == pre_dark_song and g._bgm_track == pre_dark_track, "v0.24: entering the dark band does NOT switch the song (continuous playlist)")
	ok(maxrev() < 0.01, "dark walls start unrevealed")
	down(KEY_M); up(KEY_M); sim(34)
	ok(maxrev() > 0.8, "M 「啦」 reveals the hidden walls (max rev %.2f)" % maxrev())
	ok(not g.bubbles.is_empty() or g._la_t > 0.0, "M makes the 啦 bubble even in the final map")
	sim(200)
	ok(maxrev() < 0.3, "M reveal fades again after a while (must re-press M)")
	# H at (21,21): walk right into it from the left → straight flight left across the spike pit, land at c6 ledge
	g._load_level(7); g.state = g.St.PLAY; g._fade = 0.0
	ok(g.checkpoint_i == 0 and g.hurt_count == 0, "reloading the final map resets checkpoints/hurt")
	g.wh = Vector2(390.0, 437.0); g.wh_v = Vector2.ZERO; g.on_ground = true; g.hurt_cd = 0.0; sim(4)
	down(KEY_D)
	var h_launch := false
	for i in 100:
		g._process(F)
		if g.launch:
			h_launch = true; break
	up(KEY_D)
	ok(h_launch and g.launch_dir < 0.0, "H (21,21): coming in from the left → launched left (dir=-1), opposite to travel")
	for i in 180:
		g._process(F)
		if not g.launch and g.on_ground: break
	ok(g.on_ground and absf(g.wh.x - 128.0) < 4.0 and g.wh.y > 430.0 and g.state == g.St.PLAY, "H launches WH left across the 7-cell spike pit to the little ledge at c6 (x=%.1f)" % g.wh.x)
	ok(g.hurt_count == 0, "H flight over the spikes hurt nobody")
	# new goal (revised map): T is at top-middle (32,3); stand on the ledge at its right and walk left into BL
	g._load_level(7); g.state = g.St.PLAY; g._fade = 0.0
	g.wh = Vector2(690.0, 77.0); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(4)
	ok(g.on_ground and g._aligned() and g.sight_vis and g._b_hint_allowed(), "on the goal ledge (x=690,y=77): aligned with the new BL, in sight → B hint")
	down(KEY_A)
	for i in 100:
		g._process(F)
		if g.state != g.St.PLAY: break
	up(KEY_A)
	ok(g.state == g.St.CLEAR, "walking left along the top-middle ledge touches the new BL → CLEAR (x=%.1f y=%.1f)" % [g.wh.x, g.wh.y])
	ok(g.hurt_count == 0, "goal touch took zero damage")
	sim(110)
	ok(g.state == g.St.PLAY and g.level_i == 8, "after old 08 the run continues to the new 09 V tutorial")
	ok(g.v_orange.has(Vector2i(8, 11)) and g.v_orange.size() == 1, "09: one V launcher block, flush in the floor")
	ok(g.wh_start == Vector2(70.0, 217.0) and g.bl == Vector2(170.0, 97.0), "09: WH starts at (70,217), BL waits straight above V at (170,97)")
	ok(g._collides(g._center_of(Vector2i(8, 11)), g.wh), "V is a solid orange block")
	ok(g.checkpoints.size() == 1, "09: V tutorial has 1 checkpoint")

	print("[9] 09 — V vertical orange launcher: stand on it → straight up, B-style")
	down(KEY_D)
	var v_launch := false
	for i in 240:
		sim(1)
		if g.launch_vert:
			v_launch = true; break
	up(KEY_D)
	ok(v_launch and g.launch and g.launch_dir == 0.0, "stepping onto V fires launch_vert immediately")
	ok(absf(g.wh.x - 170.0) <= 2.2 and absf(g.wh.y - 217.0) < 1.0 and g.on_ground == false, "V triggers only near its centre (x=%.1f) and lifts WH off the floor" % g.wh.x)
	var vy0: float = g.wh.y
	ok(g.wh_v.y == 0.0 and g.on_orange == false, "V flight is gravity-free; WH velocity cleared")
	sim(6)
	ok(g.launch_vert and absf((vy0 - g.wh.y) - g.DASH_SPEED * 6.0 * F) < 0.5 and g.wh_v.y == 0.0, "V climbs at B speed 340 px/s with vy=0 (moved %.1f px in 6f)" % (vy0 - g.wh.y))
	var saw_clear := false
	for i in 120:
		sim(1)
		if g.state == g.St.CLEAR:
			saw_clear = true; break
	ok(saw_clear, "passing straight above BL (same column) during V flight wins level 09")
	ok(g.hurt_count == 0, "V flight is safe")
	sim(110)
	ok(g.state == g.St.PLAY and g.level_i == 9, "auto-advance 09 → 10 combo (32×14)")

	print("[10] 10 — H horizontal launch then V vertical launch (32×14)")
	ok(g.gc == 32 and g.gr == 14 and g.wh_start == Vector2(90.0, 237.0) and g.bl == Vector2(490.0, 97.0), "10: 32×14, P=(90,237) left floor, BL=(490,97) above the right-side V")
	ok(g.h_orange.has(Vector2i(1, 11)) and g.v_orange.has(Vector2i(24, 12)) and g.orange.is_empty(), "10: H at (1,11), V at (24,12), no other special blocks")
	ok(g.cam == Vector2(0.0, 15.0), "10: 32×14 world scrolls with camera starting at (0,15)")
	down(KEY_A)
	var combo_h_launch := false
	for i in 200:
		sim(1)
		if g.launch and not g.launch_vert:
			combo_h_launch = true; break
	up(KEY_A)
	ok(combo_h_launch and g.launch_dir > 0.0, "10: walking left into H launches WH right (H horizontal behavior unchanged)")
	var combo_h_vy_min := 0.0
	for i in 200:
		sim(1)
		combo_h_vy_min = minf(combo_h_vy_min, absf(g.wh_v.y))
		if not g.launch and g.on_ground: break
	ok(combo_h_vy_min < 0.01, "10: H flight stays gravity-free")
	ok(g.on_ground and g.wh.x > 530.0 and absf(g.wh.y - 237.0) < 2.0 and g.state == g.St.PLAY, "10: H carries WH over the 12-cell pit, stops at the right wall and lands (x=%.1f)" % g.wh.x)
	ok(g.checkpoint_i == 1 and g.checkpoint_done[1], "10: landing checkpoint (27,11) records the safe landing spot")
	down(KEY_A)
	var v_launch2 := false
	for i in 240:
		sim(1)
		if g.launch_vert:
			v_launch2 = true; break
	up(KEY_A)
	ok(v_launch2 and absf(g.wh.x - 490.0) <= 2.2, "10: stepping onto V near its centre (x=%.1f) starts vertical flight" % g.wh.x)
	var cleared10 := false
	for i in 150:
		sim(1)
		if g.state == g.St.CLEAR:
			cleared10 = true; break
	ok(cleared10, "10: V flight reaches BL straight above → CLEAR")
	ok(g.hurt_count == 0, "10: no damage during combo")
	sim(110)
	ok(g.state == g.St.PLAY and g.level_i == 10 and g.gc == 68 and g.gr == 24, "auto-advance 10 → 11 升空 · 火箭（旧 68×24 剧情关已归还）")

	print("[11] 11 — 升空 · 火箭: the old 68×24 story level restored (V launcher + special launch cutscene)")
	ok(g.gc == 68 and g.gr == 24 and g.wh_start == Vector2(130.0, 457.0) and g.bl == Vector2(490.0, 137.0), "11: 68×24; P=(130,457) bottom-left, BL=(490,137) at rocket doorway cell (24,6)")
	ok(g.v_orange.has(Vector2i(3, 23)) and g.cam == Vector2(0.0, 215.0), "11: V launcher at left-tower floor (3,23); camera starts at (0,215)")
	var rc := 0
	for row in g.LEVELS[10]: rc += str(row).count("#")
	ok(rc == 160 and g.h_orange.size() == 4 and g.orange.size() == 18 and g.glass.size() == 40, "11: rocket/anchor map kept intact (160 walls after V, 4 H, 18 O, 40 glass)")
	ok(g.checkpoints.size() == 4 and g.checkpoint_spawn.distance_to(g.wh_start) < 1.0, "11: 4 checkpoints stored; respawn initially P")
	ok(g.checkpoint_done == [true, false, false, false], "11 rocket: old checkpoint rule restored — cp0 auto-active (the 4 top-row cells are the original CHECKPOINT_CELLS)")
	# V launch to the top of the tower shaft, drift right onto the bridge, then jump + D onto the bridge/wall top and walk to T
	down(KEY_A)
	var rv_launch := false
	for i in 220:
		sim(1)
		if g.launch_vert:
			rv_launch = true; break
	up(KEY_A)
	ok(rv_launch and g.launch_vert, "11: stepping on V (3,23) launches straight up the left-tower shaft")
	down(KEY_D)
	var landed_r := false
	for i in 240:
		sim(1)
		if g.on_ground and not g.launch:
			landed_r = true; break
	ok(landed_r and g.wh.y < 180.0 and g.wh.x > 80.0, "11: after hitting the tower roof, holding D lands WH on the right ledge (x=%.1f,y=%.1f)" % [g.wh.x, g.wh.y])
	sim(10)
	down(KEY_SPACE)
	for i in 16: sim(1)
	down(KEY_D)
	for i in 10: sim(1)
	up(KEY_SPACE)
	var landed_bridge := false
	for i in 120:
		sim(1)
		if g.on_ground: landed_bridge = true; break
	ok(landed_bridge and g.wh.y < 145.0 and g.wh.x > 100.0 and g.glass_state == false, "11: jump from the ledge + D lands on the glass bridge/wall top (x=%.1f,y=%.1f)" % [g.wh.x, g.wh.y])
	ok(g.glass.has(Vector2i(10, 7)) and g.glass.has(Vector2i(23, 7)), "11: glass bridge spans row 7 from the tower to the rocket")
	var reached_goal := false
	for i in 480:
		sim(1)
		if g.state != g.St.PLAY:
			reached_goal = true; break
	up(KEY_D)
	ok(reached_goal and g.state == g.St.LAUNCH, "11: walking right along row 6 to T triggers the launch cutscene (state LAUNCH)")
	ok(g.rocket_cut and g.cut_t < 0.1 and g.glass_break_at.size() == 40, "11: cutscene armed with 40 glass cells scheduled to shatter")
	var bl0: float = g.cut_bl_from.x; var wh0: float = g.cut_wh_from.x
	# (a) BL moves right one cell in the first 0.5s
	for i in 30: sim(1)
	ok(absf(g.bl.x - (bl0 + 20.0)) < 1.0 and absf(g.bl.y - 137.0) < 1.0, "cutscene (a): BL moved right exactly one cell (x %.1f → %.1f)" % [bl0, g.bl.x])
	# (b) WH pushed to the far left
	for i in 44: sim(1)
	ok(absf(g.wh.x - 110.0) < 1.0 and g.wh.y < 140.0 and g.wh.x < wh0, "cutscene (b): WH is pushed to the far-left end of the bridge (x=%.1f)" % g.wh.x)
	ok(g.cut_glass_done.size() < 40 and g.cut_glass_done.size() > 0, "cutscene (c): glass bridge is shattering in a wave (%d/40 broken so far)" % g.cut_glass_done.size())
	# (c) camera pans right + zooms out; glass all gone
	var view_before: float = g.cam.x + 240.0 / maxf(0.01, g.cam_zoom)
	for i in 120: sim(1)
	ok(g.cut_glass_done.size() == 40, "cutscene (c): all 40 glass cells shattered")
	var view_after: float = g.cam.x + 240.0 / maxf(0.01, g.cam_zoom)
	ok(g.cam_zoom < 0.62 and view_after > view_before + 100.0 and g.cam.x > 60.0, "cutscene (d): view centre pans right & zooms out to watch the rocket (centre %.0f → %.0f, zoom %.2f)" % [view_before, view_after, g.cam_zoom])
	ok(g.rocket_off < -20.0, "cutscene (e): rocket model is rising (offset %.0f px)" % g.rocket_off)
	ok(absf(g.bl.x - 510.0) < 0.01 and absf(g.bl.y - 137.0) < 0.01, "cutscene (e): BL stays aboard the rocket at its shifted cell")
	# finish: rocket leaves entirely, then ending screen
	for i in 260:
		sim(1)
		if g.state != g.St.LAUNCH: break
	ok(g.state == g.St.ENDING and g.rocket_ending, "cutscene (e): after rising out of view the ending screen appears (rocket_ending=true)")
	ok(g.rocket_off <= -555.0 and g.rocket_fade <= 0.01, "cutscene (e): rocket reached −560 px and faded to 0 (disappeared)")
	ok(g.wh.x < 120.0 and g.bl.x > 500.0, "ending memory: WH left behind on the far left, BL gone with the rocket")
	sim(30)
	ok(g.state == g.St.ENDING and g.rocket_ending, "ending overlay keeps the rocket ending variant")
	down(KEY_ENTER); up(KEY_ENTER); await process_frame
	ok(g.state == g.St.PLAY and g.level_i == 11 and g.rocket_ending == false and g.gc == 200 and g.gr == 256, "ENTER on the rocket ending continues to 终章「山心」 (level 12, 200×256) — not back to room 01")
	ok(g.cam_zoom == 1.0 and g.rocket_cut == false and g.glass_break_at.is_empty() and g.telescopes == [Vector2i(104, 14)] and not g.has_bl, "continuing clears cutscene state; final has W and no BL (has_bl=false)")
	await process_frame


	print("[12] 12 — 终章「山心 · 协同试炼」: 200×256（新双层 gauntlet：O→H→V→N→玻璃桥→H→O；BL 不在）")
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(10)
	ok(g.gc == 200 and g.gr == 256, "12: 200×256 = 51,200 cells (vertical inside-the-mountain map)")
	ok(g.wh_start == Vector2(450.0, 5057.0) and g.bl == Vector2(2090.0, 297.0) and g.telescopes == [Vector2i(104, 14)] and not g.has_bl, "12: P=(22,252) at the foot; BL is gone (has_bl=false) — telescope W=(104,14) at (2090,297) is the new goal & B anchor")
	ok(str(g.LEVELS[11][14]).substr(101, 1) == "." and str(g.LEVELS[11][14]).substr(104, 1) == "W" and str(g.LEVELS[11][252]).substr(22, 1) == "P" and not g._bl_visible(), "12: summit has W at (104,14) and NO BL at (101,14); BL is not drawn (_bl_visible=false)")
	ok(not g._collides(g._center_of(Vector2i(104, 14)), g.wh), "12: W telescope is a non-solid trigger (not a wall)")
	var wt10: int = 0
	for row in g.LEVELS[11]: wt10 += str(row).count("#")
	ok(wt10 == 10552 and g.walls.size() == 10552, "12: 10,552 rock cells — v1.0.1 newest user map")
	var f11b := ""
	for row in g.LEVELS[11]: f11b += str(row)
	ok(f11b.count("O") == 101 and f11b.count("H") == 25 and f11b.count("V") == 14 and f11b.count("G") == 270 and f11b.count("L") == 27 and f11b.count("^") == 81 and f11b.count("<") == 57 and f11b.count(">") == 47 and f11b.count("v") == 23, "12: terrain counts v1.0.1: O101 · H25 · V14 · G270 · L27 · ^81 · <57 · >47 · v23")
	ok(f11b.count("B") == 0 and f11b.count("N") == 6 and f11b.count("M") == 3 and str(g.LEVELS[11][160]).substr(81, 1) == "M" and str(g.LEVELS[11][161]).substr(82, 1) == "M" and g.v_orange.has(Vector2i(89, 38)) and g.glass.has(Vector2i(76, 183)) and g.h_orange.has(Vector2i(157, 130)), "12 v0.23: no B glyph on the user map (B0), N6 (new N at 51,214), M3; vault V/glass/H still in place")
	ok(g.v_orange.has(Vector2i(89, 38)) and g.v_orange.has(Vector2i(71, 84)) and g.v_orange.has(Vector2i(110, 113)) and g.v_orange.has(Vector2i(38, 196)) and g.v_orange.has(Vector2i(51, 147)) and g.v_orange.has(Vector2i(53, 215)) and g.v_orange.has(Vector2i(95, 229)) and g.v_orange.has(Vector2i(98, 250)) and g.v_orange.has(Vector2i(103, 245)) and g.v_orange.has(Vector2i(59, 254)) and g.v_orange.has(Vector2i(11, 254)) and g.v_orange.has(Vector2i(12, 255)), "v1.0.1 newest map V tiles: summit(89,38), crown(71,84), wind(110,113), fast path(38,196 / 51,147 / 53,215 / 11..12,254..255), new lower(95,229 / 98,250 / 103,245 / 59,254)")
	ok(g.h_orange.has(Vector2i(120, 239)) and g.h_orange.has(Vector2i(123, 239)) and g.h_orange.has(Vector2i(52, 243)) and g.h_orange.has(Vector2i(70, 250)) and g.h_orange.has(Vector2i(89, 216)) and g.h_orange.has(Vector2i(99, 223)) and g.h_orange.has(Vector2i(70, 229)) and g.h_orange.has(Vector2i(127, 82)) and g.h_orange.has(Vector2i(45, 12)) and g.h_orange.has(Vector2i(12, 215)) and not g.h_orange.has(Vector2i(132, 204)), "v1.0.1 H tiles: (120..123,239), (52,243), (70,250), (89,216), (99,223), (70,229), crown(127..128,82), (45,12), (12,215); old (132,204) gone")
	ok(g.glass.has(Vector2i(51, 6)) and g.glass.has(Vector2i(37, 149)) and g.glass.has(Vector2i(38, 149)) and g.glass.has(Vector2i(48, 196)) and g.glass.has(Vector2i(48, 199)) and g.markers.size() == 9 and g.spikes_v.has(Vector2i(11, 218)), "v0.23 user fast-path scenery: new G at top (51,6) + left glass zigzag (37,149) + G block (48,196..199); N(51,214); v(11,218)")
	ok(g.v_orange.has(Vector2i(98, 250)) and g.v_orange.has(Vector2i(103, 245)) and g.v_orange.has(Vector2i(59, 254)) and g.h_orange.has(Vector2i(120, 239)) and g.h_orange.has(Vector2i(52, 243)) and g.h_orange.has(Vector2i(69, 246)) and g.h_orange.has(Vector2i(70, 250)) and g.orange.has(Vector2i(48, 253)) and g.orange.has(Vector2i(57, 251)) and g.orange.has(Vector2i(61, 248)) and g.glass.has(Vector2i(59, 238)) and g.spikes_l.has(Vector2i(99, 232)) and g.spikes_l.has(Vector2i(50, 252)) and g.spikes_r.has(Vector2i(64, 245)) and g.spikes_v.has(Vector2i(98, 231)), "v0.25 newest user map: bottom redesigned — V(98,250)(103,245)(59,254); H(120..123,239)(52,243)(69,246)(70,250); O(48,253)(57,251)(61,248); G column x59; side/ceiling spikes")
	ok(g.glass.has(Vector2i(71, 83)) and not g.glass.has(Vector2i(70, 83)) and not g.glass.has(Vector2i(72, 83)) and g.glass.has(Vector2i(96, 79)) and g.glass.has(Vector2i(96, 82)) and g.glass.has(Vector2i(99, 208)) and g.glass.has(Vector2i(100, 58)) and g.glass.has(Vector2i(111, 58)) and g.glass.has(Vector2i(100, 210)) and g.glass.has(Vector2i(111, 210)), "12 gauntlet glass: 1-cell N trapdoor over V (crown 71,83), N-gated H flight glass wall (x96 r79..82), glass wall x99 (r206..209), glass bridges r58 & r210")
	ok(g.spikes.has(Vector2i(100, 59)) and g.spikes.has(Vector2i(111, 59)) and g.spikes.has(Vector2i(100, 211)) and g.spikes.has(Vector2i(111, 211)) and g.spikes.has(Vector2i(93, 87)) and g.spikes.has(Vector2i(98, 87)), "12 gauntlet hazards: spikes under both glass bridges + r87 x93..98 catch an H1 stopped by the closed crown glass wall")
	ok(g.spikes_r.size() == 47 and g.spikes_l.size() == 57 and g.spikes_v.size() == 23 and g.spikes_r.has(Vector2i(70, 59)) and g.spikes_l.has(Vector2i(72, 59)) and g.spikes_r.has(Vector2i(144, 147)) and g.spikes_l.has(Vector2i(115, 53)) and g.spikes_v.has(Vector2i(101, 161)) and g.spikes_v.has(Vector2i(11, 218)) and g.spikes_v.has(Vector2i(98, 231)), "v1.0.1 directional spikes: 47 '>' + 57 '<' + 23 'v' — shaft frames, side/ceiling spikes (new lower gauntlet included)")
	ok(str(g.LEVELS[11][59]).substr(67, 3) == "###" and str(g.LEVELS[11][59]).substr(73, 3) == "###" and str(g.LEVELS[11][19]).substr(87, 7) == "#>.<###" and str(g.LEVELS[11][36]).substr(87, 7) == "#>.<###" and str(g.LEVELS[11][59]).substr(70, 1) == ">" and str(g.LEVELS[11][59]).substr(72, 1) == "<", "v1.0.1 spike shafts: rock frames x67..69/x73..75 rows59..79 + side spikes; upper shaft unchanged; new lower gauntlet has its own spikes > < v ^")
	ok(g.LEVEL_CHECKPOINTS[11] == [Vector2i(67, 239), Vector2i(84, 161), Vector2i(112, 87), Vector2i(94, 37)], "12: four checkpoints along the climb — new (67,239) start, glass exit (84,161), wind top (112,87), V corridor (94,37)")
	ok(g.checkpoints.size() == 4 and g.checkpoint_done == [false, false, false, false] and g.checkpoint_spawn.distance_to(g.wh_start) < 1.0, "12: all 4 checkpoints start unvisited on the final map (start respawn still P)")
	var cp_ok := true
	for ci in 4:
		g.wh = g.checkpoints[ci]; g.wh_v = Vector2.ZERO; g.on_ground = true; sim(2)
		if not (g.checkpoint_i == ci and g.checkpoint_done[ci] and g.checkpoint_spawn.distance_to(g.checkpoints[ci]) < 2.0):
			cp_ok = false
	ok(cp_ok, "12: touching each of the four checkpoints activates it in order")
	g._respawn_wh()
	ok(g.wh.distance_to(g.checkpoints[3]) < 2.0, "12: respawn uses the last touched checkpoint (cp3 at the V corridor)")

	# glass gallery
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(4)
	ok(g.glass.has(Vector2i(76, 183)) and g.glass.has(Vector2i(62, 183)) and g.glass.has(Vector2i(52, 181)) and g.glass.has(Vector2i(65, 169)) and not g.glass.has(Vector2i(52, 169)) and not g.glass_state, "12: glass gallery v0.18: N wall x=76 + 3 glass ledges (r183/r181/r169) + 3 O pads, no more 8-step staircase; starts solid")
	ok(g._collides(g._center_of(Vector2i(76, 183)), g.wh), "12: glass wall is solid before N")
	g._toggle_glass()
	ok(g.glass_pass and not g._collides(g._center_of(Vector2i(76, 183)), g.wh), "12: N → glass-pass lets WH through the glass wall")
	g._toggle_glass()
	ok(not g.glass_pass and g._collides(g._center_of(Vector2i(76, 183)), g.wh), "12: N again → glass solid (glass ledges become platforms)")

	# dark M cave
	ok(g.dark_cells.size() == 3809 and g._in_dark(Vector2i(110, 150)) and not g._in_dark(Vector2i(110, 130)) and g._in_dark(Vector2i(100, 50)) and g._in_dark(Vector2i(110, 58)) and not g._in_dark(Vector2i(110, 40)), "12: two dark zones — old M cave (2093) + dark crown (rows 42–63 x64..141, 1716) = 3809 cells; M sonar needed for the crown bridge/O chain")
	g.wh = Vector2(2253.7, 3156.9); g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target(); sim(2)
	g._do_sonar()
	for i in 12: sim(1)
	ok(g.ripples.size() > 0 and g.wall_rev.size() > 0, "12: M sonar lights the dark cave walls (wall_rev=%d)" % g.wall_rev.size())

	# v0.19 directional spike hitboxes: '>' left wall, '<' right wall, 'v' ceiling (synthetic)
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(2)
	g.hurt_cd = 0.0; g.hurt_count = 0
	g.wh = Vector2(1406.0, 1195.0)   # inside '>' at (70,59): left 12px of cell
	g._check_spikes()
	ok(g.hurt_count == 1, "v0.19 '>' side spike hits inside its left-12px hazard rect")
	g.hurt_cd = 0.0; g.hurt_count = 0
	g.wh = Vector2(1406.0, 1178.0)   # just above the hazard rect: no hit
	g._check_spikes()
	ok(g.hurt_count == 0, "v0.19 '>' spike does not hit when standing on its safe side")
	g.hurt_cd = 0.0; g.hurt_count = 0
	g.wh = Vector2(1454.0, 1595.0)   # inside '<' at (72,79): right 12px of cell
	g._check_spikes()
	ok(g.hurt_count == 1, "v0.19 '<' side spike hits inside its right-12px hazard rect")
	g.hurt_cd = 0.0; g.hurt_count = 0
	g.spikes_v.append(Vector2i(71, 70))  # synthetic ceiling spike in empty shaft cell
	g.wh = Vector2(1430.0, 1413.0)   # top 12px of cell (71,70)
	g._check_spikes()
	g.spikes_v.pop_back()
	ok(g.hurt_count == 1, "v0.19 'v' ceiling spike hits inside its top-12px hazard rect")

	# H horizontal launch: A3 (r119) → right into H → fly right → B3 (r119)
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(2)
	g.wh = Vector2(2330.0, 2376.9); g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target(); sim(2)
	down(KEY_A)
	var h_launched := false
	for i in 200:
		sim(1)
		if g.launch: h_launched = true; break
	up(KEY_A)
	ok(h_launched and not g.launch_vert and g.launch_dir > 0.0, "12: walking left into H at (104,118) launches WH right (wind gallery)")
	for i in 400:
		sim(1)
		if not g.launch and g.on_ground: break
	ok(g.on_ground and absf(g.wh.x - 2812.0) < 12.0 and absf(g.wh.y - 2376.9) < 2.0, "12: H flight crosses the gap, stops at the far wall and lands on B3 (x=%.1f)" % g.wh.x)

	# V chimney → summit-left ledge → B dash (real ending entry)
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(2)
	g.wh = Vector2(1890.0, 756.9); g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target(); sim(2)
	down(KEY_A)
	var v_fired := false
	for i in 200:
		sim(1)
		if g.launch_vert: v_fired = true; break
	up(KEY_A)
	ok(v_fired, "12: V chimney fires straight up from the r38 ledge (V at (89,38))")
	for i in 200:
		sim(1)
		if not g.launch: break
	down(KEY_D)
	for i in 200:
		sim(1)
		if g.on_ground: break
	up(KEY_D)
	ok(g.state == g.St.PLAY and g.on_ground and g.wh.y < 310.0 and g.wh.x > 1799.0 and g.wh.x < 1880.0, "12: V ride stops under the rock cap; D lands WH on the summit-left ledge (x=%.1f, y=%.1f)" % [g.wh.x, g.wh.y])
	for i in 160:
		down(KEY_D); sim(1); up(KEY_D)
		if g.wh.x >= 1925.0: break
	ok(g.wh.x >= 1925.0 and g.wh.x <= 1935.0 and g._aligned() and g.sight_vis and g._b_hint_allowed() and not g._bl_visible(), "12: on the left ledge, the telescope W is same-height & visible (no BL drawn) → B dash is aimed at the telescope; W is 160px away (outside the 46px band)")
	ok(g.state == g.St.PLAY, "12: left ledge is outside the W trigger band → no ending before the dash")
	down(KEY_B); up(KEY_B)
	for i in 80:
		sim(1)
		if g.state != g.St.PLAY: break
	ok(g.state == g.St.TELESCOPE and g.scope_stage == 0 and absf(g.scope_wh_from.x - 2022.0) < 2.0, "12: B dash to the telescope stops at x≈2022 (3.4 cells short, same as old BL landing) → telescope ending starts")

	print("[13] telescope ending — real final-map summit trigger: zoom-in, slow approach, fade, pixel POV, BL looks back, ENDING")
	ok(g.scope_t < 0.25 and g.scope_wh_from.distance_to(Vector2(2022.0, 296.8)) < 2.0 and g.scope_wh_to.distance_to(Vector2(2074.0, 297.0)) < 2.0, "telescope: B dash stops at x≈2022; WH starts the walk toward the W target (2074,297)")
	ok(g.scope_tex != null and g.scope_tex.get_width() == 2880 and g.scope_tex.get_height() == 945, "telescope: 240×135 POV pixel atlas loaded: 12×7 frames = 84 @ 12fps")
	var start_wh_x: float = g.wh.x
	down(KEY_ENTER); down(KEY_ESCAPE); sim(2); up(KEY_ENTER); up(KEY_ESCAPE)
	ok(g.state == g.St.TELESCOPE and g.scope_stage == 0 and g.scope_t > 0.0, "telescope: Enter/Esc are ignored while the ending plays")
	while g.scope_t < 0.55 and g.state == g.St.TELESCOPE: sim(1)
	ok(g.cam_zoom > 1.05 and g.cam_zoom < 1.9 and g.scope_black < 0.01, "telescope phase 1: camera zooms in on WH (zoom %.2f)" % g.cam_zoom)
	while g.scope_t < 1.9 and g.state == g.St.TELESCOPE: sim(1)
	ok(g.wh.distance_to(g.scope_wh_from) > 3.0 and g.wh.distance_to(g.scope_wh_to) > 0.3, "telescope phase 2: WH slowly walks toward the telescope (x %.1f → %.1f)" % [start_wh_x, g.wh.x])
	ok(g.cam_zoom > 2.1, "telescope: camera keeps closing in while WH walks (zoom %.2f)" % g.cam_zoom)
	while g.scope_t < 3.0 and g.state == g.St.TELESCOPE: sim(1)
	ok(g.wh.distance_to(g.scope_wh_to) < 0.6 and g.wh.distance_to(g.scope_tel_center) < 26.0, "telescope: WH has arrived right beside the telescope")
	ok(g.scope_black < 0.01, "telescope: still in the world just before the fade")
	while g.scope_t < 3.55 and g.state == g.St.TELESCOPE: sim(1)
	ok(g.scope_black > 0.05 and g.scope_black < 0.98 and g.scope_stage == 0, "telescope phase 3: screen gradually fades to black (%.2f)" % g.scope_black)
	for i in 90:
		sim(1)
		if g.scope_stage == 1: break
	ok(g.scope_stage == 1 and g.state == g.St.TELESCOPE and g.scope_black >= 0.99, "telescope phase 4: after black, view switches to the telescope POV")
	ok(g.cam_zoom == 1.0, "telescope: world camera zoom is parked while the pixel POV plays")
	while g.scope_pt < 0.8 and g.state == g.St.TELESCOPE: sim(1)
	ok(g.scope_black < 0.2, "telescope: pixel POV fades in from black")
	while g.scope_pt < 2.2 and g.state == g.St.TELESCOPE: sim(1)
	ok(g.state == g.St.TELESCOPE and g.scope_stage == 1, "telescope: distant dot → rocket reveal is playing (pt=%.2f)" % g.scope_pt)
	ok(g.scope_black < 0.01, "telescope: no black veil during the rocket reveal")
	while g.scope_pt < 4.9 and g.state == g.St.TELESCOPE: sim(1)
	ok(g.state == g.St.TELESCOPE and g.scope_pt >= 4.9, "telescope: pixel rocket + BL at the porthole phase reached")
	var total_frames: int = 0
	while g.state == g.St.TELESCOPE and total_frames < 900:
		sim(1); total_frames += 1
	ok(g.state == g.St.ENDING and g.telescope_ending and not g.rocket_ending, "telescope: after the pixel POV the telescope ending screen appears")
	ok(total_frames > 20 and total_frames < 360, "telescope: remaining ending played naturally (%d frames after pt≈4.9)" % total_frames)
	ok(g._fade > 0.8, "telescope: ending screen fades in from black")
	sim(40)
	ok(g.state == g.St.ENDING and g.telescope_ending, "telescope: ending subtitle stays on the ending screen")
	down(KEY_ENTER); up(KEY_ENTER); await process_frame
	ok(g.state == g.St.PLAY and g.level_i == 0 and g.telescope_ending == false and g.scope_stage == 0, "telescope: Enter on the ending starts a fresh run at room 01 and clears scope state")

	# W proximity trigger on the real summit (not via BL)
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(3)
	g.wh = Vector2(2070.0, 297.0); g.wh_v = Vector2.ZERO; g.on_ground = true; sim(2)
	ok(g.state == g.St.TELESCOPE and g.scope_stage == 0 and absf(g.scope_t) < 0.2, "W proximity on the summit (|dx|=20, |dy|=2) auto-triggers the telescope ending — and there is no BL tile in this level")
	g._load_level(0); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(2)
	ok(g.telescopes.is_empty(), "room 01 has no telescope; scope state clean after the final-map checks")


	print("")

	print("[v0.24] spawn captions + continuous music playlist")
	ok(g.KEY_HINT_TITLE == "操作键位" and ("A / D" in g.KEY_HINT_LINE1) and ("空格" in g.KEY_HINT_LINE1) and ("B" in g.KEY_HINT_LINE2) and ("Esc" in g.KEY_HINT_LINE2), "v0.24 level 01 key legend constants: 操作键位 (A/D, arrows, Space/W/↑, B, N, M, R, Esc)")
	ok(g.SPAWN_QUOTE_LEVELS == [1, 3, 5] and g.SPAWN_QUOTE_TEXTS[0] == "只要能够见到你，便没有事物能阻挡我来到你身边" and g.SPAWN_QUOTE_TEXTS[1] == "我对你的爱，让我穿过阻碍" and g.SPAWN_QUOTE_TEXTS[2] == "你的声音穿过黑暗给我带来光明", "v0.24 spawn quotes: 02/04/06 texts exact")
	ok(g.BGM_PLAYLIST == ["title", "day", "night", "battle"], "v0.24 music playlist order: title → day → night → battle")
	ok(g._bgm_cache.has("title") and not g._bgm_cache["title"].loop and not g._bgm_cache["day"].loop and not g._bgm_cache["night"].loop and not g._bgm_cache["battle"].loop, "v0.24: all 4 music streams loop=false — each song plays to its end before advancing")
	ok(g.bgm.finished.is_connected(g._on_bgm_finished), "v0.24: AudioStreamPlayer.finished drives the playlist")
	g._load_level(0); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(3)
	var song0: int = g._bgm_song_i
	var track0: String = g._bgm_track
	g._update_bgm(0.016)
	ok(g._bgm_track == g.BGM_PLAYLIST[song0 % 4], "v0.24: current track matches playlist index (got %s at %d)" % [g._bgm_track, song0])
	g._load_level(1); g.state = g.St.PLAY; g._fade = 0.0; sim(3)
	g._load_level(5); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear(); sim(8)
	g._load_level(11); g.state = g.St.PLAY; g._fade = 0.0; sim(4)
	ok(g._bgm_song_i == song0 and g._bgm_track == track0, "v0.24: changing level (01→02→06→12) does NOT switch the song; same track keeps playing")
	g.bgm.stop()
	g._on_bgm_finished()
	g._update_bgm(0.016)
	var song1: int = (song0 + 1) % g.BGM_PLAYLIST.size()
	ok(g._bgm_song_i == song1 and g._bgm_track == g.BGM_PLAYLIST[song1], "v0.24: playlist advances to the next song only when the current song has finished (now %s)" % g._bgm_track)


	print("RESULT  pass=%d  fail=%d" % [pass_n, fail_n])
	quit(0 if fail_n == 0 else 1)
