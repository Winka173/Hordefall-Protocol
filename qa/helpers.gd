extends "allies.gd"
# The nine machines that come because something is wrong: each has to appear by
# the rule of the game (variety.gd), stay for a while and do its work. Then the
# two sides of every class: what the cards say and what the great skill does.
# With a window it also takes qa/allies-helpers.png and the pages with the signs.
const V=preload("res://variety.gd")
const Crest=preload("res://crest.gd")
var b
var frames=[]
var shown=false
var note=[]

func deploy(job):
	if g.state!="menu":g.menu()
	g.expedition_saved={}
	g.job=job
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	t=g.op.team
	b=g.op.build
	g.expedition.horde.cooldown=999.
	g.bag.s.plan=[]
	g.op.weather.sight=1.
	p=g.flat(g.player)
	calm()

func calm():
	wipe()
	squad([])
	g.dark_time=0.
	g.hurt=0.
	g.player.health=g.max_health()
	g.player.position=g.surface(p)
	t.bare=-1.
	t.plates=g.armor
	b.s.cool=0.
	b.s.active=0.

func rows(family):return t.units.filter(func(u):return u.family==family).map(func(u):return u.id)
func unit(family,id):
	for u in t.units:if u.family==family and u.id==id:return u
	return null

# Real frames of the game. Nobody new walks in and nobody bites.
func play(seconds,until=null):
	for i in int(seconds*30):
		for z in g.enemies:z.cooldown=9.
		g.op.s.cool=9.
		g.expedition.horde.cooldown=999.
		g.tick(1./30.)
		if shown:await process_frame
		elif i%30==0:await process_frame
		if until and until.call():return true
	return false

func ring(n,r):
	for i in n:
		one(0,Vector2.from_angle(i*TAU/n+.2)*(r+.4*(i%2)))
		g.enemies.back().set_meta("ability",99.)

func shoot_page(label):
	if not shown:return
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/allies-"+label+".png"))

func frame(u):
	if not shown or not u:return
	g.toast=0.
	g.message_time=0.
	g.hud.visible=false
	await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	g.hud.visible=true
	var at=Vector2i(g.camera.unproject_position(u.node.position+Vector3.UP))*image.get_width()/maxi(1,int(root.get_visible_rect().size.x))
	var size=Vector2i(480,340)
	var corner=(at-size/2).clamp(Vector2i.ZERO,image.get_size()-size)
	frames.append(image.get_region(Rect2i(corner,size)))

func sheet():
	if not frames:return
	var out=Image.create(480*3,340*ceili(frames.size()/3.),false,frames[0].get_format())
	for i in frames.size():out.blit_rect(frames[i],Rect2i(0,0,480,340),Vector2i(i%3*480,i/3*340))
	out.save_png(ProjectSettings.globalize_path("res://../qa/allies-helpers.png"))

