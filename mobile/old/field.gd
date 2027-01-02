extends RefCounted
const Geo=preload("res://old/geometry.gd")
const District=preload("res://old/district.gd")
var oil=[]
var alarms=[]
const FIRE_RADIUS=.87
var fires=[]
var burning_debris=[]
var smoke=[]
var warnings=[]
var alarmed={}
var wet=[]
var reactions=preload("res://old/reactions.gd").new()
var injury=Vector2.ZERO
var shout=0.
var rustle=2.7
var last_rasp=0
var interval=0.
var plume_interval=0.
var warning=""
var caption_time=0.
var hit_time=0.
var spread=0.
var barrel_heat=0.
var rumble=0.
var region=-1
var pump_leaks={}
var power_cut=0.
var bright=[]
var countdown=0.
var quiet=0.
var stats={"shots":0,"hits":0,"crits":0,"explosions":0,"damage":0,"max_ms":0.}

func hint(game,text,sound_key,p):
	caption_time=1.72
	warning=text
	game.sound.warning(sound_key,p-game.flat(game.player))
	game.sound.duck=1.15

func marker(game,p,color,y):
	var light=OmniLight3D.new()
	game.level.add_child(light)
	light.position=game.world(p,y)
	light.omni_range=4.2
	light.light_color=Color(color)
	light.light_energy=1.37
	return light

func track(game,dt):
	var pos=game.flat(game.player)
	if reactions.patches:reactions.tick(game,dt)
	hit_time=maxf(0,hit_time-dt)
	caption_time=maxf(0,caption_time-dt)
	spread=move_toward(spread,0,dt*2.71)
	barrel_heat=move_toward(barrel_heat,0,dt*.48)
	shout-=dt
	interval-=dt
	rumble-=dt
	quiet+=dt
	game.sound.mix_threat(dt,game.enemies.size(),is_instance_valid(game.current_boss) and game.current_boss.health>0,game.player.health,game.arena.night or power_cut>0. or (region==2 and stage_seen==2))
	if game.story_mode and game.story.relics.tape:game.sound.music.pitch_scale=.88
	if shout<=0 and game.mode!="range" and not game.enemies.is_empty():
		shout=3.26
		var near=game.nearest(pos,5.3)
		if near:game.sound.warning("howl",game.flat(near)-pos,-17,.92 if near.kind==8 else .63)
	# A rasp comes from a real enemy behind the aim cone during a lull.
	rustle-=dt
	if rustle<=0. and game.mode!="range" and game.sound.effects:
		rustle=1.1
		if barrel_heat<.19 and shout>1.6 and not game.enemies.is_empty():
			var offset=Vector2.ZERO
			var best=13.
			for z in game.enemies:
				if z.health<=0 or not z.visible:continue
				var d=game.flat(z)-pos
				if d.length()<3. or d.length()>best or d.normalized().dot(game.aim)>.22:continue
				offset=d
				best=d.length()
			if best<13.:
				last_rasp=1-last_rasp
				game.sound.warning("rasp"+str(last_rasp),offset,-11.-best*.43,.88+best*.016)
				rustle=5.8+best*.44
	if interval<=0:
		interval=.103
		if barrel_heat>.44:
			var vent=game.player.position+game.world(game.aim*1.13,1.38)
			game.particle(vent,Vector3(-.28,.96,0),.13,"837059",.58,false)
		for a in alarms:
			a[1].light_energy=3.91 if int(a[2]*6)%2 else 0.
	plume_interval-=dt
	if plume_interval<=0.:
		plume_interval=.225 if game.reduced else .163
		for f in fires:
			game.pyro.flame(game.surface(f[0],.31),1.15)
		for f in burning_debris:
			var intensity=f[2]*smoothstep(0.,2.1,f[1])
			var center=game.surface(f[0],.36)
			var phase=f[1]*6.+f[0].x
			var sway=game.world(Vector2.from_angle(phase)*.31*intensity)
			game.pyro.flame(center+sway,maxf(.07,intensity))
			if cos(phase)>.05:
				game.pyro.smoke(center+Vector3.UP*.86,.7+intensity,Vector3(-1.13,2.28,.26))
				game.particle(center+sway,Vector3(-.68,2.43,.27),.047,"ffb239",1.48,false)
		for s in smoke:
			var source=game.surface(s[0],.91)
			game.pyro.smoke(source,1.07+s[2]*.81)
	for i in range(burning_debris.size()-1,-1,-1):
		burning_debris[i][1]-=dt
		if burning_debris[i][1]<=0:burning_debris.remove_at(i)
	for s in smoke.duplicate():
		s[1]-=dt
		if s[1]<=0:smoke.erase(s)
	for a in alarms.duplicate():
		a[2]-=dt
		if a[2]<=0:
			a[1].queue_free()
			alarms.erase(a)
	for f in fires.duplicate():
		f[1]-=dt
		f[2]-=dt
		if f[2]<=0:
			f[2]=.26
			game.blast(f[0],1.16,17)
			if game.pilot!=3 and pos.distance_to(f[0])<FIRE_RADIUS:game.injure(6,"FIRE",f[0],f[3])
			game.op.team.strike(game,f[0],FIRE_RADIUS,6,"fire",f[3])
			ignite(game,f[0],1.42,f[3])
			for barrel in game.arena.barrels.duplicate():
				if barrel[0].distance_to(f[0])<1.13:game.explode(barrel,f[3])
		if f[1]<=0:fires.erase(f)
	for w in warnings.duplicate():
		w[0]-=dt
		if w[0]<=0:
			warnings.erase(w)
			match w[1]:
				"fuel":
					game.burst(w[2],1.15)
					stats.explosions+=1
					ignite(game,w[2],3.34)
					game.blast(w[2],3.41,114)
					game.sound.play("boom")
					fire(game,w[2],3.9)
				"glass":game.sound.warning("ice",w[2]-pos,-21,1.39)
				"echo":game.sound.warning(w[3] if game.sound.samples.has(w[3]) else "gun_"+w[3],w[2]-pos,-29,.81)
				"pole":
					var node=w[3]
					node.rotation.z=-1.48
					game.blast(w[2]+Vector2.RIGHT*2.27,2.49,86)
					game.op.elements.cable(w[2]+Vector2.RIGHT*.6)
					game.sound.play("metal")
		elif w[1]=="pole":w[3].rotation.z=-1.48*pow(1-w[0]/.64,2)
	if power_cut>0:
		power_cut-=dt
		if power_cut<=0:
			for light in bright:light.light_energy=1.83
	if region>=0 and game.mode!="expedition":district_tick(game,dt)

