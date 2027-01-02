extends RefCounted
# The body as it stands, turning, with any piece tried on before it is bought.
# Nothing here spends, gives or saves anything.
const Post=preload("res://old/post.gd")
const Wardrobe=preload("res://old/wardrobe.gd")
const Passives=preload("res://old/passives.gd")
const SIZE=Vector2(430,500)
var actor
var gear=[]
var loot=-1
var part=-1
var rank=-1
var yaw=.5
var spin=0.
var shown=[]

func clear(g):
	gear=g.op.build.s.gear.duplicate()
	loot=-1
	part=-1
	rank=-1

func trial(g):
	var o=Wardrobe.spec(g)
	for i in 5:
		if gear[i]!=o.gear[i]:
			o.gear[i]=gear[i]
			if gear[i]<4:o.rise[i]=0
	if loot>=0:o.loot=o.loot.filter(func(r):return r[0]!=loot)+[[loot,1]]
	if part>=0:o.parts=o.parts.filter(func(r):return r[0]!=part)+[[part,1]]
	if rank>=0:o.rank=rank
	return o

func open(g):
	clear(g)
	yaw=.5
	shown=[]
	actor=null
	var view=SubViewport.new()
	view.size=Vector2i(SIZE*1.5)
	view.transparent_bg=true
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_2X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	g.add_child(view)
	var camera=Camera3D.new()
	view.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.9
	camera.position=Vector3(0,4.6,8.)
	camera.look_at(Vector3(0,1.16,0))
	var env=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ccd8e6")
	env.ambient_light_energy=.7
	camera.environment=env
	for s in [-1,1]:
		var light=DirectionalLight3D.new()
		view.add_child(light)
		light.rotation_degrees=Vector3(-38,32 if s<0 else -139,0)
		light.light_color=Color("ffe1b2" if s<0 else "85abba")
		light.light_energy=1.2
	actor=g.Actor.new()
	view.add_child(actor)
	actor.create(0)
	return view

func choose(g,a):
	var i=int(a.get_slice("_",1))
	match i:
		0,1,2,3,4:gear[i]=gear[i]%4+1
		5:loot=wrapi(loot+1,-1,Passives.LOOT.size())
		6:part=wrapi(part+1,-1,g.PARTS.size())
		7:rank=wrapi(rank+1,-1,4)
		8:clear(g)
		9:spin=-1.2
		10:spin=1.2

func render(h,c,desk):
	var g=h.game
	var b=g.op.build
	var plate=c+Vector2(-522,-228)
	Post.paper(h,plate,SIZE.x,470)
	var o=trial(g)
	if is_instance_valid(desk.fitting_room) and is_instance_valid(actor):
		var dt=minf(.05,h.get_process_delta_time())
		if [o,g.gun]!=shown:
			shown=[o,g.gun]
			Wardrobe.dress(actor,o)
			actor.gun_tier=o.gear[0]
			actor.gun_finish=g.player.gun_finish
			actor.gun_mod=g.player.gun_mod
			actor.equip(g.gun,g.parts)
			actor.draw_motion=.35
		yaw+=dt*(spin*3. if absf(spin)>.05 else (0. if g.reduced else .45))
		spin=move_toward(spin,0.,dt*1.8)
		actor.rotation.y=yaw
		actor.animate(dt,0.,0.)
		var tex=desk.fitting_room.get_texture()
		var k=tex.get_size()/SIZE
		h.draw_texture_rect_region(tex,Rect2(plate,Vector2(SIZE.x,470)),Rect2(0,18*k.y,SIZE.x*k.x,470*k.y))
	for i in 2:
		var at=plate+Vector2([14.,SIZE.x-98.][i],406.)
		Post.slab(h,at,84,54,["fit_9","fit_10"][i])
		Post.chevron(h,at+Vector2(42,26),Post.PEN,i*2-1,1.2)
	var x=c.x-62.
	for i in 5:
		var now=b.s.gear[i]
		var p=Vector2(x,c.y-236.+i*68.)
		var tint=Post.slab(h,p,588,60,"fit_%d"%i,false,gear[i]!=now)
		Post.Gallery.tile(h,"items",[0,4,13,17,16][i],p+Vector2(9,9),Vector2(42,42))
		h.fit(h.caps(b.KIT[i]),p+Vector2(68,29),380,23,tint,0,0)
		Post.pips(h,p+Vector2(486,29),gear[i],4,"ffe85c",16.)
	Post.field(h,Vector2(x,c.y+108.),588,62,"PASSIVE",Passives.LOOT[loot] if loot>=0 else "AS WORN","fit_5","",loot>=0)
	Post.field(h,Vector2(x,c.y+178.),290,62,"BODY PART",g.PARTS[part] if part>=0 else "AS WORN","fit_6","",part>=0)
	Post.field(h,Vector2(x+298,c.y+178.),290,62,"UNIFORM",preload("res://old/mastery.gd").LOOKS[rank] if rank>=0 else "AS WORN","fit_7","",rank>=0)
	Post.key(h,Vector2(x,c.y+254.),588,"TAKE IT OFF","fit_8")
