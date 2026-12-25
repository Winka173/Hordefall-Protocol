extends "landmarks.gd"
# Every big moment, set off by shooting its worn part: it can be seen and hit
# from where one can walk, hurts infected and player, leaves every goal within
# reach, and lies the same after loading.
# QA_ONLY=ids. With a window: QA_OUT=dir writes one film sheet per region
# (before, warning, the run, after). QA_NIGHT=1 for the dark, QA_LOW=1 low graphics and no blood.
const Frame=preload("res://setpiece.gd")
const STEP=1./60.
var film=false
var shots=[]

func option(key,fallback):return OS.get_environment(key) if OS.has_environment(key) else fallback

func picture(at,label):
	if not film:return
	g.player.position=g.surface(at)
	g.track(0.)
	g.camera.size=g.framing()+g.arena.setpiece.play.WIDE
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.resize(800,450,Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGB8)
	shots.append([label,img])

func sheet(id):
	if shots.is_empty():return
	var pic=Image.create(1600,450*ceili(shots.size()/2.),false,Image.FORMAT_RGB8)
	for i in shots.size():pic.blit_rect(shots[i][1],Rect2i(0,0,800,450),Vector2i(i%2*800,i/2*450))
	pic.save_jpg("%s/piece%d.jpg"%[option("QA_OUT","user://"),id],.88)
	shots=[]

# Somewhere one can stand and hit the worn part with a straight shot.
func stance(s):
	for far in [4.5,6.,3.,8.]:
		for i in 16:
			var dir=Vector2.from_angle(PI*.5-s.yaw+(i+1)/2*(1 if i%2 else -1)*TAU/16.)
			var q=s.part[0]+dir*far
			if g.resolve(q,.4).distance_to(q)>.02 or not g.walkable.has(g.nav_cell(q)):continue
			var to=q.direction_to(s.part[0])
			var reach=g.shot_limit(q,to,20.)
			if s.arena.wreckage.distance_to_wall(q+to*(reach+.004),s.part)<.03:return q
	return null

# What the piece itself costs to draw, shadows not counted.
func sheets(s):
	var sum=0
	for n in s.root.find_children("*","MeshInstance3D",true,false):
		if n.is_visible_in_tree() and n.mesh and n.layers:sum+=n.mesh.get_surface_count()
	return sum+s.root.find_children("*","MultiMeshInstance3D",true,false).size()

func pose(s):
	# Where everything lies, to compare after loading.
	var out=[]
	for n in s.root.find_children("*","Node3D",true,false):
		if n.is_visible_in_tree() and not n in s.sheets:out.append([n.global_position.snapped(Vector3.ONE*.05),n.global_basis.get_euler().snapped(Vector3.ONE*.05)])
	return out

func still():
	for z in g.enemies:
		z.stagger=9.
		# They stand there until it reaches them.
		if z.has_meta("spot") and (g.arena.setpiece.phase<Frame.RUN or z.health>=z.get_meta("whole",INF)):z.position=g.surface(z.get_meta("spot"))

