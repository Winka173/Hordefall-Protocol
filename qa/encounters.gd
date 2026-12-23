extends "operation.gd"
func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.mobile=true
	g.language=1
	g.chosen_seed=67113
	var original=g.account.duplicate(true)
	g.choice("hq")
	g.choice("practice_build")
	g.choice("testlab")
	var o=g.op
	var d=g.drill
	var lab=d.lab
	check(lab.page,"panel")
	d.enemy=34
	lab.elite=13
	g.choice("testelite")
	var enemy=g.enemies.back()
	check(enemy.get_meta("elite",-1)==13 and enemy.has_meta("core_hp"),"forced elite")
	g.choice("testalpha")
	g.choice("testphase")
	g.choice("testphase")
	g.choice("testadvance")
	var boss=g.current_boss
	check(boss.get_meta("alpha_state").phase==2 and boss.health<boss.vitality*.33,"alpha phase")
	g.choice("testpace")
	g.choice("testevent")
	g.choice("testradio")
	check(o.director.current().id==1 and o.director.stage==1,"director")
	g.choice("testinspect")
	g.choice("testpack")
	g.choice("testlane")
	g.choice("testevac")
	await snap("encounters")
	g.choice("testsend")
	check(g.enemies.any(func(z):return z.get_meta("type_id",-1) in o.threat.POOLS[lab.wave]),"selected horde")
	check(o.threat.count(g)<=o.threat.budget and g.enemies.size()<=o.threat.cap,"cap")
	g.choice("return")
	g.tick(.033)
	for frame in 30:lab.sample(g,.034,4000)
	check(lab.metrics.contains("FPS") and lab.metrics.contains("4.0 MS SIM"),"frame sampling")
	await snap("inspect")
	g.damage(boss,5000,Vector2.UP,true)
	g.choice("drill")
	g.choice("testsignal")
	check(g.expedition.phase==3 and g.expedition.evac.kind==1 and o.threat.wave==1,"variant")
	g.choice("testexit")
	check(g.account==original and not g.drill.profile and not g.drill.lab.inspect,"leak")
	g.choice("testelite")
	check(not g.drill.profile and g.state=="brief","debug guard")
	print("Isolated encounter controls, elite, boss phase, director, event, horde, evacuation, budget")
	await done()
