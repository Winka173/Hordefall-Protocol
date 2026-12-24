extends "families.gd"
# The beasts (90-99): every one spawns, uses its blow, hurts somebody who
# stands still, can be avoided, and keeps its state through a save.
const Beasts=preload("res://beasts.gd")
const START=[3.,4.5,.9,5.,2.2,2.6,4.,3.,5.,4.5]

# Back to the start, unhurt: a dodge or the maw moves the player.
func fresh():
	g.player.position=g.surface(home)
	g.player.health=100.
	g.hurt=0.
	g.op.s.slow=0.

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	B=g.op.threat.Breeds
	home=g.flat(g.player)
	for k in 10:
		var id=90+k
		fresh()
		var z=one(id,Vector2(0,START[k]))
		check(z.breed==10+k and z.find_children("*","MeshInstance3D",true,false).size()>7,"model %d"%id)
		var cast=fight(z,7.)
		check(cast in [Beasts.KIT[k][0],"web"],"%d used %s"%[id,cast])
		check(g.player.health<100.,"%d never landed on a standing player"%id)
		if k in [2,7]:continue # The rats keep at it, the maw is left by dashing.
		fresh()
		z=one(id,Vector2(0,START[k]))
		for i in 90:
			g.op.threat.tick(g,1./30.)
			if B.state(z).cast:break
		var way=Vector2.RIGHT if B.state(z).cast in Beasts.LANES else Vector2.UP
		while B.state(z).cast and not B.state(z).get("again",false):
			g.op.threat.tick(g,1./30.)
			if B.state(z).time<B.state(z).duration-.35:g.player.position=g.surface(g.resolve(g.flat(g.player)+way*5.1/30.,.34))
		check(g.player.health>=100.,"%d cannot be walked out of"%id)
	# Fewer rings, faster walk.
	var z=one(95,Vector2(0,6))
	var slow=B.pace(g,z,95,6.)
	g.damage(z,roundi(z.vitality*.6),Vector2.UP)
	check(B.state(z).rings<5 and B.pace(g,z,95,6.)>slow,"rings")
	# The boar's skull.
	z=one(93,Vector2(0,6))
	z.rotation.y=0.
	var full=z.health
	g.damage(z,40,Vector2.UP)
	var front=full-z.health
	g.damage(z,40,Vector2.DOWN)
	check(full-front-z.health>front*1.6,"skull does not turn bullets")
	# Blood sets the pack off.
	z=one(90,Vector2(0,6))
	Beasts.frenzy(g,home)
	check(B.state(z).frenzy>0.,"frenzy")
	g.op.threat.set_limits(g)
	await disk()
	z=g.enemies.filter(func(e):return e.breed==10)
	check(z.size()==1 and z[0].limbs.size()==4,"hound not saved")
	for place in 10:
		for row in Beasts.NATIVE[place]:check(row[0] in range(90,100),"native %d"%place)
	for table in [Beasts.VIGOR,Beasts.KIT,Beasts.TIPS,Beasts.TIPS_VI,Beasts.VOICE]:check(table.size()==10,"table")
	wipe()
	print("10 beasts")
	await done()
