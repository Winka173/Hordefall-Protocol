extends RefCounted
# Keeps finished content in circulation: which help flies in when nobody picks
# it, which model a class builds or raises, and which calls Endless may draw.
# Nothing here has a button. Everything follows the gun, the health and the seed.
const Play=preload("res://encounters.gd")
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

# The drone that stays with its operator is rebuilt when the gun gets new parts.
static func tick(g):
	if not g.bag.on or g.op.build.job!=2 or int(g.run_time_total)==int(g.run_time_total-g.op.dt):return
	var want=kind(g,1)
	for u in g.op.team.units:
		if u.owner=="class" and u.family==1 and u.life<0. and u.hp>0 and u.id!=want:
			g.op.team.refit_drone(g,want)
			return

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
