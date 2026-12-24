extends "persistence.gd"
# Attacks that need more than one blow: slow shots, beam, grab, thrown wrecks,
# chains, the Behemoth's way in, the jammed relay, and what starts a phase.
# With a window it also saves a strip of every new attack.
#   QA_LOOK=1 only pictures, QA_KINDS=fan,beam picks some
const STEP=1./30.
var m
var alpha
var home
var Mark=preload("res://telegraph.gd")

func wipe():
	for z in g.enemies.duplicate():
		if z.has_meta("alpha_state"):alpha.cleanup(z)
		z.queue_free()
	g.enemies=[]
	g.current_boss=null
	for a in g.op.threat.pending:a[5].queue_free()
	g.op.threat.pending=[]
	for p in g.pools:
		p[2].queue_free()
		p[3].queue_free()
	g.pools=[]
	g.fx_field.fires=[]
	g.incidents=[]
	alpha.shared=0.
	m.clear(g)
	g.player.health=1000.
	g.hurt=0.
	g.armor=0
	g.dash_time=0.
	g.walking=Vector2.ZERO

func boss(id,p,phase=0):
	g.op.threat.boss(g,p,id)
	var z=g.current_boss
	z.vitality=20000.
	z.health=z.vitality*[1.,.58,.23][phase]
	var a=z.get_meta("alpha_state")
	a.phase=phase
	a.organs=[2500.,2500.]
	z.set_meta("ability",0.)
	var d=g.flat(g.player)-p
	z.rotation.y=atan2(d.x,d.y)
	return z

# Force one attack through the real scheduler.
func cast(z,move):
	var a=z.get_meta("alpha_state")
	a.rest=0.
	a.queue=[move]
	z.set_meta("ability",0.)
	alpha.shared=0.
	g.op.s.boss_adds=4
	alpha.tick(g,z,.01)
	return a

func step(dt=STEP):
	g.op.threat.tick(g,dt)

func until(z,limit=400):
	var a=z.get_meta("alpha_state")
	var n=0
	while a.cast and n<limit:
		step()
		n+=1
	return n*STEP

func content():
	var M=m
	for id in 36:
		var two=alpha.DECK[id].slice(0,3)
		var three=M.rage(id,two)
		var fresh=three.filter(func(x):return x not in two)
		check(fresh.size()==2 and three[0]==fresh[0],"phase three of %d"%id)
		for x in fresh:check(x in M.KINDS or M.CHAINS.has(x),"unknown move "+x)
	for f in alpha.FINAL:check(f[2].any(func(x):return x not in f[1] and x in M.KINDS),"final phase three")
	check(M.rage(43,["a","b","c"]).size()==5,"new Alphas fall back")
	for x in M.KINDS:check(M.TIME.has(x),"time "+x)

func phases():
	for row in [[0,"organ"],[1,"armor"],[16,"kin"],[24,"time"],[18,"feast"]]:
		wipe()
		var z=boss(row[0],home+Vector2(-4,0))
		var a=z.get_meta("alpha_state")
		alpha.shared=99.
		step()
		check(a.phase==0,"early phase "+row[1])
		match row[1]:
			"organ":a.organs[0]=0.
			"armor":z.shield=0.
			"kin":
				for i in 3:
					check(g.op.threat.spawn(g,home+Vector2(5,3),0,false,0,-1,"boss"),"escort")
					g.damage(g.enemies.back(),9999,Vector2.UP)
			"time":a.age=56.
			"feast":a.meals=1
		alpha.shared=99.
		step()
		check(a.phase==1 and a.why!="","phase by "+row[1]+" %d"%a.phase)
		# Health alone still works, and a phase never goes back.
		z.health=z.vitality*.2
		alpha.shared=99.
		step()
		check(a.phase==2,"phase by health")

