extends "combos.gd"
# Which first time makes a frame late. Every action happens once, after quiet
# frames, and the worst frame that follows is printed with the script share.
# Delete user://shader_cache first to see a fresh install.
var rows=[]

func frame():
	var a=Time.get_ticks_usec()
	for z in g.enemies:z.cooldown=9.
	g.player.health=120.
	g.tick(1./60.)
	var b=Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	await process_frame
	return [(Time.get_ticks_usec()-a)*.001,(b-a)*.001]

# Every kind of material in sight: a shader or the switches of a standard one,
# drawn alone or in a batch, with or without a shadow. What a step adds here is
# what the driver may have to build at that moment.
var seen={}
func look(node,out):
	if node is Node3D and not node.visible:return
	if node is GeometryInstance3D:
		var many=node is MultiMeshInstance3D
		var idle=many and node.multimesh and node.multimesh.visible_instance_count==0
		var mesh=(node.multimesh.mesh if node.multimesh else null) if many else (node.mesh if node is MeshInstance3D else null)
		var mats=[node.material_override,node.material_overlay]
		if mesh:
			for i in mesh.get_surface_count():
				mats.append(node.get_active_material(i) if node is MeshInstance3D else mesh.surface_get_material(i))
		if not idle:
			for m in mats:
				if m==null:continue
				var name=""
				if m is ShaderMaterial:name=m.shader.resource_path if m.shader and m.shader.resource_path else "code %d"%hash(m.shader.code if m.shader else "")
				elif m is BaseMaterial3D:name="standard t%d b%d s%d c%d v%d e%d n%d x%d bb%d dd%d %s"%[m.transparency,m.blend_mode,m.shading_mode,m.cull_mode,int(m.vertex_color_use_as_albedo),int(m.emission_enabled),int(m.no_depth_test),int(m.albedo_texture!=null),m.billboard_mode,m.depth_draw_mode,node.get_class()]
				out[name+(" batch" if many else "")+(" shadow" if node.cast_shadow else "")]=node.name
	if node is Light3D and node.light_energy>0.:out["light "+node.get_class()+(" shadow" if node.shadow_enabled else "")]=node.name
	for c2 in node.get_children():look(c2,out)

func fresh_looks():
	var now={}
	look(g,now)
	var out=[]
	for k in now:
		if not seen.has(k):
			seen[k]=true
			out.append(k)
	return out

func once(label,act,n=12):
	fresh_looks()
	var calm=0.
	for i in 4:calm=maxf(calm,(await frame())[0])
	var a=Time.get_ticks_usec()
	act.call()
	var own=(Time.get_ticks_usec()-a)*.001
	var worst=[own,own]
	var new=[]
	for i in n:
		var t=await frame()
		if i==0:
			t[0]+=own
			t[1]+=own
		if t[0]>worst[0]:worst=t
		new.append_array(fresh_looks())
	rows.append([label,worst[0],worst[1],calm])
	print("%-28s worst %6.0f ms, script %6.0f, calm %4.0f"%rows.back())
	for k in new:print("    first time in sight: ",k)

func fresh(n=7,health=400.):
	pack(n,health)
	g.player.position=g.surface(home)
	for i in 3:await frame()

func trigger():
	g.ammo[g.gun]=g.CAPACITY[g.gun]
	g.reload_time=0.
	g.shot_time=0.
	g.aim=front
	g.shoot()

func run():
	part=9
	g.setting_music=false
	g.setting_fx=true
	g.language=1
	g.mobile=false
	g.chosen_seed=4422
	shown=true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	g.choice("hq")
	g.choice("practice_build")
	c=g.mix
	g.choice("return")
	clearing()
	g.toast=0.
	for i in 40:await frame()
	c.nade=-1
	c.under=0
	await once("spawn seven",func():pack(7,400.))
	arm(9)
	await once("plain shot",trigger)
	await once("kill",func():g.damage(g.enemies[0],9999,front,false,false,"QA"))
	await once("critical kill, torn",func():g.damage(g.enemies[0],9999,front,true,true,"QA"))
	for gun in [4,18,16]:
		await once("draw %s"%g.GUNS[gun],func():arm(gun))
		await once("shot %s"%g.GUNS[gun],trigger)
	for e in 4:
		await fresh()
		arm(9,e)
		await once("%s shot"%c.ELEMENTS[e][0],trigger,20)
	for f in 5:
		for e in [f%4]:
			await fresh()
			arm(9,e,f)
			await once(c.NAMES[e][f],trigger,24)
	for pair in [[0,1],[0,2],[0,3],[1,2],[1,3],[2,3]]:
		await fresh()
		await once("reaction %d%d"%pair,func():
			for z in g.enemies.slice(0,3):
				c.touch(g,z,pair[1],false,Vector2.ZERO)
				c.touch(g,z,pair[0],false,Vector2.ZERO),20)
	await fresh()
	c.nade=0
	await once("grenade",func():
		c.ready=0.
		c.throw(g,front),50)
	c.nade=-1
	for u in [1,2,3,4]:
		await fresh()
		c.under=u
		await once("under barrel %d"%u,func():
			trigger()
			c.bay=0.
			for i in 3:trigger(),16)
	c.under=0
	await fresh()
	await once("blast",func():g.detonate(home+front*5.,4.,90,true),24)
	await once("hurt",func():
		g.hurt=0.
		g.dash_time=0.
		g.injure(3,"INFECTED",home+front*4.))
	await once("dash",func():g.dash())
	await once("drop part",func():g.drop(home+front*2.,5))
	rows.sort_custom(func(a,b):return a[1]-a[3]*0.>b[1])
	var late=rows.filter(func(r):return r[1]>50.).size()
	print("LATE %d of %d first times over 50 ms, sum of time above calm %.0f ms"%[late,rows.size(),rows.reduce(func(n,r):return n+maxf(0.,r[1]-r[3]),0.)])
	for r in rows.slice(0,8):print("%-28s worst %6.0f ms, script %6.0f, calm %4.0f"%r)
	await done()
