extends RefCounted
# Combat feel in one place: hits, deaths, arrivals, blood, camera pushes, hit
# stop, direction hints, vibration, loot light, class effects and unit wear.
# Nothing here changes a rule. main.gd owns the calls, this file the looks.
const Body=preload("res://old/reactions_body.gd")
const Entrances=preload("res://old/entrances.gd")
const Rags=preload("res://old/rags.gd")
const Gore=preload("res://old/gore.gd")
const Sever=preload("res://old/sever.gd")
const Powers=preload("res://old/powers_fx.gd")
const Ambience=preload("res://old/ambience.gd")
const Machines=preload("res://old/machines_fx.gd")
var body=Body.new()
var entrances=Entrances.new()
var gore=Gore.new()
var sever=Sever.new()
var powers=Powers.new()
var ambience=Ambience.new()
var machines=Machines.new()
var haunt=preload("res://old/haunt.gd").new()
var stains=preload("res://old/stains.gd").new()
var spectacle=preload("res://old/spectacle.gd").new()
var breeze=preload("res://old/breeze.gd").new()
var looks=RandomNumberGenerator.new()
var hold=0.
var push=Vector2.ZERO
var speed=Vector2.ZERO
var wounds=[]
var rumble=0
var beams={}
var beam_mesh
var rise=0.
var stepped=0
var mutter=2.
# Presses that came a moment too early, with the seconds they stay alive.
const EARLY=.18
var asked={}
# Pace of the walk, distance of the dash already covered, shift of the view.
var pace=0.
var leap_time=.186
var leap_done=1.
var lead=Vector2.ZERO
var streak=0
var streak_time=0.
# Seconds the cross at the pointer still answers a kill or a lucky hit.
var kill_mark=0.
var crit_mark=0.
# Things on their way from the ground to the hand: node, share, from, tint, rank.
var grabs=[]
var streaked=null

func setup(g):
	looks.seed=g.run_seed*53+g.room*409+21
	hold=0.
	push=Vector2.ZERO
	speed=Vector2.ZERO
	asked.clear()
	pace=0.
	leap_done=1.
	lead=Vector2.ZERO
	streak=0
	grabs.clear()
	wounds.clear()
	beams={}
	body.setup(g)
	breeze.clear()
	entrances.setup(g)
	gore.setup(g)
	sever.setup(g)
	powers.setup(g)
	ambience.setup(g)
	machines.setup(g)
	haunt.setup(g)
	stains.setup(g)
	spectacle.setup(g)
	Rags.trim(ambience.place)
	if g.op.enabled and g.arena.region>=0:warm(g)
	elif not kindled:kindle(g)

# Bake the common outfits of this region while the screen is still covered.
func warm(g):
	if g.preview:return      # a mobile stage shows none of these bodies and uses none of these shaders
	var fits=Rags.PLACES[ambience.place]
	for kind in ([1,2,3] if g.reduced else [1,2,3,4,5]):
		var z=g.Actor.new()
		z.create(kind)
		for i in (2 if g.reduced else 4):Rags.wear(z,fits[i],(i+kind)%3,true)
		z.free()
	kindle(g)

# Draw every shader of a fight once, a hair wide, while nobody looks. The
# driver builds a separate program for a batch, for a cast shadow and for a
# surface under a lamp, so each is drawn the way the fight will draw it:
# [shader, in a batch, casts a shadow].
const FIRSTS=[["combo_shape",true,false],["shot",true,false],["gore",true,false],["stains",true,false],["remains",false,true],["remains",true,false],["breach",false,true],
	["loot_beam",false,false],["telegraph",false,false],["telegraph_ghost",false,false],["flood",false,false],["art/surface",true,true],["art/surface",false,true]]
static var kindled=false
func kindle(g):
	kindled=true
	for kind in g.pyro.groups.size():g.pyro.emit(kind,g.player.position,Vector3.ZERO,.004,.3,.5,.01)
	var room=Node3D.new()
	room.position.y=1.
	g.player.add_child(room)
	for row in FIRSTS:
		var mat=ShaderMaterial.new()
		mat.shader=load("res://old/"+row[0]+".gdshader")
		speck(room,mat,row[1],row[2])
	speck(room,shine(),false,false)
	# Plain and glowing dirt thrown up by the combinations
	for kind in [0,2]:speck(room,preload("res://old/combo_look.gd").dirt()[kind],false,false)
	sweep(g)
	# A lamp that gives no light, wide enough to touch everything in sight.
	g.flash_light.omni_range=45.
	# The level may be gone before the timer ends, so the timer keeps a number.
	var id=room.get_instance_id()
	var gid=g.get_instance_id()
	g.get_tree().create_timer(.6).timeout.connect(func():
		if is_instance_id_valid(id):instance_from_id(id).queue_free()
		if not is_instance_id_valid(gid):return
		var g_=instance_from_id(gid)
		if g_.flash_light.light_energy<=0.:g_.flash_light.omni_range=3.5)

