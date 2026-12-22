extends RefCounted
const C=preload("res://catalog.gd")
const ALT=[6,15,18,9,5,22,21,29,7,14,24,26,8,28,16,13]
const BADGES=["FIRST FLIGHT","LAST SURVIVOR","WAR MACHINE","THUNDER GOD","LIVING FORTRESS","HIVE COMMANDER","NO RETREAT","RESCUE HERO","MUTATION HUNTER","ALPHA SLAYER","PERFECT EXTRACTION","ONE GUN ARMY","GLASS LEGEND","IRON WALL","AIR SUPERIORITY","ENDLESS VETERAN","NIGHTMARE SURVIVOR","MASTER OF ALL","APEX SLAYER","BATTLEFIELD LEGEND"]
static func awards(g):
	var s=g.op.s
	var b=g.op.build.s
	var earned=[]
	var tests=[s.won,s.won and s.rescued==0 and g.story.allies==0,s.won and b.gear[4]==4 and s.job in [1,2],b.loot[5]>=4 and b.gear[0]==4,s.won and b.gear[1]==4,s.job==10 and b.ultimate,s.won and s.danger>=5,s.rescued>=2,s.seen.filter(func(id):return id.begins_with("mutation.")).size()>=5,s.seen.filter(func(id):return id.begins_with("boss.")).size()>=5,s.won and s.damage_taken==0,s.won and s.switches==0,s.won and s.condition==2,s.defense and b.gear[1]==4,s.air_calls>=3,s.overtime>=300.,s.won and s.danger==10,g.account.marks.size()==16,s.seen.has("boss.39") and s.won,s.overtime>=1200.]
	for i in tests.size():
		if tests[i] and not g.achievements.has(BADGES[i]):
			earned.append(BADGES[i])
			g.unlock(BADGES[i])
	return earned

static func render(h,c,desk):
	var g=h.game
	var a=g.account
	var b=g.op.build
	var records=a.history
	if desk.favorites:records=records.filter(func(row):return row.get("favorite",false))
	desk.key(h,c+Vector2(-499,-240),245,"FAVORITES" if desk.favorites else "ALL RUNS","filterruns")
	if not records:
		h.label("NO RECORDS",c,28)
		return
	desk.page=wrapi(desk.page,0,records.size())
	var r=records[desk.page]
	h.label("%d / %d     •     %s     /     %s"%[desk.page+1,records.size(),C.CLASSES[r.job].name,"WIN" if r.win else "KIA"],c+Vector2(0,-214),29,h.GOLD)
	desk.key(h,c+Vector2(254,-240),245,"SAVED" if r.get("favorite",false) else "SAVE BUILD","favorite")
	var route=PackedStringArray()
	for id in r.zones:route.append(C.MAPS[id][0])
	h.label("   >   ".join(route),c+Vector2(0,-156),24,h.LIME)
	h.label("SEED %d   /   DANGER %d   /   %s   /   %ds   /   ENDLESS %ds"%[r.seed,r.danger,g.op.CONDITIONS[r.get("rule",0)],r.time,r.endless],c+Vector2(0,-112),22)
	h.label("%d KILLS    /    %d ELITES    /    %d BOSSES    /    %d EVENTS    /    %d RESCUES    /    +%d CR"%[r.kills,r.get("elite",0),r.get("bosses",0),r.get("events",0),r.get("rescued",0),r.credits],c+Vector2(0,-75),21)
	h.label(g.GUNS[r.get("start",r.gun)]+"   >   "+g.GUNS[r.gun]+"     /     "+r.get("cause",""),c+Vector2(0,-33),24,h.GOLD)
	var kit=PackedStringArray()
	for i in r.gear.size():kit.append(b.KIT[i]+" "+str(r.gear[i]) if r.gear[i]<4 else b.EVOLVED[i])
	h.label("    /    ".join(kit),c+Vector2(0,12),21)
	var parts=PackedStringArray()
	for i in r.parts.size():parts.append(g.PARTS[r.parts[i]]+" x"+str(r.ranks[i] if r.has("ranks") else 1))
	h.label("   +   ".join(parts),c+Vector2(0,51),20,"e7acf7")
	for row in 2:
		var stacks=PackedStringArray()
		for i in range(4*row,4*row+4):stacks.append(b.LOOT[i]+" x"+str(r.stacks[i]))
		h.label("    /    ".join(stacks),c+Vector2(0,89+row*32),20)
	var nodes=r.nodes.map(func(i):return C.CLASSES[r.job].skill[i])
	for row in 3:h.label("   •   ".join(nodes.slice(row*4,row*4+4)),c+Vector2(0,159+row*29),18,h.LIME)
	if g.expedition_saved.is_empty():desk.key(h,c+Vector2(-188,252),376,"REPLAY SEED","replayseed")
	else:h.label("RUN IN PROGRESS",c+Vector2(0,277),20,h.GOLD)
	if records.size()>1:desk.key(h,c+Vector2(216,252),282,"NEXT PAGE","nextpage")
