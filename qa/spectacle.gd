extends "feel.gd"
# Marks a fight leaves (game/stains.gd) and bodies that meet the world
# (game/spectacle.gd). QA_PART=pictures only draws the contact sheet.
const Stains=preload("res://stains.gd")
const Spectacle=preload("res://spectacle.gd")
var tiles=[]

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	enter()
	clean()
	var only=OS.get_environment("QA_PART")
	for part in ["pictures","rays","moments","limits"]:
		if only=="" or part in only.split(","):
			ended=""
			await call(part)
			check(ended==part,"part stopped early: "+part)
	await done()

func wipe():
	clean()
	g.feel.spectacle.held.clear()
	g.sparks.clear()

func shoot_at(z,way,amount,style):
	g.damage(z,amount,way,false,false,"FIELD")
	if is_instance_valid(z) and z.feel.has("end") and style>=0:z.feel.end.style=style

func tile(zoom=6.4):
	g.track(.1)
	if DisplayServer.get_name()=="headless":return
	g.camera.size=zoom
	g.hud.visible=false
	await process_frame
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	tiles.append(im.get_region(Rect2i(im.get_width()/2-250,im.get_height()/2-190,500,400)))
	g.hud.visible=true

func held(kind):return g.feel.spectacle.held.any(func(b):return b.kind==kind)

# Someone falls from three metres away onto the middle of a target's face.
func throw(t,local,way_local,amount,gap=1.):
	wipe()
	var at=t.pos+local.rotated(-t.yaw)
	var way=way_local.rotated(-t.yaw)
	g.player.position=g.surface(at-way*(gap+2.4))
	var z=place(1,at-way*gap,0,at-way*3.)
	shoot_at(z,way,amount,Body.BACK)
	frames(75)
	g.player.position=g.surface(at-way*2.2+way.orthogonal()*1.6)
	return z

func first(kind,test=func(_t):return true):
	for t in g.arena.wreckage.targets:
		if t.kind==kind and t.intact and not t.has("tiny") and test.call(t):return t
	return null