# The big guns light the ground with a cone, with shadows for a few foes and
# without for many. The driver builds every surface in sight anew for each, and
# that once held the first shotgun blast for seconds. So shine both for a few
# frames, too weak to see. Frames, not seconds: the first may take that long.
func sweep(g):
	var cone=g.air.flare
	var flash=g.flash_light
	if cone==null:return
	g.air.hold=true
	cone.position=g.player.position+Vector3(0.,14.,0.)
	cone.rotation=Vector3(-PI/2.,0.,0.)
	cone.spot_range=45.
	cone.spot_angle=80.
	cone.light_energy=.002
	cone.visible=not g.reduced
	for i in 8:
		cone.shadow_enabled=i<4 and not OS.has_feature("mobile")
		flash.light_energy=maxf(flash.light_energy,.002)
		await g.get_tree().process_frame
		if not is_instance_valid(cone):return
	cone.visible=false
	cone.spot_range=8.5
	cone.spot_angle=68.
	g.air.hold=false

func speck(room,mat,many,shadow):
	var mesh=QuadMesh.new()
	mesh.size=Vector2.ONE*.004
	mesh.material=mat
	var node=MultiMeshInstance3D.new() if many else MeshInstance3D.new()
	if many:
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.use_custom_data=true
		mm.mesh=mesh
		mm.instance_count=1
		mm.set_instance_transform(0,Transform3D.IDENTITY)
		node.multimesh=mm
	else:node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(node)

# ---- answering a press

# Remember a press. It runs out by itself, so nothing happens late.
func ask(action):asked[action]=EARLY
func wants(action):return asked.has(action)
func done(action):asked.erase(action)

# A short run-up and a short stop, in the direction asked for from the first
# frame on. Turning around never costs a frame.
func stride(walk,dt):
	var want=walk.length()
	if want<.02:
		pace=maxf(0.,pace-dt/.055)
		return Vector2.ZERO if last_way==Vector2.ZERO else last_way*pace
	pace=minf(want,maxf(pace,want*.6)+dt/.09)
	last_way=walk/want
	return last_way*pace
var last_way=Vector2.ZERO

# The dash leaves fast and settles. Its length does not depend on the frame rate.
func dashed(g):
	leap_time=g.dash_time
	leap_done=0.
	streaked=g.flat(g.player)
	pace=1.
	hold=0.
	done("dash")
	g.sound.play("dash",-13.)
	nudge(g,g.dash_dir,.05)

func leap(g):
	if leap_done>=1.:return Vector2.ZERO
	var u=1. if g.dash_time<=0. else 1.-g.dash_time/leap_time
	var far=u*(1.5-.5*u)
	var step=g.dash_dir*14.*leap_time*(far-leap_done)
	leap_done=far
	wake(g,u>=1.)
	# The body is still low for a moment. A blow that lands now slides past.
	if u>=1.:g.hurt=maxf(g.hurt,.06)
	return step

# Air torn open behind a dash: three pale bands along the way really covered.
func wake(g,last):
	var p=g.flat(g.player)
	if streaked==null or p.distance_to(streaked)<(.05 if last else .5):return
	for h in ([.8] if g.reduced else [.3,.8,1.3]):
		g.gun_fx.ribbon(g.gun_fx.TRACE,g.surface(streaked,h),g.surface(p,h),.17,"dfe8ee",.2,.3)
	streaked=null if last else p

