extends "persistence.gd"

func launch():
	g.menu()
	g.expedition_saved={}
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	g.armor=0
	g.hurt=0
	g.gear=-1

func hit(amount,reason,id="",move=""):
	g.hurt=0.
	g.injure(amount,reason,null,id,move)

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
	launch()
	g.armor=1
	hit(20,"BLAST")
	g.injure(40,"FIRE")
	g.dash_time=.2
	hit(12,"ACID")
	g.dash_time=0.
	check(g.last_hits.hits.is_empty(),"blocked hits")
	for i in 7:
		g.run_time_total+=1.
		hit(1,"BLEED","enemy.0")
	check(g.last_hits.hits.size()==4,"bounded history")
	g.run_time_total=72.
	hit(9,"ACID","enemy.33")
	check(g.last_hits.hits.size()==1,"forget stale hits")
	g.run_time_total=77.7
	hit(11,"HEMLOCK","enemy.32","volley")
	g.run_time_total=80.6
	hit(6,"FIRE","enemy.42")
	g.attach(0)
	g.attach(0)
	g.attach(11)
	g.attach(15)
	g.switch_gun(0)
	g.player.health=5.
	await disk()
	check(g.gun==0 and g.primary!=0 and g.last_hits.hits.size()==3,"load active weapon and sequence")
	g.run_time_total=82.25
	var p=g.flat(g.player)
	g.op.threat.boss(g,p+Vector2.RIGHT,2,1)
	var z=g.current_boss
	var a=z.get_meta("alpha_state")
	a.cast="sweep"
	a.from=g.flat(z)
	a.to=p
	g.hurt=0.
	g.op.threat.alpha.strike(g,z,a)
	var fatal=g.last_hits.fatal
	check(fatal.hits.size()==4 and fatal.hits[0].attacker=="boss.2" and fatal.hits[0].move=="sweep","boss sweep")
	check(g.LastHits.elapsed_text(fatal.hits[0].time-fatal.hits[3].time)=="−10.3 s","consistent half-tenth rounding")
	check(fatal.hits[0].loss==5 and fatal.hits[3].reason=="ACID","overkill and newest first")
	check(fatal.weapon==0 and fatal.parts==[0,11,15] and fatal.ranks==[2,1,1],"current gun and ranks")
	g.finish(false)
	check(g.state=="death" and g.account.history[0].last_hits==fatal,"death saved")
	await snap("last-hits")
	g.preview=false
	g.save_game()
	g.menu()
	g.account=g.Operation.account()
	g.read_save()
	g.preview=true
	check(g.account.history[0].last_hits==fatal,"archive on disk")
	g.choice("archive")
	g.choice("records18")
	g.choice("breakdown")
	g.choice("lasthits")
	check(g.desk.show_hits,"archive recent hits")
	await snap("last-hits-archive")
	g.choice("dealt")
	var old=g.account.history[0].duplicate(true)
	old.erase("last_hits")
	g.account.history.append(old)
	g.choice("nextpage")
	await snap("last-hits-legacy")
	if DisplayServer.get_name()!="headless":
		check(not g.hud.actions.any(func(a):return a[1]=="lasthits"),"no fabricated old recap")
	check(not g.desk.show_hits and g.desk.breakdown,"back to chart")
	launch()
	check(g.last_hits.hits.is_empty() and not g.last_hits.fatal,"retry reset")
	hit(5,"FIRE")
	g.op.s.won=true
	g.finish(true)
	check(g.state=="victory" and not g.account.history[0].has("last_hits"),"no final blow on extraction")
	await snap("last-hits-evac")
	launch()
	g.op.s.won=true
	g.op.s.endless=true
	g.op.s.overtime=727.
	g.language=0
	g.text_scale=1.16
	g.attach(18)
	g.attach(4)
	g.attach(13)
	g.switch_gun(15)
	g.run_time_total=3310.
	g.player.health=4.
	hit(9,"FIRE")
	g.finish(false)
	check(g.state=="victory" and g.account.history[0].last_hits.hits[0].reason=="FIRE","endless win preserved")
	await snap("last-hits-endless")
	g.start(false,"classic")
	g.language=1
	g.attach(18)
	g.attach(4)
	g.attach(13)
	g.switch_gun(15)
	g.player.health=3.
	g.spawn(1,g.flat(g.player)+Vector2(.6,0),15)
	var thief=g.enemies.back()
	thief.cooldown=0.
	g.update_enemies(.02)
	check(g.parts==[18,4] and g.last_hits.fatal.parts==[18,4,13],"pre-theft snapshot")
	g.finish(false)
	await snap("last-hits-thief")
	g.choice("retry")
	check(not g.last_hits.fatal and not g.last_hits.hits,"classic retry")
	await done()
