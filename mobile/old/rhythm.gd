extends RefCounted
# What happens between the call and the Alpha. Every region draws one kind, no
# kind comes twice in a run. The clock, the wave and the Alpha stay with
# expedition.gd. A beat only says when the Alpha has to wait, where the dead come
# from and what the player walks towards. Nothing here needs a button.
const Play=preload("res://old/encounters.gd")
const Props=preload("res://old/encounter_props.gd")
const Garage=preload("res://old/garage.gd")
const Tactics=preload("res://old/tactics.gd")
const Road=preload("res://old/district.gd")
const HOLD="hold"
# home ground (Tactics.HABITAT), first region, part of the usual wave, fits a field contract
const KINDS={
	"hold":[[],0,1.,true],
	"front":[[3,7,8,9],0,1.,false],
	"masts":[[0,3,8,9],0,1.,false],
	"truck":[[1,3,7,0],0,1.,false],
	"dark":[[1,2,4,6],1,1.,true],
	"nest":[[2,4,5,6],0,1.,true],
	"hunt":[[5,6,8,9],1,.9,true],
	"siege":[[0,2,5,9],0,1.1,false],
	"hounds":[[0,3,5,7],0,1.,true]}
const LINES={
	"front":"RUN TO THE LANDING","masts":"LIGHT THE MASTS","truck":"GET THE TRUCK THROUGH",
	"dark":"START THE GENERATOR","nest":"BURN THE NESTS","hunt":"HUNT THE ALPHA",
	"siege":"GET INSIDE","hounds":"HOLD OFF THE PACK"}
const PATIENCE=210.     # after this the Alpha comes whatever the task says
const HOUND=90
const BLOOD="7d1512"
const STAND=11.          # seconds at one mast
const FUEL=22.          # one start of the generator
const LIGHT=74.         # light needed in all
const INSIDE=76.        # seconds in the house
const BREAKS=[14.,33.,53.]
const PACKS=5
const DRIVE=2.1
const FLIGHTS=[.72,.46,.2]
const PUSH=.65          # the rest of the wave comes at once when the work is done
# The scripted tests keep the plain region unless they ask for more.
static var always=false
static var want=""
var s={"kind":HOLD}
var nodes={}
var rng=RandomNumberGenerator.new()

static func on(g):
	return g.op.enabled and g.bag.on and g.arena.region>=0 and not g.drill.profile and not g.op.s.endless and (always or not g.preview)

static func novice(g):return g.account.wins==0 and g.account.history.is_empty()

func live():return s.kind!=HOLD and not s.done
# The Alpha waits for the task, except in the hunt, where it is the task.
func gate():return live() and s.kind!="hunt"

# ---- choosing ---------------------------------------------------------------
func choose(g,forced):
	s={"kind":HOLD}
	nodes={}
	if not on(g):return
	var used=g.op.s.get("beats",[]).duplicate()
	var draw=g.op.stream(g,6007)
	rng.seed=draw.randi()
	var pool=[]
	if want:pool=[want]
	elif g.room==0 and novice(g):pool=[HOLD]
	else:
		var here=Tactics.HABITAT[g.op.s.map]
		var bag=[]
		for kind in KINDS:
			var row=KINDS[kind]
			if kind=="front" and preload("res://old/underground.gd").at(g.arena):continue   # no landing ground under rock
			if kind in used or g.room<row[1] or g.expedition.evac.kind and not row[3]:continue
			for i in (3 if here in row[0] else (2 if kind!=HOLD else 1)):bag.append(kind)
		while bag:
			var kind=bag[draw.randi_range(0,bag.size()-1)]
			pool.append(kind)
			bag=bag.filter(func(k):return k!=kind)
	for kind in pool:
		s={"kind":kind,"done":false,"won":false,"t":0.,"step":0,"spots":[],"work":[],"path":[],"run":0.,"next":0.,"mode":"","house":-1}
		if kind==HOLD or fits(g,kind,forced):break
		s={"kind":HOLD}
	g.op.s.beats=used+[s.kind]
	if s.kind==HOLD:return
	var h=g.expedition.horde
	h.total=maxi(16,roundi(h.total*KINDS[s.kind][2]))
	h.first=roundi(h.total*.5)
	h.quota=h.total-4
	# The run has to begin at once, or the player walks off without the horde.
	if s.kind=="front":g.expedition.battle=g.expedition.PREP-5.
	show(g)