# The view leans toward what the player looks at, so the side that matters
# shows more ground. It follows the pointer or the stick, never a target.
func look(g,dt):
	var want=Vector2.ZERO
	if g.state=="play" and g.shake_setting>0 and not g.preview and not g.convoy.driving:
		if g.mouse_mode and not g.mobile and not g.controller:
			var view=g.get_viewport().get_visible_rect().size
			var off=(g.get_viewport().get_mouse_position()-view*.5)/view.y
			want=(off*Vector2(1.,1.48)*3.4).limit_length(1.7)*smoothstep(.1,.3,off.length())
		else:
			want=g.walking*.8
			if g.aim_id>=0 or g.controller and g.player.firing_pose:want+=g.aim*.9
	lead=lead.lerp(want,1.-exp(-dt*3.4))
	return lead

# ---- called by main.gd

# Real time in, game time out. A stop lasts a few frames and never stacks.
func flow(g,dt):
	if hold<=0.:return dt
	hold-=dt
	return dt*.06

# A blast near the hero: two frames held, the view thrown back once.
var held_at=0
func boomed(g,at,size):
	breeze.blast(at,size)
	var near=clampf(1.3-g.flat(g.player).distance_to(at)*.072,0.,1.)*size
	if near<.3 or g.state!="play":return
	var now=Time.get_ticks_msec()
	if now-held_at>420:
		held_at=now
		stop(g,.02+.03*near)
	if g.shake_setting>0:g.camera.size=minf(g.camera.size+1.15*near,g.framing()+1.5+(2.8 if g.convoy.driving else 0.))

func stop(g,seconds):
	if g.reduced or g.preview:return
	hold=maxf(hold,seconds)

func struck(g,z,dir,amount,critical,source):
	g.sound.landed(z,amount,critical,g.flat(z)-g.flat(g.player))
	if not g.reduced:flash(z,critical)
	burst(g,z,dir,amount,critical)
	if critical:crit_mark=.13
	Rags.dress(g,z)
	body.struck(g,z,dir,amount,critical,source)
	if amount>=z.vitality*.3 or critical:
		gore.spray(g,z,dir,critical or amount>42)
		stains.splash(g,z,dir,critical or amount>42)

# What a round does on the body: a spark where it enters, a red cloud that
# leaves on the far side. Fire over time and gas have no direction, no cloud.
func burst(g,z,dir,amount,critical):
	if dir.length_squared()<.01 or not z.visible:return
	var tall=.68 if z.kind==8 or z.breed>9 else (1.6 if critical else 1.12)
	var at=z.position+Vector3.UP*tall*clampf(z.scale.y,.6,1.6)
	var big=critical or amount>42
	g.gun_fx.flare(2,at-g.world(dir*.24),.42 if big else .27,"ffe2ad",.05)
	if g.blood==0:return
	var tint=Color("7f9a2a") if z.kind==5 else Color("8e1712")
	for i in (1 if g.reduced or g.blood==1 else (4 if big else 2)):
		var way=dir.rotated(looks.randf_range(-.34,.34))
		g.air.puff(at+g.world(way*.2),g.world(way*looks.randf_range(2.4,6.4),looks.randf_range(.1,1.)),g.air.STEAM,.13,looks.randf_range(.55,.95)*(1.35 if big else 1.),looks.randf_range(.24,.42),tint.darkened(looks.randf()*.35),.72,4.6,-.9,.1)

func died(g,z,dir,amount,source,critical,shatter):
	dim(z)
	var gone=not z.visible and not z.feel.has("enter")
	streak=streak+1 if streak_time>0. else 1
	streak_time=1.6
	kill_mark=.2
	g.sound.felled(streak,z.kind==7 or z.has_meta("elite"))
	entrances.cancel(z)
	body.died(g,z,dir,amount,source,critical)
	var style=""
	if z.feel.has("end"):style=Body.ENDS[z.feel.end.style]
	z.feel.erase("enter")
	gore.fallen(g,z,style)
	if style=="WALL":gore.spray(g,z,dir,true,true)
	elif shatter or critical:gore.spray(g,z,dir,true)
	if gone and not z.has_meta("nest"):g.sound.warning("splat",g.flat(z)-g.flat(g.player),-13.)
	if z.kind==7:
		stop(g,.11)
		buzz(g,"alpha")
	elif z.has_meta("elite"):
		stop(g,.05)
		buzz(g,"elite")
	stains.fallen(g,z,style)
	spectacle.died(g,z,dir,amount)

# True when an arrival owns this body for the frame.
func arriving(g,z,dt):
	if not z.feel.has("seed"):Rags.dress(g,z)
	return entrances.step(g,z,dt)

func posed(g,z,dt):
	body.pose(g,z,dt)
	if z.lost:sever.pose(g,z,dt)
