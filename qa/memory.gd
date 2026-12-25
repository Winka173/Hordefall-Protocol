extends "model_shot.gd"
# What stays in memory from region to region. Prints the script and engine heap,
# textures, buffers and objects after each visit. QA_MAPS picks the regions.

func mb(v):return "%7.1f"%(v/1048576.)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.launching=true
	g.chosen_seed=4415
	print("start heap ",mb(OS.get_static_memory_usage()))
	g.start(false,"expedition")
	g.choice("skip")
	for id in Array(option("QA_MAPS","0,8,16,5,0,8").split(",")).map(func(v):return int(v)):
		var t=Time.get_ticks_msec()
		visit(id)
		t=Time.get_ticks_msec()-t
		for i in 40:
			g.tick(1./60.)
			await process_frame
		print("map %2d %5d ms heap %s textures %s buffers %s objects %d nodes %d resources %d orphans %d"%[id,t,mb(OS.get_static_memory_usage()),
			mb(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),mb(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)),
			Performance.get_monitor(Performance.OBJECT_COUNT),Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
			Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	await done()
