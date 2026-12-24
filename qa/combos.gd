extends "operation.gd"
# Every element with every form on every prototype gun, merges, reactions,
# underbarrel, grenade. With a window it also takes the pictures.
var c
var shown
# 0 everything, 1 and 2 half of the guns each, 3 the rest. See combos_*.gd.
var part=0
var front=Vector2.UP
var home=Vector2.ZERO
var placed=0
# Bare ground again, so a picture shows one thing only.
func scrub():
	for z in g.enemies+g.fallen:z.queue_free()
	g.enemies.clear()
	g.fallen.clear()
	g.sparks.clear()
	g.numbers.clear()
	for d in g.drops.duplicate():g.remove_drop(d)
	g.fx_field.fires.clear()
	g.fx_field.burning_debris.clear()
	g.fx_field.smoke.clear()
	g.pyro.reset()
	g.toast=0.
	g.message_time=0.

func shot(label):
	if not shown:return
	g.hud.visible=false
	await snap(label)
	g.hud.visible=true
	var file=ProjectSettings.globalize_path("res://../qa/p19-"+label+".png")
	var image=Image.load_from_file(file)
	var at=g.camera.unproject_position(g.surface(home+front*3.6,.8))
	image.get_region(Rect2i(Vector2i(at)-Vector2i(288,162),Vector2i(576,324))).save_png(file)

func pack(n=7,health=400.,gap=1.5,far=5.):
	scrub()
	c.sweep()
	g.player.position=g.surface(home)
	g.aim=front
	var p=home
	for i in n:
		var row=i/3
		var at=p+g.aim*(far+row*gap)+g.aim.orthogonal()*((i%3)-1)*gap*1.05
		if not g.op.threat.spawn(g,g.resolve(at,.4),0,false,0):continue
		var z=g.enemies[-1]
		z.health=health
		z.vitality=health
		z.position=g.surface(g.resolve(at,.4))
		z.visible=true
		z.airborne=0.
		z.set_meta("sleep",9.)
	placed=g.enemies.size()
	check(g.enemies.size()>=mini(n,5),"only %d bodies"%g.enemies.size())

func hold(z,on=true):z.cooldown=9. if on else 0.

func step(seconds,draw=false):
	for i in int(seconds*60):
		for z in g.enemies:z.cooldown=9.
		g.player.health=120.
		g.tick(1./60.)
		if draw:await process_frame

func shots(n,wait=.3):
	for i in n:
		g.ammo[g.gun]=g.CAPACITY[g.gun]
		g.reload_time=0.
		g.shot_time=0.
		g.aim=front
		g.shoot()
		await step(wait,shown)

func arm(gun,e=-1,f=-1,shell=-1):
	c.core=e
	c.form=f
	c.shells.clear()
	if shell>=0:c.shells[gun]=shell
	if gun:g.primary=gun
	g.switch_gun(gun)
	g.player.equip(g.gun,g.parts)

func hurt():
	var n=placed
	for z in g.enemies:n-=int(z.health>=z.vitality)
	return n

# Turn where the ground is open.
func clearing():
	var p=g.flat(g.player)
	var best=0.
	for i in 32:
		var d=Vector2.from_angle(TAU*i/32.)
		var reach=minf(g.shot_limit(p,d,14.),minf(g.shot_limit(p,d.rotated(.3),14.),g.shot_limit(p,d.rotated(-.3),14.)))+.5*d.dot(Vector2(0,-1))
		if reach>best:
			best=reach
			front=d
	home=p
	g.aim=front
	g.player.rotation.y=atan2(g.aim.x,g.aim.y)