# Finds the places a kind needs. False when this ground has none.
func fits(g,kind,forced):
	var here=g.flat(g.player)
	match kind:
		"front":
			s.path=road(g,here,190.)
			if Play.span(s.path)<56.:return false   # too short to be a run
			settle_exit(g,s.path[-1])
			s.run=-9.
		"truck":
			var kerb=kerbside(g,here)
			if kerb==null:return false
			s.path=road(g,kerb,112.)
			if Play.span(s.path)<26. or not passable(g,s.path):return false
			s.lead=lead_in(g,kerb)
			s.run=-Play.span(s.lead) if s.lead else 0.
			s.work=[1.]
			settle_exit(g,s.path[-1])
		"masts":
			s.spots=around(g,here,3 if g.arena.area else 2,23.,37.,33.)
			s.work=s.spots.map(func(_p):return 0.)
			return s.spots.size()>1
		"nest":
			s.spots=around(g,here,4,20.,41.,20.)
			s.work=s.spots.map(func(_p):return 1)
			return s.spots.size()>2
		"dark":
			if g.arena.blackout or g.op.Rules.active(g.op.s,g.op.Rules.DARK) or g.dark_time>30. or g.expedition.evac.kind==6:return false
			s.spots=around(g,here,1,13.,23.,0.)
			s.work=[0.,0.]
			return s.spots.size()==1
		"hunt":
			s.mode="fight"
			return g.expedition.evac.kind!=11
		"siege":
			var near=INF
			g.recent_flow(here)
			for b in Play.houses(g):
				var far=b[0].distance_to(here)
				if far>43. or far>=near or g.op.front.lots.blocked(b[4].get("address",-1)) or not g.flow.has(g.nav_cell(b[0])) or lost(b[4])>0:continue
				near=far
				s.house=g.story.district.buildings.find(b)
			s.work=[0.]
			return s.house>=0
		"hounds":s.work=[0.]
	return true

func settle_exit(g,p):
	s.spots=[g.resolve(p,1.1)]
	g.expedition.evac.s.pos=s.spots[0]

# A vehicle keeps to the road. Null when the road is too far from the call.
func kerbside(g,p):
	if not g.arena.area:return Road.street(p.dot(Road.FORWARD.normalized()),0.)
	var at=g.arena.area.way(p,p+Vector2(.1,0))
	return at[0] if at.size() and at[0].distance_to(p)<20. else null

static func passable(g,line):
	var bad=0
	var full=Play.span(line)
	for i in int(full/2.):
		var q=Play.along(line,i*2.+.1)
		if g.resolve(q,.9).distance_to(q)>.5:bad+=1
	return bad<=full*.05

# A walk along the street that leads somewhere else.
func road(g,from,reach):
	var out=[]
	var area=g.arena.area
	if area:
		var best=INF
		for v in area.plan.EVACS+[[0,0]]:
			var to=Vector2(v[0],v[1])
			if to.distance_to(from)<30.:continue
			var line=[from]+Array(area.way(from,to))
			if line.size()<3:continue
			var gap=absf(Play.span(line)-reach)+rng.randf()*18.
			if gap<best:
				best=gap
				out=line
		# Out of a building through its door, not through its wall.
		if out and out[1].distance_to(from)>5.:
			g.recent_flow(from)
			var door=Play.trail(g,from,out[1],46.)
			if door[-1].distance_to(out[1])<3.:out=door+out.slice(1)
	else:
		var axis=Road.FORWARD.normalized()
		var x=from.dot(axis)
		var side=-signf(x) if absf(x)>6. else (1. if rng.randf()<.5 else -1.)
		out=[from]
		var end=side*(g.arena.half_length-10.)
		for i in range(1,9):out.append(Road.street(lerpf(x,end,i/8.),0.))
	return cut(out,reach)

static func cut(line,reach):
	var out=[line[0]] if line else []
	var gone=0.
	for i in range(1,line.size()):
		var step=line[i-1].distance_to(line[i])
		if step<.05:continue
		if gone+step>=reach:
			out.append(line[i-1].move_toward(line[i],reach-gone))
			break
		gone+=step
		out.append(line[i])
	return out

# The truck comes up the road from the other side instead of standing there.
func lead_in(g,from):
	var area=g.arena.area
	var way=s.path[0].direction_to(Play.along(s.path,9.))
	if not area:return [Road.street(from.dot(Road.FORWARD.normalized())-signf(way.dot(Road.FORWARD))*26.,0.),from]
	for v in area.plan.EVACS+[[0,0]]:
		var line=[from]+Array(area.way(from,Vector2(v[0],v[1])))
		if line.size()<3 or not passable(g,cut(line,28.)) or Play.span(line)<30.:continue
		line=cut(line,28.)
		if from.direction_to(Play.along(line,9.)).dot(way)>.3:continue
		line.reverse()
		return line
	return []

