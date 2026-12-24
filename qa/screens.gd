extends "operation.gd"
# Photographs every screen into contact sheets and lists text faults.
# QA_LANG=0|1, QA_TEXT=1.16 for large text, QA_ONLY=skills,forge to narrow.
# Sheets: qa/ui-14-<QA_SHEET>-<n>.png, four screens each.
var shots=[]
var sheets=0
var only=[]
var lang=1
var tag=""
var wide=1000

func note(name):
	if only and not only.any(func(w):return name.begins_with(w)):return
	if DisplayServer.get_name()=="headless":return
	g.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	for line in g.hud.faults():print("FAULT ",name,"  ",line)
	var img=root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if OS.has_environment("QA_RAW"):img.save_png(OS.get_environment("QA_RAW")+"/"+tag+"-"+name+".png")
	img.resize(wide,roundi(wide*img.get_height()/float(img.get_width())),Image.INTERPOLATE_LANCZOS)
	shots.append(img)
	print("SHOT ",sheets,".",shots.size()," ",name)
	if shots.size()==4:sheet()

func sheet():
	if not shots:return
	var h=shots[0].get_height()
	var page=Image.create_empty(wide*2+8,h*2+8,false,Image.FORMAT_RGB8)
	page.fill(Color("b0b0b0"))
	for i in shots.size():page.blit_rect(shots[i],Rect2i(0,0,wide,h),Vector2i((i%2)*(wide+8),(i/2)*(h+8)))
	page.save_png(ProjectSettings.globalize_path("res://../qa/ui-14-%s-%d.png"%[tag,sheets]))
	sheets+=1
	shots.clear()

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.hud.set_script(load("res://../qa/trace_hud.gd"))
	g.hud.game=g
	g.hud._ready()
	lang=int(OS.get_environment("QA_LANG")) if OS.has_environment("QA_LANG") else 1
	tag=OS.get_environment("QA_SHEET") if OS.has_environment("QA_SHEET") else "sheet"
	only=Array(OS.get_environment("QA_ONLY").split(",",false))
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=not OS.has_environment("QA_DESKTOP")
	g.language=lang
	if OS.has_environment("QA_TEXT"):g.text_scale=float(OS.get_environment("QA_TEXT"))
	g.chosen_seed=5247
	var a=g.account
	a.credits=1240
	a.samples=41
	a.classes=range(16)
	a.danger=6
	for j in 16:a.mastery[j]=[580,420,260,190,90,40][j%6]
	a.marks=[0,1,2,5]
	a.board={2:{"danger":6,"tier":7,"families":[0,1,2,3,4,5],"apex":true,"gear":true},5:{"danger":3,"tier":4,"families":[0],"apex":false,"gear":true}}
	a["records"]={"fastest":812,"danger":6,"endless":1927,"tier":7,"kills":1843,"bosses":11,"rescued":4,"dealt":184022,"healed":820,"blocked":310}
	a.research=[0,1,2,3,6,7]
	a.service[2]={"runs":14,"wins":6,"score":18240,"kills":1843,"fastest":812,"time":1927,"order_best":24,"cross":true}
	g.job=2
	g.title_time=0.
	await note("menu")
	g.title_time=9.
	await note("menu-late")
	g.choice("options")
	await note("settings")
	g.choice("advanced")
	await note("advanced")
	g.choice("tab_1")
	await note("advanced-display")
	g.choice("tab_0")
	g.choice("keys")
	await note("keys")
	g.choice("settings")
	g.choice("advanced")
	g.choice("credits")
	await note("credits")
	g.menu()
	g.choice("mode_range")
	g.choice("options")
	g.choice("advanced")
	g.choice("touch_layout")
	await note("touch-editor")
	g.menu()
	g.choice("hq")
	for j in [2,5,7,13]:
		g.job=j
		await note("brief-%d"%j)
	g.job=2
	g.choice("service")
	for i in 3:await process_frame
	await note("service")
	g.choice("return")
	g.choice("preferences")
	await note("preferences")
	g.choice("locker")
	await note("locker")
	g.choice("looks")
	await note("looks")
	g.choice("return")
	g.choice("return")
	g.choice("return")
	g.job=9
	a.classes.erase(9)
	await note("brief-locked")
	g.choice("service")
	for i in 3:await process_frame
	await note("service-locked")
	g.choice("return")
	a.classes.append(9)
	g.job=2
	g.choice("mods")
	for id in [2,4,9]:g.choice("mod_%d"%id)
	await note("mods")
	g.choice("modclear")
	g.choice("return")
	check(g.state=="brief","rules lost the brief")
	g.choice("practice_build")
	await note("drill")
	g.choice("testlab")
	await note("encounters")
	g.choice("testspawn")
	g.choice("testinspect")
	g.choice("return")
	for i in 30:g.tick(.03)
	await note("drill-play")
	g.choice("drill")
	g.choice("testexit")
	g.choice("deploy")
	await note("flight")
	g.choice("skip")
	g.tick(.016)
	await note("start")
	g.op.build.s.points=7
	g.scrap=140
	for j in [2,3,8,11,15]:
		g.op.build.job=j
		g.op.s.job=j
		g.op.build.s.nodes=[]
		if g.state!="skills":g.choice("skills")
		g.choice("node_0")
		g.choice("node_1")
		await note("skills-%d"%j)
		g.choice("see_12")
		if j<4:await note("skills-end%d"%j)
	g.op.build.job=2
	g.op.s.job=2
	g.choice("forge")
	g.op.build.s.loot=[2,0,1,0,3,0,0,1]
	g.op.build.s.gear=[2,4,1,3,1]
	await note("forge")
	g.choice("extras")
	await note("forge-more")
	g.choice("links")
	g.choice("see_2")
	await note("links")
	g.choice("return")
	g.choice("return")
	g.choice("return")
	if g.state!="play":g.choice("return")
	g.attach(0)
	g.attach(11)
	g.choice("journal")
	await note("map")
	g.choice("return")
	g.pause()
	await note("pause")
	g.pause()
	var ex=g.expedition
	g.op.s.stage="paths"
	g.op.s.route=[2,16]
	g.op.panel(g,"paths")
	await note("paths")
	g.op.s.route=[7,28]
	await note("paths-b")
	g.op.s.stage="decision"
	g.op.panel(g,"decision")
	await note("decision")
	g.op.s.stage=""
	g.op.panel(g,"play")
	g.op.s.won=true
	g.op.s.endless=true
	g.op.s.tier=5
	g.op.build.s.gear=[4,4,4,4,2]
	g.op.build.s.rise.gear=[2,1,0,4,0]
	g.op.panel(g,"ascend")
	await note("ascend")
	g.choice("see_12")
	await note("ascend-node")
	g.choice("return")
	await note("forge-endless")
	g.op.panel(g,"play")
	# Rewards, a trader, a relic and a full rack.
	g.op.s.picks=[{"boss":3,"twice":false,"count":1,"roll":0,"title":"","opts":[["item",12,1],["pact",1,1],["part",9]],"wait":0.,"later":false}]
	load("res://spoils.gd").open(g)
	await note("spoils")
	g.op.s.picks=[]
	g.op.director.counter=load("res://deals.gd").make(g,"trader",g.flat(g.player))
	if g.op.director.counter.stock.size()>2:g.op.director.counter.stock[1].used=true
	g.op.panel(g,"deal")
	await note("deal")
	g.op.director.counter={}
	g.op.panel(g,"play")
	g.attach(5)
	g.pending_part=14
	g.state="parts"
	await note("parts")
	g.pending_part=-1
	var old_slot=g.story.relics.slot
	g.story.relics.slot=3
	g.state="relic"
	await note("relic")
	g.story.relics.slot=5
	await note("relic-safe")
	g.story.relics.slot=old_slot
	g.op.panel(g,"forge")
	g.choice("fitting")
	await note("fitting")
	g.choice("return")
	g.op.panel(g,"play")
	# Codex pages with content on every group.
	for pair in [["enemy",80],["elite",32],["boss",40],["event",80],["map",30],["item",8],["building",40],["extraction",12],["mutation",20],["evolution",5],["sites",24],["secret",12],["class",16],["weapon",33],["ally",12],["support",12],["horde",20],["synergy",8]]:
		for i in pair[1]:a.codex.append("%s.%d"%[pair[0],i])
	for i in 6:a.codex.append("ally.%d"%(100+i))
	for i in [0,1,6,8,13,19]:a.codex.append("mix.%d"%i)
	g.op.s.won=false
	g.op.s.endless=false
	g.kills=212
	g.score=8430
	g.op.s.sources={"RIFLE":[8200,60,20],"DRONE":[5100,48,0],"BLAST":[2400,20,0],"STATUS":[900,8,2]}
	g.op.s.cleared=2
	g.op.s.bosses=2
	g.op.s.events=5
	g.op.s.zones=[12,2,16]
	g.run_time_total=861.
	g.armor=0
	for row in [[11,"ACID","enemy.33",""],[14,"BLEED","enemy.7",""],[22,"IMPACT","boss.6","rush"]]:
		g.hurt=0.
		g.run_time_total+=1.7
		g.injure(row[0],row[1],null,row[2],row[3])
	g.player.health=3.
	g.hurt=0.
	g.injure(40,"IMPACT",null,"boss.6","slam")
	g.finish(false)
	await note("death")
	g.choice("afterword")
	await note("death-details")
	g.choice("afterword")
	# The same end without a killing blow: won, then the classic result.
	var blow=g.last_hits.fatal
	g.last_hits.fatal={}
	g.state="victory"
	g.op.s.won=true
	await note("report")
	g.op.s.won=false
	g.op.enabled=false
	g.mode="classic"
	await note("result")
	g.mode="expedition"
	g.op.enabled=true
	g.state="death"
	g.last_hits.fatal=blow
	g.menu()
	g.choice("archive")
	await note("archive")
	g.choice("board")
	await note("board")
	g.choice("extras")
	await note("board-records")
	g.choice("return")
	g.choice("return")
	g.choice("research")
	for i in 4:
		g.desk.page=i
		await note("research-%d"%i)
	g.choice("return")
	g.choice("records18")
	await note("history")
	g.choice("details")
	await note("history-log")
	g.choice("details")
	g.choice("breakdown")
	await note("history-damage")
	g.choice("losses")
	await note("history-losses")
	g.choice("dealt")
	g.choice("lasthits")
	await note("history-hits")
	g.choice("return")
	g.choice("database")
	g.achievements.assign(g.Prestige.Archive.BADGES.slice(0,12))
	for i in g.desk.BOOK:
		g.desk.filter=i
		g.desk.page=0
		await note("codex-%d"%i)
	g.menu()
	g.choice("mode_range")
	await note("range")
	g.choice("armory")
	await note("range-armory")
	g.choice("back")
	g.menu()
	sheet()
	if OS.has_environment("QA_RAW"):
		var f=FileAccess.open(OS.get_environment("QA_RAW")+"/"+tag+"-words.txt",FileAccess.WRITE)
		for key in g.hud.raw:f.store_line(key+"   =>   "+g.hud.raw[key])
	print("PASS []" if not errors else "FAIL %s"%[errors])
	quit(int(not errors.is_empty()))
