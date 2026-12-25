extends "atmosphere.gd"
# Events, surprises, the pursuer, longer stays and the marked house in a run
# with a bag. QA_PART picks parts by letter, QA_SHOTS=1 takes pictures.
var omens
var hunter

func setup(room,map,seed_id=5247):
	go(room,map,seed_id)
	omens=h.omens
	hunter=h.pursuer
	g.op.director.withdraw(g)
	wipe()

func quiet(t):
	for i in roundi(t/.04):
		g.player.health=100.
		g.tick(.04)

func still():
	omens.wait=999.
	if g.op.s.has("hunter"):g.op.s.hunter.t=999.

func shoot(label):
	if DisplayServer.get_name()=="headless":return
	g.hud.queue_redraw()
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../qa/ev-"+label+".jpg"),.88)

func pool():
	var P=g.op.director.Play
	var seen={}
	var verbs={}
	for id in P.POOL:
		check(P.PLAN[id][1]!=P.DEAL and (P.PLAN[id][1]!=P.BOSS or id==75),"dull event kept %d"%id)
		check(P.PLAN[id][0].split(" ").size()<=5,"too many words %d"%id)
		check(P.SIGNS.has(id) or P.SIGNS.get(id,"")!="" or id in [16,42,59,77],"no sign %d"%id)
	var maps=[0,1,2,5,8,13,16,19,22,25,26,27,28,29]
	var e
	for n in 28:
		if n%4==0:go([0,3,1,2][n/4%4],maps[(n/4*3)%maps.size()],3100+n*17)
		else:
			# The same ground with another run behind it.
			e.withdraw(g)
			g.run_seed+=71
			e.make(g,e.plain(g,[]),true)
		e=g.op.director
		if n%4==0:check(e.jobs.size()==1,"events in a region %d"%e.jobs.size())
		var j=e.jobs[0]
		check(P.POOL.has(j.id),"outside the list %d"%j.id)
		var row=P.POOL[j.id]
		check(P.back(j) or g.room>=row[0] and g.room<=row[1],"wrong region %d in %d"%[j.id,g.room])
		var gap=j.pos.distance_to(g.flat(g.player))
		check(gap>14. and gap<52.,"event at %.0f m, id %d map %d"%[gap,j.id,g.op.s.map])
		check(j.get("far",false) and not j.has("goal"),"already running %d"%j.id)
		seen[j.id]=true
		verbs[P.PLAN[j.id][1]]=true
	check(seen.size()>=14 and verbs.size()>=7,"variety %d events %d verbs"%[seen.size(),verbs.size()])
	printerr("NOTE pool ",P.POOL.size()," drawn ",seen.size()," verbs ",verbs.size())

func walk_in():
	# It waits, starts when somebody comes near, needs no button and pays on the ground.
	for id in [66,54,16,10,30,61]:
		setup(2,1,5300+id)
		still()
		var e=g.op.director
		e.make(g,[id],true)
		var j=e.current()
		var left=j.left
		quiet(1.)
		check(j.get("far",false) and is_equal_approx(j.left,left),"ran early %d"%id)
		var copy=e.pack()
		check(copy[0][0].get("far",false),"far not saved")
		stand(g.resolve(j.pos+Vector2(3.2,1.4),.4),Vector2(-1,-.3))
		quiet(.3)
		j=e.current()
		check(j!=null and j.has("goal"),"did not wake %d"%id)
		if j==null:continue
		var lying=g.bag.s.ground.size()
		var events=g.op.s.events
		var button=false
		for i in 1500:
			still()
			j=e.current()
			if j==null or j.id!=id:break
			for z in g.enemies.duplicate():
				if not z.has_meta("nest") or i>100:g.damage(z,9999,Vector2.UP)
			j=e.current()
			if j==null:break
			g.player.position=g.surface(g.resolve(j.pos+Vector2(.6,.5),.35))
			g.player.health=100.
			if g.story.near and g.story.near.kind=="op_event":button=true
			g.tick(.04)
		check(g.op.s.events==events+1,"not finished %d"%id)
		check(not button,"asked for a button %d"%id)
		check(g.bag.s.ground.size()>lying or g.scrap>0,"no visible pay %d"%id)

func lends():
	# The right element halves the work.
	var times=[]
	for el in [-1,1]:
		setup(2,1,5400)
		still()
		g.op.director.make(g,[54])
		g.mix.core=el
		var j=g.op.director.current()
		stand(g.resolve(j.pos+Vector2(.4,.3),.35))
		var t=0.
		while g.op.director.current() and is_same(g.op.director.current(),j) and t<40.:
			g.op.director.current().reinforce=9.
			wipe()
			g.player.health=100.
			g.mix.core=el
			g.tick(.04)
			t+=.04
		times.append(t)
	check(times[1]<times[0]*.7,"shock gun did not help %s"%str(times))

