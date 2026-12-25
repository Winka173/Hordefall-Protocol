extends "persistence.gd"
# Horde doctrine, Alpha pairing, local infected, targets, tunnels, Endless tiers.
const T=preload("res://tactics.gd")

func settle(map,wave,room=1):
	var o=g.op
	o.s.map=map
	o.s.horde=wave
	g.room=room
	g.story.zone=o.FORMS[map]
	g.expedition=g.Expedition.new()
	o.team=o.Squad.new()
	o.threat=o.Threat.new()
	o.director=o.Events.new()
	o.tactics=T.new()
	g.begin(120)
	wipe()

func wipe():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func content():
	var C=g.op.C
	check(T.PLANS.size()==C.HORDES.size() and T.PARTNERS.size()==C.BOSSES.size() and T.HABITAT.size()==C.MAPS.size(),"table sizes")
	check(T.SPOIL.size()==C.BOSSES.size() and T.ORGANS.size()==C.BOSSES.size() and T.CORES.size()==g.op.threat.Specimens.HOSTS.size(),"reward tables")
	for table in [C.ENEMIES,C.BOSSES,C.ELITES,C.HORDES,C.EVENTS,C.EXTRACTIONS,C.MAPS]:
		var names={}
		for row in table:names[row[0]]=true
		check(names.size()==table.size(),"duplicate name")
	for p in T.PLANS:
		check(p[0] in range(12),"pattern")
		for id in p[2]:check(id in range(g.op.threat.C.ENEMIES.size()),"leader")
	for w in 18:
		var fit=range(39).filter(func(id):return w in T.PARTNERS[id])
		check(fit.size()>=2,"horde without two Alphas "+str(w))
	for pool in g.op.threat.POOLS:
		for id in pool:check(id in range(g.op.threat.C.ENEMIES.size()),"pool")
	for habitat in T.LOCALS:
		for pool in habitat:
			for id in pool:check(id in range(g.op.threat.C.ENEMIES.size()),"habitat")
	for organs in T.ORGANS:
		for id in organs:check(id in range(20) and id!=4,"organ")
	for row in T.TIERS:
		for w in row[6]:check(w in range(22),"tier horde")
	var heard={}
	for list in T.CALLS:
		for id in list:heard[id]=true
	for id in T.ANYWHERE:heard[id]=true
	check(heard.size()==C.EVENTS.size(),"events without a place "+str(range(80).filter(func(i):return not heard.has(i))))
	for group in g.op.director.GROUPS:
		for id in group:check(id in range(80),"event group")

