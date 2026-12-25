extends "telegraphs.gd"
# The attack only one Alpha has (game/alpha_script.gd). Each one is cast twice:
# against somebody who stands still (it warns, it hits once at most, nothing is
# left behind) and against a plain walker who reads the marks (there is a way
# out). Then saves in the middle, what breaks it, and the last seconds of all.
#   QA_IDS=1,2     only these       QA_PHASE=0..2   instead of a mixed one
#   QA_ONLY=cast | save | death     QA_SHEET=folder  pictures (needs a window)
const Acts=preload("res://alpha_script.gd")
const Props=preload("res://alpha_props.gd")
var signs
var late={}
var first={}

func ids():
	var some=OS.get_environment("QA_IDS")
	return Array(some.split(",")).map(func(v):return int(v)) if some else Acts.OWN.keys()

func warnings(now):
	var list=super(now)
	# A cloud stings as soon as it is there.
	for row in signs.rows(g):list.append([0.,.5,row[2],row[3]+.25,null])
	return list

func clear():
	super()
	signs=alpha.moves.signs
	first={}
	for z in g.fallen:z.queue_free()
	g.fallen=[]

func litter():
	var meshes=Props.stock.values()
	return g.level.get_children().filter(func(n):return n is MeshInstance3D and n.mesh in meshes and not n.is_queued_for_deletion()).size()

# Brings one Alpha to its own attack.
func begin(id,phase,far=-1.):
	clear()
	ground()
	g.player.position=g.surface(home)
	g.walking=Vector2.ZERO
	fresh()
	var row=Acts.ROW[Acts.OWN[id]]
	var d=clampf(row[Acts.REACH]*.62,2.4,5.) if far<0. else far
	var z=boss(id,home+Vector2.from_angle(id*1.7+.4)*d,phase)
	var a=z.get_meta("alpha_state")
	a.age=0.
	a.cycle=1 if phase==0 else 0
	if id==34:th.spawn(g,home+Vector2(1.6,-1.4),0,false,0)
	g.op.s.boss_adds=3
	for i in 150:
		if a.has("sig"):return z
		beat([z],Vector2.ZERO)
	return z

# One step of the fight without the rest of the operation.
func beat(keep,dir):
	fresh_safe()
	var p=g.flat(g.player)
	g.player.position=g.surface(g.resolve(p+dir*SPEED*STEP,.34))
	g.walking=dir
	th.tick(g,STEP)
	g.update_enemies(STEP)
	g.fx_field.track(g,STEP)
	g.arena.terrain.flush()
	for pool in g.pools.duplicate():
		pool[4]-=STEP
		if pool[4]<-1.29:
			pool[2].queue_free()
			pool[3].queue_free()
			g.pools.erase(pool)
	for foe in g.enemies.duplicate():
		if foe not in keep and foe.kind!=7:foe.cooldown=9.

func fresh_safe():
	g.player.health=100000.
	g.hurt=0.
	g.armor=0
	g.gear=-1
	g.dash_time=0.
	g.last_hits.hits=[]

func cast(id,phase,read):
	var key=Acts.OWN[id]
	var name="%s %d %s"%[key,phase,"walk" if read else "still"]
	var z=begin(id,phase)
	var a=z.get_meta("alpha_state")
	if not a.has("sig"):
		errors.append(name+" never cast")
		return
	seen={}
	var now=0.
	var hits=0
	var early=99.
	var shown=0
	var why=[]
	var quiet=0.
	while now<16.:
		now+=STEP
		var dir=Vector2.ZERO
		if read:
			var list=warnings(now)
			var way=route(list,g.flat(g.player))
			dir=way if way!=null else bail(list,g.flat(g.player))
		if a.has("sig"):
			for b in a.sig.blows:
				if b.k!="hop" and b.w<.95:why.append("short warning %.2f"%b.w)
		# Only this one attack, nothing after it.
		z.set_meta("ability",60.)
		beat([z],dir)
		for row in g.last_hits.hits:
			if row.move!=key and not row.move in ["impact","acid"] and not read:continue
			if row.move==key and key!="drift":
				hits+=1
				early=minf(early,now)
			if read:why.append("%s at %.2f"%[row.move,now])
		if a.has("sig"):shown=maxi(shown,marks().size())
		elif signs.things.is_empty() and th.pending.is_empty() and g.pools.is_empty():
			# Its helpers have marks of their own.
			for foe in g.enemies.duplicate():
				if foe!=z:
					alpha.Breeds.drop(foe)
					g.enemies.erase(foe)
					foe.queue_free()
			quiet+=STEP
			if quiet>.3:break
	if a.has("sig"):errors.append(name+" does not end")
	if not signs.things.is_empty():errors.append(name+" leaves things")
	if z.has_meta("sign_stage") or litter()>0:errors.append("%s leaves %d props"%[name,litter()])
	if marks().size()>0:errors.append("%s leaves %d marks"%[name,marks().size()])
	if z.pivot.scale!=Vector3.ONE:errors.append(name+" stays small")
	if hits>1:errors.append("%s hits %d times"%[name,hits])
	if shown<1:errors.append(name+" shows nothing")
	if not read:
		first[key]=early
		if early<1.:errors.append("%s hits after %.2f s"%[name,early])
	elif why:errors.append("%s caught: %s"%[name,why.slice(0,3)])
	if not read:for w in why.slice(0,1):errors.append(name+" "+w)
	table.append("%-10s %d %s first hit %s, %d marks, %.1f s"%[key,phase,"walk " if read else "still","%.2f"%early if early<90. else "  - ",shown,now])