func surprises():
	for kind in preload("res://omens.gd").KINDS:
		var done=false
		for map in ({"hounds":[0,1,3],"bats":[30,31,32]}.get(kind,[0,1,3,2,22,8])):
			setup(1,map,5500+map)
			still()
			quiet(.2)
			var row=null
			# Walk about until the place offers what is needed.
			for t in [null]+g.arena.wreckage.targets.filter(func(t):return t.kind==("pole" if kind=="pole" else "car") and t.intact).slice(0,14):
				if t!=null and kind in ["alarm","pole","wreck"]:stand(g.resolve(t.pos+Vector2(4.6,2.4),.4),Vector2(-1,-.5))
				if omens.strike(g,kind):
					row=omens.live
					break
				if not kind in ["alarm","pole","wreck"]:break
			if row==null:continue
			done=true
			check(kind in omens.book(g).done,"not noted "+kind)
			var fires=g.fx_field.fires.size()
			var text=g.story.message
			var notes=g.toast
			for i in 6:
				quiet(.5)
				if i==3:await shoot("omen-"+kind)
			match kind:
				"crows":check(omens.birds.size()>0,"no crows")
				"alarm":check(g.fx_field.alarms.size()>0,"no alarm")
				"runner":check(row.has("node") or row.get("over",false),"nobody ran")
				"flare":check(is_instance_valid(row.body),"no soldier")
				"pole":check(not row.pole.intact or row.get("over",false),"pole stands")
				"wreck":check(g.enemies.size()>0,"nobody in the wreck")
				"hounds":check(g.enemies.any(func(e):return e.get_meta("type_id",-1)==90) and not g.enemies.any(func(e):return e.get_meta("type_id",-1)==90 and not e.has_meta("breed")),"no hounds")
				"bats":check(g.enemies.any(func(e):return e.get_meta("type_id",-1)==99),"no bats")
				"fuel":
					var z=g.enemies.filter(func(e):return e.get_meta("den",-1)==omens.CARRIER)
					if z.is_empty():check(g.fx_field.fires.size()>fires,"can went without fire")
					else:
						g.damage(z[0],9999,Vector2.UP)
						quiet(.3)
						check(g.fx_field.fires.size()>fires,"can did not burn")
			check(g.story.message==text,"surprise spoke: "+g.story.message)
			quiet(6.)
			break
		check(done,"never found a place for "+kind)

func pacing():
	setup(1,0,5600)
	omens.last_health=100.
	check(omens.tension<.1,"tense at the start")
	g.player.health=30.
	for i in 9:g.op.threat.spawn(g,g.resolve(g.flat(g.player)+Vector2.from_angle(i*.7)*4.,.4),0,false,0)
	for z in g.enemies:z.stride=.01
	for i in 160:
		g.player.health=40.
		omens.wait=0.
		g.tick(.03)
		check(omens.live.is_empty(),"surprise in the middle of a fight")
		if errors:break
	check(omens.peak,"no peak %.2f"%omens.tension)
	wipe()
	var t=0.
	while not omens.calm() and t<40.:
		g.player.health=100.
		wipe()
		g.tick(.05)
		t+=.05
	check(omens.calm() and t<30.,"no rest after a peak %.0f"%t)
	wipe()
	var rest=0.
	while omens.calm() and rest<40.:
		g.player.health=100.
		g.tick(.05)
		rest+=.05
	check(rest>12. and g.enemies.filter(func(z):return not h.asleep(z)).size()<=1,"rest %.0f s with %d newcomers"%[rest,g.enemies.size()])
	# How many come by themselves in ninety quiet seconds.
	setup(1,0,5601)
	var came=0
	var last=0
	for i in 2250:
		g.player.health=100.
		for z in g.enemies.duplicate():
			if g.flat(z).distance_to(g.flat(g.player))<6.:g.damage(z,9999,Vector2.UP)
		g.tick(.04)
		came=maxi(came,omens.book(g).done.size())
	printerr("NOTE surprises in 90 s ",came," ",omens.book(g).done)
	check(came>=1 and came<=4,"surprises in 90 s: %d"%came)

func meet():
	var s=g.op.s.hunter
	s.t=0.
	for i in 900:
		g.player.health=100.
		omens.wait=999.
		omens.tension=0.
		omens.peak=false
		g.tick(.04)
		if hunter.body(g):return true
	return false

func keep_and_load():
	g.preview=false
	g.keep()
	g.preview=true
	check(not g.expedition_saved.is_empty(),"not written")
	g.start(true,"expedition")
	h=g.feel.haunt
	omens=h.omens
	hunter=h.pursuer
	quiet(.2)

