extends RefCounted
const Archive=preload("res://archive.gd")
# The original research identifiers 0..5 are permanent. Each subsequent row
# unlocks a sidegrade in the same column, never a permanent damage multiplier.
const BRANCH=["INTELLIGENCE","BALLISTICS","ORDNANCE","ENGINEERING","BIOTECH","FIELD MEDICINE"]
const NAMES=["ROUTE REROLL","LONGSHOT","GRENADE LAUNCHER","ARC RIFLE","BROOD GUN","LEECH CARBINE",
	"DECOY","LEVER ACTION","CLAYMORE","TURRET","HARPOON","EXTINGUISHER",
	"FLARE","RAIL LANCE","CLUSTER MORTAR","FORK COIL","SHARD FAN","CRYO GUN"]
const PROOF=["building","elite","event","item","mutation","map","extraction","boss","event","evolution","mutation","item"]
const NEED=[1,1,1,2,1,2,1,2,3,1,4,6]
const GUN={1:10,2:15,3:18,4:24,5:31,7:8,10:22,13:25,14:30,15:28,16:32,17:19}
const TOOL={6:4,8:2,9:7,11:5,12:3}
const FIELD=[1,7,3,4,6,9,2,1,5,8,4,1,3,7,6,2]
const TARGETS=["","","","","","","BUILDINGS","ELITES","EVENTS","ITEMS","MUTATIONS","MAPS","FIELD EVACS","ALPHAS","EVENTS","EVOLUTIONS","MUTATIONS","ITEMS"]

static func level(account,job):
	return preload("res://mastery.gd").level(account,job)

static func progress(a,id):
	if id<6:return 0
	var count=0
	for key in a.codex:
		if key.begins_with(PROOF[id-6]+"."):count+=1
	return count

static func known(a,id):
	return id<6 or progress(a,id)>=NEED[id-6]

static func buy(g,id):
	if id<0 or id>=NAMES.size():return
	var a=g.account
	if id in a.research or not known(a,id) or (id>=6 and not id-6 in a.research):return
	var cost=5 if id>=12 else 3
	if a.samples<cost:return
	a.samples-=cost
	a.research.append(id)
	g.save_game()
	g.sound.play("pickup")

static func options(a,job,tools):
	var choices=[0] if tools else [0,1,4,6]
	var pool=TOOL if tools else GUN
	var rank=level(a,job)
	if rank>=(5 if tools else 3):
		var alt=FIELD[job] if tools else Archive.ALT[job]
		if alt not in choices:choices.append(alt)
	if not tools and rank>=25:
		var elite=preload("res://mastery.gd").LOADOUT[job]
		if elite not in choices:choices.append(elite)
	if tools and rank>=10 and 6 not in choices:choices.append(6)
	for id in a.research:
		if id in pool and pool[id] not in choices:choices.append(pool[id])
	return choices

static func render(h,c,desk):
	var g=h.game
	var a=g.account
	var tier=desk.page%3
	h.label("%d CR    /    %d SAMPLES"%[a.credits,a.samples],c-Vector2(0,228),26,h.LIME)
	desk.key(h,c+Vector2(-191,-204),382,["I    /    BASE","II    /    FIELD","III    /    ADVANCED"][tier]+"     >","nextpage")
	for i in 6:
		var id=i+tier*6
		var x=-502+510*(i%2)
		var y=-126+120*(i/2)
		var status="READY" if id in a.research else ("5 SAMPLES" if tier==2 else "3 SAMPLES")
		var hint=BRANCH[i]
		if not known(a,id):
			hint+="    /    %s   %d / %d"%[h.Locale.vi(TARGETS[id]) if g.language else TARGETS[id],progress(a,id),NEED[id-6]]
			status="DISCOVER"
		elif id>=6 and id-6 not in a.research:
			status="LOCKED"
			hint+="    /    "+NAMES[id-6]
		elif id>=6:hint+="    /    "+("UTILITY" if id in TOOL else "WEAPON")
		desk.key(h,c+Vector2(x,y),490,NAMES[id]+"    /    "+status,"tech_"+str(id),id in a.research)
		h.label(hint,c+Vector2(x+245,y+78),19,h.GOLD if id not in a.research else h.LIME)
	h.label("Discover blueprints in the field. Research in order.",c+Vector2(151,278),19,h.PAPER)
