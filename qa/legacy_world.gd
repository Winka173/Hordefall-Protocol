extends "operation.gd"

func run():
	if not "profile-legacy-world" in OS.get_user_data_dir():
		push_error("Use the profile-legacy-world QA directory")
		quit(1)
		return
	g.setting_fx=false
	g.setting_music=false
	g.sound.settings(false,false)
	var old=ProjectSettings.get_setting("application/config/version") in ["1.9.0","1.10.0","1.11.0"]
	if old:
		g.chosen_seed=37152
		g.launching=true
		g.start(false,"expedition")
		g.choice("skip")
		g.op.director.make(g,[56,50,29])
		var t=g.story.district.buildings.back()[4]
		g.arena.wreckage.hit(g,t,0,t.pos,230,Vector2.RIGHT)
	else:
		g.preview=false
		g.read_save()
		g.preview=true
		g.choice("hq")
		check(g.op.s.version in [2,3,4] and g.arena.detour.active==(g.op.s.version==4) and g.run_seed==37152,"protocol changed")
		check(g.op.director.current().kind==(6 if g.op.s.version==2 else 4),"transformed old event")
		check(g.op.front.sites.is_empty()==(g.op.s.version==2),"appended fixtures")
	var lots=[]
	for b in g.story.district.buildings:
		lots.append([b[0],b[4].footprint,b[4].hp,b[1].mesh.get_aabb()])
	var stamp=[lots,g.story.spots.map(func(i):return i.pos),g.op.director.pack()]
	if old:
		var file=FileAccess.open("user://layout.bin",FileAccess.WRITE)
		file.store_var(stamp)
		file.close()
		g.preview=false
		g.checkpoint()
		g.preview=true
	else:
		var file=FileAccess.open("user://layout.bin",FileAccess.READ)
		check(file.get_var()==stamp,"layout or objectives changed")
		file.close()
		g.op.director.tick(g,.05)
	print("Old world ",g.run_seed," / ",lots.size()," buildings")
	await done()
