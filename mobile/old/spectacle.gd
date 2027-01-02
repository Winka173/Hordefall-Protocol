extends RefCounted
# Bodies that meet the world, and a few moments a region shows only once.
# A thrown body folds over a fence, lands on a bonnet, goes through a window,
# is caught by a broken post or drops into the water. Nothing is simulated: the
# place is picked when the body dies and the fall is blended into it, one body
# for each thing. The poses use the rows of reactions_body.gd.
const Body=preload("res://old/reactions_body.gd")
const Stains=preload("res://old/stains.gd")
const Gore=preload("res://old/gore.gd")
const Garage=preload("res://old/garage.gd")
const Ambience=preload("res://old/ambience.gd")
const Geo=preload("res://old/geometry.gd")
enum {OVER,CAR,PANE,STAKE,SEA,DOWN}
# time, pitch, roll, yaw, height, forward, torso pitch, head pitch, head roll,
# left arm, right arm, arms out, left thigh, right thigh, left knee, right knee
const BELLY=[1.,1.,.04,0,0,0,1.7,.35,.15,-2.6,-2.9,.25,-.72,-.5,.25,.4]
const BACKS=[1.,-1.,.04,0,0,0,-1.05,-.6,.2,-3.6,-4.1,.35,.85,.62,.12,.2]
const BONNET_UP=[1.,-1.5,.05,0,0,0,-.12,-.35,.3,-.7,-1.,1.25,.5,.62,.85,.7]
const BONNET_DOWN=[1.,1.5,.05,0,0,0,.1,.2,.45,-2.5,-1.8,.5,-.72,-.6,.35,.5]
const STUCK=[1.,-1.,.1,0,0,0,-.25,-.6,.3,.5,.3,1.,.35,.6,.6,.35]
const LIE_UP=[1.,-1.53,0,0,0,0,.03,.1,.45,-.4,-.9,1.15,-.14,.1,.3,.42]
const LIE_DOWN=[1.,1.52,0,0,0,0,.03,.1,.5,-2.4,-1.3,.7,.06,.14,.12,.4]
const HIP=.937
const CHEST=1.3
const SCREAM=["voice_hunter","voice_mutant"]
var fresh=[]
var held=[]
var blows=[]
var stakes=[]
var graves=[]
var lamps=[]
var slammed={}
var torch
var clock=0.
var scan=0.
var wait=14.
var own={}
var rng=RandomNumberGenerator.new()

func setup(g):
	rng.seed=g.run_seed*61+g.room*97+31

# ---- which moments this region has already shown

func sights(g):
	var place=[g.room,g.op.s.map if g.op.enabled else g.arena.region]
	var s=g.op.s.get("sights",{}) if g.op.enabled else own
	if s.is_empty() or s.get("place",[])!=place:
		s={"place":place,"done":[]}
		if g.op.enabled:g.op.s["sights"]=s
		else:own=s
	return s.done

func open(g,key):return g.state=="play" and not g.preview and g.mode=="expedition" and g.drill.profile.is_empty() and key not in sights(g)
func shown(g,key):sights(g).append(key)

# ---------------------------------------------------------------- a death

func died(g,z,dir,amount):
	var p=g.flat(z)
	if z.has_meta("torch"):quench(z)
	graves.append(p)
	if graves.size()>24:graves.pop_front()
	var e=z.feel.get("end")
	if e==null or not z.visible:return
	if last(g,z):
		g.slow_time=maxf(g.slow_time,.5)
		if e.style in [Body.BACK,Body.FACE,Body.KNEES,Body.DROP]:
			e.style=Body.SPIN
			e.len=1.05
	if dir.is_zero_approx() or z.kind in [6,7,8] or z.breed>=0 or z.crippled or z.mutation==27 or z.has_meta("nest"):return
	if e.style in [Body.FIRE,Body.ICE,Body.SHOCK,Body.ACID,Body.SLUMP]:return
	fresh.append([z,dir.normalized(),clampf(amount*.135,3.6,12.1)])