# Open places the player can walk to, apart from each other.
func around(g,here,n,least,most,apart):
	var out=[]
	var turn=rng.randf()*TAU
	for i in 34:
		if out.size()>=n:break
		var far=lerpf(least,most,rng.randf())
		if out and i<22:turn=here.angle_to_point(out[0])+(PI if n==2 else TAU/n*out.size())+rng.randf_range(-.7,.7)
		else:turn+=2.4
		var q=Play.clear_spot(g,here+Vector2.from_angle(turn)*far,1.,[],10)
		if q==null or absf(q.distance_to(here)-(least+most)*.5)>(most-least)*.5+3.:continue
		if out.any(func(v):return v.distance_to(q)<apart):continue
		if q.distance_to(g.expedition.evac.s.pos)<4.:continue
		# A mast or a nest stands under the sky, not between the shelves of a shop.
		if Play.houses(g).any(func(b):return roofed(b,q)):continue
		out.append(q)
	return out

# ---- things in the world -----------------------------------------------------
func put(g,key,p,name,yaw=0.):
	var node=Props.node(g.level,name)
	node.position=g.surface(p)
	node.rotation.y=yaw
	nodes[key]=node
	return node

func lamp(g,key,p,tint,y,reach):
	var light=g.fx_field.marker(g,p,tint,y)
	light.omni_range=reach
	light.light_energy=1.7
	nodes[key]=light

func show(g):
	match s.kind:
		"front":
			put(g,"lz",s.spots[0],"lz")
			lamp(g,"lamp",s.spots[0],"ffb347",2.6,9.)
		"truck":
			nodes.truck=Garage.arrival(g.level,"army","5f6646","b98f3a")
			nodes.truck.scale=Vector3.ONE*.86
			var at=truck()
			nodes.truck.position=g.surface(at[0])
			nodes.truck.rotation.y=at[1]
			lamp(g,"beam",at[0],"ffd9a0",1.5,7.)
			lamp(g,"lamp",s.spots[0],"ffb347",2.6,9.)
		"masts":
			for i in s.spots.size():
				put(g,"mast%d"%i,s.spots[i],"mast",i*1.9)
				if s.work[i]>=1.:lamp(g,"lamp%d"%i,s.spots[i],"ffd27a",3.4,12.)
		"dark":
			put(g,"gen",s.spots[0],"generator")
			lamp(g,"lamp",s.spots[0],"ff4a30",1.2,3.6)
		"nest":
			# The nests themselves are infected and come back with the checkpoint.
			if s.t==0. and g.expedition.phase<=g.expedition.Phase.EXTRACTION_PREPARATION and not s.has("laid"):
				s.laid=true
				for p in s.spots:lay_nest(g,p)
			for i in s.spots.size():lamp(g,"lamp%d"%i,s.spots[i],"d8643a",.9,4.2)

func lay_nest(g,p):
	var cap=g.op.threat.cap
	g.op.threat.cap=cap+4   # never lost to a crowded field
	if g.op.threat.spawn(g,p,0,false,0,-1,"event"):
		var z=g.enemies.back()
		z.position=g.surface(p)
		z.health=[700,1000,1350,1800][clampi(g.room,0,3)]
		z.vitality=z.health
		z.set_meta("nest",[-1.,0])
		g.op.threat.alpha.nest_mesh(z)
	g.op.threat.cap=cap

func nest_at(g,p):
	for z in g.enemies:
		if z.health>0 and z.has_meta("nest") and g.flat(z).distance_squared_to(p)<4.:return z
	return null

func truck():
	var p
	var q
	if s.run<0. and s.get("lead",[]):
		var line=s.lead
		var gone=Play.span(line)+s.run
		p=Play.along(line,maxf(0.,gone))
		q=Play.along(line,gone+1.4) if gone+1.4<Play.span(line) else Play.along(s.path,1.4)
	else:
		p=Play.along(s.path,maxf(.01,s.run))
		q=Play.along(s.path,s.run+1.4)
		if q.distance_to(p)<.2:
			q=p
			p=Play.along(s.path,maxf(.01,s.run-1.4))
			return [q,atan2((q-p).x,(q-p).y)]
	return [p,atan2((q-p).x,(q-p).y)]

static func lost(t):
	var n=0
	for bay in load("res://old/wreckage.gd").BAYS:
		if bay[0]<t.hp.size() and t.hp[bay[0]]<=0.:n+=1
	return n

func house(g):return g.story.district.buildings[s.house]
func indoors(g,p):return roofed(house(g),p)
static func roofed(b,p):
	var q=(p-b[0]).rotated(b[3]).abs()
	return q.x<3.75*b[4].footprint.x and q.y<2.9*b[4].footprint.y

