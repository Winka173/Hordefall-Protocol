extends "operation.gd"
# The bag: start with a pistol, parts and doubles, tray, scrap, merging,
# upgrades, cards, carriers, the alpha's gift, saving and an older save.
var b
func start(seed_value=4242):
	g.chosen_seed=seed_value
	g.choice("hq")
	g.choice("forward")
	g.choice("deploy")
	g.choice("skip")
	b=g.bag
	g.op.director.withdraw(g)

func wipe():
	for z in g.enemies.duplicate():z.queue_free()
	g.enemies.clear()

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=false
	start()
	check(b.on and g.gun==0 and g.primary==0 and b.s.guns.is_empty(),"pistol only")
	check(g.parts.is_empty() and g.drops.is_empty(),"clean ground")
	var o=g.op
	check(o.taught(g,1) and not o.taught(g,1,true) and o.taught(g,0,true),"first run opens step by step")
	g.account.wins=1
	check(o.taught(g,2,true),"a winner has everything")
	g.account.wins=0
	# One place with guns, taking one closes the others.
	# The first ones turn up after a while.
	check(b.s.late and not b.s.ground.any(func(r):return r.kind=="gun"),"guns too early")
	g.expedition.explored=b.LATE
	b.tick(g,.016)
	var guns=b.s.ground.filter(func(r):return r.kind=="gun")
	check(guns.size() in [2,3] and guns.any(func(r):return r.id==g.op.build.START[g.op.s.job]),"gun place")
	check(guns.all(func(r):return g.resolve(r.pos,.35).distance_to(r.pos)<.05),"guns reachable")
	g.player.position=g.surface(guns[0].pos)
	wipe()
	g.tick(.016)
	check(g.story.near and g.story.near.kind=="bag","gun prompt %s %s"%[g.story.near,b.s.ground])
	g.interact()
	check(b.s.guns.size()==1 and g.gun==b.s.guns[0].id and not b.s.ground.any(func(r):return r.kind=="gun"),"one of three")
	g.switch_gun()
	check(g.gun==0,"to pistol")
	g.switch_gun()
	check(g.gun==g.primary and g.gun>0,"back to gun")
	# Slots, doubles, hold, tray.
	b.gain(g,0)
	check(b.fitted("core")==[0,1] and g.mix.core==0 and g.mix.mine(g),"auto fit")
	b.gain(g,0)
	check(b.fitted("core")==[0,1] and b.s.hold==[[0,1]],"region 1 does not fuse")
	g.room=2
	b.gain(g,0)
	check(b.fitted("core")==[0,2] and g.mix.pot[0]==1.25,"fused")
	for id in [8,18,23,26,27,1,24]:b.gain(g,id)
	check(b.s.hold.size()==b.hold_cap() and b.s.tray.size()==1,"tray %d %d"%[b.s.hold.size(),b.s.tray.size()])
	var at=b.s.hold.find([1,1])
	if at<0:
		b.toss(g,0)
		b.stow(g,b.s.tray.find_custom(func(r):return r.id==1))
		at=b.s.hold.find([1,1])
	check(b.place(g,"nade",at) and g.mix.nade==1,"grenade slot")
	check(not b.place(g,"form",0) or b.ITEMS[b.fitted("form")[0]][0]=="form","wrong slot refused")
	check(b.strip(g,"under") and g.mix.under==0,"strip")
	# Scrap and lock.
	b.s.tray.clear()
	b.s.tray.append({"kind":"item","id":9,"rank":1,"lock":true})
	b.s.tray.append({"kind":"item","id":8,"rank":2,"lock":false})
	b.s.tray.append({"kind":"gear","id":0,"rank":2,"lock":false})
	var had=g.scrap
	check(b.scrap_all(g)==12 and g.scrap==had+12 and b.s.tray.size()==1 and b.leave_check().size()==1,"scrap all")
	b.lock(0)
	# Gear and packs.
	b.wear(g,2,3)
	check(b.s.pack==3 and b.gun_cap()==3 and b.grenades(g)==2,"pack")
	b.wear(g,0,2)
	b.wear(g,0,3)
	check(g.op.build.s.gear[1]==3 and b.s.tray.any(func(r):return r.kind=="gear" and r.id==0 and r.rank==2),"vest swap")
	b.take_gun(g,20,2)
	b.take_gun(g,4,1)
	check(b.s.guns.size()==3 and g.gun==4,"three guns")
	b.take_gun(g,10,3)
	check(b.s.guns.size()==3 and b.s.tray.any(func(r):return r.kind=="gun" and r.id==4),"gun into tray")
	var order=[]
	for i in 4:
		order.append(g.gun)
		g.switch_gun()
	check(order.size()==4 and 0 in order and g.gun==order[0],"ring "+str(order))
	# Merge: the shotgun body with a bow inside.
	var body=b.s.guns.find_custom(func(r):return r.id==10)
	var eaten=b.guns_all().filter(func(r):return r[2]==20)[0]
	check(b.merge(g,body,eaten) and g.mix.shells.get(10)==20 and g.gun==10 and b.s.guns.size()==2,"merge")
	check(not b.merge(g,b.s.guns.find_custom(func(r):return r.id==10),b.guns_all()[-1]),"merge once")
	# Upgrades stop at rare.
	g.scrap=500
	var tier=b.gun_row(g).tier
	while b.price(g,"gun")>0:b.buy(g,"gun")
	check(b.gun_row(g).tier==3 and tier<=3,"gun to rare")
	while b.price(g,"boots")>0:b.buy(g,"boots")
	check(g.op.build.s.gear[2]==3 and b.price(g,"pack")<0,"boots, no gold for sale")
	g.player.health=40.
	check(b.buy(g,"heal") and g.player.health>80.,"heal")
	# Cards.
	b.s.due=2
	var rows=b.cards(g)
	check(rows.size()==3 and rows[0].size()==5,"three cards")
	check(b.cards(g)==rows,"same offer")
	b.pick(g,1)
	check(b.s.due==1 and b.s.cards.size()==1 and g.op.build.perk(b.s.cards[0])==1,"card kept")
	# The carrier shows, holds more and always drops it.
	b.s.plan=[["time",0.,2]]
	wipe()
	g.op.threat.spawn(g,g.resolve(g.flat(g.player)+Vector2(6,0),.4),0,false,0)
	var z=g.enemies.back()
	check(z.has_meta("carry") and b.s.plan.is_empty(),"carrier")
	var ground=b.s.ground.size()
	g.damage(z,9999,Vector2.UP)
	check(b.s.ground.size()==ground+1 and b.s.ground.back().id==2,"carried part")
	# Ordinary bodies never leave parts.
	b.s.ground.clear()
	for i in 60:
		if not g.op.threat.spawn(g,g.resolve(g.flat(g.player)+Vector2(6,i%5),.4),0,false,0):continue
		g.damage(g.enemies.back(),9999,Vector2.UP)
	check(b.s.ground.all(func(r):return r.kind in ["med","scrap"]) and b.s.ground.size()<=14,"plain drops %d"%b.s.ground.size())
	# Close things fly to the player. Med bag works by itself.
	b.spill(g,g.flat(g.player)+Vector2(2.4,0),"scrap",0,4)
	had=g.scrap
	for i in 60:g.tick(.016)
	check(g.scrap>=had+4,"magnet")
	b.s.pack=2
	b.s.med=1
	g.player.health=20.
	g.tick(.016)
	check(b.s.med==0 and g.player.health>50.,"med bag")
	# Every alpha gives. Region 1 the missing shape, later gold.
	g.room=0
	b.s.fit.form=null
	b.s.hold.clear()
	b.s.ground.clear()
	b.alpha(g,g.flat(g.player)+Vector2(9,0))
	check(b.s.ground.any(func(r):return r.kind=="item" and r.id in [9,11]),"first alpha")
	g.room=1
	b.s.ground.clear()
	b.alpha(g,g.flat(g.player)+Vector2(9,0))
	check(b.s.ground.any(func(r):return r.kind=="item" and r.id>=30),"gold")
	# Everything survives a save.
	g.room=0
	wipe()
	g.op.threat.spawn(g,g.resolve(g.flat(g.player)+Vector2(6,0),.4),0,false,0)
	b.bear(g,g.enemies.back(),11)
	var was=b.s.duplicate(true)
	resume()
	await process_frame
	b=g.bag
	check(b.s==was,"saved bag")
	check(b.nodes.size()==b.s.ground.size() and g.mix.shells.get(10)==20,"ground back")
	check(g.enemies.any(func(e):return e.has_meta("carry")),"carrier back")
	# A run from before the bag.
	var data=g.expedition_saved
	data.protocol.s.erase("bag")
	data.primary=9
	data.parts=[11,7,0]
	data.ranks=[2,1,1]
	data.protocol.skills.loot[0]=4
	g.menu()
	g.choice("hq")
	b=g.bag
	check(b.s.guns.size()==1 and b.s.guns[0].id==9 and b.fitted("core")==[1,2] and b.fitted("form")==[8,1] and b.fitted("grip")==[17,1],"old run")
	# Every gun shoots with every shape and with a second and living part.
	b.s.hold.clear()
	g.player.health=120.
	for gun in g.GUNS.size():
		for fit in [[0,9,21],[30,32,35],[31,33,34],[5,14,24]]:
			b.s.guns=[{"id":gun,"tier":1,"shell":-1 if fit[0]!=5 or gun==0 else (gun%32)+1 if gun%32+1!=gun else 1}] if gun else []
			b.s.fit={"core":[fit[0],1],"form":[fit[1],1],"grip":[fit[2],1],"under":[26+gun%4,1],"nade":null}
			g.primary=gun
			g.gun=gun
			b.apply(g)
			wipe()
			g.mix.sweep()
			for i in 4:g.op.threat.spawn(g,g.resolve(g.flat(g.player)+g.aim*(3.+i),.4),0,false,0)
			g.ammo[gun]=2
			g.hurt=9.
			g.shot_time=0.
			g.state="play"
			g.shoot()
			for i in 12:g.tick(.03)
	b.s.fit.grip=[17,1]
	b.s.guns=[{"id":9,"tier":1,"shell":-1}]
	g.gun=0
	g.primary=9
	b.apply(g)
	g.mix.stats.clear()
	for i in 80:
		g.hurt=9.
		if g.enemies.size()<4:g.op.threat.spawn(g,g.resolve(g.flat(g.player)+g.aim*4.,.4),0,false,0)
		g.tick(.03)
	check(g.mix.stats.get("arm",0)>2,"spare arm")
	done()
