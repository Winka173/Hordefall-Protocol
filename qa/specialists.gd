extends "operation.gd"

func build(job):
	g.op.build=g.op.Skills.new()
	var b=g.op.build
	b.job=job
	b.s.ultimate=true
	b.s.loot[7]=8
	return b

func run():
	g.setting_fx=false
	g.setting_music=false
	g.sound.settings(false,false)
	g.mobile=true
	g.language=1
	g.chosen_seed=4172
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	var p=g.flat(g.player)
	for j in [4,12]:
		var b=build(j)
		b.s.perk={"duration":2,"cooldown":2}
		b.activate(g)
		check(b.s.cool>=b.s.active+4.,"permanent protection")
	for j in [14,15]:
		var b=build(j)
		b.activate(g)
		var scrap=g.scrap
		var tools=g.tools
		b.s.cool=0.
		b.activate(g)
		check(g.scrap==scrap and tools==g.tools,"reward farm")
	var necro=build(10)
	necro.s.raises=necro.RAISE-1
	g.op.threat.spawn(g,p+Vector2.RIGHT*3.,0,false,6)
	var n=g.op.team.units.size()
	g.damage(g.enemies.back(),5000,Vector2.LEFT,false,false,"MINION")
	check(necro.s.raises==necro.RAISE-1 and g.op.team.units.size()==n,"recursive minion")
	g.op.threat.spawn(g,p+Vector2.RIGHT*3.,0,false,6)
	g.damage(g.enemies.back(),5000,Vector2.LEFT,false,false,"RIFLE")
	check(necro.s.raises==0 and g.op.team.units.size()==n+1,"raised")
	var ally=g.op.team.units.back()
	ally.hp=2
	for j in [8,11,13]:
		var b=build(j)
		g.op.threat.spawn(g,p+Vector2.RIGHT*3.,0,false,22)
		var z=g.enemies.back()
		z.shield=55.
		if j==13:
			for shot in 9:b.hit(g,z,true)
			check(b.s.energy==12,"energy cap")
		b.activate(g)
		b.tick(g,.02)
		check(is_instance_valid(b.field),"missing field")
		if j==8:check(ally.hp==10,"ally healing")
		if j==11:check(z.shield<55. and z.poison>0 and z.frozen>0,"reaction")
		if j==13:check(b.s.energy==0 and b.s.discharge==24,"emp")
		await snap("aura-"+str(j))
		b.tick(g,16.)
		check(b.field==null,"expired")
	print("Immunity gaps, economic limits, summon ownership, medic, alchemist and EMP")
	await done()
