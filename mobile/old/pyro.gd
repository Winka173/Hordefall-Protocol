extends RefCounted
# The blast clock is independent from damage, debris physics and camera shake.
const Shock=preload("res://old/shock.gd")
var shock=Shock.new()
enum { SMOKE, BALL, TONGUE, DUST, HALO, WAVE, BURST_SMOKE, BURST_BALL }
# Separate the impact from the ongoing fire so a chain reaction cannot evict the burning wreck.
const LIMITS=[64,66,84,74,26,12,57,44]
const LOW_LIMITS=[22,22,38,27,13,6,28,22]
const LAYERS=[SMOKE,BALL,TONGUE,DUST,HALO,WAVE,SMOKE,BALL]
const FIRE_NOISE=preload("res://old/fire_noise.png")
var groups=[]
var rng=RandomNumberGenerator.new()
var low=false
var lights=[]
var glow
var warm_time=0.
var seconds=0.
var scuffs=0.
var fire_lights=[]
var ember_clock=0.
var ember_index=0
var recent=[]
# The shared wind, set by air.gd. Flames were drawn for a calm (-.94, .26).
var breeze=Vector3(-.94,0.,.26)
var tone=Vector3.ONE
# Burning pieces thrown out of a blast: place, speed, seconds left, clock, size.
var flyers=[]
# Short coloured light of an element: light, seconds left, all seconds, energy.
var glints=[]

func setup(game):
	rng.seed=240731
	low=game.reduced
	for kind in LIMITS.size():
		var mesh
		var shader=ShaderMaterial.new()
		shader.render_priority=[-4,-3,-2,-5,-1,-6,-4,-3][kind]
		if kind==HALO:
			mesh=QuadMesh.new()
			mesh.size=Vector2.ONE
			shader.shader=preload("res://old/flare.gdshader")
		elif kind==WAVE:
			mesh=PlaneMesh.new()
			mesh.size=Vector2.ONE
			shader.shader=preload("res://old/blast_wave.gdshader") if low or OS.has_feature("mobile") else preload("res://old/pressure.gdshader")
		elif kind==DUST:
			mesh=SphereMesh.new()
			mesh.radial_segments=8 if low else 11
			mesh.rings=4 if low else 6
			shader.shader=preload("res://old/plume.gdshader")
			shader.set_shader_parameter("layer",DUST)
		else:
			if kind in [BURST_SMOKE,BURST_BALL]:
				mesh=SphereMesh.new()
				mesh.radial_segments=10 if low else 18
				mesh.rings=5 if low else 10
				shader.shader=preload("res://old/fire_burst.gdshader")
			else:
				mesh=QuadMesh.new()
				shader.shader=preload("res://old/fire_wind.gdshader")
			shader.set_shader_parameter("layer",LAYERS[kind])
			shader.set_shader_parameter("field",FIRE_NOISE)
		mesh.material=shader
		var batch=MultiMeshInstance3D.new()
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_custom_data=true
		mm.mesh=mesh
		mm.instance_count=LIMITS[kind]
		mm.visible_instance_count=0
		batch.multimesh=mm
		game.level.add_child(batch)
		groups.append({"mm":mm,"mat":shader,"items":[]})
	glow=OmniLight3D.new()
	glow.light_color=Color("ff8a32")
	glow.omni_range=6.3
	glow.visible=false
	game.level.add_child(glow)
	for i in 2:
		var fill=OmniLight3D.new()
		fill.visible=false
		fill.light_color=Color("ff7127")
		fill.omni_range=5.63
		game.level.add_child(fill)
		fire_lights.append(fill)
	for i in 4:
		var light=OmniLight3D.new()
		light.visible=false
		game.level.add_child(light)
		lights.append([light,0.,0.])
	for i in 4:
		var light=OmniLight3D.new()
		light.visible=false
		game.level.add_child(light)
		glints.append([light,0.,1.,0.])

func lean(v,share=.7):return v+(breeze-Vector3(-.94,0.,.26))*share

