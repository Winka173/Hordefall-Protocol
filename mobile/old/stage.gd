extends RefCounted
# The place behind the title and the class choice: a dead road at night, a
# burning car, the infected far off in the haze and the chosen class in front.
# It stands on the empty ground outside the arena of the menu, so nothing of a
# run is touched. load_level() throws it away together with the level.
const Geo=preload("res://old/geometry.gd")
const Parts=preload("res://old/landmark_parts.gd")
const Garage=preload("res://old/garage.gd")
const Actor=preload("res://old/actor.gd")
const Weather=preload("res://old/weather.gd")
const Mastery=preload("res://old/mastery.gd")
const Specimens=preload("res://old/specimens.gd")
const Rig=preload("res://old/alpha_rig.gd")
const Threat=preload("res://old/threat.gd")
const Front=preload("res://old/post_front.gd")
# Along the road of the arena, far past its last fence.
const ALONG=Vector3(.76,0.,.65)
const AWAY=70.
const FOV=30.
const FIRE=Vector3(1.55,0.,-4.9)
const FOG=[8.,46.]
# What falls, the haze, the sky above it, the glow, where it stands, a moon.
const MOODS=[
	{"fall":Weather.RAIN,"haze":"34445d","top":"0b111c","glow":"8ba2c6","heart":Vector2(-12.,10.5),"moon":1.,"ambient":"5a6d99","wet":.9},
	{"fall":Weather.ASH,"haze":"5b4038","top":"1b1315","glow":"ff7434","heart":Vector2(-14.,3.),"moon":0.,"ambient":"7d6f78","wet":0.}]
const GUESTS=[2,14,9,33,27,55,41,18]
static var kit={}
var site
var crowd=[]
var giant
var sky
var halo
var blaze
var key_light
var rain
var player_of=""
var seconds=0.
var spin=0.
var turning=0.
var yaw=-.5
var view=Vector4.ZERO    # sideways, height, distance, height looked at
var flame_wait=0.
var smoke_wait=0.
var storm=6.
var flash=0.
var rumble=-1.
var low=false
var mood

func on(g):return is_instance_valid(site) and not site.is_queued_for_deletion() and site.get_parent()==g.level

func open(g):
	low=g.reduced
	mood=MOODS[0 if g.preview else g.account.history.size()%2]
	crowd=[]
	giant=null
	seconds=0.
	player_of=""
	view=Vector4.ZERO
	flash=0.
	rumble=-1.
	site=Node3D.new()
	g.level.add_child(site)
	site.position=ALONG.normalized()*AWAY
	site.rotation.y=atan2(-ALONG.x,-ALONG.z)
	air_and_light(g)
	scenery()
	people()
	var hearth=site.to_global(FIRE)
	g.fx_field.burning_debris.append([Vector2(hearth.x,hearth.z),9.,1.])
	# The fire is well alight when the curtain goes up.
	for i in 26:burn(g,.05)
	tick(g,0.)

