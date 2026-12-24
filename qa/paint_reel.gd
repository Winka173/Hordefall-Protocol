extends SceneTree
# Render identical gameplay with and without the world material bindings.
# Capture at 30 fps, no changes to the scene simulation for either render.
var g
var frame=-1
var dt=1./30.
var breach

func _initialize():
	g=preload("res://main.tscn").instantiate()
	g.preview=true
	root.add_child(g)

func start_scene():
	g.language=1
	g.sound.settings(true,false)
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.chosen_seed=4415
	g.choice("hq")
	g.choice("deploy")
	g.hud.visible=false
	g.arena.wreckage.rng.seed=1217
	seed(540)

func equip(id):
	g.gun=id
	g.player.equip(id,[])
	g.ammo[id]=g.CAPACITY[id]
	g.reload_time=0.
	g.shot_time=0.

func _process(_delta):
	frame+=1
	if frame==0:start_scene()
	if frame<440:
		if g.state=="flight":
			g.story.craft.fly(g,dt)
			g.update_effects(dt)
		else:g.tick(dt)
	elif frame<608:
		if frame==440:
			for i in 6:g.op.threat.spawn(g,Vector2(7.+i*.31,3.1-i*.92),0,false,[0,1,6,10,30,25][i])
			equip(1)
		var z=g.nearest(g.flat(g.player),14.)
		g.firing=z!=null and frame>=458
		if z:g.aim=g.flat(g.player).direction_to(g.flat(z))
		g.tick(dt)
		g.camera.size=lerpf(7.4,11.,smoothstep(440.,535.,frame))
		g.camera.position+=Vector3(1.28,0.,.16)
	elif frame<757:
		if frame==608:
			g.start(false,"range")
			g.arena.wreckage.rng.seed=56
			seed(312)
			var wall=g.arena.wreckage.targets[0].bounds[-2]
			breach=wall[0]
			g.player.position=g.world(breach+Vector2.DOWN.rotated(-wall[1])*4.65)
			equip(16)
		g.aim=g.flat(g.player).direction_to(breach)
		g.firing=frame==643
		g.tick(dt)
		g.camera.size=10.5
		g.camera.position+=g.world((breach-g.flat(g.player))*.55)
	else:
		if frame==757:
			g.start(false,"classic")
			g.room=4
			g.begin(120)
			g.banner=0.
			seed(9377)
			for i in 8:g.spawn(1+i%6,Vector2.from_angle(i*.76)*6.8,0)
			equip(2)
		var z=g.nearest(g.flat(g.player),13.)
		if z:g.aim=g.flat(g.player).direction_to(g.flat(z))
		g.firing=z!=null and frame>780
		g.tick(dt)
		g.camera.size=11.4
	if frame in [240,445,600,730,870]:
		print("sync ",frame," ",g.state," ",g.flat(g.player)," ",g.kills," ",g.ammo[g.gun]," ",g.enemies.size())
	if frame==876:g.sound.settings(false,false)
	if frame==884:quit()
	return false
