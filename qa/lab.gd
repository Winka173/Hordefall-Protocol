extends "persistence.gd"

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.language=1
	g.chosen_seed=5247
	var a=g.account
	var lab=g.desk.Research
	a.samples=100
	g.choice("archive")
	g.choice("research")
	g.choice("tech_6")
	g.choice("tech_17")
	check(a.research.is_empty() and a.samples==100,"locked blueprint")
	for i in 6:g.choice("tech_"+str(i))
	g.choice("nextpage")
	for i in 4:g.op.discover(g,"item",i)
	for i in 2:g.op.discover(g,"map",i)
	await snap("lab")
	for i in 12:
		var key=lab.PROOF[i]
		for j in lab.NEED[i]:g.op.discover(g,key,j)
		g.choice("tech_"+str(6+i))
		g.choice("tech_"+str(6+i))
	check(a.research.size()==18 and a.samples==34,"purchase and duplicate")
	for j in 16:
		a.mastery[j]=580
		check(lab.zones(a,j)==58 and lab.FIELD[j] in lab.options(a,j,true) and lab.Archive.ALT[j] in lab.options(a,j,false),"mastery "+str(j))
	g.choice("return")
	g.choice("return")
	g.choice("hq")
	g.choice("utility")
	for k in 20:
		g.choice("loadout")
		if g.desk.weapon==30:break
	await snap("gear")
	g.choice("deploy")
	g.choice("skip")
	check(g.gun==0 and g.primary==0,"the run starts with a pistol")
	g.tick(.02)
	var p=g.flat(g.player)
	g.lob(p,p+Vector2(2.,-1.),99,.8,"MORTAR")
	g.op.s.boss_adds=3
	g.op.threat.alpha.nest(g,p+Vector2(3.,-1.),false)
	await disk()
	check(g.account.research.size()==18 and g.primary==0,"kit save")
	check(g.enemies.any(func(z):return z.has_meta("nest") and not z.pivot.visible),"nest save")
	var shells=g.incidents.filter(func(x):return x[1]=="shell")
	check(shells.size()==1 and shells[0][8]=="MORTAR","source save")
	g.advance(.81)
	check("MORTAR" in g.op.s.sources,"impact")
	g.finish(false)
	g.menu()
	g.choice("archive")
	g.choice("records18")
	g.choice("replayseed")
	check(g.state=="brief" and g.chosen_seed>0,"seed replay")
	g.choice("deploy")
	g.choice("skip")
	check(g.op.s.sources.is_empty(),"counters carried")
	print("18 research nodes / 16 mastery paths / utility and delayed damage resume")
	await done()