# ---- the clock -----------------------------------------------------------------
func tick(g,dt):
	if not live():return
	var ex=g.expedition
	var ph=ex.Phase
	if ex.phase<ph.EXTRACTION_PREPARATION or ex.phase>ph.BOSS_ENCOUNTER:return
	s.t+=dt
	var p=g.flat(g.player)
	match s.kind:
		"front":front(g,p,dt)
		"truck":convoy(g,p,dt)
		"masts":masts(g,p,dt)
		"dark":dark(g,p,dt)
		"nest":nests(g,dt)
		"hunt":hunt(g,p,dt)
		"siege":siege(g,p,dt)
		"hounds":hounds(g,dt)
	if not live():return
	if s.t>PATIENCE and s.kind!="hunt":finish(g,false)
	elif ex.phase==ph.HORDE_ASSAULT and ex.horde.issued>=ex.horde.total*PUSH and s.kind not in ["hounds","hunt"]:
		# The task is still open and the rest of the wave waits. A few keep coming.
		s.next-=dt
		if s.next<=0.:
			s.next=2.6
			if g.enemies.size()<7+g.room*2:reinforce(g)

func reinforce(g):
	var den=source(g)
	if den!=null:g.op.threat.spawn(g,den,1,false,-1,-1,"event")
	else:g.op.threat.send(g,1,-1,"event")

func finish(g,won,at=null):
	if s.done:return
	s.done=true
	s.won=won
	g.expedition.dirty=true
	var h=g.expedition.horde
	if g.expedition.phase<=g.expedition.Phase.HORDE_ASSAULT and h.issued<h.total:
		h.first=h.total
		h.cooldown=2.
		h.warning=0.
		if g.expedition.phase==g.expedition.Phase.HORDE_ASSAULT and h.choose(g):g.sound.warning("howl",h.entry(h.lane)-g.flat(g.player),1.)
	if not won:return
	g.sound.play("start")
	if at==null:at=g.flat(g.player)
	g.bag.spill(g,at+Vector2(.9,.5),"scrap",0,12)
	g.bag.spill(g,at+Vector2(-.9,.6),"med")

# The hunt ends with its prey.
func slain(g):
	if s.kind=="hunt" and not s.done:finish(g,true)

# Turns the wave round so that it comes from where the player leaves.
func chase(g,way,dt):
	s.turn=s.get("turn",0.)-dt
	if s.turn>0. or way.length()<.1:return
	s.turn=5.
	var h=g.expedition.horde
	h.align_sector(g)
	var best=-1
	var fit=-INF
	for side in 8:
		var good=-h.heading(side).normalized().dot(way.normalized())+rng.randf()*.35
		if good>fit and h.point(g,side)!=null:
			fit=good
			best=side
	if best>=0:h.lane=best

func progress(p):
	var best=INF
	var out=0.
	var gone=0.
	for i in s.path.size()-1:
		var q=Geometry2D.get_closest_point_to_segment(p,s.path[i],s.path[i+1])
		if q.distance_to(p)<best:
			best=q.distance_to(p)
			out=gone+s.path[i].distance_to(q)
		gone+=s.path[i].distance_to(s.path[i+1])
	return out

# The road behind burns. Shells fall in a line that follows the player and never
# comes closer than nine metres.
func front(g,p,dt):
	var here=progress(p)
	s.far=here
	if g.expedition.phase<4:return
	chase(g,Play.along(s.path,here+4.)-p,dt)
	if p.distance_to(s.spots[0])<5.5:
		finish(g,true,s.spots[0])
		return
	s.run=minf(maxf(s.run,here-20.)+dt*2.4,here-10.)
	s.shell=s.get("shell",1.5)-dt
	if s.shell>0. or s.run<-6.:return
	s.shell=rng.randf_range(2.6,3.8)
	var at=Play.along(s.path,s.run)+Vector2.from_angle(rng.randf()*TAU)*rng.randf()*3.4
	if at.distance_to(p)<9.:return
	g.sound.warning("far_boom",at-p,-7.)
	g.detonate(at,2.5,110,true)
	g.fx_field.fire(g,at,9.)

