extends "color.gd"
# Can the infected be told apart by outline alone? Line-ups at the size of real
# play, the same as black shapes, a walking crowd of 25 by day and by night, and
# the distance of every pair of roles: 1-IoU of two masks with the feet laid on
# each other, the mean over four headings.
#   QA_TAG names the sheets, QA_SET picks sets (crowd,common,story,types,breeds,
#   elites,seeds,walk,hurt), QA_ZOOM=2.5 for a closer look, QA_TURN one heading
const Actor=preload("res://actor.gd")
const Threat=preload("res://threat.gd")
const C=preload("res://catalog.gd")
const Specimens=preload("res://specimens.gd")
const Strains=preload("res://strains.gd")
const Rags=preload("res://rags.gd")
const PACE=[0,2.29,1.74,3.41,2.09,1.93,1.68,2.16,4.13]
const TURNS=[.35,1.75,3.6,5.2]
const SIZE=Vector2i(1280,720)
const HALF=58
# Lowest distance allowed inside a set, and how many of the closest are printed.
const LIMIT={"types_of":.0,"common":.27,"story":.22,"types":.24,"breeds":.3,"elites":.2}
var tag=""
var view
var cam
var sun
var black
var labels=[]

func stage():
	view=SubViewport.new()
	view.size=SIZE
	view.msaa_3d=Viewport.MSAA_4X
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("6b6a66")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("9aa2ad")
	env.environment.ambient_light_energy=.6
	view.add_child(env)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-52,-38,0)
	sun.light_color=Color("ffe2b8")
	sun.light_energy=1.1
	view.add_child(sun)
	cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.position=Vector3(0,23,27)
	cam.far=120.
	view.add_child(cam)
	cam.look_at(Vector3(0,.85,0))
	black=StandardMaterial3D.new()
	black.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color=Color.BLACK

# [name, kind, variant, species or -1, elite or -1, seed]
func rows_of(set_id):
	var out=[]
	match set_id:
		"common":
			for id in 10:out.append([C.ENEMIES[id][0],-1,0,id,-1,3])
			out.append(["Hound",8,0,-1,-1,0])
		"story":
			for k in range(1,7):out.append(["kind %d"%k,k,0,-1,-1,3])
			out.append(["Hound",8,0,-1,-1,0])
			for m in range(1,21):out.append([g.MUTANTS[m],1+m%5,m,-1,-1,3])
			for m in range(21,29):out.append([g.MUTANTS[m],Actor.Feral.BASE[m-21],m,-1,-1,3])
		"types":for id in range(10,80):out.append([C.ENEMIES[id][0],-1,0,id,-1,3])
		"breeds":for id in range(80,Threat.BODIES.size()):out.append([C.ENEMIES[id][0],-1,0,id,-1,3])
		"elites":
			out.append([C.ENEMIES[0][0],-1,0,0,-1,3])
			for e in 32:out.append(["E "+Strains.LABELS[e],-1,0,0,e,3])
		"types_of":
			# Every body type of the ordinary ones, then of each kind in the story.
			for b in 10:
				for k in range(1,7):
					for s in range(3,900,17):
						if Actor.Builds.pick({"mutation":0,"kind":k},-1,s)==b:
							out.append(["%s %d"%[["PLAIN","FAT","GAUNT","BENT","BROAD","SMALL","LEGS","STUMP","SPRINT","SPIT"][b],k],k,0,-1,-1,s])
							break
		"seeds":
			for i in 40:out.append(["",-1,0,[0,0,3,0,4,0,1,0][i%8] if i>19 else 0,-1,hash(i*31+7)%100000])
			for i in 40:out.append(["",1+i%6,0,-1,-1,hash(i*17+3)%100000])
	return out

func body(row):
	var z=Actor.new()
	view.add_child(z)
	var id=row[3]
	var kind=row[1]
	var suit=row[2]
	if id>=0:
		kind=Threat.BODIES[id][0]
		suit=Threat.BODIES[id][1]
	z.create(kind)
	if suit:z.costume(suit)
	if id<0 and suit==4:z.crippled=true
	z.vitality=100
	z.health=100
	z.set_meta("look",row[5])
	if id>=0:
		z.set_meta("type_id",id)
		if row[4]>=0:Strains.mark(z,[row[4]])
		Specimens.mount(z,id)
	Rags.dress(g,z)
	z.stride=1.
	z.clock=.8
	z.quirk=.5 if row[0] else fposmod(row[5]*.37,1.)
	z.breath=0.
	return z