func reset():
	shock=Shock.new()
	for g in groups:
		g.mm.visible_instance_count=0
		g.items.clear()
	for l in lights:
		l[1]=0.
		l[0].visible=false
	for l in glints:
		l[1]=0.
		l[0].visible=false
	for fill in fire_lights:fill.visible=false
	ember_clock=0.
	ember_index=0
	recent.clear()
	flyers.clear()
	warm_time=0.
	glow.visible=false

func emit(kind,p,travel,size,life,heat,density,delay=0.,jet=false):
	var items=groups[kind].items
	var cap=LOW_LIMITS[kind] if low else LIMITS[kind]
	while items.size()>=cap:
		# Recycle a transient plume, never a piece of the environment.
		items.pop_front()
	items.append([p,travel,size,life,-delay,rng.randf(),heat,density,jet])

func glint(p,tint,reach,energy,life):
	if low and energy<3.:return
	var g=glints[0]
	for other in glints:
		# The same spot lights up again rather than twice.
		if other[1]>0. and other[0].position.distance_squared_to(p)<4.:
			g=other
			break
		if other[1]/other[2]*other[3]<g[1]/g[2]*g[3]:g=other
	if g[1]>0. and g[1]/g[2]*g[3]>energy:return
	g[0].position=p+Vector3.UP*.5
	g[0].light_color=Color(tint)
	g[0].omni_range=reach
	g[0].light_energy=energy
	g[0].visible=true
	g[1]=life
	g[2]=life
	g[3]=energy

func flash(p,size):
	var l=lights[0]
	for other in lights:
		if other[1]<l[1]:l=other
	l[0].position=p+Vector3.UP*.87
	l[0].light_color=Color("ff6a22")
	l[0].omni_range=11.5*size
	l[0].light_energy=5.5
	l[0].visible=true
	l[1]=1.19
	l[2]=size

