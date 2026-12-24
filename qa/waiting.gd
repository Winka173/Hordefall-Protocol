extends "operation.gd"
# Threat levels, assault sizes, interception and circling, without real play.
const Ex=preload("res://expedition.gd")
func deploy(job=1):
	g.menu()
	g.chosen_seed=5247
	g.account.classes=range(16)
	g.job=job
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")

func run():
	g.setting_fx=false
	g.setting_music=false
	g.sound.settings(false,false)
	g.mobile=true
	var sizes=[]
	for level in 4:
		deploy()
		var ex=g.expedition
		var share=[.3,.45,.75,1.][level]
		ex.explored=ex.deadline*share-.1
		ex.explore(g,.05)
		# Levels passed in one step arrive one per frame.
		for i in 4:
			if ex.phase<=2:ex.explore(g,.001)
		if level==3:
			ex.explore(g,.2)
			check(ex.automatic and ex.phase==3,"forced")
		else:
			check(ex.phase<3,"early call")
			ex.prepare(g,false)
		check(ex.heat==level,"heat %d %d"%[level,ex.heat])
		sizes.append([ex.horde.first,ex.horde.total,ex.horde.quota])
		check(g.op.s.boss_adds==2+level,"escorts")
	for i in 3:check(sizes[i][1]<sizes[i+1][1],"waiting is free")
	check(sizes[0]==[13,30,25],"opening zone")
	var h=preload("res://horde.gd").new()
	h.muster(3,3)
	check(h.total==103 and h.quota==95 and h.first==40,"final zone")
	# Round trip, then a record written before threat levels existed.
	var other=preload("res://horde.gd").new()
	other.unpack(h.pack())
	check(other.total==103 and other.quota==95,"saved size")
	var old=h.pack()
	for key in ["first","total","quota"]:old.erase(key)
	other=preload("res://horde.gd").new()
	other.unpack(old)
	check(other.total==52 and other.quota==44,"old save")
	for room in 4:
		g.room=room
		var ex=Ex.new()
		g.expedition=ex
		ex.restoring=true
		ex.enter(g)
		ex.explored=ex.opens-.1
		check(not ex.available(),"relay too early")
		ex.explored=ex.opens
		check(ex.available() and ex.opens<ex.deadline*Ex.HEAT[0],"no safe window")
	deploy()
	var t=g.op.threat
	# Standing in one place, circling, and leaving.
	var p=g.flat(g.player)
	for i in 900:
		var a=i/30.*1.1
		g.walking=Vector2.from_angle(a+PI*.5)
		g.player.position=g.surface(p+Vector2.from_angle(a)*3.9)
		t.read_movement(g,1./30.)
	check(t.loiter>14. and absf(t.turn-1.1)<.2,"circle %f %f"%[t.loiter,t.turn])
	g.walking=Vector2.RIGHT
	for i in 150:
		g.player.position+=Vector3(.17,0,0)
		t.read_movement(g,1./30.)
	check(t.loiter<1. and absf(t.turn)<.1,"leaving")
	# Fortress is strong but not immune. Phantom still evades.
	for job in [4,12]:
		var b=g.op.Skills.new()
		b.job=job
		g.op.build=b
		b.s.active=5.
		b.s.heal=1.
		check(b.defense(g,20,"INFECTED")==(0 if job==12 else 10),"protection "+str(b.defense(g,20,"INFECTED")))
	var b=g.op.Skills.new()
	b.job=4
	g.op.build=b
	g.armor=0
	for i in 4:
		b.s.cool=0.
		b.activate(g)
	check(g.armor==1,"stacked plates "+str(g.armor))
	print("Assault sizes ",sizes)
	await done()
