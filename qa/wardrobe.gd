extends "operation.gd"
# What the player picks up shows on the body at once, lasts through a save,
# and changes nothing but the picture.
const W=preload("res://wardrobe.gd")
const Pose=preload("res://arm_pose.gd")

func body():
	return W.BONES.map(func(n):return W.bone(g.player,n).mesh.get_instance_id())

func worn(label,fn):
	var was=body()
	var hp=g.player.health
	fn.call()
	for i in 8:W.tick(g,.02)
	check(body()!=was,label)
	check(g.player.health==hp,label+" health")

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.chosen_seed=771
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	for i in 8:W.tick(g,.02)
	var s=g.op.build.s
	for i in s.loot.size():worn("loot %d"%i,func():s.loot[i]=1)
	for i in 8:worn("pact %d"%i,func():
		while s.pacts.size()<8:s.pacts.append(0)
		s.pacts[i]=1)
	for i in 5:
		for t in range(2,5):
			if i:worn("gear %d-%d"%[i,t],func():s.gear[i]=t)
			else:s.gear[0]=t
	for i in 20:worn("part %d"%i,func():
		g.parts=[i]
		g.ranks=[1])
	g.parts=[]
	g.ranks=[]
	for i in 10:worn("tool %d"%i,func():
		g.tool=i
		g.tools=2)
	worn("armor",func():g.armor+=1)
	# Dirt survives a reload of the sector and is washed off in the next one.
	g.player.wear.blood=.4
	g.player.wear.wait=0.
	W.tick(g,.02)
	W.restore(g)
	check(g.player.wear.blood>.35,"dirt kept")
	g.op.s.wear.place=[-1,-1]
	W.restore(g)
	check(g.player.wear.blood==0.,"washed")
	g.op.team.units.clear()
	var seen={}
	for i in 18:
		if g.op.team.soldier(g,i,Vector2(2,2),9.):seen[g.op.team.units[-1].node.torso.mesh.get_instance_id()]=true
		g.op.team.units.clear()
	check(seen.size()==18,"allies differ %d"%seen.size())
	# Trying a piece on spends and changes nothing.
	s.gear=[1,2,1,1,3]
	g.scrap=500
	g.refresh_outfit()
	g.choice("forge")
	g.choice("fitting")
	check(g.state=="fitting","fitting room opens")
	for i in 8:g.choice("fit_%d"%i)
	var look=g.desk.fitting.trial(g)
	check(look.gear==[2,3,2,2,4] and look.loot.any(func(r):return r[0]==0) and look.parts and look.rank==0,"trial look")
	check(s.gear==[1,2,1,1,3] and g.scrap==500 and not g.parts,"trial is free")
	for i in 3:
		await process_frame
	await snap("fitting")
	g.language=1
	await snap("fitting-vi")
	g.language=0
	g.choice("return")
	check(g.state=="forge","back to the workshop")
	await snap("fitting-door")
	g.choice("return")
	# Whole-body moves never carry the player along.
	var P=g.player.Poses
	var at=g.player.position
	for id in P.LENGTH:
		P.play(g.player,id)
		for i in 110:g.player.animate(.0125,0.,0.)
		check(g.player.act=="" and g.player.pivot.position.length()<.12 and not Pose.held(g.player,1),"settles after "+id+str(g.player.pivot.position))
	g.player.start_roll(Vector2(0,1),true)
	for i in 60:g.player.animate(.0125,0.,0.)
	check(g.player.roll_elapsed<0. and g.player.pivot.position.length()<.12,"leap lands")
	check(g.player.position==at,"moves stay in place")
	g.op.team.units.clear()
	if g.op.team.soldier(g,0,Vector2(2,2),-1.):
		var man=g.op.team.units[-1].node
		g.op.team.units[-1].hp=0
		g.op.team.tick(g,.02)
		for i in 120:P.tick(.02)
		check(is_instance_valid(man) and man.dying.t>2. and man.weapon.get_parent()==man,"an ally stays where he fell")
	for kind in 6:
		g.player.dying={}
		P.fall(g.player,kind)
		for i in 120:g.player.animate(.02,0.,0.)
		check(g.player.pivot.global_transform.origin.is_finite() and g.player.weapon.position.y<=.081,"fall %d"%kind)
	# The real death: the fall is seen first, then the report.
	g.player.dying={}
	g.preview=false
	g.player.health=0.
	g.tick(.02)
	check(g.state=="death" and g.mourning() and not g.player.dying.is_empty(),"the fall is shown")
	while g.death_clock<.95:await process_frame
	check(g.hud.actions.is_empty() or not g.mourning(),"no report over the fall")
	await snap("death")
	var end=Time.get_ticks_msec()+9000
	while g.mourning() and Time.get_ticks_msec()<end:await process_frame
	await process_frame
	await process_frame
	check(not g.mourning() and not g.hud.actions.is_empty(),"the report follows")
	g.preview=true
	await done()
