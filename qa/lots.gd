extends "operation.gd"
# Building states: spread, signs, consequences, damage limits, save and reload.
const L=preload("res://lots.gd")

func at(room,map,state):
	for n in 400:
		var ids=range(8)
		var states=L.roll(n,room,map,ids)
		if state in states:return n
	return -1

func look(lot,label):
	g.player.position=g.surface(lot.porch+Vector2(1.6,1.1).rotated(-lot.yaw))
	for i in 40:g.track(.1)
	await snap(label)

func stage(state):
	# Force one state on a real house of a real region.
	var f=g.op.front
	var lots=f.lots
	for lot in lots.list:
		if lot.wall:g.arena.walls.erase(lot.wall)
		lots.clear(lot)
		lot.state=L.QUIET
		lot.wall=null
		lot.s={"seen":false,"woken":false,"done":false,"hp":L.BOARDS,"wait":0.}
	var lot=lots.list.filter(func(l):return l.address not in [18,23])[0]
	lot.state=state
	lots.dress(g,lot)
	g.enemies.map(func(z):z.queue_free())
	g.enemies.clear()
	g.player.health=100.
	lots.pulse=0.
	return lot

# In a run with a bag haunt.gd fills and clears the dark houses.
func quiet_life(lots):
	lots.pulse=0.
	lots.tick(g,.1)
	g.feel.haunt.notes(g).herd=2
	g.feel.haunt.scan=0.
	g.feel.haunt.tick(g,.1)

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	var seen={}
	for n in 300:
		for room in 4:
			var states=L.roll(n,room,12,range(8))
			check(states==L.roll(n,room,12,range(8)),"seed")
			var count=[0,0,0,0,0,0,0]
			for v in states:
				count[v]+=1
				seen[v]=true
			for i in range(1,7):check(count[i]<=L.CAP[i],"cap")
			if room==0:check(count[L.CONTAMINATED]==0 and count[L.INFESTED]<=1,"first region")
	check(seen.size()==7,"states never used")
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var o=g.op
	var lots=o.front.lots
	check(lots.list.size()>=6,"side buildings %d"%lots.list.size())
	print("first region ",lots.list.map(func(l):return l.state))
	# Boards block the door, then open for bullets and for a blast.
	for blast in [false,true]:
		var lot=stage(L.BARRICADED)
		lots.rebuild(g)
		g.refresh_flow(lot.porch)
		check(lot.wall in g.arena.walls and not g.flow.has(g.nav_cell(lot.p)),"boards did not close the door")
		await look(lot,"lot-boards")
		var steps=0
		if blast:lots.pressure(g,lot.porch,4.,160.)
		else:
			while lot.s.hp>0. and steps<40:
				steps+=1
				check(o.front.shot(g,lot.door+Vector2(0,.16).rotated(-lot.yaw),Vector2(0,-1).rotated(-lot.yaw),18.)=="prop","shot missed boards")
		check(lot.s.hp<=0. and lot.wall==null,"boards held %d"%steps)
		g.refresh_flow(lot.porch)
		check(g.flow.has(g.nav_cell(lot.p)),"open door blocked")
	var pay=g.scrap
	var lot=stage(L.INFESTED)
	g.player.position=g.surface(lot.porch)
	quiet_life(lots)
	check(lot.s.seen and lot.s.woken and g.enemies.size()>=2,"infested %d"%g.enemies.size())
	for z in g.enemies:check(g.flat(z).distance_to(lot.p)<4.,"spawn place")
	await look(lot,"lot-infested")
	kill()
	for i in 10:
		quiet_life(lots)
	check(lot.s.done and g.scrap>pay,"infested reward")
	pay=g.scrap
	check(lots.bonus(g,lot.address) and g.scrap==pay+6,"loot bonus")
	lot=stage(L.CONTAMINATED)
	g.player.position=g.surface(lot.porch)
	lots.tick(g,.1)
	check(g.player.health<100. or g.armor>=0,"spill harmless")
	await look(lot,"lot-spill")
	o.front.water(g,lot.porch)
	lots.pulse=0.
	lots.tick(g,.1)
	check(lot.s.done,"water did not clear the spill")
	lot=stage(L.HELD)
	var team=o.team.units.size()
	await look(lot,"lot-held")
	g.player.position=g.surface(lot.porch)
	lots.tick(g,.1)
	check(o.team.units.size()>team and lot.s.done,"soldiers")
	lot=stage(L.POWERED)
	g.ammo[g.primary]=0
	await look(lot,"lot-powered")
	g.player.position=g.surface(lot.p)
	lots.tick(g,.1)
	check(g.ammo[g.primary]==g.capacity(g.primary) and lot.s.done,"power")
	var before=lots.pack()
	resume()
	await process_frame
	# stage() wiped the mark a flooded house gets as it is built. Loading builds it again.
	for i in before.size():
		if g.op.front.lots.list[i].state==L.FLOODED:before[i].woken=true
	check(g.op.front.lots.pack()==before,"reload")
	# A destroyed service is replaced by a travelling one, only in Endless.
	var f=g.op.front
	for i in 60:check(f.replacement(g)==-1,"replacement before Endless")
	g.op.s.endless=true
	if f.sites:
		f.sites[0].s.id=4
		f.sites[0].s.hp[0]=0.
		if f.sites[0].slots[0].has("target"):f.sites[0].slots[0].target.intact=false
		var got={}
		for i in 60:got[f.replacement(g)]=true
		check(got.has(47),"mobile workshop "+str(got.keys()))
	g.op.s.endless=false
	var Logs=preload("res://logs.gd")
	check(Logs.EN.size()==preload("res://catalog.gd").MAPS.size() and Logs.VI.size()==preload("res://catalog.gd").MAPS.size(),"logs")
	await done()
