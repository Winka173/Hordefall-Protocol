extends RefCounted
# Four supports added after the first twelve: an armoured dozer, a smoke and
# flare drop, an engineer team and a siren truck. One at a time. The record `s`
# holds only plain values, so a save made halfway resumes at the same second.
const Models=preload("res://old/aux_models.gd")
const Under=preload("res://old/underground.gd")
const Road=preload("res://old/district.gd")
const Atlas=preload("res://old/atlas.gd")
enum {DOZER,DROP,CREW,SIREN}
enum {DRIVE,PLOUGH,DUMP,BACK,HOLD}
const FIRST=12
const COUNT=4
const LINES=["KEEP OFF THE ROAD","BREAK CONTACT","COVER GOING UP","LET THEM FOLLOW IT"]
const SHORT=["DOZER","SMOKE","ENGINEERS","SIREN"]
const TINT=["ffb84d","dfe6c8","a8d8a0","ff7a55"]
# Radio jobs that bring one of these supports along.
const GIFT={6:CREW,10:CREW,72:CREW,8:DOZER,14:DOZER,61:DOZER,22:DROP,29:SIREN,36:SIREN}
const LURE=21.
const TRUCK_HP=340.
const HOWL=5.5
const BERM=0
const BAGS=1
const WORK=[Vector2(1.72,.5),Vector2(1.18,.3)]
const TOUGH=[260.,170.]
const STAND=[80.,75.]
var s={}
var forts=[]
var granted=[]
var rig={}
var extra=[]
var visuals=[]
var audio
var memory={}
var gnaw=0.

# A new region starts clean and keeps what the radio jobs opened.
func next():
	var fresh=get_script().new()
	fresh.granted=granted
	return fresh

# No free road or no room: the call goes back to the player.
func refuse(g):
	if g.op.s.cool>0.:
		g.op.s.calls+=1
		g.op.s.cool=0.
	if g.bag.on:
		# Friends call by themselves, so they wait a while and try again quietly.
		g.op.s.cool=8.
		return
	g.sound.play("click")
	g.notify_player("NO CLEAR ROAD")

func busy():return not s.is_empty()

func pack():return {"s":s.duplicate(true),"forts":forts.duplicate(true),"granted":granted.duplicate()}

func restore(g,data):
	granted=data.get("granted",[]).duplicate()
	for f in data.get("forts",[]):
		var old=f.duplicate(true)
		old.wall=null
		raise(g,old)
	if data.get("s",{}):
		s=data.s.duplicate(true)
		build(g)
		pose(g,0.)

# The first region teaches the basic calls. These open from the second one on,
# in Build Test, or earlier when a radio job brings the crew.
func open(g,id):
	return id<FIRST or g.room>0 or g.op.s.won or not g.drill.profile.is_empty() or id-FIRST in granted

func cycle(g):
	var id=g.op.s.support
	for i in FIRST+COUNT:
		id=(id+1)%(FIRST+COUNT)
		if open(g,id):return id
	return 0

func grant(g,event):
	if not GIFT.has(event) or g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):return
	var id=GIFT[event]
	if id not in granted:granted.append(id)
	g.op.s.support=FIRST+id
	if g.op.s.calls<1:g.op.s.calls=1

# Where the pressure comes from: the marked lane, else the nearest infected.
func threat(g):
	var me=g.flat(g.player)
	var h=g.expedition.horde
	if h.lane>=0 and h.entry(h.lane).distance_to(me)>6.:return me.direction_to(h.entry(h.lane))
	var sum=Vector2.ZERO
	for z in g.enemies:
		var d=g.flat(z)-me
		if d.length()<24.:sum+=d.normalized()/(3.+d.length())
	return sum.normalized() if sum.length()>.02 else g.aim.normalized()

func crushable(g,w):
	if w.size()==4:return true
	if w.size()<5:return false
	var t=g.arena.wreckage.targets[w[3]]
	return t.kind=="car" and t!=g.convoy.vehicle

func blocked(g,p,r):
	for w in g.arena.walls:
		if p.distance_squared_to(w[0])<90. and g.arena.wreckage.distance_to_wall(p,w)<r and not crushable(g,w):return true
	return false

