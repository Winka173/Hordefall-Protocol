extends "tactics.gd"
# Forecasts, the day across four zones, the turn inside a zone, small effects on
# both sides, save and reload, route preview and maps without weather.
const W=preload("res://weather.gd")
const Routes=preload("res://routes.gd")

func hold(kind,clock=12.):
	var w=g.op.weather
	w.s.merge({"kind":kind,"past":kind,"then":-1,"mix":1.,"clock":clock,"wet":W.LOOK.wet[kind],"lay":W.LOOK.lay[kind],"cover":kind if W.LOOK.lay[kind]>0. else -1},true)
	w.masked=0.
	w.blend()
	w.dark=W.sample(clock)[6]
	g.arena.night=w.dark>.45
	w.light(g.arena)
	return w

func tables():
	for key in W.LOOK:check(W.LOOK[key].size()==W.NAMES.size(),"table "+key)
	for list in [W.NAMES_VI,W.EFFECTS,W.EFFECTS_VI,W.CALLS,W.TINGE,W.COVER,W.NEXT]:check(list.size()==W.NAMES.size(),"list size")
	var count=g.op.C.MAPS.size()
	for id in W.SKIES:check(id<count and W.SKIES[id].size()==W.NAMES.size(),"sky row %d"%id)
	var tally={}
	var turned=0
	for n in 400:
		for id in count:
			var a=W.plan(n,n%4,id)
			check(a==W.plan(n,n%4,id),"seed")
			check(W.weights(id)[a.kind]>0 or n%4==0 and a.kind==W.RAIN,"foreign weather")
			if a.then>=0:
				turned+=1
				check(a.then!=a.kind and W.weights(id)[a.then]>0,"foreign turn")
			if n%4==0:check(a.kind!=W.STORM,"storm on arrival")
			tally[[id,a.kind]]=tally.get([id,a.kind],0)+1
	check(tally.get([16,W.SNOW],0)>220 and tally.get([17,W.ASH],0)>220,"cold and burnt regions")
	check(not tally.has([0,W.SNOW]) and turned>400*count*.25,"spread")
	for n in 300:
		var hours=range(4).map(func(room):return W.plan(n,room,12 if room<3 else 29).clock)
		for i in 3:check(hours[i]<hours[i+1],"time runs back")
		check(W.hour(hours[0])==1 and W.hour(hours[1])==2 and W.hour(hours[2])==3 and W.hour(hours[3])==3,"order of the day "+str(hours))
	for h in range(0,240):
		var row=W.sample(h*.1)
		check(row.size()==7 and row[6]>=0. and row[6]<=1. and row[1]>.2,"light at %.1f"%(h*.1))

func effects():
	settle(1,0)
	var o=g.op
	var w=hold(W.CLEAR)
	check(w.active and w.sight==1. and w.pace==1. and w.arc==1. and w.hush==1.,"clear is neutral")
	# Fire dies sooner in rain and lasts longer among spores.
	var left={}
	for kind in [W.CLEAR,W.RAIN,W.SPORES]:
		w=hold(kind)
		g.fx_field.fires.assign([[Vector2(40,40),10.,99.,""]])
		for i in 20:w.tick(g,.1)
		left[kind]=g.fx_field.fires[0][1]
	g.fx_field.fires.clear()
	check(left[W.RAIN]<left[W.CLEAR]-1. and left[W.SPORES]>left[W.CLEAR]+.4,"fire "+str(left))
	# An arc bridges a wider gap over wet ground.
	var reached=[]
	for kind in [W.CLEAR,W.RAIN]:
		wipe()
		w=hold(kind)
		g.spawn(1,Vector2(3.,0.),0,true)
		g.spawn(1,Vector2(8.6,0.),0,true)
		for z in g.enemies:z.health=500.
		g.chain(Vector2.ZERO,20,2)
		reached.append(g.enemies.filter(func(z):return z.health<500.).size())
	check(reached==[1,2],"arc "+str(reached))
	# Fog hides the squad and the infected alike.
	wipe()
	g.arena.walls.clear()
	g.player.position=g.surface(Vector2.ZERO)
	g.spawn(1,Vector2(12.,0),0,true)
	var z=g.enemies[0]
	hold(W.CLEAR)
	check(g.touch.can_lock(g,z,Vector2.ZERO,Vector2.RIGHT,.5),"lock in clear air")
	w=hold(W.FOG)
	check(not g.touch.can_lock(g,z,Vector2.ZERO,Vector2.RIGHT,.5) and w.sight<.8,"lock in fog")
	z.position=g.surface(Vector2(8.6,0))
	z.set_meta("type_id",47)
	for kind in [W.FOG,W.CLEAR]:
		hold(kind)
		o.threat.pending.clear()
		z.set_meta("ability",.01)
		o.threat.tick(g,.05)
		check(o.threat.pending.is_empty()==(kind==W.FOG),"infected see through fog %d"%kind)
	for a in o.threat.pending:if is_instance_valid(a[5]):a[5].queue_free()
	o.threat.pending.clear()
	# Snow slows both. Thunder covers a shot for a moment.
	check(hold(W.SNOW).pace<1.,"snow")
	w=hold(W.STORM)
	var open=w.hush
	w.strike(g)
	check(w.flash<=1.,"flash")
	var peak=0.
	for i in 40:
		w.tick(g,.05)
		peak=maxf(peak,w.flash)
	check(peak>.8 and w.masked>0. and w.hush<open*.6,"thunder %.2f %.2f"%[peak,w.hush])
	g.shake_setting=0
	w.strike(g)
	peak=0.
	for i in 60:
		w.tick(g,.05)
		peak=maxf(peak,w.flash)
	check(peak<=.21,"calm flash %.2f"%peak)
	g.shake_setting=1
	wipe()

