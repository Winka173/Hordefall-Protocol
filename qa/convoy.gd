extends SceneTree
var game
var errors=[]
const D=preload("res://district.gd")
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()
func check(ok,what):
	if not ok:errors.append(what)
func snap(tag):
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/a17-"+tag+".png"))
func look(p,size):
	game.camera.position=game.world(p)+Vector3(0,23,27)
	game.camera.size=size
func run():
	game.sound.settings(false,false)
	game.setting_fx=false
	game.setting_music=false
	game.language=1
	game.start(false,"range")
	game.mobile=true
	game.mouse_mode=false
	game.tick(.016)
	await snap("range")
	for action in ["fort","airfield"]:
		game.choice(action)
		game.hud.visible=false
		look(Vector2.ZERO,45.)
		await snap(action)
		var d=game.arena.get_meta("district")
		for i in [0,2]:
			look(d.buildings[i][0],12.4)
			await snap(action+str(i))
		look(D.street(-12,12.82),12.4)
		await snap(action+"park")
		var c=game.convoy
		game.player.position=game.world(c.vehicle.pos+D.street(0,2.14))
		game.track(0)
		game.camera.size=14.
		game.hud.visible=true
		await snap(action+"enter")
		game.choice("interact")
		check(c.driving,"drive "+action)
		var from=c.vehicle.pos
		game.move_id=1
		game.stick=Vector2(.76,.65/1.48).normalized()
		for i in 48:game.tick(1./60)
		check(c.vehicle.pos.distance_to(from)>4.,action+" moved "+str(c.vehicle.pos.distance_to(from)))
		await snap(action+"ride")
		game.choice("interact")
		check(not c.driving and game.player.visible and game.resolve(game.flat(game.player),.34).distance_to(game.flat(game.player))<.01,"exit")
		game.choice("range_map")
	game.hud.visible=false
	for j in 6:
		game.choice("reset_range")
		var car=game.arena.wreckage.targets[1]
		var p=car.bounds[j][0]
		var dir=Vector2(1 if j%2==0 else -1,0).rotated(-car.yaw)
		game.player.position=game.world(p-dir*4.1)
		game.aim=dir
		game.shoot()
		check(car.hp[j]==0. and car.hp.count(0.)==1,"rocket side "+str(j)+" "+str(car.hp))
		await process_frame
	game.choice("reset_range")
	var w=game.arena.wreckage
	var car=w.targets[1]
	for j in [0,5,2]:
		var dir=Vector2(1 if j%2==0 else -1,0).rotated(-car.yaw)
		game.player.position=game.world(car.bounds[j][0]-dir*4.1)
		game.aim=dir
		game.ammo[16]=2
		game.shoot()
		look(car.pos,7.95)
		for i in 85:game.update_effects(.033)
		await snap("broken"+str(j))
		check(car.intact==(j!=2),"cascade "+str(j))
	game.choice("airfield")
	var hangar=game.arena.wreckage.targets[0]
	for j in [0,3,6,9]:
		var wall=hangar.bounds[j]
		var outside=Vector2(0,signf((wall[0]-hangar.pos).rotated(hangar.yaw).y)) if j<4 else Vector2(-1 if j==6 else 1,0)
		var dir=-outside.rotated(-hangar.yaw)
		game.player.position=game.world(wall[0]-dir*3.11)
		game.aim=dir
		game.ammo[16]=2
		game.shoot()
		check(hangar.hp[j]==0,"hit hangar "+str(j))
		check(hangar.intact==(j!=9),"collapse hangar "+str(j))
		look(hangar.pos,13.)
		for i in 136:game.update_effects(.033)
		await snap("hangar"+str(j))
	game.start(false,"story")
	game.choice("skip")
	game.story.zone=11
	game.room=7
	game.begin(120)
	game.setting_fx=false
	game.mouse_mode=false
	var c=game.convoy
	game.player.position=game.world(c.vehicle.pos+D.street(0,2.1))
	game.choice("interact")
	game.move_id=1
	game.stick=Vector2(.76,.65/1.48).normalized()
	for i in 26:game.tick(1./60)
	game.choice("airstrike")
	for i in 17:game.tick(1./60)
	game.checkpoint()
	var pos=c.vehicle.pos
	game.start(true)
	c=game.convoy
	check(c.driving and c.vehicle.pos.distance_to(pos)<.01 and c.charges==0 and c.run!=null,"resume")
	var t=game.fx_field.stats.explosions
	for i in 116:
		game.tick(1./30)
		if i in [22,31,50,61]:
			look(pos+D.street(6,0),18.2)
			await snap("strike"+str(i))
	check(c.run==null and game.fx_field.stats.explosions>=t+3,"strike count")
	game.choice("interact")
	game.checkpoint()
	game.start(true)
	check(not game.convoy.driving and game.convoy.charges==0,"spent")
	print("Motor pool / six direct rocket angles / strike / save ",errors)
	game.sound.settings(false,false)
	quit(int(not errors.is_empty()))
