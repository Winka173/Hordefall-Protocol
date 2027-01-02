extends RefCounted
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const Hits=preload("res://old/last_hits.gd")
const ALT=[6,15,18,9,5,22,21,29,7,14,24,26,8,28,16,13]
const BADGES=["FIRST FLIGHT","LAST SURVIVOR","WAR MACHINE","THUNDER GOD","LIVING FORTRESS","HIVE COMMANDER","NO RETREAT","RESCUE HERO","MUTATION HUNTER","ALPHA SLAYER","PERFECT EXTRACTION","ONE GUN ARMY","GLASS LEGEND","IRON WALL","AIR SUPERIORITY","ENDLESS VETERAN","NIGHTMARE SURVIVOR","MASTER OF ALL","APEX SLAYER","BATTLEFIELD LEGEND","FIELD SURGEON","LAST LINE OF DEFENSE","ENDLESS COMMANDER","AGAINST ALL ODDS","WALKING ARSENAL","BIOLOGICAL CATASTROPHE","MECHANICAL APOCALYPSE","THE FINAL STAND","CHAIN REACTION","UNBROKEN"]
static func awards(g):
	var s=g.op.s
	var b=g.op.build.s
	var earned=[]
	var tests=[s.won,s.won and s.rescued==0 and g.story.allies==0,s.won and b.gear[4]==4 and s.job in [1,2],b.loot[5]>=4 and b.gear[0]==4,s.won and b.gear[1]==4,s.job==10 and b.ultimate,s.won and s.danger>=5,s.rescued>=2,s.seen.filter(func(id):return id.begins_with("mutation.")).size()>=5,s.seen.filter(func(id):return id.begins_with("boss.")).size()>=5,s.won and s.damage_taken==0,s.won and s.switches==0,s.won and s.condition==2,s.defense and b.gear[1]==4,s.air_calls>=3,s.overtime>=300.,s.won and s.danger==10,g.account.marks.size()==16,s.seen.has("boss.39") and s.won,s.overtime>=1200.,
		s.healed>=400.,s.tier>=4 and b.gear[1]==4,s.tier>=5 and g.op.review.data.pop[1]>=5,s.won and s.danger>=3 and g.op.Rules.RATING[s.condition]>=3,b.loot.reduce(func(x,y):return x+y,0)>=20,s.tier>=3 and s.mutations>=6,s.sources.get("TURRET",[0,0])[1]+s.sources.get("DRONE",[0,0])[1]>=150,s.tier>=8]
	if g.bag.on:tests=preload("res://old/honors.gd").tests(g)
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
	Post.key(h,c+Vector2(296,-306),230,Post.w(h,"SAVED ONLY","CHỈ XEM ĐÃ LƯU"),"filterruns",false,54,21,desk.favorites)
	if not records:
		h.label("NO RECORDS",c+Vector2(0,-20),36,Post.FADED,.5,0)
		return
	desk.page=wrapi(desk.page,0,records.size())
	var r=records[desk.page]
	var p=c+Vector2(-526,-236)
	Post.photo(h,p,Vector2(132,132),"operators",r.job)
	h.fit(h.caps(C.CLASSES[r.job].name),p+Vector2(156,42),360,36,Post.PEN,0,0)
	var line=[Post.w(h,"DIED","GỤC NGÃ"),Post.w(h,"LEFT EARLY","RÚT SỚM"),Post.w(h,"WON","THẮNG")]
	h.fit(line[2 if r.win else int(r.get("extract",false))],p+Vector2(156,88),360,28,h.LIME if r.win else (h.GOLD if r.get("extract",false) else Post.RED),0,0)
	var tags=[[h.clock(r.time),Post.w(h,"Time","Thời gian")],[r.kills,Post.w(h,"Killed","Đã hạ")],["+%d"%r.credits,Post.w(h,"Money","Tiền")]]
	var best=[r.win and r.time==low(a.history,"time"),r.kills>0 and r.kills==top(a.history,"kills"),r.credits>0 and r.credits==top(a.history,"credits")]
	for i in 3:
		var gold=best[i] and a.history.size()>1
		h.fit(tags[i][0],p+Vector2(622+i*170,46),160,36,h.GOLD if gold else Post.PEN,.5,0)
		h.fit(tags[i][1] if not gold else Post.w(h,["Fastest win","Most killed","Most money"][i],["Thắng nhanh nhất","Hạ nhiều nhất","Nhiều tiền nhất"][i]),p+Vector2(622+i*170,88),160,20,h.GOLD if gold else Post.FADED,.5,0)
	# Three pages of the same run.
	var y=c.y-88
	Post.key(h,Vector2(c.x-526,y),158,"BUILD","buildview",false,54,20,not desk.details and not desk.breakdown)
	Post.key(h,Vector2(c.x-360,y),158,"DAMAGE","dealt" if desk.breakdown else "breakdown",false,54,20,desk.breakdown)
	Post.key(h,Vector2(c.x-194,y),158,Post.w(h,"LOG","NHẬT KÝ"),"buildview" if desk.details else "details",false,54,20,desk.details)
	if desk.breakdown:
		var x=c.x+526-150
		if r.get("last_hits",{}):
			Post.key(h,Vector2(x,y),150,"LAST HITS","lasthits",false,54,19,desk.show_hits)
			x-=158
		Post.key(h,Vector2(x,y),150,"HP LOST","losses",false,54,19,not desk.show_hits and desk.incoming_page>=0)
		Post.key(h,Vector2(x-158,y),150,"DEALT","dealt",false,54,19,not desk.show_hits and desk.incoming_page<0)
	Post.paper(h,c+Vector2(-526,-22),1052,264)
	if desk.details:preload("res://old/battle_log.gd").render(h,c+Vector2(0,-6),r)
	elif desk.breakdown:
		if desk.show_hits and r.get("last_hits",{}):Hits.render(h,c+Vector2(-505,14),r.last_hits)
		elif desk.incoming_page>=0:incoming_chart(h,c+Vector2(0,-10),r,desk)
		else:damage_chart(h,c+Vector2(0,-10),r)
	else:loadout(h,c+Vector2(0,-22),b,g,r)
	Post.key(h,c+Vector2(-328,248),200,Post.w(h,"SAVE","LƯU LẠI"),"favorite",false,58,20,r.get("favorite",false))
	if g.expedition_saved.is_empty():Post.key(h,c+Vector2(-116,248),380,Post.w(h,"PLAY THIS SETUP","CHƠI LẠI BỘ NÀY"),"replayseed",true,58)
	if records.size()>1:Post.pager(h,c+Vector2(286,248),desk.page,records.size(),240)