# A moment later, once sever.gd has had its say about what is left.
func meet(g,z,way,k):
	if not is_instance_valid(z) or not z.visible or not z.torso.visible or z.feel.has("stray") or z.feel.has("drag") or not z.feel.has("end"):return
	var e=z.feel.end
	var p=g.flat(z)
	var far=k*k/32.+.35
	if e.style in [Body.DROP,Body.KNEES]:far=.75
	if sea(g,z,e,p,way,far):return
	if k>6. and stuck(g,z,e,p,way,far):return
	var hit=Stains.ahead(g,p,way,far+.35)
	if hit==null:
		bank(g,z,e,p,way,far)
		return
	var wall=hit[2]
	var t=Stains.owner_of(g,wall)
	if t==null:
		if wall.size()==4 and e.style!=Body.KNEES:sit(g,z,e,hit)
		return
	match t.kind:
		"car":bonnet(g,z,e,hit,t,way,k)
		"fence":
			if k>8.6:blows.append([t,wall[4],hit[0],way,60.])
			elif not taken(t,wall[4]):fold(g,z,e,OVER,hit,t,way,1.4,0.)
		"bags":
			if not taken(t,wall[4]):fold(g,z,e,OVER,hit,t,way,1.17,0.)
		"house":window(g,z,e,hit,t,way,k)

# The last of a wave: nobody else stands and nobody else is on the way.
func last(g,z):
	if g.reduced or g.shake_setting==0 or not z.has_meta("assault") or not open(g,"last"):return false
	var ex=g.expedition
	if ex.phase!=ex.Phase.HORDE_ASSAULT or ex.horde.issued<ex.horde.total or not g.op.tactics.s.tunnels.is_empty():return false
	var me=g.flat(g.player)
	for other in g.enemies:
		if other.health<=0 or other==z:continue
		if other.has_meta("assault") or not other.has_meta("sleep") and g.flat(other).distance_squared_to(me)<150.:return false
	shown(g,"last")
	return true

func taken(t,index):
	return held.any(func(b):return b.t!=null and is_same(b.t,t) and (b.index==index or t.kind=="car"))

# Where the feet are when a point of the upright body has to be at spot.
static func feet(spot,height,row,yaw,side,s):
	return spot-Basis.from_euler(Vector3(row[1],yaw,row[2]*side))*(Vector3(0,height,0)*s)

func claim(g,z,e,kind,row,to,yaw,seconds,lift,t=null,index=-1,face=Vector2.ZERO):
	z.knock=Vector2.ZERO
	z.fall=1.
	seconds=maxf(seconds,Vector2(to.x-z.position.x,to.z-z.position.z).length()*.11)
	e.still=0.
	e.t=e.len
	e.style=Body.WALL
	var b={"z":z,"e":e,"kind":kind,"from":e.from,"row":row,"p":z.position,"to":to,"yaw":z.rotation.y,"turn":yaw,"u":0.,"len":seconds,"lift":lift,"t":t,"index":index,"at":t.pos if t!=null else Vector2.ZERO,"face":face,"drip":.4,"age":0.,"landed":false}
	held.append(b)
	return b

# Over a rail or a sill: the hips stay on top, the rest hangs on both sides.
func fold(g,z,e,kind,hit,t,way,top,inset):
	if kind==OVER and thick(hit)>.55:
		sit(g,z,e,hit)
		return
	var ahead_=Vector2(sin(e.yaw),cos(e.yaw)).dot(way)>0.
	var row=(BELLY if ahead_ else BACKS).duplicate()
	var into=-hit[1]
	var yaw=atan2(into.x,into.y) if ahead_ else atan2(-into.x,-into.y)
	var mid=hit[0]+into*((thick(hit) if kind==OVER else 0.)+inset)
	var spot=g.surface(mid,top)
	claim(g,z,e,kind,row,feet(spot,HIP,row,yaw,e.side,z.scale.x),yaw,.42,.35,t,hit[2][4],hit[1])