func air_and_light(g):
	var a=g.arena
	a.night=true
	a.lighting()
	a.fog.visible=false
	a.sun.light_energy=.5
	if mood.wet>0.:a.ground_material.set_shader_parameter("wet",mood.wet)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(mood.haze)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color(mood.ambient)
	env.ambient_light_energy=.46
	env.fog_enabled=true
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_light_color=Color(mood.haze)
	env.fog_light_energy=1.
	env.fog_density=.96
	env.fog_depth_begin=FOG[0]
	env.fog_depth_end=FOG[1]
	env.fog_depth_curve=.9
	g.camera.environment=env
	g.camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	g.camera.fov=FOV
	var sheet=MeshInstance3D.new()
	sheet.mesh=QuadMesh.new()
	sheet.mesh.size=Vector2(120,50)
	sheet.position=Vector3(0,18,-62)
	sky=ShaderMaterial.new()
	sky.shader=preload("res://old/stage_sky.gdshader")
	sky.set_shader_parameter("haze",Color(mood.haze))
	sky.set_shader_parameter("zenith",Color(mood.top))
	sky.set_shader_parameter("glow",Color(mood.glow))
	sky.set_shader_parameter("heart",mood.heart)
	sky.set_shader_parameter("moon",mood.moon)
	sky.set_shader_parameter("field",preload("res://old/fire_noise.png"))
	sheet.material_override=sky
	sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	site.add_child(sheet)
	halo=glow(FIRE+Vector3(0,1.1,-.4),Vector2(9.,7.),"ff7a2c",.5)
	glow(Vector3(-5.2,4.7,-17.),Vector2(5.,5.),"ffc27a",.34)
	blaze=OmniLight3D.new()
	site.add_child(blaze)
	blaze.position=FIRE+Vector3(-.2,1.5,.7)
	blaze.light_color=Color("ff7b2e")
	blaze.omni_range=11.
	blaze.omni_attenuation=.9
	# A cold light from the side of the camera keeps the face readable.
	key_light=SpotLight3D.new()
	site.add_child(key_light)
	key_light.light_color=Color("cddaf0" if mood.moon>0. else "ffd9b4")
	key_light.light_energy=3.2
	key_light.spot_range=10.
	key_light.spot_angle=24.
	key_light.spot_attenuation=.7
	key_light.position=Vector3(-3.1,3.7,4.6)
	key_light.look_at_from_position(site.to_global(key_light.position),site.to_global(Vector3(0,1.1,0)))
	rain=MeshInstance3D.new()
	var sheet_key="rain%d"%int(low)
	if not kit.has(sheet_key):kit[sheet_key]=Weather.curtain(low)
	rain.mesh=kit[sheet_key]
	var m=ShaderMaterial.new()
	m.shader=preload("res://old/sky_fall.gdshader")
	m.render_priority=3
	var f=Weather.FALL[mood.fall]
	for row in [["speed",f[0]],["size",f[1]],["tint",Color(f[2])],["streak",f[3]],["sway",f[4]],["glow",f[5]],["amount",.95],["splash",.9 if mood.wet>0. else 0.]]:m.set_shader_parameter(row[0],row[1])
	rain.material_override=m
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.custom_aabb=AABB(Vector3(-400,-60,-400),Vector3(800,200,800))
	site.add_child(rain)
	var sparks=CPUParticles3D.new()
	site.add_child(sparks)
	sparks.position=FIRE+Vector3(0,.9,0)
	sparks.amount=9 if low else 26
	sparks.lifetime=2.8
	sparks.preprocess=2.8
	sparks.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	sparks.emission_box_extents=Vector3(1.4,.3,.9)
	sparks.direction=Vector3(-.25,1.,.1)
	sparks.spread=26.
	sparks.gravity=Vector3(-.5,.55,.1)
	sparks.initial_velocity_min=.5
	sparks.initial_velocity_max=1.7
	sparks.scale_amount_min=.5
	sparks.scale_amount_max=1.4
	var dot=QuadMesh.new()
	dot.size=Vector2(.035,.035)
	var hot=StandardMaterial3D.new()
	hot.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	hot.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	hot.albedo_color=Color("ffb052")
	dot.material=hot
	sparks.mesh=dot
	if mood.wet>0.:
		var voice=Hush.new()
		voice.game=g
		voice.stream=load("res://old/sounds/rain.wav")
		voice.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		voice.stream.loop_end=int(voice.stream.get_length()*voice.stream.mix_rate)
		voice.volume_db=-27.
		site.add_child(voice)
		voice.play()

# Rain is part of the picture. It stops with the sound switch.
class Hush extends AudioStreamPlayer:
	var game
	func _init():bus="World"
	func _process(_dt):stream_paused=not game.setting_fx

func glow(p,size,tint,power):
	var n=MeshInstance3D.new()
	n.mesh=QuadMesh.new()
	n.scale=Vector3(size.x,size.y,1.)
	n.position=p
	var m=ShaderMaterial.new()
	m.shader=preload("res://old/stage_glow.gdshader")
	m.set_shader_parameter("tint",Color(tint))
	m.set_shader_parameter("power",power)
	n.material_override=m
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	site.add_child(n)
	return m

# Built once and kept: going back to the title costs no new meshes.
func model(name,paint,draw):
	if not kit.has(name):
		var g=Geo.new()
		draw.call(g)
		kit[name]=g.mesh(paint)
	var n=MeshInstance3D.new()
	n.mesh=kit[name]
	site.add_child(n)
	return n