# The planned map offers a real road: in from a gate, one half ploughed at a
# time in front of the player, then out the same way.
var road
func plan_plough(g):
	var me=g.flat(g.player)
	var danger=threat(g)
	var best=[]
	var score=-INF
	for line in g.arena.area.lanes(me):
		var near=line.find(me)
		if line.at(near).distance_to(me)>18.:continue
		var from=maxf(4.,near-11.)
		var ends=[]
		for half in [-1.,1.]:
			var pick=[-1.,0.]
			for y in [1.75,1.3,2.25,.8]:
				var x=2.
				while x<minf(line.hi-1.,near+9.) and not blocked(g,line.at(x+1.,y*half),1.4):x+=1.
				if x>pick[0]:pick=[x,y*half]
			ends.append(pick)
		if ends[0][0]-from<6.:ends[0]=[ends[1][0]-3.4,ends[1][1]]
		elif ends[1][0]-from<6.:ends[1]=[ends[0][0]-3.4,ends[0][1]]
		var length=minf(ends[0][0],ends[1][0])-from
		if length<2.5 or maxf(ends[0][0],ends[1][0])-from<6.:continue
		var value=length-line.dir(near).dot(danger)*5.-line.hi*.02
		if value>score:
			score=value
			best=[line,from,ends]
	if best.is_empty():return false
	var line=best[0]
	var one=best[2][0]
	var two=best[2][1]
	var from=best[1]
	s.path=legs(line.at(0.,one[1]),line.at(from,one[1]),line.at(one[0]-2.,one[1]),line.at(from,two[1]),line.at(two[0]-2.,two[1]),line.at(0.,two[1]))
	s["road"]=line.points
	road=null
	var marks=[[0.,from],[from,one[0]-2.],[one[0]-2.,one[0]-2.],[one[0]-2.,from],[from,two[0]-2.],[two[0]-2.,two[0]-2.],[two[0]-2.,two[0]-2.],[two[0]-2.,0.]]
	var across=[one[1],one[1],one[1],two[1],two[1],two[1],two[1],two[1]]
	for i in 8:
		var span=absf(marks[i][1]-marks[i][0])
		if i in [0,1,3,4,7]:s.path[i][2]=maxf(.8,span/[14.,3.5,1.,5.2,3.5,1.,1.,14.][i])
		s.path[i].append([marks[i][0],marks[i][1],across[i]])
	s.dir=line.dir(from)
	return timed()

func legs(start,a,b,c,d,out):
	return [[start,a,start.distance_to(a)/10.,DRIVE],[a,b,maxf(.8,a.distance_to(b)/3.5),PLOUGH],[b,b,2.2,DUMP],[b,c,b.distance_to(c)/5.2,BACK],
		[c,d,maxf(.8,c.distance_to(d)/3.5),PLOUGH],[d,d,2.2,DUMP],[d,d,5.,HOLD],[d,out,d.distance_to(out)/9.,BACK]]

func timed():
	s.dumped=[]
	s.life=0.
	for leg in s.path:s.life+=leg[2]
	# Stay inside the 30 to 60 seconds a ground vehicle is given.
	if s.life<32.:
		s.path[6][2]+=32.-s.life
		s.life=32.
	return true

func plan_dozer(g):
	if g.arena.area:return plan_plough(g)
	var axis=Road.FORWARD.normalized()
	var center=g.flat(g.player).dot(axis)
	var extent=g.arena.half_length
	var danger=threat(g).dot(axis)
	var best=[]
	var score=0.
	for side in [-1,1]:
		var from=clampf(center+side*11.,-extent+5.,extent-5.)
		var goal=clampf(center-side*9.,-extent+6.,extent-6.)
		# Each half of the road offers a few lines. One open half is enough.
		var ends=[]
		for half in [-1,1]:
			var pick=[INF,0.]
			for lane in [1.75,1.3,2.25,.8]:
				var x=side*(extent-1.)
				while (x-goal)*side>0. and not blocked(g,Road.street(x-side,lane*half),1.45):x-=side
				if (x-pick[0])*side<0. or is_inf(pick[0]):pick=[x,lane*half]
			ends.append(pick)
		if (from-ends[0][0])*side<6.:ends[0]=[ends[1][0]+side*3.4,ends[1][1]]
		elif (from-ends[1][0])*side<6.:ends[1]=[ends[0][0]+side*3.4,ends[0][1]]
		var length=minf((from-ends[0][0])*side,(from-ends[1][0])*side)
		if length<2.5 or maxf((from-ends[0][0])*side,(from-ends[1][0])*side)<6.:continue
		var value=length-danger*side*5.
		if best.is_empty() or value>score:
			score=value
			best=[side,from,ends]
	if best.is_empty():return false
	var side=best[0]
	var one=best[2][0]
	var two=best[2][1]
	var start=Road.street(side*(extent+4.),one[1])
	var a=Road.street(best[1],one[1])
	var b=Road.street(one[0]+side*2.,one[1])
	var c=Road.street(best[1],two[1])
	var d=Road.street(two[0]+side*2.,two[1])
	var out=Road.street(side*(extent+4.),two[1])
	s.path=legs(start,a,b,c,d,out)
	s.dir=-axis*side
	return timed()

