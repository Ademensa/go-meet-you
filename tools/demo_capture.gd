extends SceneTree
## v1.0 final demo capture — real game scene, scripted inputs, 30 fps JPEG frames + caption timings.
## Run (windowed, NOT headless): godot --path . --script res://tools/demo_capture.gd
const F := 1.0 / 60.0
const OUT := "D:/3DGame_New/work_lovefor_you/demo_frames_hd/"
var g
var frames := 0
var cap_segs: Array = []
var cur_cap := ""
var cap_start := 0
var log_lines: Array = []

func _init() -> void: call_deferred("_run")

func cap(text: String) -> void:
	if cur_cap != "":
		cap_segs.append([cap_start, frames - cap_start, cur_cap])
	cur_cap = text
	cap_start = frames

func snap(n: int = 1) -> void:
	for i in n:
		for k in 2: g._process(F)
		g.queue_redraw()
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(OUT + "%05d.jpg" % frames, 0.9)
		frames += 1

func settle(level: int) -> void:
	g._load_level(level); g.state = g.St.PLAY; g._fade = 0.0; g._keys.clear()
	g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target()
	for i in 8: g._process(F)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	DisplayServer.window_set_position(Vector2i(-2400, -500)); DisplayServer.window_set_size(Vector2i(1920, 1080))
	await create_timer(0.7).timeout
	g = load("res://scenes/love_you.tscn").instantiate(); root.add_child(g)
	await create_timer(0.8).timeout
	g.set_process(false)
	g._keys.clear()
	print("DEMO frame buffer ", root.get_texture().get_width(), "x", root.get_texture().get_height())

	# ---------- A. menu ----------
	cap("LOVE YOU · 爱你 — 2D 黑白极简解谜平台跳跃 · 12 关　[ Enter / 空格 / 点击 ] 开始")
	await snap(120)

	# ---------- B. start → level 01 key legend ----------
	g._key_down(KEY_ENTER); g._key_up(KEY_ENTER)
	await snap(18)
	cap("第 1 关 · 操作键位牌：A/D 或 ←/→ 移动 · 空格/W/↑ 跳跃 · B 冲刺 · N 玻璃 · M 声呐 · R 回检查点 · Esc 菜单")
	await snap(78)
	g._key_down(KEY_D); await snap(45)
	g._key_down(KEY_SPACE); await snap(22); g._key_up(KEY_SPACE); await snap(35)
	g._key_up(KEY_D)
	await snap(25)

	# ---------- C. level 02 quote ----------
	settle(1)
	cap("第 2 关 ·「只要能够见到你，便没有事物能阻挡我来到你身边」")
	await snap(190)

	# ---------- D. level 04 glass / quote ----------
	settle(3)
	cap("第 4 关 ·「我对你的爱，让我穿过阻碍」— 按 N 让玻璃变透明，直接穿过去")
	await snap(35)
	g._key_down(KEY_N); g._key_up(KEY_N)
	await snap(20)
	g._key_down(KEY_D)
	var n4 := 0
	while n4 < 230 and (g.state == g.St.PLAY or n4 < 25):
		await snap(1); n4 += 1
		if g.state != g.St.PLAY: break
	g._key_up(KEY_D)
	await snap(25)

	# ---------- E. level 06 dark + sonar ----------
	settle(5)
	cap("第 6 关 ·「你的声音穿过黑暗给我带来光明」— 按 M，用「啦」声呐照亮黑暗")
	await snap(55)
	g._key_down(KEY_M); g._key_up(KEY_M)
	await snap(95)
	g._key_down(KEY_D); await snap(40); g._key_up(KEY_D)
	await snap(20)

	# ---------- F. level 09 V ----------
	settle(8)
	cap("第 9 关 · 踩上 V 竖弹块 → 直直向上，与 BL 相遇")
	await snap(35)
	g._key_down(KEY_D)
	var nf := 0
	while nf < 200:
		await snap(1); nf += 1
		if g.launch_vert: break
	g._key_up(KEY_D)
	await snap(15)
	for i in 120:
		await snap(1)
		if g.state == g.St.CLEAR: break
	await snap(25)

	# ---------- G. level 10 H + V ----------
	settle(9)
	cap("第 10 关 · 腾空 · 连弹：撞 H 横弹越过深坑 → 踩 V 竖弹直上")
	await snap(30)
	g._key_down(KEY_A)
	for i in 200:
		await snap(1)
		if g.launch and not g.launch_vert: break
	g._key_up(KEY_A)
	await snap(20)
	for i in 220:
		await snap(1)
		if not g.launch and g.on_ground: break
	g._key_down(KEY_A)
	for i in 220:
		await snap(1)
		if g.launch_vert: break
	g._key_up(KEY_A)
	for i in 160:
		await snap(1)
		if g.state == g.St.CLEAR: break
	await snap(25)

	# ---------- H. level 11 rocket: gameplay → launch → ending ----------
	settle(10)
	cap("第 11 关 · 升空 · 火箭 — 踩 V 上塔 → 落到右台 → 跳上玻璃桥 → 走向 T")
	await snap(25)
	g._key_down(KEY_A)
	for i in 220:
		await snap(1)
		if g.launch_vert: break
	g._key_up(KEY_A)
	g._key_down(KEY_D)
	for i in 240:
		await snap(1)
		if g.on_ground and not g.launch: break
	await snap(10)
	g._key_down(KEY_SPACE)
	for i in 16: g._process(F)
	g._key_down(KEY_D)
	for i in 10: g._process(F)
	g._key_up(KEY_SPACE)
	for i in 120:
		await snap(1)
		if g.on_ground: break
	cap("火箭升空 · 玻璃桥依次碎裂 ·「它乘着火箭，去了星星那里。」")
	for i in 480:
		await snap(1)
		if g.state != g.St.PLAY: break
	g._key_up(KEY_D)
	for i in 400:
		await snap(1)
		if g.state != g.St.LAUNCH: break
	await snap(45)

	# ---------- I. final entry + dark sonar ----------
	g._key_down(KEY_ENTER); g._key_up(KEY_ENTER)
	await snap(20)
	cap("第 12 关 · 终章「山心 · 协奏试炼」200×256 — 入口墙字「去山顶找望远镜」「快速上山通道左转」")
	await snap(125)
	g.wh = Vector2(2253.7, 3156.9); g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target()
	for i in 8: g._process(F)
	cap("逐格暗区：不按 M 时，墙与平台沉在黑暗里…")
	await snap(40)
	g._key_down(KEY_M); g._key_up(KEY_M)
	cap("按 M：「啦」——声波穿过黑暗，墙与平台短暂显形")
	await snap(110)

	# ---------- J. summit → B → telescope ending ----------
	settle(11)
	g.wh = Vector2(1890.0, 756.9); g.wh_v = Vector2.ZERO; g.on_ground = true; g.cam = g._camera_target()
	for i in 2: g._process(F)
	cap("山顶 · 踩 V 直上 → 落到左台 → 冲 B → 碰 W 望远镜")
	await snap(12)
	g._key_down(KEY_A)
	for i in 200:
		await snap(1)
		if g.launch_vert: break
	g._key_up(KEY_A)
	for i in 200:
		await snap(1)
		if not g.launch: break
	g._key_down(KEY_D)
	for i in 200:
		await snap(1)
		if g.on_ground: break
	g._key_up(KEY_D)
	for i in 160:
		g._key_down(KEY_D); await snap(1); g._key_up(KEY_D)
		if g.wh.x >= 1925.0: break
	await snap(6)
	g._key_down(KEY_B); g._key_up(KEY_B)
	for i in 80:
		await snap(1)
		if g.state != g.St.PLAY: break
	cap("「找 到 你 了 。」—— 隔着很远，他也看见你了。")
	for i in 520:
		await snap(1)
		if g.state == g.St.ENDING: break
	await snap(90)
	cap("")
	await snap(8)

	# save captions / finish
	if cur_cap != "":
		cap_segs.append([cap_start, frames - cap_start, cur_cap])
	var f := FileAccess.open("D:/3DGame_New/work_lovefor_you/demo_captions.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(cap_segs, "  "))
	f.close()
	print("DEMO_DONE frames=", frames, " captions=", cap_segs.size())
	quit()
