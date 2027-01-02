extends RefCounted

# Shock front and dust share the same clock. This applies momentum, not
# another damage roll. The fracture system still decides which bay breaks.
const DURATION=.76
const SIZE=6.38
var waves=[]
var camera_kick=Vector2.ZERO
var punch_age=1.
var pulse=0.
var cooldown=0.

static func radius(t):
	return .043+.957*(1.-pow(1.-clampf(t,0.,1.),2.35))

static func arrival(fraction):
	var ratio=clampf((fraction-.043)/.957,0.,1.)
	return DURATION*(1.-pow(1.-ratio,1./2.35))

func start(game,p,scale_factor):
	var r=SIZE*scale_factor
	var wave={"origin":p,"range":r,"age":0.,"strength":scale_factor,"hit":{},"resting":game.arena.wreckage.loose_near(p,r)}
	waves.append(wave)
	if waves.size()>12:waves.pop_front()
	var offset=p-game.flat(game.player)
	if game.state=="flight":offset=Vector2.ZERO
	var weight=minf(1.,scale_factor*clampf(1.2-offset.length()*.064,.12,1.))
	if cooldown<=0 or weight>pulse+.31:
		game.sound.impact(offset,weight)
		cooldown=.11
		if game.state=="play" and weight>.29:
			punch_age=0.
			pulse=weight
			camera_kick=-offset.normalized() if offset.length()>.01 else Vector2.DOWN
			if game.vibration:
				if game.controller:Input.start_joy_vibration(0,.57*weight,.35*weight,.19)
				if game.mobile:Input.vibrate_handheld(roundi(44*weight))

func camera_offset():
	if punch_age>=.51:return Vector2.ZERO
	var t=punch_age/.51
	return camera_kick*(.193*pulse*sin(t*TAU*1.27)*pow(1.-t,2.17))

func update(game,dt):
	punch_age+=dt
	cooldown-=dt
	for w in waves.duplicate():
		w.age+=dt
		var reach=w.range*radius(w.age/DURATION)
		for z in game.enemies:
			if not z.visible or z.health<=0 or w.hit.has(z.get_instance_id()):continue
			var d=game.flat(z)-w.origin
			var length=d.length()
			if length>reach:continue
			w.hit[z.get_instance_id()]=true
			if length<.01:continue
			var dir=d/length
			var force=clampf((1.-length/w.range)*w.strength,0.,1.1)
			if game.shot_limit(w.origin,dir,length)<length-.16:force*=.18
			if z.kind==7:force*=.28
			elif z.kind==6 or z.shield>0:force*=.62
			z.knock=(z.knock+dir*force*12.7).limit_length(14.5)
			z.stagger=maxf(z.stagger,force*.75)
			if force>.32:
				z.rush=0.
				z.cooldown=maxf(z.cooldown,.39)
		for f in game.arena.wreckage.flying:
			var part=f[0]
			var key=part.get_instance_id()
			if w.hit.has(key):continue
			var d=game.flat(part)-w.origin
			if d.length_squared()>reach*reach:continue
			w.hit[key]=true
			var dir=d.normalized() if d.length()>.03 else Vector2(f[1].x,f[1].z).normalized()
			var amount=(1.-d.length()/w.range)*minf(1.34,w.strength)
			if part.has_meta("large_piece"):amount*=.46
			f[1]+=game.world(dir*4.6,1.42)*amount
			f[3]+=amount*2.21
		for item in w.resting:
			if item[1]>reach or item[2]:continue
			item[2]=true
			game.arena.wreckage.kick(item[0],w.origin,w.strength*(1.-item[1]/w.range))
		if w.age>=DURATION:waves.erase(w)

