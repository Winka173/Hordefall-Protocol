extends RefCounted
# A tag can come from a weapon, skill, mutation, mod, or equipment.
# Synergies always need two independent sources. No secondary attack
# calls the gun-hit path, so a chain or an explosion cannot proc itself.
const Post=preload("res://old/post.gd")
const ELECTRIC=1
const FIRE=2
const TOXIN=4
const BLOOD=8
const ARMOR=16
const IMPACT=32
const MEDICAL=64
const PRECISION=128
const COLD=256
const MACHINE=512
const ORGANIC=1024
const SPEED=2048
const PAIRS=[[1,512],[2,32],[4,256],[8,64],[16,32],[128,2048],[1024,4],[256,512]]
const TITLES=["THUNDER ARMADA","INFERNO PROTOCOL","COLD STORAGE","BLOOD DEMON","IRON FORTRESS","DEATHMARK","HIVE MASTER","FROZEN FORTRESS"]
const REQUIRES=["Electric + machine","Fire + impact","Toxin + cold","Blood + medical","Armor + impact","Precision + speed","Organic + toxin","Cold + machine"]
const BONUS=["Machines arc every fourth shot","Critical hits ignite a small area","Poisoned targets freeze on critical hits","Bleeding kills restore 3 HP","Being struck knocks enemies back","Critical hits break 20 extra armor","Toxic kills repair minions","Machines slow on every fourth shot"]
const PART_TAG=[2048,32,32,4,0,128,64,2048,8,32,32,1,16,1024,2,32,256,64,2048,1024]
const GUN_TAG=[0,0,32,2,32,128,2048,128,128,2048,128,32,128,2,32,32,32,2048,1,256,128,8,32,32,1024,128,256,2,1,32,32,8,32]
const SKILL_TAG={"burn":2,"shock":1,"freeze":256,"poison":4,"bleed":8,"guard":16,"health":16,"heal":64,"crit":128,"rate":2048,"splash":32,
	"voltage":1,"reach":1,"static":1,"discharge":1,"storm":1,"embers":2,"reaction":2,"trail":2,"chem":4,"rupture":4,"plague":4,"acid":4,"synthesis":256,
	"hunter":8,"rage":8,"frame":16,"counter":16,"convert":16,"network":16,"steadfast":16,"recovery":64,"overheal":64,"stimulant":64,"aid":64,"regen":64,
	"focus":128,"perfect":128,"steady":128,"evasive":2048,"step":2048,"relentless":2048,"adrenaline":2048,"payload":32,"fragments":32,"chainblast":32,"blasting":32,"module":512,"targeting":512,"affinity":1024,"fusion":1024,"sacrifice":1024}
# Organ pools by lineage, then specialist overrides.
const FAMILIES=[[0,7],[5,7,8],[2,10,12],[1,9],[3,13],[11],[14,15],[16],[6,17],[18],[13,19],[12,14,16,17,18,19]]
const LINEAGE=[
	0,0,0,0,0,0,0,0,0,9,1,1,1,1,1,1,1,1,1,11,
	2,2,2,2,9,2,2,2,2,11,4,4,1,4,5,5,3,7,6,2,
	4,4,6,4,6,4,5,7,10,4,3,3,2,8,10,3,3,2,10,10,
	11,1,9,11,2,8,5,1,10,10,5,7,6,4,8,10,5,11,11,11,
	2,1,4,1,3,2,1,5,4,3,
	1,2,4,2,11,4,6,11,1,1,
	11,2,1,4,10,2,10,1,1,2]

static func organ(g,z):
	var id=z.get_meta("type_id",-1)
	if id<0 and z.kind!=7:return g.random_part()
	var pool=FAMILIES[11 if z.kind==7 else LINEAGE[id]]
	var plan=g.op.tactics
	if z.kind==7 and z.has_meta("boss"):pool=plan.ORGANS[z.get_meta("boss")]
	elif z.get_meta("core_hp",-1)>0:pool=[plan.CORES[g.op.threat.Specimens.core(id)]]
	return g.op.Focus.organ(g,pool)

static func tags(g):
	var b=g.op.build
	var mask=GUN_TAG[g.gun]|[0,4,256,2][b.s.mod]
	for id in g.parts:mask|=PART_TAG[id]
	for i in b.s.loot.size():
		if b.s.loot[i]>(0 if i<8 else 1):mask|=b.Passives.TAG[i]
	for name in b.s.perk:mask|=SKILL_TAG.get(name,0)
	if b.s.gear[1]>=2:mask|=ARMOR
	if b.s.gear[2]>=2:mask|=SPEED
	if b.s.gear[3]>=2:mask|=MEDICAL
	if b.job in [1,2,13] or b.s.gear[4]>=2:mask|=MACHINE
	if b.job in [5,10]:mask|=ORGANIC
	return mask

static func active(mask,i):
	return (mask&PAIRS[i][0])!=0 and (mask&PAIRS[i][1])!=0

static func hit(g,z,critical):
	if z.health<=0:return
	var mask=tags(g)
	if g.power(14):z.burning=maxf(z.burning,1.+.52*g.power(14))
	if g.power(16):z.frozen=maxf(z.frozen,.19*g.power(16))
	if g.power(13):z.poison=maxf(z.poison,.76*g.power(13))
	if not critical:return
	if active(mask,5) and z.shield>0.:
		z.shield=maxf(0.,z.shield-20.)
		if z.shield==0. and z.guard:z.guard.visible=false
	if active(mask,2) and z.poison>0.:z.frozen=maxf(1.1,z.frozen)
	if active(mask,1) or g.power(15):
		var p=g.flat(z)
		for other in g.enemies:
			if g.flat(other).distance_squared_to(p)<4.0:
				if active(mask,1):other.burning=maxf(other.burning,1.75)
		if g.power(15):g.blast(p,2.24,9*g.power(15),z,"VOLATILE ORGAN")

static func killed(g,z):
	var mask=tags(g)
	if active(mask,3) and z.bleed>0:g.heal(3.)
	if active(mask,6) and z.poison>0:
		for u in g.op.team.units:
			if u.family==3:u.hp=mini(u.maxhp,u.hp+5)
	if g.power(18):g.op.build.s.adrenal=2.+g.power(18)*.4
	if g.power(19):g.op.build.s.cool=maxf(0.,g.op.build.s.cool-.28*g.power(19))

static func render(h,c,desk):
	var g=h.game
	var mask=tags(g)
	var pick=desk.pick.get("links",0)
	for i in 8:
		var p=c+Vector2(-526,-236+60*i)
		var yes=active(mask,i)
		var tint=Post.slab(h,p,520,54,"see_%d"%i,false,yes)
		if pick==i:h.rect(p+Vector2(5,6),5,42,h.GOLD)
		if yes:Post.tick(h,p+Vector2(34,26),h.LIME)
		else:Post.icon(h,p+Vector2(34,27),"lock",.9)
		h.fit(h.caps(TITLES[i]),p+Vector2(62,26),440,23,tint,0,0)
	var q=c+Vector2(20,-236)
	Post.detail(h,q,506,470,TITLES[pick],BONUS[pick])
	h.fit(Post.w(h,"NEEDS","CẦN CÓ"),q+Vector2(24,312),440,20,Post.FADED,0,0)
	Post.words(h,REQUIRES[pick],q+Vector2(24,350),458,25,h.LIME if active(mask,pick) else h.GOLD,3)
