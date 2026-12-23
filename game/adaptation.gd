extends RefCounted
# A tag can come from a weapon, skill, mutation, mod, or equipment.
# Synergies always need two independent sources. No secondary attack
# calls the gun-hit path, so a chain or an explosion cannot proc itself.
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
const LOOT_TAG=[32,2048,128,64,16,1,2048,512]
const SKILL_TAG={"burn":2,"shock":1,"freeze":256,"poison":4,"bleed":8,"guard":16,"health":16,"heal":64,"crit":128,"rate":2048,"splash":32}
# Organ pools by lineage, then specialist overrides.
const FAMILIES=[[0,7],[5,7,8],[2,10,12],[1,9],[3,13],[11],[14,15],[16],[6,17],[18],[13,19],[12,14,16,17,18,19]]
const LINEAGE=[
	0,0,0,0,0,0,0,0,0,9,1,1,1,1,1,1,1,1,1,11,
	2,2,2,2,9,2,2,2,2,11,4,4,1,4,5,5,3,7,6,2,
	4,4,6,4,6,4,5,7,10,4,3,3,2,8,10,3,3,2,10,10,
	11,1,9,11,2,8,5,1,10,10,5,7,6,4,8,10,5,11,11,11]

static func organ(g,z):
	var id=z.get_meta("type_id",-1)
	if id<0 and z.kind!=7:return g.random_part()
	var pool=FAMILIES[11 if z.kind==7 else LINEAGE[id]]
	return pool[g.op.loot_rng.randi_range(0,pool.size()-1)]

static func tags(g):
	var b=g.op.build
	var mask=GUN_TAG[g.gun]|[0,4,256,2][b.s.mod]
	for id in g.parts:mask|=PART_TAG[id]
	for i in 8:
		if b.s.loot[i]:mask|=LOOT_TAG[i]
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
	if active(mask,3) and z.bleed>0:g.player.health=minf(120.,g.player.health+3.)
	if active(mask,6) and z.poison>0:
		for u in g.op.team.units:
			if u.family==3:u.hp=mini(u.maxhp,u.hp+5)
	if g.power(18):g.op.build.s.adrenal=2.+g.power(18)*.4
	if g.power(19):g.op.build.s.cool=maxf(0.,g.op.build.s.cool-.28*g.power(19))

static func render(h,c,desk):
	var g=h.game
	var mask=tags(g)
	for i in 8:
		var p=c+Vector2(-250+500*(i%2),-201+111*(i/2))
		var yes=active(mask,i)
		h.bevel(p-Vector2(239,29),478,98,8,"383d28" if yes else "272422")
		h.label(("✓   " if yes else "")+TITLES[i],p,23,h.LIME if yes else h.GOLD)
		h.label(REQUIRES[i],p+Vector2(0,25),18,h.PAPER)
		h.label(BONUS[i],p+Vector2(0,48),17,"ddd0b9")
	desk.key(h,c+Vector2(147,252),360,"WORKSHOP","forge")