func convoy(g,p,dt):
	var at=truck()[0]
	var gap=p.distance_to(at)
	var close=0
	var moving=true
	if s.run<0.:
		# It rolls up while the player still gets ready.
		s.run=minf(0.,s.run+dt*4.2)
	else:
		for z in g.enemies:
			if z.health>0 and not z.has_meta("nest") and g.flat(z).distance_squared_to(at)<8.5:close+=1
		moving=gap<9.5 and close<3 and g.expedition.phase>3
		if moving:s.run+=dt*DRIVE
		if g.expedition.phase>3:s.work[0]=maxf(0.,s.work[0]-dt*close*.0105)
	var row=truck()
	var node=nodes.get("truck")
	if is_instance_valid(node):
		var was=g.flat(node)
		node.position=g.surface(row[0],.03*sin(s.t*19.)*float(moving))
		node.rotation.y=lerp_angle(node.rotation.y,row[1],minf(1.,dt*3.))
		if is_instance_valid(nodes.get("beam")):nodes.beam.position=g.surface(row[0]+Vector2(sin(row[1]),cos(row[1]))*2.9,1.3)
		# Whoever stands before the bumper is thrown aside, and not gently.
		if moving and was.distance_to(row[0])>.001:
			for z in g.enemies.duplicate():
				var off=g.flat(z)-row[0]
				if z.kind==7 or off.length()>=1.7:continue
				if z.knock.length()<1.5 and not z.has_meta("nest") and z.health>0:
					g.damage(z,70,off.normalized(),false,false,"TRUCK")
					g.sound.warning("rattle",g.flat(z)-p,-9.,.55)
				if is_instance_valid(z):z.knock=off.normalized()*5.
		if s.work[0]<.5 and int(s.t*5.)!=int((s.t-dt)*5.):g.air.puff(g.surface(row[0],1.6),Vector3(-.4,1.5,.1),g.air.SMOKE,.5,1.6,2.4,Color("2f2b29"),.6)
	# Nobody stands inside it.
	var side=(p-row[0]).rotated(row[1])
	if absf(side.x)<1.15 and absf(side.y)<2.5:
		side.x=1.15 if side.x>=0. else -1.15
		g.player.position=g.surface(g.resolve(row[0]+side.rotated(-row[1]),.34))
	if s.run>=0. and int(s.t*.8)!=int((s.t-dt)*.8) and moving:g.sound.warning("rattle",row[0]-p,-14.,.7)
	if g.expedition.phase>3 and s.run>=0.:chase(g,Play.along(s.path,s.run+4.)-row[0],dt)
	g.expedition.evac.s.pos=s.spots[0]
	if s.work[0]<=0.:
		# The run goes on from the wreck.
		g.expedition.evac.s.pos=g.resolve(row[0]+Vector2(2.2,1.4),1.)
		if is_instance_valid(node):node.visible=false
		nodes.beam.visible=false
		finish(g,false)
		g.detonate(row[0],3.2,130,true)
		for i in 4:g.fx_field.kindle(g,row[0]+Vector2.from_angle(i*1.7)*.9,1.3,60.)
	elif s.run>=Play.span(s.path)-.2:
		finish(g,true,s.spots[0])
		if not g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):g.op.team.add(g,0,0,g.resolve(row[0]+Vector2(2.4,1.),.5),110.,"military")

func masts(g,p,dt):
	if g.expedition.phase<4:return
	for i in s.spots.size():
		if s.work[i]>=1.:
			if is_instance_valid(nodes.get("lamp%d"%i)):nodes["lamp%d"%i].light_energy=2.1+.9*sin(s.t*4.+i)
			continue
		if p.distance_to(s.spots[i])>4.6:continue
		var was=s.work[i]
		s.work[i]=minf(1.,was+dt/STAND)
		if int(was*12.)!=int(s.work[i]*12.):
			g.sound.warning("el_hit_shock",s.spots[i]-p,-16.,.9)
			g.particle(g.surface(s.spots[i],1.+2.4*s.work[i]),Vector3(rng.randf_range(-2.,2.),2.6,rng.randf_range(-1.,1.)),.07,"ffe0a0",.7,true)
		if s.work[i]>=1.:
			lamp(g,"lamp%d"%i,s.spots[i],"ffd27a",3.4,12.)
			g.sound.warning("radio",s.spots[i]-p,-3.)
			g.op.threat.noise(s.spots[i],"signal",21.,4.,3.5)
			g.expedition.horde.cooldown=0.
			g.expedition.dirty=true
	if lit()==s.spots.size():finish(g,true)

func lit():return s.work.filter(func(v):return v>=1.).size()