func fall(g,z,dt):
	if (z.feel.has("stray") or z.feel.has("drag")) and sever.last(g,z,dt):return true
	return body.fall(g,z,dt)

func fired(g,shotgun):
	g.sound.gun(g.gun)
	done("shot")
	var row=weight(g.gun)
	nudge(g,-g.aim,row[1])
	if row[2]>0.:buzz(g,"heavy_shot",row[2])
	counting(g)

# How a class of gun sits in the hands: kick of the arms, push of the view,
# strength of the phone. A big gun is slow and heavy, a small one hardly moves.
const WEIGHT={"pistol":[.075,.022,0.],"smg":[.036,.009,0.],"rifle":[.062,.017,0.],"heavy":[.082,.021,0.],"revolver":[.135,.05,.8],"shotgun":[.156,.058,1.],
	"sniper":[.19,.085,1.3],"rail":[.18,.082,1.3],"rocket":[.19,.085,1.4],"launcher":[.15,.06,1.1],"sonic":[.12,.045,.8],"energy":[.055,.014,0.],"cryo":[.04,.01,0.],
	"air":[.035,.0,0.],"bow":[.05,.012,0.],"saw":[.11,.036,.6],"bio":[.07,.02,0.],"flame":[.019,0.,0.]}
func weight(gun):return WEIGHT[Sound.REPORT[gun]]
const Sound=preload("res://old/audio.gd")

# The last rounds ring higher and higher, the very last one rings empty.
func counting(g):
	var left=g.ammo[g.gun]
	var few=clampi(ceili(g.capacity(g.gun)*.2),1,6)
	if g.gun==12:return
	if left==0:g.sound.play("last",-12.)
	elif left<few:g.sound.play("metal",-21.+1.2*(few-left),1.+.11*(few-left))

# A hit body lights up for two frames. Only its own surface, never the air.
var lit={}
static var glint
func flash(z,critical):
	lit[z.get_instance_id()]=[z,.067 if critical else .05]
	for part in shell_of(z):part.material_overlay=shine()
static func shine():
	if glint==null:
		glint=StandardMaterial3D.new()
		glint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		glint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		glint.albedo_color=Color(1.,.93,.8,.42)
	return glint
static func shell_of(z):
	return [z.torso,z.head].filter(func(n):return is_instance_valid(n) and n is MeshInstance3D)
# Before a body comes apart. A piece on the ground must not keep the light.
func dim(z):
	preload("res://old/crowd.gd").out(z)
	if not lit.erase(z.get_instance_id()):return
	for part in shell_of(z):part.material_overlay=null

func hurt(g,amount,source):
	var from=g.flat(g.player).direction_to(source) if source!=null else Vector2.ZERO
	buzz(g,"hurt" if g.player.health>g.max_health()*.3 else "critical")
	if from==Vector2.ZERO:return
	nudge(g,-from,.08+minf(.13,amount*.006))
	for w in wounds:
		if w[0].dot(from)>.9:
			w[0]=from
			w[1]=1.15
			w[2]=maxf(w[2],amount)
			return
	if wounds.size()>=4:wounds.pop_front()
	wounds.append([from,1.15,amount])

func footstep(g):
	stepped+=1
	g.sound.step(ambience.ground,g.firing or haunt.creep)
	if ambience.ground==Ambience.WATER and not g.reduced:
		for i in 3:g.particle(g.surface(g.flat(g.player),.1),g.world(Vector2.from_angle(stepped+i*2.1)*.9,1.3),.05,"b5cfd6",.4,true)

# A spring pushes the camera and always brings it home.
func nudge(g,dir,amount):
	if g.shake_setting==0:return
	speed+=dir*amount*(9. if g.reduced else 24.)

func camera_offset(g):
	return push*[0.,.6,1.,1.4][g.shake_setting]

# kind: phone milliseconds, strength, weak motor, strong motor, seconds
const BUZZ={"heavy_shot":[14,.35,.25,.12,.07],"hurt":[40,.7,.45,.35,.16],"critical":[75,1.,.6,.8,.26],"elite":[30,.55,.3,.3,.12],"alpha":[160,1.,.7,1.,.5],
	"skill":[45,.6,.35,.4,.2],"loot":[16,.3,.2,0.,.06],"blast":[44,.8,.5,.35,.19]}
