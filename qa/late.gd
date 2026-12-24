extends "bag_screen.gd"
# What opens after the first wins: Nightmare in three steps, overheating the
# gun in Endless, and samples paid out as money.
func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.hud.set_script(load("res://../qa/trace_hud.gd"))
	g.hud.game=g
	g.hud._ready()
	tag="late"
	g.language=int(OS.get_environment("QA_LANG")) if OS.has_environment("QA_LANG") else 1
	g.mobile=true
	g.set_process_input(false)
	var a=g.account
	for row in [[0,8],[4,8],[9,9],[10,10]]:
		a.danger=row[0]
		a.level=2
		g.danger=0
		g.state="title"
		g.choice("hq")
		check(g.danger==row[1],"nightmare step %d for %d"%[g.danger,row[0]])
		if row[0]==9:
			await shot("beaten")
			await press("level_1")
			check(g.danger==3,"standard")
			await press("level_2")
			check(g.danger==9,"back to step 9")
	a.danger=0
	a.samples=7
	var money=a.credits
	check(g.Operation.cash(a)==14 and a.samples==0 and a.credits==money+14,"samples pay")
	g.job=0
	g.choice("deploy")
	g.choice("skip")
	fill()
	var b=g.bag
	b.s.guns[0].tier=3
	b.apply(g)
	g.scrap=400
	check(b.price(g,"gun")<0 and b.price(g,"over")<0,"overheat outside Endless")
	g.op.s.won=true
	g.op.s.stage="decision"
	g.op.stay(g)
	check(b.price(g,"over")>0,"no overheat in Endless")
	g.pause()
	await press("bag")
	await shot("shop")
	var first=b.price(g,"over")
	await press("b_buy_over")
	check(b.s.over==1 and b.price(g,"over")>first and g.scrap==400-first,"overheat %s"%b.s.get("over"))
	await shot("shop-bought")
	await done()