func pictures():
	var S=Spectacle
	var car=first("car",func(t):return t.get("state",0)!=3 and Spectacle.deck(t,1.6)<1.2 and not is_same(t,g.convoy.vehicle))
	if car:
		var foot=car.bounds.reduce(func(m,w):return maxf(m,absf((w[0]-car.pos).rotated(car.yaw).x)+w[2].x),0.)
		throw(car,Vector2(foot,1.7),Vector2(-1,0),70)
		check(held(S.CAR),"no body on the bonnet")
		check(g.fx_field.alarms.size()>0,"no alarm")
		await tile()
	var fence=first("fence")
	if fence:
		throw(fence,Vector2(-.8,.16),Vector2(0,-1),45)
		check(held(S.OVER),"no body over the fence")
		await tile()
	var house=g.story.district.buildings.filter(func(b):return b[4].intact and b[4].get("finish",-1)!=Spectacle.Geo.Paint.CONCRETE)
	if house:
		var b=house[0]
		throw(b[4],Vector2(2.32,2.83)*b[4].footprint,Vector2(0,-1),60)
		check(held(S.PANE),"no body in the window")
		await tile()
	# A post left by a broken wall.
	wipe()
	var spot=open_ground()
	g.player.position=g.surface(spot+Vector2(-1.6,1.))
	g.feel.spectacle.stake(g.surface(spot,1.05))
	shoot_at(place(2,spot+Vector2(-1.,0),0,spot+Vector2(-4,0)),Vector2.RIGHT,70,Body.BACK)
	frames(80)
	check(held(S.STAKE),"nobody on the post")
	await tile()
	# What the elements leave.
	wipe()
	var st=g.feel.stains
	for i in 4:st.lay(g,Stains.TRACE[i][0],Stains.FLOOR,spot+Vector2(-2.4+1.6*i,-.9),1.5,1.5,Vector2.UP,Color(Stains.TRACE[i][1]),.9,Stains.TRACE[i][2],.05,.6)
	st.lay(g,Stains.BODY,Stains.FLOOR,spot+Vector2(1.9,1.),1.9,2.7,Vector2(1,.2).normalized(),Color.BLACK,.95,0.,.05)
	for i in 9:st.lay(g,Stains.SOLE if i<5 else Stains.BARE,Stains.TREAD,spot+Vector2(-2.6+.5*i,.7+.13*(i%2)),.2,.41,Vector2.RIGHT,Color("4d1512"),.9-.07*i,46.,.04,0.,1.,true)
	st.lay(g,Stains.DRAG,Stains.TREAD,spot+Vector2(-1.4,1.7),.45,2.2,Vector2.RIGHT,Color("4d1512"),.9,0.,.04,0.,1.,true)
	g.player.position=g.surface(spot+Vector2(0,-2.))
	frames(70)
	await tile()
	# The same marks on something that stands.
	if car:
		wipe()
		var foot=car.bounds.reduce(func(m,w):return maxf(m,absf((w[0]-car.pos).rotated(car.yaw).x)+w[2].x),0.)
		for side in [-1,1]:
			var face=Vector2(side,0).rotated(-car.yaw)
			if face.y<.25:continue
			for j in 3:
				var hit=Stains.ahead(g,car.pos+Vector2(side*(foot+.8),-1.2+1.2*j).rotated(-car.yaw),-face,1.5)
				if hit:st.run(g,hit,car,Color("5b120f"),1.)
			g.player.position=g.surface(car.pos+face*2.6)
		frames(400)
		await tile()
	if tiles:
		var sheet=Image.create(1500,800,false,tiles[0].get_format())
		for i in mini(6,tiles.size()):sheet.blit_rect(tiles[i],Rect2i(0,0,500,400),Vector2i(500*(i%3),400*(i/3)))
		sheet.save_png(ProjectSettings.globalize_path("res://../qa/spectacle.png"))
	ended="pictures"

# The own ray has to agree with the one the guns use.
func rays():
	var rng=RandomNumberGenerator.new()
	rng.seed=5
	var bad=0
	for t in g.arena.wreckage.targets.slice(0,80):
		var dir=Vector2.from_angle(rng.randf()*TAU)
		var from=t.pos-dir*5.
		if not g.resolve(from,.1).is_equal_approx(from):continue
		var a=g.shot_limit(from,dir,4.)
		var hit=Stains.ahead(g,from,dir,4.,false)
		var b=4. if hit==null else hit[0].distance_to(from)
		if absf(a-b)>.06:bad+=1
	check(bad==0,"%d rays differ"%bad)
	ended="rays"

# Each moment happens once and gives everything back.
func moments():
	wipe()
	var spot=open_ground()
	g.player.position=g.surface(spot+Vector2(-6,0))
	var s=g.feel.spectacle
	g.preview=false
	var z=place(3,spot)
	place(1,spot+Vector2(1.6,.4))
	place(1,spot+Vector2(2.4,-.6))
	z.health=60
	z.burning=2.
	var pace=z.stride
	s.moments(g)
	check(s.torch!=null and z.stride>pace,"nobody runs burning")
	for i in 230:s.tick(g,.016)
	check(s.torch==null and is_equal_approx(z.stride,pace) and not z.has_meta("torch"),"the runner never calms down")
	s.moments(g)
	check(s.torch==null,"twice in a region")
	g.preview=true
	ended="moments"

func limits():
	wipe()
	var st=g.feel.stains
	for i in 900:st.lay(g,Stains.BURN,i%4,Vector2(i%30,i/30),1.,1.,Vector2.UP,Color.RED,1.,0.,.04,0.,1.,true)
	check(st.mm.instance_count==460,"grows")
	var old=g.blood
	g.blood=0
	st.check(g)
	check(st.info.all(func(r):return r==null or not r[0]),"blood stays when it is off")
	g.blood=old
	ended="limits"
