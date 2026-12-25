extends SceneTree
# Every region has a bed that loads and loops, landmarks lie on their map, the
# limits hold, and volume, pause and menu are respected. No map is built here.
#   godot --headless --path game --script ../qa/soundscape.gd
const Sound=preload("res://audio.gd")
const Scape=preload("res://soundscape.gd")
const Area=preload("res://area.gd")
class Weather:
	var active=true
	var now={"splash":0.,"wind":.35}
class Op:
	var enabled=true
	var s={"map":0}
	var weather=Weather.new()
	var front=null
class Fires:
	var fires=[]
class Ground:
	func to(p):return p
class Arena:
	var night=false
	var area=Ground.new()
	var fixtures=[]
class Stage extends Node:
	var state="play"
	var mode="expedition"
	var op=Op.new()
	var arena=Arena.new()
	var fx_field=Fires.new()
	var air=null
	var enemies=[]
	var player=Vector2.ZERO
	var sound
	func flat(v):return v
var bad=[]
var g=Stage.new()
var a=Sound.new()
var s
var top=[0,0]

func _init():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	run.call_deferred()

func check(ok,text):
	if not ok:bad.append(text)

func pass_time(seconds,indoors=false):
	for i in int(seconds/.05):
		if g.state=="play":s.tick(g,.05,indoors)
		s.fetch()
		s.settle(a,g.state,.05)
		top[0]=maxi(top[0],s.voices.reduce(func(n,v):return n+int(v.out.playing),0))
		top[1]=maxi(top[1],a.beds.reduce(func(n,b):return n+int(b.playing),0))

func visit(id):
	g.op.s.map=id
	g.arena=Arena.new()
	s.enter(g)
	pass_time(.05)
	while s.asked:
		await process_frame
		s.fetch()

func heard():return a.beds.filter(func(b):return b.playing and not b.stream_paused).size()+s.players().filter(func(v):return v.playing and not v.stream_paused).size()

# Across the end and the opening by itself: both must be the same sound.
func seam(key,stream):
	var p=stream.instantiate_playback()
	p.start(0.)
	var head=p.mix_audio(1.,5000)
	var q=stream.instantiate_playback()
	q.start(stream.get_length()-.1)
	var tail=q.mix_audio(1.,4410+5000)
	var best=1e9
	for shift in range(-3,4):
		var e=0.
		var all=0.
		for i in range(900,3600,7):
			e+=(tail[4410+i+shift]-head[i]).length_squared()
			all+=head[i].length_squared()
		best=minf(best,e/maxf(all,.0001))
	check(best<.2,"%s does not go round, rest %.3f"%[key,best])
	return best

