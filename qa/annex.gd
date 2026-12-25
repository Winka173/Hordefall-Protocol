extends "operation.gd"
# Building modules and hidden rooms: placement on every map, access, doors,
# rewards, blasts, saving and the forced kinds. Pictures come from annex_shot.
const Annex=preload("res://annex.gd")
const Road=preload("res://district.gd")
const Region=preload("res://region.gd")
const Tales=preload("res://hidden_tales.gd")
const FORMS=preload("res://operation.gd").FORMS
const KINDS=["CELLAR","SHELF","CONTAINER","BUNKER"]

func sweep():
	# Placement only, no run: which modules appear, and does anything block a
	# front door, a radio, the road or the edge of the map.
	var seen={}
	var secrets=0
	var forced=[0,0,0,0]
	var maps=0
	for id in 30:
		for k in 5:
			Annex.force=-1 if k==4 else k
			var arena=preload("res://scenery.gd").new()
			root.add_child(arena)
			arena.layout_seed=4000+k*7919+id*13
			arena.region=id
			arena.layout_version=Region.VERSION
			arena.half_length=54. if id==29 else 42.
			arena.generate(1,FORMS[id])
			var a=arena.annex
			for m in a.list:
				if k==4:seen[m.kind]=seen.get(m.kind,0)+1
				for w in m.t.bounds:
					var y=w[0].dot(a.cross)
					check(absf(y)>8.2 and y*arena.detour.side<21.4 and y*arena.detour.side>-20.4,"%d %s off its lot"%[id,m.kind])
				for n in m.nodes:
					for v in n.mesh.get_faces():
						if absf(Vector2(v.x,v.z).dot(a.cross))<6.95 and n.position==Vector3.ZERO:
							errors.append("%d %s over the road"%[id,m.kind])
							break
			for i in a.houses.size():
				var b=a.district.buildings[i]
				check(b[4].bounds.size()==14,"%d wall strips"%id)
				for j in 13:
					var p=b[0]+Vector2.DOWN.rotated(-b[3])*j*.5
					for w in arena.walls:
						if a.gap(p,w)<.41 and not (a.houses[i].has("sealed") and w.size()>3 and arena.wreckage.targets[w[3]]==a.secret.door):
							errors.append("%d blocked door %d"%[id,i])
							break
			if k==4:
				maps+=1
				secrets+=int(a.secret!=null)
			elif a.secret:
				check(a.secret.kind==k,"kind")
				forced[k]+=1
			arena.free()
		await process_frame
	Annex.force=-1
	print("modules on ",maps," maps ",seen," hidden rooms ",secrets," forced ",forced)
	check(secrets>=12 and secrets<=26,"hidden room rate %d"%secrets)
	for key in ["garage","greenhouse","escape","tank","partition","landing"]:check(seen.get(key,0)>=6,"rare "+key)
	for k in 4:check(forced[k]>=8,"kind %s fits only %d maps"%[KINDS[k],forced[k]])

func visit(id):
	g.op.s.map=id
	g.story.zone=g.op.FORMS[id]
	g.room=1
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.begin(100)
	if g.state=="flight":g.choice("skip")
	kill()

func reach(p):
	# In play the walking map covers the ground around the hero. Here it has to
	# cover a wide map from end to end, and stay as it was for the game.
	var keep=[g.flow,g.origin,g.centre,g.nav_reach]
	g.nav_reach=999
	g.origin=Vector2i(9999,9999)
	g.refresh_flow(Vector2.ZERO)
	var all=g.flow
	g.flow=keep[0]
	g.origin=keep[1]
	g.centre=keep[2]
	g.nav_reach=keep[3]
	var c=g.nav_cell(p)
	for x in range(-2,3):
		for y in range(-2,3):
			var key=c+Vector2i(x,y)
			if all.has(key) and g.nav_point(key).distance_to(p)<1.3:return true
	return false

func use(p,label):
	g.player.position=g.surface(p)
	check(g.resolve(p,.34).distance_to(p)<.35,"spot in a wall "+label)
	g.player.position=g.surface(g.resolve(p,.34))
	g.story.near=null
	g.arena.annex.tick(g,.02)
	if not g.story.near or g.story.near.kind!="annex":
		errors.append("no prompt "+label)
		return ""
	var text=g.story.near.label
	check(preload("res://locale.gd").vi(text)!=text,"no Vietnamese "+text)
	g.interact()
	return text

func find(kind):
	Annex.force=kind
	for id in [0,1,13,2,4,12,16,3,8,14,19,25,27]:
		visit(id)
		if g.arena.annex.secret:return g.arena.annex
	return null

