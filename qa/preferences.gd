extends "persistence.gd"

func run():
	if not "profile-exp19" in OS.get_user_data_dir() and not "profile-loot" in OS.get_user_data_dir():
		quit(1)
		return
	g.setting_fx=false
	g.setting_music=false
	g.sound.settings(false,false)
	g.language=1
	g.mobile=true
	g.chosen_seed=47102
	g.choice("hq")
	g.choice("preferences")
	g.choice("blueprint")
	check(not g.desk.blueprint,"locked blueprint")
	g.account.research=[1,2]
	g.choice("blueprint")
	g.choice("focus_3")
	check(g.desk.preference==3 and g.desk.blueprint==10,"selected focus")
	await snap("focus")
	g.choice("return")
	await snap("loadout112")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	var o=g.op
	for i in 3:
		g.numbers.clear()
		g.add_float(Vector2.ZERO,"12","fff2d3",37)
		g.add_float(Vector2(3,0),"30","ffca51",44)
		check(g.numbers.size()==[2,1,0][i],"damage numbers "+str(i))
		g.choice("damage_numbers")
	check(g.damage_numbers==0,"damage number cycle")
	g.numbers.clear()
	g.damage_numbers=1
	var initial=o.rng.state
	var before=o.loot_rng.state
	var plan=g.story.weapon_id()
	check(o.s.preference==3 and o.s.blueprint==10,"run snapshot")
	var count=0
	var boost=0
	for i in 1200:
		var id=o.Focus.weapon(g,1,i)
		count+=int(id==10)
		boost+=int(id in o.Focus.GUNS[3])
		check(id==o.Focus.weapon(g,1,i),"repeat")
	check(count>75 and count<215 and boost>170 and boost<360,"weights "+str([count,boost]))
	check(o.rng.state==initial and o.loot_rng.state==before,"stream coupling")
	for i in range(1,10):
		o.s.preference=i
		var total=0
		for j in 500:
			if o.Focus.passive(g,-1) in o.Focus.PASSIVES[i]:total+=1
		check(total>64 and total<200,"passive weight")
		g.player.health=30
		check(o.Focus.passive(g,3)==3,"emergency heal")
		g.player.health=120
	o.s.preference=3
	g.desk.preference=0
	g.desk.blueprint=0
	o.review.sample(g,.05)
	o.threat.spawn(g,Vector2(5.,1.),0,false,4)
	g.damage(g.enemies.back(),5000,Vector2.LEFT)
	o.director.withdraw(g)
	var logs=o.review.data.duplicate(true)
	check(logs.slow==1 and logs.kills.has(4) and logs.outcomes.get("skipped",0)>0,"log")
	await disk()
	check(g.op.s.preference==3 and g.story.weapon_id()==plan and g.op.s.blueprint==10,"restored focus")
	check(g.op.review.data.kills==logs.kills and g.op.review.data.pop==logs.pop,"restored combat")
	g.op.threat.boss(g,Vector2(4.,1.),0)
	g.expedition.phase=5
	g.op.review.tick(g,18.)
	g.damage(g.current_boss,5000,Vector2.LEFT,true,false,"RIFLE")
	g.finish(false)
	g.menu()
	g.choice("archive")
	g.choice("records18")
	g.choice("details")
	var r=g.account.history[0]
	check(r.review.boss[0]==18. and r.review.sources["RIFLE"]>0,"alpha counters")
	var report=preload("playtest_report.gd")
	var empty=report.summarize([])
	check(empty.extraction_pct==null and empty.over_34ms_pct==null,"no samples")
	var totals=report.summarize([r,{"win":true,"extract":true,"time":210}])
	check(totals.logged==1 and totals.runs==2 and totals.extraction_pct==50.,"legacy sample")
	check(totals.sectors[r.zones[0]].alpha==18. and totals.outcomes.skipped>0 and totals.kills.has(4),"aggregate logs")
	g.preview=false
	g.save_game()
	g.preview=true
	var stored=ConfigFile.new()
	stored.load("user://"+g.file_for("player"))
	check(stored.get_value("options","damage_numbers",-1)==1,"damage numbers saved")
	await snap("combat-log")
	g.choice("replayseed")
	check(g.desk.preference==3 and g.desk.blueprint==10 and g.chosen_seed==47102,"replay focus")
	print("9 loot themes, 1200 gun rolls, blueprint=",count,", frost=",boost,", persisted stats and replay")
	await done()