# Half the depth of a wall behind the face that was hit.
static func thick(hit):
	var n=hit[1].rotated(hit[2][1])
	return hit[2][2].x if absf(n.x)>absf(n.y) else hit[2][2].y

# Down against it, for a body that was already close and faces away from it.
func sit(g,z,e,hit):
	if hit[1].dot(Vector2(sin(e.yaw),cos(e.yaw)))<.6 or hit[0].distance_squared_to(g.flat(z))>1.7:return
	e.style=Body.WALL
	e.len=.95
	e.p=hit[0]+hit[1]*.36
	e.yaw=atan2(hit[1].x,hit[1].y)
	z.knock=Vector2.ZERO

# ---- cars

# Height of the bodywork at a place along the car, INF where nobody lands.
static func deck(t,z):
	var key=t.get("model","")
	if key in ["taxi","police"]:key="sedan"
	if t.has("tiny") or not Garage.CARS.has(key):return INF
	var c=Garage.CARS[key]
	if z>c.cab[0]-.1 and z<c.cab[3]+.1:return c.cab[4]
	var belt=c.belt
	for i in belt.size()-1:
		if z<=belt[i+1][0]:return lerpf(belt[i][1],belt[i+1][1],clampf(inverse_lerp(belt[i][0],belt[i+1][0],z),0.,1.))
	return belt[-1][1]

# One dent per car now and then, a crowd must not wreck it.
func thump(t,hit,way):
	if clock<slammed.get(t.pos,0.):return
	slammed[t.pos]=clock+25.
	blows.append([t,hit[2][4],hit[0],way,7.])

func bonnet(g,z,e,hit,t,way,k):
	if is_same(t,g.convoy.vehicle):return
	var into=-hit[1]
	var spot=hit[0]+into*.3
	var top=deck(t,(spot-t.pos).rotated(t.yaw).y)
	thump(t,hit,way)
	if top>(2.05 if e.style==Body.BLAST or k>9.5 else 1.22) or taken(t,hit[2][4]):
		sit(g,z,e,hit)
		return
	var along=Vector2(sin(e.yaw),cos(e.yaw)).dot(way)>0.
	var row=(BONNET_DOWN if along else BONNET_UP).duplicate()
	var yaw=atan2(way.x,way.y) if along else atan2(-way.x,-way.y)
	claim(g,z,e,CAR,row,feet(g.surface(spot,top+.15),HIP,row,yaw,e.side,z.scale.x),yaw,.4,.3+.5*float(top>1.3),t,hit[2][4],hit[1])

# ---- windows of the old wooden houses, beside the front door

func pane(g,hit,t):
	if t.get("finish",-1)==Geo.Paint.CONCRETE or not t.has("footprint"):return null
	var b=Ambience.house(g,hit[0]-hit[1]*.3)
	if b==null or not is_same(b[4],t):return null
	var front=Vector2(0,1).rotated(-b[3])
	if hit[1].dot(front)<.9:return null
	var local=(hit[0]-b[0]).rotated(b[3])
	var x=signf(local.x)*2.32*t.footprint.x
	if local.y<2.3*t.footprint.y or absf(local.x-x)>.8*t.footprint.x:return null
	return [b[0]+Vector2(x,local.y).rotated(-b[3]),b[1].scale.y,b[3]]

func window(g,z,e,hit,t,way,k):
	if k<4.6:return
	var spot=pane(g,hit,t)
	if spot==null or taken(t,hit[2][4]):return
	smash(g,spot,hit[1],t,hit[2][4])
	var over=[lerp(hit[0],spot[0],.6),hit[1],hit[2]]
	fold(g,z,e,PANE,over,t,way,1.24*spot[1]+.14,-.1)