# No light until somebody stands at the machine for a moment. It coughs before
# it stops, so there is time to walk back.
func dark(g,p,dt):
	if g.expedition.phase<4 and s.t<4.:return
	var at=s.spots[0]
	var light=nodes.get("lamp")
	if s.run>0.:
		var was=s.run
		s.run=maxf(0.,s.run-dt)
		s.work[1]+=dt
		var weak=s.run<4. and fmod(s.t,.7)<.28
		g.dark_time=.4 if weak else 0.
		if is_instance_valid(light):
			light.light_color=Color("ffe2ac")
			light.omni_range=13.
			light.light_energy=.4 if weak else 2.6
		if int(was*1.6)!=int(s.run*1.6):
			g.sound.warning("rattle",at-p,-17. if s.run>4. else -9.,.8 if s.run>4. else .5)
			g.air.puff(g.surface(at+Vector2(.6,0),1.7),Vector3(-.3,1.3,.1),g.air.SMOKE,.25,1.,1.8,Color("55504a"),.45)
		if s.work[1]>=LIGHT:
			finish(g,true,at)
			g.dark_time=0.
		elif s.run<=0.:g.sound.play("crush")
		return
	g.dark_time=maxf(g.dark_time,.7)
	if is_instance_valid(light):
		light.light_color=Color("ff4a30")
		light.omni_range=4.4
		light.light_energy=1.6+1.2*sin(s.t*6.)
	if p.distance_to(at)>2.9:
		s.work[0]=maxf(0.,s.work[0]-dt*.2)
		return
	var had=s.work[0]
	s.work[0]+=dt/2.6
	if int(had*5.)!=int(s.work[0]*5.):
		g.sound.warning("rattle",at-p,-8.,.6+.5*s.work[0])
		g.particle(g.surface(at,1.),Vector3(rng.randf_range(-1.5,1.5),2.4,1.),.06,"ffc070",.5,true)
	if s.work[0]>=1.:
		s.work[0]=0.
		s.run=FUEL
		s.step+=1
		g.dark_time=0.
		g.sound.play("start")
		g.expedition.dirty=true

func nests(g,dt):
	var left=0
	for i in s.spots.size():
		if not s.work[i]:continue
		if nest_at(g,s.spots[i]):
			left+=1
			if is_instance_valid(nodes.get("lamp%d"%i)):nodes["lamp%d"%i].light_energy=1.1+.7*sin(s.t*2.6+i*2.)
			continue
		s.work[i]=0
		if is_instance_valid(nodes.get("lamp%d"%i)):nodes["lamp%d"%i].visible=false
		g.fx_field.kindle(g,s.spots[i],1.7,26.)
		g.fx_field.fire(g,s.spots[i],5.)
		g.sound.warning("splat",s.spots[i]-g.flat(g.player),-2.,.7)
		g.expedition.dirty=true
	if left:return
	# Nothing breeds any more: whoever was fast meets a smaller wave.
	var h=g.expedition.horde
	h.total=mini(h.total,maxi(h.issued,roundi(h.total*.75)))
	h.quota=maxi(h.total-4,1)
	finish(g,true)

func nearest(g,p):
	var best=null
	for i in s.spots.size():
		if s.kind=="nest" and not s.work[i] or s.kind=="masts" and s.work[i]>=1.:continue
		if best==null or s.spots[i].distance_to(p)<best.distance_to(p):best=s.spots[i]
	return best

# The Alpha comes early, runs when it is hurt and has to be found again.
func hunt(g,p,dt):
	var ex=g.expedition
	if ex.phase!=ex.Phase.BOSS_ENCOUNTER:return
	var z=prey(g)
	if z==null:return
	# The rest of the wave arrives during the hunt.
	if ex.horde.issued<ex.horde.total and g.enemies.size()<8+g.room*2:ex.horde.wave(g,dt,true,false)
	var at=g.flat(z)
	var a=z.get_meta("alpha_state")
	match s.mode:
		"fight":
			if s.step>=FLIGHTS.size() or z.health>z.vitality*FLIGHTS[s.step] or a.cast:return
			s.step+=1
			var line=escape(g,at,p)
			if line.is_empty():return
			s.path=line
			s.run=0.
			s.drip=0.
			s.mode="run"
			s.wait=16.
			g.sound.warning("howl",at-p,-1.,.8)
			ex.dirty=true
		"run":
			z.set_meta("ability",maxf(1.6,z.get_meta("ability",0.)))
			s.wait-=dt
			var here=progress(at)
			if here>=s.drip:
				s.drip=here+1.3
				g.stain(at+Vector2(rng.randf_range(-.3,.3),0),rng.randf_range(.3,.62),BLOOD if g.blood else "5d5348",80.)
			if s.run>=Play.span(s.path)-.6 or s.wait<=0.:
				s.mode="lair"
				s.wait=45.
				s.hp=z.health
				s.heal=z.vitality*.12
				ex.dirty=true
		"lair":
			z.set_meta("ability",maxf(1.,z.get_meta("ability",0.)))
			s.wait-=dt
			# It licks its wounds until somebody comes.
			if s.heal>0.:
				var more=z.vitality*.008*dt
				z.health+=more
				s.hp+=more
				s.heal-=more
			if int(s.t*.5)!=int((s.t-dt)*.5):g.sound.warning("voice_mutant",at-p,-8.-.2*at.distance_to(p),.6)
			if p.distance_to(at)<10.5 or z.health<s.hp-1 or s.wait<=0.:
				s.mode="fight"
				g.sound.warning("howl",at-p,-2.)
				for i in 2+g.room:reinforce(g)