func buzz(g,kind,weight=1.):
	if not g.vibration or g.preview:return
	var now=Time.get_ticks_msec()
	var row=BUZZ[kind]
	if now<rumble and kind in ["heavy_shot","loot","blast"]:return
	rumble=now+int(row[4]*1000.)+30
	if g.controller:Input.start_joy_vibration(0,row[2]*weight,row[3]*weight,row[4])
	elif g.mobile and row[0]:Input.vibrate_handheld(maxi(8,roundi(row[0]*weight)),row[1])

func tick(g,dt):
	for k in asked.keys():
		asked[k]-=dt
		if asked[k]<=0.:asked.erase(k)
	streak_time-=dt
	kill_mark-=dt
	crit_mark-=dt
	for id in lit.keys():
		var row=lit[id]
		row[1]-=dt
		if row[1]>0. and is_instance_valid(row[0]):continue
		if is_instance_valid(row[0]):
			for part in shell_of(row[0]):part.material_overlay=null
		lit.erase(id)
	speed-=push*420.*dt
	speed*=exp(-dt*26.)
	push=(push+speed*dt).limit_length(.32)
	for w in wounds.duplicate():
		w[1]-=dt
		if w[1]<=0.:wounds.erase(w)
	gore.tick(g,dt)
	sever.tick(g,dt)
	powers.tick(g,dt)
	ambience.tick(g,dt)
	machines.tick(g,dt)
	haunt.tick(g,dt)
	stains.tick(g,dt)
	spectacle.tick(g,dt)
	breeze.tick(g,dt)
	growl(g,dt)
	light_loot(g,dt)
	carry(g,dt)

# Now and then one infected in earshot calls out, from where it stands.
func growl(g,dt):
	mutter-=dt
	if mutter>0.:return
	mutter=looks.randf_range(1.1,2.3)
	var here=g.flat(g.player)
	var near=g.enemies.filter(func(z):return z.health>0 and z.visible and z.kind!=7 and not z.has_meta("sleep") and g.flat(z).distance_squared_to(here)<330.)
	if not near:return
	# Those the player cannot see yet speak first, from the side they come from.
	var unseen=near.filter(func(z):return haunt.Horde.seen(g,g.flat(z))==false)
	if unseen:near=unseen
	var z=near[looks.randi()%near.size()]
	g.sound.warning(voice(z),g.flat(z)-here,-13.-.45*g.flat(z).distance_to(here),looks.randf_range(.88,1.12))

static func voice(z):
	if z.breed>9:return Sound.CRY[mini(z.breed-10,Sound.CRY.size()-1)]
	if z.kind==8 or z.breed in [10,11]:return "voice_hound"
	if z.breed>19:return preload("res://old/horrors.gd").VOICE[(z.breed-20)%10][0]
	if z.breed>11:return {12:"scrape",13:"voice_heavy",14:"voice_heavy",18:"howl"}.get(z.breed,"voice_mutant")
	if z.mutation>=21:return "voice_mutant"
	return "voice_"+{5:"spit",4:"caller",6:"heavy"}.get(z.kind,"hunter")

# ---- direction of an attack: torn wedges near the player, one per attacker

func draw(h):
	var g=h.game
	# Close to death the edge of the picture beats with the heart.
	var part=g.player.health/g.max_health()
	if part>0. and part<.34 and g.state=="play":
		var beat=.5 if g.shake_setting==0 else exp(-6.*maxf(0.,g.sound.beat-g.sound.pulse))
		h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.view),false,Color(.66,.05,.03,(.2+.26*beat)*smoothstep(.34,.22,part)))
	var center=g.screen(g.flat(g.player),1.)
	for w in wounds:
		var dir=Vector2(w[0].x,w[0].y*absf(g.camera.basis.y.z)).normalized()
		var fade=smoothstep(0.,.5,w[1])
		var size=clampf(.75+w[2]*.022,.8,1.35)
		var side=dir.orthogonal()
		var a=center+dir*(118.+14.*smoothstep(.9,1.15,w[1]))
		var ink=Color("ff4a2c",fade)
		var core=Color("ffd08a",fade)
		h.poly([a+dir*34.*size,a-side*46.*size-dir*10.,a-side*15.*size+dir*4.,a+side*8.*size-dir*2.,a+side*46.*size-dir*10.],Color("2a0c0a",fade*.75))
		h.poly([a+dir*27.*size,a-side*38.*size-dir*7.,a-side*12.*size+dir*6.,a+side*9.*size+dir*1.,a+side*38.*size-dir*7.],ink)
		h.poly([a+dir*21.*size,a-side*11.*size+dir*9.,a+side*11.*size+dir*8.],core)

