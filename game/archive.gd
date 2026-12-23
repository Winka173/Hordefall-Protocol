extends RefCounted
const C=preload("res://catalog.gd")
const Hits=preload("res://last_hits.gd")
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
	var result="WIN" if r.win else ("EVAC" if r.get("extract",false) else "KIA")
	if g.language==1:result={"WIN":"THẮNG","EVAC":"RÚT QUÂN","KIA":"TỬ TRẬN"}[result]
	h.label("%d / %d    •    %s    /    %s"%[desk.page+1,records.size(),C.CLASSES[r.job].name,result],c+Vector2(0,-214),26,h.GOLD)
	desk.key(h,c+Vector2(254,-240),245,"SAVED" if r.get("favorite",false) else "SAVE BUILD","favorite")
	var route=PackedStringArray()
	for id in r.zones:route.append(C.MAPS[id][0])
	h.label("   >   ".join(route),c+Vector2(0,-156),24,h.LIME)
	var summary="MÃ %d   /   ĐỘ NGUY HIỂM %d   /   %s   /   %ds   /   VÔ TẬN %ds" if g.language==1 else "SEED %d   /   DANGER %d   /   %s   /   %ds   /   ENDLESS %ds"
	h.label(summary%[r.seed,r.danger,g.op.CONDITIONS[r.get("rule",0)],r.time,r.endless],c+Vector2(0,-112),22)
	var stats="HẠ %d ĐỊCH    /    %d TINH ANH    /    %d BOSS    /    %d SỰ KIỆN    /    CỨU %d NGƯỜI    /    +%d CR" if g.language==1 else "%d KILLS    /    %d ELITES    /    %d BOSSES    /    %d EVENTS    /    %d RESCUES    /    +%d CR"
	h.label(stats%[r.kills,r.get("elite",0),r.get("bosses",0),r.get("events",0),r.get("rescued",0),r.credits],c+Vector2(0,-75),21)
	if desk.show_hits and r.get("last_hits",{}):
		h.label(("ĐÒN KẾT LIỄU" if g.language==1 else "KILLING BLOW")+"    /    "+Hits.killer_name(r.last_hits),c+Vector2(0,-33),24,Hits.RED)
	else:
		h.label(g.GUNS[r.get("start",r.gun)]+"   >   "+g.GUNS[r.gun]+"     /     "+r.get("cause",""),c+Vector2(0,-33),24,h.GOLD)
	desk.key(h,c+Vector2(312,-57),194,"DEALT" if desk.show_hits else ("BUILD" if desk.breakdown else "DAMAGE"),"dealt" if desk.show_hits else "breakdown")
	desk.key(h,c+Vector2(-506,-57),194,"BUILD" if desk.details else "COMBAT LOG","details")
	if desk.details:
		preload("res://battle_log.gd").render(h,c,r)
	elif desk.breakdown:
		if desk.show_hits and r.get("last_hits",{}):
			Hits.render(h,c+Vector2(-505,30),r.last_hits)
		elif desk.incoming_page>=0:
			desk.key(h,c+Vector2(-506,6),194,"DEALT","dealt")
			incoming_chart(h,c,r,desk)
		else:
			desk.key(h,c+Vector2(-506,6),194,"HP LOST","losses")
			if r.get("last_hits",{}):desk.key(h,c+Vector2(312,6),194,"LAST HITS","lasthits")
			damage_chart(h,c,r)
	else:loadout(h,c,b,g,r)
	if g.expedition_saved.is_empty():desk.key(h,c+Vector2(-188,252),376,"REPLAY SEED","replayseed")
	else:h.label("RUN IN PROGRESS",c+Vector2(0,277),20,h.GOLD)
	if records.size()>1:desk.key(h,c+Vector2(216,252),282,"NEXT PAGE","nextpage")

static func incoming_chart(h,c,r,desk):
	var totals=r.get("review",{}).get("incoming",{}).duplicate()
	var total=r.get("damage_taken",0)
	var missing=total
	for hp in totals.values():missing-=hp
	if missing>.001:totals["other.UNTRACKED"]=missing
	if not totals:
		h.label("NO HP LOST" if r.has("damage_taken") else "NO DAMAGE DATA",c+Vector2(0,104),23)
		return
	var rows=totals.keys()
	rows.sort_custom(func(a,b):return totals[a]>totals[b] if totals[a]!=totals[b] else a<b)
	var pages=ceili(rows.size()/5.)
	var page=desk.incoming_page%pages
	var header="MẤT %s HP" if h.game.language==1 else "%s HP LOST"
	h.label(header%Hits.hp_text(total)+("    •    %d / %d"%[page+1,pages] if pages>1 else ""),c+Vector2(0,31),21,h.GOLD)
	if pages>1:desk.key(h,c+Vector2(312,6),194,"NEXT SOURCE","morelosses")
	for i in mini(5,rows.size()-page*5):
		var key=rows[page*5+i]
		var title=Hits.source_name(key)
		var group=key.get_slice(".",0)
		var tint=h.GOLD
		if group=="boss":tint=Hits.RED
		elif group!="enemy":tint="b4ada1"
		var p=c+Vector2(0,80+34*i)
		var ratio=float(totals[key])/maxf(.001,total)
		h.label(title,p-Vector2(480,0),20,tint,0)
		h.rect(p-Vector2(146,5),370,10,"433835")
		h.rect(p-Vector2(146,5),370*ratio,10,tint)
		h.label("%d%%"%roundi(ratio*100.),p+Vector2(322,0),20,h.PAPER,1)
		h.label(Hits.hp_text(totals[key])+" HP",p+Vector2(480,0),20,h.PAPER,1)

static func damage_chart(h,c,r):
	var sources=r.get("sources",{})
	if not sources:
		h.label("NO DAMAGE DATA",c+Vector2(0,104),23)
		return
	var rows=sources.keys()
	rows.sort_custom(func(a,b):return sources[a][0]>sources[b][0])
	var total=0
	for key in rows:total+=sources[key][0]
	var summary="GÂY %d SÁT THƯƠNG     /     PHÁ %d BỘ PHẬN" if h.game.language==1 else "%d DMG     /     %d BREAKS"
	h.label(summary%[total,r.get("breaks",0)],c+Vector2(0,31),20,h.LIME)
	for i in mini(6,rows.size()):
		var label=rows[i]
		var data=sources[label]
		if i==5 and rows.size()>6:
			data=[0,0,0]
			label="OTHER"
			for key in rows.slice(i):
				for j in 3:data[j]+=sources[key][j]
		var p=c+Vector2(0,76+29*i)
		var ratio=float(data[0])/maxi(total,1)
		h.label(label,p-Vector2(480,0),19,h.PAPER,0)
		h.rect(p-Vector2(242,5),342,10,"433835")
		h.rect(p-Vector2(242,5),342*ratio,10,h.GOLD)
		var values="%d%%     %d ST    /    HẠ %d    /    %d CHÍ MẠNG" if h.game.language==1 else "%d%%     %d DMG    /    %d KILLS    /    %d CRIT"
		h.label(values%[roundi(ratio*100.),data[0],data[1],data[2]],p+Vector2(117,0),19,h.PAPER,0)

static func loadout(h,c,b,g,r):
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