# Smouldering debris is separate from hazardous fuel, so a broken doorway stays usable.
func kindle(game,p,size,life):
	if wet.any(func(s):return p.distance_to(s)<3.5):return
	for f in burning_debris:
		if f[0].distance_squared_to(p)<.46:
			f[1]=maxf(f[1],life)
			f[2]=maxf(f[2],size)
			return
	if burning_debris.size()>=(12 if game.reduced else 28):
		var dying=0
		for i in burning_debris.size():
			if burning_debris[i][1]<burning_debris[dying][1]:dying=i
		if burning_debris[dying][1]>=life:return
		burning_debris.remove_at(dying)
	burning_debris.append([p,life,size])

func fire(game,p,life,attacker="",tick_left=.15):
	if wet.any(func(s):return p.distance_to(s)<3.5):return
	if fires.any(func(s):return p.distance_to(s[0])<.7):return
	fires.append([p,life,tick_left,attacker])
	smoke.append([p,life,.59])
	game.stain(p,1.63,"362b23",29.)

func ignite(game,p,r,attacker=""):
	for s in oil.duplicate():
		if s[0].distance_to(p)<r:
			oil.erase(s)
			s[1].queue_free()
			fire(game,s[0],4.6,attacker)

func extinguish(p,r):
	for list in [smoke,fires,burning_debris]:
		for item in list.duplicate():
			if item[0].distance_to(p)<r:list.erase(item)
	for w in warnings.duplicate():
		if w[1]=="fuel" and w[2].distance_to(p)<r:warnings.erase(w)