var table=[]
func casts_():
	for id in ids():
		var phase=int(OS.get_environment("QA_PHASE")) if OS.has_environment("QA_PHASE") else id%3
		cast(id,phase,false)
		for more in ([1,2] if not OS.has_environment("QA_PHASE") else [0]):cast(id,(phase+more)%3,true)
		await process_frame
	for row in table:print("   ",row)

func boil():
	th=g.op.threat
	alpha=th.alpha
	signs=alpha.moves.signs

func saves():
	for id in [1,11,19,22,16]:
		var key=Acts.OWN[id]
		var z=begin(id,1)
		var a=z.get_meta("alpha_state")
		for i in (30 if id!=22 else 60):beat([z],Vector2.ZERO)
		if not a.has("sig") and signs.things.is_empty():
			errors.append(key+" not running")
			continue
		var before=[a.cast,a.get("sig",{}).get("now",0.),a.get("sig",{}).get("blows",[]).size(),signs.things.size(),alpha.moves.wrecks.size()]
		await disk()
		boil()
		var back=g.enemies.filter(func(n):return n.has_meta("boss") and n.get_meta("boss")==id)
		check(back.size()==1,key+" lost its Alpha")
		if back.is_empty():continue
		a=back[0].get_meta("alpha_state")
		var after=[a.cast,a.get("sig",{}).get("now",0.),a.get("sig",{}).get("blows",[]).size(),signs.things.size(),alpha.moves.wrecks.size()]
		check(str(before)==str(after),"%s after a save %s %s"%[key,before,after])
		back[0].set_meta("ability",60.)
		beat(back,Vector2.ZERO)
		if a.has("sig"):check(marks().size()>0 or a.sig.blows.all(func(b):return b.done or b.t-a.sig.now>b.w),key+" shows nothing after a save")
		for i in 500:
			beat(back,Vector2.ZERO)
			if not a.has("sig") and signs.things.is_empty():break
		check(not a.has("sig") and signs.things.is_empty(),key+" does not end after a save")
	print("Saves done")

# Ice, current and fire stop what they should, a broken part stops everything.
func breaks():
	for id in ids():
		var key=Acts.OWN[id]
		var z=begin(id,0)
		var a=z.get_meta("alpha_state")
		if not a.has("sig"):continue
		match Acts.ROW[key][Acts.WEAK]:
			"cold":z.frozen=1.
			"fire":z.burning=2.
			"shock":
				z.frozen=1.
				z.set_meta("jolt",1.)
		for i in 34:
			if not a.has("sig"):break
			alpha.tick(g,z,STEP)
		check(not a.has("sig") and a.rest>1.5,"%s not stopped by %s"%[key,Acts.ROW[key][Acts.WEAK]])
	var z=begin(3,1)
	var a=z.get_meta("alpha_state")
	a.organs=[5.,5.]
	g.damage(z,400,Vector2.LEFT,true,false,"RIFLE")
	check(not a.has("sig") and a.cast=="" and not z.has_meta("sign_stage"),"a broken part does not stop it")
	print("Breaks done")