func smash(g,spot,n,t,index):
	var side=Vector3.UP.cross(g.world(n))
	var at=g.surface(spot[0]+n*.09,1.81*spot[1])
	g.feel.stains.put(Stains.GLASS,Stains.WALL,at,side*1.7*t.footprint.x,Vector3.UP*1.14*spot[1],Color("b9d3da"),.9,0.,.16,0.,1.,false,[t,index,t.pos])
	g.sound.warning("crack_ice",spot[0]-g.flat(g.player),-9.,1.45)
	for i in (6 if g.reduced else 16):
		g.particle(at+side*rng.randf_range(-.7,.7)+Vector3.UP*rng.randf_range(-.4,.4),g.world(n.rotated(rng.randf_range(-1.,1.))*rng.randf_range(.4,3.),rng.randf_range(-.2,2.2)),rng.randf_range(.04,.1),"b9dbe4" if i%3 else "e8f6fa",1.1,true)

# ---- broken posts, handed over by wreckage.gd when a bay opens

func stake(tip):
	if stakes.size()>=40:stakes.pop_front()
	stakes.append([tip,false])

func stuck(g,z,e,p,way,far):
	for s in stakes:
		var d=Vector2(s[0].x,s[0].z)-p
		var along=d.dot(way)
		if s[1] or along<.3 or along>far+.7 or absf(d.cross(way))>.5:continue
		if Stains.ahead(g,p,way,along-.1)!=null:continue
		s[1]=true
		var size=z.scale.x
		var ground=g.arena.terrain.height(Vector2(s[0].x,s[0].z))
		var up=maxf(.2,s[0].y-ground-.12)
		var tilt=clampf(acos(clampf(up/(CHEST*size),0.,1.)),.35,1.5)
		var row=STUCK.duplicate()
		var from_behind=Vector2(sin(e.yaw),cos(e.yaw)).dot(way)>0.
		var sign_=1. if from_behind else -1.
		row[1]=sign_*tilt
		if from_behind:
			for i in [6,7,12,13]:row[i]=-row[i]
		var yaw=atan2(way.x,way.y) if from_behind else atan2(-way.x,-way.y)
		var to=feet(Vector3(s[0].x,ground+up,s[0].z),CHEST,row,yaw,e.side,size)
		to.y=maxf(to.y,ground+.02)
		claim(g,z,e,STAKE,row,to,yaw,.34,.2,null,-1,-way)
		return true
	return false

# ---- water

func deep(g,p):
	var a=g.arena.area
	if a==null or not a.made.has(a.id):return false
	var shore=a.made[a.id][1]
	var q=(a.back(p)/a.pitch+Vector2(shore.get_size())*.5).floor()
	if q.x<0. or q.y<0. or q.x>=shore.get_width() or q.y>=shore.get_height():return false
	return shore.get_pixel(int(q.x),int(q.y)).r>.55

func sea(g,z,e,p,way,far):
	if g.arena.area==null:return false
	var reach=far+.9
	var at=-1.
	for i in 4:
		var d=reach*(i+1)/4.
		if deep(g,p+way*d):
			at=d
			break
	if at<0.:return false
	var hit=Stains.ahead(g,p,way,at,false)
	if hit!=null:return false
	var plan=g.arena.area.plan
	var level=plan.get("SEA") if plan.get("SEA")!=null else -1.5
	var down=rng.randf()<.6
	var row=(LIE_DOWN if down else LIE_UP).duplicate()
	var yaw=atan2(way.x,way.y) if down else atan2(-way.x,-way.y)
	claim(g,z,e,SEA,row,g.world(p+way*(at+.7),level+.03),yaw,.75,1.1)
	return true

# ---- down a bank, over the edge of a crater

func bank(g,z,e,p,way,far):
	if e.style not in [Body.BACK,Body.SPIN,Body.FACE,Body.BLAST]:return
	var h=g.arena.terrain.height(p)
	var reach=far+1.
	if h-g.arena.terrain.height(p+way*reach)<.4*reach or h<g.arena.terrain.height(p+way*.5):return
	e.style=Body.BLAST
	e.len=1.15
	e.lift=.22
	z.knock=way*maxf(7.,z.knock.length()*1.25)

