extends "operation.gd"
# Four later supports and the street reactions: calls, effects, chains, save.
const Aux=preload("res://auxiliary.gd")
const El=preload("res://elements.gd")
const Road=preload("res://district.gd")
var o
var e

func fresh(room=0,lang=0):
	g.menu()
	g.language=lang
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	for i in room:
		kill()
		g.op.s.stage="paths"
		g.op.s.route=[[3,8,21][i]]
		g.op.travel(g,0)
	bind()
	quiet()

func bind():
	o=g.op
	e=o.elements

func quiet():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.current_boss=null
	g.player.health=120.
	g.armor=0
	g.blood=0
	g.banner=0.
	o.director.withdraw(g)
	o.team.units.map(func(u):u.life=.01)
	calm()

func calm():
	g.expedition.horde.cooldown=999.
	o.director.gap=999.
	o.s.next_patrol=9999.

func foe(p,kind=0,hp=400):
	o.threat.spawn(g,p,0,false,kind)
	var z=g.enemies.back()
	z.position=g.surface(g.resolve(p,.4))
	z.health=hp
	z.vitality=hp
	return z

func ring(p,n,r,hp=400):
	var list=[]
	for i in n:list.append(foe(p+Vector2.from_angle(i*TAU/n)*r,0,hp))
	return list

func look(p,label):
	if DisplayServer.get_name()=="headless":return
	var keep=g.player.position
	if p!=null:
		g.player.position=g.surface(p)
		for i in 40:g.track(.1)
	await snap(label)
	g.player.position=keep

func go(seconds,step=.05):
	for i in roundi(seconds/step):
		calm()
		g.player.health=maxf(g.player.health,70.)
		g.tick(step)

# Only the wanted props, on a bare stretch of road.
func stage(list):
	for f in e.fields.duplicate():e.drop(f)
	for r in e.props:
		if r.wall:g.arena.walls.erase(r.wall)
	for n in e.models:n.queue_free()
	e.props=[]
	e.models=[]
	g.fx_field.fires.clear()
	g.fx_field.smoke.clear()
	g.fx_field.burning_debris.clear()
	quiet()
	for row in list:
		var r={"k":row[0],"p":row[1],"yaw":-Road.FORWARD.angle(),"hp":El.HP[row[0]],"lay":null}
		e.props.append(r)
		e.raise(r)
	e.rebuild()

func smash(i):
	var r=e.props[i]
	var dir=Vector2(0,-1).rotated(-r.yaw)
	var from=r.p-dir*(r.wall[2].y+.001)
	var n=0
	while r.hp>0. and n<20:
		n+=1
		check(o.front.shot(g,from,dir,18.)=="plate","shot missed prop %d"%r.k)
	return n

