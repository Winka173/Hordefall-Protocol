extends "persistence.gd"
const Arms=preload("res://weapons.gd")
const Outfit=preload("res://outfit.gd")

func signature():
	var meshes=[]
	for item in g.player.clothing:meshes.append(item.mesh.get_instance_id())
	return meshes

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.mobile=true
	g.job=2
	g.chosen_seed=4415
	g.language=1
	g.choice("hq")
	g.account.mastery[g.job]=580
	g.choice("service")
	g.choice("wear_3")
	await process_frame
	await snap("dusk-uniforms")
	g.choice("return")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	var unique={}
	for i in Arms.NAMES.size():
		g.player.equip(i,[])
		var mesh=g.player.weapon.mesh
		check(mesh==Arms.mesh(i),"cache %d"%i)
		var vertices=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		unique[hash(vertices)]=true
		check(absf(mesh.get_aabb().end.z-g.player.muzzle_length)<.16,"muzzle %d"%i)
	check(unique.size()==33,"unique geometry")
	var looks=[]
	for j in 16:
		for rank in 4:
			g.op.s.job=j
			g.account.mastery[j]=580
			g.account.uniforms[j]=rank
			g.refresh_outfit()
			var key=signature()
			check(key not in looks,"duplicate uniform")
			looks.append(key)
	g.op.s.job=2
	g.scrap=1200
	g.op.build.s.loot[0]=1
	g.choice("forge")
	for i in 5:
		for tier in range(2,5):
			var before=signature()
			g.choice("gear_"+str(i))
			check(g.op.build.s.gear[i]==tier,"upgrade")
			check(g.player.gun_tier==tier if i==0 else signature()!=before,"visual slot %d tier %d"%[i,tier])
	g.choice("refit")
	check(g.player.gun_mod==1,"mod")
	g.choice("return")
	var full=signature()
	await disk()
	check(signature()==full and g.player.gun_tier==4 and g.player.gun_mod==1,"equipment after disk")
	for unit in g.op.team.units:
		unit.node.visible=false
		unit.ring.visible=false
	g.hud.visible=false
	g.camera.size=3.4
	var p=g.player.position
	g.camera.position=p+Vector3(-1.74,2.83,3.84)
	g.camera.look_at(p+Vector3.UP*1.07)
	g.player.rotation.y=.34
	g.player.equip(18,[1])
	await snap("dusk-armor")
	g.player.rotation.y=3.38
	await snap("dusk-back")
	g.hud.visible=true
	g.choice("forge")
	g.choice("recycle")
	check(g.player.gun_tier==1 and g.player.gun_mod==0,"recycle")
	g.choice("return")
	g.start(false,"classic")
	var kits=[]
	for id in 10:
		g.gear=id
		g.refresh_outfit()
		var key=signature()
		check(key.size()>0 and key not in kits,"story kit %d"%id)
		kits.append(key)
	g.gear=-1
	g.refresh_outfit()
	check(g.player.clothing.is_empty(),"kit removal")
	print("33 weapons, 64 uniforms, 15 upgrades, 10 kits, save and recycle")
	await done()