# ---------------------------------------------------------------- every frame

func tick(g,dt):
	clock+=dt
	for row in fresh:meet(g,row[0],row[1],row[2])
	fresh.clear()
	for row in blows.duplicate():slam(g,row)
	blows.clear()
	for b in held.duplicate():
		if not carry(g,b,dt):held.erase(b)
	knocked(g)
	burn(g,dt)
	for l in lamps.duplicate():
		l[1]-=dt
		if not is_instance_valid(l[0]):lamps.erase(l)
		elif l[1]<=0.:
			l[0].queue_free()
			lamps.erase(l)
		else:l[0].light_energy=1.9 if fmod(l[1],.3)>.12 else .2
	scan-=dt
	if scan>0.:return
	scan=.35
	moments(g)

# Runs outside the shot that caused it, since a wall may go.
func slam(g,row):
	var t=row[0]
	if not t.intact or t.hp[row[1]]<=0. or is_same(t,g.convoy.vehicle):return
	var at=row[2]-g.flat(g.player)
	if t.kind=="car":
		g.sound.warning("crush",at,-15.,1.25)
		if t.hp[row[1]]>20.:g.arena.wreckage.hit(g,t,row[1],row[2],row[4],row[3])
		else:g.fx_field.impact(g,t,row[1],row[2],row[3],false)
	else:
		g.sound.warning("planks",at,-11.)
		g.arena.wreckage.hit(g,t,row[1],row[2],row[4],row[3])

# A strong push throws the living against things as well.
func knocked(g):
	for z in g.enemies:
		if z.health<=0 or z.knock.length_squared()<59. or z.breed>=0 or z.kind in [7,8] or z.feel.has("enter"):continue
		var key=z.get_instance_id()
		if clock<slammed.get(key,0.):continue
		var p=g.flat(z)
		var k=z.knock.length()
		var way=z.knock/k
		var hit=Stains.ahead(g,p,way,.62,false)
		if hit==null:continue
		slammed[key]=clock+1.
		var t=Stains.owner_of(g,hit[2])
		if t==null:continue
		match t.kind:
			"car":thump(t,hit,way)
			"fence":
				if k>9. or z.kind==6:blows.append([t,hit[2][4],hit[0],way,60.])
			"house":
				var spot=pane(g,hit,t)
				if spot and not taken(t,hit[2][4]) and not slammed.has(t.pos):
					slammed[t.pos]=INF
					smash(g,spot,hit[1],t,hit[2][4])
	if slammed.size()>60:
		for key in slammed.keys():
			if slammed[key]<clock:slammed.erase(key)

func carry(g,b,dt):
	var z=b.z
	if not is_instance_valid(z) or not z.visible or not z.is_inside_tree():return false
	b.age+=dt
	if b.t!=null and b.kind!=DOWN and (not b.t.intact or b.t.hp[b.index]<=0. or b.t.pos!=b.at):tumble(g,b)
	if b.u<1.:
		b.u=minf(1.,b.u+dt/b.len)
		var w=b.u*b.u*(3.-2.*b.u)
		g.feel.body.apply(z,Body.blend(b.from,b.row,w),b.e)
		z.rotation.y=lerp_angle(b.yaw,b.turn,w)
		z.position=b.p.lerp(b.to,b.u)+Vector3.UP*sin(PI*b.u)*b.lift
		b.e.still=z.position.y-g.arena.terrain.height(g.flat(z))
	if b.u>=1. and not b.landed:
		b.landed=true
		arrive(g,b)
		if b.kind==DOWN:return false
	if not b.landed:return true
	if b.kind==SEA:return drown(g,b)
	if g.blood==0 or b.age>13.:return b.t!=null
	b.drip-=dt
	if b.drip<=0.:
		b.drip=rng.randf_range(.3,.5)+b.age*.09
		var from=z.torso.global_position if is_instance_valid(z.torso) and z.torso.is_inside_tree() else z.position
		g.particle(from+Vector3(rng.randf_range(-.1,.1),-.1,rng.randf_range(-.1,.1)),Vector3(0,-.6,0),.05,"6b1813",.6,true)
	return true

