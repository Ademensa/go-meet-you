extends SceneTree
func _init() -> void:
	var g=load("res://scenes/love_you.tscn").instantiate(); root.add_child(g)
	await process_frame
	var d={"rows":g.LEVELS[10],"checkpoints":[],"dark":g.LEVEL_DARK[10],"start_glass":g.LEVEL_START_GLASS[10]}
	for c in g.LEVEL_CHECKPOINTS[10]: d["checkpoints"].append([c.x,c.y])
	var f=FileAccess.open("D:/3DGame_New/work_lovefor_you/old_level11_dump.json",FileAccess.WRITE); f.store_string(JSON.stringify(d)); f.close()
	print("DUMP ok rows=",g.LEVELS[10].size()," w=",g.LEVELS[10][0].length()," cps=",d["checkpoints"])
	# print level10 (index 9) around H/V to see conventions
	for i in range(8,16): print("L10 ",i,g.LEVELS[9][i])
	# print first rows of old 11
	for i in [0,1,2,3,4,5,6,22,23]: print("L11 ",i,g.LEVELS[10][i].substr(0,40))
	quit(0)