func plan_drop(g):
	var me=g.flat(g.player)
	var to=threat(g)
	var axis=to.orthogonal()
	s.dir=axis
	s.center=me+to*5.4
	s.drops=[]
	for i in 4:s.drops.append([g.resolve(s.center+axis*(i-1.5)*3.5,.3),1.5+.2*i,0,false])
	for side in [-1,1]:s.drops.append([g.resolve(me+to*11.5+axis*side*7.,.3),1.95+.1*side,1,false])
	s.life=24.
	return true

func plan_truck(g):
	var path=g.op.military.route(g)
	if path.is_empty():return false
	s.from=path[0]
	s.to=path[1]
	var me=g.flat(g.player)
	if s.id==SIREN:
		var room=s.from.distance_to(s.to)-6.
		while room>0. and s.to.distance_to(me)<13.:
			s.to=s.to.move_toward(s.from,1.)
			room-=1.
	s.dir=s.from.direction_to(s.to)
	s.go=clampf(s.from.distance_to(s.to)/10.,1.6,5.)
	if s.id==SIREN:
		s.hp=TRUCK_HP
		s.life=s.go*2.+31.
		s.howl=s.go+2.6
		return true
	# Three works facing the threat, with gaps to fire and fall back through.
	s.build=[]
	var to=threat(g)
	for turn in [0.,.5,-.5,1.,-1.,PI]:
		var set3=[]
		for i in 3:
			var d=to.rotated(turn+(i-1)*.92)
			var p=me+d*(3.5 if i==1 else 3.8)
			var yaw=PI*.5-d.angle()
			if g.resolve(p,1.05).distance_to(p)<.01 and room_for(g,p):set3.append([p,yaw])
		if set3.size()>s.build.size():s.build=set3
		if s.build.size()==3:break
	if s.build.is_empty():return false
	s.center=me
	s.face=to
	s.life=maxf(33.,s.go*2.+22.)
	return true

func room_for(g,p):
	if g.story.spots.any(func(v):return not v.done and v.pos.distance_to(p)<2.):return false
	return g.expedition.evac.sites.all(func(v):return v.distance_to(p)>2.4)

func launch(g,id):
	if busy() or g.op.military.busy(g) or g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):return false
	s={"id":id,"t":0.}
	if not [plan_dozer,plan_drop,plan_truck,plan_truck][id].call(g):
		s={}
		return false
	build(g)
	pose(g,0.)
	g.op.s.cool=maxf(g.op.s.cool,s.life+(3. if g.op.build.perk("radio") else 6.))
	g.story.say(g,g.op.C.SUPPORT[FIRST+id][0].to_upper()+"    /    "+LINES[id])
	if id==DROP:g.sound.play("wreck")
	return true

func build(g):
	rig=[Models.dozer,Models.plane,Models.engineer,Models.siren][s.id].call(g.level)
	audio=AudioStreamPlayer.new()
	rig.root.add_child(audio)
	audio.bus="World"
	audio.stream=preload("res://old/sounds/flyby.wav")
	if s.id!=DROP:
		audio.stream=preload("res://old/sounds/motor.wav").duplicate()
		g.sound.loop(audio.stream)
	audio.volume_db=-11. if s.id==DROP else -21.
	audio.pitch_scale=.62 if s.id==DOZER else 1.
	if g.setting_fx and (s.id!=DROP or s.t<2. and not Under.at(g.arena)):audio.play()
	extra=[]
	visuals=[]
	if s.id==DROP:
		for d in s.drops:
			var n=Models.flare(g.level) if d[2] else Models.canister(g.level)
			n.visible=false
			extra.append(n)
			if d[2] and not g.reduced:
				var light=OmniLight3D.new()
				n.add_child(light)
				light.position.y=-.4
				light.light_color=Color("ffb27a")
				light.omni_range=9.
				light.light_energy=2.4
			visuals.append(g.op.elements.lane(d[0]-s.dir*1.5,s.dir,3.,.75,"cfe0b0") if not d[2] and s.t<d[1]+.8 else null)
	elif s.id==CREW:
		for i in 2:
			var man=g.make_actor(0,s.to)
			man.equip(0,[])
			man.Wardrobe.outfit(man,"a%d"%[10,0][i])
			man.visible=false
			extra.append(man)

