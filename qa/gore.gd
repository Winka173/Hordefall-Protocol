extends "feel.gd"
# Live dismemberment (game/sever.gd): every cut, what it does to the body, how
# often it happens, how the dead move on, blood off, low settings and saves.
const Sever=preload("res://sever.gd")
const Beast=preload("res://beast_rig.gd")
var spot=Vector2.ZERO

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	enter()
	clean()
	spot=open_ground()
	g.player.position=g.surface(spot)
	for part in ["cuts","bodies","looks","rates","dead","alpha","saves","pictures"]:
		ended=""
		await call(part)
		check(ended==part,"part stopped early: "+part)
	await done()

func victim(kind=1,variant=0):
	var z=place(kind,spot+Vector2(0,1.6),variant)
	g.feel.posed(g,z,0.)
	return z

func beast(id):
	g.op.threat.cap=99
	g.op.threat.budget=999
	check(g.op.threat.spawn(g,spot+Vector2(0,2.),1,false,id),"no beast %d"%id)
	var z=g.enemies.back()
	z.feel.erase("enter")
	z.remove_meta("sleep")
	Rags.dress(g,z)
	return z

func torn():return g.arena.wreckage.flying.filter(func(f):return f[0].has_meta("salvage") and f[0].get_meta("salvage")[0]=="body")

func cuts():
	var sever=g.feel.sever
	for kind in range(1,7):
		for part in ["hand0","fore1","arm0","shin1","leg0","jaw","half0","half1"]:
			clean()
			var z=victim(kind)
			var before=torn().size()
			check(sever.fits(z,part,false),"does not fit %s %d"%[part,kind])
			check(sever.take(g,z,part,Vector2.DOWN,"heavy"),"no cut %s %d"%[part,kind])
			check(part in z.lost and torn().size()==before+1,"no piece %s %d"%[part,kind])
			check(z.injured_arm==(part in ["fore1","arm0"]),"arm flag "+part)
			check(z.crippled==(part in ["shin1","leg0"]),"leg flag "+part)
			check((sever.short(z)>0.)==(part in ["fore1","arm0"]),"reach "+part)
			z.animate(.016,1.,0.)
			g.feel.posed(g,z,.016)
			frames(2)
	# A second cut higher up on a limb that is already cut.
	clean()
	var z=victim(2)
	for part in ["hand1","fore1","arm1"]:check(sever.take(g,z,part,Vector2.DOWN),"chain "+part)
	check(not z.arms[1].visible,"arm still there")
	check(sever.take(g,z,"arm0",Vector2.DOWN) and is_equal_approx(sever.short(z),Sever.REACH[2]),"both arms")
	check(not sever.fits(z,"shin0",false),"four parts gone and still walking")
	# Both halves of a cut close and keep what they had.
	var pair=Sever.split(Actor_mesh("1arm1"),"fore")
	check(pair.size()==2 and pair[0].surface_get_array_len(0)%3==0 and pair[1].surface_get_array_len(0)%3==0,"open triangles")
	ended="cuts"

func Actor_mesh(id):return g.arena.wreckage.actor_mesh(id)

func bodies():
	var sever=g.feel.sever
	for id in range(90,100):
		clean()
		var z=beast(id)
		for i in 12:
			var part=sever.choose(g,z,Vector2.DOWN,i%3==0,"heavy")
			if part!="":check(sever.take(g,z,part,Vector2.DOWN,"heavy"),"beast %d %s"%[id,part])
			z.animate(.016,1.5,0.)
			g.feel.posed(g,z,.016)
		check(z.lost.size()<=Sever.MOST,"beast falls apart alive %d"%id)
		if Beast.QUAD.has(z.breed):check(z.crippled,"beast does not limp %d"%id)
		g.damage(z,99999,Vector2.DOWN,true,true,"BLAST")
		frames(30)
	for id in range(80,90):
		clean()
		var z=beast(id)
		for i in 12:
			var part=sever.choose(g,z,Vector2.DOWN,i%3==0,"heavy")
			if part!="":sever.take(g,z,part,Vector2.DOWN,"heavy")
		check(z.calves.all(func(c):return c.visible) or not z.crippled,"a breed lost its warning legs %d"%id)
		g.damage(z,99999,Vector2.DOWN,true,false,"BLAST")
		frames(30)
	ended="bodies"

