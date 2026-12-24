extends RefCounted
# Bias only. Ordinary rewards, event guarantees and enemy lineages stay eligible.
const TITLES=["BALANCED","ELECTRIC","FIRE","FROST","BIOLOGICAL","MECHANICAL","MILITARY","DEFENSIVE","PRECISION","EXPLOSIVE"]
const GUNS=[[],[18,28],[3,27],[19,26],[24,31],[17,21,25],[7,9,15],[2,4,23],[5,10,12],[15,16,30]]
const PASSIVES=[[],[5,7],[0,6],[1,7],[3,7],[5,1],[0,4],[4,3],[2,6],[0,1]]
const ORGANS=[[],[11],[14],[16],[3,8,13,19],[0,1,10],[2,7,18],[6,12,17],[5,18],[9,15]]
const BIAS=.25
const BLUEPRINT=.12

static func weapon(g,base,slot):
	var s=g.op.s
	var regional=g.op.Routes.REGIONS[s.map][2] if s.regional and g.room>0 else 0
	if s.preference==0 and not s.blueprint and not regional:return base
	var rng=g.op.stream(g,89501+slot*371)
	if s.blueprint and rng.randf()<BLUEPRINT:return s.blueprint
	if s.preference and rng.randf()<BIAS:
		var pool=GUNS[s.preference]
		return pool[rng.randi_range(0,pool.size()-1)]
	if regional and s.condition!=g.op.Rules.SINGLE and rng.randf()<.3:
		var pool=GUNS[regional]
		return pool[rng.randi_range(0,pool.size()-1)]
	return base

static func passive(g,base):
	var id=g.op.s.preference
	if not id or g.player.health<60:return base
	var rng=g.op.loot_rng
	if rng.randf()>=BIAS:return base
	return PASSIVES[id][rng.randi_range(0,1)]

static func organ(g,pool):
	var rng=g.op.loot_rng
	var id=g.op.s.preference
	var part=pool[rng.randi_range(0,pool.size()-1)]
	if id and pool.size()>1 and rng.randf()<BIAS:
		var eligible=pool.filter(func(k):return k in ORGANS[id])
		if eligible:return eligible[rng.randi_range(0,eligible.size()-1)]
	return part

static func plans(g):
	var ids=[0]
	for id in g.account.research:
		var gun=g.desk.Research.GUN.get(id,0)
		if gun not in ids:ids.append(gun)
	return ids

static func render(h,c,desk):
	var g=h.game
	var b=g.op.build
	for i in TITLES.size():
		var p=c+Vector2(-503+(i%2)*515,-237+(i/2)*70)
		desk.key(h,p,489,TITLES[i],"focus_"+str(i),i==desk.preference)
	var active=desk.preference
	var boost="STANDARD LOOT"
	if active:
		var guns=GUNS[active].map(func(i):return g.GUNS[i])
		var loot=PASSIVES[active].map(func(i):return b.LOOT[i])
		boost="   /   ".join(guns+loot)
	h.label(boost,c+Vector2(0,133),20,h.LIME)
	if active:h.label("25% CHANCE TO FAVOR THIS GROUP",c+Vector2(0,167),19)
	desk.key(h,c+Vector2(-341,190),682,"BLUEPRINT   /   "+(g.GUNS[desk.blueprint]+"   /   12%" if desk.blueprint else "NONE")+"    >","blueprint")
	h.label("RESEARCH WEAPONS TO ADD BLUEPRINTS",c+Vector2(91,278),19,h.GOLD)
