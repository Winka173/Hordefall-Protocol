extends RefCounted
# Each mobile unit owns its decisions. No shared random stream or enemy references in saves.
var foe=null
var goal=Vector2.ZERO
var waypoint=Vector2.ZERO
var rethink=0.
var last_order=-1
var intent="watch"
var side=1.
var slot=0
var stride=Vector2.ZERO
var blocked=0.
var returning=false
var pace=1.
var reach=0.
var hunter=false

func _init(index=0):
	slot=index
	side=1. if index%2 else -1.

static func alive(z):
	return is_instance_valid(z) and z.health>0 and z.visible

static func clear(g,p,q):
	var d=p.distance_to(q)
	return d<.04 or g.shot_limit(p,p.direction_to(q),d)>=d-.04

func choose(g,p,home,role,order,priority,melee):
	if order==2 and alive(priority) and g.flat(priority).distance_to(home)<14.:return priority
	var best=null
	var cost=100.
	var marksman=role in ["rail","special"]
	var defend=role in ["medic","repair","guard","survivor"] or order==3
	var limit=(14. if marksman else (8. if melee else 10.+reach))*(1. if melee else g.op.weather.sight)
	for z in g.enemies:
		if not alive(z) or z.has_meta("habit") and z.has_meta("sleep"):continue
		var q=g.flat(z)
		var d=p.distance_to(q)
		var risk=home.distance_to(q)
		if d>limit or (order==3 and risk>4.) or (melee and risk>(3. if order==1 else 8.)):continue
		var score=d*.65+risk*(.85 if defend else .26)
		if z==foe:score-=1.65
		if risk<2.7:score-=3.7
		if d<1.8:score-=2.1
		if (marksman or hunter) and (z.kind==7 or z.has_meta("elite")):score-=7.
		if score>=cost:continue
		if not clear(g,p,q):continue
		cost=score
		best=z
	return best

# Search only nearby cells when a wall separates an ally from its own destination.
# A distant straggler can reuse the player's existing navigation flow field.
func route(g,p,q,follow):
	var cell=g.nav_cell(p)
	if follow and g.flow.has(cell) and g.flow[cell]!=cell:
		return g.nav_point(g.flow[cell])
	if not g.walkable.has(cell):
		var closest=2.
		for offset in g.NEIGHBORS:
			var next=cell+offset
			if not g.walkable.has(next):continue
			var pt=g.nav_point(next)
			if p.distance_to(pt)<closest and clear(g,p,pt):
				closest=p.distance_to(pt)
				waypoint=pt
		return waypoint if closest<2. else p
	var target=g.nav_cell(q)
	var queue=[cell]
	var via={cell:cell}
	var best=cell
	var cursor=0
	while cursor<queue.size() and cursor<144:
		var node=queue[cursor]
		cursor+=1
		if node.distance_squared_to(target)<best.distance_squared_to(target):best=node
		if node==target:break
		for next in g.links(node):
			if via.has(next):continue
			via[next]=next if node==cell else via[node]
			queue.append(next)
	return g.nav_point(via[best])

func escape(delta):
	return Vector2.from_angle(slot*2.4) if delta.is_zero_approx() else delta.normalized()

func dodge(g,p,dest):
	var away=Vector2.ZERO
	for fire in g.fx_field.fires:
		if p.distance_squared_to(fire[0])<4.:away+=escape(p-fire[0])
	for acid in g.pools:
		if acid[4]<.72 and p.distance_squared_to(acid[1])<6.25:away+=escape(p-acid[1])
	for a in g.op.threat.pending:
		if p.distance_to(a[1])<a[3]+.46:away+=escape(p-a[1])
	if away.length_squared()>.01:
		intent="evade"
		return p+away.normalized()*1.32
	return dest

# Marked ground, a rush or a cloud. Look for the nearest clear spot this ally
# can still reach, and never walk into a mark on the way to a goal.
func evade(g,p,dest):
	var alpha=g.op.threat.alpha
	var near=g.op.team.danger.filter(func(h):return h[0]<1.9 and (alpha.struck(h,p) or alpha.struck(h,dest)))
	if not near:return dest
	if not near.any(func(h):return alpha.struck(h,p)):
		intent="wait"
		return p
	for d in [.9,1.7,2.6,3.6,4.7]:
		for i in 8:
			var dir=Vector2.from_angle(slot*.8+i*TAU/8.)
			var spot=p+dir*d
			if not clear(g,p,spot) or g.within_map(spot)!=spot or g.op.team.danger.any(func(h):return alpha.struck(h,spot)):continue
			intent="evade"
			return spot
	return dest