func shots():
	wipe()
	g.player.position=g.surface(home)
	var z=boss(9,home+Vector2(-6,0),2)
	var a=cast(z,"fan")
	check(a.cast=="fan" and z.marker.shape==Mark.FAN,"fan mark")
	until(z)
	check(m.salvos.size()==1 and g.player.health==1000. and a.rest>0.,"shots leave the mouth")
	var s=m.salvos[0]
	step(.3)
	var before=m.ball(s,s.rays[2])
	check(before.distance_to(home)<6. and before.distance_to(home)>2.,"shot place")
	# Bullets and blasts clear them. The rest flies on.
	var from=home+Vector2(0,.01)
	m.shot(g,from,from.direction_to(before),20.)
	check(not s.rays[2][3] and s.rays[1][3],"shot down")
	m.blast(g,m.ball(s,s.rays[1]),.5)
	check(not s.rays[1][3],"blown away")
	for i in 60:step()
	check(m.salvos.is_empty() and g.player.health==1000.,"a hole in the fan is safe")
	a=cast(z,"fan")
	until(z)
	for i in 60:step()
	check(g.player.health<1000.,"fan harmless")
	# A roll passes through.
	g.player.health=1000.
	g.hurt=0.
	cast(z,"volley")
	until(z)
	for i in 80:
		g.dash_time=.1
		step()
	check(g.player.health==1000.,"roll through shots")
	g.dash_time=0.
	# In the air when saved.
	cast(z,"volley")
	until(z)
	step(.2)
	var kept=[m.salvos[0].ran,m.salvos[0].rays.duplicate(true)]
	await disk()
	link()
	check(m.salvos.size()==1 and absf(m.salvos[0].ran-kept[0])<.001 and m.salvos[0].rays.size()==kept[1].size(),"shots after a save %s %s"%[kept,m.salvos.map(func(s):return s.ran)])
	step()
	check(is_instance_valid(m.salvos[0].mark) and is_instance_valid(m.salvos[0].nodes[0]),"shots drawn after a save")
	z=g.current_boss
	g.damage(z,9999999,Vector2.UP,true)
	check(m.salvos.is_empty(),"shots outlive the Alpha")

func beam():
	wipe()
	g.player.position=g.surface(home)
	var z=boss(13,home+Vector2(-4.5,0),2)
	var a=cast(z,"beam")
	check(a.cast=="beam" and z.marker.shape==Mark.SWEEP,"beam mark")
	var warned=0.
	while a.get("act",0.)<=0.:
		step()
		warned+=STEP
	check(warned>1.3,"beam warning %.2f"%warned)
	check(g.player.health==1000.,"beam before its time")
	var t=until(z)
	check(g.player.health<1000. and t>1.8 and t<2.6,"beam %.2f s"%t)
	check(a.rest>1.,"beam recovery")
	# Behind something solid.
	g.player.health=1000.
	g.hurt=0.
	var wall=[home+Vector2(-1.6,0),0.,Vector2(.3,1.6)]
	g.arena.walls.append(wall)
	a.queue=[]
	a.cast=""
	a=cast(z,"beam")
	until(z)
	check(g.player.health==1000.,"beam through cover")
	g.arena.walls.erase(wall)
	# A lost organ cuts it short.
	a=cast(z,"beam")
	while a.get("act",0.)<=0.:step()
	g.damage(z,6000,Vector2.LEFT,true)
	check(a.cast=="" and a.rest>0. and not z.has_meta("fx_ray"),"beam not broken")

func struggle(input):
	wipe()
	g.player.position=g.surface(home)
	var z=boss(24,home+Vector2(-4,0),2)
	var a=cast(z,"grab")
	check(a.cast=="grab" and z.marker.shape==Mark.LANE,"grab mark")
	while a.cast and a.get("act",0.)<=0.:step()
	check(a.get("caught",false),"not caught")
	var t=0.
	while a.cast and t<5.:
		if input:g.walking=Vector2.RIGHT.rotated(PI*.7*(int(t*6.)%2))
		step()
		t+=STEP
		if a.cast:check(g.flat(g.player).distance_to(g.flat(z))<4.5,"slipped out")
	var at=g.flat(g.player)
	for i in 30:step()
	check(m.fling.is_empty() and g.flat(g.player)!=at,"no throw")
	check(a.cast=="","held forever")
	return [t,1000.-g.player.health,a.rest]

func grabs():
	var idle=struggle(false)
	var fight=struggle(true)
	print("Grab: idle %.2f s %d HP, struggling %.2f s %d HP"%[idle[0],idle[1],fight[0],fight[1]])
	check(idle[0]<2.8 and idle[1]<45.,"long grab")
	check(fight[0]<1.5 and fight[1]<idle[1]*.7,"struggle does nothing")
	wipe()
	g.player.position=g.surface(home)
	var z=boss(2,home+Vector2(-4,0),2)
	var a=cast(z,"grab")
	while a.cast and a.get("act",0.)<=0.:step()
	step(.2)
	await disk()
	link()
	z=g.current_boss
	a=z.get_meta("alpha_state")
	check(a.cast=="grab" and a.act>0.,"grab after a save")
	step()
	check(is_instance_valid(z.get_meta("fx_claw")),"claw after a save")
	g.damage(z,9999999,Vector2.UP,true)
	var p=g.flat(g.player)
	step()
	check(g.flat(g.player)==p,"held by the dead")

