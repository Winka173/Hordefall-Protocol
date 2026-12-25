extends "operation.gd"
# The far prize of a region (prizes.gd): far, on foot in reach, one or two, worth
# what the region gave before, guarded, saved with the run, paid plainly to
# whoever stays away. QA_ONLY=ids, QA_SEEDS. With QA_OUT=folder and a window it
# draws the places by day and night instead: QA_LIGHT=day|night|both.
const Prizes=preload("res://prizes.gd")
var spent=[]

func option(key,other):return OS.get_environment(key) if OS.has_environment(key) else other

func visit(id,room,run):
	g.run_seed=run
	g.op.s.erase("prize")
	g.op.s.map=id
	g.story.zone=g.op.FORMS[id]
	g.room=room
	g.op.s.version=preload("res://region.gd").VERSION
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	# The runs before this one left clothes and a bag behind.
	g.bag.s.merge({"pack":0 if room==0 else 1,"found":[],"tray":[]},true)
	for i in 3:g.op.build.s.gear[i]=1
	g.begin(120)
	if g.state=="flight":g.choice("skip")

func empty():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func steps(n,keep=false):
	for i in n:
		g.player.health=g.max_health()
		if not keep:empty()
		g.tick(1./30.)

func stand(p):
	g.player.position=g.surface(g.resolve(p,.45))
	g.camera.position=g.world(g.flat(g.player))+Vector3(0,23,27)
	g.origin=Vector2i(99999,0)
	g.refresh_flow(g.flat(g.player))

func book():return g.op.s.prize.list

# What the region still owes, in scrap.
func owed():
	var b=g.bag
	var sum=0
	for r in b.s.plan:sum+=b.worth({"kind":"item","id":r[2],"rank":1})
	for r in b.s.house:
		if r[0]=="gear":sum+=b.worth({"kind":"gear","id":r[1],"rank":r[2]})
		elif r[0]=="item":sum+=b.worth({"kind":"item","id":r[1],"rank":1})
	for v in g.story.spots:if v.kind=="salvage" and not v.done:sum+=12
	return sum

func held():
	var sum=0
	for r in book():
		if r.pick:
			var worths=r.pick.map(func(v):return g.bag.worth({"kind":v[0],"id":v[1],"rank":v[2]}))
			check(worths.min()==worths.max(),"choice of unlike worth %s"%[r.pick])
			sum+=worths[0]
		sum+=r.scrap
	return sum

func whole_way(from):
	var keep=[g.flow,g.origin,g.centre,g.nav_reach]
	g.nav_reach=9999
	g.origin=Vector2i(99999,0)
	if g.stale or g.mending:g.patch_navigation()
	g.refresh_flow(from)
	var all=g.flow
	g.flow=keep[0]
	g.origin=keep[1]
	g.centre=keep[2]
	g.nav_reach=keep[3]
	return all

func region(id,room,run):
	visit(id,room,run)
	var area=g.arena.area
	var from=area.start_point()
	stand(from)
	var before=owed()
	var guns=g.bag.s.ground.size()
	var t=Time.get_ticks_msec()
	g.feel.haunt.prizes.look(g)
	t=Time.get_ticks_msec()-t
	spent.append(t)
	var list=book()
	var say="map %d seed %d"%[id,run]
	check(list.size() in [1,2],say+" prizes %d"%list.size())
	if list.is_empty():print(say," why: ",why())
	check(owed()+held()==before,say+" worth %d was %d"%[owed()+held(),before])
	check(g.bag.s.ground.size()==guns,say+" goods lie there at once")
	var way=whole_way(from)
	for r in list:
		check(r.p.distance_to(from)>=70.,say+" near")
		check(not is_same(area.district(r.p),area.district(from)),say+" home district")
		check(area.road_gap(r.p)>2.,say+" on the road")
		var q=g.nav_cell(g.resolve(Prizes.at(r,0.,1.5),.5))
		check(way.has(q),say+" cut off %s"%r.p)
		for v in g.expedition.evac.sites+area.posts:check(v.distance_to(r.p)>10.5,say+" at an exit")
	var steps_=0
	if list and way.has(g.nav_cell(list[0].p+Vector2(0,3.))):
		var c=g.nav_cell(list[0].p+Vector2(0,3.))
		while way[c]!=c:
			c=way[c]
			steps_+=1
	print(say," room ",room," ",list.map(func(r):return [r.sign,r.guard,area.district(r.p).get("name","?"),r.p.round(),roundi(r.p.distance_to(from)),r.pick,r.scrap])," walk ",roundi(steps_*.8)," m, ",t," ms")
	return list

