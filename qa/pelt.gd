extends "silhouette.gd"
# The beasts under their grown skins (game/pelt.gd). One row for each: about to
# strike, striking, limping without a paw and jaw, dead. Every part comes off,
# leaves a piece, and is cut again from its name as after a load.
# QA_OUT=picture without its ending  QA_IDS=type ids or d
const LEAP={90:"pounce",91:"charge",93:"gore",94:"maul",98:"gallop"}
func make(id,at):
	var row=[8,0] if id==8 else preload("res://threat.gd").BODIES[id]
	g.spawn(row[0],at,row[1],true)
	var z=g.enemies[-1]
	if id!=8:
		z.set_meta("type_id",id)
		preload("res://specimens.gd").mount(z,id)
	g.feel.Rags.dress(g,z)
	z.position=g.surface(at)
	z.rotation.y=1.1
	settle(z,1.2 if id!=8 else 3.)
	return z

func run():
	g.start(false,"range")
	g.hud.visible=false
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.arena.night=false
	g.arena.lighting()
	g.player.visible=false
	g.set_process(false)
	var here=g.flat(g.player)
	var ids=Array(option("QA_IDS","8,90,91,93,94,98").split(",")).map(func(x):return 8 if x=="d" else int(x))
	g.camera.size=float(option("QA_ZOOM","12"))
	g.camera.position=g.player.position+Vector3(-4.5,23,27+4.)
	var bad=[]
	for r in ids.size():
		var id=ids[r]
		for c in 4:
			var at=here+Vector2(-4.5+(c-1.5)*3.6,r*4.2-4.2)
			var z=make(id,at)
			if z.flesh==null:
				bad.append([id,"no skin"])
				continue
			match c:
				0,1:
					if id==8:
						z.blow=.1 if c==0 else .22
						z.animate(.001,0.,0.)
					else:
						z.move=LEAP[id]
						z.move_t=.5 if c==0 else .8
						z.move_draw=1. if c==0 else 0.
						z.move_go=0. if c==0 else 1.
						for i in 12:Actor.Beast.pose(z,.0,0.)
						z.flesh.tick(.016,0. if c==0 else 6.)
				2,3:
					for part in (["arm%d"%(c-2)] if id==8 else ["jaw","paw1"] if c==2 else ["arm0","leg1"]):
						var before=g.level.get_child_count()
						if not g.feel.sever.take(g,z,part,Vector2(1,0),"heavy"):bad.append([id,part,"stays on"])
						elif g.level.get_child_count()==before:bad.append([id,part,"no piece"])
					settle(z,2.,.4)
					var names=[z.torso,z.head,z.arms[0]].map(func(n):return n.get_meta("salvage")[1])
					for key in Actor.models.keys():
						if str(key).contains("~"):Actor.models.erase(key)
					z.flesh.shapes.clear()
					for name_ in names:
						var m=g.arena.wreckage.actor_mesh(name_)
						if m==null or m.get_surface_count()==0:bad.append([id,name_,"not rebuilt"])
					if c==3:
						z.flesh.harden()
						z.rotation.z=1.2
						z.position.y+=.35
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(option("QA_OUT","user://pelt")+".jpg",.93)
	for z in g.enemies:g.feel.sever.burst(g,z,g.flat(z),Vector2(1,0),"blast","")
	for i in 20:await process_frame
	print("FAIL " if bad else "PASS ",bad)
	quit()
