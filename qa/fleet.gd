extends "dock_reach.gd"
# The big Dawn Field: several machines that share one driver, a drive along the
# runway from fence to fence, a save in between, and how long the ways are on foot.
const PLAN="res://area_dawn_grand.gd"
func far(from):
	# Metres on foot to every cell, straight steps 10 and slanted ones 14.
	var cost={from:0}
	var ring={0:[from]}
	var at=0
	while not ring.is_empty():
		while not ring.has(at):at+=1
		var row=ring[at]
		ring.erase(at)
		for c in row:
			if cost[c]!=at:continue
			for x in [-1,0,1]:
				for y in [-1,0,1]:
					var n=c+Vector2i(x,y)
					if not g.walkable.has(n):continue
					var d=at+(14 if x*y else 10)
					if cost.get(n,1<<30)<=d:continue
					cost[n]=d
					if ring.has(d):ring[d].append(n)
					else:ring[d]=[n]
	return cost
func metres(cost,p):
	var c=g.nav_cell(g.resolve(p,.42))
	var best=1<<30
	for x in range(-3,4):
		for y in range(-3,4):best=mini(best,cost.get(c+Vector2i(x,y),1<<30))
	return best*.08
func run():
	g.sound.settings(false,false)
	preload("res://area.gd").swap[29]=PLAN
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(29)
	var a=g.arena.area
	var c=g.convoy
	check(a.plan.get("RIDES")!=null and c.spare.size()>=a.plan.RIDES.size()-2,"only %d machines"%(c.spare.size()+1))
	var all=[[c.ride.kind,c.vehicle.pos]]+c.spare.map(func(v):return [v[2].kind,v[0].pos])
	print("RIDES ",all)
	g.nav_reach=9999
	g.origin=Vector2i(99999,0)
	g.refresh_flow(a.start_point())
	var cost=far(g.nav_cell(g.resolve(a.start_point(),.42)))
	for v in a.plan.SHUT:print("EXIT ",v," on foot %.0f m, %.0f s"%[metres(cost,Vector2(v[0],v[1])),metres(cost,Vector2(v[0],v[1]))/5.2])
	for v in [[0,0]]+a.plan.EVACS:print("LIFT ",v," %.0f m, %.0f s"%[metres(cost,Vector2(v[0],v[1])),metres(cost,Vector2(v[0],v[1]))/5.2])
	for d in a.plan.DISTRICTS:print("DISTRICT ",d.name," %.0f m"%metres(cost,Vector2(d.at[0],d.at[1])))
	cost=far(g.nav_cell(g.resolve(Vector2(-240,74),.42)))
	print("EDGE to edge west-east %.0f m"%metres(cost,Vector2(244,60)))
	cost=far(g.nav_cell(g.resolve(Vector2(-90,186),.42)))
	print("EDGE to edge south-north %.0f m"%metres(cost,Vector2(108,-188)))
	# Each machine is found, starts, carries its own fuel and can be left again.
	for row in all:
		g.player.position=g.surface(g.resolve(row[1]+Vector2(1.9,0),.42))
		c.update(g,.016)
		check(c.ride.kind==row[0] and c.vehicle.pos==row[1],"nearest machine is not taken: %s"%[row])
	# Along the runway from the west fence towards the transport.
	for row in all:
		if row[0]!="jeep" or row[1].x>50.:continue
		g.player.position=g.surface(row[1])
		c.update(g,.016)
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	var lane=a.Lane.new(a.roads[0].points)
	c.pose(g,lane.at(16.),PI*.5+lane.yaw(16.))
	g.player.position=g.surface(c.vehicle.pos)
	if not c.driving:c.toggle(g)
	check(c.driving,"does not board")
	var time=0.
	while time<70. and c.vehicle.pos.x<190.:
		var x=lane.find(c.vehicle.pos)
		g.walking=c.vehicle.pos.direction_to(lane.at(minf(lane.hi,x+7.)))
		c.drive(g,.033)
		time+=.033
	print("DRIVE to ",c.vehicle.pos," in %.0f s, wear %d, fuel %.0f"%[time,c.wear,c.ride.fuel])
	check(c.vehicle.pos.x>=190.,"the runway is not free")
	# The embankment and the cutting tilt a machine.
	var data={}
	c.save_into(data)
	var before=[c.ride.kind,c.vehicle.pos.round(),c.wear]
	c.toggle(g)
	visit(29)
	c=g.convoy
	c.restore(g,data)
	check([c.ride.kind,c.vehicle.pos.round(),c.wear]==before,"the machine moved in a save: %s %s"%[before,[c.ride.kind,c.vehicle.pos]])
	check(c.driving,"not at the wheel after a load")
	c.toggle(g)
	for v in [Vector2(-66,-153),Vector2(-226,-36)]:
		c.pose(g,v,0.)
		check(absf(c.slope(g))>.04,"flat at %s"%v)
	await done()