func looks():
	var sever=g.feel.sever
	for e in ["","fire","ice","shock","acid"]:
		for blood in [0,2]:
			clean()
			g.blood=blood
			sever.spouts.clear()
			var z=victim(1)
			sever.take(g,z,"fore0",Vector2.DOWN,"pierce",e)
			var spec=torn().back()[0].get_meta("salvage")
			var want={"fire":"char","ice":"ice","acid":"acid"}.get(e,"" if blood else "dry")
			check((spec[2] if spec.size()>2 else "")==want,"coat %s %d %s"%[e,blood,spec])
			if blood==0 and e=="":check(sever.spouts.is_empty(),"dry stump sprays")
			var landed=g.arena.wreckage.landed.size()
			frames(420)
			check(torn().is_empty() and g.arena.wreckage.landed.size()>landed,"piece never rests "+e)
			check(g.arena.wreckage.landed.any(func(row):return row[0][0]=="body" and (row[0][2] if row[0].size()>2 else "")==want),"coat lost on landing "+e)
	g.blood=2
	check(sever.spouts.is_empty() and sever.flights.is_empty(),"effects never stop")
	ended="looks"

func rates():
	# Rounds of 17 damage at a body of 60: one in six loses something alive.
	var sever=g.feel.sever
	var share={}
	for grade in [["RIFLE",17,.08,.28],["SHOTGUN",40,.2,.75]]:
		var maimed=0
		for i in 300:
			clean()
			var z=victim(1+i%5)
			z.shield=0.
			z.health=60.
			z.vitality=60.
			while z.health>grade[1]:g.damage(z,grade[1],Vector2.from_angle(i),false,false,grade[0])
			maimed+=int(not z.lost.is_empty())
		share[grade[0]]=maimed/300.
		check(share[grade[0]]>grade[2] and share[grade[0]]<grade[3],"rate %s %.2f"%[grade[0],share[grade[0]]])
	for grade in [["RIFLE",0.,.35],["GRENADE",.7,1.],["SAW LAUNCHER",.7,1.]]:
		var broken=0
		for i in 120:
			clean()
			g.arena.wreckage.flying.clear()
			var z=victim(1+i%5)
			# A blow of 76 or more counts as heavy, whatever the gun.
			z.shield=0.
			z.health=minf(z.health,10.)
			g.damage(z,17 if grade[0]=="RIFLE" else 9000,Vector2.from_angle(i),false,false,grade[0])
			broken+=int(not torn().is_empty())
		share["kill "+grade[0]]=broken/120.
		check(broken/120.>=grade[1] and broken/120.<=grade[2],"kills %s %.2f"%[grade[0],broken/120.])
	print("shares ",share)
	ended="rates"

func dead():
	var sever=g.feel.sever
	clean()
	var z=victim(1)
	g.damage(z,9000,Vector2.DOWN,false,false,"FIELD")
	sever.take(g,z,"head",Vector2.DOWN)
	z.feel.stray={"t":0.,"len":1.2,"turn":.6}
	# The blow still shoves it back at first, so what counts is the way it goes.
	var from=g.flat(z)
	var gone=0.
	for i in 20:
		frames(2)
		gone+=g.flat(z).distance_to(from)
		from=g.flat(z)
	check(z.feel.has("stray") and gone>.3,"headless body stands still")
	frames(400)
	check(not z.feel.has("stray") and z.feel.end.has("still"),"headless body never falls")
	for grade in ["halve","slice"]:
		clean()
		z=victim(2)
		g.damage(z,9000,Vector2.DOWN,false,false,"FIELD")
		if not z.visible or z.crippled:continue
		check(sever.call(grade,g,z,Vector2.DOWN,"blast",""),grade)
		from=g.flat(z)
		frames(70)
		if grade=="halve":check(g.flat(z).distance_to(from)>.2,"upper half does not crawl")
		frames(500)
		check(z.feel.end.has("still"),"never settles "+grade)
	# A crowd shares the budget of flying parts.
	clean()
	for i in 24:
		victim(1+i%5).position=g.surface(spot+Vector2.from_angle(i*2.4)*1.6)
	g.detonate(spot,4.,900,false,"GRENADE")
	check(g.enemies.is_empty() and g.arena.wreckage.flying.size()<=188 and sever.flights.size()<=Sever.FLIGHTS and sever.spouts.size()<=Sever.SPOUTS,"budget")
	check(sever.walkers(g)<=Sever.WALKERS,"too many walk on")
	frames(500)
	ended="dead"