func leak(game,p,dir):
	for i in 8:
		var place=game.resolve(p+dir*(i*.81)+dir.orthogonal()*sin(i*1.37)*.29,.06)
		add_oil(game,place)

func impact(game,t,index,p,dir,broken):
	var id=t.bounds[0][3]
	if broken:game.air.breach(game,t,p)
	if t.kind=="car" and not alarmed.has(id) and t.get("state",0)!=3 and not t.has("tiny"):
		alarmed[id]=true
		alarms.append([t.pos,marker(game,t.pos,"ff6524",2.14),4.7])
		hint(game,"CAR ALARM","alarm",p)
	if t.kind=="pump" and not pump_leaks.has(id):
		pump_leaks[id]=true
		leak(game,p,-dir if dir.length()>.01 else Vector2.DOWN)
	if not broken:return
	match t.kind:
		"car","pump":
			if (index==0 or t.kind=="car" and (index==1 or index>=t.bounds.size()-2)) and not t.ignited:
				t.ignited=true
				warnings.append([1.26,"fuel",p])
				smoke.append([p,2.3,1.05])
				hint(game,"FUEL IGNITING","metal",p)
			if t.kind=="car":
				for actor in game.enemies:
					var delta=game.flat(actor)-p
					if delta.dot(dir)>0 and absf(delta.cross(dir))<.81 and delta.length()<5.:
						actor.knock=dir*10
						actor.frozen=.81
		"house":
			warnings.append([.18,"glass",p])
			if game.mode=="story" and game.enemies.size()<16:
				for i in 2:game.spawn(1+i,game.resolve(p+dir*(1.2+i),.45))
		"pole":
			var post=Geo.new()
			post.rod(Vector3.ZERO,Vector3(0,4.57,0),.101,"645e55",.71)
			post.box(Vector3(0,4.51,0),Vector3(.47,.36,.381),"39332e")
			var node=post.build(game.level)
			node.position=game.surface(p,.156)
			warnings.append([.64,"pole",p,node])

func fired(game,start,dir,reach,key):
	stats.shots+=1
	quiet=0.
	barrel_heat=minf(1.34,barrel_heat+.128)
	spread=minf(1.,spread+(.91 if key=="shotgun" else .188))
	if game.vibration and game.controller and rumble<=0:
		Input.start_joy_vibration(0,.031,.195 if key=="shotgun" else .084,.045)
		rumble=.069
	if region in [2,4,7,8] and warnings.size()<8:warnings.append([.12,"echo",start,key])
	var hot=game.mix.live(game) and game.mix.elements(game.gun).any(func(r):return r[0]==0)
	if hot or game.gun in [3,13,15,16]:
		game.arena.timber.scorch(game,start+dir*game.shot_limit(start,dir,reach))
		for spill in oil.duplicate():
			var delta=spill[0]-start
			if delta.dot(dir)>0 and delta.dot(dir)<reach and absf(delta.cross(dir))<.91:ignite(game,spill[0],1.15)
	if game.op.enabled:game.op.elements.fired(start,dir,reach,hot or game.gun in [3,13,15,16,18,25,27,28] or game.op.build.s.mod==3 or game.power(14) or game.power(11))
	if game.op.enabled and not wet.is_empty():
		reactions.fire(game,start,dir,reach,wet)
	elif game.gun==18:
		for w in wet:
			var along=(w-start).dot(dir)
			if along<=0. or along>reach or absf((w-start).cross(dir))>=2.5:continue
			game.chain(w,39,6)


var stage_seen=-1
var storm=0.
var pulse=0.
var surge=[]
var defense
var embers=0.
var motor
var caravan=[]
var move_time=0.
var stationary=0.
var last_place=Vector2.ZERO