func assault(map,wave):
	settle(map,wave)
	var ex=g.expedition
	var h=ex.horde
	ex.explored=ex.opens+1.
	ex.prepare(g,true)
	ex.battle=ex.PREP
	var lanes={}
	# A wide region has no fixed entries: roads there are the bearings the dead
	# come from. One road fans out over at most 1.54 radians (horde.gd spots).
	var ways=[]
	var kinds={}
	var steps=0
	var tunnels=0
	while h.issued<h.total and steps<9000:
		steps+=1
		g.player.health=120.
		ex.surge=h.issued>=h.first
		ex.battle+=.05
		ex.phase=ex.Phase.HORDE_ASSAULT
		g.op.threat.flank(g,.05)
		g.op.tactics.tick(g,.05)
		tunnels=maxi(tunnels,g.op.tactics.s.tunnels.size())
		h.wave(g,.05,ex.surge,false)
		for z in g.enemies:
			var p=g.flat(z)
			var best=-1
			var near=INF
			for i in 8:
				var d=h.entry(i).distance_to(p)
				if d<near:
					near=d
					best=i
			var way=(p-g.flat(g.player)).angle()
			if h.wide and z.has_meta("assault") and ways.all(func(a):return absf(angle_difference(a,way))>1.56):ways.append(way)
			if near<4.5 and not h.wide:lanes[best]=lanes.get(best,0)+1
			var id=z.get_meta("type_id")
			kinds[id]=kinds.get(id,0)+1
			check(p.distance_to(g.flat(g.player))>1.2,"on top of the player")
		wipe()
	check(h.issued>=h.total,"stalled horde "+str(wave))
	return [ways if h.wide else lanes,kinds,tunnels,steps]

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.launching=true
	g.chosen_seed=4415
	g.start(false,"expedition")
	g.choice("skip")
	g.bag.on=false
	var o=g.op
	check(T.paired(g),"new runs use the pairing")
	content()
	var report=[]
	var times=[]
	for w in 20:
		var r=assault([10,9,8,18][w%4],w)
		report.append("%d %s roads %d"%[w,T.PATTERNS[T.PLANS[w][0]],r[0].size()])
		times.append(r[3])
		for id in T.PLANS[w][2]:check(r[1].has(id),"missing leader %d in horde %d"%[id,w])
		if T.PLANS[w][0]==T.TUNNEL:check(r[2]>0,"no tunnels")
		if T.PLANS[w][0] in [T.PAIR,T.TRIPLE,T.ALTERNATE,T.ENCIRCLE]:check(r[0].size()>=2,"one road only "+str(w))
		await process_frame
	print("\n".join(report))
	print("assault lengths ",times.map(func(n):return n*.05))
	check(times.max()<times.min()*1.6,"uneven assault length")
	# Alpha pairs with the horde and differs from legacy rolls only on new runs.
	for seed_id in 200:
		for room in [1,2]:
			var pair=o.Routes.encounter(seed_id,room,[8,20,27][seed_id%3],2)
			check(pair[0] in T.PARTNERS[pair[1]],"unpaired Alpha")
			check(room>1 or pair[1] not in range(36,40),"final Alpha too early")
	# A breaker leaves the player for a turret. The others do not.
	settle(8,2)
	var p=g.flat(g.player)
	o.team.add(g,0,0,p+Vector2(3.2,0),60.,"class")
	o.threat.spawn(g,p+Vector2(5.8,.4),0,false,23)
	var z=g.enemies.back()
	var pull=null
	for i in 30:
		var next=o.tactics.aim(g,z,g.flat(z),g.flat(z).distance_to(p),.1)
		if next!=null:pull=next
	check(pull!=null,"breaker ignored the turret")
	# Alpha strain: named, bounded healing, saved.
	wipe()
	o.threat.boss(g,p+Vector2(6,0),4)
	z=g.enemies.back()
	T.strain(z,4)
	check(T.title(z,"BONE TITAN")=="REGENERATING BONE TITAN","strain name")
	z.health=z.vitality*.5
	for i in 4000:o.tactics.strain_tick(g,z,.1)
	check(z.health<=z.vitality*.63,"endless healing")
	o.tactics.s.wings=[2]
	o.tactics.s.tunnels.append([1.,p+Vector2(5,0),1,o.tactics.mark(g,p+Vector2(5,0))])
	g.expedition.evac.kind=0
	await disk()
	check(g.enemies.any(func(e):return e.get_meta("strain",-1)==4),"strain not saved")
	check(g.op.tactics.s.wings==[2] and g.op.tactics.s.tunnels.size()==1,"tactics not saved")
	check(g.bag.on,"bag after load")
	# Every Alpha family pays its own reward once.
	for id in 44:
		wipe()
		g.drops.clear()
		g.op.threat.boss(g,g.flat(g.player)+Vector2(5,0),id)
		var due=g.bag.s.due
		var boss=g.enemies.back()
		g.damage(boss,99999,Vector2.UP,true)
		preload("res://spoils.gd").settle(g)
		check(g.bag.s.due==due+1,"card "+str(id))
		check(g.bag.s.ground.any(func(r):return r.kind=="item" and g.bag.ITEMS[r.id][2]>=2),"part "+str(id))
		for r in g.bag.s.ground.duplicate():g.bag.remove(r)
	print("20 hordes, 400 pairings, 40 rewards")
	await done()
