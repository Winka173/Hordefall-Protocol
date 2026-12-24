extends "operation.gd"
func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.mobile=true
	g.language=1
	g.chosen_seed=4422
	g.account.credits=172
	g.account.codex.append("enemy.40")
	g.saved={"preserve":true,"room":1}
	var record=g.account.duplicate(true)
	var awards=g.achievements.duplicate()
	var parts=g.recovered.duplicate()
	var disk="profile-exp19" in OS.get_user_data_dir()
	var baseline=""
	var file="user://"+g.file_for("player")
	if disk:
		g.preview=false
		g.save_game()
		g.preview=true
		baseline=FileAccess.get_sha256(file)
		check(not baseline.is_empty(),"missing profile")
	g.choice("hq")
	g.choice("practice_build")
	check(g.state=="drill" and not g.drill.profile.is_empty(),"practice access")
	if not g.drill.profile:
		await done()
		return
	for a in ["testgun","testfit","testfit","testpart","testfit","teststack","testadd","testspawn","testalpha","testtier","testally","testcall","testair"]:g.choice(a)
	check(g.op.build.s.loot[1]==1 and g.parts.size()==2 and g.ranks[0]==2,"stacks and fusion")
	check(not g.op.team.units.is_empty() and is_instance_valid(g.current_boss) and g.op.s.support_count==1,"spawn tools")
	await snap("drill")
	g.choice("skills")
	for i in 12:g.choice("node_"+str(i))
	g.choice("forge")
	g.choice("gear_0")
	g.choice("return")
	check(g.state=="drill" and g.op.build.s.ultimate,"full build")
	g.choice("testwave")
	check(g.enemies.size()<=g.op.threat.cap,"spawn cap")
	g.choice("return")
	g.tick(.02)
	kill()
	check(g.op.s.sources.size()>0,"stats")
	g.unlock("PRACTICE")
	g.op.finish(g,true)
	g.preview=not disk
	g.checkpoint()
	g.save_game()
	g.preview=true
	if disk:check(baseline==FileAccess.get_sha256(file),"training wrote profile")
	check(not g.op.s.paid and g.expedition_saved.is_empty(),"progress leak")
	g.finish(false)
	check(g.state=="drill" and g.player.health==120,"practice death")
	g.choice("testreset")
	g.choice("testexit")
	check(g.state=="brief" and g.account==record and g.saved=={"preserve":true,"room":1} and g.achievements==awards and g.recovered==parts,"corrupted profile")
	g.choice("deploy")
	g.choice("skip")
	check(g.op.build.s.points==1 and not g.drill.profile and g.parts.is_empty(),"reset")
	var m=g.desk.Mastery
	var s=g.op.s
	s.cleared=1
	g.kills=350
	s.sources={"TURRET":[1000,24,45],"DRONE":[1000,24,0],"MINION":[1000,20,0],"STATUS":[1000,15,0]}
	s.support_count=3
	g.op.build.s.gear[1]=4
	s.mutations=3
	s.breaks=4
	s.rescued=2
	s.elite=14
	s.rolls=32
	s.bosses=3
	s.caches=4
	s.events=7
	var samples=g.account.samples
	for j in 16:
		s.job=j
		s.order=false
		check(m.progress(g)==m.GOAL[j],"order metric "+str(j))
		g.account.mastery[j]=79
		m.evaluate(g)
		check(not s.order,"mastery gate")
		g.account.mastery[j]=80
		m.evaluate(g)
		check(s.order and g.account.service[j].cross,"award "+str(j))
		m.evaluate(g)
	check(g.account.samples==samples+48,"duplicate samples")
	if disk:
		g.preview=false
		g.save_game()
		g.account=g.Operation.account()
		g.read_save()
		g.preview=true
		check(g.account.service.size()==16 and g.account.service[15].cross,"medal on disk")
	print("Training, combat, gear, skills, support, profile isolation, 16 orders, disk=",disk)
	await done()