func prey(g):
	for z in g.enemies:
		if z.kind==7 and z.health>0 and not z.has_meta("incursion") and z.has_meta("alpha_state"):return z
	return null

func escape(g,at,p):
	g.recent_flow(p)
	var away=p.direction_to(at).angle()
	for turn in [0.,.5,-.5,1.,-1.,1.5,-1.5,2.1,-2.1]:
		var q=g.resolve(at+Vector2.from_angle(away+turn)*30.,.9)
		if q.distance_to(p)>42. or q.distance_to(at)<19. or not g.flow.has(g.nav_cell(q)):continue
		var line=Play.trail(g,at,q,46.)
		if Play.span(line)>=19.:return line
	return []

# main.gd asks where a fleeing Alpha runs. Null while it fights as usual.
func flee(g,z,p,dt):
	if s.kind!="hunt" or s.done or z.has_meta("incursion") or s.mode not in ["run","lair"]:return null
	if s.mode=="lair":return Vector2.ZERO
	var full=Play.span(s.path)
	while s.run<full and Play.along(s.path,s.run).distance_to(p)<1.1:s.run+=.35
	s.run+=dt*1.2
	return p.direction_to(Play.along(s.path,s.run))

# The walls hold for a while, then give way one after another.
func siege(g,p,dt):
	var b=house(g)
	var t=b[4]
	if g.expedition.phase<4:return
	if not t.intact or lost(t)>3:
		finish(g,true)
		return
	if not indoors(g,p):return
	s.work[0]+=dt
	if s.step<BREAKS.size():
		var left=BREAKS[s.step]-s.work[0]
		if left<3.2:
			var k=weak(t)
			if k<0:s.step=BREAKS.size()
			else:
				var at=t.bounds[k][0]
				var out=b[0].direction_to(at)
				if int(left*2.2)!=int((left+dt)*2.2):
					g.sound.warning("knock",at-p,-3.,.7)
					g.air.puff(g.surface(at+out*.3,1.2),Vector3(0,.5,0),g.air.SMOKE,.3,1.,1.2,Color("b7a78c"),.5)
				if left<=0.:
					s.step+=1
					g.arena.wreckage.hit(g,t,k,at,400.,-out)
					g.sound.warning("wreck",at-p,-2.)
					chase(g,-out,99.)
					for i in 2:
						if g.expedition.phase==4:g.op.threat.spawn(g,g.resolve(at+out*(2.6+i),.5),1,false,-1,-1,"event")
					g.expedition.dirty=true
	if s.work[0]>=INSIDE:finish(g,true)

# The next wall to go: never the third bay from collapse, never twice the same.
func weak(t):
	if lost(t)>=3:return -1
	var bays=load("res://old/wreckage.gd").BAYS
	for i in bays.size():
		var k=bays[(i*3+s.step*2+s.house)%bays.size()][0]
		if k<t.hp.size() and t.hp[k]>0.:return k
	return -1

# Five packs, each from another side, and an uneasy silence in between.
func hounds(g,dt):
	var h=g.expedition.horde
	if g.expedition.phase<4:return
	var due=ceili(h.total*(s.step+1.)/PACKS)
	if h.issued>=due and s.step<PACKS:
		if s.mode!="quiet":
			s.mode="quiet"
			s.wait=0.
		s.wait+=dt
		var near=g.enemies.filter(func(z):return z.health>0 and z.has_meta("assault")).size()
		if s.wait<3. or near>2 and s.wait<16.:return
		s.step+=1
		s.mode=""
		if s.step>=PACKS:
			finish(g,true)
			return
		h.choose(g)
		h.warning=0.
		h.cooldown=2.4
		if h.lane>=0:g.sound.warning("howl",h.entry(h.lane)-g.flat(g.player),0.,1.25)
		g.expedition.dirty=true

# ---- what expedition.gd, horde.gd, tactics.gd and the HUD ask -----------------
# Nobody new comes while a pack is due, or before the next mast is lit.
func quiet(g):
	if not live():return false
	var h=g.expedition.horde
	match s.kind:
		"hounds":return s.mode=="quiet"
		"masts":return h.issued>=ceili(h.total*(.25+.6*lit()/s.spots.size()))
		"hunt":return false
	return h.issued>=h.total*PUSH

