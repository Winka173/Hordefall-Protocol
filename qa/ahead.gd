extends "dock_reach.gd"
# The regions on offer are painted ahead: the thread ends, the files it writes
# are the ones start() looks for, and the ground is the same as painted at once.
func run():
	var bad=[]
	var A=g.Area
	g.sound.settings(false,false)
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	for id in [12,30,29,8]:
		for old in DirAccess.get_files_at("user://"):
			if old.begins_with("ground-%d-"%id) or old.begins_with("relief-%d-"%id):DirAccess.remove_absolute("user://"+old)
		A.made.erase(id)
		preload("res://terrain.gd").reliefs.erase(id)
		g.op.s.frame=A.NOW
		var t=Time.get_ticks_msec()
		visit(id)
		var plain=[Time.get_ticks_msec()-t,hash(A.made[id][0]),hash(A.made[id][1].get_data()),hash(A.made[id][2].get_data()),hash(preload("res://terrain.gd").folded[id].get_data())]
		var files=Array(DirAccess.get_files_at("user://")).filter(func(f):return f.begins_with("ground-%d-"%id) or f.begins_with("relief-%d-"%id))
		for f in files:DirAccess.remove_absolute("user://"+f)
		A.made.erase(id)
		preload("res://terrain.gd").reliefs.erase(id)
		t=Time.get_ticks_msec()
		A.ahead([id])
		var call_=Time.get_ticks_msec()-t
		while A.painter.is_alive():await process_frame
		var spent=Time.get_ticks_msec()-t
		A.settle()
		for f in files:
			if not FileAccess.file_exists("user://"+f):bad.append("%d %s not written"%[id,f])
		t=Time.get_ticks_msec()
		visit(id)
		var second=[Time.get_ticks_msec()-t,hash(A.made[id][0]),hash(A.made[id][1].get_data()),hash(A.made[id][2].get_data()),hash(preload("res://terrain.gd").folded[id].get_data())]
		if plain.slice(1)!=second.slice(1):bad.append("%d other ground"%id)
		print("region ",id," painted on the way ",plain[0]," ms, painted ahead ",second[0]," ms, thread ",spent," ms, call ",call_," ms")
	print("PASS []" if bad.is_empty() else "FAIL "+str(bad))
	quit(int(not bad.is_empty()))
