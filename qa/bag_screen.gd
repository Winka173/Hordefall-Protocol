extends "operation.gd"
# The helicopter screen and the pause bag: presses through the drawn buttons,
# then pictures. QA_SHEET names them, QA_LANG=0 for English.
var tag="bag"
var n=0

func settle():
	g.hud.queue_redraw()
	await process_frame
	await process_frame

func shot(name):
	await settle()
	for line in g.hud.faults():print("FAULT ",name,"  ",line)
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/ui-15-%s-%02d-%s.png"%[tag,n,name]))
	n+=1

func press(action):
	await settle()
	for entry in g.hud.actions:
		if entry[1]==action:
			g.hud.hit(entry[0].get_center()*g.hud.zoom)
			return
	check(false,"no button "+action)

func names():return g.hud.actions.map(func(e):return e[1])

func fill():
	var s=g.bag.s
	s.pack=2
	s.fit={"core":[1,1],"form":[8,2],"grip":[19,1],"under":null,"nade":null}
	s.hold=[[0,1],[10,1],[28,1],[24,1]]
	s.guns=[{"id":3,"tier":2,"shell":-1}]
	s.tray=[{"kind":"item","id":15,"rank":1,"lock":false},{"kind":"gun","id":9,"rank":2,"lock":false,"shell":-1},{"kind":"gear","id":2,"rank":1,"lock":false},{"kind":"gear","id":1,"rank":2,"lock":false}]
	s.due=0
	s.offer=[]
	g.gun=3
	g.primary=3
	g.scrap=31
	g.player.health=62.
	g.bag.apply(g)

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.hud.set_script(load("res://../qa/trace_hud.gd"))
	g.hud.game=g
	g.hud._ready()
	if OS.has_environment("QA_SHEET"):tag=OS.get_environment("QA_SHEET")
	g.language=int(OS.get_environment("QA_LANG")) if OS.has_environment("QA_LANG") else 1
	g.mobile=true
	if OS.has_environment("QA_TEXT"):g.text_scale=float(OS.get_environment("QA_TEXT"))
	# A real mouse over the test window must not switch the layout.
	g.set_process_input(false)
	g.job=2
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.016)
	await shot("fight-pistol")
	check("throw" in names() and "cast" in names() and "dash" in names() and "pause" in names() and not names().any(func(a):return a in ["tool","skills","order","call","claim"]),"fight buttons "+str(names()))
	fill()
	g.mix.stock=0
	g.mix.ready=6.
	g.bag.s.med=1
	g.armor=2
	await shot("fight")
	g.left_handed=true
	await shot("fight-left")
	g.left_handed=false
	g.mobile=false
	await shot("fight-desk")
	g.mobile=true
	if OS.has_environment("QA_TEXT"):g.text_scale=float(OS.get_environment("QA_TEXT"))
	var b=g.bag
	var s=b.s
	g.pause()
	await press("bag")
	check(g.state=="bag","pause bag")
	await shot("pause")
	check(not names().any(func(a):return a.begins_with("travel") or a.begins_with("b_buy")),"travel from the pause bag")
	g.choice("return")
	check(g.state=="pause","back to pause")
	g.pause()
	g.room=1
	g.op.s.stage="paths"
	g.op.s.route=[7,16]
	g.op.panel(g,"paths")
	await shot("empty")
	# Bag to slot and back.
	var at=names().find("b_fit_core")
	g.focus=at
	check(names()[g.hud.step(Vector2.RIGHT)]=="b_fit_nade" and names()[g.hud.step(Vector2.LEFT)]=="b_fit_under","step across the gun")
	check(names()[g.hud.step(Vector2.DOWN)].begins_with("b_buy") or names()[g.hud.step(Vector2.DOWN)].begins_with("travel"),"step down "+names()[g.hud.step(Vector2.DOWN)])
	g.focus=0
	await press("b_hold_0")
	await shot("lit")
	await press("b_fit_core")
	check(s.fit.core==[0,1] and s.hold.has([1,1]),"swap a part")
	await press("b_hold_1")
	await press("b_fit_nade")
	check(s.fit.nade==[10,1],"grenade slot")
	await press("b_hold_1")
	await press("b_hold_1")
	check(s.fit.under==[28,1],"second tap fits")
	await press("b_fit_under")
	await press("b_fit_under")
	check(s.fit.under==null and s.hold.has([28,1]),"second tap takes off")
	# Tray straight to the gun, and to the bag.
	await press("b_tray_0")
	await shot("tray")
	await press("b_fit_form")
	check(s.fit.form==[15,1] and s.hold.has([8,2]) and s.tray.size()==3,"tray to slot")
	var held=s.hold.size()
	s.tray.push_front({"kind":"item","id":13,"rank":1,"lock":false})
	await press("b_tray_0")
	await press("b_use_0")
	check(s.hold.size()==held+1 and s.tray.size()==3,"tray to bag")
	# A full bag: swap, and mount without losing anything.
	while s.hold.size()<b.hold_cap():s.hold.append([22,1])
	s.tray.push_front({"kind":"item","id":7,"rank":1,"lock":false})
	var total=s.hold.size()+s.tray.size()
	await press("b_tray_0")
	await press("b_hold_0")
	check(s.hold.size()==b.hold_cap() and s.hold.has([7,1]) and s.hold.size()+s.tray.size()==total,"swap with a full bag")
	s.tray.push_front({"kind":"item","id":5,"rank":1,"lock":false})
	total+=1
	await press("b_tray_0")
	await press("b_fit_core")
	check(s.fit.core==[5,1] and s.hold.size()==b.hold_cap() and s.hold.size()+s.tray.size()==total and s.tray.any(func(r):return r.kind=="item" and r.id==0),"mount with a full bag")
	s.tray.append({"kind":"item","id":34,"rank":1,"lock":false})
	s.tray.append({"kind":"item","id":27,"rank":2,"lock":false})
	await shot("many")
	# Keep one, scrap one, then upgrades.
	await press("b_tray_0")
	await press("b_lock_0")
	check(s.tray[0].lock,"keep")
	await shot("kept")
	await press("b_tray_1")
	var worth=b.worth(s.tray[1])
	var scrap=g.scrap
	await press("b_scrap_1")
	check(g.scrap==scrap+worth,"scrap one")
	g.scrap=60
	await press("b_buy_boots")
	check(g.scrap<60 and g.op.build.s.gear[2]==2,"boots")
	await press("b_buy_heal")
	check(g.player.health>62.,"heal")
	g.scrap=100
	await press("b_buy_pack")
	await shot("packs")
	await press("b_pack_3")
	check(s.pack==3,"buy a bag")
	# Two guns.
	s.guns.append({"id":18,"tier":1,"shell":-1})
	await press("b_merge")
	await shot("merge")
	var seed_at=names().filter(func(a):return a.begins_with("b_seed_"))
	if seed_at:
		await press(seed_at[0])
		await shot("merge-ready")
		await press("b_fuse")
		check(s.guns[0].shell>=0,"merged")
	else:check(false,"nothing to merge with")
	await shot("merged")
	# A card first, then the way out asks about the tray.
	s.due=1
	await shot("cards")
	check(names().all(func(a):return a.begins_with("b_card_")),"cards cover the rest")
	s.offer=["naderange","regen",load("res://talents.gd").key(g.op.build.job,1)]
	await shot("cards-class")
	await press("b_card_1")
	check(s.due==0 and s.cards.size()==1,"card")
	await press("travel_0")
	check(g.state=="paths","asked first")
	await shot("leave")
	await press("b_close")
	s.tray=[{"kind":"gun","id":9,"rank":2,"lock":true,"shell":-1}]
	await press("travel_0")
	await press("b_sure")
	check(g.state=="paths" and s.tray.size()==1,"a kept gun left behind")
	await shot("no-room")
	s.tray=[{"kind":"item","id":13,"rank":1,"lock":true},{"kind":"item","id":12,"rank":1,"lock":false}]
	s.hold.resize(2)
	await press("travel_1")
	await press("b_sure")
	check(g.state=="departure" and s.hold.any(func(r):return r[0]==13) and not s.tray,"kept part comes along")
	# The firing range from the base while a run waits.
	g.choice("skip")
	g.checkpoint()
	g.menu()
	var kept=g.expedition_saved.duplicate(true)
	check(not kept.is_empty(),"no run was saved")
	g.choice("archive")
	await press("practice_build")
	check(g.state=="drill","range with a run waiting")
	g.choice("testexit")
	check(g.state=="archive" and g.expedition_saved==kept,"the run after the range")
	print("PASS []" if not errors else "FAIL %s"%[errors])
	quit(int(not errors.is_empty()))