func chased():
	setup(1,0,5700)
	quiet(.5)
	check(not g.op.s.has("hunter"),"hunter too early")
	setup(2,2,5701)
	still()
	quiet(.5)
	var s=g.op.s.hunter
	check(s.state=="away" and s.t>20.,"hunter waits")
	var text=g.story.message
	check(meet(),"never came")
	s=g.op.s.hunter
	check(g.story.message==text,"announced in words")
	var z=hunter.z
	check(z.get_meta("dressed")==0,"undressed")
	var first=z.vitality
	quiet(1.4)
	await shoot("hunter")
	# It keeps its distance before it cuts.
	quiet(1.)
	if hunter.body(g) and s.state=="stalk":check(g.flat(z).distance_to(g.flat(g.player))>4.,"walks straight in")
	keep_and_load()
	s=g.op.s.hunter
	z=hunter.body(g)
	check(z!=null and s.state in ["stalk","rush","back"] and z.vitality==first and z.has_meta("dressed"),"lost after loading %s"%str(s))
	if z==null:return
	var falls=g.bag.s.ground.size()
	z.shield=0.
	g.damage(z,roundi(z.health-z.vitality*.4),Vector2.UP)
	quiet(.1)
	check(s.state=="flee" and s.form==1,"did not run %s"%s.state)
	var t=0.
	while hunter.body(g) and t<16.:
		wipe_others()
		quiet(.2)
		t+=.2
	check(hunter.body(g)==null and s.state=="away" and s.visits==1,"still there after %.0f s"%t)
	check(g.bag.s.ground.size()<=falls+1,"paid for running")
	keep_and_load()
	s=g.op.s.hunter
	check(s.form==1 and s.visits==1 and not s.dead,"forgotten %s"%str(s))
	check(meet(),"did not come back")
	z=hunter.z
	s=g.op.s.hunter
	check(z.vitality>first*1.2 and z.shield>0. and z.get_meta("dressed")==1,"not stronger")
	quiet(1.4)
	await shoot("hunter-back")
	g.damage(z,99999,Vector2.UP,true)
	if s.dead==false:g.damage(z,99999,Vector2.UP,true)
	quiet(.1)
	check(s.dead,"does not stay dead")
	check(g.bag.s.ground.any(func(r):return r.kind=="item" and g.bag.ITEMS[r.id][2]>=2) or g.bag.s.found.any(func(i):return g.bag.ITEMS[i][2]>=2),"no rare part")
	await shoot("hunter-dead")
	s.t=0.
	quiet(3.)
	check(hunter.body(g)==null and s.dead,"rose again")

func wipe_others():
	for z in g.enemies.duplicate():
		if z.get_meta("den",-1)!=hunter.ID:
			g.enemies.erase(z)
			z.queue_free()

func longer():
	var H=g.expedition.Horde
	for room in 4:
		var n=H.new()
		var sizes=[]
		for heat in 3:
			n.muster(room,heat,true)
			sizes.append(n.total)
		check(sizes[2]>=sizes[0]*1.3 and sizes[1]>=sizes[0]*1.14,"horde %s"%str(sizes))
	setup(1,0,5800)
	still()
	g.expedition.explored=g.expedition.deadline*.4-.1
	quiet(1.)
	check(g.expedition.heat==1,"heat")
	check(g.enemies.any(func(z):return z.has_meta("carry")),"no bearer after a longer stay")
	wipe()
	g.expedition.explored=g.expedition.deadline*.7-.1
	quiet(1.)
	var rich=g.enemies.filter(func(z):return z.get_meta("den",-1)==omens.HOARDER)
	check(rich.size()==1,"no sack after a long stay")
	var before=g.enemies.size()
	quiet(1.)
	check(g.enemies.filter(func(z):return z.get_meta("den",-1)==omens.HOARDER).size()<=1,"twice")
	if rich:
		g.damage(rich[0],99999,Vector2.UP)
		check(g.bag.s.ground.any(func(r):return r.kind=="gear"),"empty sack")

func marked():
	var colours={}
	for id in [4,5,6,7,14]:
		setup(1,[0,1,2,3,5][[4,5,6,7,14].find(id)],5900+id)
		still()
		for r in g.bag.s.house:if r[0]=="item":r[1]=id
		h.clues.put_out()
		h.scan=0.
		quiet(.7)
		var c=h.clues
		check(c.home>=0,"no marked house %d"%id)
		if c.home<0:continue
		check(c.tint==(c.TINT[id-4] if id<8 else c.PLAIN),"wrong colour %d"%id)
		colours[c.tint]=true
		var lot=c.lot
		var away=lot.p.direction_to(lot.porch)
		stand(g.resolve(lot.porch+away*5.,.4),-away)
		quiet(1.6)
		check(c.nodes.size()>4,"no sign %d"%id)
		await shoot("house-%d"%id)
		stand(lot.porch+away*.5,-away)
		quiet(.6)
		check(lot.s.gift and g.bag.s.ground.any(func(r):return r.kind=="item" and r.id==id and r.pos.distance_to(lot.p)<6.),"the part is not behind the sign %d"%id)
		for r in g.bag.s.ground.duplicate():if r.kind=="item":g.bag.remove(r)
		quiet(.7)
		check(c.home<0 and c.nodes.is_empty(),"sign stays when empty %d"%id)
	check(colours.size()==5,"colours")

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	var want=OS.get_environment("QA_PART")
	for row in [["p",pool],["w",walk_in],["e",lends],["s",surprises],["t",pacing],["h",chased],["l",longer],["m",marked]]:
		if want and not row[0] in want:continue
		var n=errors.size()
		await row[1].call()
		printerr("NOTE part ",row[0]," ",Time.get_ticks_msec()/1000," s ",errors.slice(n))
	await done()
