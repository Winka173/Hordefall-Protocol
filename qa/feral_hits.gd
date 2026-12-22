extends SceneTree
var game
var errors=[]
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

# Isolate one encounter on the range geometry with regular damage rules.
func encounter(id,test):
	game.start(false,"range")
	game.mode="classic"
	game.blood=0
	game.armor=1 if test=="plate" else 0
	game.gear=4 if test=="mask" else -1
	game.hurt=0.
	game.player.position=Vector3.ZERO
	for other in game.enemies:other.queue_free()
	game.enemies.clear()
	game.spawn(1,Vector2(0,-(1.83 if id in [26,28] else (3.3 if id==22 else 4.6))),id)
	var z=game.enemies.back()
	z.variant_timer=0.
	z.cooldown=4.
	var dt=1./60.
	var hp=game.player.health
	if test=="stagger":
		game.spawn(1,Vector2(1,-4.4),24)
		game.enemies.back().variant_timer=0.
	var amber=false
	for j in 145:
		if j==19:
			if test=="dodge":game.player.position.x=4.1
			if test=="interrupt":z.health=0
		if j==34 and test=="air":
			if z.airborne<=0.:errors.append("not in air")
			game.damage(z,999,Vector2.DOWN)
		game.advance(dt)
		game.update_enemies(dt)
		game.update_effects(dt)
		if test=="stagger" and game.pools.size()>2:errors.append("double spit")
		if id==23:
			for event in game.incidents:
				if event[1]=="volley" and event[7]=="efa849":amber=true
		if game.hurt>0:break
	var damage=hp-game.player.health
	var expected=[13,11,9,13,22,13,16][id-22] if test in ["hit","stagger"] else 0
	if damage!=expected or test=="plate" and game.armor!=0 or id==23 and not amber:
		errors.append([id,test,damage,expected,game.death_reason])
	print(game.MUTANTS[id]," ",test," HP ",damage)

func run():
	game.sound.settings(false,false)
	for id in range(22,29):
		encounter(id,"hit")
		encounter(id,"dodge")
		if id in [22,25,26,27,28]:encounter(id,"interrupt")
		if id in [22,25,27]:encounter(id,"air")
		if id==24:
			encounter(id,"mask")
			encounter(id,"stagger")
		if id==23:encounter(id,"plate")
	for blood in [0,2]:
		game.start(false,"range")
		game.blood=blood
		game.player.position=Vector3.ZERO
		game.spawn(6,Vector2(0,-2.))
		var target=game.enemies.back()
		game.damage(target,110,Vector2.UP,false,true)
		game.update_enemies(.016)
		if target.health<=0 or not target.crippled:errors.append("did not crawl")
		if blood==2 and (target.lost_leg<0 or target.calves[target.lost_leg].visible):errors.append("leg injury")
		if blood==0 and not target.calves.all(func(c):return c.visible):errors.append("blood off")
	print("Encounter failures ",errors)
	quit(int(not errors.is_empty()))
