extends "operation.gd"
# One complete expedition per process, played by a fixed script. Every value
# comes from the environment so runs can be spread over several processes.
#   QA_JOB 0..15, QA_BATTLE_SEED, QA_DANGER 0..10, QA_BRANCH A or B
#   QA_STYLE stand | orbit | kite | human | scout, QA_EXPLORE=1 waits for forced extraction
# scout loots reachable buildings and answers radio calls before extracting.
# It then fights like human: slower steps, a target chosen every .35 s, and
# marked ground left after a .3 s reaction. orbit ignores every warning.
# Prints one TRIAL line of JSON. It measures; it does not judge balance.
const SQUAD=["TURRET","DRONE","INFANTRY","MINION"]
func option(key,fallback):
	return OS.get_environment(key) if OS.get_environment(key)!="" else str(fallback)

func shares():
	var out=[0,0]
	for key in g.op.s.sources:out[int(key in SQUAD)]+=g.op.s.sources[key][0]
	return out

# The flow field is rooted at the player. Follow it backwards from a goal.
var via=null
var careful=false        # step by step along the grid, for whoever got stuck
func path(goal):
	var c=g.nav_cell(goal)
	if not g.flow.has(c):
		for r in range(1,4):
			for d in g.NEIGHBORS:
				if g.flow.has(c+d*r):
					c+=d*r
					break
			if g.flow.has(c):break
	if not g.flow.has(c):
		# Beyond the flow window one follows the road, as the arrow suggests.
		if not g.arena.area:return null
		# One mark is kept until it is reached: choosing anew at every step can
		# send the script to and fro between two of them.
		var here=g.flat(g.player)
		if via==null or via[0].distance_to(goal)>3. or here.distance_to(g.nav_point(via[1]))<4. or not g.flow.has(via[1]):
			via=null
			for q in g.arena.area.way(here,goal):
				var cell=g.nav_cell(g.resolve(q,.5))
				if g.flow.has(cell) and here.distance_to(q)>4.:via=[goal,cell]
			if via==null:
				# No road here: the farthest ground on the straight line.
				for i in range(1,80):
					var cell=g.nav_cell(g.resolve(goal.move_toward(here,i*2.),.5))
					if g.flow.has(cell):
						via=[goal,cell]
						break
		if via==null:return null
		c=via[1]
	var chain=[c]
	while g.flow[c]!=c:
		c=g.flow[c]
		chain.append(c)
	if chain.size()<4:return goal
	# Head for the farthest node in plain sight. Cutting a corner blindly can
	# leave the script walking back and forth against it.
	var here=g.flat(g.player)
	for n in [7,5,4,3]:
		if chain.size()<n or careful:continue
		var q=g.nav_point(chain[-n])
		if g.shot_limit(here,here.direction_to(q),here.distance_to(q)+.4)>=here.distance_to(q)+.35:return q
	return g.nav_point(chain[-2])

# Where to step when standing on marked ground, or null when it is safe.
var noticed=0.
func dodge(p):
	var alpha=g.op.threat.alpha
	var list=alpha.zones(g)
	var marked=list.any(func(h):return alpha.struck(h,p))
	noticed=noticed+1./30. if marked else 0.
	if noticed<=.3:return null
	for d in [1.1,1.9,2.7,3.5,4.4,5.4]:
		for i in 16:
			var dir=Vector2.from_angle(TAU*i/16.)
			if g.shot_limit(p,dir,6.)-.36<d or g.within_map(p+dir*d)!=p+dir*d:continue
			if alpha.safe(list,p,dir,d,alpha.WALK):return p+dir*d
	return null

