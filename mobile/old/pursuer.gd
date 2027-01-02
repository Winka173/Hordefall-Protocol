extends RefCounted
# The one that follows. From the third region on a single infected hunts the
# player: it calls from far off, circles at the edge of the picture, cuts and
# leaves. Badly hurt it runs, comes back later with more iron on it and pays a
# rare part when it finally dies. No name, no bar, no text: a dragging blade,
# crows and what it left on the road announce it. State lives in op.s.hunter.
const Rig=preload("res://old/pursuer_rig.gd")
const Play=preload("res://old/encounters.gd")
const Horde=preload("res://old/horde.gd")
const Rags=preload("res://old/rags.gd")
const ID=2001
const ROOM=2
const SIGNS=8.
const LIFE=.2       # share of an Alpha's health
const KEEP=[.5,.42] # health at which the first and the second visit end
var z=null
var fresh=0.
var steps=0.
var side=1.
var bit=false
var rng=RandomNumberGenerator.new()

func setup(g):
	rng.seed=g.run_seed*29+g.room*173+7
	z=null
	fresh=0.
	steps=0.

func book(g):
	var s=g.op.s
	if not s.has("hunter"):s.hunter={"room":-1,"form":0,"visits":0,"state":"away","t":0.,"at":Vector2.ZERO,"dead":false}
	if s.hunter.room!=g.room:s.hunter.merge({"room":g.room,"visits":0,"state":"away","t":rng.randf_range(32.,46.) if g.room==ROOM else rng.randf_range(24.,38.),"at":Vector2.ZERO},true)
	return s.hunter

func near(g):return g.room>=ROOM and g.op.s.has("hunter") and g.op.s.hunter.room==g.room and g.op.s.hunter.state!="away"

func body(g):
	if is_instance_valid(z) and z.health>0 and z in g.enemies:return z
	z=null
	for e in g.enemies:
		if e.health>0 and e.get_meta("den",-1)==ID:z=e
	return z

func go(h,state,t=0.):
	h.state=state
	h.t=t

func tick(g,dt,me):
	if g.room<ROOM:return
	var h=book(g)
	if h.dead:return
	var search=g.expedition.phase<=2
	var omens=g.feel.haunt.omens
	match h.state:
		"away":
			if not search or h.visits>=(2 if g.room==ROOM else 3) or omens.peak:return
			h.t-=dt*(1. if omens.tension<.5 else .4)
			if h.t<=0. and not omens.live and not g.convoy.driving:
				var p=omens.ground(g,18.,25.,true)
				if p==null:h.t=4.
				else:
					h.at=p
					go(h,"sign")
			return
		"sign":
			if not search:return go(h,"away",30.)
			sign_of(g,h,dt,me)
			return
	if body(g)==null:
		# Lost to a fall of masonry or an old save: it will be back.
		h.visits+=1
		return go(h,"away",30.)
	if not z.has_meta("dressed"):Rig.dress(z,h.form)
	hunt(g,h,dt,me,search)

# Eight seconds of warning: a call, crows, something dragged over stone.
func sign_of(g,h,dt,me):
	var was=h.t
	h.t+=dt
	var off=h.at-me
	var at=func(when):return was<=when and h.t>when
	if at.call(0.):
		g.sound.warning("voice_mutant",off,-5.,.5)
		g.feel.haunt.omens.settle_birds(g,h.at,6)
		var ahead=g.feel.haunt.omens.ground(g,6.,10.,false,me.direction_to(h.at))
		if ahead!=null:
			# Its last meal, and the way it went.
			Rags.carcass(g,ahead,rng.randf()*TAU)
			var way=ahead.direction_to(h.at)
			for i in 7:g.stain(ahead+way*(.8+.85*i)+way.orthogonal()*.25*sin(i*1.7),.36-.03*i,"4d1512",60.)
	if at.call(2.6):g.sound.warning("scrape",off,-9.,.55)
	if at.call(3.4):
		for row in g.feel.haunt.omens.birds.duplicate():
			if row.p.distance_to(h.at)<1.:g.feel.haunt.omens.scare(g,row,h.at)
	if at.call(5.):g.sound.warning("scrape",off,-6.,.62)
	if at.call(6.4):g.sound.warning("voice_mutant",off,-4.,.6)
	if h.t<SIGNS:return
	enter(g,h)

func enter(g,h):
	var p=h.at
	if Horde.seen(g,p) or p.distance_to(g.flat(g.player))>30. or not g.feel.haunt.omens.vacant(g,p):p=g.feel.haunt.omens.ground(g,15.,22.,true)
	if p==null:
		h.t=SIGNS-1.
		return
	var t=g.op.threat
	g.spawn(3,p,0,true)
	z=g.enemies.back()
	var base=(870+g.room*470)*(1.+g.op.s.danger*.058)*t.TOUGH_ALPHA[clampi(g.room,0,3)]
	z.health=roundi(base*LIFE*(1.+.3*h.form))
	z.vitality=z.health
	z.shield=[0.,110.,190.][mini(2,h.form)]
	z.stride=1.14+.06*h.form
	z.set_meta("type_id",17)
	z.set_meta("weight",5)
	z.set_meta("reinforcement","event")
	z.set_meta("ability",99999.)
	z.set_meta("den",ID)
	Rig.dress(z,h.form)
	side=1. if rng.randf()<.5 else -1.
	go(h,"stalk")
	g.expedition.dirty=true