func arrive(g,b):
	var z=b.z
	var p=g.flat(z)
	var at=p-g.flat(g.player)
	match b.kind:
		SEA:
			g.sound.warning("splash",at,-9.,rng.randf_range(.9,1.1))
			for i in (5 if g.reduced else 14):g.particle(z.position+Vector3.UP*.1,g.world(Vector2.from_angle(i*2.4)*rng.randf_range(.5,2.4),rng.randf_range(2.,4.6)),rng.randf_range(.05,.12),"b5cfd6",.9,true)
			g.air.puff(z.position,Vector3(0,.8,0),g.air.STEAM,.4,1.9,.9,Color("c4d6da"),.5,2.)
			return
		DOWN:g.sound.warning("thud",at,-20.,1.1)
		STAKE:g.sound.warning("splat",at,-11.,.85)
		_:g.sound.warning("thud",at,-17.,.9)
	if g.blood==0:return
	var tint=Gore.tint(z)
	var under=Vector2(b.to.x,b.to.z)
	if b.kind!=DOWN and is_instance_valid(z.torso) and z.torso.is_inside_tree():under=Vector2(z.torso.global_position.x,z.torso.global_position.z)
	if b.kind not in [CAR,PANE]:g.feel.gore.pool(g,under,.62,tint,.8)
	if b.kind==STAKE and is_instance_valid(z.torso) and z.torso.is_inside_tree():
		for i in 5:g.particle(z.torso.global_position,g.world(b.face.rotated(rng.randf_range(-.9,.9))*rng.randf_range(.5,2.),rng.randf_range(.5,2.4)),.09,"6b1813",.7,true)
	if b.t!=null and b.t.kind!="house" and b.kind!=DOWN and g.blood==2:
		var wall=b.t.bounds[b.index]
		g.feel.stains.run(g,[on_face(wall,under,b.face),b.face,wall],b.t,Color(tint),1.)

static func on_face(wall,p,n):
	var local=(p-wall[0]).rotated(wall[1])
	var side=n.rotated(wall[1])
	var out=local.clamp(-wall[2],wall[2])
	if absf(side.x)>absf(side.y):out.x=signf(side.x)*wall[2].x
	else:out.y=signf(side.y)*wall[2].y
	return wall[0]+out.rotated(-wall[1])

# What held the body is gone.
func tumble(g,b):
	var up=b.row[1]<0.
	b.from=b.z.feel.end.from if b.u<.5 else b.row
	b.row=LIE_UP if up else LIE_DOWN
	b.kind=DOWN
	b.p=b.z.position
	b.yaw=b.z.rotation.y
	b.turn=b.yaw
	var p=g.flat(b.z)
	b.to=g.surface(p,.2*b.z.scale.y)
	b.lift=.1
	b.len=.45
	b.u=0.
	b.landed=false

# It floats a while and goes under.
func drown(g,b):
	var z=b.z
	var under=smoothstep(7.,11.,b.age)
	z.position.y=b.to.y+.035*sin(clock*1.7+b.yaw)-.75*under
	z.rotation.z=.05*sin(clock*1.1+b.yaw)
	b.e.still=z.position.y-g.arena.terrain.height(g.flat(z))
	return b.age<11.5

# ---------------------------------------------------------------- once a region

func moments(g):
	if g.state!="play" or g.preview or g.mode!="expedition" or not g.drill.profile.is_empty():return
	wait-=.35
	var done=sights(g)
	if done.size()>=4:return
	if "torch" not in done and torch==null:kindle(g)
	if "crows" not in done:feast(g)
	if wait<=0. and "horn" not in done:horn(g)

