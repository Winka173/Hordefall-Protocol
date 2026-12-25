extends "operation.gd"
const Hoist=preload("res://hoist.gd")
const Under=preload("res://underground.gd")

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=4279
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	# QA_BELOW=1 runs the freight lift and the region under rock only.
	var brief=OS.has_environment("QA_BELOW")
	for i in [10] if brief else range(g.op.departure.Names.size()):
		# Leave from the region the last trip led to, as its first region: the ten
		# vehicles are the point here, and a new run each time doubles the loads.
		g.room=0
		var o=g.op
		var d=o.departure
		o.s.map=d.Regions.find(i)
		o.leave(g)
		var next=o.s.route[0]
		var k=g.kills
		var hp=g.player.health
		g.bag.s.merge({"due":0,"tray":[]},true)
		g.choice("travel_0")
		check(g.state=="departure" and d.kind==i,"start "+str(i))
		for frame in 54:
			d.step(g,.05)
			if frame==10 and i in [0,6,9,10]:await snap("arrive"+str(i))
		if d.parts:check(d.parts.lower.basis.get_euler().z>.9 and d.parts.gear.spots.size()>=8,"open door "+str(i))
		await snap("depart"+str(i))
		for frame in 43:d.step(g,.05)
		if i in [0,4,6,9,10]:await snap("leaving"+str(i))
		if i%2:g.choice("skip")
		else:
			while g.state=="departure" and d.t<6.:d.step(g,.05)
		check(g.state=="play" and g.room==1 and o.s.map==next and g.player.health==hp and g.kills==k,"travel "+str(i))
		check(not is_instance_valid(d.scene) and g.player.visible and g.camera.position.x<25.,"cleanup "+str(i))
		await process_frame
	g.room=3
	g.op.s.won=true
	g.op.leave(g)
	g.choice("evacuate")
	for i in 161:g.op.departure.step(g,1./30.)
	check(g.state=="victory" and g.account.history.size()==1 and g.account.history[0].extract,"final evac")
	if not brief:await machines()
	await below()
	print("11 arrivals, boarding, skip, route transfer and final evacuation")
	await done()

# Region 25 lies under rock: every call that flies elsewhere comes up a hoist,
# also out of a save, and the way home is the lift.
func below():
	g.menu()
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.op.s.map=25
	g.story.zone=g.op.FORMS[25]   # as operation.gd sets it, zone 0 has the crashed helicopter
	g.room=1
	g.begin(120)
	var o=g.op
	check(Under.at(g.arena) and is_equal_approx(o.weather.dark,.8) and not g.arena.sun.shadow_enabled and o.weather.s.kind==0,"light below")
	check(g.air.flocks.is_empty() and not 4 in g.expedition.evac.contracts,"birds or a landing below")
	for i in 40:
		g.run_seed=900+i
		check(not o.director.pick(g) in Under.AIR,"event below "+str(i))
	var me=g.flat(g.player)
	for i in 3:o.threat.spawn(g,me+Vector2(5.+i,3.),0,false,9,-1,"event")
	o.gunship.launch(g)
	check(o.gunship.chopper is Hoist and g.resolve(o.gunship.s.at,1.).distance_to(o.gunship.s.at)<.1,"gun lift")
	for i in 60:o.gunship.tick(g,.05)
	check(o.gunship.chopper.up>.99,"gun lift up")
	await snap("hoist-guns")
	var data={}
	o.save_into(g,data)
	o.gunship.chopper.free()
	o.gunship.launch(g,data.protocol.gunship)
	check(o.gunship.chopper is Hoist and o.gunship.chopper.up>.99,"gun lift from a save")
	while is_instance_valid(o.gunship.chopper) and o.gunship.s.t<20.:o.gunship.tick(g,.05)
	check(not is_instance_valid(o.gunship.chopper) or o.gunship.chopper.is_queued_for_deletion(),"gun lift gone")
	g.convoy.launch(g,me+Vector2(6,0),Vector2.DOWN,0.)
	check(g.convoy.run.node is Hoist,"rocket lift")
	for i in 40:g.convoy.update_strike(g,.05)
	await snap("hoist-rockets")
	for i in 30:
		if g.convoy.run!=null:g.convoy.update_strike(g,.05)
	check(g.convoy.run==null,"rocket lift gone")
	for id in [6,8,9,10,11,12,14]:
		check(o.military.deploy(g,id) and o.military.body is Hoist,"hoist "+str(id))
		for i in 50:o.military.tick(g,.05)
		if id in [6,8,12]:await snap("hoist-"+str(id))
		for i in 640:
			if o.military.s:o.military.tick(g,.05)
		check(o.military.s.is_empty(),"hoist gone "+str(id))
		await process_frame
	var planes=g.level.find_children("*","Node3D",true,false).filter(func(n):return n.get_script()==g.Flight)
	check(planes.is_empty(),"something flies below "+str(planes.map(func(n):return [n.position,n.get_parent().name,n.visible])))
	o.s.won=true
	g.room=3
	o.departure.start(g,-1)
	check(g.state=="departure" and o.departure.kind==10,"lift home")
	g.choice("skip")
	check(not is_instance_valid(o.departure.scene),"lift home cleared")

# Wheels turn by the distance covered, both settings share meshes, and the
# helicopter comes apart into the pieces that stay on the ground.
func machines():
	var Garage=preload("res://garage.gd")
	var Heli=preload("res://heli_model.gd")
	for kind in ["army","apc","medic","jeep","tank","howitzer","crawler"]:
		var node=Garage.arrival(g.level,kind)
		var gears=node.get_children().filter(func(n):return n is MultiMeshInstance3D)
		await process_frame
		var before=gears[0].roll
		node.position.z+=.4
		await process_frame
		check(gears.size()>0 and is_equal_approx(gears[0].roll-before,.4),"wheels "+kind)
		var held=gears[0].roll
		node.position.z+=60.
		await process_frame
		check(gears[0].roll==held,"jump "+kind)
		node.queue_free()
	var size=[]
	for low in [false,true]:
		g.reduced=low
		var craft=g.Flight.new()
		g.level.add_child(craft)
		craft.construct(g)
		check(craft.hull.mesh==Heli.mesh("hull",Heli.SAR,low),"shared mesh")
		size.append(craft.hull.mesh.surface_get_array_len(0)+craft.rotor.mesh.surface_get_array_len(0))
		craft.park()
		var pieces=craft.loose_parts+craft.scraps
		check(not craft.hull.visible and not craft.rotor.visible and craft.burnt.visible and pieces.size()==9,"pieces")
		for p in pieces:check(p[0].visible and p[0].position.distance_to(p[2])<.01 and p[0].position.y<.7,"piece at rest")
		craft.queue_free()
	g.reduced=false
	check(size[1]<size[0]*.75,"cheap helicopter")