func reactions():
	fresh()
	check(e.active and e.props.size()>=2,"props %d"%e.props.size())
	print("street props ",e.props.map(func(r):return [r.k,r.p.round()]))
	var plan=e.pack().props.map(func(r):return [r.k,r.p])
	await look(e.props[0].p+Road.street(1.8,2.4 if e.props[0].p.dot(Road.street(0,1))<0. else -2.4),"react-props")
	fresh()
	check(e.pack().props.map(func(r):return [r.k,r.p])==plan,"seed")
	var c=Road.street(-6.,-4.6)
	var me=Road.street(-6.,.6)
	# Gas: leak, cloud, a hot shot, blast. The blast takes the switchboard along.
	stage([[El.GAS,c],[El.BOARD,c+Road.street(3.9,0.)]])
	g.player.position=g.surface(me)
	var near=ring(c+Road.street(0,1.6),4,1.1)
	await look(me,"react-gas-1before")
	smash(0)
	check(e.fields[0].k=="gas","no leak")
	go(1.2)
	near.map(func(z):if is_instance_valid(z):z.position=g.surface(g.resolve(c+Vector2.from_angle(z.get_instance_id())*1.7,.4)))
	go(.9)
	await look(null,"react-gas-2leak")
	g.fx_field.fired(g,me,me.direction_to(c),9.,"rifle")
	check(not e.fields.any(func(f):return f.k=="gas" and f.lit),"cold shot lit the gas")
	e.fired(me,me.direction_to(c),9.,true)
	go(.3)
	await look(null,"react-gas-3blast")
	check(e.props[1].hp<=0.,"gas did not break the switchboard")
	check(o.s.sources.has("GAS FLASH"),"gas source "+str(o.s.sources.keys()))
	go(2.5)
	await look(null,"react-gas-4after")
	# Live water: the board feeds two pools that touch.
	stage([[El.BOARD,c]])
	e.soak(c+Road.street(0,2.6),El.WATER_R,40.)
	e.soak(c+Road.street(4.6,3.2),El.WATER_R,40.)
	near=ring(c+Road.street(4.6,3.2),5,1.5)
	g.player.position=g.surface(me+Road.street(-1.,4.5))
	await look(null,"react-water-1before")
	smash(0)
	go(.6)
	await look(null,"react-water-2live")
	check(near.any(func(z):return not is_instance_valid(z) or z.health<400),"water carried no current")
	var hp=g.player.health
	g.player.position=g.surface(c+Road.street(0,2.6))
	g.hurt=0.
	g.dash_time=0.
	e.conduct(c)
	check(g.player.health<hp,"live water spares the player")
	# Hydrant against a fire.
	stage([[El.HYDRANT,c+Road.street(0,1.4)]])
	g.player.position=g.surface(me+Road.street(0,2.))
	for i in 3:g.fx_field.fire(g,c+Road.street(i*1.5-1.5,3.),20.)
	near=ring(c+Road.street(0,1.8),5,1.6)
	go(.4)
	await look(null,"react-hydrant-1before")
	smash(0)
	go(.7)
	await look(null,"react-hydrant-2jet")
	check(g.fx_field.fires.is_empty(),"hydrant left the fire")
	check(e.wet(c+Road.street(0,1.4)),"no puddle")
	# Boiler: steam scalds and hides.
	stage([[El.BOILER,c]])
	near=ring(c+Road.street(0,2.6),4,1.1)
	await look(null,"react-steam-1before")
	smash(0)
	go(.9)
	await look(null,"react-steam-2jet")
	check(e.hides(c+Road.street(0,2.4),me+Road.street(0,2.)),"steam does not hide")
	check(o.s.sources.has("STEAM"),"steam source")
	# Coolant over a pool.
	stage([[El.COOLANT,c+Road.street(0,1.)]])
	e.soak(c+Road.street(2.4,3.),El.WATER_R,40.)
	near=ring(c+Road.street(0,2.6),5,1.5)
	await look(null,"react-coolant-1before")
	smash(0)
	go(1.)
	await look(null,"react-coolant-2freeze")
	check(g.enemies.any(func(z):return z.frozen>0.),"nobody froze")
	check(g.fx_field.reactions.patches.any(func(r):return r.kind==g.fx_field.reactions.ICE),"no ice")
	# Water tower.
	stage([[El.TOWER,c]])
	near=ring(c+Road.street(0,4.8),4,1.)
	g.player.position=g.surface(me+Road.street(6.,3.4))
	await look(me+Road.street(2.,1.),"react-tower-1before")
	e.hit(e.props[0],200.,Road.street(0,1.),false)
	go(.75,.03)
	await look(me+Road.street(2.,1.),"react-tower-2falling")
	for z in g.enemies:z.position=g.surface(c+Road.street(.2*z.stride,3.+randf()*2.))
	go(.65,.03)
	await look(me+Road.street(2.,1.),"react-tower-3crash")
	check(o.s.sources.has("WATER TOWER"),"tower missed")
	check(e.props[0].lay!=null and g.fx_field.wet.size()>=2,"tower left no water")
	var saved=e.pack()
	go(1.6)
	await look(me+Road.street(2.,1.),"react-tower-4after")
	# Transformer.
	stage([[El.COIL,c+Road.street(0,1.)]])
	near=ring(c+Road.street(0,2.),4,1.4)
	g.player.position=g.surface(me+Road.street(0,2.4))
	await look(null,"react-coil-1before")
	smash(0)
	go(.7)
	await look(null,"react-coil-2charge")
	go(.65)
	await look(null,"react-coil-3burst")
	check(o.s.sources.has("TRANSFORMER"),"transformer")
	go(1.8)
	await look(null,"react-coil-4after")
	# A felled lamp post.
	stage([])
	g.fx_field.warnings.append([.05,"pole",c+Road.street(0,2.),Node3D.new()])
	g.level.add_child(g.fx_field.warnings.back()[3])
	go(.4)
	check(e.fields.any(func(f):return f.k=="spark"),"no cable")
	await look(null,"react-cable")
	for i in 8:check("reaction.%d"%i in g.account.codex,"codex reaction %d"%i)
	# Chain guard: every prop kind at arm's length must settle.
	var pile=[]
	for k in 7:pile.append([k,c+Road.street(-7.+k*2.3,0.)])
	stage(pile)
	e.pressure(c,9.,400.)
	go(6.)
	check(e.fields.size()<=El.LIMIT and e.props.all(func(r):return r.hp<=0.),"pile %s"%[e.props.map(func(r):return r.hp)])
	# Save with fields running.
	stage([[El.GAS,c],[El.TOWER,c+Road.street(6.,0.)],[El.COIL,c+Road.street(-6.,0.)]])
	smash(0)
	e.hit(e.props[1],200.,Road.street(0,1.),false)
	e.hit(e.props[2],200.,Road.street(0,1.),false)
	go(.3)
	var before=e.pack()
	resume()
	await process_frame
	bind()
	check(e.pack().fields.map(func(f):return [f.k,snappedf(f.left,.01)])==before.fields.map(func(f):return [f.k,snappedf(f.left,.01)]),"fields lost")
	check(e.props.size()==3 and e.props[1].hp<=0.,"props lost")
	go(2.5)
	check(e.props[1].lay!=null,"tower stopped after reload")
	resume()
	await process_frame
	bind()
	check(e.props[1].lay!=null,"fallen tower lost")
	# A save from before this feature gets no new props.
	g.checkpoint()
	var data={}
	o.save_into(g,data)
	data.protocol.field_sites.erase("elements")
	data.protocol.erase("aux")
	e.setup(g,data.protocol.field_sites.get("elements",{}),data.protocol.field_sites.is_empty())
	check(e.props.is_empty(),"old save changed")

