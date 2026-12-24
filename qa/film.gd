extends "feel.gd"
# Filmstrips of one event at the camera of a real run. Start with --fixed-fps 60
# so that every drawn frame is one sixtieth of a second.
#   QA_FILM=blast|small|chain|guns|horde, or a stage kind (see below), or bench
#   QA_TIMES=0,2,5...  QA_OUT=folder  QA_NIGHT=1  QA_GUN=n
var out=""
# Settings of one scene of QA_SCENES win over the environment.
var over={}
func env(key,other):
	if over.has(key):return over[key]
	var v=OS.get_environment(key)
	return v if v else other

func still(name,crop):
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	if crop:
		var c=g.screen(focus,.6)
		var w=int(im.get_height()*.86)
		var r=Rect2i(clampi(int(c.x-w*.6),0,im.get_width()-int(w*1.2)),clampi(int(c.y-w*.55),0,im.get_height()-w),int(w*1.2),w)
		im=im.get_region(r)
	im.save_jpg("%s/%s.jpg"%[out,name],.9)
var focus=Vector2.ZERO

# ---- one body at a time, on a stage: no wave, every frame stepped by hand
#   QA_FILM=idle|walk|turn|bite|limbs|hitreact|shove|death|hero_run|hero_aim|
#           hero_dash|shots|reload|swap|mates
#   QA_ZOOM=height of the picture in metres (18.8 is the real play camera)
#   QA_SET=1,2,3,4,5   bodies, by kind   QA_FACE=degrees away from the camera
const STAGE=["idle","walk","turn","bite","limbs","hitreact","shove","death","hero_run","hero_aim","hero_dash","shots","reload","swap","mates"]
const DT=1./60.
var cast=[]
var pace=[]
var heading=0.

func stage(kind,times):
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.settings(false,false)
	for n in cast:
		if n!=g.player and is_instance_valid(n) and not n in g.enemies+g.fallen:n.queue_free()
	cast=[]
	clean()
	g.hud.visible=false
	pace=[]
	var zoom=float(env("QA_ZOOM","5.2"))
	heading=deg_to_rad(float(env("QA_FACE","35")))
	var hero=kind in ["hero_run","hero_aim","hero_dash","shots","reload","swap","mates"]
	var way=Vector2.DOWN.rotated(-heading)
	g.player.visible=hero
	g.feel.stains.setup(g)
	if hero:
		cast=[g.player]
		g.player.position=g.surface(focus)
	else:
		g.player.position=g.surface(focus+Vector2(0,9))
		var set=Array(env("QA_SET","1,2,3,4,5").split(",")).map(func(v):return int(v))
		for i in set.size():
			var p=focus+Vector2((i-(set.size()-1)*.5)*1.55,0)
			# 100 and up are mutations.
			var z=place(preload("res://feral.gd").BASE[set[i]-121] if set[i]>120 else (set[i] if set[i]<20 else 1+i%5),p,set[i]-100 if set[i]>100 else 0,p+way)
			z.rotation.y=atan2(way.x,way.y)
			z.health=9999.
			z.vitality=100.
			z.clock=i*1.3
			if env("QA_GAIT",""):z.feel.gait=int(env("QA_GAIT","0"))
			cast.append(z)
			pace.append(0.)
	if kind=="limbs":
		var lose=[["arm0"],["arm1"],["arm0","arm1"],[],[]]
		for i in cast.size():
			if i>2:
				cast[i].crippled=true
				continue
			for part in lose[i]:g.feel.sever.take(g,cast[i],part,Vector2.RIGHT,"light","")
	if kind=="mates":
		for i in 3:
			var n=g.make_actor(0,focus+Vector2(-2.4+1.6*i+(1.6 if i>0 else 0.),0))
			n.equip([1,4,2][i],[])
			cast.append(n)
	if hero:
		g.gun=int(env("QA_GUN","1"))
		g.primary=g.gun
		g.player.equip(g.gun,[])
	for i in 40:step(kind,-1)
	var f=0
	for t in times:
		while f<t:
			step(kind,f)
			f+=1
		var middle=focus
		if kind in ["hero_run","hero_aim","hero_dash"]:middle=g.flat(g.player)
		g.camera.position=g.world(middle)+Vector3(0,23,27)-g.camera.basis.y*zoom*.02
		g.camera.size=zoom
		await process_frame
		await RenderingServer.frame_post_draw
		var im=root.get_texture().get_image()
		var h=int(im.get_height()*clampf(2.9/zoom,.3,1.))
		im=im.get_region(Rect2i(0,(im.get_height()-h)/2,im.get_width(),h)) if not hero or kind=="mates" else im.get_region(Rect2i((im.get_width()-h)/2,(im.get_height()-h)/2,h,h))
		im.save_jpg("%s/%s_%03d.jpg"%[out,kind,t],.9)

