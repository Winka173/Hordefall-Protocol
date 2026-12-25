extends SceneTree
var game
var errors=[]
const Ex=preload("res://expedition.gd")
const Phase=Ex.Phase
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	preload("res://rhythm.gd").always=OS.has_environment("QA_RHYTHM")
	root.add_child(game)
	game.sound.settings(false,false)
	game.language=1
	game.mouse_mode=false
	run.call_deferred()

func check(ok,what):
	if not ok:errors.append(what)

func snap(tag):
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/e18-"+tag+".png"))

func clear_pack():
	for z in game.enemies.duplicate():game.damage(z,5000,Vector2.UP)

func done():
	print("FAIL " if errors else "PASS ",errors)
	quit(int(not errors.is_empty()))

func reload_run(expected):
	var e=game.expedition
	var head=e.horde.pack()
	var health=game.enemies.map(func(z):return z.health)
	var hp=game.player.health
	var elapsed=e.battle
	var visited=game.story.collected.duplicate()
	game.preview=false
	game.checkpoint()
	game.menu()
	game.expedition_saved={}
	game.saved={}
	game.read_save()
	game.preview=true
	check(game.saved.mode=="story" and game.saved.health==84,"Story protected")
	game.choice("expedition")
	e=game.expedition
	check(e.phase==expected,"phase "+str(expected))
	var after=e.horde.pack()
	for key in head:
		var same=is_equal_approx(after[key],head[key]) if head[key] is float else after[key]==head[key]
		check(same,"director %d %s %s %s"%[expected,key,after[key],head[key]])
	check(absf(e.battle-elapsed)<.0001 and hp==game.player.health,"timers and hp")
	check(visited==game.story.collected,"loot")
	check(health==game.enemies.map(func(z):return z.health),"enemy hp")
	print("resumed ",expected," foes=",health.size()," battle=",e.battle)
	await process_frame

func run():
	if not "profile-exp18" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp18 APPDATA")
		quit(1)
		return
	game.start(false,"story")
	game.choice("skip")
	game.player.health=84
	game.checkpoint()
	game.start(false,"expedition")
	game.choice("skip")
	game.player.position=game.world(game.story.spots[0].pos)
	game.story.update(game,.1)
	game.interact()
	check(game.scrap==12,"optional salvage")
	game.ammo[0]=3
	game.switch_gun(0)
	game.armor=0
	game.gear=1
	game.player.position=game.world(game.convoy.vehicle.pos+game.story.District.street(0,2.14))
	game.convoy.toggle(game)
	game.player.position=Vector3.ZERO
	game.expedition.update(game,31.)
	check(game.convoy.driving and not game.story.near,"no call from car")
	game.player.position=game.convoy.model.position
	await reload_run(0)
	check(game.convoy.driving and game.gun==0 and game.ammo[0]==3 and game.armor==0,"transport armor ammo")
	game.convoy.exit_car(game)
	game.player.position=Vector3.ZERO
	game.expedition.update(game,90.)
	await reload_run(1)
	game.expedition.update(game,30.)
	await reload_run(2)
	game.expedition.update(game,30.)
	game.expedition.update(game,9.)
	game.tool=7
	game.use_tool()
	game.lob(Vector2.ZERO,Vector2(4.,3.),140,.9)
	game.advance(.2)
	await reload_run(3)
	check(game.traps.size()==1 and game.traps[0].kind==7 and is_equal_approx(game.traps[0].life,7.8),"turret")
	check(game.incidents.any(func(e):return e[1]=="shell" and is_equal_approx(e[0],.7)),"grenade")
	game.expedition.update(game,6.1)
	for i in 12:game.expedition.update(game,1.4)
	check(game.enemies.size()<=16,"cap")
	await reload_run(4)
	check(game.enemies.filter(func(z):return z.has_meta("assault")).size()==game.expedition.horde.issued,"wave tags")
	for i in 180:
		clear_pack()
		game.expedition.update(game,1.5)
		if game.expedition.phase==5:break
		if i%15==0:await process_frame
	if game.expedition.phase!=5:
		errors.append("stalled")
		done()
		return
	game.damage(game.current_boss,123,Vector2.ZERO)
	await reload_run(5)
	var barrel=game.arena.barrels[0]
	game.current_boss.health=50
	game.current_boss.position=game.world(barrel[0]+Vector2.ONE*.15)
	game.detonate(barrel[0],1.,1)
	await reload_run(5)
	barrel=game.arena.barrels[0]
	for j in 24:game.advance(.026)
	check(game.expedition.rewarded and not game.arena.barrels.has(barrel),"chain")
	var scrap=game.scrap
	await reload_run(6)
	check(game.scrap==scrap and game.expedition.rewarded and not game.current_boss and game.arena.wreckage.broken_drums.size()>0,"reward restored")
	game.player.position=Vector3.ZERO
	game.story.update(game,.1)
	game.interact()
	await reload_run(7)
	check(game.story.zone==1 and game.expedition.automatic,"destination")
	game.start(true)
	check(game.mode=="story" and game.player.health==84 and game.story.spots[0].kind=="objective","continue story")
	game.preview=false
	game.change_profile()
	check(game.saved.is_empty() and game.expedition_saved.is_empty(),"profile 2")
	game.change_profile()
	game.change_profile()
	check(game.saved.mode=="story" and game.expedition_saved.zone==1,"profile 1")
	game.preview=true
	game.sound.settings(false,false)
	game.menu()
	await create_timer(.35).timeout
	done()
