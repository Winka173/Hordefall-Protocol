extends "combo_power.gd"
# The twelve secret recipes of game/recipes.gd and the two new pieces under the
# barrel. Headless it checks that each one starts, ends and stays in its limits.
# With a window it takes two pictures of each. QA_POWER=1 prints how long a pack
# of 24 lasts with and without the recipe instead.
var book

func volley(n,wait=.12):
	for i in n:
		# The last round of six is the one that melts the ground.
		g.ammo[g.gun]=1 if g.gun in [5,27] else g.CAPACITY[g.gun]
		g.reload_time=0.
		g.shot_time=0.
		g.aim=front
		g.shoot()
		await step(wait,shown)

func fresh(gun,e,f):
	arm(gun,e,f)
	c.secret.forget()
	c.charge=0.
	c.stats.clear()

func one(i):
	var row=book.LIST[i]
	for gun in row[book.GUNS]:
		var tag="%s %s"%[book.NAMES[i][0],g.GUNS[gun]]
		fresh(gun,row[book.EL],row[book.SHAPE])
		check(c.secret.made(c,g)==i,tag+" not matched")
		check(not c.title(g) in book.NAMES[i],tag+" named too early")
		pack(8,900.,1.5,4.2)
		await step(.1,shown)
		await volley(6)
		if shown and gun==row[book.GUNS][0]:
			await shot("recipe-%d-a"%i)
			await step(.5,true)
			await shot("recipe-%d-b"%i)
		check(c.stats.get("recipe%d"%i,0)>=1,tag+" never starts %s"%c.stats)
		check(c.secret.known.has(i) and c.title(g)==book.NAMES[i][1],tag+" gets no name")
		check(hurt()>0,tag+" hurts nobody")
		check(c.secret.things.size()<=row[book.MOST],tag+" too many at once")
		check(is_instance_valid(c.look.hung) and c.look.fitted[-1]==i,tag+" gun looks the same")
		await step(row[book.LIFE]+2.5)
		check(c.secret.things.is_empty(),tag+" never ends")
		check(c.pools.size()<=18 and c.shots.size()<=c.SHOTS,tag+" limits")
		for z in g.enemies:check(absf(z.position.y-g.arena.terrain.height(g.flat(z)))<.6,tag+" leaves a body in the air")
		await process_frame

func pieces():
	for u in [book.ZAPPER,book.GLOVE]:
		arm(4)
		c.under=u
		c.bay=0.
		pack(3,900.,1.2,1.4)
		c.stats.clear()
		await step(.12,shown)
		await shot("under-%d"%u)
		await step(.3)
		check(c.stats.get("under%d"%u,0)>0 and hurt()>0,"underbarrel %d"%u)
	c.under=0
	var bag=g.bag
	check(bag.ITEMS[36][1]==book.ZAPPER and bag.ITEMS[37][1]==book.GLOVE and bag.ITEMS[36][2]<2 and bag.ITEMS[37][2]<2,"item rows")
	# Two recipes ask for a living part, in a real run only.
	bag.s=bag.blank()
	bag.on=true
	check(not c.secret.has(g,"lung") and not c.secret.has(g,"tendon"),"parts asked for")
	bag.s.fit.grip=[18,1]
	bag.s.fit.form=[8,1]
	check(bag.ITEMS[18][1]=="lung" and c.secret.has(g,"lung") and c.secret.has(g,"tendon"),"parts found")
	bag.s.fit.form=[13,1]
	check(not c.secret.has(g,"tendon"),"rubber is no tendon")
	bag.on=false
	bag.s={}

func tables():
	var taken={}
	for i in book.LIST.size():
		var row=book.LIST[i]
		check(c.secret.has_method(row[book.HOW]) and c.secret.has_method("go_"+row[book.HOW]),"functions of %d"%i)
		check(book.NAMES[i].size()==4 and book.NAMES[i].all(func(t):return t.length()>3),"words of %d"%i)
		for gun in row[book.GUNS]:
			var key=[gun,row[book.EL],row[book.SHAPE]]
			check(not taken.has(key),"two recipes on %s"%str(key))
			taken[key]=true
	arm(0,2,3)
	check(c.secret.made(c,g)==-1,"a plain pair is no recipe")
	arm(3,-1,-1)
	check(c.secret.made(c,g)==-1,"no shape, no recipe")

# How long the pack lasts with the recipe and with the ordinary pair alone.
func power():
	for i in book.LIST.size():
		var row=book.LIST[i]
		var gun=row[book.GUNS][0]
		var times=[]
		for on in [false,true]:
			fresh(gun,row[book.EL],row[book.SHAPE])
			g.ammo[gun]=g.CAPACITY[gun]
			# A rest that never ends switches the recipe off.
			if not on:c.secret.rest.fill(9999.)
			times.append(clear_time())
		print("%-16s %-14s plain %.1f  recipe %.1f  ratio %.2f"%[book.NAMES[i][0],g.GUNS[gun],times[0],times[1],times[1]/times[0]])
		await process_frame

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
	book=c.secret.get_script()
	g.choice("return")
	c.under=0
	c.nade=-1
	clearing()
	if OS.get_environment("QA_POWER"):
		await power()
	else:
		tables()
		var only=OS.get_environment("QA_RECIPE")
		for i in book.LIST.size():if not only or only==str(i):await one(i)
		if not only:await pieces()
	g.op.panel(g,"drill")
	g.choice("testexit")
	check(c.secret.things.is_empty(),"leaves no trace")
	await done()
