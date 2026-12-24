extends "operation.gd"
# Board, records, starting kit, finishes, titles, danger rules and codex totals.
func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=5247
	g.job=2
	var P=g.Prestige
	var C=g.Operation.C
	var Panel=preload("res://interface.gd")
	var totals=[C.ENEMIES,C.ELITES,C.BOSSES,C.EVENTS,C.MAPS,null,C.BUILDINGS,C.EXTRACTIONS,g.PARTS,null,P.Archive.BADGES,preload("res://fixtures.gd").SITES,C.MAPS,C.CLASSES,g.GUNS,null,C.SUPPORT,C.HORDES,g.Adapt.TITLES]
	for i in totals.size():
		if totals[i]!=null:check(totals[i].size()==Panel.CODEX[i],"codex total %d"%i)
	check(C.TURRETS.size()+C.DRONES.size()+C.ALLIES.size()+C.MINIONS.size()==Panel.CODEX[15],"ally total")
	check(P.DANGERS.size()==11 and P.DANGERS_VI.size()==11 and P.MARKS.size()==11,"tables")
	g.choice("hq")
	var a=g.account
	# Nothing unlocked: each choice stays on its default.
	for key in ["kitsupply","kitcall","kitform","kitfinish","kittitle"]:P.cycle(g,key)
	check(P.pick(a,"supply",P.supplies(a))==0 and P.variant(a,2)==0 and P.finishes(a)==[0],"locked kit")
	a.samples=99
	a.credits=999
	var Lab=preload("res://research.gd")
	for id in range(18,24):
		Lab.buy(g,id)
	g.desk.open(g,"archive")
	g.choice("research")
	for id in range(18,24):g.choice("study_%d"%id)
	for id in range(18,24):
		if not id in a.research:a.research.append(id)
	check(P.supplies(a)==[0,1,2,3] and P.calls(a)==[0,1,2,3],"kit unlock")
	a.mastery[2]=99999
	check(P.variants(a,2)==[0,1,2],"form unlock")
	a["kit"]={"supply":1,"call":2,"variant2":2}
	g.menu()
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	# Every run starts equal now. The old kit is only kept in the account.
	check(g.armor==0 and a.kit.supply==1 and a.kit.call==2 and a.kit.variant2==2,"old kit kept, not used")
	var plates=g.armor
	resume()
	await process_frame
	check(g.armor==plates and g.op.build.s.variant==2,"kit granted twice")
	# Every form keeps an ability useful.
	var cools=[]
	for v in 3:
		g.op.build.s.variant=v
		g.op.build.s.cool=0.
		g.op.build.activate(g)
		cools.append(g.op.build.s.cool)
	check(cools[1]<cools[0] and cools[0]<cools[2],"form recovery "+str(cools))
	# Danger rules.
	var T=g.op.tactics
	g.op.s.horde=0
	g.op.threat.wave=0
	g.op.s.danger=0
	check(T.roads(g)==0,"extra road at 0")
	g.op.s.danger=4
	check(T.roads(g)==1,"extra road at 4")
	# Results.
	g.op.s.danger=6
	g.op.s.won=true
	g.op.s.won_at=812
	g.account.marks.append(2)
	g.op.s.tier=4
	g.op.s.healed=420.
	g.op.s.blocked=77.
	for id in [0,8,16,24,30,36]:g.op.discover(g,"boss",id)
	g.op.build.s.gear=[4,4,4,4,4]
	g.op.finish(g,true)
	a=g.account
	var row=P.score(a,2)
	check(row==[true,true,true,false,true,false,false,true,true,true,row[10]],"board "+str(row))
	check(a.records.fastest==812 and a.records.healed==420 and a.records.danger==6,"records")
	check(g.achievements.has("FIELD SURGEON"),"badge")
	g.menu()
	g.choice("hq")
	for lang in 2:
		g.language=lang
		for page in ["board","locker","archive","research","database","preferences"]:
			g.desk.open(g,page)
			if page=="research":g.desk.page=3
			await snap("%s-%d"%[page,lang])
	g.language=0
	await done()
