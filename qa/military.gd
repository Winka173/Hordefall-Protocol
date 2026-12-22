extends "persistence.gd"

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=5247
	g.job=2
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	g.op.director.withdraw(g)
	var p=preload("res://district.gd").street(18.,0.)
	g.player.position=g.surface(p)
	g.track(.2)
	g.camera.size=13.
	var team=g.op.team
	for i in 18:
		check(team.soldier(g,i,p+Vector2(1,0),9.),"soldier "+str(i))
		var u=team.units.back()
		check(u.role==team.DUTIES[i] and u.soldier==i,"role")
		if not g.enemies:g.op.threat.spawn(g,p+Vector2(2.1,1.1),0,false,0)
		team.tick(g,1.03)
		team.tick(g,14.)
		check(team.units.size()==1 and team.units[0].owner=="class","unit lifecycle")
		await process_frame
	var m=g.op.military
	for id in 15:
		check(m.deploy(g,id),"no route "+str(id))
		check(not m.deploy(g,9),"overlap "+str(id))
		if id==7:
			g.op.gunship.tick(g,20.)
		elif id==13:g.convoy.update_strike(g,4.)
		elif m.s:
			if id==0:
				m.tick(g,1.5)
				var elapsed=m.s.time
				await disk()
				m=g.op.military
				team=g.op.team
				check(m.s.time==elapsed and m.s.shots==0,"approach resume")
			m.tick(g,m.s.approach+.62-m.s.time)
			if id in [0,6]:
				check(team.units.size()==3,"troops "+str(id))
				if id==0:
					await disk()
					m=g.op.military
					team=g.op.team
					check(team.units.size()==3 and team.units.back().has("soldier"),"squad restore")
					m.tick(g,.1)
					check(m.s.shots==1,"double delivery")
			g.track(.01)
			if id<6:g.camera.position+=g.world(m.s.to-g.flat(g.player))*.73
			if id in [0,2,5,6,8,9,14]:await snap("army"+str(id))
			m.tick(g,50.)
			check(m.body==null and m.ring==null,"cleanup")
		team.tick(g,61.)
		check(team.units.size()==1 and team.units[0].owner=="class","persistent drone "+str(id))
		check(not m.busy(g),"vehicle lifecycle "+str(id))
		await process_frame
	g.op.s.condition=g.op.Rules.ISOLATED
	check(not m.deploy(g,5) and not team.soldier(g,3,p,48.),"isolation")
	print("18 soldiers, 6 ground, 9 air, two disk restores, class drone retained")
	await done()