# One that burns loses its mind and carries the fire into the others.
func kindle(g):
	var me=g.flat(g.player)
	for z in g.enemies:
		if z.burning<.5 or z.health<27. or z.kind>5 or z.breed>=0 or z.crippled or z.mutation>=21 or z.has_meta("elite") or z.has_meta("sleep") or not z.visible or z.feel.has("enter"):continue
		var p=g.flat(z)
		var d=p.distance_to(me)
		if d<4.5 or d>12. or crowd(g,z,p,7.).size()<2:continue
		shown(g,"torch")
		torch={"z":z,"left":3.2,"stride":z.stride,"lit":0,"next":0.}
		z.set_meta("torch",true)
		z.stride*=1.55
		z.burning=maxf(z.burning,3.4)
		g.sound.warning(SCREAM[rng.randi_range(0,1)],p-me,-5.,1.35)
		return

func crowd(g,z,p,reach):
	return g.enemies.filter(func(o):return o!=z and o.health>0 and o.visible and o.kind!=7 and o.burning<=0. and not o.has_meta("sleep") and g.flat(o).distance_to(p)<reach)

# Called from haunt.gd: where the burning one runs.
func run(g,z,p):
	var best=null
	for o in crowd(g,z,p,9.):
		if best==null or g.flat(o).distance_squared_to(p)<g.flat(best).distance_squared_to(p):best=o
	if best:return p.direction_to(g.flat(best))
	return Vector2.from_angle(clock*2.3+z.get_instance_id()%7)

func quench(z):
	if torch and is_instance_valid(torch.z) and torch.z==z:z.stride=torch.stride
	z.remove_meta("torch")
	torch=null

func burn(g,dt):
	if torch==null:return
	var z=torch.z
	if not is_instance_valid(z) or z.health<=0:
		torch=null
		return
	torch.left-=dt
	if torch.left<=0.:
		quench(z)
		return
	for i in 2:z.arms[i].rotation.x=-2.5+.5*sin(clock*17.+i*2.)
	torch.next-=dt
	if torch.next>0.:return
	torch.next=.11 if not g.reduced else .22
	var p=g.flat(z)
	g.pyro.flame(z.position+Vector3(rng.randf_range(-.2,.2),1.1,rng.randf_range(-.2,.2)),.66)
	g.pyro.smoke(z.position+Vector3.UP*1.9,.5,Vector3(-.5,1.3,.1))
	if torch.lit>=4:return
	for o in crowd(g,z,p,1.15):
		o.burning=maxf(o.burning,1.9)
		torch.lit+=1
		g.pyro.flame(o.position+Vector3.UP,.8)
		if torch.lit>=4:break

# Somewhere near, a horn with nobody at the wheel.
func horn(g):
	wait=2.
	if g.expedition.phase>2 or g.convoy.driving or not g.feel.haunt.live(g) or g.feel.haunt.omens.tension>.34 or rng.randf()<.7:return
	var me=g.flat(g.player)
	var list=g.arena.wreckage.targets.filter(func(t):return t.kind=="car" and t.intact and t.get("state",0)!=3 and not t.has("tiny") and not is_same(t,g.convoy.vehicle) and t.pos.distance_to(me)>9. and t.pos.distance_to(me)<20.)
	if list.is_empty():return
	var t=list[rng.randi_range(0,list.size()-1)]
	shown(g,"horn")
	g.sound.warning("far_horn",t.pos-me,-9.,1.55)
	lamps.append([g.fx_field.marker(g,t.pos+Vector2(0,2.4).rotated(-t.yaw),"ffe2a6",.9),1.9])

# Birds find a place with many dead once the hero has left it.
func feast(g):
	if g.expedition.phase>2 or not g.feel.haunt.live(g):return
	var me=g.flat(g.player)
	for p in graves:
		if p.distance_to(me)<21. or p.distance_to(me)>40.:continue
		if graves.count(p)+graves.filter(func(q):return q!=p and q.distance_to(p)<5.5).size()<5:continue
		shown(g,"crows")
		g.feel.haunt.omens.settle_birds(g,p,5 if g.reduced else 8)
		return
