extends "operation.gd"
# A common stress case for class comparisons. The pilot stays in the open,
# shoots the nearest target and uses skills as soon as a pack closes in.
func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.reduced=true
	g.mobile=true
	g.mouse_mode=false
	g.blood=0
	g.account.classes=range(16)
	var stats=[]
	var moving=OS.get_environment("QA_KITE")=="1"
	var jobs=[7,7,7] if moving else range(16)
	for job in jobs:
		g.chosen_seed=[5247,70721,35849][stats.size()] if moving else 5247
		g.job=job
		g.choice("hq")
		g.choice("deploy")
		g.choice("skip")
		g.tick(.02)
		var o=g.op
		var b=o.build
		check(b.job==job and not b.s.nodes and g.room==0,"reset "+str(job))
		b.s.points=10
		for i in 12:b.learn(g,i)
		check(b.s.ultimate and b.s.nodes.size()==10,"skill cap")
		var ex=g.expedition
		ex.explored=31.
		ex.prepare(g,false)
		var center=g.flat(g.player)
		var casts=0
		var peak=0
		for i in 3900:
			if g.state!="play" or ex.phase==6:break
			var target=g.nearest(g.flat(g.player),16.)
			g.firing=target!=null
			if target:g.aim=g.flat(g.player).direction_to(g.flat(target))
			if moving:
				var player=g.flat(g.player)
				var close=target and player.distance_to(g.flat(target))<4.3
				g.move_id=1
				g.stick=(-g.aim if close else (player.direction_to(center) if player.distance_to(center)>2.5 else Vector2.ZERO))
				if close:g.firing=false
			if b.s.cool<=0. and (not moving or g.firing) and (g.enemies.size()>=3 or ex.phase==5):
				b.activate(g)
				casts+=1
			g.tick(1./30.)
			peak=maxi(peak,g.enemies.size())
			if i%90==0:await process_frame
		stats.append([o.C.CLASSES[job].name,ex.phase,g.kills,casts,peak,roundi(g.player.health),roundi(ex.battle)])
		print("TRIAL ",stats.back())
		check(g.kills>0 and casts>0 and peak<=o.threat.cap,"combat "+str(job))
		g.firing=false
		g.menu()
		await process_frame
	check(stats.size()==jobs.size(),"coverage")
	await done()