func turrets():
	deploy(1)
	b.s.perk={}
	b.s.ultimate=false
	# All is well: the gun decides.
	g.mix.core=0
	b.activate(g)
	check(rows(0)==[4],"turret of a burning gun "+str(rows(0)))
	calm()
	g.player.health=g.max_health()*.3
	b.activate(g)
	check(rows(0)==[V.MEDIC],"medic turret "+str(rows(0)))
	var had=g.player.health
	await play(2.,func():return g.player.health>=had+3.9)
	check(g.player.health>=had+3.9,"medic turret does not heal")
	await frame(unit(0,V.MEDIC))
	# With two to a call the second one still follows the gun.
	calm()
	b.s.perk={"extra":1}
	g.player.health=g.max_health()*.3
	b.activate(g)
	check(rows(0)==[V.MEDIC,4],"two turrets "+str(rows(0)))
	b.s.perk={}
	calm()
	g.armor=1
	await play(.1)
	g.armor=0
	await play(.1)
	b.activate(g)
	check(rows(0)==[V.SHIELD],"bastion "+str(rows(0)))
	await play(1.5,func():return g.armor>0)
	check(g.armor==1,"bastion gives no plate")
	await play(.15)
	await frame(unit(0,V.SHIELD))
	calm()
	squad([[0,0,Vector2(2,-1)],[2,0,Vector2(-1.5,-1.5)]])
	for u in t.units:u.hp=u.maxhp/3
	g.armor=0
	b.activate(g)
	check(V.REPAIR in rows(0),"repair turret "+str(rows(0)))
	var hp=t.units.slice(0,2).map(func(u):return u.hp)
	await play(1.6,func():return t.units[0].hp>hp[0] and t.units[1].hp>hp[1])
	check(t.units[0].hp>hp[0] and t.units[1].hp>hp[1],"repair turret repairs nothing")
	await play(.15)
	await frame(unit(0,V.REPAIR))
	calm()
	ring(6,2.)
	b.activate(g)
	check(rows(0)==[V.PUSH],"horn turret "+str(rows(0)))
	var before=g.enemies.map(func(z):return at(z).distance_to(at(t.units[0].node)))
	var row=g.enemies.duplicate()
	await play(1.3,func():return t.units[0].support>2.)
	await play(.5)
	await frame(unit(0,V.PUSH))
	# Those close by have to go, also the one that was biting the turret. One
	# further out may stand behind the wreck.
	for i in row.size():
		if before[i]<3.3:check(not is_instance_valid(row[i]) or row[i].health<=0 or at(row[i]).distance_to(at(t.units[0].node))>before[i]+.8,"horn left body %d at %.1f"%[i,before[i]])
	# The two sides of the great skill.
	calm()
	b.s.perk={"ally":1,"extra":1}
	b.s.ultimate=true
	b.activate(g)
	check(V.SHIELD in rows(0) and 4 in rows(0),"fortress side "+str(rows(0)))
	calm()
	b.s.perk={"shells":1,"siege":1}
	b.activate(g)
	check(3 in rows(0) and 4 in rows(0),"demolition side "+str(rows(0)))

