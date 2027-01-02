extends RefCounted
# Visible streaks follow the already resolved hit segment. Damage stays hitscan.
const CAP=164
const Arms=preload("res://old/weapons.gd")
enum { FLASH, TRACE, IMPACT, ARC, RING }
var entries=[]
var mm
var noise=RandomNumberGenerator.new()
var low=false
var casing_delay=0.
var eye=Vector3(0,23,27).normalized()
const Litter=preload("res://old/litter.gd")
var litter=Litter.new()
var owned=-1

func setup(game):
	noise.seed=8643
	litter.setup(game)
	var node=MultiMeshInstance3D.new()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.level.add_child(node)
	var material=ShaderMaterial.new()
	material.shader=preload("res://old/shot.gdshader")
	material.render_priority=2
	mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.use_custom_data=true
	mm.mesh=QuadMesh.new()
	mm.mesh.material=material
	mm.instance_count=CAP
	mm.visible_instance_count=0
	node.multimesh=mm

func ribbon(kind,a,b,width,color,duration,strength=1.,travel=0.,velocity=Vector3.ZERO):
	if a.distance_squared_to(b)<.00001:return
	if entries.size()>=(70 if low else CAP):entries.pop_front()
	entries.append([kind,a,b,width,Color(color),duration,strength,travel,velocity,0.,noise.randf()])

func flare(kind,at,r,color,life):
	ribbon(kind,at-Vector3.RIGHT*r,at+Vector3.RIGHT*r,r*2.,color,life)

func tone(gun,ammo):
	if gun==13:return ["ff7531","3ddfff","94fcff"][ammo%3]
	if gun>=25 or gun in [18,19,23,24]:return Arms.TONES[gun]
	if gun==20 or gun==22:return "eae0cd"
	if gun==17 or gun==21:return "b9d4ef"
	if gun==16:return "ff6924"
	return "ffae32"

func muzzle(game,p,dir,gun,shotgun):
	var rig=game.player.action
	if rig:
		rig.game=game
		rig.fire(game.ammo[gun])
	low=game.reduced
	var tint=tone(gun,game.ammo[gun])
	# The element in the gun colours what leaves it.
	var loaded=game.mix.elements(gun)
	if loaded:tint=["ff8a2a","8fa8ff","b4ecff","c4f52e"][loaded[0][0]]
	game.air.muzzle(game,p,dir,shotgun)
	var power=1.75 if shotgun or gun in [5,10,15,16] else (.46 if gun in [3,12,17,20,22] else 1.08)
	game.flash_light.position=p
	game.flash_light.light_color=Color(tint)
	# By day the flash lights the hands and the nearest face, not the whole lawn.
	game.flash_light.light_energy=2.7*power*(.4 if game.Flesh.on and not game.arena.night else 1.)
	game.flash_light.omni_range=4.1+power*1.9
	var axis=game.world(dir)
	if gun in [18,19,23,24,25,28,31]:
		flare(RING,p,.68*power,tint,.19)
	elif gun not in [20,22]:
		var reach=noise.randf_range(.86,1.2)*power
		ribbon(FLASH,p-axis*.31*power,p+axis*1.34*reach,1.2*power,tint,.098 if shotgun else .07)
		# A tongue of gas ahead of the star, and a white core for one frame.
		ribbon(TRACE,p-axis*.1,p+axis*2.1*reach,.42*power,tint,.06,.8)
		flare(IMPACT,p+axis*.18,.3*power,"fff1cf",.045)
	if gun in [3,20,22,23,24]:return
	for i in (2 if low else (11 if shotgun else 6)):
		var v=game.world(dir.rotated(noise.randf_range(-.45,.45)),noise.randf_range(-.32,.49))*noise.randf_range(3.,9.)*power
		ribbon(TRACE,p,p+v*.053,.06,tint,noise.randf_range(.09,.2),.92,0.,v)

func trail(game,p,q,gun,pellet):
	var tint=tone(gun,game.ammo[gun])
	var span=p.distance_to(q)
	var wide=gun in [5,8,10,14,16,21,22]
	var size=.13 if pellet else (.32 if wide else .204)
	if gun==25:
		ribbon(TRACE,p,q,.33,tint,.21,.88)
		ribbon(TRACE,p,q,.12,"eeffff",.12)
		for j in 3:flare(RING,p.lerp(q,(j+1)*.22),.32,tint,.18)
	elif gun in [18,28] or (gun==13 and game.ammo[gun]%3==1):
		ribbon(ARC,p,q,.74,tint,.154)
		ribbon(ARC,p,q,.43,"d1fbff",.093,.68)
	elif gun==23:
		for i in 5:flare(RING,p.lerp(q,.18+.196*i),.29+i*.23,tint,.15+i*.047)
	elif gun==16:
		ribbon(TRACE,p,q,.65,"ff6128",.181,.95)
		for i in (6 if low else 12):
			var x=(i+.5)/(6. if low else 12.)
			game.pyro.smoke(p.lerp(q,x),.29+x*.35,Vector3(-.31,.69,.04))
	elif gun==20 or gun==22:
		ribbon(TRACE,p,q,.126,tint,.2,.56,.21)
		if gun==22:ribbon(TRACE,p,q,.063,"b7afa3",.28,.68)
		else:ribbon(TRACE,q,p,.088,"e7ebe7",.39,.59,.16)
	else:
		var width=size*noise.randf_range(.81,1.17)
		ribbon(TRACE,p,q,width,tint,clampf(.082+span*.004,.094,.166),.96,.36 if not pellet else .27)
		if gun in [19,21,26,29]:flare(RING,q,.54,tint,.24)
		if gun in [24,27,31]:flare(IMPACT,q,.51,tint,.176)
		if gun==10:ribbon(TRACE,p,q,.235,"ff801c",.184,.38)