func stage_change(game,restored=false):
	var step=game.story.stage
	stage_seen=step
	if stage_seen<1:return
	if region in [1,2,10] and step==3:
		for j in [-1,0,1]:
			var beacon=marker(game,District.street(8*j,-3.8),"ffdf9c",2.58)
			beacon.omni_range=7.
			bright.append(beacon)
	if region==2 and step==2:
		game.arena.lighting(true)
		game.lamp.visible=true
		hint(game,"GRID DOWN   /   FIND SECURITY","alarm",Vector2.ZERO)
	elif region==2 and step==3:
		game.arena.lighting(false)
	if region==4 and step==2 and not restored:
		for t in game.arena.wreckage.targets:
			if t.kind!="car":continue
			var j=t.bounds.size()-1
			var door=t.bounds[j][0]
			game.arena.wreckage.hit(game,t,j,door,220,District.FORWARD)
			for i in 5:game.spawn(1+i,game.resolve(door+Vector2.from_angle(i*1.25)*1.51,.41))
			hint(game,"PRISON BREAK","alarm",door)
			break
	if region==5 and step>=2:
		embers=10.
		if step==2 and not restored:
			for j in [-1,0,1]:fire(game,District.street(-6.+j*1.66,6.),9.)
	if region==6 and step==3:
		var g=Geo.new()
		for i in 3:g.solid(Vector3(0,i*.22,0),Vector3(2.34,.22,2.34),"aa4023" if i!=1 else "312f35",1.,Vector3.ZERO,12)
		for j in [-1,1]:g.rod(Vector3(j*.88,.35,0),Vector3(0,2.17,0),.065,"b09067")
		g.rod(Vector3(0,2.1,0),Vector3(0,8,0),.073,"6b6253")
		motor=g.build(game.level)
		motor.position=game.world(District.street(-4.,-2.),2.64)
		marker(game,game.flat(motor),"67b6ff",.74)
	if region==7 and step==3 and not restored:
		storm=2.3
		hint(game,"BRIDGE COLLAPSE   /   KEEP MOVING","alarm",District.street(9,0))
	if region==9 and step==3:
		if not restored:hint(game,"SPILLWAY OPEN   /   HIGH WATER","alarm",Vector2.ZERO)
		for j in 7:
			var center=District.street(j*3.7-11.,0)
			wet.append(center)
			extinguish(center,3.)
		var stream=MeshInstance3D.new()
		stream.mesh=PlaneMesh.new()
		stream.mesh.size=Vector2(26.,6.85)
		stream.material_override=ShaderMaterial.new()
		stream.material_override.shader=preload("res://old/flood.gdshader")
		stream.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stream.position=Vector3.UP*.025
		stream.rotation.y=-District.FORWARD.angle()
		game.level.add_child(stream)
		if defense:defense.position.y=.085
		for j in 18:
			var foam=game.object("a8dce4")
			foam.scale=Vector3(.32+j%3*.24,.043,.068)
			foam.rotation.y=-District.FORWARD.angle()
			surge.append(foam)
	if region==10 and step==3:
		countdown=4.62
	if region==11 and step==3:
		for j in [-1,1]:
			for i in 5:
				var l=marker(game,District.street(i*6-12,4.67*j),"ffb646",.4)
				l.omni_range=2.6
				bright.append(l)
		game.unlock("FIRST LIGHT")
	if region==5 and step==3:
		for i in 3:
			var g=game.arena.car(Vector2.ZERO,0.,["77603d","ded5bc","6b764f"][i],true,i==1,true)
			var truck=g.build(game.level)
			truck.rotation.y=PI*.5-District.FORWARD.angle()
			truck.visible=false
			caravan.append(truck)