func run():
	root.add_child(g)
	g.sound=a
	g.add_child(a)
	s=a.scape
	a.set_process(false)
	s.set_process(false)
	a.score.set_process(false)
	check(Scape.LAND.size()==33 and Scape.POINTS.size()==33,"33 regions")
	# No two regions share both beds and landmarks.
	var seen={}
	for i in 33:
		var row=Scape.LAND[i]
		var mark=str(row[0],row[1])
		check(not seen.has(mark),"region %d sounds like %s"%[i,seen.get(mark)])
		seen[mark]=i
		check(Scape.CALLS.has(row[3]),"no calls %d"%i)
		var plan=load(Area.PLANS[i]).new()
		var land=plan.shapes().map(func(v):return PackedVector2Array(v.map(func(q):return Vector2(q[0],q[1]))))
		for v in Scape.POINTS[i]:
			var p=Vector2(v[1],v[2])
			var away=INF
			for poly in land:
				if Geometry2D.is_point_in_polygon(p,poly):away=0.
				else:
					for k in poly.size():away=minf(away,p.distance_to(Geometry2D.get_closest_point_to_segment(p,poly[k],poly[(k+1)%poly.size()])))
			check(away<Scape.KIND[v[0]][0]*.5,"%s of region %d lies %.0f m off the land"%[v[0],i,away])
	for set_id in Scape.CALLS:
		for list in Scape.CALLS[set_id]:
			for k in list:check(k in Scape.FILES or a.samples.has(k),"no call "+k)
	# Each place in turn.
	var used={}
	var worst=0.
	for i in 33:
		await visit(i)
		for night in [false,true]:
			g.arena.night=night
			g.player=Vector2(900,900)
			pass_time(5.)
			var bed=a.beds[0]
			check(bed.playing and bed.stream==s.streams["bed_"+Scape.LAND[i][0]] and bed.stream.loop and bed.volume_db>Scape.LEVEL-1.5,"bed of %d"%i)
			check(a.beds[1].playing==(Scape.LAND[i][2 if night else 1]!=""),"second bed of %d"%i)
		g.arena.night=false
		for v in Scape.POINTS[i]:
			g.player=Vector2(v[1]+1.,v[2])
			pass_time(3.5)
			check(s.voices.any(func(o):return o.kind==v[0] and o.out.playing and o.out.volume_db>-45.),"%s silent in %d: %s"%[v[0],i,s.voices.map(func(o):return o.kind)])
			used[v[0]]=true
	check(top[0]==3 and top[1]<=3,"limits %s"%[top])
	for k in Scape.KIND:check(used.has(k) or k in Scape.FIXTURE.values(),"nobody hears "+k)
	for k in s.streams:
		check(s.streams[k]!=null,"missing "+k)
		if s.streams[k] and not k.begins_with("far_"):worst=maxf(worst,seam(k,s.streams[k]))
	check(s.streams.size()==DirAccess.get_files_at("res://soundscape").size()/2,"files %d"%s.streams.size())
	# A call comes now and then, and none in a fight.
	await visit(0)
	g.player=Vector2(900,900)
	var calls=0
	for i in 1200:
		var was=s.said.duplicate()
		s.tick(g,.05,false)
		calls+=int(was!=s.said)
		s.call.stop()
	check(calls in [2,3,4],"%d calls a minute"%calls)
	a.mood=1.
	s.clock=0.
	var last=s.said.duplicate()
	s.tick(g,.05,false)
	check(s.said==last,"a call in a fight")
	# A fight steps back, a roof too, half the volume bar reaches it.
	pass_time(4.)
	var bus=AudioServer.get_bus_index("Scape")
	var loud=AudioServer.get_bus_volume_db(bus)
	check(absf(loud+Scape.FIGHT)<.6,"fight %.1f"%loud)
	a.mood=0.
	pass_time(6.)
	check(AudioServer.get_bus_volume_db(bus)>-.5,"after the fight")
	var open=a.beds[0].volume_db
	pass_time(2.,true)
	check(a.beds[0].volume_db<open-5.,"roof")
	check(AudioServer.get_bus_send(bus)==&"World","bus")
	a.levels(50,100)
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("World"))<-9.,"volume")
	a.levels(100,100)
	# Pause keeps the place, the menu ends it, the switch silences it.
	check(heard()>0,"nothing heard")
	var at=a.beds[0].get_playback_position()
	g.state="pause"
	pass_time(.4)
	check(heard()==0 and AudioServer.get_bus_volume_db(bus)<=-79.,"pause")
	g.state="play"
	pass_time(1.5)
	check(heard()>0 and AudioServer.get_bus_volume_db(bus)>-.5 and absf(a.beds[0].get_playback_position()-at)<2.,"after the pause")
	g.state="menu"
	pass_time(1.)
	check(heard()==0 and not a.beds.any(func(b):return b.playing),"menu")
	s.enter(g)
	pass_time(2.)
	check(heard()==0,"new menu backdrop")
	g.state="play"
	pass_time(3.)
	a.settings(false,false)
	pass_time(1.)
	check(heard()==0,"effects off")
	a.settings(true,false)
	pass_time(3.)
	check(heard()>0,"effects on")
	print("note most at once: %d landmarks, %d beds, %d calls a minute, worst join %.3f"%[top[0],top[1],calls,worst])
	g.queue_free()
	await process_frame
	await process_frame
	print("PASS []" if not bad else "FAIL %s"%[bad])
	quit(bad.size())