func early(g):
	var ex=g.expedition
	return s.kind=="hunt" and not s.done and ex.battle>=ex.PREP+14. and ex.horde.issued>=ex.horde.total*.3

func leader(g):
	if not live() or s.kind!="hounds":return -1
	return HOUND if g.expedition.horde.issued%6 else -1

# Where the next of the wave comes from, when not from the road.
func source(g):
	if not live():return null
	var p=g.flat(g.player)
	if s.kind in ["front","truck"]:
		# Some stand in the way already.
		if rng.randf()>.24:return null
		var on=Play.along(s.path,progress(p)+rng.randf_range(21.,27.))
		on=g.resolve(on+Vector2.from_angle(rng.randf()*TAU)*3.,.6)
		return on if g.expedition.horde.fair(g,on) and g.expedition.horde.open(g,on) else null
	if s.kind!="nest":return null
	var list=range(s.spots.size()).filter(func(i):return s.work[i] and s.spots[i].distance_to(p)>4. and s.spots[i].distance_to(p)<38.)
	if not list:return null
	var at=s.spots[list[rng.randi_range(0,list.size()-1)]]
	var q=g.resolve(at+Vector2.from_angle(rng.randf()*TAU)*1.7,.5)
	return q if g.flow.has(g.nav_cell(q)) else null

func bait():
	return truck()[0] if live() and s.kind=="truck" and s.run>=0. else null

# One line, a share of the work and where to look. Null keeps the usual panel.
func line(g):
	if not live():return null
	var p=g.flat(g.player)
	var out={"text":LINES[s.kind],"time":0.,"share":0.,"marks":[]}
	match s.kind:
		"front":
			var full=Play.span(s.path)
			var here=s.get("far",0.)
			out.share=here/full
			out.marks=[s.spots[0] if p.distance_to(s.spots[0])<24. else Play.along(s.path,here+17.)]
		"truck":
			out.share=clampf(s.run/Play.span(s.path),0.,1.)
			var at=truck()[0]
			out.marks=[at] if p.distance_to(at)>7. else [Play.along(s.path,maxf(0.,s.run)+15.)]
			out.hurt=s.work[0]
		"masts":
			out.share=s.work.reduce(func(a,b):return a+b)/s.work.size()
			for i in s.spots.size():
				if s.work[i]<1.:out.marks.append(s.spots[i])
		"dark":
			if s.run>0.:
				out.text="KEEP IT RUNNING"
				out.time=maxf(0.,LIGHT-s.work[1])
			out.share=s.work[1]/LIGHT
			if s.run<5.:out.marks=[s.spots[0]]
		"nest":
			out.share=1.-s.work.reduce(func(a,b):return a+b)/float(s.work.size())
			for i in s.spots.size():
				if s.work[i]:out.marks.append(s.spots[i])
		"hunt":
			if s.mode in ["run","lair"]:
				out.text="FOLLOW THE BLOOD"
				# Only the next stretch of the trail, never the beast itself.
				out.marks=[Play.along(s.path,progress(p)+9.)]
			elif g.expedition.phase<5:out.text="THE ALPHA COMES EARLY"
			var z=prey(g)
			if z:out.share=1.-float(z.health)/z.vitality
		"siege":
			var inside=indoors(g,p)
			if inside:
				out.text="HOLD THE HOUSE"
				out.time=maxf(0.,INSIDE-s.work[0])
			else:out.marks=[house(g)[0]]
			out.share=s.work[0]/INSIDE
		"hounds":out.share=float(g.expedition.horde.issued)/g.expedition.horde.total
	return out

# Where somebody who plays along would go now. The bots walk there.
func aim(g):
	if not live():return null
	var p=g.flat(g.player)
	match s.kind:
		"front":return Play.along(s.path,progress(p)+8.) if p.distance_to(s.spots[0])>9. else s.spots[0]
		"truck":return truck()[0]+Vector2(1.6,1.2)
		"masts":return nearest(g,p)
		"dark":return s.spots[0]+Vector2(1.,1.2) if s.run<7. else null
		"nest":
			var at=nearest(g,p)
			return at+at.direction_to(p)*4. if at!=null else null
		"siege":return house(g)[0]
		"hunt":
			if s.mode in ["run","lair"]:
				var z=prey(g)
				return Play.along(s.path,progress(p)+7.) if z else null
	return null

func pack():return s.duplicate(true)
func restore(g,data):
	s=data.duplicate(true) if data else {"kind":HOLD}
	nodes={}
	rng.seed=g.run_seed*13+g.room
	if live():show(g)
