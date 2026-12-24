extends "persistence.gd"
const Book=preload("res://specimens.gd")
func run():
	if not ("profile-exp19" in OS.get_user_data_dir() or "profile-loot" in OS.get_user_data_dir()):
		quit(1)
		return
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.mobile=true
	g.language=1
	g.chosen_seed=47102
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.bag.on=false
	g.tick(.02)
	var count=0
	for k in Book.HOSTS.size():
		for id in Book.HOSTS[k]:
			check(Book.core(id)==k,"core type")
			count+=1
	var t=g.op.threat
	var p=g.flat(g.player)
	check(t.spawn(g,p+Vector2(3,0),0,false,34),"electrician")
	var z=g.enemies.back()
	z.rotation.y=0.
	var core=z.get_meta("core_hp")
	var stride=z.stride
	g.damage(z,3,Vector2.UP)
	check(z.get_meta("core_hp")==core,"front")
	g.damage(z,2,Vector2.DOWN)
	check(z.get_meta("core_hp")==core-2,"back")
	await disk()
	z=g.enemies.filter(func(u):return u.get_meta("type_id",-1)==34).back()
	check(z.get_meta("core_hp")==core-2 and z.torso.has_node("RelayCore"),"saved damage")
	g.damage(z,core,Vector2.UP,true)
	check(z.health>0 and z.get_meta("core_hp")==0 and z.stride<stride,"rupture")
	check(not z.torso.get_node("RelayCore").visible,"model")
	await disk()
	z=g.enemies.filter(func(u):return u.get_meta("type_id",-1)==34).back()
	check(not z.torso.has_node("RelayCore") and is_equal_approx(z.stride,stride*.79),"no regrowth")
	var before=g.op.threat.pending.size()
	z.set_meta("ability",0.)
	g.op.threat.tick(g,.01)
	check(g.op.threat.pending.size()==before,"disabled pulse")
	g.bag.on=false
	var n=g.drops.size()
	g.damage(z,5000,Vector2.UP)
	check(g.drops.size()>n,"organ drop")
	g.op.threat.boss(g,p+Vector2(4.,1.),38)
	g.damage(g.current_boss,9000,Vector2.UP,true)
	var rec=g.account.encounters["enemy.34"]
	check(rec.seen==1 and rec.down==1 and rec.broken==1 and rec.places.size()==1,"enemy record")
	check(g.account.encounters["boss.38"].down==1,"boss record")
	g.menu()
	g.choice("archive")
	g.choice("database")
	g.desk.filter=0
	g.desk.page=g.account.codex.filter(func(key):return key.begins_with("enemy.")).find("enemy.34")
	await snap("guide")
	g.choice("newgroup")
	await snap("guide-alpha")
	g.choice("prevpage")
	await process_frame
	check(g.desk.filter==2,"boss page")
	print("Core profiles ",count,", damage and breach restored, guaranteed organ, enemy and boss journals")
	await done()
