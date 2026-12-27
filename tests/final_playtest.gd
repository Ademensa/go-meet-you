extends SceneTree
## v0.18 dev harness (from v0.17 final): baked level 12 (200×256 协奏试炼版). Real key-only autopilot:
## entry → 晶尘试炼 (O→H→V→N glass wall/bridge→O→H→O→V(98,200)) → glass gallery → M dark cave → wind H gallery
## → 冠冕试炼 (O→H with N-opened glass wall→1-cell N trapdoor→V→dark crown M+N bridge→O×4) → V chimney → B dash at W → ending.
## v0.18: lower tail back to 4 O (no unclear V jump plate); glass gallery 8-step stair → 3 glass ledges + 3 O hops.
const F := 1.0 / 60.0
const MAP_JSON := "D:/3DGame_New/work_lovefor_you/final_level.json"
var g
var ops: Array = []
var opi := 0
var fail := 0
var samples: Array = []

func _init() -> void:
	call_deferred("_run")

func _say(s: String) -> void:
	print(s)

func _st() -> void:
	g.step(F)
	if g.state == g.St.PLAY:
		samples.append([g.wh.x, g.wh.y])

func _load_map() -> void:
	g._load_level(11)
	g.state = g.St.PLAY
	g._fade = 0.0
	g._keys.clear()
	_say("MAP loaded from baked level 12 (v0.24: v0.23 USER NEW MAP + level captions/playlist; old route): rows=%d cols=%d P=%s W=%s anchor=%s cps=%s dark=%d" % [g.gr, g.gc, str(g.wh_start), str(g.telescopes), str(g.bl), str(g.checkpoints), g.dark_cells.size()])

func _dir_key(d: int) -> int: return KEY_D if d > 0 else KEY_A

func _release_all() -> void:
	for k in [KEY_A, KEY_D, KEY_SPACE, KEY_N, KEY_M, KEY_B]:
		g._key_up(k)

