extends SceneTree
var game
var errors=[]
const Ex=preload("res://expedition.gd")
const Phase=Ex.Phase
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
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

func run():
	seed(64082)
	game.saved={"room":3}
	game.best=800
	await snap("menu")
	game.mobile=true
	for forced in [false,true]:
		game.choice("expedition")
		check(game.state=="flight","entry")
		game.choice("skip")
		var ex=game.expedition
		var h=ex.horde
		check(game.state=="play" and game.enemies.size()==4,"landing")
		game.tick(.016)
		if not forced:await snap("land")
		ex.update(game,29.96)
		check(not ex.available(),"early relay")
		ex.update(game,.04)
		check(ex.available() and game.story.near!=null,"open relay")
		if forced:
			game.player.position=game.world(game.resolve(Vector2(-1.,5.),.42))
			var p=game.player.position
			ex.update(game,90.)
			check(ex.phase==Phase.THREAT_ESCALATION,"pressure")
			ex.update(game,30.)
			check(ex.phase==Phase.EXTRACTION_WARNING,"warning")
			game.track(0.)
			await snap("warning")
			ex.update(game,30.)
			check(game.player.position==p and ex.automatic,"no warp")
		else:
			await snap("relay")
			var pad=InputEventJoypadButton.new()
			pad.pressed=true
			pad.button_index=JOY_BUTTON_A
			game._input(pad)
			game.interact()
			check(game.story.stage==0 and game.story.collected.is_empty(),"optional loot")
		check(ex.phase==Phase.EXTRACTION_PREPARATION,"prep")
		game.pause()
		game._process(.03)
		check(game.state=="pause" and ex.battle==0,"pause")
		game.pause()
		ex.update(game,14.99)
		check(ex.phase==Phase.EXTRACTION_PREPARATION and h.issued==0,"telegraph")
		var side=h.lane
		if not forced:
			game.player.position=game.world(h.entry(side))
		else:
			game.arena.walls.append([h.entry(side),0.,Vector2(4.6,4.6)])
			game.walkable.clear()
			game.origin=Vector2i(99,99)
		ex.update(game,.02)
		check(h.lane!=side and h.warning>0 and h.issued==0,"reroute")
		ex.update(game,2.2)
		check(h.issued==0,"hold reinforcements")
		game.player.position=Vector3.ZERO
		game.track(0)
		if not forced:await snap("reroute")
		clear_pack()
		for j in 1200:
			ex.update(game,.1)
			if ex.phase==Phase.BOSS_ENCOUNTER:break
			if h.issued>0 and j%10==0:clear_pack()
			if j%80==0:await process_frame
		print("forced=",forced," battle=",ex.battle," issued=",h.issued," cleared=",h.cleared)
		check(ex.phase==Phase.BOSS_ENCOUNTER and h.issued==h.TOTAL and h.cleared>=h.QUOTA and ex.battle>=75,"boss")
		if not game.current_boss:break
		check(game.enemies.filter(func(z):return z.kind==7).size()==1,"unique boss")
		game.current_boss.position=game.world(Vector2(3.,-2.))
		if not forced:await snap("alpha")
		game.detonate(Vector2(3.,-2.),3.,2200,false)
		var scrap=game.scrap
		ex.defeated(game,game.current_boss)
		ex.update(game,5.)
		check(ex.rewarded and ex.phase==Phase.EXTRACTION_READY and scrap==game.scrap,"reward")
		game.spawn(1,Vector2.ZERO)
		check(game.enemies.is_empty(),"reinforcements")
		game.player.health=76
		game.ammo[game.primary]=4
		game.attach(2)
		game.interact()
		game.interact()
		check(game.room==1 and game.story.zone==1 and game.state=="play" and game.enemies.is_empty(),"transition")
		check(game.player.health==76 and game.ammo[game.primary]==4 and game.parts.has(2) and game.scrap==scrap,"loadout")
		ex.update(game,2.1)
		if forced:await snap("arrival")
		game.interact()
		check(game.state=="victory" and game.saved.room==3,"end")
		game.menu()
		await process_frame
	game.choice("expedition")
	game.choice("skip")
	game.checkpoint()
	game.player.health=0
	game.tick(.016)
	check(game.state=="death" and game.expedition_saved.is_empty() and game.saved.room==3,"death")
	game.choice("retry")
	check(game.state=="flight" and not game.expedition.rewarded,"fresh")
	game.choice("skip")
	game.menu()
	await process_frame
	done()