var skipped=[]
var errand=null
var patience=0.
func scouting(p):
	var job=g.op.director.current()
	if job and job.kind not in [g.op.director.HUNT,g.op.director.INTERCEPT,g.op.director.DESTROY] and job not in skipped:
		if errand!=job:
			errand=job
			patience=45.
	elif errand==null or errand.get("done",false) or errand in skipped or errand.has("status"):
		errand=null
		var best=INF
		for item in g.story.spots:
			if item.done or item in skipped or item.kind in ["exit","objective"] or g.op.front.lots.blocked(item.get("address",-1)):continue
			var d=p.distance_to(item.pos)
			if d<best:
				best=d
				errand=item
				patience=14.+d*.5
	if errand==null:return null
	patience-=1./30.
	if patience<=0.:
		skipped.append(errand)
		return p
	if p.distance_to(errand.pos)<1.5:
		g.interact()
		if g.state=="relic":g.choice("leave")
		if errand.has("status"):return p
	return path(errand.pos)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.reduced=true
	g.blood=0
	g.mobile=true
	g.mouse_mode=false
	g.account.classes=range(16)
	g.account.danger=10
	g.job=int(option("QA_JOB",2))
	g.chosen_seed=int(option("QA_BATTLE_SEED",5247))
	g.danger=int(option("QA_DANGER",0))
	seed(g.chosen_seed)
	var style=option("QA_STYLE","orbit")
	var patient=option("QA_EXPLORE","0")=="1"
	var branch=option("QA_BRANCH","A")
	var order=range(12) if branch=="A" else range(6,12)+range(6)
	var danger=g.danger
	g.choice("hq")
	g.danger=danger
	g.choice("deploy")
	g.choice("skip")
	var o=g.op
	check(o.s.danger==danger and o.build.job==g.job,"deployment settings")
	var rooms=[]
	var mark={"time":0.,"hurt":0,"mix":[0,0]}
	var center=Vector2.ZERO
	var prev=-1
	var lag=0.
	var target=null
	var frame=0
	while frame<66000:
		frame+=1
		var ex=g.expedition
		if g.state in ["paths","decision"]:
			var mix=shares()
			var gained=[mix[0]-mark.mix[0],mix[1]-mark.mix[1]]
			rooms.append({"time":roundi(g.run_time_total-mark.time),"hurt":o.s.damage_taken-mark.hurt,"squad":snappedf(float(gained[1])/maxf(1.,gained[0]+gained[1]),.01),"units":o.team.units.size(),"level":o.build.s.points,"hp":roundi(g.player.health)})
			mark={"time":g.run_time_total,"hurt":o.s.damage_taken,"mix":mix}
			if g.state=="decision":
				g.choice("evacuate")
				g.choice("skip")
				break
			g.choice("forge")
			if g.player.health<95:g.choice("heal18")
			for j in 3:g.choice("gear_0")
			g.choice("return")
			g.bag.s.merge({"due":0,"tray":[]},true)
			g.choice("travel_0")
			g.choice("skip")
			prev=-1
			await process_frame
			continue
		if g.state=="parts":
			g.choice("slot_0")
			continue
		if g.state!="play":break
		for j in order:o.build.learn(g,j)
		var p=g.flat(g.player)
		if ex.phase!=prev:
			prev=ex.phase
			if prev==4:center=p
			if prev==0:
				skipped=[]
				errand=null
		var walk=null
		if style=="scout" and ex.phase<3:
			walk=scouting(p)
			if walk==null and ex.available():
				walk=path(ex.evac.sites[0])
				if p.distance_to(ex.evac.sites[0])<2.:g.interact()
		elif (not patient and ex.available()) or ex.phase==6:
			# A dash can carry the script away from the relay it started beside.
			if ex.phase!=6 and style!="stand" and p.distance_to(ex.evac.sites[0])>1.9:walk=path(ex.evac.sites[0])
			g.interact()
		if g.state!="play":continue
		lag-=1./30.
		if style not in ["human","scout"] or lag<=0. or not is_instance_valid(target) or target.health<=0:
			target=g.nearest(p,14.)
			lag=.35
		var goal=center if ex.phase>=4 else p
		if ex.phase in [4,5]:
			match style:
				"orbit","human","scout":goal=center+Vector2.from_angle(g.run_time_total*(1.1 if style=="orbit" else .8))*3.9
				"kite":
					goal=center if p.distance_to(center)>9. else p
					if target and p.distance_to(g.flat(target))<4.6:goal=p-p.direction_to(g.flat(target))*3.
				"stand":goal=p
		elif ex.phase==6:goal=ex.evac.destination(g)
		# With QA_RHYTHM the middle part has work somewhere on the map.
		var call=ex.beat.aim(g)
		if call!=null and style!="stand" and p.distance_to(call)>3.:
			var there=path(call)
			goal=there if there!=null else call
		if walk!=null:goal=walk
		elif ex.phase==6 and p.distance_to(goal)>3.:
			var next=path(goal)
			if next!=null:goal=next
		if style in ["human","scout"] and ex.phase<6:
			var safe=dodge(p)
			if safe!=null:goal=safe
		if style=="stand" and ex.phase!=6:g.move_id=-1
		else:
			g.move_id=0
			g.stick=(goal-p).limit_length(1.)
			g.stick.y/=1.48
			if p.distance_to(goal)<.25:g.stick=Vector2.ZERO
		if g.enemies.size()>2 and o.build.s.cool<=0:g.choice("cast")
		g.firing=target!=null
		if target:g.aim=p.direction_to(g.flat(target))
		g.tick(1./30.)
		if frame%120==0:await process_frame
	var result={"job":g.job,"branch":branch,"seed":g.chosen_seed,"danger":danger,"style":style,"wait":patient,"won":bool(o.s.won),"state":g.state,"room":g.room,"time":roundi(g.run_time_total),"kills":g.kills,"hurt":o.s.damage_taken,"cause":g.death_reason if not o.s.won else "","nodes":o.build.s.nodes.size(),"pay":[g.account.credits,g.account.samples,g.account.mastery.get(g.job,0),g.account.codex.size()],"rooms":rooms}
	print("TRIAL ",JSON.stringify(result))
	if not g.state in ["death","victory"]:
		# Enough to name the cause when a run never ends.
		var ex=g.expedition
		print("STUCK ",{"phase":ex.phase,"battle":ex.battle,"issued":ex.horde.issued,"total":ex.horde.total,"cleared":ex.horde.cleared,"quota":ex.horde.quota,"lane":ex.horde.lane,"stage":o.director.stage,"evac":ex.evac.pack() if ex.evac.has_method("pack") else "","jam":o.threat.alpha.moves.jam,"at":g.flat(g.player)})
		for z in g.enemies.slice(0,12):
			print("FOE ",[z.kind,z.get_meta("type_id",-1),z.get_meta("boss",-1),z.health,z.vitality,z.shield,g.flat(z),g.flow.has(g.nav_cell(g.flat(z))),z.has_meta("assault"),z.get_meta("reinforcement","")])
	check(frame<66000 and g.state in ["death","victory"],"stalled")
	await done()