func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.language=1
	g.mobile=false
	g.chosen_seed=4422
	shown=DisplayServer.get_name()!="headless"
	g.choice("hq")
	g.choice("practice_build")
	c=g.mix
	check(g.state=="drill","practice access")
	await snap("combo-desk")
	for a in ["testmixgun","testmixshell","testmixunder","testmixnade","testmix_1_1"]:g.choice(a)
	check(g.state=="drill" and c.core==1 and c.form==1 and c.under==1 and c.nade==0 and c.shells.size()==1,"table choices")
	await snap("combo-desk2")
	g.choice("testmix_1_1")
	check(c.core==-1 and c.form==-1,"tap again clears")
	g.choice("return")
	check(g.state=="play","leave the table")
	c.under=0
	c.nade=-1
	clearing()
	var only=OS.get_environment("QA_COMBO")
	for gun in ([] if part==3 else (c.GUNS if part==0 else c.GUNS.slice(4*part-4,4*part))):
		for e in 4:
			for f in 5:
				if only and only!="%d%d"%[e,f]:continue
				if shown and gun!=[4,18,10,9,0][f]:continue
				arm(gun,e,f)
				pack()
				c.stats.clear()
				if shown:
					await step(.2,true)
					await shots(1,.05)
					await step([.12,.12,.3,.08,.05][f] if e==1 else [.32,.42,.4,.2,.18][f],true)
					await shot("combo-%d%d"%[e,f])
					await step(.4,true)
				else:await shots(4 if g.RATE[gun]<.3 else 2,.45)
				var tag="%s %s %s"%[c.TITLES[gun][0],c.ELEMENTS[e][0],c.FORMS[f][0]]
				check(hurt()>=(2 if f!=4 or shown else 1) and (f==0 or c.stats.get(c.form_key(e,f),0)>0 or shown),tag+" weak %d %s"%[hurt(),c.stats])
				if f==0:check(c.stats.get("hop",0)>0,tag+" no hop")
	if not only and part in [0,3]:
		for gun in c.GUNS:
			for shell in c.GUNS:
				if gun==shell or shown and not [gun,shell] in [[4,20],[9,21],[0,16],[4,16]]:continue
				arm(gun,-1,-1,shell)
				pack()
				await shots(2,.12 if shown else .7)
				if shown:
					await shot("merge-%d-%d"%[gun,shell])
					await step(1.,true)
				check(hurt()>0,"merge %d %d"%[gun,shell])
				check(c.shots.size()<20,"shots pile up")
		# Two elements answer each other once, then rest.
		for pair in [[0,1],[0,2],[0,3],[1,2],[1,3],[2,3]]:
			arm(0)
			pack(5,900.)
			c.stats.clear()
			c.seen.clear()
			var z=g.enemies[0]
			c.touch(g,z,pair[1],false,Vector2.ZERO)
			c.touch(g,z,pair[0],false,Vector2.ZERO)
			await step(.24 if shown else .12,shown)
			var key="react%d"%(pair[0]*4+pair[1])
			check(c.stats.get(key,0)==1,key)
			await shot(key)
			if not shown:
				for i in 3:
					c.touch(g,z,pair[1],false,Vector2.ZERO)
					c.touch(g,z,pair[0],false,Vector2.ZERO)
				await step(.2)
				check(c.stats.get(key,0)==1,key+" does not rest")
		# The arc rifle with a second coil.
		arm(18,1,1)
		check(c.elements(18)==[[1,true]] and "SIÊU" in c.title(g),"super element")
		arm(18,0,3)
		check(c.elements(18).size()==2,"two elements")
		for u in 5:
			arm(4,2 if u else -1,-1)
			c.under=u
			c.bay=0.
			pack(3,900.,1.2,1.4)
			c.stats.clear()
			await step(.12,shown)
			await shot("under-%d"%u)
			await step(.3)
			check(c.stats.get("under%d"%u,0)>0 and (u==0 or hurt()>0),"underbarrel %d"%u)
		c.under=0
		for k in range(-1,9):
			arm(0)
			c.nade=k
			c.ready=0.
			c.stock=1
			pack(7,900.)
			c.stats.clear()
			g.aim=front
			g.choice("throw")
			await step(.62,shown)
			if shown and k in [-1,1,3]:await shot("nade-%d"%k)
			await step(.8)
			check(c.stats.get("grenade",0)>=1 and hurt()>1,"grenade %d"%k)
			g.choice("throw")
			check(c.lobs.is_empty() and c.ready>0.,"grenade regrows")
		await step(1.)
	# A crowd under the fastest gun stays inside its limits.
	if not shown and not only and part in [0,3]:
		var most=0
		var worst=0
		for f in 5:
			arm(9,f%4,f)
			pack(16,5000.,1.1,4.)
			for i in 40:
				g.ammo[9]=96
				g.shot_time=0.
				g.aim=front
				g.shoot()
				var t=Time.get_ticks_usec()
				for j in 6:c.tick(g,1./60.)
				worst=maxi(worst,(Time.get_ticks_usec()-t)/6)
				most=maxi(most,c.shots.size())
		print("shots ",most,"  worst tick ",worst," us")
		check(most<=c.SHOTS and c.pools.size()<=18,"limits")
	if shown and part==1:
		# Close to the gun.
		scrub()
		var view=Camera3D.new()
		g.level.add_child(view)
		view.fov=22
		g.hud.visible=false
		for row in [[0,0,0,1,-1],[4,1,1,2,-1],[9,2,2,3,-1],[10,3,3,4,-1],[4,0,4,4,20],[18,1,3,1,-1]]:
			arm(row[0],row[1],row[2],row[4])
			c.under=row[3]
			g.player.rotation.y=.5
			g.aim=Vector2(1,0)
			await step(.8,true)
			var w=g.player.weapon.global_transform
			var at=w*Vector3(0,0,.55)
			view.look_at_from_position(at+w.basis.x.normalized()*2.5+Vector3.UP*1.6+w.basis.z.normalized()*.9,at)
			view.make_current()
			await snap("dress-%d"%row[0] if row[4]<0 else "dress-merge")
			g.camera.make_current()
		g.hud.visible=true
		view.queue_free()
		c.under=0
	c.core=1
	g.op.panel(g,"drill")
	g.choice("testexit")
	check(c.core==-1 and c.pools.is_empty() and not c.mine(g),"leaves no trace")
	await done()
