extends RefCounted
# Bias only. Ordinary rewards, event guarantees and enemy lineages stay eligible.
const Post=preload("res://old/post.gd")
const Gallery=preload("res://old/art/gallery.gd")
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
	if regional and not g.op.Rules.active(s,g.op.Rules.SINGLE) and rng.randf()<.3:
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
	for i in TITLES.size():
		Post.key(h,c+Vector2(-526+(i%2)*284,-236+(i/2)*70),274,TITLES[i],"focus_"+str(i),false,62,22,i==desk.preference)
	var active=desk.preference
	# The guns and items this choice brings up more often.
	var p=c+Vector2(58,-236)
	Post.paper(h,p,468,342)
	h.fit(h.caps(TITLES[active]),p+Vector2(234,40),420,32,Post.PEN,.5,0)
	if active:
		for i in GUNS[active].size():
			var n=GUNS[active].size()
			h.weapon_art(p+Vector2(234+(i-(n-1)*.5)*146,128),GUNS[active][i],1.05)
		for i in PASSIVES[active].size():Gallery.tile(h,"items",PASSIVES[active][i],p+Vector2(130+i*116,216),Vector2.ONE*92)
	else:Post.words(h,Post.w(h,"Every find keeps its usual chance.","Mọi món giữ tỉ lệ thường."),p+Vector2(234,170),400,22,Post.FADED,2,.5)
	p=c+Vector2(-526,128)
	Post.field(h,p,518,96,Post.w(h,"BLUEPRINT, 12% OF GUNS FOUND","BẢN VẼ, 12% SÚNG NHẶT ĐƯỢC"),g.GUNS[desk.blueprint] if desk.blueprint else "NONE","blueprint")
	if desk.blueprint:h.weapon_art(p+Vector2(410,54),desk.blueprint,.95)
	Post.key(h,p+Vector2(534,0),518,"STARTING KIT","locker",false,96,25)