func thrown():
	wipe()
	g.player.position=g.surface(home+Vector2(0,3))
	var z=boss(32,home+Vector2(-5,3),2)
	var a=cast(z,"hurl")
	check(a.cast=="hurl" and is_instance_valid(z.marker),"hurl mark")
	var to=a.to
	until(z)
	check(g.player.health<1000. and m.wrecks.size()==1,"wreck lands")
	var w=m.wrecks[0]
	check(w.p==to,"wreck place")
	print("wreck ",w.style," solid ",w.solid)
	check(w.solid and w.wall in g.arena.walls,"open road takes an obstacle")
	check(g.shot_limit(to+Vector2(-4,0),Vector2.RIGHT,8.)<4.,"no cover")
	g.player.position=g.surface(home+Vector2(5,-2))
	g.arena.wreckage.update(g,.01)
	g.refresh_flow(g.flat(g.player))
	check(not g.flow.has(g.nav_cell(to)),"path through a wreck")
	for spot in g.story.spots:check(g.flow.has(g.nav_cell(spot.pos)) or g.nav_point(g.nav_cell(spot.pos)).distance_to(spot.pos)>0.,"loot closed")
	await disk()
	link()
	check(m.wrecks.size()==1 and m.wrecks[0].solid and m.wrecks[0].p.distance_to(to)<.01,"wreck after a save")
	w=m.wrecks[0]
	var landed=g.arena.wreckage.landed.size()+g.arena.wreckage.flying.size()
	for i in 20:
		if not w in m.wrecks:break
		var side=(Vector2.LEFT).rotated(-w.yaw)
		var hit=w.p+side*w.wall[2].x
		check(g.arena.wreckage.shot(g,hit,-side,20.)!="stone" or not w in m.wrecks,"shot ignores the wreck")
	check(not w in m.wrecks and not w.wall in g.arena.walls,"wreck cannot be broken")
	check(g.arena.wreckage.landed.size()+g.arena.wreckage.flying.size()>landed,"no pieces left")
	# Never solid beside loot or the relay.
	for spot in g.story.spots:
		m.place(g,spot.pos,0.,"slab","6a6066")
		check(not m.wrecks.back().solid,"loot blocked")
	m.clear(g)
	for i in 9:m.place(g,home+Vector2(3.*(i%3)-3.,0),0.,"bone","d7be91")
	check(m.wrecks.filter(func(v):return v.solid).size()<=5,"too many obstacles")
	for i in 600:m.tick(g,.05)
	check(m.wrecks.all(func(v):return not v.solid) or m.wrecks.is_empty(),"spikes stay forever")

func way_in():
	wipe()
	var house=g.arena.wreckage.targets.filter(func(t):return t.kind=="house")[0]
	var wall=house.bounds[0]
	var out=house.pos.direction_to(wall[0])
	g.player.position=g.surface(g.resolve(wall[0]+out*7.,.4))
	var p=g.resolve(wall[0]+out*4.,.6)
	var z=boss(0,p,1)
	var a=cast(z,"breach")
	check(a.cast=="breach","breach %s"%a.cast)
	until(z)
	check(m.routes.size()==1,"no way in")
	if m.routes.is_empty():return
	var r=m.routes[0]
	var spots=[]
	var many=g.enemies.size()
	for i in 260:
		a.rest=1.
		var had=g.enemies.size()
		step()
		if g.enemies.size()>had:spots.append(g.flat(g.enemies.back()))
	print("Way in: ",spots.size()," infected near ",r.p.snapped(Vector2.ONE*.1))
	check(spots.size()>=4 and spots.size()<=7 and m.routes.is_empty(),"way in sent %d"%spots.size())
	check(spots.all(func(q):return q.distance_to(r.p)<3.4),"not through the wall")
	await snap("route")