func hidden(kind,blast):
	var name=KINDS[kind]+(" blast" if blast else "")
	var a=find(kind)
	if a==null:
		errors.append("nowhere "+name)
		return
	var s=a.secret
	check(not reach(s.stash) or kind==0,"open from the start "+name)
	check(reach(s.spot),"no way to "+name)
	if blast:
		g.detonate(s.p,3.6,900,false)
		for i in 3:a.tick(g,.3)
	elif kind==3:
		check(use(s.spot,name)=="DOOR CODE NEEDED" and not a.s.open,"opened without the code")
		check(reach(s.post),"courier out of reach")
		check(use(s.post+Vector2(0,.7).rotated(-s.yaw),name)=="READ THE ORDERS" and a.s.code,"code")
		check(use(s.spot,name).ends_with(str(s.code)),"code prompt")
	else:use(s.spot,name)
	for i in 8:a.tick(g,.2)
	check(a.s.open and a.s.seen,"still shut "+name)
	kill()
	check(reach(s.stash),"stash out of reach "+name)
	resume()
	await process_frame
	a=g.arena.annex
	check(a.secret and a.secret.kind==kind and a.s.open and not a.s.done,"reload open "+name)
	if a.secret==null:return
	s=a.secret
	check(reach(s.stash),"stash out of reach after reload "+name)
	var pay=[g.scrap,g.op.s.caches]
	check(use(s.stash+Vector2(.3,0),name)=="OPEN THE STASH","stash prompt "+name)
	check(g.scrap>pay[0] and g.op.s.caches==pay[1]+1,"reward "+name)
	check("room.%d"%s.tale in g.account.codex,"codex "+name)
	pay=g.scrap
	a.claim(g)
	check(g.scrap==pay,"paid twice "+name)
	resume()
	await process_frame
	a=g.arena.annex
	check(a.s.done,"reload done "+name)
	for p in g.expedition.evac.sites:check(reach(p),"extraction blocked "+name)

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	check(Tales.EN.size()==12 and Tales.VI.size()==12,"tales")
	await sweep()
	Annex.force=-2
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var done_kinds={}
	for id in [0,1,2,13,4,12]:
		visit(id)
		var a=g.arena.annex
		check(a.secret==null,"switch")
		for i in a.houses.size():
			if a.houses[i].door and not a.list.any(func(m):return m.kind=="boards" and m.t.pos.distance_to(a.district.buildings[i][0])<3.5):
				var b=a.district.buildings[i]
				check(reach(a.at(b,Vector2(0,-2.67*a.size(b).y-.9))),"%d back door"%id)
				done_kinds["door"]=true
		for item in a.spots.duplicate():
			var key=item["do"]
			if done_kinds.has(key):continue
			if key=="tools" and not a.s.garage:continue
			var side=Vector2(0,.7).rotated(-item.m.t.yaw)
			if not reach(item.p):
				errors.append("%d %s out of reach"%[id,key])
				continue
			var before=[g.scrap,g.tools]
			g.player.health=50.
			use(item.p+(side if item.has("node") else Vector2.ZERO),key)
			for k in 5:a.tick(g,.2)
			check(a.s[key],"%d %s did nothing"%[id,key])
			done_kinds[key]=true
			if key=="tools":check(g.tools==before[1]+1,"toolbox")
			if key=="herbs":check(g.player.health>60.,"herbs")
		var kept=a.pack()
		resume()
		await process_frame
		a=g.arena.annex
		check(a.pack()==kept,"%d reload"%id)
		if a.s.garage:check(reach(a.spots.filter(func(v):return v["do"]=="tools")[0].p),"garage shut after reload")
		# A falling fire escape hurts what stands below it, once.
		for m in a.list.filter(func(v):return v.kind=="escape"):
			if done_kinds.has("escape"):break
			g.spawn(1,m.p+Vector2(.9,.9),0,true)
			var z=g.enemies.back()
			var hp=z.health
			g.arena.wreckage.hit(g,m.t,0,m.p,900.,Vector2.RIGHT)
			a.pulse=0.
			a.tick(g,.1)
			check(z.health<hp or z not in g.enemies,"fire escape")
			done_kinds["escape"]=true
	for key in ["door","garage","tools","herbs","valve","escape"]:check(done_kinds.has(key),"never tried "+key)
	for kind in 4:
		await hidden(kind,false)
		await hidden(kind,true)
	Annex.force=-1
	await done()
