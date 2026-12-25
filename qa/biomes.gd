extends "operation.gd"
# Regions past Dawn Field: who can reach them, what runs dealt before keep,
# complete tables, and the hazard each one brings through save and reload.
const R=preload("res://routes.gd")
const W=preload("res://sector_wild.gd")
const Region=preload("res://region.gd")

func visit(id):
	g.op.s.map=id
	g.story.zone=g.op.FORMS[id]
	g.room=1
	g.op.s.version=Region.VERSION
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.begin(120)
	if g.state=="flight":g.choice("skip")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func routes(room,far):
	var o=g.op
	var found={}
	var log=[]
	o.s.far=far
	g.room=room
	for n in range(2000,2160):
		g.run_seed=n
		o.s.route=[]
		o.leave(g)
		log.append(o.s.route.duplicate())
		for id in o.s.route:found[id]=found.get(id,0)+1
	return [found,log]

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=4415
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var o=g.op
	var T=o.tactics
	check(o.s.far==true and o.s.map<30,"new runs open the far regions after the start")
	var count=o.C.MAPS.size()
	check(count==33 and o.FORMS.size()==count and T.HABITAT.size()==count and R.REGIONS.size()==count,"table sizes")
	for id in W.MORE:
		check(preload("res://logs.gd").line(id,0)!=preload("res://logs.gd").line(id,1),"log %d"%id)
		check(Region.DECKS[id].size()==8,"hordes %d"%id)
		for wave in 39:
			var boss=W.alpha(id,wave,wave*7)
			check(boss<0 or wave in T.PARTNERS[boss],"alpha %d"%id)
	for room in 2:
		var fresh=routes(room,true)
		check(fresh[1]==routes(room,true)[1],"routes follow the seed")
		# Runs with a bag only fly to regions laid out as open ground (routes.gd).
		var laid=preload("res://area.gd").PLANS
		check(fresh[0].keys().all(func(id):return id in laid),"strip region offered after zone %d"%(room+1))
		check(fresh[1].all(func(pair):return pair.size()==2),"one card after zone %d"%(room+1))
		for id in W.MORE.filter(func(id):return id in laid):
			check(fresh[0].get(id,0)>4,"map %d rare after zone %d: %s"%[id,room+1,fresh[0].get(id,0)])
		var old=routes(room,false)
		check(old[0].keys().all(func(id):return id<30),"old run dealt a far region")
		o.s.erase("far")
		g.run_seed=2000
		o.s.route=[]
		o.leave(g)
		check(o.s.route==old[1][0],"save without the flag")
		o.s.far=true
	g.room=2
	o.s.route=[]
	o.leave(g)
	check(o.s.route==[29],"Dawn Field stays last")
	g.account.codex.append_array(["map.30","map.31","map.32"])
	for lang in 2:
		g.language=lang
		g.room=1
		o.s.route=[30,31] if lang==0 else [32,31]
		o.s.stage="paths"
		o.panel(g,"paths")
		await snap("biome-route-%d"%lang)
	g.language=0
	# Tar burns once and stays burnt, brine is wet ground after every load.
	visit(30)
	check(g.arena.region==30 and o.front.perils.id==0,"Red Mesa")
	var tar=g.fx_field.oil.size()
	check(tar>=10,"tar seeps %d"%tar)
	g.fx_field.ignite(g,g.fx_field.oil[0][0],1.4)
	var left=g.fx_field.oil.size()
	check(left<tar,"tar did not burn %d"%left)
	resume()
	await process_frame
	check(g.op.s.map==30 and g.fx_field.oil.size()==left,"tar after reload %d %d"%[g.fx_field.oil.size(),left])
	o=g.op
	visit(31)
	var pools=g.fx_field.wet.size()
	var brine=g.arena.area.plan.PERIL if g.arena.area else o.front.perils.BRINE.map(func(v):return preload("res://district.gd").street(v[0],v[1]))
	check(brine.size()>=4 and brine.all(func(v):return o.front.elements.wet(Vector2(v[0],v[1]))),"brine is not wet")
	resume()
	await process_frame
	o=g.op
	check(o.s.map==31 and g.fx_field.wet.size()==pools,"brine after reload %d %d"%[g.fx_field.wet.size(),pools])
	visit(32)
	var perils=o.front.perils
	var mark=g.arena.get_meta("landmark")
	perils.tick(g,.1)
	check(perils.wait==0.,"bell rang by itself")
	g.story.radio_time=0.
	g.arena.wreckage.hit(g,mark.target,0,mark.target.hits[0],20.,Vector2.RIGHT)
	perils.tick(g,.1)
	check(perils.wait>0.,"silent bell")
	perils.tick(g,.1)
	check(perils.wait<perils.REST,"bell repeats without a new hit")
	await done()
