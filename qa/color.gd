extends "model_shot.gd"
# Is everybody easy to see? The same street and the same fight by day, dusk and
# night, then value and saturation of ground, zombies and hero read from masks.
#   QA_TAG names the pictures, QA_MAPS the maps, QA_FIGHT=0 leaves the fight out
const W=preload("res://weather.gd")
const Mark=preload("res://telegraph.gd")
const HOURS=[["day",12.],["dusk",18.4],["night",0.]]
const FOES=[[1,0],[2,0],[3,0],[4,0],[5,0],[1,0],[3,0],[2,0],[6,0],[4,2],[1,6],[5,12]]
const KEYS={"road":Color(0,0,1),"verge":Color(0,0,.5),"top":Color(1,0,1),"legs":Color(1,0,0),"hero":Color(0,1,0),"hlegs":Color(0,1,1),"ally":Color(1,1,0)}
var paints={}
var rows=[]

func sky(clock,kind=0):
	var w=g.op.weather
	w.s.merge({"kind":kind,"past":kind,"then":-1,"mix":1.,"clock":float(clock),"wet":W.LOOK.wet[kind],"lay":W.LOOK.lay[kind],"cover":-1},true)
	w.told=true
	w.masked=0.
	w.next_flash=99.
	w.blend()
	w.dark=W.sample(clock)[6]
	g.arena.night=w.dark>.45
	w.light(g.arena)
	for i in 6:w.tick(g,.2)
	for i in 5:g.air.tick(g,.3)

func flat_paint(c):
	if not paints.has(c):
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=c
		m.disable_fog=true
		paints[c]=m
	return paints[c]

func cover(node,c,old):
	for n in [node]+node.find_children("*","GeometryInstance3D",true,false):
		if n is GeometryInstance3D:
			old.append([n,n.material_override])
			n.material_override=flat_paint(c)

func grab():
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func masks():
	var old=[]
	for z in g.enemies:
		if not z.pivot:continue
		cover(z.torso,Color(1,.04*(1+g.enemies.find(z)%14),1),old)
		for n in z.thighs:cover(n,KEYS.legs,old)
	for u in g.op.team.units:
		if u.node.get("torso"):cover(u.node.pivot,KEYS.ally,old)
	var p=g.player
	var gun=p.weapon.get_parent() if p.weapon else null
	cover(p.pivot,KEYS.hlegs,old)
	for n in [p.torso,p.head]+p.arms+p.fores:
		old.append([n,flat_paint(KEYS.hlegs)])
		n.material_override=flat_paint(KEYS.hero)
	if gun:cover(p.weapon,Color.WHITE,old)
	var ground=g.arena.ground_material
	for n in g.arena.find_children("*","MeshInstance3D",true,false):
		if n.material_override==ground:cover(n,KEYS.road,old)
	var hidden=[]
	for n in g.level.find_children("*","MultiMeshInstance3D",true,false)+[g.arena.fog,g.op.weather.haze,g.op.weather.rainfall]:
		if n and n.visible:
			hidden.append(n)
			n.visible=false
	g.hud.visible=false
	var out=await grab()
	for n in hidden:n.visible=true
	old.reverse()
	for row in old:row[0].material_override=row[1]
	return out

func measure(label,image,mask):
	var sums={}
	for k in KEYS:sums[k]=[0,0.,0.,0.]
	var cells={}
	var each={}
	var loud=[1,0,0.,0.]
	for y in range(0,image.get_height(),2):
		for x in range(0,image.get_width(),2):
			var m=mask.get_pixel(x,y)
			var key=""
			if m.r>.95 and m.b>.95 and m.g<.62:
				key="top"
				var i=roundi(m.g/.04)
				if not each.has(i):each[i]=[0,0.]
				each[i][0]+=1
				each[i][1]+=image.get_pixel(x,y).get_luminance()
			for k in KEYS:
				if key=="" and absf(m.r-KEYS[k].r)+absf(m.g-KEYS[k].g)+absf(m.b-KEYS[k].b)<.12:key=k
			if key=="" and m.r+m.g+m.b<2.9:
				var o=image.get_pixel(x,y)
				loud[0]+=1
				loud[1]+=int(o.s>.5 and o.v>.4)
				loud[2]+=o.v
				loud[3]+=o.s
			if key=="":continue
			if key=="road":
				var at=g.camera.project_position(Vector2(x,y),20.)
				var ray=-g.camera.global_transform.basis.z
				at-=ray*(at.y/ray.y)
				var across=absf(Road.FORWARD.normalized().orthogonal().dot(Vector2(at.x,at.z)))
				if across>4. and across<7.:continue
				if across>=7.:key="verge"
			var c=image.get_pixel(x,y)
			var grey=c.get_luminance()
			var s=sums[key]
			s[0]+=1
			s[1]+=c.v
			s[2]+=c.s
			s[3]+=grey
			if key in ["road","verge"]:
				var id=key+str(x/20)+","+str(y/20)
				if not cells.has(id):cells[id]=[key,0,0.,0.]
				cells[id][1]+=1
				cells[id][2]+=grey
				cells[id][3]+=grey*grey
	var text=label.rpad(14)
	for k in KEYS:
		var s=sums[k]
		if s[0]>20:text+=" %s V%d S%d L%d"%[k,100*s[1]/s[0],100*s[2]/s[0],100*s[3]/s[0]]
	for k in ["road","verge"]:
		var total=0.
		var n=0
		for c in cells.values():
			if c[0]!=k or c[1]<60:continue
			n+=1
			total+=sqrt(maxf(0.,c[3]/c[1]-pow(c[2]/c[1],2)))
		text+="  %s grain %.1f"%[k,100*total/maxi(1,n)]
	var floor_=maxf(sums.road[3]/maxi(1,sums.road[0]),sums.verge[3]/maxi(1,sums.verge[0]))
	var list=each.values().filter(func(e):return e[0]>40).map(func(e):return roundi(100*e[1]/e[0]/floor_))
	list.sort()
	text+="  things V%d S%d loud %d%%"%[100*loud[2]/loud[0],100*loud[3]/loud[0],100*loud[1]/loud[0]]
	print(text+"  each/ground% "+str(list))

