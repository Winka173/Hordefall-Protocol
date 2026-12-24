extends "operation.gd"
# Passives, corrupted items, Alpha rewards, combined rules, codex, looks,
# class deeds and split records.
const Spoils=preload("res://spoils.gd")
const Codex=preload("res://codex.gd")
const Looks=preload("res://cosmetics.gd")
const Desk=preload("res://interface.gd")

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	var a=g.account
	# Rules: three at most, no contradictions.
	g.choice("hq")
	var R=g.op.Rules
	check(not R.valid(a,[1,1]) and R.valid(a,[]),"rule validity")
	g.job=6
	await snap("items-feat")
	g.choice("mods")
	await snap("items-mods")
	g.choice("return")
	g.job=2
	g.chosen_seed=5247
	g.choice("deploy")
	g.choice("skip")
	g.bag.on=false
	var o=g.op
	var b=o.build
	b.job=2
	# Every item: a short save, a real count, then three of each without errors.
	check(b.LOOT.size()==30 and b.s.loot.size()==30,"loot length")
	b.s.loot=[1,0,0,2,0,0,0,0]
	b.s.pacts=[]
	b.rebuild()
	check(b.s.loot.size()==30 and b.count(3)==2 and b.s.pacts.size()==8,"old save length")
	for i in 30:b.s.loot[i]=3
	for id in [0,3,6]:b.Pacts.take(b,g,id)
	check(b.Pacts.held(b)==3 and not b.Pacts.open(b),"three corrupted items at most")
	for i in 40:o.tick(g,.1) if o.get_method_list().any(func(m):return m.name=="tick" and m.args.size()==2) else null
	check(g.player.health>0,"items tick")
	# Alpha reward: one reroll, a pick, and a default when nobody answers.
	o.threat.boss(g,g.flat(g.player)+Vector2(5,0),5)
	g.damage(g.enemies.back(),99999,Vector2.UP,true)
	check(o.s.picks.size()==1 and o.s.picks[0].opts.size()==3,"reward queued")
	g.choice("claim")
	check(g.state=="spoils","reward opens")
	await snap("items-reward")
	g.scrap=20
	var before=str(o.s.picks[0].opts)
	g.choice("reroll")
	check(g.scrap==20-Spoils.COST and str(o.s.picks[0].opts)!=before,"reroll")
	g.choice("reroll")
	check(g.scrap==20-Spoils.COST,"one reroll only")
	g.language=1
	await snap("items-reward-vi")
	g.choice("pick_1")
	check(not o.s.picks and g.state!="spoils","reward taken")
	o.threat.boss(g,g.flat(g.player)+Vector2(5,0),6)
	g.damage(g.enemies.back(),99999,Vector2.UP,true)
	Spoils.settle(g)
	check(not o.s.picks,"default reward")
	if g.state=="parts":g.choice("cancel")
	o.panel(g,"forge")
	await snap("items-bag-vi")
	g.language=0
	# Codex totals, and hidden entries that never print a name.
	check(Desk.CODEX.size()==30 and Desk.CODEX[5]==30,"codex groups")
	for i in Codex.GROUPS.size():
		for k in Codex.TOTALS[i]:check(Codex.entry(g,Codex.GROUPS[i],k)[0]!="","codex entry")
	for i in 12:Codex.surface(b,g,Codex.SURFACE[i])
	Codex.watch(b,g)
	check(Codex.missing(g,"material",12).is_empty(),"materials seen")
	for id in [0,1,2,9,12,20]:o.discover(g,"item",id)
	for id in [0,3]:o.discover(g,"corrupt",id)
	o.panel(g,"database")
	for pair in [[5,"items-codex"],[22,"items-codex-corrupt"],[0,"items-codex-enemy"]]:
		g.desk.filter=pair[0]
		g.desk.page=0
		await snap(pair[1])
	for i in 28:
		g.desk.filter=i
		g.hud.queue_redraw()
		await process_frame
	# Deeds and records.
	var opened=a.classes.size()
	o.s.sources["RIFLE"]=[900,40,33]
	o.s.cleared=1
	o.s.won=true
	g.Prestige.finish(g,true)
	check(6 in a.classes and 15 in a.classes and a.classes.size()>opened,"class deeds")
	check(a.splits["d%d"%o.s.danger].runs==1 and a.splits.c2.wins==1 and a.splits.has("m0"),"split records")
	a.wins=1
	for slot in Looks.SLOTS:
		Looks.cycle(g,slot)
		check(Looks.LOOKS[slot].size()==Looks.earned(g)[slot].size(),"look table "+slot)
	check(Looks.look(g,"banner")==1 and Looks.look(g,"dash")==1,"looks unlocked")
	g.dash_dir=Vector2.UP
	Looks.trail(g)
	o.panel(g,"board")
	g.desk.split=1
	await snap("items-board")
	o.panel(g,"locker")
	g.choice("looks")
	check(g.state=="looks","looks open")
	a.looks["emblem"]=4
	await snap("items-looks")
	g.language=1
	await snap("items-looks-vi")
	g.language=0
	await done()