func leave(g,dead=false):
	for n in extra+visuals+[rig.get("root")]:
		if is_instance_valid(n):n.queue_free()
	extra=[]
	visuals=[]
	rig={}
	audio=null
	s={}
	memory={}
	g.expedition.dirty=true

func at():
	if s.is_empty() or s.id==DROP:return null
	return s.get("pos",s.get("to",null))

func pose(g,dt):
	match s.id:
		DOZER:pose_dozer(g,dt)
		DROP:pose_drop(g,dt)
		_:pose_truck(g,dt)

func tick(g,dt):
	memory_tick(dt)
	works(g,dt)
	if s.is_empty():return
	if audio:audio.stream_paused=not g.setting_fx
	s.t+=dt
	if s.t>=s.life:
		leave(g)
		return
	pose(g,dt)

# ---- Dozer
func pose_dozer(g,dt):
	var t=s.t
	var i=0
	while i<s.path.size()-1 and t>s.path[i][2]:
		t-=s.path[i][2]
		i+=1
	var leg=s.path[i]
	var k=clampf(t/leg[2],0.,1.)
	if leg[3] in [DRIVE,BACK]:k=smoothstep(0.,1.,k) if leg[2]<6. else k
	var p=leg[0].lerp(leg[1],k)
	if leg.size()>4:
		if road==null:road=g.arena.area.Lane.new(s.road)
		var x=lerpf(leg[4][0],leg[4][1],k)
		p=road.at(x,leg[4][2])
		s.dir=road.dir(x)
	s.pos=p
	var body=rig.root
	var jolt=sin(s.t*23.)*.012 if leg[3]!=HOLD else 0.
	body.position=g.surface(p,jolt)
	body.rotation=Vector3(-.03*sin(s.t*5.) if leg[3]==PLOUGH else 0.,atan2(s.dir.x,s.dir.y),0.)
	body.visible=g.within_map(p).distance_to(p)<3.2
	rig.blade.position.y=lerpf(rig.blade.position.y,0. if leg[3]==PLOUGH else (.75*sin(k*PI) if leg[3]==DUMP else .42),1.-exp(-maxf(dt,.02)*7.))
	if dt<=0.:return
	if audio:audio.pitch_scale=.76 if leg[3]==PLOUGH else .6
	if leg[3]==DUMP and k>.35 and i not in s.dumped:
		s.dumped.append(i)
		var spot=p+s.dir*3.5
		if room_for(g,spot):raise(g,{"k":BERM,"p":spot,"yaw":atan2(s.dir.x,s.dir.y),"hp":TOUGH[BERM],"left":STAND[BERM],"t":0.,"wall":null})
		g.sound.play("wreck")
		for j in 8:g.pyro.emit(g.Pyro.DUST,g.surface(spot+s.dir.orthogonal()*(j-3.5)*.5,.3),Vector3(sin(j)*1.3,.7,cos(j)*1.3),1.6,.9,.1,.55)
	if leg[3] not in [DRIVE,PLOUGH]:return
	var side=s.dir.orthogonal()
	s["bite"]=s.get("bite",0.)-dt
	var strike=s.bite<=0.
	if strike:s.bite=.34
	if leg[3]==PLOUGH and strike:
		for sgn in [-1,1]:g.pyro.emit(g.Pyro.DUST,g.surface(p+s.dir*2.5+side*sgn*1.7,.2),g.world(side*sgn*1.4+s.dir*.5,.5),1.3,.8,.1,.5)
	for z in g.enemies.duplicate():
		var d=g.flat(z)-p
		var ahead=d.dot(s.dir)
		var off=d.dot(side)
		if absf(off)>2.2 or ahead<-2.3 or ahead>3.7:continue
		var away=signf(off) if absf(off)>.1 else 1.
		if z.kind!=7:z.knock=side*away*(5. if ahead>1.4 else 7.)+(s.dir*(9. if leg[3]==DRIVE else 5.5) if ahead>1.4 else Vector2.ZERO)
		# The blade shoves it out of the lane at once, so the first touch must count.
		if ahead>.5 and (z.get_meta("plough",0.)<=g.run_time_total):
			z.set_meta("plough",g.run_time_total+.34)
			g.damage(z,90 if leg[3]==DRIVE else 48,s.dir,false,true,"DOZER")
	var me=g.flat(g.player)-p
	if not g.convoy.driving and absf(me.dot(side))<2.15 and me.dot(s.dir)>-2.4 and me.dot(s.dir)<4.6:
		# The crew sees you: the blade never hurts, it only moves you aside.
		var away=signf(me.dot(side)) if absf(me.dot(side))>.05 else 1.
		g.player.position=g.surface(g.resolve(g.flat(g.player)+side*away*dt*7.5,.34))
	clear_lane(g,p+s.dir*2.3)