func hunt(g,h,dt,me,search):
	var p=g.flat(z)
	var dist=p.distance_to(me)
	h.t+=dt
	drag(g,p,me,dt,h.state)
	Rig.pose(z,h.state,g.run_time)
	var last=h.form>=KEEP.size() or g.room>=3 and h.visits>=2
	if h.state!="flee" and (not search or not last and z.health<z.vitality*KEEP[mini(h.form,1)]):
		if search:
			g.sound.warning("voice_mutant",p-me,-2.,.78)
			g.burst(p,.3)
			h.form=mini(2,h.form+1)
		return go(h,"flee")
	match h.state:
		"stalk":
			if h.t>6.5 or z.health<z.vitality*.94 or g.player.health<g.max_health()*.45 and h.t>2.:
				g.sound.warning("voice_mutant",p-me,-4.,.66)
				go(h,"rush")
		"rush":
			z.set_meta("haste",.2)
			# One cut, then away again.
			if z.swipe>.2 and dist<2.2:
				g.op.s.wound=maxf(g.op.s.wound,1.9)
				g.op.s.wound_owner=g.attack_id(z)
				go(h,"back")
			elif h.t>9.:go(h,"stalk")
		"back":
			z.set_meta("haste",.2)
			if h.t>1.7:
				side=-side
				go(h,"stalk",3.2)
		"flee":
			z.set_meta("haste",.3)
			if floori(h.t/.3)>floori((h.t-dt)/.3):g.stain(p,.22,"4d1512",24.)
			if dist>13. and not Horde.seen(g,p) or h.t>11.:
				g.enemies.erase(z)
				z.queue_free()
				z=null
				h.visits+=1
				go(h,"away",rng.randf_range(38.,52.))
				g.expedition.dirty=true

# The blade on the road is its step. Heard before it is seen.
func drag(g,p,me,dt,state):
	steps-=dt
	if steps>0.:return
	steps={"stalk":1.25,"rush":.55}.get(state,.7)
	var gap=p.distance_to(me)
	g.sound.warning("scrape",p-me,-10.-.5*gap,rng.randf_range(.62,.74))
	var back=p.direction_to(me)*-.5
	for i in (1 if g.reduced else 3):g.particle(g.surface(p+back,.1),g.world(back.rotated(rng.randf_range(-.7,.7))*3.,rng.randf_range(.8,2.)),.035,"ffd28a",.35,true)

func path(g,p,me):
	var cell=g.nav_cell(p)
	if g.flow.has(cell) and g.flow[cell]!=cell and p.distance_to(me)>2.:return p.direction_to(g.nav_point(g.flow[cell]))
	return p.direction_to(me)

func steer(g,e,p,dist):
	if e.get_meta("den",-1)!=ID:return null
	var h=book(g)
	var me=g.flat(g.player)
	match h.state:
		"stalk":
			# Around the hero, never in front of the barrel for long.
			var out=me.direction_to(p)
			if dist>11.5:return path(g,p,me)
			var way=out.orthogonal()*side+out*clampf((8.6-dist)*.5,-1.,1.)
			if g.aim.dot(out)>.93:
				way=out.orthogonal()*(1. if g.aim.cross(out)>=0. else -1.)+out*.3
				e.set_meta("haste",.2)
			way=way.normalized()
			if g.shot_limit(p,way,1.6)<1.4 or not g.flow.has(g.nav_cell(p+way*1.4)):
				side=-side
				return path(g,p,me) if dist>5. else Play.flee(g,p,me,e)
			return way
		"back","flee":return Play.flee(g,p,me,e)
	return path(g,p,me)

func fallen(g,e):
	if e.get_meta("den",-1)!=ID:return
	var h=book(g)
	h.dead=true
	h.state="away"
	z=null
	var p=g.flat(e)
	var b=g.bag
	var gold=g.room>=3
	var pool=(range(30,36) if gold else [9,11,20,21,29]).filter(func(i):return i not in b.s.found)
	if not pool:pool=range(30,36) if gold else [9,11,20,21,29]
	b.spill(g,p,"item",pool[rng.randi_range(0,pool.size()-1)])
	b.spill(g,p+Vector2(.9,.5),"scrap",0,12)
	b.spill(g,p+Vector2(-.8,.6),"scrap",0,12)
	b.spill(g,p+Vector2(.1,-.9),"plate")
	g.feel.stop(g,.1)
	g.feel.buzz(g,"alpha")
	g.sound.warning("voice_mutant",p-g.flat(g.player),0.,.42)
	g.expedition.dirty=true