# Where the ground was lost, for a map without a prize.
func why():
	var area=g.arena.area
	var p_=g.feel.haunt.prizes
	var busy=p_.keep_off(g)
	var from=area.start_point()
	var out={"quarters":area.quarters.size(),"salvage":p_.salvage(g),"tried":0,"road":0,"edge":0,"busy":0,"low":0,"steep":0,"walls":0,"fine":0}
	for q in area.quarters:
		if is_same(q[0],area.district(from)):continue
		for k in 60:
			var p=q[2].position+Vector2(g.feel.haunt.rng.randf(),g.feel.haunt.rng.randf())*q[2].size
			if p.distance_to(from)<70. or not Geometry2D.is_point_in_polygon(p,q[1]):continue
			out.tried+=1
			var h=g.arena.terrain.height(p)
			var ring=range(10).map(func(i):return p+Vector2.from_angle(i*TAU/10.)*3.)
			if area.road_gap(p)<3.8 or area.road_gap(p)>26.:out.road+=1
			elif not area.inside(p) or area.room(p)<4.8:out.edge+=1
			elif busy.any(func(v):return v[0].distance_to(p)<v[1]):out.busy+=1
			elif h<-.4:out.low+=1
			elif ring.any(func(v):return absf(g.arena.terrain.height(v)-h)>.32):out.steep+=1
			elif not p_.clear(g,p,3.4):out.walls+=1
			else:out.fine+=1
	return out

func live(id,room,run):
	region(id,room,run)
	var r=book()[0]
	var say="map %d"%id
	resume()
	await process_frame
	check(g.state=="play" and g.op.s.has("prize") and book().size()>0 and book()[0].p.is_equal_approx(r.p),say+" lost in the checkpoint")
	steps(12)
	r=book()[0]
	check(g.feel.haunt.prizes.looks.size()==book().size(),say+" not built after loading")
	check(not g.resolve(Prizes.at(r,.6,-.5),.3).is_equal_approx(Prizes.at(r,.6,-.5)) or r.sign=="heli",say+" no body")
	# Towards it: goods and guards are there before one sees them.
	var way=r.p.direction_to(g.arena.area.start_point())
	stand(r.p+way*27.)
	steps(12,true)
	var pack=g.enemies.filter(func(z):return z.has_meta("den") and z.get_meta("den")==Prizes.DEN)
	check(r.pick.is_empty() or g.bag.s.ground.filter(func(v):return v.get("set",0)==r.group).size()==2,say+" no goods")
	check(pack.size()>=(3 if r.guard=="holder" else 4),say+" guards %d"%pack.size())
	check(pack.all(func(z):return z.has_meta("sleep")),say+" guards awake at 27 m")
	var many=pack.size()
	var lying=g.bag.s.ground.size()
	resume()
	await process_frame
	steps(12,true)
	r=book()[0]
	pack=g.enemies.filter(func(z):return z.has_meta("den") and z.get_meta("den")==Prizes.DEN)
	check(pack.size()==many,say+" guards after loading %d of %d"%[pack.size(),many])
	check(g.bag.s.ground.size()==lying,say+" goods after loading %d of %d"%[g.bag.s.ground.size(),lying])
	# Take one of the two.
	empty()
	stand(Prizes.at(r,0.,2.))
	if r.pick:
		var rows=g.bag.s.ground.filter(func(v):return v.get("set",0)==r.group)
		g.bag.touch(g,rows[1])
		check(g.bag.s.ground.all(func(v):return v.get("set",0)!=r.group),say+" the other one stays")
	var had=g.scrap
	steps(75)
	check(r.taken,say+" not taken")
	check(g.scrap>=had+r.scrap,say+" scrap %d of %d"%[g.scrap-had,r.scrap])
	resume()
	await process_frame
	steps(12)
	check(book()[0].taken and g.bag.s.ground.all(func(v):return v.get("set",0)==0 or v.kind=="gun"),say+" comes back after loading")