# ---- loot light: a shaft per item, its colour and height tell the rank

const RANK=["e7e2cf","7fd86a","5fb4ff","c07bff","ffbd45"]
static func rank(g,part):
	if part==4:return 1
	if part in [19,13]:return 4
	if part>=12:return 3
	return 2 if part in [5,6,9,11] else 1

func shaft_mesh():
	if beam_mesh:return beam_mesh
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://old/loot_beam.gdshader")
	beam_mesh=QuadMesh.new()
	beam_mesh.size=Vector2(1.,1.)
	beam_mesh.material=mat
	return beam_mesh

func light_loot(g,dt):
	rise-=dt
	var live={}
	for d in g.drops:
		var key=d[2].get_instance_id()
		live[key]=true
		if not beams.has(key):
			var r=4 if d[1]==4 and g.player.health<g.max_health()*.3 else rank(g,d[1])
			var n=MeshInstance3D.new()
			n.mesh=shaft_mesh()
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.scale=Vector3(.42+.1*r,1.4+.62*r,1.)
			n.set_instance_shader_parameter("tint",Color("ff6d5c") if d[1]==4 else Color(RANK[r]))
			n.set_instance_shader_parameter("rank",float(r))
			g.level.add_child(n)
			n.position=g.surface(d[0],n.scale.y*.5+.05)
			beams[key]=[n,r,d[0],d[1]]
		var row=beams[key]
		if d[4]<3.:row[0].visible=fmod(d[4],.5)>.2
		if rise<=0. and row[1]>=3 and not g.reduced:
			g.particle(g.surface(d[0]+Vector2.from_angle(looks.randf()*TAU)*.25,.4),Vector3(0,1.5,0),.045,RANK[row[1]],1.1,false)
	if rise<=0.:rise=.22
	for key in beams.keys():
		if live.has(key):continue
		var row=beams[key]
		beams.erase(key)
		if is_instance_valid(row[0]):row[0].queue_free()
		if g.flat(g.player).distance_to(row[2])<1.6:taken(g,row)

# What the bag picks up jumps into the hand instead of blinking out.
func grab(g,node,tint,rank):
	var turn=node.get_meta("turn")
	for c in node.get_children():c.visible=c==turn
	grabs.append([node,0.,node.position,tint,rank])

func carry(g,dt):
	for r in grabs.duplicate():
		if not is_instance_valid(r[0]):
			grabs.erase(r)
			continue
		r[1]=minf(1.,r[1]+dt/.21)
		var t=r[1]
		var chest=g.player.position+Vector3.UP*1.1
		r[0].position=r[2].lerp(chest-Vector3.UP*.3,t*t*(3.-2.*t))+Vector3.UP*.75*sin(PI*t)
		r[0].scale=Vector3.ONE*(1.+.25*sin(PI*t)-.6*t*t)
		# The last stretch lies inside the coat.
		if t<.82:continue
		grabs.erase(r)
		r[0].queue_free()
		buzz(g,"loot",1.+.4*r[4])
		var fx=g.gun_fx
		# In front of the coat, seen from the camera, or the body hides it.
		chest+=g.camera.global_transform.basis.z*.7
		fx.flare(fx.IMPACT,chest,.26+.08*r[4],r[3],.14)
		for i in (3 if g.reduced else 4+3*r[4]):
			var way=Vector2.from_angle(i*2.4+looks.randf())
			var v=g.world(way*looks.randf_range(1.3,2.4),looks.randf_range(1.,2.6+.5*r[4]))
			fx.ribbon(fx.TRACE,chest,chest+v*.09,.07,r[3],looks.randf_range(.2,.3+.06*r[4]),1.,0.,v)

func taken(g,row):
	buzz(g,"loot")
	g.sound.found(row[1]-1)
	for i in (3 if g.reduced else 5+2*row[1]):
		var v=Vector2.from_angle(i*2.4)*.5
		g.beam(g.surface(row[2]+v,.3),g.surface(row[2]+v,1.+.3*(i%3)+.25*row[1]),.026,RANK[row[1]],.22+.04*(i%3))
