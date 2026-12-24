extends "persistence.gd"

func spawn_at(id,p):
	check(g.op.threat.spawn(g,p,0,false,id),"spawn "+str(id))
	return g.enemies.back()

func launch(id,p):
	var z=spawn_at(id,p+Vector2(0,-3.4))
	z.focus_point=p
	z.windup=.01
	g.Feral.attack(g,z,g.flat(z),Vector2.DOWN,3.4,.02)
	g.damage(z,10000,Vector2.UP)

func sum_hp(values):
	var total=0.
	for hp in values.values():total+=hp
	return total

func chain_and_legacy():
	var barrel=g.arena.barrels[0][0]
	g.player.position=g.surface(barrel+Vector2(.6,0))
	g.detonate(barrel,1.,1,false,"BLAST","enemy.44")
	await disk()
	g.hurt=0.
	g.advance(.35)
	check(g.op.review.data.incoming.get("enemy.44",0)>0,"delayed barrel after save")
	var p=g.flat(g.player)
	g.checkpoint()
	# Simulate an older save with no attribution fields anywhere.
	var save=g.expedition_saved
	save.protocol.review.erase("incoming")
	save.protocol.review.erase("injuries")
	save.protocol.s.erase("wound_owner")
	save.protocol.s.wound=1.2
	save.protocol.alerts=[[.4,p,"impact",1.3,8]]
	save.hazards.fires=[[p,2.,.15]]
	save.expedition.acid=[[p,p,.1]]
	save.expedition.delayed=[[.2,"blast",p,14]]
	var prior=save.protocol.s.damage_taken
	g.menu()
	g.choice("hq")
	g.hurt=0.
	g.update_effects(.12)
	g.hurt=0.
	g.advance(.21)
	g.hurt=0.
	g.op.update(g,.25)
	g.hurt=0.
	g.op.threat.tick(g,.2)
	var d=g.op.review.data
	for key in ["ACID","FIRE","BLEED","INFECTED"]:
		check(d.incoming.has("other."+key),"old event "+key)
	check(sum_hp(d.incoming)+prior==g.op.s.damage_taken,"preserve untracked total")
	g.menu()
	g.expedition_saved={}

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.language=1
	g.chosen_seed=47102
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	await chain_and_legacy()
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	var p=g.flat(g.player)
	g.hurt=0.
	g.dash_time=.12
	g.injure(20,"DASH")
	g.dash_time=0.
	g.armor=1
	g.injure(20,"ARMOR")
	g.injure(20,"BLOCKED")
	check(g.op.review.data.incoming.is_empty() and g.op.s.damage_taken==0,"blocked damage")
	g.hurt=0.
	g.gear=-1
	g.blood=0
	launch(32,p)
	launch(33,p)
	var volleys=g.incidents.filter(func(e):return e[1]=="volley")
	check(volleys.size()==3 and g.pools.size()==2,"feral shots")
	g.advance(.1)
	var time_left=volleys[1][0]
	var arsonist=spawn_at(42,p+Vector2.RIGHT*3.)
	g.op.threat.pulse(g,arsonist,42,-1)
	g.damage(arsonist,10000,Vector2.UP)
	await disk()
	volleys=g.incidents.filter(func(e):return e[1]=="volley")
	check(volleys.size()==3 and is_equal_approx(volleys[1][0],time_left) and volleys[1][7]=="efa849","resume volley")
	var d=g.op.review.data
	g.hurt=0.
	g.advance(.62)
	check(d.incoming.get("enemy.32",0)>0 and d.incoming.get("enemy.32")==d.injuries.get("HEMLOCK"),"posthumous volley")
	g.hurt=0.
	g.update_effects(1.38)
	check(d.incoming.get("enemy.33",0)>0 and d.incoming.get("enemy.33")==d.injuries.get("ACID"),"posthumous acid")
	g.hurt=0.
	g.op.threat.tick(g,1.3)
	var direct=d.incoming.get("enemy.42",0)
	check(direct>0,"delayed warning")
	g.fx_field.track(g,.08)
	g.op.threat.boss(g,p+Vector2(1.,0.),2,1)
	var z=g.current_boss
	var a=z.get_meta("alpha_state")
	a.cast="bleed"
	a.to=p
	a.from=g.flat(z)
	g.hurt=0.
	g.op.threat.alpha.strike(g,z,a)
	var initial=d.incoming.get("boss.2",0)
	check(initial>0 and g.op.s.wound>0,"boss sweep")
	g.damage(z,10000,Vector2.UP)
	await disk()
	d=g.op.review.data
	g.hurt=0.
	g.fx_field.track(g,.09)
	check(d.incoming.get("enemy.42",0)>direct and d.injuries.get("FIRE",0)>0,"fire timer and owner")
	g.hurt=0.
	g.op.update(g,.92)
	check(d.incoming.get("boss.2",0)>initial and d.injuries.get("BLEED",0)>0,"bleeding after resume")
	g.hurt=0.
	g.injure(7,"TOXIN",p)
	check(d.incoming.has("other.TOXIN"),"environment")
	g.hurt=0.
	g.player.health=2.
	var walker=spawn_at(0,p+Vector2(.58,0))
	walker.cooldown=0.
	for i in 12:g.update_enemies(.02)
	check(d.incoming.get("enemy.0")==2 and d.contact.get(0)==2 and g.player.health==0,"melee overkill")
	check(sum_hp(d.incoming)==g.op.s.damage_taken and sum_hp(d.injuries)==g.op.s.damage_taken,"sum vs health")
	g.finish(false)
	g.preview=false
	g.save_game()
	g.preview=true
	g.menu()
	g.choice("archive")
	g.choice("records18")
	g.choice("breakdown")
	await snap("dealt")
	g.choice("losses")
	check(g.desk.breakdown and g.desk.incoming_page==0,"open losses")
	await snap("incoming")
	g.choice("morelosses")
	g.language=0
	await snap("incoming-en")
	check(g.desk.incoming_page==1,"second page")
	g.choice("dealt")
	check(g.desk.incoming_page==-1,"return to outgoing")
	var r=g.account.history[0]
	var old=r.duplicate(true)
	old.review.erase("incoming")
	old.review.erase("injuries")
	old.damage_taken=17
	var report=preload("playtest_report.gd").summarize([r,old])
	check(report.incoming==d.incoming and report.injuries==d.injuries and report.untracked_hp==17,"mixed history")
	g.account.history.append(old)
	g.choice("losses")
	g.choice("morelosses")
	g.choice("nextpage")
	check(g.desk.incoming_page==0 and g.desk.page==1,"new record starts on first page")
	g.language=1
	await snap("incoming-legacy")
	print("Lost ",r.damage_taken," HP ",d.incoming," ",d.injuries)
	await done()
