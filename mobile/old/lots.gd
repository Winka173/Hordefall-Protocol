extends RefCounted
# The state of each side building: infested, boarded up, contaminated, flooded,
# held by soldiers or still powered. Every state has one visible sign and one
# simple consequence. The plan uses its own seed, so roads, loot and houses
# never move when this table changes.
const Geo=preload("res://old/geometry.gd")
const F=preload("res://old/fixtures.gd")
enum {QUIET,INFESTED,BARRICADED,CONTAMINATED,FLOODED,HELD,POWERED}
const NAMES=["","INFESTED BUILDING","BOARDED UP","CONTAMINATED","FLOODED","SOLDIERS INSIDE","WORKING POWER"]
const DONE=["","BUILDING SECURED","DOOR OPEN","SPILL CLEARED","","SOLDIERS JOIN YOU","AMMO REFILLED"]
const CHANCE=.62
const CAP=[99,2,2,2,2,1,1]
const BOARDS=95.
const REACH=8.
const SPILL=1.9
var list=[]
var pulse=0.

static func roll(run_seed,room,map,ids):
	var rng=RandomNumberGenerator.new()
	rng.seed=run_seed*733+room*59+map*7+4111
	var out=[]
	var used=[0,0,0,0,0,0,0]
	for id in ids:
		var pick=rng.randi_range(INFESTED,POWERED)
		var keep=rng.randf()<CHANCE
		var limit=CAP[pick]-int(room==0 and pick==INFESTED)
		# Switchboard houses keep an open door. The first region has no spills.
		if not keep or used[pick]>=limit or pick==BARRICADED and id in [18,23] or room==0 and pick==CONTAMINATED:pick=QUIET
		used[pick]+=1
		out.append(pick)
	return out

func setup(g,saved=[]):
	list.clear()
	if g.arena.region<0 or not g.op.tactics.paired(g):return
	var houses=g.story.district.buildings.filter(func(b):return b[4].has("address"))
	var states=roll(g.run_seed,g.room,g.op.s.map,houses.map(func(b):return b[4].address))
	# A run with a bag has at least one dark house in every region.
	if g.bag.on and not INFESTED in states:
		for i in states.size():
			if states[i] in [QUIET,FLOODED,POWERED] and not houses[i][4].address in [18,23]:
				states[i]=INFESTED
				break
	for i in houses.size():
		var b=houses[i]
		var size=b[4].footprint
		var turn=func(local):return b[0]+(local*size).rotated(-b[3])
		var lot={"state":states[i],"address":b[4].address,"p":b[0],"yaw":b[3],"size":size,"door":turn.call(Vector2(0,2.67)),"porch":b[0]+Vector2(0,2.67*size.y+1.5).rotated(-b[3]),"wall":null,"nodes":[],
			"s":{"seen":false,"woken":false,"done":false,"hp":BOARDS,"wait":0.}}
		if i<saved.size():lot.s=saved[i].duplicate()
		list.append(lot)
		dress(g,lot)

func pack():return list.map(func(lot):return lot.s.duplicate())

func clear(lot):
	for node in lot.nodes:
		if is_instance_valid(node):node.queue_free()
	lot.nodes=[]

func put(g,lot,mesh,local,height=0.):
	var node=mesh.build(g.level)
	node.position=g.surface(lot.door+local.rotated(-lot.yaw),height)
	node.rotation.y=lot.yaw
	lot.nodes.append(node)