# Never went there: the Alpha's end pays the plain piece, once.
func stay(id,room,run):
	region(id,room,run)
	var r=book()[0]
	g.expedition.rewarded=true
	var n=g.bag.s.ground.size()
	g.feel.haunt.prizes.look(g)
	check(r.taken and g.bag.s.ground.size()==n+int(not r.owed.is_empty()),"not paid at the end")
	g.feel.haunt.prizes.look(g)
	check(g.bag.s.ground.size()==n+int(not r.owed.is_empty()),"paid twice")
	# A run from before there were prizes keeps its region as it was dealt.
	visit(id,room,run)
	g.expedition.explored=60.
	var before=owed()
	g.feel.haunt.prizes.look(g)
	check(book().is_empty() and owed()==before,"an old save is dealt anew")

func hour(night):
	var sky=g.op.weather.s
	if sky:
		sky.merge({"clock":23.4 if night else 13.,"kind":0,"past":0,"then":-1,"wet":0.,"lay":0.},true)
		g.op.weather.blend()
	g.arena.night=night
	if night and g.arena.sector:g.arena.sector.glow(g.arena)
	g.arena.lighting()

func shots(ids):
	var dir=OS.get_environment("QA_OUT")
	var rows=[]
	var least=option("QA_FROM","6.5,24")
	for id in ids:
		visit(id,int(option("QA_ROOM",str(id%4))),int(option("QA_SEEDS","53808").split(",")[0]))
		for night in {"day":[false],"night":[true]}.get(option("QA_LIGHT","both"),[ids.find(id)%2==1] if option("QA_LIGHT","both")=="mix" else [false,true]):
			hour(night)
			stand(g.arena.area.start_point())
			g.story.radio_time=0.
			steps(12)
			var r=book()[int(option("QA_SECOND","0"))%book().size()]
			var side=1. if r.p.x<0. else -1.
			for far in least.split_floats(","):
				var p=r.p+(Vector2(1.5,far*.62) if far<12. else Vector2(side*far,far*.45))
				stand(p)
				g.feel.haunt.prizes.word=.6 if far>12. else 99.
				# A lamp is shown as its beam comes by.
				var n=g.feel.haunt.prizes.looks.get(int(option("QA_SECOND","0"))%book().size(),{})
				if n.has("beam"):g.feel.haunt.prizes.clock=(atan2(p.x-r.p.x,p.y-r.p.y)+TAU-n.seed-r.yaw)/.62-(105. if far>12. else 70.)/30.
				for i in 70 if far<12. else 105:
					g.player.health=g.max_health()
					for z in g.enemies.filter(func(v):return not v.has_meta("den")):
						g.enemies.erase(z)
						z.queue_free()
					# Nobody wakes for the camera.
					g.op.threat.sounds.clear()
					for z in g.enemies:if z.has_meta("habit"):z.feel.enter[2].erase("wake")
					g.tick(1./30.)
					g.banner=0.
					g.toast=0.
					g.story.radio_time=0.
					if i%5==0:await process_frame
				await process_frame
				await RenderingServer.frame_post_draw
				var img=root.get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				print("map ",id," ",r.sign," ",r.guard," night ",night," from ",far," really ",snappedf(g.flat(g.player).distance_to(r.p),.1)," of ",book().map(func(v):return snappedf(g.flat(g.player).distance_to(v.p),1.))," told ",g.feel.haunt.prizes.turn," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
				img.resize(800,800*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
				rows.append(img)
				# Written after every picture, so that a run cut short still shows something.
				var size=rows[0].get_size()
				var wide=int(option("QA_WIDE","4"))
				var sheet=Image.create(size.x*mini(wide,rows.size()),size.y*ceili(float(rows.size())/wide),false,Image.FORMAT_RGB8)
				for k in rows.size():sheet.blit_rect(rows[k],Rect2i(Vector2i.ZERO,size),Vector2i(k%wide*size.x,k/wide*size.y))
				sheet.save_png(dir+"/prizes-%s.png"%option("QA_NAME","sheet"))
	quit()

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	Prizes.always=true
	g.chosen_seed=4415
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var ids=Array(option("QA_ONLY",",".join(range(33).map(func(i):return str(i)))).split(",",false)).map(func(v):return int(v))
	if OS.has_environment("QA_OUT"):return await shots(ids)
	for v in option("QA_LIVE","12:0,7:2,25:1").split(",",false):await live(int(v.split(":")[0]),int(v.split(":")[1]),4415)
	stay(15,2,4415)
	for k in option("QA_SEEDS","53808").split(",",false):
		for id in ids:
			region(id,id%4,int(k)+id)
			await process_frame
	spent.sort()
	print("dealing takes ",spent[spent.size()/2]," ms, at worst ",spent[-1])
	await done()
