extends "operation.gd"
# Night across a run, dark houses, habits, the last run, one hand, saving at
# once. QA_SHOTS lists the pictures to take, empty takes all.
const W=preload("res://weather.gd")
var h

func shot(label):
	if DisplayServer.get_name()=="headless":return
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/air2-"+label+".png"))

func wipe():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func go(room,map,seed_id=5247):
	g.menu()
	g.expedition_saved={}
	g.chosen_seed=seed_id
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.op.s.map=map
	g.op.s.erase("haunt")
	g.room=room
	g.story.zone=g.op.FORMS[map]
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.op.weather.s={}
	g.begin(100.)
	if g.state=="flight":g.choice("skip")
	g.tick(.02)
	h=g.feel.haunt

func stand(p,aim=Vector2.UP):
	g.player.position=g.surface(p)
	g.aim=aim.normalized()
	g.mouse_mode=false
	g.follow_flow(p)
	for i in 30:g.track(.1)

func run_for(t):
	for i in roundi(t/.04):
		g.player.health=100.
		g.tick(.04)

func dens():return g.op.front.lots.list.filter(func(l):return h.dark(l))
func inside(lot,x,y):return lot.p+(Vector2(x,y)*lot.size).rotated(-lot.yaw)

func hours():
	for n in 40:
		var o=range(4).map(func(r):return W.plan(n,r,8).clock)
		var d=o.map(func(c):return W.sample(c)[6])
		check(W.hour(o[0])==1 and W.hour(o[1])==2 and W.hour(o[2])==3 and W.hour(o[3])==3,"hours %s"%str(o))
		check(d[0]<.05 and d[1]>.05 and d[1]<.5 and d[2]>.7 and d[3]>.99,"darkness %s"%str(d))

func sleepers():
	go(0,8)
	check(g.bag.on and h.live(g),"not a real run")
	var list=dens()
	check(list.size()>0,"no dark house")
	var lot=list[0]
	wipe()
	stand(lot.porch+lot.p.direction_to(lot.porch)*2.)
	run_for(.5)
	var pack=g.enemies.filter(func(z):return z.get_meta("den",-1)==lot.address)
	check(pack.size()==2,"sleepers %d"%pack.size())
	check(g.bag.s.ground.any(func(r):return r.kind=="item" and r.pos.distance_to(lot.p)<4.),"nothing to find")
	await shot("dark-door")
	stand(inside(lot,0.,1.9),lot.porch.direction_to(lot.p))
	run_for(3.)
	check(h.creep and h.dim>.9,"no careful walk")
	check(pack.all(h.asleep),"woke without a reason")
	await shot("dark-inside")
	# A save in the middle keeps them asleep.
	g.preview=false
	g.keep()
	g.preview=true
	check(not g.expedition_saved.is_empty(),"not written")
	g.shot_time=0.
	g.op.threat.noise(g.flat(g.player),"gun",13.,1.,.8)
	run_for(2.2)
	pack=pack.filter(func(z):return is_instance_valid(z))
	check(pack.all(func(z):return not h.asleep(z)),"slept through a shot")
	check(not h.creep,"still careful")
	run_for(1.2)
	for z in pack:check(is_instance_valid(z) and (z.health<=0 or absf(z.rotation.x)<.3 and not z.feel.has("enter")),"still down %s %s %s"%[z.rotation,z.feel.get("enter"),z.health])
	await shot("dark-awake")
	for z in g.enemies.duplicate():
		if z.get_meta("den",-1)==lot.address:g.damage(z,9999,Vector2.UP)
	run_for(.6)
	check(lot.s.done,"house not cleared")
	g.start(true,"expedition")
	h=g.feel.haunt
	run_for(.5)
	check(g.enemies.filter(h.asleep).size()>=2,"asleep after loading %d"%g.enemies.filter(h.asleep).size())

# Open ground with a clear line to a point.
func beside(p,far):
	for k in 24:
		var q=p+Vector2.from_angle(1.+k*.262)*far
		if h.vacant(g,q) and g.shot_limit(p,p.direction_to(q),far)>=far-.1:return q
	return p+Vector2(far,0)

func habits():
	var all=[[0,0,"queue"],[3,19,"rows"],[1,13,"file"],[1,6,"car"],[2,21,"meal"],[2,28,"circle"],[1,8,"shore"]]
	for row in all if OS.get_environment("QA_HERDS")=="all" else all.slice(0,3):
		go(row[0],row[1])
		var n=h.notes(g)
		run_for(.6)
		if n.at==Vector2.INF:
			check(false,"no herd %s"%str(row))
			continue
		var dir=n.at.direction_to(h.start)
		wipe()
		n.herd=0
		for z in 36:
			var from=n.at+dir.rotated((z/3)*TAU/12.)*(21.+3.*(z%3))
			if not g.within_map(from).is_equal_approx(from) or not g.resolve(from,.4).is_equal_approx(from):continue
			stand(from)
			h.herd(g,g.flat(g.player),n)
			if n.herd==1:break
		check(n.herd==1,"herd missing %s"%str(row))
		if n.herd!=1:continue
		var herd=g.enemies.filter(func(z):return z.get_meta("den",-1)==h.HERD_DEN)
		check(herd.size()>=3,"herd of %d %s"%[herd.size(),str(row)])
		run_for(.4)
		var view=beside(n.at,5.5)
		stand(view,view.direction_to(n.at))
		g.op.threat.sounds.clear()
		await process_frame
		for i in 5:
			for z in herd:z.feel.enter[2].look=9.
			g.tick(.04)
		await shot("herd-"+row[2])
		for z in herd:z.feel.enter[2].look=0.
		stand(beside(g.flat(herd[0]),3.))
		run_for(2.4)
		check(not herd.any(func(z):return is_instance_valid(z) and z.health>0 and h.asleep(z)),"herd did not notice %s"%row[2])
	go(0,0)
	var seen={}
	for i in 24:
		wipe()
		g.expedition.horde.cooldown=0.
		g.expedition.horde.ambient(g,.1,0)
		for z in g.enemies:
			if h.asleep(z):seen[z.get_meta("habit")[0]]=true
	check(seen.size()>=3,"habits "+str(seen))

