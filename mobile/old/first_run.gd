extends RefCounted
# The first minutes of the first run of a profile. Nobody explains anything: one
# slow body stands in the way, one beast shows where it will charge, one drum
# stands among the hungry, one coil lies in front of a wet crowd. Each scene ends
# when it is dealt with, when its time is up or when the player has walked away.
const Rhythm=preload("res://old/rhythm.gd")
const TAG=-700          # meta "objective" of a scene's infected, minus the scene
const LIMIT=[15.,20.,30.,34.]
const PAUSE=[1.,2.4,3.,3.]
const LEAVE=34.
const COIL=5
const TENDON=8
const CHARGER=12
const HOLD=95.          # no newcomers and no omens before this second
const DONE=4

static func book(g):return g.op.s.get("first",{})
static func live(g):
	var b=book(g)
	return not b.is_empty() and b.step<DONE and g.room==0 and g.expedition.phase<=2 and g.expedition.explored<HOLD+40.
static func hold(g):return live(g) and g.expedition.explored<HOLD

func begin(g):
	if g.room!=0 or not g.op.enabled or not g.bag.on or g.op.s.endless or g.drill.profile or g.arena.region<0:return false
	if g.preview and not Rhythm.always or not Rhythm.novice(g):return false
	g.op.s.first={"step":0,"wait":PAUSE[0],"on":false,"t":0.,"at":Vector2.ZERO,"pool":Vector2.INF,"drum":Vector2.INF,"seen":false}
	# The scenes hand out the element. The first form comes on somebody's back.
	g.bag.s.plan=g.bag.s.plan.filter(func(r):return r[1]!=28.)
	g.bag.s.plan.push_front(["time",72.,TENDON])
	return true

# Drums and puddles of a scene are not part of the map.
func restore(g):
	var b=book(g)
	if b.is_empty() or g.room!=0:return
	if b.drum!=Vector2.INF and not g.arena.wreckage.broken_drums.any(func(q):return q.distance_to(b.drum)<.1) and not g.arena.barrels.any(func(v):return v[0].distance_to(b.drum)<.1):g.arena.drum(b.drum)
	if b.pool!=Vector2.INF:g.op.front.water(g,b.pool)

func tick(g,dt):
	if not live(g):
		rescue(g)
		return
	var b=book(g)
	var me=g.flat(g.player)
	if not b.on:
		b.wait-=dt
		if b.wait>0. or g.convoy.driving:return
		b.t=0.
		b.on=scene(g,b,me)
		if not b.on:b.wait=1.5
		return
	b.t+=dt
	var left=crew(g,b.step)
	if b.step==1:
		# The first charge of a life is announced longer than any other.
		for z in left:
			if z.primed and not b.seen:
				b.seen=true
				z.variant_timer=1.25
				g.sound.warning("howl",g.flat(z)-me,-5.,1.3)
	if left and b.t<LIMIT[b.step] and me.distance_to(b.at)<LEAVE:return
	if not left:g.bag.spill(g,b.at if b.step>1 else me+Vector2(1.2,0),"scrap",0,3)
	b.step+=1
	b.on=false
	b.wait=PAUSE[b.step] if b.step<DONE else 0.
	g.expedition.dirty=true

# Whoever ran past the coil still gets an element in the first region.
func rescue(g):
	var b=book(g)
	if b.is_empty() or b.get("over",false):return
	b.over=true
	if g.room!=0 or g.bag.has("core") or g.bag.s.ground.any(func(r):return r.kind=="item" and g.bag.ITEMS[r.id][0]=="core") or g.bag.s.plan.any(func(r):return g.bag.ITEMS[r[2]][0]=="core"):return
	g.bag.s.plan.push_front(["time",0.,COIL])

func crew(g,step):
	return g.enemies.filter(func(z):return z.health>0 and z.get_meta("objective",0)==TAG-step)

