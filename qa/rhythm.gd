extends "balance.gd"
# The middle part of a region: every kind starts, comes back from a checkpoint
# in the middle, can be won, and no kind comes twice in a run.
#   QA_KINDS=front,nest,...  QA_MAPS=12,11 (12 is wide, 11 an old strip)  QA_SHOTS=1
const Rhythm=preload("res://rhythm.gd")

func fresh(map):
	g.menu()
	g.expedition_saved={}
	g.account.history=[]
	g.chosen_seed=7100+map
	g.job=0
	g.account.wins=1
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	if map==12:return
	g.expedition.rewarded=true
	g.op.leave(g)
	g.op.s.route=[map]
	g.bag.s.merge({"due":0,"tray":[]},true)
	g.choice("travel_0")
	g.choice("skip")

func stride(dt):
	var beat=g.expedition.beat
	var p=g.flat(g.player)
	var call=beat.aim(g)
	if call==null and g.expedition.phase==6:call=g.expedition.evac.destination(g)
	if call==null or p.distance_to(call)<.5:return
	g.refresh_flow(p)
	var way=path(call)
	if way==null:way=call
	g.player.position=g.surface(g.resolve(p.move_toward(way,4.3*dt),.34))

func play(kind,map):
	fresh(map)
	var ex=g.expedition
	var tag="%s on %d"%[kind,map]
	check(g.bag.on and g.op.s.map==map,"deploy "+tag)
	ex.explored=ex.opens+1.
	if g.arena.area:g.player.position=g.surface(g.resolve(ex.evac.sites[0],.4))
	Rhythm.want=kind
	ex.prepare(g,false)
	if ex.beat.s.kind!=kind:
		print(tag," no ground here")
		check(kind in ["siege","dark"] or kind=="front" and not g.arena.area,"never fits "+tag)
		return
	check(g.op.s.beats.back()==kind,"not remembered "+tag)
	var saved=false
	var hit=0.
	var over=0.
	var frame=0
	var shots=[]
	while ex.phase<6 and frame<20000 and g.state=="play":
		frame+=1
		var dt=1./20.
		g.player.health=g.max_health()
		stride(dt)
		hit-=dt
		if hit<=0.:
			hit=.5
			var p=g.flat(g.player)
			for z in g.enemies.duplicate():
				if z.health>0 and g.flat(z).distance_to(p)<8.:g.damage(z,150 if z.kind==7 else 75,Vector2.UP)
		g.tick(dt)
		ex=g.expedition
		if OS.has_environment("QA_TALK") and frame%200==0:printerr(tag," t ",roundi(ex.battle)," at ",g.flat(g.player).round()," to ",ex.beat.aim(g)," foes ",g.enemies.size()," sent ",ex.horde.issued,"/",ex.horde.total," s ",ex.beat.s.work,ex.beat.s.run)
		var line=ex.beat.line(g)
		if ex.beat.live():check(line!=null and line.text!="" and is_finite(line.share),"no line "+tag)
		if ex.beat.s.get("done",false) and over==0.:over=ex.beat.s.t
		var ripe=ex.phase>=4 and (kind!="hunt" or ex.beat.s.mode=="run") and ex.beat.s.t>18.
		if not saved and ex.beat.live() and ripe:
			saved=true
			var was=ex.beat.pack()
			var nests=g.enemies.filter(func(z):return z.has_meta("nest")).size()
			var exit=ex.evac.s.pos
			resume()
			ex=g.expedition
			await process_frame
			var now=ex.beat.pack()
			check(var_to_str(now)==var_to_str(was),"lost in the checkpoint "+tag)
			check(ex.evac.s.pos==exit,"exit moved "+tag)
			check(nests==g.enemies.filter(func(z):return z.has_meta("nest")).size(),"nests lost "+tag)
			if kind in ["masts","truck","front","dark"]:check(ex.beat.nodes.values().any(func(n):return is_instance_valid(n)),"nothing left to see "+tag)
		if OS.has_environment("QA_SHOTS") and shots.size()<4 and frame%int(option("QA_EVERY","260"))==0:
			shots.append(frame)
			await snap("rhythm-%s-%d-%d"%[kind,map,shots.size()])
		if frame%200==0:await process_frame
	check(ex.phase==6,"not finished "+tag+" phase "+str(ex.phase)+" "+g.state)
	check(saved,"no checkpoint taken "+tag)
	if kind!="hunt":check(ex.beat.s.done and ex.beat.s.won,"lost "+tag)
	print(tag,"  task ",roundi(over)," s, region after the call ",roundi(ex.battle)," s, sent ",ex.horde.issued,"/",ex.horde.total," exit ",ex.evac.s.pos.round())
	# The way out can be walked to.
	for i in 1200:
		if g.flat(g.player).distance_to(ex.evac.destination(g))<1.8:break
		g.player.health=g.max_health()
		kill()
		stride(.05)
		g.tick(.05)
	check(g.flat(g.player).distance_to(ex.evac.destination(g))<2.3,"exit out of reach "+tag)
	g.interact()
	check(g.state=="paths","no way out "+tag)

func draws():
	Rhythm.want=""
	fresh(12)
	var seen={}
	for seed_id in 24:
		g.run_seed=9000+seed_id*37
		g.op.s.beats=[]
		for room in 4:
			g.room=room
			g.op.s.map=[12,3,7,5][room] if seed_id%2 else [12,0,6,8][room]
			g.dark_time=0.
			g.expedition.evac.kind=0
			g.expedition.beat.choose(g,false)
			for z in g.enemies.duplicate():
				if z.has_meta("nest"):g.damage(z,99999,Vector2.UP)
			for n in g.expedition.beat.nodes.values():if is_instance_valid(n):n.queue_free()
			var kind=g.expedition.beat.s.kind
			seen[kind]=seen.get(kind,0)+1
			check(room>=Rhythm.KINDS[kind][1],"too early "+kind)
		var list=g.op.s.beats
		check(list.size()==4 and range(4).all(func(i):return list.count(list[i])==1),"twice in a run "+str(list))
		await process_frame
	print("drawn ",seen)
	check(seen.size()==Rhythm.KINDS.size(),"never drawn")
	g.account.wins=0
	g.account.history=[]
	g.room=0
	g.op.s.beats=[]
	g.expedition.beat.choose(g,false)
	check(g.expedition.beat.s.kind=="hold","the first region of all is plain")

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	Rhythm.always=true
	var kinds=option("QA_KINDS",",".join(Rhythm.KINDS.keys().slice(1)+["draws"])).split(",")
	for kind in kinds:
		if kind=="draws":
			await draws()
			continue
		for map in option("QA_MAPS","12,11").split(","):await play(kind,int(map))
	await done()