func dress(g,lot):
	clear(lot)
	var s=lot.s
	match lot.state:
		INFESTED:
			if s.done:return
			for side in [-1,1]:
				var n=F.model(g.level,54 if side<0 else 53)
				n.position=g.surface(lot.door+Vector2(1.95*side,.72).rotated(-lot.yaw))
				n.rotation.y=lot.yaw+side
				n.scale=Vector3.ONE*.72
				lot.nodes.append(n)
		BARRICADED:
			if s.hp<=0.:return
			var m=Geo.new()
			var width=1.28*lot.size.x
			for j in 5:
				var tilt=[.07,-.11,.04,-.05,.13][j]
				m.box(Vector3(.05*(j%3-1),.42+j*.44,.17+.05*(j%2)),Vector3(width*2.25,.27,.07),["a98557","c09a68","8f6d47"][j%3],Vector3(0,0,tilt))
				for side in [-1,1]:m.solid(Vector3(side*width*.94,.42+j*.44,.23),Vector3(.05,.05,.05),"33302d",1.,Vector3.ZERO,5)
			# A red cross on two wide planks carries the message past an awning.
			for side in [-1,1]:m.box(Vector3(0,.95,.33),Vector3(width*1.75,.15,.05),"b8432c",Vector3(0,0,side*.62))
			for side in [-1,1]:
				m.box(Vector3(side*width*1.12,.5,1.25),Vector3(.09,1.,.09),"6d5136",Vector3(0,0,side*.18))
			for k in 2:m.box(Vector3(0,.42+k*.36,1.27),Vector3(width*2.3,.2,.06),["c8a16c","a98557"][k],Vector3(0,0,.05-.12*k))
			for side in [-1,1]:m.rod(Vector3(side*width*.6,.05,.62),Vector3(side*width*.34,1.55,.24),.062,"5e4430")
			put(g,lot,m,Vector2.ZERO)
			lot.wall=[lot.door,lot.yaw,Vector2(width,.16)]
			g.arena.walls.append(lot.wall)
		CONTAMINATED:
			if s.done:return
			var pool=g.disc(lot.porch,SPILL,"b6db41",.42,"pool")
			pool.position=g.surface(lot.porch,.085)
			lot.nodes.append(pool)
			var barrel=F.model(g.level,19)
			barrel.position=g.surface(lot.door+Vector2(2.05,.62).rotated(-lot.yaw),.3)
			barrel.rotation=Vector3(0,lot.yaw,1.45)
			barrel.scale=Vector3.ONE*.8
			lot.nodes.append(barrel)
		FLOODED:
			if not s.woken:
				s.woken=true
			g.op.front.water(g,lot.porch)
		HELD:
			var m=Geo.new()
			for side in [-1,1]:
				for j in 5:m.solid(Vector3(side*(1.75+.1*(j%2)),.13+.2*(j/2),.5+.34*(j%2)),Vector3(.62,.23,.36),"948463" if j%2 else "85754f",.7,Vector3(0,side*.2,0),7)
			m.rod(Vector3(2.35,0,.3),Vector3(2.35,2.5,.3),.03,"55524b")
			m.box(Vector3(2.02,2.24,.3),Vector3(.64,.4,.03),"4f7a58",Vector3(0,.14,.05))
			put(g,lot,m,Vector2.ZERO)
		POWERED:
			var m=Geo.new()
			m.box(Vector3(1.62*lot.size.x,1.35,.2),Vector3(.38,.52,.17),"4a5350")
			m.box(Vector3(1.62*lot.size.x,1.44,.3),Vector3(.2,.12,.03),"8cde86" if not s.done else "5e625a")
			m.rod(Vector3(1.62*lot.size.x,1.6,.2),Vector3(1.62*lot.size.x,2.7,.2),.026,"2f302f")
			put(g,lot,m,Vector2.ZERO)
			lot.nodes.append(g.fx_field.marker(g,lot.p,"ffd694",2.1))

func rebuild(g):
	g.reroute()
	g.origin=Vector2i(99,99)
	g.expedition.dirty=true

func blocked(address):
	return list.any(func(lot):return lot.address==address and lot.state==BARRICADED and lot.s.hp>0.)

# Boards take bullets, blasts and melee from either side.
func hit(g,lot,amount,dir):
	if lot.state!=BARRICADED or lot.s.hp<=0.:return
	lot.s.hp-=amount
	if lot.s.hp>0.:return
	g.arena.walls.erase(lot.wall)
	lot.wall=null
	clear(lot)
	g.arena.wreckage.scatter(g,g.surface(lot.door,.9),dir,"prop","8d6b47",12)
	finish(g,lot)
	rebuild(g)