func clear_lane(g,p):
	for f in forts:
		if f.wall and g.arena.wreckage.distance_to_wall(p,f.wall)<1.2:f.hp=0.
	var w=g.arena.wreckage
	for wall in g.arena.walls.duplicate():
		if wall.size()<5 or p.distance_squared_to(wall[0])>40. or w.distance_to_wall(p,wall)>1.75 or not crushable(g,wall):continue
		var t=w.targets[wall[3]]
		if t.hp[wall[4]]<=0.:continue
		t.ignited=true
		w.eject(g,t,w.cut_box(t,wall[4]),s.dir,t.seeds[wall[4]])
		w.scatter(g,g.surface(wall[0],.8),s.dir,"car",t.paint,8)
		w.hit(g,t,wall[4],wall[0],t.max,s.dir,true)
		g.sound.play("metal")
		if w.breached(t):w.collapse(g,t,true)

# ---- Smoke and flares
func pose_drop(g,_dt):
	var t=s.t
	var run=(t-1.75)*15.5
	var body=rig.root
	# Under rock the air shafts let the canisters go, no plane passes.
	var under=Under.at(g.arena)
	body.visible=t<4.6 and not under
	if body.visible:
		body.position=g.world(s.center+s.dir*run,8.2+.02*run*run*float(run>0.)*.6)
		body.rotation=Vector3(-.04 if run<0. else -.12,atan2(s.dir.x,s.dir.y),.05*sin(t*2.))
		rig.prop.rotation.z=t*41.
	for i in s.drops.size():
		var d=s.drops[i]
		var n=extra[i]
		if t<d[1]:continue
		if d[2]==0:
			if d[3]:continue
			var fall=(t-d[1])/.8
			n.visible=fall<1.
			n.position=g.world(d[0]-s.dir*(1.-fall)*3.,(3.6 if under else 7.6)*(1.-fall*fall)+.2)
			n.rotation=Vector3(fall*7.,i,fall*3.)
			if fall>=1.:
				d[3]=true
				if is_instance_valid(visuals[i]):visuals[i].queue_free()
				g.op.elements.start({"k":"smoke","p":d[0],"dir":Vector2.DOWN,"left":16.5,"r":3.1})
				g.sound.warning("crush",d[0]-g.flat(g.player),-10.)
			continue
		var age=t-d[1]
		d[3]=t<s.life-1.5
		n.visible=d[3]
		n.position=g.surface(d[0]+Vector2(sin(age*1.1+i),cos(age*.9))*.35,maxf(1.1,(3.4 if under else 7.)-age*.62))
		n.rotation=Vector3(.12*sin(age*1.7),age*.3,.12*cos(age*1.4))
		if n.visible and int(age*14.)!=int((age-_dt)*14.):
			var at=n.position-Vector3.UP*.35
			for j in 2:g.particle(at,Vector3(sin(age*31.+j*2.)*1.7,-1.4,cos(age*27.+j)*1.7),.06,"ffe0a0",.6,true)
			g.op.elements.vapor.puff(g,at+Vector3.UP*.5,Vector3(-.7,1.5,.2),.95,1.1,"d9a583",.4)