func scenery():
	model("ruin",Geo.Paint.STRUCTURE,ruin)
	model("poles",Geo.Paint.STRUCTURE,poles)
	model("litter",Geo.Paint.OUTDOOR,litter)
	model("bags",Geo.Paint.BURLAP,sacks)
	model("woods",Geo.Paint.OUTDOOR,woods)
	vehicle("sedan",Garage.BURNT,FIRE,1.2,"6e3a2c")
	vehicle("bus",Garage.DENTED,Vector3(-5.4,0,-15.),.62,"8a6a34")
	vehicle("pickup",Garage.LEFT,Vector3(3.6,0,-14.5),-.35,"5f6a5c")

func vehicle(kind,state,p,turn,coat):
	var dice=RandomNumberGenerator.new()
	dice.seed=kind.hash()
	var n=Garage.instance(site,kind,state,Garage.look(coat,"cfc3a4",state,dice))
	n.position=p
	n.rotation.y=turn

# The corner of a house beside the road: torn brick, one window, its rubble.
static func ruin(g):
	for wall in 2:
		g.at(Vector3(5.6,0,-6.4),-.32 if wall==0 else 1.1)
		for i in 13:
			var x=i*.42+.21
			var tall=3.7-.23*i-.5*absf(sin(i*2.3))+(.5 if i%3==0 else 0.)
			tall=maxf(tall,.35+.2*(i%2))
			var tint=Color("7a4a38").darkened(.1*((i*7)%4)*.5)
			if wall==0 and i in [4,5,6]:
				g.box(Vector3(x,.5,0),Vector3(.43,1.,.3),tint)
				if tall>2.3:g.box(Vector3(x,2.3+(tall-2.3)*.5,0),Vector3(.43,tall-2.3,.3),tint)
			else:g.box(Vector3(x,tall*.5,0),Vector3(.43,tall,.3),tint)
			g.box(Vector3(x,tall-.05,.02),Vector3(.24,.16,.34),tint.lightened(.12),Vector3(0,.1*(i%3),.12))
			# Plaster still holds on the lower half.
			if i%4!=1:g.box(Vector3(x,.62,.165),Vector3(.43,.9+.3*sin(i*1.4),.03),Color("a89a80").darkened(.07*(i%3)))
		if wall==0:
			g.box(Vector3(2.31,1.02,.05),Vector3(1.42,.09,.42),"8b7b62")
			g.box(Vector3(2.31,2.33,.05),Vector3(1.42,.12,.36),"54402f")
			g.box(Vector3(2.62,1.66,.02),Vector3(.06,1.25,.08),"54402f",Vector3(0,0,.09))
	g.at()
	for i in 34:
		var a=i*2.4
		var p=Vector3(6.4+2.4*absf(sin(i*1.7))*cos(a),.08,-6.1+1.7*sin(a))
		if p.x<4.95:p.x=4.95+.2*(i%4)
		g.box(p,Vector3(.32+.2*absf(sin(i)),.16+.12*absf(cos(i*2.)),.22),Color("7a4a38" if i%3 else "a09078").darkened(.05*(i%4)),Vector3(.3*sin(i*1.3),a,.25*cos(i*.7)))
	for i in 3:g.rod(Vector3(6.1+i*.5,.1,-5.6),Vector3(7.4+i*.3,1.4+.3*i,-6.8),.05,"4b3a2c",.8,5)