func burst(game,at,size,secondary=false):
	var p=Vector3(at.x,.49+game.footing(at),at.y)
	# Adjacent bays can fracture in a single hit. Use one large flash and
	# several local jets instead of drawing a white flash per broken bay.
	for old in recent:
		if p.distance_squared_to(old[0])<5.6 and size<=old[1]:
			secondary=true
			break
	if game.air:game.air.blast(game,at,size,secondary)
	if not secondary:
		recent.append([p,size,.23])
		flash(p,size)
		throw_fire(game,p,size)
		game.feel.boomed(game,at,size)
		# One white frame first, then the fire.
		emit(HALO,p+Vector3.UP*.5,Vector3.ZERO,13.*size,.1,1.,.75)
		emit(HALO,p+Vector3.UP*.5,Vector3.ZERO,6.2*size,.2,1.,1.)
		emit(WAVE,p-Vector3(0.,.352,0.),Vector3.ZERO,Shock.SIZE*size*2./.895,Shock.DURATION,0.,.92)
		shock.start(game,at,size)
		var segments=14 if low else 26
		for i in segments:
			var angle=(i+rng.randf_range(-.36,.36))*TAU/segments
			var dir=Vector3(cos(angle),0,sin(angle))
			var distance=rng.randf_range(.748,.974)*Shock.SIZE*size
			var foot=p+dir*.1-Vector3.UP*.28
			var velocity=dir*distance+Vector3.UP*rng.randf_range(.24,.95)
			# Gaps keep the front torn. air.gd fills it with dust that hangs longer.
			if i%5!=2 and i%7!=4:emit(DUST,foot,velocity*rng.randf_range(.72,1.06),rng.randf_range(1.7,3.3)*size,rng.randf_range(.9,1.6),.15,rng.randf_range(.5,.86))
			if i%4==0:
				var column=(dir*rng.randf_range(2.65,4.32)+Vector3.UP*rng.randf_range(1.5,4.16))*size
				emit(BURST_SMOKE,p,column*.89,2.26*size,2.97,.85,.75,.075)
				emit(BURST_BALL,p,column*.49,1.04*size,.87,.76,.96,0.,true)
				emit(BURST_BALL,p,column*.63,.31*size,.83,1.24,.93,.023,true)
				emit(BURST_SMOKE,p+column*.18,column*.48,.94*size,1.84,.76,.76,.082,true)
		emit(HALO,p+Vector3.UP*.64,Vector3.UP*.44,10.8*size,.52,1.,.39)
		emit(BURST_BALL,p,Vector3.UP*size*1.33,4.7*size,.74,1.,.95)
	else:
		emit(HALO,p,Vector3.UP*.29,6.6*size,.57,.32,.18)
	var count=(3 if secondary else 9) if low else (5 if secondary else 14)
	var start=rng.randf()*TAU
	for i in count:
		var a=start+2.39996*i
		var radial=Vector3(cos(a),0,sin(a))
		var outer=i%3!=0
		var h=rng.randf_range(.64,1.63) if outer else rng.randf_range(1.92,3.19)
		var distance=rng.randf_range(1.64,2.92) if outer else rng.randf_range(.26,1.43)
		var span=radial*distance*size
		var reach=span+Vector3.UP*h*size
		# The inner half goes off at once, the outer fire rolls out behind it.
		var delay=rng.randf_range(.03,.16) if outer else 0.
		var diameter=rng.randf_range(1.63,2.76)*size
		var duration=rng.randf_range(1.13,1.62) if outer else rng.randf_range(1.41,1.88)
		emit(BURST_BALL,p+span*.097,reach,diameter,duration,rng.randf_range(.59,.95),.98,delay)
		if i%2==0:
			emit(TONGUE,p+span*.49,span*.43+Vector3.UP*h*size*.89,diameter*.58,duration*.87,.74,.85,delay+.29)
		if i%2==0 or not secondary:
			var drift=span*.75+Vector3.UP*(h+3.48)*size+Vector3(-1.46,.95,.14)
			emit(BURST_SMOKE,p+reach*.38,drift,diameter*1.57,rng.randf_range(3.05,4.34),1.,.91,delay+.215)
		if not secondary and i%2:
			emit(BURST_SMOKE,p-Vector3.UP*.29,radial*size*rng.randf_range(3.5,5.3)+Vector3.UP*.59,1.81*size,1.53,.71,.54,delay)
	if not secondary:
		emit(HALO,p+Vector3.UP*1.24,Vector3.UP*size,8.*size,1.28,.09,.14,.19)

# Pieces that burn while they fly draw an arc of fire and smoke behind them.
func throw_fire(game,p,size):
	var n=roundi((3 if low else 8)*clampf(size,.5,1.25))
	for i in n:
		var a=(i+rng.randf_range(-.3,.3))*TAU/n
		var far=rng.randf_range(4.6,9.4)*sqrt(size)
		flyers.append([p,Vector3(cos(a)*far,rng.randf_range(5.6,10.4)*sqrt(size),sin(a)*far),rng.randf_range(.9,1.7),0.,rng.randf_range(.22,.44)*size,false])
	while flyers.size()>(6 if low else 26):flyers.pop_front()
	# Sparks: long at first, they shorten and drop.
	for i in (9 if low else 30):
		var a=i*2.39996+rng.randf()*.5
		var v=Vector3(cos(a),rng.randf_range(.12,1.05),sin(a)).normalized()*rng.randf_range(7.,19.)*sqrt(size)
		game.gun_fx.ribbon(1,p+v*.03,p+v*.085,rng.randf_range(.07,.13),"ffc061" if i%3 else "fff0c4",rng.randf_range(.22,.62),1.,0.,v)