func plan(g,p,home,role,order,priority,melee,injured,front):
	var separation=p.distance_to(home)
	returning=separation>(3.5 if returning else 8.8) and order!=1
	foe=choose(g,p,home,role,order,priority,melee)
	var forward=g.walking.normalized() if g.walking.length_squared()>.04 else g.aim
	var sweep=sin(g.run_time_total*.68+slot*2.4)
	var radius=2.25+.4*sweep
	var angle=side*(1.15+.43*(slot%4)+sweep*.43)
	if role in ["scout","pounce","claw","hound"]:radius=3.35
	if role in ["medic","repair","survivor","rail"]:angle=side*(2.36+.33*sweep)
	intent="patrol"
	goal=home+forward.rotated(angle)*radius
	if order==1 or front:
		intent="hold"
		goal=home+Vector2.from_angle(slot*2.4)*.84
	elif returning or order==3:
		intent="return"
		goal=home+Vector2.from_angle(slot*2.4)*1.02
	elif injured:
		intent="withdraw"
		goal=home-forward*1.8+forward.orthogonal()*side
	elif foe:
		var q=g.flat(foe)
		var approach=home.direction_to(q)
		var flank=approach.orthogonal()*side
		if melee:
			intent="attack"
			goal=q-approach*.55+flank*.27
		elif role=="guard":
			intent="screen"
			goal=home.move_toward(q,2.2)+flank*.32
		elif role in ["medic","repair","survivor"]:
			intent="cover"
			goal=home-approach*1.56+flank*1.13
		else:
			var close=role in ["close","rapid","fire"]
			var range_goal=3.4 if close else (8.6 if role=="rail" else 5.35)
			var push=clampf(home.distance_to(q)-range_goal,-2.65,5.2 if close or order==2 else 3.6)
			intent="flank" if push>0. else "kite"
			goal=home+approach*push+flank*(1.43+.37*(slot%3)+sweep*.24)
			if not clear(g,goal,q):goal=home+approach*push-flank*1.4
	if not front:
		if not returning:goal=dodge(g,p,goal)
		goal=evade(g,p,goal)
	goal=g.resolve(goal,.35)
	waypoint=goal
	if p.distance_to(goal)>.55 and (blocked>.22 or not clear(g,p,goal)):
		waypoint=route(g,p,goal,returning or (order==3 and separation>2.))
		blocked=0.

func step(g,n,dt,role,melee,order,anchor,priority,injured=false,front=false,drone=false):
	var p=g.flat(n)
	var player=g.flat(g.player)
	var home=anchor if order==1 or front else player
	rethink-=dt
	if rethink<=0. or order!=last_order or (foe!=null and not alive(foe)):
		plan(g,p,home,role,order,priority,melee,injured,front)
		rethink=.17+.026*(slot%5)
		last_order=order
	var delta=waypoint-p
	var speed=6.7 if role in ["pounce","special","hound"] else (3.7 if role=="exo" else 5.2)
	speed*=pace
	if returning:speed=maxf(8.1,11.8 if g.convoy.driving else 8.1)
	var desired=delta.limit_length(1.)*speed
	if delta.length()<.2:desired=Vector2.ZERO
	for u in g.op.team.units:
		if u.node==n:continue
		var away=p-g.flat(u.node)
		if away.length_squared()<.85:desired+=away.normalized()*(.92-away.length())*5.
	var space=p-player
	if space.length_squared()<.95:desired+=space.normalized()*(1.-space.length())*6.
	stride=stride.lerp(desired.limit_length(speed),1.-exp(-dt*12.))
	var next=g.resolve(p+(stride*dt).limit_length(.36),.29)
	blocked=blocked+dt if delta.length()>.62 and next.distance_squared_to(p)<dt*dt*.25 else 0.
	n.position=g.surface(next,.71+sin(g.run_time*4.+slot)*.1 if drone else 0.)
	var face=next.direction_to(g.flat(foe)) if alive(foe) else (stride.normalized() if stride.length()>.45 else home.direction_to(next))
	if not face.is_zero_approx():n.rotation.y=lerp_angle(n.rotation.y,atan2(face.x,face.y),1.-exp(-dt*14.))
	if not drone:
		var actual=(next-p)/maxf(.001,dt)
		var angle=atan2(actual.x,actual.y)-n.rotation.y if actual.length()>.25 else 0.
		n.firing_pose=alive(foe)
		n.animate(dt,minf(actual.length(),5.8),angle)
	return foe if alive(foe) else null