func one(id,extra):
	visit(id)
	clear()
	var s=g.arena.setpiece
	if not s.play:
		check(false,"%d has no place: %s"%[id,g.arena.area.missed])
		return
	g.setting_fx=true
	if film:
		g.arena.night=OS.has_environment("QA_NIGHT")
		g.arena.lighting()
		g.hud.visible=false
	g.rebuild_navigation()
	reach(id,"before")
	var from=stance(s)
	check(from!=null,"%d worn part cannot be hit"%id)
	if from==null:return
	var mid=Vector2.ZERO
	for v in s.play.HARM:mid+=s.p(v[0],v[1])/s.play.HARM.size()
	var eye=g.resolve(mid+Vector2(0,5.5),.4)
	g.player.position=g.surface(from)
	for i in 40:g.tick(STEP)
	var drawn=[sheets(s),0,0]
	clear()
	var foes=[]
	for v in s.play.HARM:
		for k in 4 if film else 1:
			g.spawn(1+k%3,g.resolve(s.p(v[0],v[1])+Vector2.from_angle(k*2.4)*(.9*k),.4),0,true)
			g.enemies.back().set_meta("spot",g.flat(g.enemies.back()))
			g.enemies.back().set_meta("whole",g.enemies.back().health)
			foes.append([g.enemies.back(),g.enemies.back().health])
	still()
	await picture(eye,"before")
	g.player.position=g.surface(from)
	g.gun=1
	g.aim=from.direction_to(s.part[0])
	if extra:
		# It holds as long as a middle part goes on beside it.
		var beat=g.expedition.beat.s
		g.expedition.beat.s={"kind":"masts","done":false,"spots":[s.at],"work":[0.]}
		for i in 12:
			g.ammo[1]=30
			g.shoot()
		check(s.phase==Frame.IDLE and s.hp<=1.,"%d does not hold beside a middle part"%id)
		g.expedition.beat.s=beat
	var n=0
	while s.phase==Frame.IDLE and n<60:
		g.ammo[1]=30
		g.shoot()
		n+=1
	check(s.phase==Frame.WARN,"%d not set off by %d shots, hp %d, crowded %s"%[id,n,s.hp,s.crowded(g)])
	if s.phase!=Frame.WARN:return
	if extra:
		var kept=g.expedition_saved
		resume()
		s=g.arena.setpiece
		check(s.play!=null and s.phase==Frame.WARN,"%d warning not kept"%id)
		clear()
		foes.clear()
		for v in s.play.HARM:
			g.spawn(1,s.p(v[0],v[1]),0,true)
			g.enemies.back().set_meta("spot",g.flat(g.enemies.back()))
			g.enemies.back().set_meta("whole",g.enemies.back().health)
			foes.append([g.enemies.back(),g.enemies.back().health])
		g.setting_fx=true
	var spot=g.resolve(s.p(s.play.HARM[0][0],s.play.HARM[0][1]),.34)
	var lost=0.
	var length=0.
	var pictures=[[s.play.WARN*.85,Frame.WARN]]+s.play.FILM.map(func(v):return [v,Frame.RUN])
	var worst=0
	var when=""
	var sum=0
	var steps=0
	while s.phase!=Frame.DONE and length<25.:
		g.player.position=g.surface(eye if film else spot)
		g.player.health=120.
		g.hurt=0.
		g.death_reason=""
		still()
		var a=Time.get_ticks_usec()
		g.tick(STEP)
		a=Time.get_ticks_usec()-a
		if a>worst:
			worst=a
			when="%d %.2f"%[s.phase,s.t]
		sum+=a
		if steps%6==0:drawn[1]=maxi(drawn[1],sheets(s))
		steps+=1
		length+=STEP
		# The bites of those who stand around are not its doing.
		if g.death_reason!="INFECTED":lost+=120.-g.player.health
		if g.state!="play":
			check(false,"%d state %s"%[id,g.state])
			break
		if pictures and (s.phase==pictures[0][1] and s.t>=pictures[0][0] or s.phase>pictures[0][1]):
			await picture(eye,str(pictures.pop_front()[0]))
		if film and int(length*60.)%3==0:await process_frame
	var hit=foes.filter(func(f):return not is_instance_valid(f[0]) or f[0].health<f[1]).size()
	for f in foes:
		if is_instance_valid(f[0]) and f[0].health>=f[1]:print("missed ",id," stood ",f[0].get_meta("spot")," now ",g.flat(f[0])," piece ",s.at," kind ",f[0].kind)
	check(s.phase==Frame.DONE,"%d does not end"%id)
	check(hit>=foes.size()*.7,"%d hurt only %d of %d"%[id,hit,foes.size()])
	print("piece %d dealt %d of the %d the player lost"%[id,s.took,lost])
	if not film:check(s.took>5. and lost<90.,"%d player lost %d"%[id,lost])
	check(not s.left.is_empty() or id in [1,2,4,5,6,23,27],"%d leaves nothing in the way"%id)
	for i in 150:
		g.player.health=120.
		g.player.position=g.surface(eye if film else from)
		g.tick(STEP)
		if film and i%3==0:await process_frame
	drawn[2]=sheets(s)
	await picture(eye,"after")
	sheet(id)
	clear()
	reach(id,"after")
	print("piece %d at %s: %d shots, %.1f s, hero -%d, foes %d/%d, stays %d, step %.1f ms, slowest %.1f at %s, draws %d idle %d run %d after"%([id,s.at.round(),n,length,lost,hit,foes.size(),s.left.size(),sum*.001/maxi(steps,1),worst*.001,when]+drawn))
	g.setting_fx=false
	var was=pose(s)
	var walls=s.left.size()
	g.player.position=g.surface(from)
	resume()
	s=g.arena.setpiece
	check(s.play!=null and s.phase==Frame.DONE and s.left.size()==walls,"%d not kept"%id)
	var now=pose(s)
	check(now==was,"%d lies differently after loading (%d, %d)"%[id,was.size(),now.size()])
	if now!=was and OS.has_environment("QA_TALK"):
		for i in mini(now.size(),was.size()):
			if now[i]!=was[i]:print(id," ",i," ",was[i]," ",now[i])
	if not extra:return
	# A save from before there were moments.
	g.checkpoint()
	g.expedition_saved.erase("piece")
	g.menu()
	g.choice("hq")
	check(g.state=="play" and g.arena.setpiece.play==null,"%d old save"%id)

func clear():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.player.health=120.

func run():
	film=DisplayServer.get_name()!="headless"
	g.set_process(false)
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.mouse_mode=false
	g.reduced=OS.has_environment("QA_LOW")
	if g.reduced:g.blood=0
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var ids=Array(option("QA_ONLY",",".join(range(33).map(func(v):return str(v)))).split(",")).map(func(v):return int(v))
	for id in ids:
		await one(id,id==ids[0] and not film)
		await process_frame
	await done()

# The far look of the walk test makes every new way as long as the map.
func reach(id,when):
	var near=g.nav_reach
	var out=super.reach(id,when)
	g.nav_reach=near
	g.reroute()
	return out

# QA_FRAME=4 builds the plans that a run begun later would get (area.gd, GROWN).
func visit(id):
	if OS.has_environment("QA_FRAME"):g.op.s.frame=int(OS.get_environment("QA_FRAME"))
	super.visit(id)
	# The part holds while an event runs beside it. None begins during the test.
	g.op.s.next_event=1e6
	g.op.s.next_alpha=1e6
