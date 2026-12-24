extends "operation.gd"
# Guns in hand: grips, moving parts, reload families, cases, heat, spare gun,
# tiers, finishes and organs. QA_GUN_SHOTS=1 also writes the picture sheets.
const Arsenal=preload("res://arsenal.gd")
const Pose=preload("res://arm_pose.gd")
const Rig=preload("res://gun_rig.gd")
var sheet=[]

func grab(size=2.7,look=Vector3(.3,1.15,.1),from=Vector3(6,9,12),crop=720,cell=300):
	var at=g.player.position+look
	g.camera.position=at+from
	g.camera.look_at(at)
	g.camera.size=size
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img=img.get_region(Rect2i((1280-crop)/2,(720-crop)/2,crop,crop))
	img.resize(cell,cell,Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGB8)
	sheet.append(img)

func save(name,columns=6,cell=300):
	var out=Image.create(columns*cell,cell*ceili(sheet.size()/float(columns)),false,Image.FORMAT_RGB8)
	for i in sheet.size():out.blit_rect(sheet[i],Rect2i(0,0,cell,cell),Vector2i(i%columns*cell,i/columns*cell))
	out.save_png(ProjectSettings.globalize_path("res://../qa/"+name+".png"))
	sheet.clear()

func face(dir):
	g.aim=dir.normalized()
	g.player.rotation.y=atan2(g.aim.x,g.aim.y)

func hold(i,mods=[]):
	g.gun=i
	g.reload_time=0.
	g.shot_time=0.
	g.player.equip(i,mods)
	g.player.action.game=g
	g.player.load_phase=-1.
	g.player.toss=0.
	for h in g.player.hands:h.on=false
	g.player.animate(0.,0.,0.)

# Distance from each hand to the point of the gun it should hold.
func slip():
	var worst=0.
	var a=g.player
	for i in 2:
		var h=a.arms[i].transform*a.fores[i].transform*Vector3(0,-Pose.LOWER,0)
		worst=maxf(worst,h.distance_to(Pose.grip(a,i)))
	return worst

func run():
	var shots=OS.get_environment("QA_GUN_SHOTS")=="1"
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=4415
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.hud.visible=false
	g.arena.night=false
	g.arena.lighting()
	var a=g.player
	face(Vector2(1,.35))
	for i in 33:
		hold(i)
		check(a.live and a.action!=null,"rig %d"%i)
		check(slip()<.05,"grip %d slips %.3f"%[i,slip()])
		var end=minf(absf(a.weapon.mesh.get_aabb().end.z-a.muzzle_length),absf(Arsenal.whole(i).get_aabb().end.z-a.muzzle_length))
		check(end<.16,"muzzle %d"%i)
		var tip=a.barrel_position(g.aim)-a.position
		check(absf(Vector2(tip.x,tip.z).cross(g.aim))<(.27 if i==16 else .2),"muzzle %d off the aim %.2f"%[i,Vector2(tip.x,tip.z).cross(g.aim)])
		check(tip.y>.95 and tip.y<1.8,"muzzle height %d %.2f"%[i,tip.y])
		check(is_equal_approx(a.muzzle_length,g.Arms.LENGTH[i]) or absf(a.muzzle_length-g.Arms.LENGTH[i])<.002,"length table %d"%i)
		# Every part has to move during a shot or a reload.
		var still={}
		for key in a.action.nodes:still[key]=[a.action.nodes[key].transform,a.action.nodes[key].visible]
		var moved={}
		var rest_hand=Pose.where(a,1)
		var travel=0.
		a.action.fire(3)
		for f in 40:
			a.animate(1./60.,0.,0.)
			for key in still:
				if not a.action.nodes[key].transform.is_equal_approx(still[key][0]) or a.action.nodes[key].visible!=still[key][1]:moved[key]=true
		for f in 91:
			a.load_phase=f/90.
			a.animate(1./60.,0.,0.)
			travel=maxf(travel,Pose.where(a,1).distance_to(rest_hand))
			for key in still:
				if not a.action.nodes[key].transform.is_equal_approx(still[key][0]) or a.action.nodes[key].visible!=still[key][1]:moved[key]=true
		a.load_phase=-1.
		for f in 60:a.animate(1./60.,0.,0.)
		check(moved.size()==still.size(),"parts of %d that never move %s"%[i,still.keys().filter(func(k):return not moved.has(k))])
		check(travel>.12,"reload hand %d travels %.2f"%[i,travel])
		check(slip()<.05,"grip %d after reload %.3f"%[i,slip()])
		for key in still:
			if key not in ["spin"]:check(a.action.nodes[key].visible==still[key][1],"part %s of %d back in place"%[key,i])
	# Cases and magazines stay on the ground.
	var litter=g.gun_fx.litter
	hold(1)
	for i in 12:
		a.action.fire(9)
		for f in 6:
			a.animate(1./60.,0.,0.)
			litter.tick(g,1./60.)
	check(a.action.heat>.35,"barrel heat %.2f"%a.action.heat)
	for f in 240:
		a.animate(1./60.,0.,0.)
		litter.tick(g,1./60.)
	check(litter.flying.is_empty(),"cases still flying")
	check(litter.groups.has(litter.BRASS) and litter.groups[litter.BRASS].mm.visible_instance_count>=12,"cases kept")
	check(litter.groups.has("mag1"),"dropped magazine")
	check(litter.landed>0,"case sound")
	check(a.action.heat<.1,"barrel cools")
	# The other gun is always on the body. The bag has its own way to drop guns.
	g.bag.on=false
	g.gun=0
	g.primary=9
	g.gun_fx.owned=9
	g.gun_fx.handle(g,.016)
	check(a.spare_id==9,"spare on the back")
	g.primary=4
	g.gun_fx.handle(g,.016)
	check(a.spare_id==4 and litter.guns.size()==1,"old gun left behind")
	for f in 240:litter.tick(g,1./60.)
	var drop=litter.guns[0]
	var lying=drop.transform*drop.mesh.get_aabb()
	print("DROP ",lying," floor ",g.arena.terrain.height(Vector2(drop.position.x,drop.position.z))," player ",a.position)
	check(litter.flying.is_empty() and lying.size.y<.45 and lying.position.y<a.position.y+.12,"dropped gun lies on the ground")
	g.gun=4
	g.gun_fx.handle(g,.016)
	check(a.spare_id==0,"sidearm holstered")
	# Tiers add silhouette, finishes recolour without touching the shape.
	var last=0
	for tier in 4:
		a.gun_tier=tier+1
		hold(1)
		var n=0
		for c in a.weapon.get_children():
			if c is MeshInstance3D and c.mesh and c not in a.action.nodes.values():
				for k in c.mesh.get_surface_count():n+=c.mesh.surface_get_array_len(k)
		check(n>last or tier==0,"tier %d"%(tier+1))
		last=n
	a.gun_tier=1
	var plain=a.weapon.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	for tint in g.Prestige.FINISH_TINT.slice(1):
		a.gun_finish=tint
		hold(1)
		var c=a.weapon.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		var changed=0
		for i in range(0,c.size(),3):changed+=int(not c[i].is_equal_approx(plain[i]))
		check(changed*3>c.size()*.55,"finish %s covers %.2f"%[tint,changed*3./c.size()])
	a.gun_finish=""
	if shots:await pictures()
	await done()