func walk(z,steps=50,speed=-1.):
	if speed<0.:speed=PACE[z.kind]
	for i in steps:
		z.animate(1./60.,speed,0.)
		g.feel.body.pose(g,z,1./60.)
		if z.lost:g.feel.sever.pose(g,z,1./60.)
		if z.mutation==9 and z.get_meta("type_id",-1)<0:z.torso.rotation.x=1.42

func paint_all(node,mat,keep):
	for n in node.find_children("*","MeshInstance3D",true,false):
		keep.append([n,n.material_override])
		n.material_override=mat

func shot():
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	var im=view.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im

func title(at,text):
	var l=Label.new()
	l.text=text
	l.add_theme_font_size_override("font_size",11)
	l.position=at
	view.add_child(l)
	labels.append(l)

# Lays the bodies out, columns by lines, and hands back their feet on the picture.
func lay(list,columns,zoom,turn):
	cam.size=18.8/zoom
	for l in labels:l.queue_free()
	labels.clear()
	var step=Vector2(33.4/zoom/columns,0)
	var lines=ceili(list.size()/float(columns))
	step.y=18.8/zoom/maxf(lines,3.)
	var feet=[]
	for i in list.size():
		var z=list[i][1]
		var at=Vector2((i%columns-(columns-1)*.5)*step.x,(i/columns-(lines-1)*.5)*step.y+minf(.45*step.y,1.))
		# Down the picture by one is this far along the ground.
		z.position=Vector3(at.x,0,at.y/sin(atan2(22.15,27.)))
		z.rotation.y=turn
		feet.append(cam.unproject_position(z.position))
	return feet

func bits(image,foot):
	var out=PackedInt64Array()
	var p=Vector2i(foot.round())-Vector2i(HALF,HALF+34)
	for y in HALF*2:
		for part in 3:
			var word=0
			for x in range(part*40,mini(HALF*2,part*40+40)):
				var q=p+Vector2i(x,y)
				if q.x>=0 and q.y>=0 and q.x<SIZE.x and q.y<SIZE.y and image.get_pixelv(q).r<.21:word|=1<<(x-part*40)
			out.append(word)
	return out

static func ones(x:int)->int:
	x=x-((x>>1)&0x5555555555)
	x=(x&0x3333333333)+((x>>2)&0x3333333333)
	x=(x+(x>>4))&0x0f0f0f0f0f
	return (x+(x>>8)+(x>>16)+(x>>24)+(x>>32))&0xff

static func far(a:PackedInt64Array,b:PackedInt64Array)->float:
	var both:=0
	var any:=0
	for i in a.size():
		var p:=a[i]
		var q:=b[i]
		if p|q==0:continue
		both+=ones(p&q)
		any+=ones(p|q)
	return 1.-float(both)/maxf(1.,any)

func save(im,label):im.save_png(ProjectSettings.globalize_path("res://../qa/crowd-%s-%s.png"%[tag,label]))