func drones():
	deploy(2)
	b.s.perk={}
	g.mix.form=2
	var keep=func():
		calm()
		t.add(g,1,V.kind(g,1),p+Vector2(1,0),-1.,"class")
		t.mood=-1
		t.mood_since=-99.
	keep.call()
	check(rows(1)==[2],"drone of a piercing gun "+str(rows(1)))
	g.player.health=g.max_health()*.3
	await play(2.,func():return rows(1)==[V.MEDIC])
	check(rows(1)==[V.MEDIC],"medic drone "+str(rows(1)))
	var had=g.player.health
	await play(3.,func():return g.player.health>=had+3.9)
	check(g.player.health>=had+3.9,"medic drone does not heal")
	await play(.15)
	await frame(unit(1,V.MEDIC))
	# Health that swings around the limit must not turn the drone inside out.
	var turns=0
	var last=rows(1)
	for i in 24:
		g.player.health=g.max_health()*(.35 if i%2 else 1.)
		await play(1.)
		if rows(1)!=last:
			turns+=1
			last=rows(1)
	check(turns<=2,"drone flips %d times in 24 s"%turns)
	g.player.health=g.max_health()
	await play(20.,func():return rows(1)==[2])
	check(rows(1)==[2],"drone never returns to the gun "+str(rows(1)))
	keep.call()
	g.armor=1
	await play(.1)
	g.armor=0
	await play(2.5,func():return rows(1)==[V.SHIELD])
	check(rows(1)==[V.SHIELD],"shield drone "+str(rows(1)))
	await play(3.,func():return g.armor>0)
	check(g.armor==1,"shield drone gives no plate")
	await play(.15)
	await frame(unit(1,V.SHIELD))
	g.armor=0
	keep.call()
	squad([[1,2,Vector2(1,0)],[2,0,Vector2(-1.5,-1)],[2,3,Vector2(1.6,-1.6)]])
	for u in t.units.slice(1):u.hp=u.maxhp/3
	await play(2.,func():return V.REPAIR in rows(1))
	check(V.REPAIR in rows(1),"repair drone "+str(rows(1)))
	var sick=t.units.filter(func(u):return u.family==2)
	var hp=sick[0].hp+sick[1].hp
	await play(4.,func():return sick[0].hp+sick[1].hp>hp)
	check(sick[0].hp+sick[1].hp>hp,"repair drone repairs nothing")
	await play(.15)
	await frame(unit(1,V.REPAIR))
	keep.call()
	g.dark_time=60.
	var z=one(0,Vector2(5,-2))
	z.health=9999
	await play(2.,func():return rows(1)==[V.SCOUT])
	check(rows(1)==[V.SCOUT],"scout drone "+str(rows(1)))
	await play(4.,func():return z.get_meta("spotted",0.)>g.run_time_total)
	check(z.get_meta("spotted",0.)>g.run_time_total and g.op.s.scan>0.,"scout sees nothing")
	var marked=b.damage(g,z,false)
	z.remove_meta("spotted")
	check(is_equal_approx(marked-b.damage(g,z,false),.15),"mark is worth nothing")
	z.set_meta("spotted",g.run_time_total+3.)
	if shown:
		g.dark_time=0.
		t.mood_since=g.run_time_total
		await play(.4)
	await frame(unit(1,V.SCOUT))
	keep.call()
	ring(17,7.)
	for foe in g.enemies:foe.health=9999
	await play(2.,func():return V.CARRIER in rows(1))
	check(V.CARRIER in rows(1),"carrier drone "+str(rows(1)))
	await play(6.,func():return rows(1).count(12)>=1)
	check(rows(1).count(12)>=1,"carrier sends nobody "+str(rows(1)))
	await play(.6)
	await frame(unit(1,V.CARRIER))
	var most=0
	for i in 12:
		await play(.5)
		most=maxi(most,rows(1).count(12))
	check(most<=t.BROOD,"too many swarms %d"%most)
	# The great skill of either side.
	keep.call()
	b.s.perk={"ally":1,"duration":1}
	b.s.ultimate=true
	b.activate(g)
	check(V.CARRIER in rows(1) and rows(1).count(1)>=2,"swarm side "+str(rows(1)))
	calm()
	b.s.perk={"airframe":1,"module":1}
	b.activate(g)
	check(rows(1).count(2)>=2 and not V.CARRIER in rows(1),"heavy side "+str(rows(1)))

# Any class meets them: the radio drops the turret that is needed, and the
# specialists among the soldiers set it up.
func everyone():
	deploy(0)
	var s=g.op.s
	s.calls=1
	s.support=0
	s.cool=0.
	s.support_count=1
	g.player.health=g.max_health()*.3
	V.help(g)
	check(rows(0)==[V.MEDIC] and s.calls==0,"radio drop "+str(rows(0)))
	calm()
	t.soldier(g,12,p+Vector2(1,0),40.)
	g.player.health=g.max_health()*.3
	var u=t.units[0]
	u.support=0.
	t.tick(g,.03)
	check(rows(1)==[V.MEDIC],"pilot's drone "+str(rows(1)))
	# Shots in the colour of the gun, for those who share it.
	calm()
	g.mix.core=1
	for row in [[1,0,true],[3,2,true],[2,1,false],[0,0,false]]:
		b.job=row[0]
		var tint=g.mix.calling.tint(g,{"family":row[1]})
		check((tint==g.mix.look.TINT[1])==row[2],"tint of class %d"%row[0])
	g.mix.form=0
	b.job=2
	check(g.mix.calling.tint(g,{"family":1})!="","tint of the shape")
	b.job=0