static func top(rows,key):return rows.reduce(func(m,r):return maxf(m,r.get(key,0)),0.)
static func low(rows,key):return rows.reduce(func(m,r):return minf(m,r[key]) if r.win else m,INF)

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
	if pages>1:Post.key(h,c+Vector2(336,8),174,"NEXT SOURCE","morelosses",false,54,19)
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

# What the operator carried: the gun, five upgrades, fitted parts and items.
static func loadout(h,c,_b,g,r):
	var p=c+Vector2(-506,20)
	Post.gun(h,p,220,110,r.gun,1.4)
	h.fit(h.caps(g.GUNS[r.gun]),p+Vector2(110,132),216,22,Post.PEN,.5,0)
	if r.get("fit",{}):
		fitted(h,p+Vector2(248,0),g,r)
		return
	for i in r.gear.size():
		var at=p+Vector2(248+i*78,0)
		h.rect(at,68,68,"141311")
		Post.Gallery.tile(h,"items",[0,4,13,17,16][i],at+Vector2(2,2),Vector2(64,64))
		Post.pips(h,at+Vector2(1,84),r.gear[i],4,h.GOLD,12.,5.)
	for i in mini(3,r.parts.size()):
		var at=p+Vector2(664+i*120,0)
		h.rect(at,108,68,"141311")
		h.part(at+Vector2(36,34),r.parts[i],60.)
		h.label("×%d"%int(r.ranks[i] if r.has("ranks") else 1),at+Vector2(100,34),24,Post.PEN,1,0)
	# The largest stacks first, then corrupted items.
	var owned=range(r.stacks.size()).filter(func(i):return r.stacks[i]>0)
	owned.sort_custom(func(x,y):return r.stacks[x]>r.stacks[y] if r.stacks[x]!=r.stacks[y] else x<y)
	var names=range(r.get("pacts",[]).size()).filter(func(i):return r.pacts[i]>0).map(func(i):return [30+i,0])
	names=owned.slice(0,24-names.size()).map(func(i):return [i,int(r.stacks[i])])+names
	for i in names.size():
		var at=p+Vector2(248+(i%12)*64,112+(i/12)*62)
		h.rect(at,56,56,"141311")
		Post.Gallery.tile(h,"items",names[i][0],at+Vector2(2,2),Vector2(52,52))
		if names[i][1]>1:h.label("×%d"%names[i][1],at+Vector2(53,45),18,Post.PEN,1,5)

# Runs with a bag: what sat on the gun, then the cards that were chosen.
static func fitted(h,p,g,r):
	var Bags=preload("res://old/post_bag.gd")
	var Talents=preload("res://old/talents.gd")
	for i in Bags.ORDER.size():
		var row=r.fit.get(Bags.ORDER[i])
		var at=p+Vector2(i*158,0)
		h.rect(at+Vector2(33,0),84,84,"5a5442")
		h.rect(at+Vector2(35,2),80,80,"141311")
		if not row:continue
		var item={"kind":"item","id":row[0],"rank":row[1]}
		Bags.pic(h,at+Vector2(75,42),item,36.)
		h.fit(g.bag.label(g,item),at+Vector2(75,102),150,18,Post.PEN,.5,0)
	var names=[]
	for key in r.get("cards",[]):
		var own=g.bag.CARDS.filter(func(c):return c[0]==key)
		if own:names.append(own[0][1+int(g.language==1)])
		else:
			for i in 12:
				if Talents.key(r.job,i)==key:names.append(h.Locale.vi(C.CLASSES[r.job].skill[i]) if g.language==1 else C.CLASSES[r.job].skill[i])
	if names:Post.words(h,"   •   ".join(names),p+Vector2(0,150),780,20,Post.FADED,3)