# Poles on both sides, sagging wires, one lamp that still burns.
static func poles(g):
	var tops=[]
	for i in 6:
		var p=Vector3(-5.9 if i%2==0 else -5.8,0,-3.-i*7.)
		var lean=Vector3(.12*sin(i*2.1),0,.1*cos(i*1.7))*(3. if i==3 else 1.)
		g.rod(p,p+Vector3.UP*6.4+lean*2.,.13,"4a3d31",.72,7)
		var head=p+Vector3.UP*5.9+lean*1.85
		g.box(head,Vector3(1.9,.13,.13),"54463a",Vector3(0,0,.03*(i%3-1)))
		for s in [-1,1]:g.solid(head+Vector3(.8*s,.14,0),Vector3(.1,.18,.1),"9b9a8c")
		if i==2:
			g.rod(p+Vector3.UP*4.7,p+Vector3(.75,4.95,0),.035,"5b5750",1.,5)
			g.solid(p+Vector3(.8,4.86,0),Vector3(.34,.13,.2),"ffd9a0")
		tops.append(head)
	for i in 5:
		for s in [-1,1]:
			var a=tops[i]+Vector3(.8*s,.2,0)
			var b=tops[i+1]+Vector3(.8*s,.2,0)
			if i==1 and s==1:
				# This one came down.
				g.rod(a,a+Vector3(.5,-2.4,-1.2),.015,"17181b",1.,3)
				g.rod(a+Vector3(.5,-2.4,-1.2),Vector3(a.x+1.5,.05,a.z-1.9),.015,"17181b",1.,3)
				continue
			var last=a
			for k in 5:
				var t=(k+1)/5.
				var q=a.lerp(b,t)-Vector3.UP*2.1*t*(1.-t)
				g.rod(last,q,.015,"17181b",1.,3)
				last=q
	# A road sign, bent over by whatever passed.
	g.rod(Vector3(5.1,0,-2.6),Vector3(5.45,2.1,-2.75),.045,"7c7a72",1.,6)
	g.at(Vector3(5.5,2.2,-2.7),-.3)
	g.box(Vector3.ZERO,Vector3(1.15,.62,.04),"3f5a49",Vector3(0,0,-.17))
	g.box(Vector3(0,0,.025),Vector3(.95,.07,.02),"c9c4ac",Vector3(0,0,-.17))
	g.box(Vector3(.03,-.16,.025),Vector3(.62,.06,.02),"c9c4ac",Vector3(0,0,-.17))
	g.at()

static func litter(g):
	Parts.stain(g,FIRE,Vector3(5.4,4.2,0),"1f1b1a",.4)
	Parts.stain(g,Vector3(-.3,0,.2),Vector3(2.1,1.5,0),"2c2724",2.)
	Parts.crate(g,Vector3(3.15,0,-1.55),Vector3(1.15,.66,.8),"5d6043",.28)
	Parts.crate(g,Vector3(3.05,.68,-1.6),Vector3(.8,.44,.6),"74563a",-.22)
	Parts.suitcase(g,Vector3(-1.75,0,-1.5),"6d5a45",Vector3(0,.7,0))
	for i in 30:
		var a=i*2.4
		var r=1.3+.17*i
		var p=Vector3(cos(a)*r,.025,sin(a)*r*.7-1.6)
		g.box(p,Vector3(.09+.12*absf(sin(i*1.3)),.03,.06+.08*absf(cos(i*2.1))),["3b3836","6d6257","8c8370","4a3a32"][i%4],Vector3(0,a,.08))
	for i in 9:g.box(Vector3(-3.6+1.13*i+.4*sin(i*3.),.012,-2.8+1.9*sin(i*2.2)),Vector3(.21,.006,.29),"b7b09c",Vector3(0,i*1.7,0))
	for i in 26:Parts.grass(g,Vector3((5.1 if i%2 else -5.1)+(.9 if i%2 else -.9)*absf(sin(i*1.9))*1.6,0,2.5-i*.62),.8+.6*absf(cos(i*1.1)),i%3>0)
	for i in 5:Parts.rock(g,Vector3(-5.6-.8*i,0,-2.-2.7*i),Vector3(.8+.3*i,.5+.14*i,.7),"6f675c",i*1.3)
	# Concrete blocks were meant to close the road.
	for i in 3:
		g.at(Vector3(-3.6+i*1.75,0,-9.2-.5*sin(i*2.)),.2*sin(i*3.))
		g.solid(Vector3(0,.42,0),Vector3(1.55,.84,.6),"8b867b",.5)
		for k in 3:g.box(Vector3(-.5+.5*k,.5,.24),Vector3(.2,.4,.02),"a8482c",Vector3(-.2,0,.5))
	g.at()

static func sacks(g):
	Parts.sandbags(g,Vector3(2.15,0,-2.55),Vector3(4.5,0,-2.05),4,"6f684f")
	Parts.bag(g,Vector3(.95,0,-.75),"5c5a3e",.5)