func sides():
	for job in 16:
		b.job=job
		b.s.perk={}
		var n=[0,0]
		for row in g.bag.deck(g):
			var side=b.Identity.lean(b,row[0])
			if side>=0:n[side]+=1
		check(n.min()>=2,"class %d has cards %s"%[job,n])
		check(b.Identity.TEXT.has(job) and b.Identity.text(job,1,true)!="" and b.Identity.text(job,2,false)!="","words of class %d"%job)
		check(Crest.SIGN[job][0]!=Crest.SIGN[job][1],"signs of class %d"%job)
	# What the eight late forms do.
	b.s.ultimate=true
	var set_side=func(job,which):
		calm()
		b.job=job
		b.s.perk={}
		var i=0
		while b.Identity.tally(b)[which]<2:
			var key=b.Talents.key(job,which*6+i)
			if key!="synthesis":b.s.perk[key]=1
			i+=1
		b.s.active=5.
		check(b.Identity.side(b)==which,"side of class %d"%job)
	set_side.call(0,0)
	g.ammo[g.gun]=1
	b.Identity.killed(b,g,null)
	check(g.ammo[g.gun]==g.capacity(g.gun),"gun master")
	set_side.call(0,1)
	check(b.Identity.critical(b,g)==.25,"critical hunter")
	set_side.call(9,1)
	var fast=b.movement()
	b.s.active=0.
	check(is_equal_approx(fast-b.movement(),.25),"rampager")
	set_side.call(9,0)
	g.player.health=50.
	b.s.sip=0.
	b.Identity.hit(b,g,one(0,Vector2(4,0)),false)
	check(g.player.health>50.,"blood hunter")
	set_side.call(11,0)
	check(b.field_radius()==8.,"plague chemist")
	set_side.call(11,1)
	var z=one(0,Vector2(2,0))
	var hp=z.health
	b.Identity.pulse(b,g)
	check(z.health<hp,"elemental reactor")
	for which in 2:
		set_side.call(10,which)
		b.activate(g)
		var boss=unit(3,7)
		check(rows(3).size()==5 if which==0 else boss!=null and boss.get("armoured",false),"necromancer %d %s"%[which,rows(3)])
		set_side.call(14,which)
		b.s.supplied=-1
		var scrap=g.scrap
		b.activate(g)
		check(g.scrap-scrap>=15 if which==0 else rows(0).size()==1,"scavenger %d"%which)
		var shells=[]
		for job in [3,7]:
			set_side.call(job,which)
			for row in g.incidents:if is_instance_valid(row[2]):row[2].queue_free()
			g.incidents.clear()
			b.activate(g)
			shells.append(g.incidents.size())
		check(b.job==7 and (shells[0]>=6)==(which==1) and shells[1]>=12,"salvos %d %s"%[which,shells])
	g.incidents.clear()

func pages():
	calm()
	b.job=2
	b.s.perk={}
	b.s.ultimate=false
	var s=g.bag.s
	s.cards=[]
	g.room=1
	g.op.s.stage="paths"
	g.op.s.route=[7,16]
	g.op.panel(g,"paths")
	for row in [["swarm","airframe","el0"],["duration","module","regen"],["link","ally","dash"],["priority","cooldown","nade2"]]:
		s.due=1
		s.offer=row
		if s.cards.size()==3:
			for tongue in [0,1]:
				g.language=tongue
				await shoot_page("cards-"+["en","vi"][tongue])
		var keys=g.bag.cards(g).map(func(r):return r[0])
		check(keys.size()==3,"three cards "+str(keys))
		g.bag.pick(g,keys.find(row[0]))
	check(b.s.ultimate and b.Identity.tally(b)==[3,1] and b.Identity.side(b)==0,"tally "+str(b.Identity.tally(b)))
	check("branch.4" in g.account.codex,"side not in the collection")
	await shoot_page("bag")
	b.s.perk={"module":1}
	g.language=0
	await shoot_page("bag-en")
	g.op.s.stage=""
	g.state="play"
	g.tick(.02)
	b.s.cool=0.
	await shoot_page("button")

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	shown=DisplayServer.get_name()!="headless"
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.set_process_input(false)
	g.account.classes=range(16)
	await turrets()
	await drones()
	sheet()
	everyone()
	sides()
	await pages()
	print("Nine helpers, radio, tint, sides, pages")
	await done()