func sheet(set_id):
	var source=rows_of(set_id)
	var zoom=float(option("QA_ZOOM","1"))
	var page=int(option("QA_PAGE","40")) if zoom==1. else int(option("QA_PAGE","18"))
	var masks_=[]
	var parts=0
	for n in range(0,source.size(),page):
		var list=[]
		for row in source.slice(n,n+page):
			var z=body(row)
			walk(z)
			list.append([row,z])
			parts=maxi(parts,z.find_children("*","MeshInstance3D",true,false).filter(func(m):return m.is_visible_in_tree()).size())
		var columns=(6 if zoom>1. else (10 if set_id!="breeds" else 8))
		var turn=float(option("QA_TURN",str(TURNS[0])))
		var feet=lay(list,columns,zoom,turn)
		for i in list.size():title(feet[i]+Vector2(-34,8 if zoom==1. else 20),"%d %s"%[n+i,list[i][0][0]] if list[i][0][0] else "")
		var name_=set_id+("" if source.size()<=page else str(n/page))+("" if zoom==1. else "-close")
		save(await shot(),name_)
		var keep=[]
		for row in list:paint_all(row[1],black,keep)
		save(await shot(),name_+"-black")
		if zoom==1.:
			for l in labels:l.visible=false
			var at=masks_.size()
			for row in list:masks_.append([row[0][0],[]])
			for t in TURNS:
				feet=lay(list,columns,zoom,t)
				var im=await shot()
				for i in list.size():masks_[at+i][1].append(bits(im,feet[i]))
		for row in list:row[1].queue_free()
	if zoom!=1.:return
	var pairs=[]
	var total=0.
	var nearest_=[]
	for i in masks_.size():
		var best=9.
		for j in masks_.size():
			if i==j or j<i and set_id!="seeds":continue
			var d=0.
			for t in TURNS.size():d+=far(masks_[i][1][t],masks_[j][1][t])
			d/=TURNS.size()
			best=minf(best,d)
			total+=d
			pairs.append([d,masks_[i][0],masks_[j][0]])
		nearest_.append(best)
	pairs.sort_custom(func(a,b):return a[0]<b[0])
	print("%s: %d bodies, mean distance %.3f, closest %.3f, most parts drawn %d"%[set_id,masks_.size(),total/pairs.size(),pairs[0][0],parts])
	if set_id=="seeds":
		print("  mean distance to the nearest twin %.3f"%(nearest_.reduce(func(a,b):return a+b)/nearest_.size()))
		return
	print("  "+", ".join(pairs.slice(0,int(option("QA_LIST","14"))).map(func(p):return "%s/%s %.2f"%[p[1],p[2],p[0]])))
	var low=pairs.filter(func(p):return p[0]<LIMIT[set_id])
	check(low.is_empty(),"%s: %d pairs under %.2f"%[set_id,low.size(),LIMIT[set_id]])

# A street full of them, by day and by night, coming at the hero.
func street(hour):
	for z in g.enemies+g.fallen:z.queue_free()
	g.enemies.clear()
	g.fallen.clear()
	g.player.position=g.surface(g.resolve(Road.street(.4,.7),.42))
	g.aim=Road.FORWARD.normalized()
	g.player.rotation.y=atan2(g.aim.x,g.aim.y)
	seed(7)
	sky(hour[1])
	g.hud.visible=false
	g.player.animate(0.,0.,0.)
	g.track(0.)
	await process_frame
	await RenderingServer.frame_post_draw
	var base=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var known=Actor.models.size()
	# The mix of a mid run: mostly common ones, a few of every dangerous sort.
	var mix=[0,0,1,3,0,4,10,0,5,3,0,30,9,0,20,7,0,40,3,2,0,6,-8,3,34]
	for i in mix.size():
		var a=i*2.399
		var at=g.resolve(g.flat(g.player)+Vector2.from_angle(a)*(2.6+6.6*sqrt((i+.5)/mix.size()))*Vector2(1.35,1.),.45)
		var id=mix[i]
		if id<0:g.spawn(8,at,0,true)
		else:
			g.spawn(Threat.BODIES[id][0],at,Threat.BODIES[id][1],true)
			g.enemies[-1].set_meta("type_id",id)
			Specimens.mount(g.enemies[-1],id)
		var z=g.enemies[-1]
		z.set_meta("look",hash(i*31+7)%100000)
		z.position=g.surface(at)
		z.visible=true
		z.airborne=0.
		Rags.dress(g,z)
		z.clock=i*1.3
		var to=g.flat(g.player)-at
		z.rotation.y=atan2(to.x,to.y)
		walk(z,30)
	g.track(0.)
	await process_frame
	await RenderingServer.frame_post_draw
	var now=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var meshes={}
	var parts=0
	var corners=0
	for z in g.enemies:
		for n in z.find_children("*","MeshInstance3D",true,false):
			if not n.is_visible_in_tree():continue
			parts+=1
			meshes[n.mesh]=true
			corners+=n.mesh.surface_get_array_len(0)
	print("%s crowd of %d: draw calls %d with, %d without, parts %d, meshes %d (cache %d, was %d), triangles %d"%[hour[0],g.enemies.size(),now,base,parts,meshes.size(),Actor.models.size(),known,corners/3])
	var im=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	save(im,"walk-"+hour[0])