func contact(game,p,dir,kind,pellet):
	var metal=kind in ["car","pump","pole","fence","plate","barrel","rig","works"]
	var tint="ff9b28" if metal else "efbd7a"
	game.air.contact(game,p,dir,kind,pellet)
	game.feel.stains.shot(game,p,dir,kind,pellet)
	flare(IMPACT,p,.34 if pellet else (.73 if metal else .48),tint,.104)
	var count=3 if pellet or low else (11 if metal else 6)
	for i in count:
		var v=game.world(-dir.rotated(noise.randf_range(-1.27,1.27))*noise.randf_range(1.1,6.8),noise.randf_range(-1.2,4.6))
		if metal:
			ribbon(TRACE,p,p+v*.071,.085,tint,noise.randf_range(.14,.34),1.,0.,v)
		else:
			game.particle(p,v,.09,"b3855b" if kind=="house" else "837059",.49,true)
	if not pellet:
		game.pyro.emit(game.Pyro.DUST,p,-game.world(dir*.54,-.51),.89,.57,.04,.79)

func bounce(game,fx,ground):
	fx[6].y=ground+.008
	var velocity=fx[1]
	if fx[8]==0 and casing_delay<=0. and not low:
		game.sound.warning("casing",Vector2(fx[6].x,fx[6].z)-game.flat(game.player),-22.,noise.randf_range(.9,1.12))
		casing_delay=.18
	if fx[8]<2:
		fx[1]=velocity*Vector3(.58,-.38,.58)
		fx[8]+=1
	else:
		fx[7]=Basis(Vector3.UP,velocity.x*5.)*Basis(Vector3.RIGHT,PI*.5)
		fx[6].y=ground-.038
		fx[1]=Vector3.ZERO
		fx[3]=false

# Feed the gun in hand, the one on the back and whatever they drop.
func handle(game,dt):
	var a=game.player
	if a.action:a.action.game=game
	a.load_phase=1.-clampf(game.reload_time/game.reload_duration(),0.,1.) if game.reload_time>0. else -1.
	var single=game.op.enabled and game.op.Rules.active(game.op.s,game.op.Rules.SINGLE)
	a.carry(-1 if single else (game.bag.next_gun(game) if game.bag.on else (game.primary if game.gun==0 else 0)))
	if owned>0 and owned!=game.primary and not game.bag.on and game.mode!="range" and game.state=="play":
		var side=game.world(game.aim.orthogonal()*.7)
		litter.gun(owned,a.position+Vector3(0,1.05,0)+side*.5,side*1.6+Vector3(0,1.6,0),a.rotation.y+1.1)
	owned=game.primary
	litter.tick(game,dt)

func tick(game,dt):
	handle(game,dt)
	casing_delay=maxf(0.,casing_delay-dt)
	low=game.reduced
	var n=0
	for i in range(entries.size()-1,-1,-1):
		var item=entries[i]
		var age=item[9]
		item[9]+=dt
		if age>=item[5]:
			entries.remove_at(i)
			continue
		var t=age/item[5]
		var a=item[1]
		var b=item[2]
		if item[7]>0.:
			var head=lerpf(item[7],1.,1.-pow(1.-minf(t/.52,1.),2.))
			var tail=maxf(0.,head-item[7]*(1.-smoothstep(.48,1.,t)))
			var end=b
			b=a.lerp(end,head)
			a=a.lerp(end,tail)
		var offset=item[8]*age
		if item[8]!=Vector3.ZERO:offset.y-=6.*age*age
		var axis=b-a
		var across=eye.cross(axis).normalized()
		if across.length_squared()<.01:continue
		var basis=Basis(axis,across*item[3],axis.normalized().cross(across))
		mm.set_instance_transform(n,Transform3D(basis,(a+b)*.5+offset))
		mm.set_instance_color(n,item[4])
		mm.set_instance_custom_data(n,Color(t,item[0],item[10],item[6]))
		n+=1
	mm.visible_instance_count=n