func heading(g,me):
	if g.walking.length()>.3:return g.walking.normalized()
	# Not moving yet: towards the nearest door.
	var best=null
	for spot in g.story.spots:
		if not spot.get("done",false) and spot.pos.distance_to(me)>6. and (best==null or spot.pos.distance_to(me)<best.distance_to(me)):best=spot.pos
	return me.direction_to(best) if best!=null else g.aim.normalized()

# Open ground ahead. Unseen, so that nothing appears before the player's eyes.
func ahead(g,me,near,far,clear,unseen=true):
	var way=heading(g,me)
	g.recent_flow(me)
	for i in 48:
		var turn=[0.,.35,-.35,.7,-.7,1.1,-1.1,1.6,-1.6,2.3,-2.3,3.1][i%12]
		var p=me+way.rotated(turn)*lerpf(near,far,(i/12)/3.)
		if not g.flow.has(g.nav_cell(p)) or not g.resolve(p,clear).is_equal_approx(p):continue
		if unseen and g.expedition.horde.seen(g,p):continue
		if g.arena.barrels.any(func(v):return v[0].distance_to(p)<1.6):continue
		return p
	return null

# So far in front of a place, on the way one really walks to it.
func before(g,p,d):
	var cell=g.nav_cell(p)
	while d>0. and g.flow.has(cell) and g.flow[cell]!=cell:
		d-=g.nav_point(cell).distance_to(g.nav_point(g.flow[cell]))
		cell=g.flow[cell]
	return g.nav_point(cell)

func body(g,step,id,p):
	if not g.op.threat.spawn(g,p,0,false,id,-1,"event"):return null
	var z=g.enemies.back()
	z.set_meta("objective",TAG-step)
	return z

func ring(g,step,p,n,r,habit):
	for i in n:
		var q=g.resolve(p+Vector2.from_angle(i*TAU/n+.4)*r*(1.+.18*(i%2)),.4)
		var z=body(g,step,[0,3,0,1,0][i%5],q)
		if z:
			z.health=roundi(z.health*.7)
			z.vitality=z.health
			g.feel.haunt.lull(g,z,habit,q,atan2((p-q).x,(p-q).y))

func scene(g,b,me):
	var p
	match b.step:
		0:
			p=ahead(g,me,7.5,9.5,.6,false)
			if p==null:return false
			var z=body(g,0,0,p)
			if z:z.stride*=.5
		1:
			p=ahead(g,me,18.,22.,.7)
			if p==null:return false
			var z=body(g,1,CHARGER,p)
			if z:
				# It has to live long enough to show its charge.
				z.health*=3.
				z.vitality=z.health
				z.variant_timer=.2
				g.sound.warning("voice_mutant",p-me,-7.,1.2)
		2:
			p=drum(g,me)
			if p==null:
				p=ahead(g,me,17.5,24.,1.6)
				if p==null:return false
				g.arena.drum(p)
				b.drum=p
			ring(g,2,p,5,1.7,"eat")
		3:
			if g.bag.has("core"):
				b.t=LIMIT[3]
				b.at=me
				return true
			p=ahead(g,me,20.,27.,1.6)
			if p==null:return false
			b.pool=p
			g.op.front.water(g,p)
			ring(g,3,p,6,1.8,"stand")
			g.bag.spill(g,before(g,p,6.5),"item",COIL)
	b.at=p
	b.seen=false
	return true

# A drum of the map, if one stands ready within reach.
func drum(g,me):
	var way=heading(g,me)
	var best=null
	for v in g.arena.barrels:
		var d=v[0].distance_to(me)
		if d<14. or d>27. or me.direction_to(v[0]).dot(way)<.1 or g.expedition.horde.seen(g,v[0]):continue
		if not g.flow.has(g.nav_cell(v[0]+v[0].direction_to(me)*1.7)):continue
		if best==null or d<best.distance_to(me):best=v[0]
	return best