# Ordinary bodies and a few roles in the open, in lines of six.
func field(rows):
	for z in g.enemies+g.fallen:z.queue_free()
	g.enemies.clear()
	g.fallen.clear()
	g.player.position=g.surface(g.resolve(Road.street(.4,.7),.42))
	sky(12.)
	g.hud.visible=false
	g.player.visible=false
	var out=[]
	for i in rows.size():
		var at=g.flat(g.player)+Vector2((i%6-2.5)*2.1,(i/6-1)*2.6)
		var id=rows[i][0]
		g.spawn(Threat.BODIES[id][0] if id>=0 else -id,at,Threat.BODIES[id][1] if id>=0 else 0,true)
		var z=g.enemies[-1]
		if id>=0:
			z.set_meta("type_id",id)
			Specimens.mount(z,id)
		z.set_meta("look",rows[i][1])
		z.position=g.surface(at)
		z.visible=true
		z.feel.erase("enter")
		z.airborne=0.
		z.rotation.y=.35+.5*sin(i*1.7)
		z.feel.erase("seed")
		Rags.dress(g,z)
		walk(z,20)
		out.append(z)
	return out

func seed_for(b,kind=1):
	for s in range(3,900,17):if Actor.Builds.pick({"mutation":0,"kind":kind},-1,s)==b:return s
	return 3

func close(label,zoom=8.6):
	g.track(0.)
	g.camera.size=zoom
	await process_frame
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	save(im,label)

func lineup():
	var rows=[]
	for b in 8:rows.append([0,seed_for(b)])
	return rows+[[3,3],[4,3],[6,3],[7,3],[9,3],[11,3],[20,3],[30,3],[40,3],[73,3]]

# What 25 of them cost: one frame of walking each, and the first mesh of a kind.
func cost():
	var rows=[]
	for i in 25:rows.append([[0,0,0,3,1,4,10,30][i%8],hash(i*31+7)%100000])
	var list=field(rows)
	var best=9999999
	for turn in 8:
		var t=Time.get_ticks_usec()
		for k in 40:
			for z in list:
				z.animate(1./60.,2.,0.)
				g.feel.body.pose(g,z,1./60.)
		best=mini(best,Time.get_ticks_usec()-t)
	var z=list[0]
	var made=[]
	for id in ["1body/0.0.1","1body/0.0.11"]:
		var ms=9999999
		for turn in 5:
			Actor.models.erase(id)
			var t=Time.get_ticks_usec()
			Rags.mesh(z,id)
			ms=mini(ms,Time.get_ticks_usec()-t)
		made.append(ms)
	var held=0
	for m in Actor.models.values():
		if m and m.get_surface_count():held+=m.surface_get_array_len(0)*28
	print("cost: a frame of 25 walking %d us, a trunk %d us, a trunk with a build %d us, %d meshes about %d MB"%[best/40,made[0],made[1],Actor.models.size(),held/1048576])

func hurt():
	var list=field(lineup())
	var parts=["arm0","fore1","shin0","half0","jaw","leg1"]
	g.feel.sever.setup(g)
	for i in list.size():
		var z=list[i]
		var ok=g.feel.sever.take(g,z,parts[i%6],Vector2(.7,.7),"heavy","")
		check(ok,"%d keeps its %s"%[i,parts[i%6]])
		walk(z,12)
	for i in 30:g.arena.wreckage.tick(g,1./60.) if g.arena.wreckage.has_method("tick") else null
	await close("hurt")
	g.player.visible=true

func dead():
	var list=field(lineup())
	for i in list.size():
		var z=list[i]
		z.shield=0.
		g.gun=[1,2,4,8][i%4]
		g.damage(z,9000. if i%3 else z.health+4.,Vector2.from_angle(i*1.3),i%5==0,false,g.GUNS[g.gun])
	for i in 14:g.update_fallen(1./60.)
	await close("dead0")
	for i in 130:
		g.update_fallen(1./60.)
		g.update_effects(1./60.)
	await close("dead1")
	g.player.visible=true

func run():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	tag=option("QA_TAG","x")
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.language=1
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(0)
	g.op.director.withdraw(g)
	stage()
	for name_ in option("QA_SET","common,story,types,breeds,elites,seeds,walk").split(","):
		if name_=="walk":for hour in [HOURS[0],HOURS[2]]:await street(hour)
		elif name_ in ["hurt","dead","cost"]:await call(name_)
		else:await sheet(name_)
	print("FAIL " if errors else "PASS ",errors)
	quit(int(not errors.is_empty()))