func shot(g,p,dir,damage):
	for lot in list:
		if lot.wall and g.arena.wreckage.distance_to_wall(p+dir*.004,lot.wall)<.023:
			hit(g,lot,damage,dir)
			return "prop"
	return ""

func pressure(g,p,r,damage):
	for lot in list:
		if not lot.wall:continue
		var d=g.arena.wreckage.distance_to_wall(p,lot.wall)
		if d<r:hit(g,lot,damage*(1.-.7*d/r),p.direction_to(lot.door))

func finish(g,lot):
	if lot.s.done:return
	lot.s.done=true
	g.expedition.dirty=true
	if lot.state in [INFESTED,CONTAMINATED]:clear(lot)
	if lot.state==INFESTED:
		g.scrap+=8
		var f=g.op.front
		if f.sectors:f.sectors[f.sector(lot.p)].secured=true
	if DONE[lot.state]:g.story.say(g,DONE[lot.state])

# A harder door is worth a little more than an open one.
func bonus(g,address):
	for lot in list:
		if lot.address==address and lot.state in [INFESTED,BARRICADED,CONTAMINATED]:
			g.scrap+=6
			return true
	return false

func tick(g,dt):
	pulse-=dt
	if pulse>0. or list.is_empty() or g.convoy.driving:return
	pulse=.5
	var me=g.flat(g.player)
	for lot in list:
		var s=lot.s
		if lot.state==QUIET or s.done:continue
		var dist=me.distance_to(lot.door)
		if not s.seen and dist<REACH:
			s.seen=true
			if not g.bag.on or lot.state!=INFESTED:g.notify_player(NAMES[lot.state])
		match lot.state:
			INFESTED:
				if g.bag.on:continue # haunt.gd keeps the sleepers
				if not s.woken:
					if dist<REACH-1.:
						s.woken=true
						g.sound.warning("howl",lot.p-me)
						var pool=g.op.tactics.LOCALS[g.op.tactics.HABITAT[g.op.s.map]][mini(1,g.room)]
						for i in 2+mini(2,g.room):
							var id=pool[(i*3+lot.address+g.room)%pool.size()]
							if g.op.threat.spawn(g,lot.p+Vector2.from_angle(i*2.1)*.8,0,false,id):g.feel.entrances.begin(g,g.enemies.back(),"rise")
				else:
					s.wait+=.5
					if s.wait>3. and not g.enemies.any(func(z):return g.flat(z).distance_to(lot.p)<6.):finish(g,lot)
			CONTAMINATED:
				var fx=g.fx_field
				if fx.wet.any(func(w):return w.distance_to(lot.porch)<3.5):finish(g,lot)
				elif fx.fires.any(func(f):return f[0].distance_to(lot.porch)<2.4):
					finish(g,lot)
					fx.fire(g,lot.porch,5.)
					g.detonate(lot.porch,2.6,70,true,"CHEMICAL FLASH")
				else:
					if me.distance_to(lot.porch)<SPILL-.2:g.injure(3,"TOXIN",lot.porch)
					for z in g.enemies.duplicate():
						if g.flat(z).distance_to(lot.porch)<SPILL:g.damage(z,9,Vector2.UP,false,false,"TOXIN")
			HELD:
				if dist<4.5:
					if not g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):
						for i in 1+int(g.room>=2):g.op.team.soldier(g,(g.run_seed+lot.address+i*5)%18,g.resolve(lot.porch+Vector2(i-.5,0),.34),50.)
					else:g.scrap+=8
					finish(g,lot)
			POWERED:
				if me.distance_to(lot.p)<2.6:
					g.ammo[g.gun]=g.capacity(g.gun)
					g.op.build.s.cool=maxf(0.,g.op.build.s.cool-6.)
					g.op.s.scan=maxf(g.op.s.scan,8.)
					finish(g,lot)
					dress(g,lot)
