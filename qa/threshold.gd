extends SceneTree
var g
var errors=[]
func _initialize():
	g=preload("res://main.tscn").instantiate()
	g.preview=true
	root.add_child(g)
	run.call_deferred()
func check(ok,msg):
	if not ok:errors.append(msg)

func run():
	g.sound.settings(false,false)
	g.reduced=true
	g.start(false,"story")
	g.choice("skip")
	g.story.zone=11
	g.room=7
	g.begin(120)
	var w=g.arena.wreckage
	var plane=w.targets.filter(func(t):return t.kind=="plane")[0]
	w.pressure(g,plane.bounds[5][0],1.71,215)
	check(plane.hp.count(0.)==1 and plane.hp[5]==0,"wing")
	var c=g.convoy
	g.player.position=g.world(c.vehicle.pos+Vector2(2.16,0).rotated(-c.vehicle.yaw))
	g.choice("interact")
	check(c.driving,"enter")
	g.move_id=1
	g.stick=Vector2(1,.58).normalized()
	for i in 180:
		g.walking=Vector2(.76,.65).normalized()
		c.drive(g,.01667)
	check(c.speed==0 and c.vehicle.pos.length()<g.world_limit,"edge")
	g.choice("interact")
	check(c.nearby(g),"park")
	g.choice("interact")
	check(c.driving,"reenter")
	w.pressure(g,c.vehicle.bounds[1][0],1.95,200)
	c.update(g,.016)
	check(not c.driving and g.player.visible and not c.ready(),"evacuate")
	for j in [0,4]:
		w.pressure(g,c.vehicle.bounds[j][0],1.95,200)
	check(not c.vehicle.intact,"destroy car")
	for wall in c.vehicle.bounds:check(not g.arena.walls.has(wall),"ghost wall")
	for i in 90:g.update_effects(1./30)
	g.checkpoint()
	var shards=g.saved.salvage.size()
	g.start(true)
	check(not g.convoy.vehicle.intact and not g.convoy.driving,"restored wreck")
	check(g.arena.wreckage.targets.filter(func(t):return t.kind=="plane")[0].hp[5]==0,"restored plane")
	check(shards>0 and not g.arena.wreckage.landed.is_empty(),"shards")
	g.story.zone=0
	g.begin(120)
	g.checkpoint()
	var old=g.saved.sections[3]
	old[0]=[0.,76.16,76.16]
	old[1].resize(3)
	old[3].resize(3)
	g.saved.sections.pop_back()
	g.saved.erase("transport")
	g.start(true)
	check(g.arena.wreckage.targets[3].hp.count(0.)==2,"old vehicle")
	print("Wing, boundary, boarding, ejection, collapse, debris, migration ",errors)
	quit(int(not errors.is_empty()))