func call_in(id):
	o.s.support=Aux.FIRST+id
	o.s.calls=2
	o.s.cool=0.
	o.request_support(g)
	check(o.auxiliary.busy() and o.auxiliary.s.id==id and o.s.calls==1,"support %d refused"%id)
	return o.auxiliary.busy()

func reload_mid(id):
	var a=o.auxiliary
	var was=[a.s.id,snappedf(a.s.t,.01),a.at(),a.forts.size()]
	resume()
	await process_frame
	bind()
	a=o.auxiliary
	check(a.busy() and [a.s.id,snappedf(a.s.t,.01),a.at(),a.forts.size()]==was,"support %d not restored %s"%[id,was])

func away():
	while o.auxiliary.busy():go(.5)

func supports(lang):
	fresh(0)
	check(o.auxiliary.cycle(g)<12,"first region")
	for i in 12:
		o.s.support=o.auxiliary.cycle(g)
		check(o.s.support<12,"opened too early")
	o.auxiliary.grant(g,6)
	check(o.s.support==14 and o.auxiliary.open(g,14) and not o.auxiliary.open(g,12),"grant")
	fresh(1,lang)
	o.s.support=11
	check(o.auxiliary.cycle(g)==12,"second region")
	stage([])
	# Machines come by road, so the hero stands beside one.
	var spot=g.resolve(g.arena.area.near_road(g.arena.area.posts[0],2.5).p if g.arena.area else Road.street(-4.,1.8),.5)
	g.player.position=g.surface(spot)
	# Dozer
	var axis=Road.FORWARD.normalized()
	if call_in(Aux.DOZER):
		var a=o.auxiliary
		check(a.s.life>=30. and a.s.life<=60.,"dozer time %.1f"%a.s.life)
		for i in 7:foe(a.s.path[1][0]+a.s.dir*(3.+i*1.2)+a.s.dir.orthogonal()*(.7*(i%3)-.7),0,200).frozen=9.
		go(a.s.path[0][2]+.5)
		await look(null,"support-dozer-1plough")
		go(a.s.path[1][2]*.5)
		await look(null,"support-dozer-2plough")
		check(o.s.sources.has("DOZER"),"dozer hit nobody")
		await reload_mid(Aux.DOZER)
		a=o.auxiliary
		go(a.s.path[0][2]+a.s.path[1][2]+a.s.path[2][2]+1.4-a.s.t)
		check(a.forts.size()==1 and a.forts[0].wall!=null,"no berm")
		if a.forts:
			var f=a.forts[0]
			var dir=Vector2.from_angle(-f.yaw+PI*.5)
			check(g.shot_limit(f.p-dir*3.,dir,6.)>=5.99,"berm stops bullets")
			check(g.resolve(f.p,.4).distance_to(f.p)>.3,"berm lets bodies through")
			await look(f.p-a.s.dir*3.2,"support-dozer-3berm")
		away()
		check(a.forts.size()==2,"two berms, got %d"%a.forts.size())
		if a.forts:
			var f=a.forts[0]
			var hp=f.hp
			for i in 4:foe(f.p+Vector2.from_angle(i*PI*.5)*1.2,0,4000)
			go(1.)
			check(f.hp<hp,"nobody digs")
			await look(f.p,"support-dozer-4left")
			f.left=.3
			var walls=g.arena.walls.size()
			go(.5)
			check(a.forts.size()==1 and g.arena.walls.size()<walls,"berm never leaves")
	# Smoke and flares
	stage([])
	g.player.position=g.surface(spot)
	var pack=ring(spot+axis*8.,8,2.2,900)
	if call_in(Aux.DROP):
		go(1.2)
		await look(null,"support-drop-1inbound")
		go(1.9)
		await look(null,"support-drop-2smoke")
		await reload_mid(Aux.DROP)
		go(4.)
		var a=o.auxiliary
		check(e.fields.filter(func(f):return f.k=="smoke").size()==4,"smoke")
		check(not o.auxiliary.memory.is_empty() and o.auxiliary.memory.values().any(func(n):return n[1]!=null),"nobody fooled")
		await look(null,"support-drop-3lured")
		away()
	# Engineers
	stage([])
	o.auxiliary.forts.map(func(f):f.left=.01)
	go(.2)
	g.player.position=g.surface(spot)
	pack=ring(spot+axis*13.,4,1.2,900)
	if call_in(Aux.CREW):
		var a=o.auxiliary
		check(a.s.build.size()>=2,"works %d"%a.s.build.size())
		go(a.s.go+3.)
		await look(null,"support-crew-1work")
		await reload_mid(Aux.CREW)
		a=o.auxiliary
		go(6.)
		await look(null,"support-crew-2work")
		go(4.)
		check(a.forts.size()==a.s.build.size(),"built %d"%a.forts.size())
		check(o.team.units.any(func(u):return u.owner=="military"),"no turret")
		await look(null,"support-crew-3done")
		g.choice("map")
		if g.state!="play":
			await snap("support-map")
			g.choice("back")
			if g.state!="play":g.state="play"
		away()
	# Siren truck
	stage([])
	o.auxiliary.forts.map(func(f):f.left=.01)
	go(.2)
	g.player.position=g.surface(spot)
	if call_in(Aux.SIREN):
		var a=o.auxiliary
		var at=a.s.to
		go(a.s.go+1.1)
		pack=ring(at.lerp(spot,.5),8,2.6,900)
		go(.4)
		await look(at.lerp(spot,.35),"support-siren-1call")
		go(3.6)
		await look(at.lerp(spot,.35),"support-siren-2crowd")
		check(g.enemies.filter(func(z):return g.flat(z).distance_to(at)<4.6).size()>=4,"siren lured %d"%g.enemies.filter(func(z):return g.flat(z).distance_to(at)<4.6).size())
		await reload_mid(Aux.SIREN)
		a=o.auxiliary
		go(6.)
		check(o.s.sources.has("SIREN TRUCK"),"no sonic burst")
		await look(at.lerp(spot,.35),"support-siren-3burst")
		a.s.hp=.1
		go(1.2)
		check(not a.busy(),"destroyed truck stays")
		await look(at.lerp(spot,.35),"support-siren-4lost")
	for i in range(12,16):check("support.%d"%i in g.account.codex,"codex support %d"%i)
	# No road: the call comes back.
	stage([])
	var shut=[]
	if g.arena.area:
		for v in g.arena.area.lanes(g.flat(g.player)):
			for x in range(1,int(v.hi),2):shut.append([v.at(x),v.yaw(x),Vector2(.5,3.2)])
	for x in range(-60,61,2):shut.append([Road.street(x,0.),-Road.FORWARD.angle(),Vector2(.5,3.2)])
	g.arena.walls.append_array(shut)
	o.s.support=Aux.FIRST+Aux.SIREN
	o.s.calls=1
	o.s.cool=0.
	o.request_support(g)
	check(o.s.calls==1 and not o.auxiliary.busy(),"call was lost")
	for w in shut:g.arena.walls.erase(w)

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	await reactions()
	await supports(1)
	await done()