func fly(game,dt):
	for i in range(flyers.size()-1,-1,-1):
		var f=flyers[i]
		f[2]-=dt
		if f[2]<=0.:
			flyers.remove_at(i)
			continue
		f[1].y-=15.*dt
		f[0]+=f[1]*dt
		var ground=game.arena.terrain.height(Vector2(f[0].x,f[0].z))+.12
		if f[0].y<ground:
			f[0].y=ground
			f[1]=f[1]*Vector3(.45,-.32,.45)
			if not f[5]:emit(DUST,f[0],Vector3(0,.3,0),.9,.5,.05,.5)
			f[5]=true
		f[3]-=dt
		if f[3]>0.:continue
		f[3]=.05 if low else .026
		var left=clampf(f[2]*1.6,.25,1.)
		emit(BALL,f[0],f[1]*.03+Vector3(0,.2,0),f[4]*1.5*left,.3,1.15,.95)
		if rng.randf()<.7:emit(SMOKE,f[0],Vector3(-.4,.7,.1),f[4]*2.1,rng.randf_range(.8,1.3),.7,.5)

func flame(p,size,wind=Vector3(-.46,1.36,.13)):
	if warm_time<=.16:
		glow.position=p+Vector3.UP*.66
		warm_time=.48
	var seed_angle=rng.randf()*TAU
	var jitter=Vector3(cos(seed_angle),0,sin(seed_angle))
	var life=rng.randf_range(.74,1.09)
	var drift=(lean(wind,.55)+jitter*.34)*life
	emit(TONGUE,p+jitter*size*.19,drift,rng.randf_range(.87,1.25)*size,life,rng.randf_range(.58,.85),.9)
	if rng.randf()<.42:
		emit(BALL,p+jitter*.22,drift*.56,size*.89,life*.74,.82,.86)
	if rng.randf()<.26:emit(HALO,p+Vector3.UP*.26,wind*.25,3.4*size,.65,0.,.25)

func smoke(p,size,wind=Vector3(-.94,1.37,.26)):
	var drift=lean(wind)*1.83+Vector3(rng.randf_range(-.53,.53),rng.randf_range(-.38,.32),rng.randf_range(-.29,.45))
	emit(SMOKE,p,drift,size*rng.randf_range(.91,1.31),rng.randf_range(2.08,2.85),.57,.66)

# Follow a spreading fuel trail without allocating a light for every burning patch.
func ground_fire(game,dt):
	var fires=game.fx_field.fires
	ember_clock-=dt
	if not fires.is_empty() and ember_clock<=0.:
		ember_clock=.14 if low else .067
		ember_index=(ember_index+3)%fires.size()
		var point=game.surface(fires[ember_index][0],.78)
		game.particle(point,Vector3(-.71,2.1,.17),.048,"ffce67",1.73,false)
	var count=0
	var last=glow.position
	if not low and glow.visible:
		for f in fires:
			var point=game.surface(f[0],1.51)
			if last.distance_squared_to(point)<5.76 or glow.position.distance_squared_to(point)<5.76:continue
			var fill=fire_lights[count]
			if not fill.visible:fill.light_energy=0.
			fill.visible=true
			fill.position=point
			var phase=seconds*9.6+count*1.9
			fill.light_energy=move_toward(fill.light_energy,(1.26+.27*sin(phase)+.21*sin(phase*2.))*smoothstep(0.,.35,f[1]),dt*5.)
			last=point
			count+=1
			if count==fire_lights.size():break
	for i in range(count,fire_lights.size()):
		var fill=fire_lights[i]
		if not fill.visible:continue
		fill.light_energy=move_toward(fill.light_energy,0.,dt*5.)
		fill.visible=fill.light_energy>0.

