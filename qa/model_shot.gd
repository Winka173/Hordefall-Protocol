extends "operation.gd"
# Contact sheets of real maps. QA_MAPS picks the maps, QA_VIEW is one of
# play (start), land (standing by the landmark), room, wide, close or back.
# QA_LIGHT=day|night overrides the hour, QA_COLUMNS and QA_CELL shape the sheet.
const Road=preload("res://district.gd")

func option(key,fallback):
	return OS.get_environment(key) if OS.has_environment(key) else fallback

func visit(id):
	g.op.s.map=id
	g.story.zone=g.op.FORMS[id]
	g.room=3 if id==29 else 1
	g.op.s.version=int(option("QA_LAYOUT",str(preload("res://region.gd").VERSION)))
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.begin(120)
	if g.state=="flight":g.choice("skip")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.story.radio_time=0.

func frame(view):
	var mark=g.arena.get_meta("landmark",{})
	var cam=g.camera
	g.hud.visible=false
	if view in ["play","hud"]:
		g.track(0.)
		g.hud.visible=view=="hud"
		return
	if view=="wide":
		cam.size=48.
		return
	if view=="room":
		var house=g.story.district.buildings[int(option("QA_HOUSE","0"))]
		var at=g.resolve(house[0]+Vector2(.4,.9).rotated(-house[3]),.42)
		g.player.position=g.surface(at)
		g.player.animate(0.,0.,0.)
		g.track(0.)
		g.story.district.reveal(at,9.)
		return
	if mark.is_empty():return
	var spot=mark.pos
	var stand=g.resolve(spot+mark.get("stand",Vector2(-1.6,2.6)),.45)
	g.player.position=g.surface(stand)
	g.aim=stand.direction_to(spot)
	g.player.rotation.y=atan2(g.aim.x,g.aim.y)
	g.player.animate(0.,0.,0.)
	g.track(0.)
	g.story.district.reveal(stand,.4)
	if view=="land":return
	var look=g.surface(spot,mark.get("height",3.)*.42)
	var from={"close":Vector3(5.,9.,12.),"back":Vector3(-11.,9.,-7.),"side":Vector3(14.,6.,3.)}[view]
	cam.position=look+from*2.
	cam.look_at(look)
	cam.size=mark.get("zoom",mark.get("height",3.)*1.5+1.6)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var maps=Array(option("QA_MAPS","0,1,10,26").split(",")).map(func(v):return int(v))
	var views=option("QA_VIEW","play").split(",")
	var columns=int(option("QA_COLUMNS","2"))
	var cell=int(option("QA_CELL","640"))
	var shots=[]
	for id in maps:
		visit(id)
		var light=option("QA_LIGHT","")
		if light:
			if light=="night" and not g.arena.night and g.arena.sector:g.arena.sector.glow(g.arena)
			g.arena.night=light=="night"
			g.arena.lighting()
		for view in views:
			g.player.position=g.surface(Vector2.ZERO)
			frame(view)
			await process_frame
			await process_frame
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			if OS.has_environment("QA_STATS"):print(id," ",view," draw calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			img.resize(cell,cell*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
	var size=shots[0].get_size()
	var sheet=Image.create(size.x*mini(columns,shots.size()),size.y*ceili(float(shots.size())/columns),false,Image.FORMAT_RGB8)
	for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%columns*size.x,i/columns*size.y))
	var path=option("QA_OUT","")
	if path.is_empty():path=ProjectSettings.globalize_path("res://../qa/"+option("QA_NAME","regions-13-sheet")+".png")
	sheet.save_png(path)
	await done()
