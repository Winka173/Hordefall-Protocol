extends "operation.gd"
const Rooms=preload("res://rooms.gd")
const Road=preload("res://district.gd")
var seen={}
func visit(map_id):
	g.op.s.map=map_id
	g.story.zone=g.op.FORMS[map_id]
	g.room=3 if map_id==29 else 1
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.op.military=preload("res://reinforcement.gd").new()
	g.bag.on=false
	g.begin(120)
	if g.state=="flight":g.choice("skip")

func frame(p,name,zoom=9.8):
	g.camera.position=g.world(p)+Vector3(0,23,27)
	g.camera.size=zoom
	g.story.district.reveal(g.flat(g.player),.4)
	await snap("room-"+name)

func touch(spot):
	g.player.position=g.surface(spot.pos)
	g.story.find_near(g,spot.pos)
	if g.story.near!=spot:printerr("NEAR ",[g.op.s.map,spot.pos,spot.kind,spot.done,g.flat(g.player),g.story.near.pos if g.story.near else null,g.story.near.kind if g.story.near else null])
	check(g.story.near==spot,"select "+str(spot.address))
	g.interact()
	check(spot.done,"use "+str(spot.address))
	var before=[g.scrap,g.primary,g.tools,g.armor,g.op.s.calls,g.op.build.s.loot.duplicate(),g.drops.size(),g.story.collected.size()]
	g.story.near=spot
	g.interact()
	check(before==[g.scrap,g.primary,g.tools,g.armor,g.op.s.calls,g.op.build.s.loot,g.drops.size(),g.story.collected.size()],"duplicate "+str(spot.address))

func controls(id):
	var grid=g.op.front.grid
	var r=grid.groups[id]
	g.player.position=g.surface(r.p)
	g.story.find_near(g,r.p)
	grid.tick(g,.03)
	check(g.story.near and g.story.near.kind=="grid","switchboard prompt")
	g.interact()

func run():
	g.setting_fx=false
	g.setting_music=false
	g.sound.settings(false,false)
	g.mobile=true
	g.language=1
	g.chosen_seed=4242
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var scrap=g.scrap
	var salvage=g.story.spots[0]
	check(salvage.kind=="salvage","expected salvage")
	g.player.position=g.surface(salvage.pos)
	for i in 2:
		g.story.near=salvage
		g.interact()
		check(g.scrap==scrap+6,"scrap payout %d"%i)
	var pairs={}
	for pair in Rooms.KITS:pairs[str(pair)]=true
	check(pairs.size()==40,"duplicate room")
	for map_id in [0,1,6,7,13,29,14,16,18,19,20,21,22,23,24,25,26,27,28,2,3,4,5,8,9,10,11,12,15,17]:
		visit(map_id)
		for spot in g.story.spots:
			if not spot.has("address"):continue
			var id=spot.address
			# bag.gd clears the caches near the landing for its guns.
			if id in seen or spot.done:continue
			seen[id]=true
			g.player.position=g.surface(spot.pos+Road.street(0.,.78))
			g.story.find_near(g,g.flat(g.player))
			if id in [4,5,12,17,24,32,34,37,38]:await frame(spot.pos,str(id))
			touch(spot)
			check("building."+str(id) in g.account.codex,"codex")
			if id==22:check(g.op.front.sprinklers.has(spot.pos),"no water")
			if id==26:check(g.op.s.calls>=2,"no support")
		await process_frame
		if seen.size()==40:break
	# A seed may leave a house out of a planned map: deal again where the plan lists it.
	const Area=preload("res://area.gd")
	var fuse=[]
	for id in range(40).filter(func(v):return v!=18 and not seen.has(v))+[18]:
		var maps=Area.PLANS.keys().filter(func(m):return load(Area.PLANS[m]).new().SLOTS.any(func(v):return id in v.ids))
		for n in 12 if maps else 0:
			visit(maps[n%maps.size()])
			fuse=g.story.spots.filter(func(v):return v.get("address",-1)==id)
			if not fuse.is_empty():break
			g.run_seed+=1
		if fuse.is_empty():continue
		if not seen.has(id) and id!=18:touch(fuse[0])
		seen[id]=true
	fuse=g.story.spots.filter(func(v):return v.get("address",-1)==18)
	if fuse.is_empty():check(false,"no fuse store")
	check(seen.size()==40,"room coverage %d, not %s"%[seen.size(),range(40).filter(func(v):return not seen.has(v))])
	check(fuse.size()==2,"missing fuses")
	if fuse.size()!=2:
		await done()
		return
	touch(fuse[0])
	resume()
	await process_frame
	fuse=g.story.spots.filter(func(s):return s.get("address",-1)==18)
	check(fuse[0].done and not fuse[0].node.visible and not fuse[1].done,"one fuse after resume")
	touch(fuse[1])
	var grid=g.op.front.grid
	var r=grid.groups[18]
	grid.tick(g,3.)
	g.player.position=Vector3.ZERO
	grid.tick(g,9.)
	check(r.work==3. and r.mode==-1,"waiting outside")
	g.player.position=g.surface(r.p)
	await frame(r.p,"boot")
	resume()
	await process_frame
	grid=g.op.front.grid
	r=grid.groups[18]
	check(r.work==3.,"resume startup")
	grid.tick(g,5.1)
	check(r.mode==0 and r.work==8.,"lights")
	controls(18)
	check(r.mode==1,"fence")
	var p=r.start.lerp(r.end,.5)
	g.spawn(1,p,0,true)
	var z=g.enemies.back()
	z.health=1000
	r.cool=0.
	grid.tick(g,.04)
	check(z.health==972,"shock")
	await frame(r.p,"fence")
	controls(18)
	check(r.mode==2 and grid.feeds(r.side),"evac line")
	var charge=g.op.build.s.loot[5]
	resume()
	await process_frame
	grid=g.op.front.grid
	r=grid.groups[18]
	check(r.mode==2 and grid.feeds(r.side) and g.op.build.s.loot[5]==charge,"evac saved")
	g.choice("atlas")
	await snap("room-grid")
	g.choice("return")
	controls(18)
	check(r.mode==0 and not grid.feeds(r.side),"exclusive routing")
	var t=g.story.district.buildings.filter(func(b):return b[4].get("address",-1)==18)[0][4]
	g.arena.wreckage.hit(g,t,0,t.bounds[0][0],295,Vector2.RIGHT)
	check(t.hp[0]==0 and t.cabinets[0] not in g.arena.walls and t.cabinets[1] in g.arena.walls,"breached furniture")
	await frame(t.pos,"broken")
	resume()
	await process_frame
	controls(18)
	check(g.op.front.grid.groups[18].mode==1,"breaker after breach")
	print("Unique interiors ",seen.size()," / two fuses, three loads, four checkpoints, partial destruction")
	await done()