func settle():
	var litter=g.gun_fx.litter
	for f in 300:litter.tick(g,1./60.)

func pictures():
	var a=g.player
	a.gun_tier=1
	settle()
	# Brass, magazines and a discarded gun around the feet, a hot barrel, then
	# every family laid on a crate and the ally roles at play distance.
	hold(1)
	for i in 14:
		a.action.fire(9)
		for f in 5:a.animate(1./60.,0.,0.)
	await grab(2.6,Vector3(.4,1.1,.1))
	settle()
	await grab(4.6,Vector3(0,.3,0),Vector3(0,23,27))
	for i in [1,4,9,16]:
		var crate=Node3D.new()
		g.level.add_child(crate)
		crate.position=a.position+Vector3(2.5,-.6,0)
		preload("res://litter.gd").lay(crate,i,.63)
		await grab(2.6,Vector3(2.5,.1,0),Vector3(0,23,27))
		crate.free()
	var mates=[]
	for i in 6:
		var u=g.make_actor(0,g.flat(a)+Vector2(-3.4+i*1.4,2.2))
		u.gun_tier=1+[1,0,2,1,2,3][i]
		u.equip(preload("res://squad.gd").KITS[i],[])
		u.animate(0.,0.,0.)
		mates.append(u)
	await grab(9.,Vector3(0,.8,1.4),Vector3(0,23,27),720,600)
	for u in mates:u.free()
	sheet[-1].resize(300,300,Image.INTERPOLATE_LANCZOS)
	save("arms-14-ground",4)
	g.gun_fx.litter.flying.clear()
	for key in g.gun_fx.litter.groups.values():key.mm.visible_instance_count=0
	for node in g.gun_fx.litter.guns:node.hide()
	for i in 33:
		hold(i)
		await grab()
	save("arms-14-after")
	for i in 33:
		hold(i)
		await grab(2.1,Vector3(.35,1.2,0),Vector3(0,3.2,12))
	save("arms-14-after-side")
	for v in [Vector2(1,.35),Vector2(0,1),Vector2(-1,.2),Vector2(0,-1)]:
		face(v)
		for i in [1,5,16,9,20,21]:
			hold(i)
			g.gun=i
			g.primary=i
			a.carry(0 if i!=5 else 4)
			await grab(2.9,Vector3(0,1.05,0),Vector3(0,23,27))
	save("arms-14-after-turn")
	face(Vector2(1,.35))
	for i in [1,4,5,9,11,15,16,20,10,29]:
		hold(i)
		a.action.fire(2)
		for f in 6:
			a.load_phase=[.1,.22,.36,.52,.66,.85][f]
			a.load_motion=smoothstep(0.,.34,a.load_phase)*(1.-smoothstep(.58,.98,a.load_phase))
			for k in 8:a.animate(1./60.,0.,0.)
			await grab(2.3,Vector3(.3,1.1,.1))
		a.load_phase=-1.
		a.load_motion=0.
	save("arms-14-reload")
	for i in [1,4,10,9]:
		for t in 4:
			a.gun_tier=t+1
			hold(i)
			await grab(2.5,Vector3(.4,1.2,.1),Vector3(3,9,12))
	save("arms-14-tiers",4)
	a.gun_tier=1
	for i in [1,4,10,15]:
		for tint in g.Prestige.FINISH_TINT:
			a.gun_finish=tint
			hold(i)
			await grab(2.5,Vector3(.4,1.2,.1),Vector3(3,9,12))
	save("arms-14-finishes",4)
	a.gun_finish=""
	for i in 20:
		hold(1 if i%2 else 7,[i])
		await grab(1.9,Vector3(.45,1.25,.1),Vector3(3,8,12))
	save("arms-14-organs",5)