# ---- Trucks
func pose_truck(g,dt):
	var t=s.t
	var arrive=1.-smoothstep(0.,s.go,t)
	var out=smoothstep(s.life-s.go,s.life,t)
	var p=s.to.lerp(s.from,arrive+out)
	s.pos=p
	var body=rig.root
	body.position=g.surface(p,.015*sin(t*19.)*float(arrive+out>.01))
	body.rotation.y=atan2(s.dir.x,s.dir.y)
	body.visible=g.within_map(p).distance_to(p)<3.2
	for w in rig.wheels:w.rotation.x=-p.distance_to(s.to)/.5
	if s.id==CREW:crew(g,dt)
	else:siren(g,dt)

# Each engineer hauls and stacks, two at a time, then both patch what stands.
func crew(g,dt):
	var t=s.t-s.go
	var door=s.to+s.dir.orthogonal()*1.6
	for i in 2:
		var man=extra[i]
		var goals=[]
		for k in range(i,s.build.size(),2):
			var b=s.build[k]
			goals.append([b[0]+b[0].direction_to(s.center)*.95,b[0],2.+4.6*(k/2),k])
		var end=s.life-s.go*2.-1.8
		var from=door+s.dir*(i*2.-1.)*.7
		var p=from
		var look=s.face
		var moving=0.
		var working=false
		for goal in goals:
			var begin=goal[2]-1.6
			if t<begin:break
			var k=clampf((t-begin)/1.6,0.,1.)
			var old=p
			p=p.lerp(goal[0],k)
			look=(goal[0]-old) if k<1. else (goal[1]-p)
			moving=old.distance_to(goal[0])/1.6 if k<1. else 0.
			working=k>=1. and t<goal[2]+3.2
		if t>end:
			var k=clampf((t-end)/1.8,0.,1.)
			look=from-p
			moving=p.distance_to(from)/1.8
			p=p.lerp(from,k)
			working=false
		man.visible=t>.3 and t<end+1.7
		man.position=g.surface(p)
		if look.length()>.01:man.rotation.y=lerp_angle(man.rotation.y,atan2(look.x,look.y),1.-exp(-maxf(dt,.03)*11.))
		man.load_motion=.5+.5*sin(t*9.) if working else 0.
		man.animate(dt,minf(moving,4.6),0.)
		if working and dt>0. and int(t*3.)!=int((t-dt)*3.):
			g.sound.warning("metal" if int(t*3.)%2 else "crush",p-g.flat(g.player),-22.,1.3)
			for j in 3:g.particle(g.surface(p.lerp(goals[0][1] if goals else p,.5),.7),Vector3(sin(t*40.+j)*1.6,1.8,cos(t*33.+j)*1.6),.05,"d9c79a",.4,true)
	if dt<=0.:return
	s["made"]=s.get("made",[])
	for k in s.build.size():
		if k in s.made or t<2.+4.6*(k/2):continue
		s.made.append(k)
		var b=s.build[k]
		raise(g,{"k":BAGS,"p":b[0],"yaw":b[1],"hp":TOUGH[BAGS],"left":STAND[BAGS],"t":0.,"wall":null})
	if not s.has("gun") and t>10.4:
		s["gun"]=true
		if g.op.team.add(g,0,0,s.center+s.face*1.8,46.,"military"):g.sound.play("reload")
	s["mend"]=s.get("mend",0.)-dt
	if t>10. and s.mend<=0.:
		s.mend=1.
		for f in forts:f.hp=minf(TOUGH[f.k],f.hp+9.)
		for u in g.op.team.units:
			if u.family<2 and g.flat(u.node).distance_to(s.center)<9.:u.hp=mini(u.maxhp,u.hp+6)

func calling():return not s.is_empty() and s.id==SIREN and s.t>s.go+1. and s.t<s.life-s.go-1.

