extends "combos.gd"
# What every class does with the gun combination, one check each. calling.gd
func deploy(job):
	g.menu()
	g.expedition_saved={}
	g.job=job
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	c=g.mix
	g.expedition.horde.cooldown=999.
	g.bag.s.plan=[]
	clearing()
	await process_frame

func grown(key):return c.stats.get(key,0)

func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.account.classes=range(16)
	g.chosen_seed=4422
	shown=false
	var k=c
	for job in 16:
		await deploy(job)
		check(g.op.build.job==job and g.bag.on,"deploy %d"%job)
		k=c.calling
		check(k.WAY[job][0].length()>10 and k.WAY[job][1].length()>10,"sentence %d"%job)
		arm(1,1)
		pack(7,900.)
		var z=g.enemies[0]
		match job:
			0:
				g.switch_gun(0)
				check(k.reaction(g)==1.5,"fresh gun")
				await step(3.2)
				check(k.reaction(g)==1.,"fresh gun ends")
			1,3:
				g.op.team.add(g,job-1,0,home+Vector2(1,0),30.,"class")
				var u=g.op.team.units.back()
				c.marks.clear()
				k.ally(g,u,z,front)
				check(c.marks.has(z.get_instance_id()) and c.marks[z.get_instance_id()].t[1]>0.,"shared element %d"%job)
			2:
				g.op.team.add(g,1,0,home+Vector2(1,0),30.,"class")
				for f in 5:
					arm(1,-1,f)
					pack(7,900.)
					var u=g.op.team.units.back()
					u.erase("kin")
					k.ally(g,u,g.enemies[0],front)
					await step(.4)
					check(hurt()>0,"drone shape %d"%f)
			4:
				pack(7,900.,1.,1.2)
				g.hurt=0.
				g.dash_time=0.
				g.injure(10,"INFECTED")
				await step(.3)
				check(hurt()>0,"counter burst")
			5:
				g.bag.s.fit.core=[0,1]
				g.bag.apply(g)
				check(is_equal_approx(c.pot[0],1.25),"living rank")
				g.bag.s.fit.core=[4,1]
				g.bag.apply(g)
				check(is_equal_approx(c.pot[0],1.),"plain rank")
			6:
				arm(8,0,3)
				pack(7,900.)
				await shots(1,.4)
				check(grown(c.form_key(0,3))==2,"twice %d"%grown(c.form_key(0,3)))
				for u in g.enemies:u.health-=5.
				c.stats.clear()
				await shots(1,.4)
				check(grown(c.form_key(0,3))==1,"once")
			7:check(k.grenade(g)==1,"grenade element")
			8:
				g.player.health=50.
				c.react(g,z,1,false)
				check(g.player.health>51.,"healing reaction")
			9:
				g.player.health=12.
				check(c.heat(g,1)>1.4,"rage element")
				g.player.health=g.max_health()
				check(c.heat(g,1)==1.,"calm element")
			10:
				z.burning=2.
				check(k.mark(g,z)==0,"mark")
				g.op.team.add(g,3,0,home+Vector2(1,0),30.,"raised")
				var u=g.op.team.units.back()
				u["el"]=2
				k.ally(g,u,z,front)
				check(z.frozen>0.,"risen element")
			11:
				c.react(g,z,1,false)
				check(c.pools.size()>0,"pool left")
			12:
				pack(7,900.,1.,.9)
				g.dash_time=.2
				g.dash_dir=front
				k.tick(g,.02)
				check(hurt()>0,"dash passes it on")
			13:
				arm(1,1,1)
				pack(12,900.,1.2)
				c.spread(g,g.enemies[0],1,false,10.,1.)
				var far=hurt()
				k.wild=-1
				g.op.build.job=0
				pack(12,900.,1.2)
				c.spread(g,g.enemies[0],1,false,10.,1.)
				check(far==hurt()+1,"one more %d %d"%[far,hurt()])
			14:
				g.bag.enter(g)
				check(g.bag.s.plan.size()==2,"one more part")
			15:
				var was=k.wild
				k.reloaded(g)
				check(k.wild!=was and k.wild>=0 and c.elements(1).size()>=1,"new element")
				arm(0)
				check(c.elements(0)[0][0]==k.wild and c.mine(g),"wild pistol")
	print("PASS []" if errors.is_empty() else "FAIL "+str(errors))
	quit(int(not errors.is_empty()))