func relay():
	wipe()
	g.player.position=g.surface(home)
	var z=boss(35,home+Vector2(-5,0),0)
	var a=cast(z,"silence")
	check(a.cast=="silence","silence")
	g.damage(z,z.vitality*.08,Vector2.UP)
	check(a.cast=="" and a.rest>1. and m.jam==0.,"cannot be interrupted")
	z.health=z.vitality
	a=cast(z,"silence")
	until(z)
	check(m.jam>9.,"relay not jammed")
	var ex=g.expedition
	ex.phase=ex.Phase.EXTRACTION_READY
	g.player.position=g.surface(ex.evac.destination(g))
	g.op.s.stage=""
	ex.interact(g)
	check(g.state=="play","extracted through the jam")
	g.op.s.evac_in=8.
	g.op.s.endless=true
	g.op.endless(g,.5)
	check(g.op.s.evac_in==8.,"helicopter came through the jam")
	g.op.s.endless=false
	g.op.s.evac_in=-1.
	var t=0.
	while m.jam>0. and t<30.:
		a.rest=1.
		step()
		t+=STEP
	check(t<=10.1,"jam %.1f"%t)
	var count=0
	for i in 6:
		z.health=z.vitality
		a=cast(z,"silence")
		until(z)
		count+=int(m.jam>0.)
		if m.jam>0. and i<2:m.jam=0.
	check(a.mutes<=3,"jams without end")
	m.jam=9.
	g.damage(z,9999999,Vector2.UP,true)
	check(m.jam<=4.,"jam after death")
	m.jam=0.

func link():
	alpha=g.op.threat.alpha
	m=alpha.moves
	g.op.director.withdraw(g)

# ---- Pictures --------------------------------------------------------------
func quiet():
	g.hud_arrival=0.
	g.story.radio_time=0.
	g.message_time=0.
	g.banner=0.
	g.toast=0.
	g.numbers.clear()

func frame():
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

# Four moments: early warning, late warning, the blow, what stays.
func strip(id,move,label,at,arc=0.):
	wipe()
	g.player.position=g.surface(at)
	var z=boss(id,at+Vector2(-4.6,-.9).rotated(arc),2)
	g.track(0.)
	g.camera.size=12.
	g.enemies.map(func(e):e.visible=true)
	var a=cast(z,move)
	if a.cast!=move:print("  strip ",label," became ",a.cast)
	var total=a.duration
	var out=Image.create(1280,720,false,Image.FORMAT_RGB8)
	var stops=[.25,.72,1.04,1.45] if move not in ["beam","grab"] else [.5,1.22,1.7,2.0]
	if move in ["fan","volley","rain","spikes"]:stops[3]=1.75
	if move=="hurl":stops=[.3,.8,1.02,1.5]
	var now=0.
	for k in 4:
		while now<stops[k]*total:
			step()
			g.update_enemies(STEP)
			g.fx_field.track(g,STEP)
			g.update_effects(STEP)
			g.hurt=0.
			now+=STEP
		quiet()
		g.hud.queue_redraw()
		var img=await frame()
		img.convert(Image.FORMAT_RGB8)
		img.resize(640,360,Image.INTERPOLATE_LANCZOS)
		out.blit_rect(img,Rect2i(0,0,640,360),Vector2i(640*(k%2),360*(k/2)))
	out.save_png(ProjectSettings.globalize_path("res://../qa/boss-"+label+".png"))

const SHOW=[[24,"grab"],[2,"grab"],[32,"hurl"],[8,"drum"],[9,"fan"],[16,"volley"],[13,"beam"],[9,"beam"],[11,"beam"],[3,"quake"],[4,"spikes"],[11,"spikes"],[13,"trail"],[15,"rain"],[19,"regrow"],[35,"silence"]]
func look():
	if DisplayServer.get_name()=="headless":return
	var pick=OS.get_environment("QA_KINDS").split(",",false)
	for time in ["day","night"]:
		if time=="night":
			wipe()
			g.op.s.route=[19]
			g.op.leave(g)
			g.bag.s.merge({"due":0,"tray":[]},true)
			g.choice("travel_0")
			g.choice("skip")
			await process_frame
			g.tick(.02)
			link()
			home=preload("res://district.gd").street(26.,-1.)
		for row in SHOW:
			if pick and row[1] not in pick:continue
			await strip(row[0],row[1],"%s%d-%s"%[row[1],row[0],time],home)

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.blood=0
	g.chosen_seed=5247
	g.job=0
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	link()
	home=preload("res://district.gd").street(8.,0.)
	if OS.get_environment("QA_LOOK")!="1":
		content()
		phases()
		await shots()
		beam()
		await grabs()
		await thrown()
		await way_in()
		relay()
		g.expedition.phase=0
	if OS.get_environment("QA_LOOK")!="0":
		wipe()
		g.menu()
		g.expedition_saved={}
		g.choice("hq")
		g.choice("deploy")
		g.choice("skip")
		g.tick(.02)
		link()
		await look()
	await done()
