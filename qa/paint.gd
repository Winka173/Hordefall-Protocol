extends "operation.gd"
const Gallery=preload("res://art/gallery.gd")
const Paint=preload("res://art/materials.gd")
func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.language=1
	g.chosen_seed=4415
	g.mobile=true
	await snap("paint-title")
	g.loading_action="deploy"
	await snap("paint-load")
	g.loading_action=""
	var shown=0
	for pair in [["operators",16],["hosts",80],["alpha",40],["sector",30],["grafts",30],["arsenal",32]]:
		for i in pair[1]:
			# A page may only leave once nothing on screen uses it.
			if i%16==0:
				for k in 4:await process_frame
			var tex=Gallery.texture(pair[0],i)
			check(tex and tex.get_width()%4==0 and tex.get_height()%4==0 and (tex.get_width()>tex.get_height() if pair[0]=="arsenal" else tex.get_width()==tex.get_height()),"missing cell "+str([pair,i]))
			check(Gallery.pages.size()<=5,"gallery cache")
			shown+=1
	g.state="armory"
	for page in 4:
		g.chosen_page=page
		await snap("paint-guns"+str(page))
		if DisplayServer.get_name()!="headless":check(g.hud.actions.size()==10,"armory actions")
	g.chosen_page=0
	g.state="menu"
	g.choice("hq")
	g.desk.utility=5
	g.job=0
	await snap("paint-brief")
	g.job=2
	g.choice("service")
	await process_frame
	await snap("paint-uniform")
	g.choice("return")
	g.job=0
	g.choice("deploy")
	check(g.story.craft.hull.mesh.surface_get_material(0)==Paint.surface(Paint.AIRCRAFT),"fuselage")
	g.choice("skip")
	g.tick(.02)
	for id in [0,5,5,19]:g.attach(id)
	await snap("paint-loot")
	var actor=g.player
	check(actor.torso.mesh.surface_get_material(0)==Paint.surface(Paint.UNIFORM),"jacket")
	check(actor.weapon.mesh.surface_get_material(0)==Paint.surface(Paint.RIFLE),"weapon")
	check(g.arena.ground_material.get_shader_parameter("painted"),"ground")
	for target in g.arena.wreckage.targets:
		if target.kind not in ["house","car"]:continue
		# Modern houses are concrete, the old ones timber and brick.
		var expected=target.get("finish",Paint.object_type(target.kind))
		# Every car carries its own coat of paint on the vehicle shader.
		var worn=target.parts[0].material_override
		check(worn==Paint.surface(expected) or target.kind=="car" and worn.shader==preload("res://vehicle.gdshader"),"intact "+target.kind)
		g.arena.wreckage.refresh(target)
		check(target.surface.get_shader_parameter("paint_family")==expected,"breach")
		var copy=g.arena.wreckage.clipped(target,0,Vector4(0.,0.,1.,1.),1.)
		check(copy.material_override.get_shader_parameter("paint_atlas")==target.surface.get_shader_parameter("paint_atlas"),"displaced panel")
		copy.free()
	g.op.s.route=[2,7]
	g.op.panel(g,"paths")
	await snap("paint-route")
	if DisplayServer.get_name()!="headless":check(g.hud.actions.filter(func(a):return a[1].begins_with("travel_")).size()==2,"duplicate travel actions")
	g.menu()
	g.account.codex=["enemy.0","enemy.25","enemy.60","boss.5","boss.37"]
	g.choice("archive")
	g.choice("database")
	g.desk.filter=0
	g.desk.page=1
	await snap("paint-zombie")
	g.desk.filter=2
	g.desk.page=0
	await snap("paint-alpha")
	g.desk.page=1
	await snap("paint-rig")
	print("Gallery entries ",shown,". Families ",Paint.cache.size())
	await done()