func alpha():
	clean()
	g.spawn(7,spot+Vector2(0,3.),-1,true)
	var z=g.enemies.back()
	z.health=1000
	z.vitality=1000
	for i in 3:
		z.health-=250
		g.feel.sever.wound(g,z,Vector2.DOWN,250,true,true,"GRENADE")
	check(z.lost.is_empty() and not torn().is_empty(),"alpha armour")
	g.feel.sever.kill(g,z,g.flat(z),Vector2.DOWN,900,true,true,"GRENADE")
	check(z.visible and z.head.visible and (z.arms+z.thighs+z.calves).all(func(n):return n.get_parent()!=g.level),"alpha lost a limb")
	z.queue_free()
	g.enemies.erase(z)
	ended="alpha"

func saves():
	clean()
	var z=victim(3)
	for part in ["fore0","shin1","half1"]:g.feel.sever.take(g,z,part,Vector2.DOWN)
	var data={}
	g.expedition.save_into(g,data)
	var foe=bytes_to_var(var_to_bytes(data.expedition.foes.back()))
	check(foe.lost==["fore0","shin1","half1"],"not saved")
	var ids=[z.arms[0].get_meta("salvage")[1],z.head.get_meta("salvage")[1]]
	clean()
	# As expedition.restore() does it: the look is known before the first dress.
	g.spawn(3,spot+Vector2(0,1.6),0,true,foe.get("skin",-1))
	var twin=g.enemies.back()
	twin.set_meta("look",foe.look)
	twin.feel.clear()
	Rags.dress(g,twin)
	for key in foe.stats:twin.set(key,foe.stats[key])
	g.feel.sever.recall(twin,foe)
	g.feel.posed(g,twin,.016)
	check(twin.lost==foe.lost and not twin.calves[1].visible,"not restored")
	check(ids==[twin.arms[0].get_meta("salvage")[1],twin.head.get_meta("salvage")[1]],"other cuts after a load")
	twin.lost.append("jaw")
	check(foe.lost.size()==3,"the save shares its list")
	# A save from before the list existed.
	var old=victim(1)
	old.injured_arm=true
	old.arms[1].visible=false
	old.lost_leg=0
	old.feel.erase("sever")
	g.feel.sever.recall(old,{"arms":[true,false]})
	g.feel.posed(g,old,.016)
	check(old.lost==["arm1","shin0"],"old save "+str(old.lost))
	# Parts on the ground come back by name.
	for id in ["1arm1#fore+","2skull#half0-","1body#waist+","#end:raw","#gut:dry"]:
		Sever.Actor.models.erase(id)
		check(Actor_mesh(id)!=null,"lost mesh "+id)
	ended="saves"

func pictures():
	if DisplayServer.get_name()!="headless":
		var row=[["","arm1"],["fire","fore0"],["ice","leg1"],["acid","arm0"],["shock","half1"]]
		clean()
		for i in row.size():
			var z=place(1+i,spot+Vector2(-3.+1.5*i,1.),0,spot+Vector2(-3.+1.5*i,9.))
			g.feel.posed(g,z,0.)
			g.feel.sever.take(g,z,row[i][1],Vector2(.3,.8).normalized(),"heavy",row[i][0])
		await strip("sever",[.05,.2,.5,1.],func(t):frames(maxi(1,roundi(t*30.))),7.5)
	ended="pictures"
