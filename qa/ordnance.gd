extends SceneTree
var game
var errors=[]
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()
func check(ok,name):
	if not ok:errors.append(name)
func run():
	game.sound.settings(false,false)
	game.start(false,"range")
	game.mouse_mode=false
	game.player.position=Vector3.ZERO
	game.aim=Vector2.UP
	game.blood=0
	for i in range(25,33):
		for z in game.enemies:z.queue_free()
		game.enemies.clear()
		game.armory()
		game.choice("gun_"+str(i))
		game.shot_time=0.
		game.player.health=90
		for j in (9 if i==25 else (5 if i==28 else 1)):
			game.spawn(1,Vector2(0,-1.6-j*.73))
			var z=game.enemies.back()
			z.vitality=700.
			z.health=1. if i==31 else 700.
			if i==25:z.shield=120
		var victim=game.enemies[0]
		game.shoot()
		match i:
			25:
				for j in 8:check(game.enemies[j].health<=554 and game.enemies[j].shield==120,"rail "+str(j))
				check(game.enemies[8].health==700,"rail limit")
			26:check(victim.frozen>0.,"freeze")
			27:check(victim.burning>0.,"burn")
			28:check(game.enemies.all(func(e):return e.health<700),"arcs")
			29:check(victim.knock.length()>14.,"knockback")
			30:
				for j in 3:
					game.advance(.59 if j==0 else .154)
					check(game.incidents.filter(func(e):return e[1]=="shell").size()==2-j,"mortar "+str(j))
			31:check(game.player.health==92,"leech")
			32:check(victim.bleed>3.,"shard")
	print("Weapon effects ",errors)
	quit(int(not errors.is_empty()))