func deaths():
	for blood in [2,0]:
		g.blood=blood
		for id in 46:
			if blood==0 and id%5:continue
			clear()
			g.player.position=g.surface(home)
			var z=boss(id,home+Vector2(2.4,-1.))
			g.damage(z,100000000,Vector2.RIGHT,false,false,"RIFLE")
			check(alpha.moves.deaths.rows.size()==1,"no end %d"%id)
			for i in 170:
				alpha.moves.tick(g,STEP)
				g.update_fallen(STEP)
				if alpha.moves.deaths.rows.is_empty():break
			check(alpha.moves.deaths.rows.is_empty(),"end hangs %d"%id)
			check(g.arena.terrain.height(g.flat(z))<-.1,"no crater %d"%id)
			ground()
			# Bodies go at the end of a frame, and only so many lit parts fit at once.
			await process_frame
	g.blood=0
	print("Deaths done")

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
	deploy()
	Mark=preload("res://telegraph.gd")
	signs=alpha.moves.signs
	home=preload("res://district.gd").street(5.,0.)
	for u in g.op.team.units:
		u.node.queue_free()
		u.ring.queue_free()
	g.op.team.units=[]
	for id in 46:check(Acts.OWN.has(id) or id==35 or id>=40,"no signature %d"%id)
	for key in Acts.ROW:check(g.last_hits.MOVES.has(key),"no name for "+key)
	if OS.has_environment("QA_SHEET"):
		await sheet()
		quit()
		return
	var walls=g.arena.walls
	var barrels=g.arena.barrels
	var targets=g.arena.wreckage.targets
	g.arena.walls=[]
	g.arena.barrels=[]
	g.arena.wreckage.targets=[]
	var began=Time.get_ticks_msec()
	if only in ["","cast"]:await casts_()
	print("Casts %.1f s"%((Time.get_ticks_msec()-began)*.001))
	if only in ["","cast"]:breaks()
	if only in ["","death"]:await deaths()
	clear()
	g.arena.walls=walls
	g.arena.barrels=barrels
	g.arena.wreckage.targets=targets
	if only in ["","save"]:await saves()
	clear()
	print("All %.1f s"%((Time.get_ticks_msec()-began)*.001))
	errors=errors.slice(0,40)
	await done()

# ---- Pictures --------------------------------------------------------------
# Six moments of each attack in one row, at the camera of a real run.
func sheet():
	var out=OS.get_environment("QA_SHEET")
	DirAccess.make_dir_recursive_absolute(out)
	g.hud.visible=false
	g.blood=2
	g.reduced=OS.get_environment("QA_LOW")=="1"
	var dead=OS.get_environment("QA_ONLY")=="death"
	for id in ids():
		var phase=int(OS.get_environment("QA_PHASE")) if OS.has_environment("QA_PHASE") else 1
		var z
		if dead:
			clear()
			ground()
			prep(home)
			z=boss(id,home+Vector2(.4,-1.))
			face(z)
			g.damage(z,100000000,Vector2(.5,-.4).normalized(),false,false,"RIFLE")
		else:z=begin(id,phase)
		var a=z.get_meta("alpha_state")
		var image=Image.create(6*430,430,false,Image.FORMAT_RGB8)
		var step=.42 if dead else clampf((a.duration if a.has("sig") else 3.)/5.2,.5,.9)
		for shot in 6:
			var until=(shot*step+(.9 if not dead else .25))
			while (a.sig.now if a.has("sig") else z.get_meta("clock",0.))<until:
				z.set_meta("clock",(a.sig.now if a.has("sig") else z.get_meta("clock",0.))+STEP)
				if not dead:
					z.set_meta("ability",60.)
					beat([z],Vector2.ZERO)
				else:
					alpha.moves.tick(g,STEP)
					g.update_fallen(STEP)
				g.update_effects(STEP)
			g.player.visible=true
			prep(home)
			g.player.position=g.surface(home)
			var im=await frame()
			var c=g.screen(home.lerp(g.flat(z),.4),.6)
			var k=im.get_width()/g.get_viewport().get_visible_rect().size.x
			var w=int(im.get_height()*.8)
			im=im.get_region(Rect2i(clampi(int(c.x*k-w*.5),0,im.get_width()-w),clampi(int(c.y*k-w*.5),0,im.get_height()-w),w,w))
			im.resize(428,428)
			im.convert(Image.FORMAT_RGB8)
			image.blit_rect(im,Rect2i(0,0,428,428),Vector2i(shot*430,0))
		image.save_jpg("%s/%s%02d-%s.jpg"%[out,"end" if dead else "",id,Acts.OWN.get(id,"x")],.88)
		print("   sheet ",id)