func district_tick(game,dt):
	var p=game.flat(game.player)
	if game.story.stage!=stage_seen:stage_change(game)
	if p.distance_to(last_place)>1.67:
		last_place=p
		stationary=0.
	stationary+=dt
	if stationary>9 and stage_seen<3 and game.enemies.size()<18 and region>0:
		stationary=0.
		game.spawn(8,game.resolve(p-game.aim*7.45,.43))
		hint(game,"HOUND BEHIND YOU","howl",p-game.aim*7.45)
	if embers>0:
		embers-=dt
		pulse-=dt
		if pulse<=0:
			pulse=.084
			for i in 3:
				var offset=Vector2.from_angle(embers*3+i*2.1)*(3+i)
				game.particle(game.world(p+offset,4.),Vector3(2.15,-1.56,-.98),.114,"ff942e",2.44,false)
	if stage_seen!=3:return
	move_time+=dt
	var guarding=game.story.guard_time<game.story.guard_goal
	if defense:defense.visible=guarding
	if region in [5,7] and guarding:
		game.story.target=District.street(2.87*sin(move_time*.66),.36)
		if defense:defense.position=game.world(game.story.target,defense.position.y)
	elif not guarding:
		game.story.target=Vector2.ZERO
	for i in caravan.size():
		var truck=caravan[i]
		var d=move_time*6.-18-i*6.82
		truck.visible=absf(d)<20.
		if truck.visible:
			truck.position=game.world(District.street(d,-2.34))
			game.blast(game.flat(truck),1.54,92)
	if motor:
		motor.position.y=2.79+sin(move_time*3)*.24
		pulse-=dt
		if pulse<=0:
			pulse=3.34
			game.sound.warning("shock",game.flat(motor)-p)
			for z in game.enemies:
				var delta=game.flat(motor)-game.flat(z)
				if z.kind!=7 and delta.length()<8.9:
					z.knock=delta.normalized()*18
					z.frozen=1.75
					game.beam(motor.position,z.position+Vector3.UP,.039,"89cfff",.264)
	if storm>0:
		storm-=dt
		if storm<=0:
			for j in [-1,1]:game.detonate(District.street(j*9,0),3.87,145,true)
	if not surge.is_empty():
		var axis=District.FORWARD.normalized()
		for i in surge.size():
			surge[i].position=game.world(District.street(fposmod(i*3.16+move_time*6.,24.)-12.,(i%6)-2.5),.156+.05*sin(6*move_time+i))
		if absf(p.cross(axis))<2.75 and game.gear!=0:game.player.position=game.world(game.resolve(p+axis*dt*.93,.34))
		for z in game.enemies:
			if absf(game.flat(z).cross(axis))<2.81:z.knock+=axis*dt*12.
	if countdown>0:
		countdown-=dt
		if countdown<=0 and game.story.guard_time<game.story.guard_goal:
			countdown=7.6
			power_cut=2.56
			for light in bright:light.light_energy=0
			game.dark_time=power_cut
			hint(game,"POWER SURGE","shock",Vector2.ZERO)
			for i in 3:game.spawn(3,game.resolve(District.street(-10+i*1.58,1.4),.37))


func pack():
	var hot=[]
	for event in warnings:
		if event[1]=="fuel":hot.append(event.duplicate())
	return {"patches":reactions.pack(),"oil":oil.map(func(entry):return entry[0]),"fires":fires.duplicate(true),"burning_debris":burning_debris.duplicate(true),"warnings":hot,"sounds":alarmed.duplicate(),"leaks":pump_leaks.duplicate(),"moving":move_time,"storm":storm,"embers":embers,"stats":stats.duplicate()}

func unpack(game,data):
	if data.is_empty():return
	for r in data.get("patches",[]):
		for p in wet:
			if r.pos.distance_squared_to(p)>.0001:continue
			var patch=r.duplicate(true)
			patch.pos=p
			reactions.create(game,patch)
			break
	alarmed=data.sounds
	pump_leaks=data.leaks
	move_time=data.moving
	storm=data.storm
	embers=data.embers
	stats=data.stats
	for p in data.oil:add_oil(game,p)
	burning_debris=data.get("burning_debris",[]).duplicate(true)
	for source in data.fires:fire(game,source[0],source[1],source[3] if source.size()>3 else "",source[2])
	for source in data.warnings:
		warnings.append(source.duplicate())
		smoke.append([source[2],source[0],1.05])
		hint(game,"FUEL IGNITING","metal",source[2])

func add_oil(game,p):
	var trail=game.object("453b36")
	trail.position=game.surface(p,.047)
	trail.scale=Vector3(1.21,.027,1.09)
	oil.append([p,trail])

