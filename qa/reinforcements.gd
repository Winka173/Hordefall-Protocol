extends "operation.gd"

func wallet():
	return [g.score,g.scrap,g.op.build.s.points,g.op.build.s.nodes.size(),g.op.build.s.loot.duplicate(),g.drops.size(),g.op.s.elite]

func defeat(z):
	g.damage(z,30000,Vector2.UP,true,true,"RIFLE")
	g.damage(z,30000,Vector2.UP,true,true,"RIFLE")

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.blood=0
	g.chosen_seed=4693
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	var t=g.op.threat
	var initial=wallet()
	var start=g.kills
	g.op.s.boss_adds=1
	check(t.alpha.summon(g,10) and not t.alpha.summon(g,10),"boss budget")
	check(g.enemies.back().get_meta("reinforcement","")=="boss","boss source")
	for origin in ["elite","event","split","nest"]:
		check(t.send(g,0,9,origin),"spawn "+origin)
	defeat(g.enemies.back())
	check(wallet()==initial and g.op.s.unpaid==1,"nest payout")
	resume()
	await process_frame
	t=g.op.threat
	var restored=g.enemies.filter(func(z):return not t.eligible(z))
	check(restored.size()==4 and g.op.s.unpaid==1,"restore")
	for z in restored:
		check(not z.has_meta("elite"),"recursive elite")
		defeat(z)
	check(g.kills==start+5 and g.op.s.unpaid==5,"defeat counted twice")
	check(wallet()==initial,"reward on reload")
	check(t.send(g,0,0,"hunt"),"hunt target")
	defeat(g.enemies.back())
	check(g.scrap==initial[1]+int(not g.bag.on) and g.op.build.s.points==initial[2],"hunt payout")
	check(g.bag.s.kills==1,"first credited kill")
	check(t.send(g,0,0),"split parent")
	var parent=g.enemies.back()
	parent.set_meta("elite",24)
	parent.set_meta("strains",[24])
	defeat(parent)
	var kids=g.enemies.filter(func(z):return z.get_meta("reinforcement","")=="split")
	check(kids.size()==2,"split children")
	var after=wallet()
	for child in kids:defeat(child)
	check(wallet()==after and g.op.s.unpaid==7,"split payout")
	g.op.team.add(g,2,0,Vector2(1,0),.01,"military")
	g.op.team.add(g,2,1,Vector2(-1,0),9.,"military")
	g.op.team.units.back().hp=0
	g.op.team.tick(g,.03)
	check(g.op.review.data.casualties==1,"expired reinforcement counted as a loss")
	resume()
	await process_frame
	g.player.health=0
	g.tick(.02)
	var log=g.account.history.front().review
	check(log.casualties==1 and log.unpaid==7,"missing archive counters")
	g.menu()
	g.language=1
	g.choice("archive")
	g.choice("records18")
	g.choice("details")
	await snap("reward-history")
	print("Boss budget, reinforcement restore, split, repeated hits and hunt rewards")
	await done()