func _run() -> void:
	ops = [
		{"op":"walk", "x":1005, "name":"base edge"},
		{"op":"hop", "dir":1, "hold":30, "name":"r251"},
		{"op":"walk", "x":1188, "name":"r251 edge"},
		{"op":"hop", "dir":1, "hold":30, "name":"r249"},
		{"op":"walk", "x":1368, "name":"r249 edge"},
		{"op":"hop", "dir":1, "hold":30, "name":"r247"},
		{"op":"walk", "x":1548, "name":"r247 edge"},
		{"op":"hop", "dir":1, "hold":30, "name":"r245"},
		{"op":"walk", "x":1910, "name":"O pad 245"},
		{"op":"say", "text":"-- 晶尘试炼 v0.18 (O -> H -> V -> N glass wall/bridge -> O -> H -> 4 O -> r185) --"},
		{"op":"hop", "dir":1, "hold":46, "name":"O r245 -> r240", "trace":true},
		{"op":"hit_h", "dir":1, "name":"H1 -> left landing r240"},
		{"op":"ride_v", "x":1610, "steer":1, "name":"V -> r210 landing"},
		{"op":"walk", "x":1970, "name":"before glass wall"},
		{"op":"key", "key":KEY_N, "name":"N: pass glass wall"},
		{"op":"walk", "x":1996, "name":"through glass wall"},
		{"op":"key", "key":KEY_N, "name":"N: glass bridge solid"},
		{"op":"walk", "x":2270, "name":"O pad r210"},
		{"op":"hop", "dir":1, "hold":46, "name":"O r210 -> r205", "trace":true},
		{"op":"hit_h", "dir":1, "name":"H2 -> left landing r205"},
		{"op":"walk", "x":1925, "name":"r205 O pad"},
		{"op":"hop", "dir":1, "hold":46, "name":"O r205 -> r200", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":1990, "name":"r200 O pad"},
		{"op":"hop", "dir":-1, "hold":46, "name":"O r200 -> r195", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":1925, "name":"r195 O pad"},
		{"op":"hop", "dir":1, "hold":46, "name":"O r195 -> r190", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":1990, "name":"r190 O pad"},
		{"op":"hop", "dir":-1, "hold":46, "name":"O r190 -> r185", "trace":true},
		{"op":"wait", "n":14},
		{"op":"walk", "x":1550, "name":"r185 top ledge before glass wall"},
		{"op":"say", "text":"-- 琉璃回廊 v0.18: N墙 → 玻璃2 → O → O → 玻璃1 → O → cp1 --"},
		{"op":"key", "key":KEY_N, "name":"N: glass-pass"},
		{"op":"walk", "x":1490, "name":"through glass wall"},
		{"op":"key", "key":KEY_N, "name":"N: glass solid"},
		{"op":"walk", "x":1510, "name":"clear of g1"},
		{"op":"hop", "dir":-1, "hold":28, "name":"g1 r183", "trace":true},
		{"op":"walk", "x":1270, "name":"g1 left"},
		{"op":"hop", "dir":-1, "hold":28, "name":"g2 r181", "trace":true, "delay":12},
		{"op":"walk", "x":1170, "name":"g2 O pad"},
		{"op":"hop", "dir":1, "hold":46, "name":"O -> F176", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":1290, "name":"F176 O pad"},
		{"op":"hop", "dir":-1, "hold":46, "name":"O -> F171", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":1250, "name":"F171 right edge"},
		{"op":"hop", "dir":1, "hold":28, "name":"G3 r169", "trace":true},
		{"op":"walk", "x":1440, "name":"G3 O pad"},
		{"op":"hop", "dir":1, "hold":46, "name":"O -> F164", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":1640, "name":"F164 right edge"},
		{"op":"hop", "dir":1, "hold":28, "name":"hop -> cp1 r162", "trace":true},
		{"op":"wait", "n":14},
		{"op":"say", "text":"-- dark cave (M) --"},
		{"op":"walk", "x":1700, "name":"cp1 touch"},
		{"op":"key", "key":KEY_M, "name":"M sonar"},
		{"op":"walk", "x":2008, "name":"cp1 right edge"},
		{"op":"hop", "dir":1, "hold":30, "name":"D1 r160"},
		{"op":"walk", "x":2210, "name":"D1 edge"},
		{"op":"hop", "dir":1, "hold":30, "name":"D2 r158"},
		{"op":"walk", "x":2448, "name":"D2 edge"},
		{"op":"hop", "dir":1, "hold":30, "name":"D3 r156"},
		{"op":"walk", "x":2668, "name":"D3 edge"},
		{"op":"hop", "dir":1, "hold":30, "name":"D4 r154"},
		{"op":"walk", "x":2888, "name":"D4 edge"},
		{"op":"hop", "dir":1, "hold":30, "name":"D5 r152"},
		{"op":"walk", "x":2930, "name":"D5 O pad"},
		{"op":"hop", "dir":-1, "hold":46, "name":"O -> r147"},
		{"op":"walk", "x":2400, "name":"r147 O pad"},
		{"op":"hop", "dir":1, "hold":46, "name":"O -> r142"},
		{"op":"walk", "x":2900, "name":"r142 O pad"},
		{"op":"hop", "dir":-1, "hold":46, "name":"O -> r137"},
		{"op":"wait", "n":14},
		{"op":"say", "text":"-- wind gallery (H x3 + O x4 + V wind-eye) --"},
		{"op":"walk", "x":2850, "name":"r137 O pad"},
		{"op":"hop", "dir":1, "hold":46, "name":"O -> A1 r131"},
		{"op":"hit_h", "dir":1, "name":"H1 -> B1"},
		{"op":"walk", "x":2710, "name":"B1 O pad"},
		{"op":"hop", "dir":1, "hold":46, "name":"O -> A2 r125"},
		{"op":"hit_h", "dir":1, "name":"H2 -> B2"},
		{"op":"walk", "x":2410, "name":"B2 O pad"},
		{"op":"hop", "dir":-1, "hold":46, "name":"O -> A3 r119"},
		{"op":"hit_h", "dir":-1, "name":"H3 -> B3"},
		{"op":"walk", "x":2610, "name":"B3 O pad"},
		{"op":"hop", "dir":-1, "hold":46, "name":"O -> r113", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":2210, "name":"r113 V pad (110,113)"},
		{"op":"ride_v", "x":2210, "steer":1, "name":"V (110,113) wind eye -> cp2 r88"},
		{"op":"wait", "n":14},
		{"op":"walk", "x":2250, "name":"cp2 touch"},
		{"op":"hop", "dir":-1, "hold":28, "name":"hop over V exit hole -> cp2 left", "trace":true},
		{"op":"wait", "n":12},
		{"op":"say", "text":"-- 冠冕试炼 (crown: O -> H through N glass wall -> N trapdoor -> V -> dark crown + M sonar + N bridge -> O x4) --"},
		{"op":"walk", "x":2050, "name":"r88 O pad"},
		{"op":"hop", "dir":1, "hold":46, "name":"O r88 -> r83", "trace":true},
		{"op":"key", "key":KEY_N, "name":"N: open glass wall for H flight"},
		{"op":"hit_h", "dir":1, "name":"H1 -> through glass wall -> left landing"},
		{"op":"ride_v", "x":1430, "steer":1, "name":"walk onto trapdoor -> V -> r58"},
		{"op":"key", "key":KEY_M, "name":"M: sonar in dark crown"},
		{"op":"key", "key":KEY_N, "name":"N: glass bridge solid"},
		{"op":"walk", "x":1985, "name":"glass bridge edge"},
		{"op":"walk", "x":2270, "name":"O pad r58"},
		{"op":"key", "key":KEY_M, "name":"M: sonar (O chain)"},
		{"op":"hop", "dir":1, "hold":46, "name":"O r58 -> r53", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":2350, "name":"r53 O pad"},
		{"op":"hop", "dir":-1, "hold":46, "name":"O r53 -> r48", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":2050, "name":"r48 O pad"},
		{"op":"hop", "dir":1, "hold":46, "name":"O r48 -> r43", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":2130, "name":"r43 O pad"},
		{"op":"hop", "dir":-1, "hold":46, "name":"O r43 -> r38", "trace":true},
		{"op":"wait", "n":12},
		{"op":"walk", "x":1890, "name":"cp3"},
		{"op":"wait", "n":14},
		{"op":"walk", "x":1890, "name":"cp3 touch"},
		{"op":"say", "text":"-- V chimney & summit --"},
		{"op":"ride_v", "x":1790, "steer":1, "name":"V chimney -> summit ledge"},
		{"op":"walk", "x":1930, "name":"B dash start"},
		{"op":"dash", "name":"B dash to telescope W / telescope ending"},
	]
	var scene = load("res://scenes/love_you.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	g = scene
	_load_map()
	for op in ops:
		if g.state != g.St.PLAY:
			_say("STOP state=%d at op %d" % [g.state, opi]); break
		await _do(op)
		opi += 1
	_say("END state=%d wh=%s on_ground=%s glass=%s cp_i=%d done=%s" % [g.state, str(g.wh), str(g.on_ground), str(g.glass_state), g.checkpoint_i, str(g.checkpoint_done)])
	if g.state == g.St.TELESCOPE:
		var ne := 0
		while g.state == g.St.TELESCOPE and ne < 900:
			g._process(F); ne += 1
		_say("ENDING after %d frames: state=%d telescope_ending=%s rocket_ending=%s" % [ne, g.state, str(g.telescope_ending), str(g.rocket_ending)])
		if g.state != g.St.ENDING or not g.telescope_ending:
			fail += 1
	if fail == 0:
		var sf := FileAccess.open("D:/3DGame_New/work_lovefor_you/final_route_samples.json", FileAccess.WRITE)
		if sf != null:
			sf.store_string(JSON.stringify(samples)); sf.close()
	_say("samples=%d" % samples.size())
	_say("FINISH fail=%d" % fail)
	quit(0 if fail == 0 else 1)

func _do(op: Dictionary) -> void:
	var kind: String = op["op"]
	match kind:
		"walk":
			_walk_to(float(op["x"]), int(op.get("max", 1200)), op.get("name", ""))
		"hop":
			_hop(int(op["dir"]), int(op.get("hold", 30)), int(op.get("max", 180)), op.get("name", ""), bool(op.get("trace", false)), int(op.get("delay", 0)))
		"hit_h":
			_hit_h(int(op["dir"]), int(op.get("max", 600)), op.get("name", ""))
		"ride_v":
			_ride_v(float(op["x"]), int(op["steer"]), int(op.get("max", 900)), op.get("name", ""))
		"drop_v":
			_drop_v(int(op.get("steer", 1)), int(op.get("max", 900)), op.get("name", ""))
		"dash":
			_dash(op.get("name", ""))
		"wait":
			for i in int(op["n"]): _st()
			_say("wait %d -> wh=%s ground=%s" % [int(op["n"]), str(g.wh), str(g.on_ground)])
		"key":
			g._key_down(int(op["key"])); _st(); g._key_up(int(op["key"])); _st()
			_say("key %s -> state=%d glass=%s wh=%s" % [op["key"], g.state, str(g.glass_state), str(g.wh)])
		"say":
			_say(op["text"])
		_:
			_say("unknown op " + kind); fail += 1

func _walk_to(x: float, maxf: int, name: String) -> void:
	var d: int = 1 if x > g.wh.x else -1
	var k: int = _dir_key(d)
	g._key_down(k)
	var n := 0
	while n < maxf and g.state == g.St.PLAY and absf(g.wh.x - x) > 2.5:
		_st(); n += 1
	g._key_up(k)
	for i in 2: _st()
	_say("walk %s x=%.0f -> %.1f,%.1f ground=%s g=%s n=%d" % [name, x, g.wh.x, g.wh.y, str(g.on_ground), str(g.glass_state), n])
	if n >= maxf or absf(g.wh.x - x) > 8.0:
		_say("  !! walk did not reach"); fail += 1

func _hop(d: int, hold: int, maxf: int, name: String, trace: bool = false, delay: int = 0) -> void:
	var k: int = _dir_key(d)
	g._key_down(KEY_SPACE)
	for i in delay:
		if g.state != g.St.PLAY: break
		_st()
		if trace: _say("  tr d%d x=%.1f y=%.1f vy=%.0f gnd=%s" % [i, g.wh.x, g.wh.y, g.wh_v.y, str(g.on_ground)])
	g._key_down(k)
	for i in hold:
		if g.state != g.St.PLAY: break
		_st()
		if trace: _say("  tr h%d x=%.1f y=%.1f vy=%.0f gnd=%s" % [i, g.wh.x, g.wh.y, g.wh_v.y, str(g.on_ground)])
	g._key_up(KEY_SPACE)
	var n := 0
	while n < maxf and g.state == g.St.PLAY and not g.on_ground:
		_st(); n += 1
		if trace: _say("  tr a%d x=%.1f y=%.1f vy=%.0f gnd=%s" % [n, g.wh.x, g.wh.y, g.wh_v.y, str(g.on_ground)])
	# settle a couple frames on the ground (keep direction? release immediately to avoid overshoot)
	g._key_up(k)
	for i in 2: _st()
	_say("hop %s dir=%d -> %.1f,%.1f ground=%s g=%s air=%d" % [name, d, g.wh.x, g.wh.y, str(g.on_ground), str(g.glass_state), n])
	if n >= maxf:
		_say("  !! hop timeout"); fail += 1

func _hit_h(d: int, maxf: int, name: String) -> void:
	var k: int = _dir_key(d)
	g._key_down(k)
	var n := 0
	while n < maxf and g.state == g.St.PLAY and not g.launch and not g.dash:
		_st(); n += 1
	g._key_up(k)
	var n2 := 0
	while n2 < maxf and g.state == g.St.PLAY and (g.launch or not g.on_ground):
		_st(); n2 += 1
	for i in 3: _st()
	_say("hit_h %s dir=%d -> %.1f,%.1f ground=%s launch=%s n=%d/%d" % [name, d, g.wh.x, g.wh.y, str(g.on_ground), str(g.launch), n, n2])
	if n >= maxf or n2 >= maxf:
		_say("  !! hit_h fail"); fail += 1

func _ride_v(x: float, steer: int, maxf: int, name: String) -> void:
	var k: int = _dir_key(1 if x > g.wh.x else -1)
	g._key_down(k)
	var n := 0
	while n < maxf and g.state == g.St.PLAY and not g.launch:
		_st(); n += 1
	g._key_up(k)
	if not g.launch:
		_say("ride_v %s: V did not fire at %.1f,%.1f" % [name, g.wh.x, g.wh.y]); fail += 1; return
	var rise := 0.0
	while g.launch and g.state == g.St.PLAY:
		_st(); rise += F
	_say("  ride_v after launch: x=%.1f y=%.1f on_ground=%s" % [g.wh.x, g.wh.y, str(g.on_ground)])
	var ks: int = _dir_key(steer)
	g._key_down(ks)
	var n2 := 0
	while n2 < maxf and g.state == g.St.PLAY and not g.on_ground:
		_st(); n2 += 1
		if n2 <= 14 or n2 % 20 == 0: _say("  ride_v a%d x=%.1f y=%.1f vy=%.0f gnd=%s" % [n2, g.wh.x, g.wh.y, g.wh_v.y, str(g.on_ground)])
	g._key_up(ks)
	for i in 3: _st()
	_say("ride_v %s -> %.1f,%.1f ground=%s n=%d/%d rise=%.2fs" % [name, g.wh.x, g.wh.y, str(g.on_ground), n, n2, rise])
	if n2 >= maxf:
		_say("  !! ride_v fail"); fail += 1

func _drop_v(steer: int, maxf: int, name: String) -> void:
	var n0 := 0
	g._key_down(KEY_N); _st(); g._key_up(KEY_N)
	while n0 < maxf and g.state == g.St.PLAY and not g.launch:
		_st(); n0 += 1
	if not g.launch:
		_say("drop_v %s: V did not fire after N at %.1f,%.1f" % [name, g.wh.x, g.wh.y]); fail += 1; return
	var rise := 0.0
	while g.launch and g.state == g.St.PLAY:
		_st(); rise += F
	_say("  drop_v after launch: x=%.1f y=%.1f on_ground=%s" % [g.wh.x, g.wh.y, str(g.on_ground)])
	var ks: int = _dir_key(steer)
	g._key_down(ks)
	var n2 := 0
	while n2 < maxf and g.state == g.St.PLAY and not g.on_ground:
		_st(); n2 += 1
		if n2 <= 14 or n2 % 20 == 0: _say("  drop_v a%d x=%.1f y=%.1f vy=%.0f gnd=%s" % [n2, g.wh.x, g.wh.y, g.wh_v.y, str(g.on_ground)])
	g._key_up(ks)
	for i in 3: _st()
	_say("drop_v %s -> %.1f,%.1f ground=%s n=%d/%d rise=%.2fs" % [name, g.wh.x, g.wh.y, str(g.on_ground), n0, n2, rise])
	if n2 >= maxf: _say("  !! drop_v fail"); fail += 1

func _dash(name: String) -> void:
	g._key_down(KEY_B); g._key_up(KEY_B)
	var n := 0
	while n < 120 and g.state == g.St.PLAY:
		_st(); n += 1
	_say("dash %s -> state=%d wh=%.1f,%.1f dash=%s n=%d" % [name, g.state, g.wh.x, g.wh.y, str(g.dash), n])
	if g.state != g.St.TELESCOPE and g.state != g.St.ENDING:
		_say("  !! dash did not trigger telescope ending"); fail += 1

func _init_ops() -> void:
	pass

