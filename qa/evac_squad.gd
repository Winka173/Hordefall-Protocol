extends "operation.gd"
# Every squad role close up with its own gun, front and back, and the machines
# of the escort contracts. QA_PAGE: soldiers (0-2), class squad (3), escort (4).
func shot(p,size,turn):
	g.camera.position=p+Vector3(sin(turn)*16.,13.,cos(turn)*16.)
	g.camera.look_at(p)
	g.camera.size=size
	g.hud.visible=false
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.resize(1280,720,Image.INTERPOLATE_LANCZOS)
	return img.get_region(Rect2i(0,130,1280,460))

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=4279
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.player.visible=false
	var team=g.op.team
	var home=g.flat(g.player)
	var line=[]
	for page in OS.get_environment("QA_PAGE").split(","):
		var shots=[]
		if page=="4":
			for kind in [2,9]:
				var e=g.expedition.evac
				e.contracts[0]=kind
				e.s.site=0
				e.s.pos=home+Vector2(0,1.)
				if e.model:e.model.queue_free()
				e.visual(g)
				shots.append(await shot(g.world(home+Vector2(0,1.),1.),5.8,.7))
			g.expedition.evac.model.visible=false
			g.expedition.evac.marker.visible=false
		else:
			for u in line+team.units:
				u.node.queue_free()
				u.ring.queue_free()
			line.clear()
			team.units.clear()
			var ids=range(int(page)*6,int(page)*6+6) if page!="3" else range(10)
			for i in ids.size():
				var p=home+Vector2((i%6)*1.35-3.4,1.7*(i/6))
				# The squad limit does not matter for a picture.
				team.units.clear()
				var made=team.add(g,2,ids[i],p,-1.,"class") if page=="3" else team.soldier(g,ids[i],p,-1.)
				check(made,"soldier "+str(ids[i]))
				var u=team.units.back()
				line.append(u)
				u.node.position=g.surface(p)
				u.node.rotation.y=.45
				u.node.animate(.03,0.,0.)
				print(ids[i]," ",u.role," tier ",u.node.gun_tier," length ",snappedf(u.node.weapon.mesh.get_aabb().size.z,.01))
			shots.append(await shot(g.world(home+Vector2(0,.8 if page=="3" else 0.),1.),5.,.0))
			for u in line:u.node.rotation.y=2.2
			shots.append(await shot(g.world(home+Vector2(0,.8 if page=="3" else 0.),1.),5.,.0))
		var out=Image.create(1280,460*shots.size(),false,Image.FORMAT_RGB8)
		for i in shots.size():out.blit_rect(shots[i],Rect2i(0,0,1280,460),Vector2i(0,460*i))
		out.save_png(ProjectSettings.globalize_path("res://../qa/evac-squad%s.png"%page))
	await done()
