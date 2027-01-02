extends RefCounted
const Post=preload("res://old/post.gd")
const Archive=preload("res://old/archive.gd")
# The original research identifiers 0..5 are permanent. Each subsequent row
# unlocks a sidegrade in the same column, never a permanent damage multiplier.
const BRANCH=["INTELLIGENCE","BALLISTICS","ORDNANCE","ENGINEERING","BIOTECH","FIELD MEDICINE"]
const NAMES=["ROUTE REROLL","LONGSHOT","GRENADE LAUNCHER","ARC RIFLE","BROOD GUN","LEECH CARBINE",
	"DECOY","LEVER ACTION","CLAYMORE","TURRET","HARPOON","EXTINGUISHER",
	"FLARE","RAIL LANCE","CLUSTER MORTAR","FORK COIL","SHARD FAN","CRYO GUN",
	"ARMOR PLATE","SCRAP TIN","MED GEL POUCH","GUNSHIP WING","INFANTRY SQUAD","ARTILLERY BATTERY"]
const PROOF=["building","elite","event","item","mutation","map","extraction","boss","event","evolution","mutation","item"]
const NEED=[1,1,1,2,1,2,1,2,3,1,4,6]
const GUN={1:10,2:15,3:18,4:24,5:31,7:8,10:22,13:25,14:30,15:28,16:32,17:19}
const TOOL={6:4,8:2,9:7,11:5,12:3}
const FIELD=[1,7,3,4,6,9,2,1,5,8,4,1,3,7,6,2]
const TARGETS=["","","","","","","BUILDINGS","ELITES","EVENTS","ITEMS","MUTATIONS","MAPS","FIELD EVACS","ALPHAS","EVENTS","EVOLUTIONS","MUTATIONS","ITEMS"]

static func zones(account,job):
	return preload("res://old/mastery.gd").zones(account,job)

static func progress(a,id):
	if id<6 or id>=18:return 0
	var count=0
	for key in a.codex:
		if key.begins_with(PROOF[id-6]+"."):count+=1
	return count

static func known(a,id):
	return id<6 or id>=18 or progress(a,id)>=NEED[id-6]

static func buy(g,id):
	if id<0 or id>=NAMES.size():return
	var a=g.account
	if id in a.research or not known(a,id) or (id>=6 and id<18 and not id-6 in a.research):return
	var cost=5 if id>=12 and id<18 else 3
	if a.samples<cost:return
	a.samples-=cost
	a.research.append(id)
	g.save_game()
	g.sound.play("pickup")

# Once every class is owned, credits still move research forward.
const TRADE=30
static func trade(g):
	var a=g.account
	if a.credits<TRADE or a.research.size()>=NAMES.size():return
	a.credits-=TRADE
	a.samples+=1
	g.save_game()
	g.sound.play("pickup")

static func options(a,job,tools):
	var choices=[0] if tools else [0,1,4,6]
	var pool=TOOL if tools else GUN
	var rank=zones(a,job)
	var spare=preload("res://old/mastery.gd").SPARE
	if rank>=spare[int(tools)]:
		var alt=FIELD[job] if tools else Archive.ALT[job]
		if alt not in choices:choices.append(alt)
	if not tools and rank>=preload("res://old/mastery.gd").GUN:
		var elite=preload("res://old/mastery.gd").LOADOUT[job]
		if elite not in choices:choices.append(elite)
	if tools and rank>=spare[2] and 6 not in choices:choices.append(6)
	for id in a.research:
		if id in pool and pool[id] not in choices:choices.append(pool[id])
	return choices

static func render(h,c,desk):
	var g=h.game
	var a=g.account
	var tier=desk.page%4
	Post.purse(h,c,[["credit",a.credits],["sample",a.samples]])
	var tabs=[["I  BASE","I  CƠ BẢN"],["II  FIELD","II  DÃ CHIẾN"],["III  ADVANCED","III  NÂNG CAO"],["IV  KIT","IV  HÀNH TRANG"]]
	for i in 4:Post.key(h,c+Vector2(-526+i*196,-236),188,tabs[i][int(g.language==1)],"tier_%d"%i,false,54,20,i==tier)
	var q=c+Vector2(266,-236)
	Post.slab(h,q,260,54,"trade",false,false,a.credits<TRADE)
	Post.icon(h,q+Vector2(34,26),"credit")
	h.label(str(TRADE),q+Vector2(52,26),23,h.PAPER,0,0)
	Post.chevron(h,q+Vector2(130,26),h.GOLD)
	Post.icon(h,q+Vector2(176,26),"sample")
	h.label("1",q+Vector2(194,26),23,h.PAPER,0,0)
	for i in 6:
		var id=i+tier*6
		var p=c+Vector2(-526+356*(i%3),-172+206*(i/3))
		var own=id in a.research
		var seen=known(a,id)
		var locked=id>=6 and id<18 and id-6 not in a.research
		var price=5 if tier==2 else 3
		var tint=Post.slab(h,p,340,196,"tech_"+str(id),false,own,not own and (locked or not seen))
		# The thing itself on a dark mat.
		h.bevel(p+Vector2(14,14),312,92,4,"0d0b0b")
		var art=p+Vector2(170,60)
		if GUN.has(id):h.weapon_art(art,GUN[id],1.36)
		elif TOOL.has(id):h.part(art,20+TOOL[id],82.)
		elif id>=18:Post.Gallery.tile(h,"items",[12,16,3,17,13,30][id-18] if id<21 else 17,art-Vector2.ONE*41,Vector2.ONE*82)
		else:Post.icon(h,art,"clock" if id else "danger",2.4)
		if not seen or locked:h.rect(p+Vector2(15,15),310,90,Color(.05,.045,.04,.62))
		h.fit(h.caps(NAMES[id]),p+Vector2(18,126),304,23,tint,0,0)
		var y=162.
		if own:
			Post.tick(h,p+Vector2(28,y),h.LIME)
			h.fit("READY",p+Vector2(46,y),160,19,h.LIME,0,0)
		elif not seen:
			h.fit((h.Locale.vi(TARGETS[id]) if g.language else TARGETS[id])+"   %d / %d"%[progress(a,id),NEED[id-6]],p+Vector2(18,y-6),240,18,h.GOLD,0,0)
			Post.gauge(h,p+Vector2(19,y+9),240,float(progress(a,id))/NEED[id-6],"ffc83a",7.)
			Post.icon(h,p+Vector2(304,y),"lock")
		elif locked:
			Post.icon(h,p+Vector2(28,y),"lock",.9)
			h.fit(h.caps(NAMES[id-6]),p+Vector2(48,y),266,18,h.GOLD,0,0)
		else:
			h.fit(BRANCH[i] if tier<3 else ("STARTING SUPPLY" if i<3 else "FIRST SUPPORT CALL"),p+Vector2(18,y),220,18,"d9cbb0",0,0)
			Post.chip(h,p+Vector2(326,y),price,"sample",a.samples)
	h.fit("Discover blueprints in the field. Research in order.",c+Vector2(526,280),700,19,"d9cbb0",1,0)