# Firs stand dark against the haze.
static func woods(g):
	for i in 26:
		var side=-1. if i%2 else 1.
		var p=Vector3(side*(8.6+5.2*absf(sin(i*2.7))),0,-7.-1.35*i)
		var tall=5.4+3.*absf(sin(i*1.31))
		g.rod(p,p+Vector3.UP*tall*.5,.13,"33291f",.7,5)
		if i%6==4:
			g.rod(p+Vector3.UP*tall*.5,p+Vector3.UP*tall*.86,.09,"33291f",.1,5)
			continue
		for k in 4:
			var t=k/4.
			g.solid(p+Vector3(.1*sin(k*2.+i),tall*(.3+.2*k),0),Vector3(1.,0,1.)*(2.7-1.9*t)+Vector3.UP*tall*.32,Color("27352a").darkened(.09*k),.05,Vector3(0,k*.7+i,.03*sin(i)),7)

func people():
	var n=4 if low else GUESTS.size()
	for i in n:
		var z=Actor.new()
		site.add_child(z)
		var body=Threat.BODIES[GUESTS[i]]
		z.create(body[0])
		if body[1]>0:z.costume(body[1])
		z.vitality=40.
		Specimens.mount(z,GUESTS[i],true)
		z.clock=i*1.7
		var deep=-10.-2.1*i
		z.position=Vector3(-7.4+2.3*i+1.4*sin(i*2.6),0,deep)
		var way=1. if i%3 else -1.
		z.rotation.y=way*(1.15+.2*sin(i*1.4))
		crowd.append([z,.24+.13*absf(sin(i*3.1)),2.+i%4])
	giant=Actor.new()
	site.add_child(giant)
	giant.create(7)
	giant.vitality=900.
	giant.alpha(Threat.SKINS[14])
	Rig.attach(giant,14)
	giant.position=Vector3(-3.2,0,-25.)
	giant.rotation.y=.35

func tick(g,dt):
	if not on(g):return
	seconds+=dt
	hero(g,dt)
	frame(g,dt)
	walk(dt)
	burn(g,dt)
	g.air.tick(g,dt)
	if g.air.get("puff_mat"):g.air.puff_mat.set_shader_parameter("look",site.to_global(Vector3(0,1.6,-6.)))
	thunder(g,dt)

# The chosen class with its own gun. A kept run shows who is still out there.
func hero(g,dt):
	var kept=g.expedition_saved.get("protocol",{}).get("s",{})
	var mine=not g.state in ["brief","service","looks"] and not kept.is_empty()
	var job=clampi(int(kept.get("job",g.job) if mine else g.job),0,15)
	var a=g.account
	var gun=int(g.expedition_saved.get("primary",0)) if mine else Mastery.LOADOUT[job]
	if gun<=0 or gun>=g.GUNS.size():gun=Mastery.LOADOUT[job]
	var skin=int(a.uniforms.get(job,0))
	var medal=bool(a.service.get(job,{}).get("cross",false))
	var ready=job in a.classes or mine
	var who=str([job,gun,skin,medal,ready])
	var p=g.player
	if who!=player_of:
		if player_of:spin=1.
		player_of=who
		var fitted=[]
		if mine:
			for i in g.expedition_saved.get("parts",[]):fitted.append(int(i))
		p.equip(gun,fitted)
		Mastery.dress(p,job,skin,medal)
		p.draw_motion=1.
		shade(p,not ready)
		turning=0.
	p.visible=true
	var at=site.global_position
	p.position=Vector3(at.x,0,at.z)
	var brief=g.state=="brief"
	turning=turning+dt if brief else 0.
	# Faces the words. On the class page it turns once round, then stands again.
	var aim=(.42+TAU*smoothstep(4.2,8.4,fposmod(turning,9.))) if brief else -.42
	yaw=lerp_angle(yaw,aim,1.-exp(-dt*9.)) if dt>0. else aim
	spin=maxf(0.,spin-dt*2.4)
	p.rotation.y=site.rotation.y+yaw+TAU*spin*spin*spin
	p.draw_motion=move_toward(p.draw_motion,0.,dt*3.)
	p.animate(dt,0.,0.)

