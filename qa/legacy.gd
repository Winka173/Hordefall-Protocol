extends "operation.gd"
# Checkpoints written by an earlier build must load, keep their contents and
# play on to extraction. Fixtures live in qa/saves. To add a set, copy this
# file into a checkout of that build and run it with QA_WRITE=<folder>.
const STAGES=["explore","horde","boss","carried"]
func write(folder):
	DirAccess.make_dir_recursive_absolute(folder)
	for n in STAGES.size():
		g.job=[2,4,10,7][n]
		g.account.classes=range(16)
		g.chosen_seed=5247+n*7919
		g.choice("hq")
		g.choice("deploy")
		g.choice("skip")
		if n==3:
			for zone in 2:
				g.op.leave(g)
				g.bag.s.merge({"due":0,"tray":[]},true)
				g.choice("travel_0")
				g.choice("skip")
		var ex=g.expedition
		if n in [1,2]:
			ex.update(g,91.)
			g.interact()
			for i in 300:
				g.player.health=120.
				g.tick(1./30.)
		if n==2:g.op.threat.boss(g,Vector2(0,6),7)
		for i in 60:
			g.player.health=120.
			g.tick(1./30.)
		g.checkpoint()
		var file=FileAccess.open(folder.path_join(STAGES[n]+".txt"),FileAccess.WRITE)
		file.store_string(var_to_str(g.expedition_saved))
		file.close()
		print(STAGES[n]," room=",g.room," phase=",ex.phase," foes=",g.enemies.size()," team=",g.op.team.units.size())
		g.menu()

func read(path):
	var name=path.get_file()
	var data=str_to_var(FileAccess.get_file_as_string(path))
	check(data is Dictionary and data.has("protocol"),name+" unreadable")
	g.expedition_saved=data.duplicate(true)
	g.start(true,"expedition")
	await process_frame
	check(g.state in ["play","pause"],name+" state "+g.state)
	if g.state=="pause":g.choice("resume")
	check(g.room==data.room and g.run_seed==data.seed and g.kills==data.kills,name+" run identity")
	check(g.enemies.size()==data.protocol.types.size(),"%s foes %d / %d"%[name,g.enemies.size(),data.protocol.types.size()])
	check(g.op.build.s.nodes==data.protocol.skills.nodes and g.op.build.s.gear==data.protocol.skills.gear,name+" build")
	check(g.op.s.version==data.protocol.s.version,name+" layout version")
	for i in 240:
		g.player.health=120.
		if g.state!="play":break
		g.tick(1./30.)
	# Save again with this build, then finish the remaining regions.
	resume()
	if g.state!="play":g.choice("deploy")
	check(g.state=="play",name+" second load "+g.state)
	while g.room<3 and g.state=="play":
		g.op.leave(g)
		g.bag.s.merge({"due":0,"tray":[]},true)
		g.choice("travel_0")
		g.choice("skip")
	check(g.room==3 and g.state=="play",name+" did not reach the last region")
	var ex=g.expedition
	ex.phase=5
	g.op.threat.boss(g,Vector2(0,6),39)
	kill()
	ex.update(g,.1)
	g.interact()
	check(g.op.s.won,name+" win")
	g.choice("evacuate")
	g.choice("skip")
	check(g.state=="victory",name+" ending "+g.state)
	g.menu()
	print("loaded ",name)

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.reduced=true
	if OS.get_environment("QA_WRITE"):write(OS.get_environment("QA_WRITE"))
	else:
		var folder=ProjectSettings.globalize_path("res://../qa/saves")
		var sets=DirAccess.get_directories_at(folder)
		check(sets.size()>0,"no fixtures")
		for build in sets:
			for file in DirAccess.get_files_at(folder.path_join(build)):
				if file.ends_with(".txt"):await read(folder.path_join(build).path_join(file))
	await done()