func crowd():
	for z in g.enemies:z.queue_free()
	for z in g.fallen:z.queue_free()
	g.enemies.clear()
	g.fallen.clear()
	seed(7)
	for i in FOES.size():
		var at=Road.street(-6.+(i%6)*2.5+.6*(i/6),[-1.6,2.6][i/6]+[0.,.9,-.5][i%3]-(3.9 if i%5==4 else 0.))
		g.feel.looks.seed=40+i*7
		g.spawn(FOES[i][0],g.resolve(at,.45),FOES[i][1],true)
		var z=g.enemies[-1]
		z.rotation.y=i*2.1
		z.visible=true
		z.airborne=0.
		z.health=600.
		z.vitality=600.
		z.cooldown=99.
		g.feel.Rags.dress(g,z)
		z.animate(.3,1.,z.rotation.y)

func take(label,map):
	g.hud.visible=false
	g.track(0.)
	var image=await grab()
	image.save_png(ProjectSettings.globalize_path("res://../qa/p19-color-%s-%d-%s.png"%[option("QA_TAG","x"),map,label]))
	measure("%d %s"%[map,label],image,await masks())

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.language=1
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	for id in Array(option("QA_MAPS","0").split(",")).map(func(v):return int(v)):
		visit(id)
		g.op.team.add(g,2,3,Vector2(1.4,-.6),-1.,"class")
		for hour in HOURS:
			g.player.position=g.surface(g.resolve(Road.street(.4,.7),.42))
			g.aim=Road.FORWARD.normalized()
			g.player.rotation.y=atan2(g.aim.x,g.aim.y)
			g.player.animate(0.,0.,0.)
			g.player.Wardrobe.tick(g,0.)
			for u in g.op.team.units:u.node.position=g.surface(g.resolve(Road.street(-1.6,2.),.4))
			crowd()
			sky(hour[1])
			await take(hour[0],id)
			if option("QA_FIGHT","1")=="0":continue
			await fight()
			await take(hour[0]+"-fight",id)
			g.mix.sweep()
			g.mix.look.reset()
			visit(id)
			g.op.team.add(g,2,3,Vector2(1.4,-.6),-1.,"class")
	await done()

# Blood, one burst of each element, one blow about to land.
func fight():
	for i in 6:g.damage(g.enemies[i],40.,Vector2.from_angle(i),false)
	g.damage(g.enemies[7],9999.,Vector2.RIGHT,true)
	var clock={}
	var spots=[Road.street(6.,-2.6),Road.street(7.4,2.6),Road.street(-6.,-2.8),Road.street(-5.,4.2)]
	for step in 26:
		if step in [1,6]:for e in [0,3]:g.mix.burst(g,spots[[0,0,0,3][e]],e,false,20.,1.)
		if step in [6,20]:g.mix.burst(g,spots[2],2,false,20.,1.)
		if step==4:
			clock={"time":.75,"duration":1.5}
			Mark.lay(g,g.level,Mark.LEAVE,Road.street(2.,3.4),1.9,"ff4e2b",clock,0)
			Mark.lay(g,g.level,Mark.LANE,Road.street(9.,-4.),.9,"ff4e2b",clock,0,0,Road.street(3.5,-4.))
		if step>4:clock.time=maxf(.3,clock.time-1./60.)
		if step==21:g.mix.burst(g,spots[1],1,false,20.,1.)
		for z in g.enemies:z.cooldown=99.
		g.player.health=120.
		g.tick(1./60.)
		if not g.mix.live(g):g.mix.look.draw(g,g.mix,1./60.)
		await process_frame