func update(game,dt):
	low=game.reduced
	seconds+=dt
	scuffs-=dt
	warm_time-=dt
	glow.visible=warm_time>0.
	if glow.visible:glow.light_energy=(1.37+.29*sin(seconds*8.6)+.18*sin(seconds*19.4))*smoothstep(0.,.21,warm_time)
	ground_fire(game,dt)
	fly(game,dt)
	shock.update(game,dt)
	for old in recent.duplicate():
		old[2]-=dt
		if old[2]<=0:recent.erase(old)
	for l in lights:
		if l[1]<=0:continue
		l[1]-=dt
		var t=clampf(l[1]/1.19,0,1)
		# A stroke of white light, then the glow of the fire.
		var stroke=exp(-(1.19-l[1])*38.)
		l[0].light_color=Color("ff6a22").lerp(Color("fff3d8"),stroke)
		l[0].light_energy=(2.5*t*t*t+.6*t+5.2*stroke)*minf(l[2],1.12)
		l[0].visible=l[1]>0.
	for l in glints:
		if l[1]<=0.:continue
		l[1]-=dt
		var t=maxf(0.,l[1]/l[2])
		l[0].light_energy=l[3]*t*t
		l[0].visible=t>0.
	var focus=game.player.position+Vector3.UP*1.1 if game.player.visible else Vector3(0,-150,0)
	for kind in groups.size():
		var g=groups[kind]
		if g.items.is_empty():continue
		var layer=LAYERS[kind]
		if layer<=DUST:g.mat.set_shader_parameter("focus",focus)
		if layer==DUST:g.mat.set_shader_parameter("tone",tone)
		var n=0
		for j in range(g.items.size()-1,-1,-1):
			var f=g.items[j]
			f[4]+=dt
			if f[4]>=f[3]:
				g.items.remove_at(j)
				continue
			if f[4]<0.:continue
			var t=f[4]/f[3]
			var seed_value=f[5]
			var progress=t
			var stretch=Vector3.ONE
			var k=1.
			var pos=f[0]
			var rotation=Basis.IDENTITY
			match layer:
				BALL:
					# Nearly full size within four frames. After that it only rolls and thins.
					progress=1.-pow(1.-t,4.6)
					k=(.55+.52*(1.-pow(1.-t,13.)))*(1.-.66*smoothstep(.54,1.,t))
					stretch=Vector3(1.,1.+.29*t,1.)
				SMOKE:
					progress=1.-pow(1.-t,1.49)
					if kind==BURST_SMOKE:pos.x-=.88*t*t
					k=.29+.99*sqrt(t)
					pos.x+=sin(t*5.+seed_value*TAU)*.32*t
					stretch=Vector3(1.16,.92,1.)
				TONGUE:
					k=(.48+.59*sin(PI*sqrt(t)))*(1.-.61*t*t)
					stretch=Vector3(.96,1.45+.87*t,1.)
				HALO:
					k=.62+.38*sqrt(t)
				WAVE:
					k=Shock.radius(t)
				DUST:
					progress=Shock.radius(minf(1.,t*f[3]/Shock.DURATION))
					k=.11+.99*sqrt(t)
					stretch=Vector3(1.58,.47,.89)
			pos+=f[1]*progress
			if layer<=DUST:rotation=Basis(Vector3.UP,seed_value*TAU+(seed_value-.5)*2.3*t)
			if f[8]:
				var direction=f[1].normalized()
				rotation=Basis(Quaternion(Vector3.UP,direction))
				var length_factor=1.63*f[1].length()*progress*(1.-.72*smoothstep(.44,1.,t))
				stretch=Vector3(.98,maxf(1.,length_factor/(k*f[2])),.98)
			elif kind==DUST:
				rotation=Basis(Vector3.UP,-atan2(f[1].z,f[1].x)+PI*.5)
			var xf=Transform3D(rotation*Basis.from_scale(stretch*f[2]*k),pos)
			g.mm.set_instance_transform(n,xf)
			g.mm.set_instance_custom_data(n,Color(t,seed_value,f[6],f[7]))
			n+=1
		g.mm.visible_instance_count=n


func debris_hit(game,where,force,large):
	if scuffs>0. or force<4.6:return
	var offset=Vector2(where.x,where.z)-game.flat(game.player)
	if offset.length()>14.:return
	scuffs=.119 if large else .069
	var span=1.35 if large else .86
	var pos=game.surface(Vector2(where.x,where.z),.16)
	for i in (5 if large else 2):
		var dir=Vector2.from_angle(i*2.399+where.x)
		emit(DUST,pos,game.world(dir*span*.65,.23),span,.67,.05,.62)
	if large or force>6.2:
		game.sound.warning("metal" if large else "crush",offset,-13.5 if large else -21.,rng.randf_range(.62,.91))

