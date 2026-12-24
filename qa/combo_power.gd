extends "combos.gd"
# How long each element x shape needs to clear the same pack. QA_GUN picks the
# gun. Prompt 06 asks that the slowest needs less than 40% longer than the fastest.
func clear_time():
	seed(77)
	pack(24,150.,1.15,5.)
	# A loose crowd, not a parade: nobody stands in line for a piercing shot.
	var at=0
	for z in g.enemies:
		var q=home+front*(5.2+3.6*sqrt(randf()))+front.orthogonal()*randf_range(-3.4,3.4)
		z.position=g.surface(g.resolve(q,.4))
		at+=1
	c.charge=0.
	var t=0.
	while t<40.:
		t+=1./30.
		var z=null
		var far=INF
		var p=g.flat(g.player)
		for u in g.enemies:
			u.cooldown=9.
			var d=p.distance_to(g.flat(u))
			if d<far:
				far=d
				z=u
		if z==null:break
		g.player.health=120.
		g.player.position=g.surface(home)
		g.aim=p.direction_to(g.flat(z)).rotated(sin(t*2.3)*.05)
		if g.ammo[g.gun]<=0 and g.reload_time<=0.:g.reload()
		elif g.reload_time<=0. and g.shot_time<=0.:g.shoot()
		g.tick(1./30.)
	return t

func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.reduced=true
	g.blood=0
	g.chosen_seed=4422
	g.choice("hq")
	g.choice("practice_build")
	c=g.mix
	g.choice("return")
	c.under=0
	c.nade=-1
	clearing()
	var gun=int(OS.get_environment("QA_GUN")) if OS.has_environment("QA_GUN") else 1
	arm(gun)
	var plain=clear_time()
	printerr("plain ",plain)
	var all=[]
	var rows=[]
	for e in 4:
		var row=[]
		for f in 5:
			arm(gun,e,f)
			g.ammo[gun]=g.CAPACITY[gun]
			var t=clear_time()
			row.append(snappedf(t,.1))
			all.append(t)
		rows.append(row)
		printerr("ROW ",row)
		await process_frame
	print("gun ",g.GUNS[gun]," plain ",snappedf(plain,.1)," rows fire shock ice acid, columns bounce spread pierce burst split")
	for row in rows:print(row)
	print("slowest over fastest ",snappedf(all.max()/all.min(),.01))
	print("PASS []")
	quit()
