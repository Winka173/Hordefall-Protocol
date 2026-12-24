extends "operation.gd"
# Many consecutive expeditions in one process, as in a long evening of play.
# Every run visits several regions, fights, breaks buildings, saves, loads and
# returns to the menu. Memory is read at the menu, where nothing should remain.
#   QA_RUNS (default 4), QA_ZONES (default 2), QA_BATTLE_SEED
# The extended suite plays six runs of all four regions.
func fight(steps):
	for i in steps:
		if g.state!="play":return
		g.player.health=120.
		if i%20==0:g.op.threat.send(g,1+i%3)
		if i%15==7:kill()
		if i%25==9:g.blast(g.flat(g.player)+Vector2.from_angle(i*1.7)*9.,3.,160)
		g.tick(1./30.)
		if i%30==0:await process_frame

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.reduced=true
	g.account.classes=range(16)
	g.account.danger=10
	var runs=int(OS.get_environment("QA_RUNS")) if OS.get_environment("QA_RUNS") else 4
	var zones=int(OS.get_environment("QA_ZONES")) if OS.get_environment("QA_ZONES") else 2
	var first=int(OS.get_environment("QA_BATTLE_SEED")) if OS.get_environment("QA_BATTLE_SEED") else 5247
	var log=[]
	for n in runs:
		# The second half replays the first. Caches are warm then, so growth is a leak.
		g.job=n%maxi(1,runs/2)%16
		g.chosen_seed=first+n%maxi(1,runs/2)*7919
		g.choice("hq")
		g.choice("deploy")
		g.choice("skip")
		for zone in zones:
			await fight(100)
			if zone==1:
				resume()
				if g.state!="play":g.choice("deploy")
				check(g.state=="play" and g.room==zone,"resume run %d state %s"%[n,g.state])
			if zone<zones-1:
				g.op.leave(g)
				g.bag.s.merge({"due":0,"tray":[]},true)
				g.choice("travel_0")
				g.choice("skip")
				g.op.build.s.mod=n%4
		g.op.s.won=true
		g.finish(true)
		g.menu()
		for i in 8:await process_frame
		log.append([n+1,snappedf(OS.get_static_memory_usage()/1048576.,.1),get_node_count(),int(Performance.get_monitor(Performance.OBJECT_COUNT)),int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),var_to_bytes(g.account).size()])
		print("run, static MiB, nodes, objects, orphans, resources, account bytes ",log[-1])
	check(log[-1][4]<=log[0][4],"orphan nodes grow")
	# Shared meshes and materials fill during the first runs and must then level off.
	if runs>=4:
		var half=runs/2
		var early=(log[half-1][1]-log[0][1])/(half-1)
		var late=(log[-1][1]-log[half][1])/(runs-half-1)
		print("MiB per run early %.2f, late %.2f"%[early,late])
		# The limit counts loads: every region and the one from the save.
		check(late<.8*(zones+1),"memory grows %.1f MiB per run"%late)
	await done()