# f below zero is the run-up: walkers walk, the others stand.
func step(kind,f):
	var p=g.player
	var way=Vector2.DOWN.rotated(-heading)
	match kind:
		"hero_run","hero_aim","mates":
			var aim=way if kind!="hero_aim" else way.rotated(deg_to_rad(float(env("QA_AIM","90"))))
			for n in cast:
				var speed=4.83 if f<int(env("QA_STOP","999")) else 0.
				n.firing_pose=kind=="hero_aim"
				if n==p:n.position=g.surface(g.flat(n)+way*speed*DT*1.068)
				n.rotation.y=atan2(aim.x,aim.y)
				n.animate(DT,speed,wrapf(atan2(way.x,way.y)-n.rotation.y,-PI,PI) if speed else 0.)
		"hero_dash":
			if f==0:p.start_roll(way,env("QA_LEAP","")!="")
			var u=clampf(f/11.,0.,1.)
			p.dash_pose=lerpf(p.dash_pose,float(f>=0 and f<11),1.-exp(-DT*23.))
			p.position=g.surface(g.flat(p)+way*DT*(14.*(1.5-u) if f>=0 and f<11 else 4.9))
			p.rotation.y=atan2(way.x,way.y)
			p.animate(DT,4.83,0.)
		"shots","reload","swap":
			p.rotation.y=atan2(way.x,way.y)
			p.firing_pose=kind=="shots"
			p.draw_motion=move_toward(p.draw_motion,0.,DT*4.)
			if kind=="shots" and f>=0 and f%maxi(6,int(env("QA_EVERY","12")))==0:
				p.stagger=g.feel.weight(p.action.index)[0] if p.action else .1
				if p.action:p.action.fire(5)
			if kind=="swap" and f==0:
				p.equip(int(env("QA_NEXT","4")),[])
				p.draw_motion=1.
			if kind=="reload" and f>=0:
				var u=minf(1.,f/108.)
				p.load_phase=u if u<1. else -1.
				p.load_motion=smoothstep(0.,.34,u)*(1.-smoothstep(.58,.98,u))
			p.animate(DT,0.,0.)
		_:
			for i in cast.size():
				var z=cast[i]
				if not z in g.enemies:continue
				var speed=0.
				if kind in ["walk","shove"] or kind=="death" and f<0:speed=float(env("QA_SPEED","0"))
				if kind in ["walk","shove"] and speed==0.:speed=[1.6,1.6,2.6,1.4,1.5,1.6,1.1][mini(z.kind,6)]
				if f<0 and kind in ["bite","limbs"]:speed=1.5
				if kind=="turn":z.rotation.y=lerp_angle(z.rotation.y,atan2(way.x,way.y)+(2.4 if f>=0 else 0.),1.-exp(-DT*9.))
				if kind in ["bite","limbs"] and f==0:
					z.swipe=.35
					z.feel.bite=.18
				if z.feel.has("bite"):
					z.feel.bite-=DT
					if z.feel.bite<=0.:z.feel.erase("bite")
				if kind=="hitreact" and f==0:
					# Left, right, head, belly, heavy.
					z.hit_side=[-.8,.8,0.,.1,-.1][i%5]
					g.gun=2 if i%5==4 else 1
					g.damage(z,[14,14,16,20,60][i%5],-way,i%5==2,false,g.GUNS[g.gun])
				if kind=="shove" and f==0:
					z.hit_side=[-.6,.6,0.,.1,-.1][i%5]
					g.damage(z,30.,-way,false,false,"SHOVE")
					z.knock=-way*[2.,3.5,5.,7.,10.][i%5]
				if kind=="death" and f==0:
					# Just enough, or the body comes apart.
					z.health=6.
					g.damage(z,9.,-way,false,false,"FIELD")
					if z.feel.has("end"):
						var row=Array(env("QA_ENDS","0,1,2,3,4").split(","))
						z.feel.end.style=int(row[i%row.size()])
						z.feel.end.len=Body.LENGTH[z.feel.end.style]
					continue
				var move=way*speed*DT+z.knock*DT
				if kind=="shove":z.position=g.surface(g.flat(z)+move)
				z.knock=z.knock.move_toward(Vector2.ZERO,DT*17)
				z.position.y=g.arena.terrain.height(g.flat(z))
				z.animate(DT,speed,0.)
				g.feel.posed(g,z,DT)
	g.update_fallen(DT)
	g.update_effects(DT)
	g.feel.tick(g,DT)

