extends "operation.gd"

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=4279
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	for i in 10:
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
			if frame==10 and i in [0,6,9]:await snap("arrive"+str(i))
		if d.parts:check(d.parts.lower.basis.get_euler().z>.9 and d.parts.gear.spots.size()>=8,"open door "+str(i))
		await snap("depart"+str(i))
		for frame in 43:d.step(g,.05)
		if i in [0,4,6,9]:await snap("leaving"+str(i))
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
	await machines()
	print("10 arrivals, boarding, skip, route transfer and final evacuation")
	await done()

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
