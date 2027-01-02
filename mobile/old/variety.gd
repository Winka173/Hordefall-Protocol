extends RefCounted
# Keeps finished content in circulation: which help flies in when nobody picks
# it, which model a class builds or raises, and which calls Endless may draw.
# Nothing here has a button. Everything follows the gun, the health and the seed.
const Play=preload("res://old/encounters.gd")
# Support ids, or 100 + a vehicle of reinforcement.gd. Tried in turn, so a road
# that is blocked only means that something else comes.
const ROTA=[0,100,1,6,12,2,114,14,101,9,104,13,110,15,102,10]
const AID=[5,108,103]
const VEHICLE=100
# Shape of the gun (bounce, spread, pierce, explode, split), else its element.
const SHAPED=[[2,6,7,3,1],[3,4,2,7,12]]
const TINTED=[[4,2,5,6],[5,3,6,4]]
const RISEN=[1,4,2,3]
const SQUAD=[0,1,3,7,4,2,9,6,8,5]
# Machines that come because something is wrong, not because of the gun. The
# numbers are places in the tables of squad.gd, shared by turrets and drones
# except for the last three.
const SHIELD=8
const REPAIR=9
const MEDIC=10
const PUSH=11      # turret
const SCOUT=11     # drone
const CARRIER=13   # drone
const STAY=18.   # seconds the lasting drone keeps such a body
const REST=45.   # seconds between two visits of the scout in a dark region
const BARE=30.   # seconds a lost armor plate counts as a reason

# ---------------------------------------------------------------- help
# Called while the player holds a station and the radio has a call left.
static func help(g):
	var o=g.op
	var s=o.s
	if g.state!="play" or o.military.busy(g):return
	if s.support>0:
		# What an event promised comes first, once.
		o.request_support(g)
		s.support=0
		if s.cool<=0.:s.cool=1.
		return
	var hurt=g.player.health<g.max_health()*.45
	var rows=AID.duplicate() if hurt else []
	# Every other answer to trouble is a turret made for it.
	var want=need(g,0)
	if int(s.support_count)%2==1 and want>=0 and fresh(g,0,want):rows.push_front(6)
	if not hurt and g.armor<1 and int(s.support_count)%3==1:rows.append(8)
	var first=(int(g.run_seed)+int(s.support_count)*5)%ROTA.size()
	for i in ROTA.size():rows.append(ROTA[(first+i)%ROTA.size()])
	var pause=6. if o.build.perk("radio") else 9.
	for id in rows:
		if id>=VEHICLE:
			if not o.military.deploy(g,id-VEHICLE):continue
			s.support_count+=1
		elif id>11:
			# The crew sets its own pause when it finds a road.
			if not o.auxiliary.launch(g,id-12):continue
			s.support_count+=1
			o.discover(g,"support",id)
		else:o.support(g,id)
		s.calls-=1
		s.cool=maxf(s.cool,pause)
		return
	s.cool=3.

# ---------------------------------------------------------------- companions
# 0 turrets, 1 drones, 2 soldiers, 3 minions. `z` is the body that rises.
static func kind(g,family,z=null):
	var b=g.op.build
	if not g.bag.on or b.s.subtype>0:return b.s.subtype%g.op.team.NAMES[family].size()
	var m=g.mix
	match family:
		0,1:
			if m.form>=0:return SHAPED[family][m.form]
			return TINTED[family][m.core] if m.core>=0 else 0
		2:return SQUAD[(int(g.run_seed)+int(g.run_time_total/20.))%SQUAD.size()]
		3:
			if z and z.has_meta("elite"):return 5
			if not z and m.form==1:return 6
			var el=m.calling.mark(g,z) if z else m.core
			return RISEN[el] if el>=0 else 0
	return 0

# What anybody can see is wrong: a low red bar, claws all around, a broken
# plate, friends that smoke, fog, or more bodies than one can count. -1 when
# all is well. With `slack` a reason holds a little longer than it needs to begin.
static func need(g,family,slack=false):
	if not g.bag.on or g.op.build.s.subtype>0 or family>1:return -1
	if g.player.health<g.max_health()*(.75 if slack else .42):return MEDIC
	if family==0 and crowd(g,3.3)>=(2 if slack else 4):return PUSH
	if g.armor<1 and g.op.team.bare>g.run_time_total:return SHIELD
	if worn(g)>=(1 if slack else 2):return REPAIR
	if family==1:
		if g.dark_time>0. or g.op.weather.sight<.85:return SCOUT
		if crowd(g,12.)>=(9 if slack else 15):return CARRIER
	return -1

static func crowd(g,r):
	var p=g.flat(g.player)
	var n=0
	for z in g.enemies:n+=int(z.health>0 and z.visible and p.distance_squared_to(g.flat(z))<r*r)
	return n

# Friends of any kind that lost a good part of their health.
static func worn(g):
	var n=0
	for u in g.op.team.units:n+=int(u.hp>0 and u.owner!="front" and u.hp<u.maxhp*.7)
	return n

# One helper of a kind at a time.
static func fresh(g,family,id):
	return not g.op.team.units.any(func(u):return u.family==family and u.id==id and u.hp>0)

# The next machine somebody sets up: the helper that is missing, else the gun's own.
static func pick(g,family):
	var id=need(g,family)
	return id if id>=0 and fresh(g,family,id) else kind(g,family)

# The drone that stays with its operator is rebuilt when the gun gets new parts,
# and for a while when it is needed for something else.
static func tick(g):
	if not g.bag.on:return
	var t=g.op.team
	if g.armor<t.plates and g.armor<1:t.bare=g.run_time_total+BARE
	t.plates=g.armor
	if g.op.build.job!=2 or int(g.run_time_total)==int(g.run_time_total-g.op.dt):return
	for u in t.units:
		if u.owner=="class" and u.family==1 and u.life<0. and u.hp>0:
			var want=mood(g,t)
			if want<0:want=kind(g,1)
			if u.id!=want:t.refit_drone(g,want)
			return

static func mood(g,t):
	var now=g.run_time_total
	var must=need(g,1)
	# A dying player does not wait until the drone is done with something else.
	var urgent=must==MEDIC and t.mood>=0 and t.mood!=MEDIC and now>t.mood_since+5.
	if not urgent:
		if t.mood>=0 and (now<t.mood_since+STAY or (t.mood!=SCOUT and need(g,1,true)==t.mood)):return t.mood
		if t.mood<0 and now<t.mood_since+8.:return -1
	if must>=0 and must!=t.mood and not fresh(g,1,must):must=-1
	# The dark lasts a whole region: the scout only looks in now and then, so that
	# the drone the gun asks for is the one seen most.
	if must==SCOUT and (t.mood==SCOUT or now<t.scouted+REST):must=-1
	if t.mood==SCOUT and must!=SCOUT:t.scouted=now
	if must!=t.mood:t.mood_since=now
	t.mood=must
	return must

# ---------------------------------------------------------------- Endless
# The regions draw one event each from a short list. Endless has the time for
# the others: big offensives, hunted Alphas and rare calls from tier 3 on.
static func calls(g):
	var s=g.op.s
	var alone=g.op.Rules.active(s,g.op.Rules.ISOLATED)
	var out=[]
	for id in Play.PLAN.size():
		if Play.PLAN[id][1]==Play.DEAL or alone and id in Play.AIR:continue
		if s.tier<3 and (id in Play.HEAVY or id in Play.RARE):continue
		out.append(id)
	return out