# Cost of 25 bodies per frame, in milliseconds: animate() and the layers above.
func bench():
	g.set_process(false)
	clean()
	for i in 25:
		var z=place(1+i%5,focus+Vector2(i%5*1.4-2.8,i/5*1.4-2.8),0)
		z.health=9999.
		z.feel.gait=i%7
	# A fixed piece of work, so that runs on a busy machine still compare.
	var ref=1e9
	for i in 40:
		var t=Time.get_ticks_usec()
		var n=0.
		for j in 10000:n+=sin(j)*.5
		ref=minf(ref,(Time.get_ticks_usec()-t)/1000.)
	print("BENCH reference %.3f ms"%ref)
	for way in ["walk","bite","hits"]:
		var laps=[]
		for round_ in 14:
			var a=0
			var b=0
			for f in 60:
				for i in 25:
					var z=g.enemies[i]
					if way=="bite" and f%50==i%50:
						z.swipe=.35
						z.feel.bite=.18
					if way=="hits" and f%12==i%12:z.feel.hit=[i%5,0.,.4,.8,1.,1.]
				var t0=Time.get_ticks_usec()
				for z in g.enemies:z.animate(DT,1.6,0.)
				var t1=Time.get_ticks_usec()
				for z in g.enemies:g.feel.posed(g,z,DT)
				a+=t1-t0
				b+=Time.get_ticks_usec()-t1
			laps.append([a/60000.,b/60000.])
		laps.sort_custom(func(x,y):return x[0]+x[1]<y[0]+y[1])
		print("BENCH %s animate %.3f ms, layers %.3f ms (best of 14, 25 bodies)"%[way,laps[0][0],laps[0][1]])
	var p=g.player
	var t=Time.get_ticks_usec()
	for i in 2000:p.animate(DT,4.8,.3)
	print("BENCH hero %.4f ms"%((Time.get_ticks_usec()-t)/2000000.))

func run():
	enter()
	clean()
	out=env("QA_OUT","user://")
	DirAccess.make_dir_recursive_absolute(out)
	var kind=env("QA_FILM","blast")
	if OS.get_environment("QA_NIGHT"):
		g.feel.haunt.set_process(false) if g.feel.haunt is Node else null
	var spot=open_ground()
	g.player.position=g.surface(spot+Vector2(-1.,2.6))
	g.player.health=9999.
	focus=spot
	g.preview=false
	g.set_process(true)
	for i in 90:await process_frame
	clean()
	g.player.position=g.surface(spot+Vector2(-1.,2.6))
	g.player.health=99999.
	var at=spot+Vector2(2.2,-2.2)
	for i in 7:
		var p=at+Vector2.from_angle(i*TAU/7)*(1.4+.5*(i%3))
		place([1,2,3,4,1,2,3][i],g.resolve(p,.4),i)
	var times=Array(env("QA_TIMES","0,1,3,6,10,16,26,44,80,150").split(",")).map(func(v):return int(v))
	if kind in STAGE or kind=="bench":
		# Many strips from one start: "walk;bite QA_SET=6,2 TAG=heavy;..." Each goes
		# to a folder of its own below QA_OUT.
		var scenes=env("QA_SCENES",kind+" TAG=.").split(";",false)
		var top=out
		for scene in scenes:
			over={}
			for word in scene.split(" ",false):
				if "=" in word:over[word.get_slice("=",0)]=word.get_slice("=",1)
				else:kind=word
			out=top+"/"+over.get("TAG",kind)
			DirAccess.make_dir_recursive_absolute(out)
			times=Array(env("QA_TIMES","0,6,12,18,24,32,42,54").split(",")).map(func(v):return int(v))
			if kind=="bench":bench()
			else:await stage(kind,times)
			g.player.position=g.surface(focus)
			g.player.roll_elapsed=-1.
			g.player.load_phase=-1.
		print("PASS []")
		quit()
		return
	g.aim=(at-g.flat(g.player)).normalized()
	for i in 4:await process_frame
	match kind:
		"blast":g.detonate(at,4.8,165,true)
		"small":g.detonate(at,2.6,60,true)
	var f=0
	for t in times:
		while f<t:
			g.player.health=99999.
			if kind=="guns":
				if f==0:
					g.gun=int(env("QA_GUN","1"))
					g.primary=g.gun
					g.player.equip(g.gun,g.parts)
				g.ammo[g.gun]=50
				var z=g.enemies.filter(func(e):return e.health>0)
				if z:g.aim=g.flat(g.player).direction_to(g.flat(z[0]))
				if g.shot_time<=0.:g.shoot()
			await process_frame
			f+=1
		await still("%s_%03d"%[kind,t],true)
	print("PASS []")
	quit()