func last_run():
	go(1,13)
	var p=g.flat(g.player)+Vector2(9,6)
	g.account.fallen={"map":13,"at":[p.x,p.y],"job":4,"gun":0}
	run_for(.5)
	check(h.body!=null,"no body")
	if h.body==null:return
	var at=h.notes(g).bones
	stand(at+Vector2(2.4,1.2),Vector2(-1,-.4))
	await shot("last-run")
	var before=g.scrap
	stand(at+Vector2(.6,.4))
	run_for(.2)
	check(g.scrap>before and g.account.fallen.is_empty(),"no scrap from the last run")
	g.op.s.paid=false
	h.remember(g)
	check(g.account.fallen.map==13,"place not remembered")
	g.account.fallen={}

func one_hand():
	go(1,0)
	g.mobile=true
	g.one_hand=true
	wipe()
	stand(h.start)
	run_for(.1)
	wipe()
	for i in 5:g.spawn(1,g.flat(g.player)+Vector2(5.+i*.5,-1.+i*.7),0,true)
	for z in g.enemies:z.health=400.
	g.shot_time=0.
	var ammo=g.ammo[g.gun]
	run_for(1.)
	check(g.auto_fire and g.ammo[g.gun]<ammo and g.aim.x>.6,"does not aim and fire")
	g.mix.stock=1
	check(g.touch.pack(g),"pack not seen")
	await shot("one-hand")
	wipe()
	run_for(.2)
	check(not g.auto_fire and not g.touch.pack(g),"fires at nothing")
	g.dash_wait=0.
	g.touch.big(g)
	check(g.dash_wait>0.,"button does not dash")
	run_for(.1)
	await shot("one-hand-calm")
	var e=InputEventScreenTouch.new()
	e.index=1
	e.pressed=true
	e.position=g.get_viewport().get_visible_rect().size*Vector2(.6,.55)
	g.touch.handle(g,e)
	check(g.move_id==1 and g.aim_id<0,"stick only on one side")
	g.release_controls()
	g.pause()
	g.choice("options")
	g.choice("advanced")
	g.hud.queue_redraw()
	await shot("one-hand-setting")
	g.one_hand=false
	g.mobile=false

# What stands around the hero at the start of a map. For looking into pictures.
func around():
	go(2,8)
	var here=g.player.position
	print('AREA ',g.arena.area,' start ',h.start)
	for n in g.level.find_children('*','MeshInstance3D',true,false):
		if not n.is_visible_in_tree() or g.player.is_ancestor_of(n) or n.mesh==null:continue
		var many=0
		for v in n.mesh.get_faces():
			var p=n.global_transform*v-here
			if p.y>2.2 and p.y<9. and Vector2(p.x,p.z).length()<4.4:many+=1
		if many>8:print('NEAR ',many,' at ',n.global_position,' ',n.material_override.shader.resource_path if n.material_override is ShaderMaterial else n.material_override,' ',n.global_transform*n.get_aabb(),' ',n.get_meta_list(),' ',n.get_parent().get_script().resource_path if n.get_parent().get_script() else n.get_parent().name)
	await shot("around")

func saving():
	go(0,0)
	g.preview=false
	g.expedition_saved={}
	g.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(g.state=="pause" and not g.expedition_saved.is_empty(),"app pause")
	g.scrap+=77
	g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(g.expedition_saved.get("scrap",0)==g.scrap,"closing from the pause page")
	g.preview=true
	g.pause()

func light():
	for row in [[0,"day"],[1,"dusk"],[2,"dark"],[3,"night"]]:
		go(row[0],13)
		g.op.weather.s.merge({"kind":0,"past":0,"then":-1},true)
		run_for(.4)
		wipe()
		stand(h.start,Vector2(1,-.3))
		for i in 7:g.spawn(1+i%5,h.start+Vector2(3.+1.3*(i%4),-3.6+1.5*(i/2)),0,true)
		for i in 4:g.tick(.03)
		await shot(row[1])
		if row[0] in [0,3]:
			g.detonate(h.start+Vector2(1.4,.6),2.,1,false)
			for i in 26:g.tick(.03)
			await shot("smoke-"+row[1])
			for i in 40:g.tick(.03)
			await shot("smoke2-"+row[1])

func base():
	g.menu()
	g.account.history=[]
	for i in 7:g.account.history.append({"job":i,"time":300+i*77,"win":i==2,"extract":false,"seed":5})
	g.choice("hq")
	g.desk.open(g,"archive") if g.desk.has_method("open") else null
	await shot("base")

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.preview=true
	var only=OS.get_environment("QA_SHOTS").split(",",false)
	hours()
	for part in ["light","sleepers","habits","last_run","one_hand","saving","base","around"]:
		if (only and not part in only) or not only and part=="around":continue
		await call(part)
		print("DONE ",part," ",errors)
	done()
