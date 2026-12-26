extends "silhouette.gd"
# Limbs come off, their names go through a save, and the meshes are cut again.
func run():
	g.start(false,"range")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.set_process(false)
	var bad=[]
	var Flesh=preload("res://flesh.gd")
	for id in [0,5,10,20,30,41]:
		var row=preload("res://threat.gd").BODIES[id]
		g.spawn(row[0],g.flat(g.player)+Vector2(3,0),row[1],true)
		var z=g.enemies[-1]
		z.set_meta("type_id",id)
		preload("res://specimens.gd").mount(z,id)
		g.feel.Rags.dress(g,z)
		settle(z,1.2)
		for part in ["fore0","shin1","half0"]:
			var before=g.level.get_child_count()
			if not g.feel.sever.take(g,z,part,Vector2(1,0),"heavy"):bad.append([id,part,"stays on"])
			elif g.level.get_child_count()==before:bad.append([id,part,"no piece"])
			settle(z,1.2,.2)
		var names=[z.torso,z.head,z.arms[0],z.thighs[0]].map(func(n):return n.get_meta("salvage")[1])
		# As after a start of the game: nothing in the stores.
		for key in Actor.models.keys():
			if str(key).contains("~"):Actor.models.erase(key)
		Flesh.cuts.clear()
		for name_ in names:
			var m=g.arena.wreckage.actor_mesh(name_)
			if m==null or m.get_surface_count()==0:bad.append([id,name_,"not rebuilt"])
		g.feel.sever.burst(g,z,g.flat(z),Vector2(1,0),"blast","")
	for i in 40:await process_frame
	print("FAIL " if bad else "PASS ",bad)
	quit()