func siren(g,dt):
	var up=smoothstep(s.go,s.go+1.2,s.t)-smoothstep(s.life-s.go-1.2,s.life-s.go,s.t)
	rig.mast.position.y=1.35+1.1*up
	rig.mast.rotation.y=s.t*.8*up
	if dt<=0. or not calling():return
	var me=g.flat(g.player)
	s["blare"]=s.get("blare",0.)-dt
	if s.blare<=0.:
		s.blare=1.9
		g.sound.warning("alarm",s.to-me,-9.,.7)
		g.op.threat.noise(s.to,"siren",LURE,6.,2.2)
		wave(g,.6)
	for z in g.enemies:
		var d=g.flat(z).distance_to(s.to)
		if d<2.6:
			s.hp-=dt*(24. if z.kind==7 else (9. if z.kind==6 else 4.5))
			if z.cooldown<=0.:
				z.swipe=.35
				z.cooldown=.9
	if s.t>=s.howl:
		s.howl=s.t+HOWL
		g.sound.warning("howl",s.to-me,-4.,.5)
		g.sound.impact(s.to-me,.5)
		wave(g,1.)
		for z in g.enemies.duplicate():
			var q=g.flat(z)
			if q.distance_to(s.to)>4.9:continue
			if z.kind!=7:z.knock=s.to.direction_to(q)*12.
			g.damage(z,34,s.to.direction_to(q),false,false,"SIREN TRUCK")
	if s.hp<=0.:
		var p=s.to
		leave(g)
		g.arena.wreckage.scatter(g,g.surface(p,1.2),Vector2.ZERO,"car","8d8a74",22)
		g.fx_field.kindle(g,p,1.6,16.)
		g.fx_field.hint(g,"SIREN TRUCK LOST","metal",p)
		g.detonate(p,3.6,140,true,"SIREN TRUCK")

# Four broken wedges leave the horns. No closed outline.
func wave(g,power):
	var verts=PackedVector3Array()
	var colors=PackedColorArray()
	for i in 4:
		var a=i*PI*.5+s.t*.8
		for k in 3:
			var r=1.5+k*1.25
			for side in [-1,1]:
				var tip=Vector3(sin(a),0,cos(a))*r
				var b=a+side*.34
				Models.Marks.strip(verts,colors,tip,Vector3(sin(b),0,cos(b))*(r-.42),.12,.03,Color("ffd9a0",.75*power),Color("ff7a45",.1))
	var n=MeshInstance3D.new()
	n.mesh=Models.Marks.shape(verts,colors)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(n)
	n.position=g.surface(s.to,.5)
	visuals.append(n)
	extra.append(n)
	n.set_meta("age",0.)

func memory_tick(dt):
	for n in visuals.duplicate():
		if not is_instance_valid(n) or not n.has_meta("age"):continue
		var age=n.get_meta("age")+dt
		n.set_meta("age",age)
		n.scale=Vector3.ONE*(.45+1.15*sqrt(age/.75))
		if age>.75:
			visuals.erase(n)
			extra.erase(n)
			n.queue_free()

# ---- Works left on the ground
func raise(g,f):
	f["max"]=TOUGH[f.k]
	forts.append(f)
	var n=Models.berm(g.level) if f.k==BERM else Models.sandbags(g.level)
	n.rotation.y=f.yaw
	f["n"]=n.get_instance_id()
	settle(g,f)

func settle(g,f):
	var n=instance_from_id(f.n)
	var up=smoothstep(0.,1.6 if f.k==BERM else 3.,f.t)*smoothstep(0.,1.4,f.left)
	n.position=g.surface(f.p,(up-1.)*1.35)
	n.rotation.z=.03*sin(f.t*17.)*(1.-up)
	if up>.55 and f.wall==null and f.left>1.4:
		# Four entries mark a low wall: it stops bodies, bullets pass above.
		f.wall=[f.p,f.yaw,WORK[f.k],-1]
		g.arena.walls.append(f.wall)
		g.op.elements.rebuild()

func works(g,dt):
	gnaw-=dt
	var bite=gnaw<=0.
	if bite:gnaw=.25
	for f in forts.duplicate():
		f.t+=dt
		f.left-=dt
		if f.t<3.2 or f.left<1.5:settle(g,f)
		if bite and f.wall:
			for z in g.enemies:
				if z.kind==8 or g.flat(z).distance_squared_to(f.p)>9.:continue
				if g.arena.wreckage.distance_to_wall(g.flat(z),f.wall)>.62*z.scale.x:continue
				f.hp-=1.6 if z.kind<6 else 6.
				if z.cooldown<=0.:
					z.swipe=.35
					z.cooldown=.9
		if f.hp>0. and f.left>0.:continue
		if f.wall:
			g.arena.walls.erase(f.wall)
			g.op.elements.rebuild()
		if f.hp<=0.:g.arena.wreckage.scatter(g,g.surface(f.p,.6),threat(g)*-1.,"bags","7d6143" if f.k==BERM else "a08d62",9)
		instance_from_id(f.n).queue_free()
		forts.erase(f)
		g.expedition.dirty=true

