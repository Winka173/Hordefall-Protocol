extends "operation.gd"
# Bodies in the real game, light and camera. Each row stands on open road.
# QA_LIST="file show=foes ids=0,1,2 row=10 size=18.8 light=day; file2 ..." takes
# many pictures in one run. show: jobs foes elites alphas heads crowd. Other
# keys: gap drop turn speed base seed crop grey map pose cast.
const Actor=preload("res://actor.gd")
const Specimens=preload("res://specimens.gd")
const Strains=preload("res://strains.gd")
const Threat=preload("res://threat.gd")
var set={}
func option(key,fallback):
	return set.get(key,fallback)

func body(show,id):
	var z=Actor.new()
	g.level.add_child(z)
	if show in ["jobs","heads"]:
		z.live=true
		z.create(0)
		z.equip(1,[])
		z.Wardrobe.outfit(z,"j%d"%(id if show=="jobs" else 0))
		z.fabric.set_shader_parameter("halo",z.Wardrobe.HALO)
		if show=="heads":
			var o=z.Wardrobe.bare("j0")
			o.parts=[[id,1]]
			z.Wardrobe.dress(z,o)
		return z
	if show=="alphas":
		z.create(7)
		z.alpha(3)
		preload("res://alpha_rig.gd").attach(z,id)
		preload("res://art/headgear.gd").infected(z,id,true)
		z.set_meta("boss",id)
		return z
	var type=id if show=="foes" else int(option("base","0"))
	var row=Threat.BODIES[type]
	z.create(row[0])
	if row[1]:z.costume(row[1])
	z.set_meta("type_id",type)
	z.vitality=100.
	z.set_meta("look",id*31+int(option("seed","0")))
	Specimens.mount(z,type)
	if show=="elites":Strains.mark(z,[id])
	g.feel.Rags.dress(g,z)
	return z

func run():
	print("up ",Time.get_ticks_msec())
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	g.op.s.map=int(option("map","0"))
	g.story.zone=g.op.FORMS[g.op.s.map]
	g.room=1
	g.op.s.version=int(OS.get_environment("QA_LAYOUT")) if OS.has_environment("QA_LAYOUT") else 5
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	print("begin ",Time.get_ticks_msec())
	g.begin(120)
	print("ready ",Time.get_ticks_msec())
	if g.state=="flight":g.choice("skip")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	for line in OS.get_environment("QA_LIST").split(";",false):
		set={}
		var words=line.strip_edges().split(" ",false)
		set.out=OS.get_environment("QA_DIR").path_join(words[0]+".jpg")
		for w in words.slice(1):set[w.get_slice("=",0)]=w.get_slice("=",1)
		await picture()
	await done()

func picture():
	var light=option("light","day")
	if light=="night" and not g.arena.night and g.arena.sector:g.arena.sector.glow(g.arena)
	g.arena.night=light=="night"
	g.arena.lighting()
	g.hud.visible=false
	var show=option("show","foes")
	var ids=Array(option("ids","0,1,2,3,4,5,6,7,8,9").split(",")).map(func(v):return int(v))
	var row=int(option("row","10"))
	var gap=float(option("gap","1.9"))
	var turn=deg_to_rad(float(option("turn","20")))
	var spot=Vector2(float(option("x","0")),float(option("y","0")))
	g.player.position=g.surface(spot+Vector2(0,float(option("away","0"))))
	var list=[]
	for i in ids.size():
		var z=body(show,ids[i])
		var n=mini(row,ids.size())
		z.position=g.surface(spot+Vector2((i%row-(n-1)*.5)*gap,(i/row-(ceilf(float(ids.size())/row)-1.)*.5)*float(option("drop","3."))))
		z.rotation.y=turn
		z.clock=i*1.7
		for k in 24:
			z.animate(.033,float(option("speed","1.6")),0.)
			if z.kind and show!="alphas":g.feel.posed(g,z,.033)
		if show=="alphas" and ids[i]>=40:load("res://titan_rig.gd").pose(z,0.)
		list.append(z)
	g.track(0.)
	g.camera.size=float(option("size","18.8"))
	g.camera.position=g.surface(spot)+Vector3(0,23,27)
	g.player.visible=set.has("hero")
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	print("DRAWS ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," TRIS ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	var top=int(option("crop","0"))
	if top:img=img.get_region(Rect2i(0,(img.get_height()-top)/2,img.get_width(),top))
	img.convert(Image.FORMAT_L8 if set.has("grey") else Image.FORMAT_RGB8)
	img.save_jpg(option("out","study.jpg"),.88)
	for z in list:z.queue_free()
