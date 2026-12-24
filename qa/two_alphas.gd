extends "operation.gd"
# A hunted alpha that joins the main one must not hold the exit shut,
# whichever of the two falls first, and also after a reload.
func duel(first_main,reload):
	g.chosen_seed=5247
	g.job=2
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var ex=g.expedition
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	ex.phase=ex.Phase.BOSS_ENCOUNTER
	g.op.threat.boss(g,Vector2(8,4),3)
	g.op.threat.boss(g,Vector2(-8,4),9,40)
	if reload:
		resume()
		if g.state=="pause":g.choice("resume")
		ex=g.expedition
	var label="main first %s reload %s"%[first_main,reload]
	var bosses=g.enemies.filter(func(z):return z.kind==7)
	check(bosses.size()==2,label+": %d alphas"%bosses.size())
	bosses.sort_custom(func(a,b):return a.has_meta("incursion")!=first_main and b.has_meta("incursion")==first_main)
	for i in bosses.size():
		var z=bosses[i]
		var main=not z.has_meta("incursion")
		z.shield=0.
		z.set_meta("alpha_state",z.get_meta("alpha_state"))
		for j in 40:
			if z.health<=0:break
			g.damage(z,4000,Vector2.RIGHT,true)
		check(z.health<=0,label+": alpha survived")
		if main:check(ex.phase==ex.Phase.EXTRACTION_READY,label+": exit still shut")
		elif i==0:
			check(ex.phase==ex.Phase.BOSS_ENCOUNTER,label+": hunted alpha opened the exit")
			check(g.current_boss!=z and g.current_boss.health>0,label+": wrong health bar")
	check(ex.rewarded,label+": no reward")
	g.menu()

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	for reload in [false,true]:
		for first in [true,false]:duel(first,reload)
	# An older save can already sit in the alpha phase with no alpha left.
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var ex=g.expedition
	ex.phase=ex.Phase.BOSS_ENCOUNTER
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	for i in 150:
		g.player.health=120.
		g.tick(1./30.)
	check(ex.phase==ex.Phase.EXTRACTION_READY,"stranded save still shut: %s phase %d after %.1f"%[g.state,ex.phase,ex.stranded])
	await done()