func pressure(g,p,r,amount):
	for f in forts:
		if not f.wall:continue
		var d=g.arena.wreckage.distance_to_wall(p,f.wall)
		if d<r:f.hp-=amount*.55*(1.-.7*d/r)

# ---- What the infected do about it. Returns a walk vector, or null.
func steer(g,z,p,dist,dt):
	var luring=calling()
	var masked=not g.op.elements.clouds.is_empty()
	if not luring and not masked and (s.is_empty() or s.id!=DROP):return null
	if z.kind==7 or dist<2.2 or z.rush>0. or z.has_meta("nest") or z.has_meta("sleep"):return null
	var id=z.get_instance_id()
	var note=memory.get(id)
	if note==null or note[0]<=0.:
		note=[.2,decide(g,z,p,dist,luring,masked)]
		memory[id]=note
	note[0]-=dt
	if note[1]==null:return null
	if note[1][1]:
		# Out of sight it can neither aim nor leap.
		z.cooldown=maxf(z.cooldown,.3)
		z.variant_timer=maxf(z.variant_timer,.5)
		if z.has_meta("ability"):z.set_meta("ability",maxf(z.get_meta("ability"),.6))
	return note[1][0]

func decide(g,z,p,dist,luring,masked):
	if luring:
		var d=p.distance_to(s.to)
		if d<2.1:return [Vector2.ZERO,false]
		if d<LURE and (dist>3. or d<dist):
			var dir=p.direction_to(s.to)
			if g.shot_limit(p,dir,d)>=d-1.2:return [dir,false]
	var blind=masked and g.op.elements.hides(p,g.flat(g.player))
	if not s.is_empty() and s.id==DROP:
		for item in s.drops:
			if item[2]!=1 or not item[3]:continue
			var d=p.distance_to(item[0])
			if d>(20. if blind else 9.) or not blind and dist<6.:continue
			if d<1.4:return [Vector2.ZERO,blind]
			var dir=p.direction_to(item[0])
			if g.shot_limit(p,dir,d)>=d-.5:return [dir,blind]
	if blind:return [Vector2.from_angle(z.get_instance_id()%628*.01+g.run_time*.45)*.42,true]
	return null

# ---- Map and screen
func pins(h,pin):
	for r in h.game.op.elements.props:
		if r.hp<=0.:continue
		var at=pin.call(r.p)
		h.poly([at-Vector2(0,8),at+Vector2(8,6),at+Vector2(-8,6)],h.INK)
		h.poly([at-Vector2(0,5),at+Vector2(5,4),at+Vector2(-5,4)],"ffd34d")
	for f in forts:
		var a=Vector2(WORK[f.k].x,0).rotated(-f.yaw)
		h.line(pin.call(f.p-a),pin.call(f.p+a),"d8cba4",4.)
	if s.is_empty():return
	var at=pin.call(s.center if s.id==DROP else s.pos)
	Atlas.diamond(h,at,12.,TINT[s.id])
	h.label(SHORT[s.id],at-Vector2(0,24),16,TINT[s.id])

func overlay(h):
	var g=h.game
	for f in forts:
		if f.hp>=f.max or f.hp<=0.:continue
		var loc=g.screen(f.p,1.7)
		h.rect(loc-Vector2(22,2),44,4,"171614")
		h.rect(loc-Vector2(22,2),44*f.hp/f.max,4,"d8cba4")
	if s.is_empty():return
	var left=ceili(s.life-s.t)
	if s.id==DROP:
		if s.t<3.:h.waypoint(s.center,SHORT[DROP],TINT[DROP],true)
		return
	h.waypoint(s.pos,SHORT[s.id]+"    /    %ds"%left,TINT[s.id],true)
	if s.id==SIREN and s.hp<TRUCK_HP:
		var loc=g.screen(s.pos,4.6)
		h.rect(loc-Vector2(34,3),68,6,"171614")
		h.rect(loc-Vector2(34,3),68*maxf(0.,s.hp)/TRUCK_HP,6,TINT[SIREN])
