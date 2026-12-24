extends "landmarks.gd"
# Build times of planned maps, taken in turn so that a busy machine hits all
# alike. QA_MAPS lists them. The first line of each also paints the ground.
func run():
	g.sound.settings(false,false)
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var maps=Array((OS.get_environment("QA_MAPS") if OS.has_environment("QA_MAPS") else "8,0").split(",")).map(func(v):return int(v))
	var all={}
	for k in 6:
		for id in maps:
			var t=Time.get_ticks_msec()
			visit(id)
			if not all.has(id):all[id]=[]
			all[id].append(Time.get_ticks_msec()-t)
	for id in maps:print("map ",id," ms ",all[id]," best ",all[id].slice(1).min())
	quit()