func turning():
	settle(8,0)
	var w=hold(W.OVERCAST)
	w.s.then=W.RAIN
	w.s.at=w.s.t+1.
	w.s.wet=0.
	for i in 12:w.tick(g,.1)
	check(w.s.kind==W.RAIN and w.s.past==W.OVERCAST and w.s.mix<.2 and w.s.then==-1,"turn")
	check(g.story.message.begins_with("RAINFALL"),"announcement "+g.story.message)
	for i in 50:w.tick(g,.1)
	var before=w.pack()
	var look=w.now.duplicate()
	resume()
	await process_frame
	w=g.op.weather
	check(w.pack()==before,"reload %s %s"%[before,w.pack()])
	check(absf(w.now.fall-look.fall)<.02 and w.rainfall.visible,"reload look")
	for i in 900:w.tick(g,.1)
	check(w.s.mix>=1. and w.s.wet>.5 and w.s.kind==W.RAIN,"settled")
	# Dusk becomes night without a new map.
	w.s.clock=19.
	w.light(g.arena)
	g.arena.night=w.dark>.45
	check(not g.arena.night,"dusk")
	w.s.clock=20.6
	for i in 10:w.tick(g,.1)
	check(g.arena.night and w.dark>.8,"nightfall")
	w.s.clock=30.
	for i in 10:w.tick(g,.1)
	check(not g.arena.night,"sunrise")
	# Endless keeps the sky moving.
	g.op.s.endless=true
	var turns=w.s.turns
	for i in 6000:w.tick(g,.1)
	check(w.s.turns>=turns+2,"endless sky")
	g.op.s.endless=false

func routes():
	g.op.s.stage="paths"
	g.op.s.route=[16,8]
	g.room=0
	for id in [16,8]:
		var seen=Routes.preview(g,id).sky
		var truth=W.plan(g.run_seed,1,id)
		check(seen==truth,"preview")
		for vi in [false,true]:check(W.line(seen,vi).length()>8,"line")
	for lang in 2:
		g.language=lang
		g.op.panel(g,"paths")
		await snap("weather-route-%d"%lang)
		g.op.panel(g,"atlas")
		await snap("weather-map-%d"%lang)
	g.language=0
	g.op.s.stage=""
	g.state="play"

func plain():
	# Older maps and the other modes keep their fixed light.
	g.op.s.version=5
	settle(4,0)
	var w=g.op.weather
	check(not w.active and g.arena.weather==null and w.sight==1. and w.pace==1.,"old layout has weather")
	check(W.forecast(g,8).is_empty(),"old preview")
	w.tick(g,1.)
	check(w.pack().is_empty(),"old save")
	g.op.s.version=preload("res://region.gd").VERSION
	settle(4,0)
	check(g.op.weather.active,"weather back")
	g.start(false,"classic")
	check(g.arena.weather==null,"classic weather")

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	tables()
	effects()
	await turning()
	await routes()
	plain()
	await done()