# A class nobody has hired yet is only an outline.
func shade(p,dark):
	var veil=null
	if dark:
		veil=StandardMaterial3D.new()
		veil.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		veil.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		veil.albedo_color=Color(.03,.035,.05,.8)
	for n in p.find_children("*","MeshInstance3D",true,false):n.material_overlay=null if p.fabric and n.material_override==p.fabric else veil
	if p.fabric:p.fabric.set_shader_parameter("veil",float(dark))

# The figure stands in the free part of the page, whatever the screen shape.
func frame(g,dt):
	var size=g.get_viewport().get_visible_rect().size
	var wide=size.x/maxf(1.,size.y)
	var brief=g.state=="brief"
	var goal=Vector4(0,1.5,5.5,1.13)
	var spot=.5+.5*Front.edge(size.x)/size.x
	if brief:
		goal=Vector4(0,1.42,5.35,1.03)
		spot=.5-251./(size.x/maxf(1.,minf(size.y/696.,size.x/1160.)))
	# A banner or a pair of coils must not leave the picture.
	goal+=Vector4(0.,.35,2.2,.5)*g.player.crown
	goal.x=-(spot-.5)*2.*goal.z*tan(deg_to_rad(FOV)*.5)*wide
	view=goal if view==Vector4.ZERO or g.preview else view.lerp(goal,1.-exp(-dt*7.))
	var sway=Vector3(.05*sin(seconds*.31),.022*sin(seconds*.47),0.)
	var eye=Vector3(view.x,view.y,view.z)+sway
	g.camera.global_transform=site.global_transform*Transform3D(Basis.IDENTITY,eye).looking_at(Vector3(view.x,view.w,0.)+sway*.4,Vector3.UP)

# They cross the road deep in the haze, stop, listen and go on.
func walk(dt):
	for row in crowd:
		var z=row[0]
		row[2]-=dt
		if row[2]<-2.6:row[2]=5.+3.*absf(sin(seconds+z.position.z))
		var pace=row[1] if row[2]>0. else 0.
		z.position+=Vector3(sin(z.rotation.y),0,cos(z.rotation.y)*.12)*pace*dt
		if absf(z.position.x)>17.:z.position.x=-17.*signf(z.position.x)
		if z.position.z>-9.:z.position.z=-25.
		z.animate(dt,pace*2.6,0.)
	if giant:giant.animate(dt*.55,0.,0.)

func burn(g,dt):
	flame_wait-=dt
	smoke_wait-=dt
	if flame_wait<=0.:
		flame_wait=.1 if low else .055
		var k=g.pyro.rng.randf_range(-1.,1.)
		var p=FIRE+Vector3(.5*k,.55+.35*g.pyro.rng.randf(),1.2*k)
		g.pyro.flame(site.to_global(p),.62+.5*g.pyro.rng.randf(),Vector3(-.3,1.5,.1))
	if smoke_wait<=0.:
		smoke_wait=.5 if low else .27
		g.pyro.smoke(site.to_global(FIRE+Vector3(0,1.9,-.3)),1.5,Vector3(-.5,1.9,.1))
	g.pyro.update(g,dt)
	var heat=.86+.1*sin(seconds*9.1)+.08*sin(seconds*17.7+1.)
	blaze.light_energy=2.9*heat
	halo.set_shader_parameter("power",.42*heat)

# Lightning far away. Players who switched shaking off get a still sky.
func thunder(g,dt):
	if mood.wet<=0. or dt<=0. or g.shake_setting==0:return
	storm-=dt
	flash=maxf(0.,flash-dt*2.6)
	if storm<=0.:
		storm=9.+7.*absf(sin(seconds*3.7))
		flash=1.
		rumble=1.5
	if rumble>0.:
		rumble-=dt
		if rumble<=0.:g.sound.play("far_boom",-24.,.6)
	var glare=flash*(.6+.4*sin(seconds*47.))
	sky.set_shader_parameter("flash",glare)
	g.arena.sun.light_energy=.5+.7*glare

# A place in view but under the road: shaders are made ready there unseen.
func under(_g):return site.to_global(Vector3(0,-1.1,-7.)) if is_instance_valid(site) else Vector3(-1.5,-.9,0)
