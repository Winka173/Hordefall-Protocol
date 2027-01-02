extends RefCounted
# Stable IDs preserve old 1.8 saves. s.condition is the first rule of a run and
# s.mods holds up to two more. rulebook.gd is the screen that combines them.
enum {BASE, BLOOD, GLASS, DARK, LIMITED, FAST, ARMORED, ELITES, DOUBLE, PURSUIT, UNSTABLE, TOXIC, FIRE, ISOLATED, SINGLE, BIO, MACHINE, RANDOM, CHAOS, STAND, INVASION, NIGHTMARE}
const NAMES=["STANDARD","BLOOD MOON","GLASS CANNON","BLACKOUT","LIMITED SUPPLIES","FAST INFECTION","ARMORED OUTBREAK","ELITE INFESTATION","DOUBLE ALPHA","ENDLESS PURSUIT","UNSTABLE MUTATIONS","TOXIC WORLD","BURNING WORLD","NO REINFORCEMENT","ONE WEAPON","BIOLOGICAL WAR","MACHINE WAR","RANDOM ARSENAL","CHAOS PROTOCOL","LAST STAND","BOSS INVASION","NIGHTMARE PROTOCOL"]
const DETAILS=[
	"Standard rules. Choose your own pace.",
	"The horde reaches you sooner.","Deal 40% more gun damage. Take 37% more damage.",
	"Night operations with a weak flashlight.","Fewer tools and smaller supply packs.",
	"Infected move 24% faster.","Armored infected join every wave.","Elite infected appear more often.",
	"An extra Alpha arrives during the second wave.","Ambient packs return sooner. Shorter recovery windows.",
	"Every fusion raises horde pressure.","Infected leave acid at regular intervals.",
	"Fire spreads from fallen infected.","No military support or reinforcements.",
	"Keep the starting primary. Caches yield scrap.","More biological enemies and poison attacks.",
	"More electric enemies. Improved mechanical summons.","Your starting primary is randomized.",
	"Horde composition changes during combat.","Higher extraction pressure and a second front.",
	"Additional Alpha attacks during exploration.","Blackout, armor, fast infection and elite packs."]
const RATING=[0,1,1,2,1,1,2,2,3,2,2,2,2,3,1,2,2,1,3,3,3,4]

static func unlocked(account,id):
	return RATING[id]<=2 or account.danger>=RATING[id]-2

const MOST=3
const PART_OF_NIGHTMARE=[DARK,FAST,ARMORED,ELITES]
# Pairs that cancel out, repeat each other or leave no way to answer them.
const CLASH=[[NIGHTMARE,DARK],[NIGHTMARE,FAST],[NIGHTMARE,ARMORED],[NIGHTMARE,ELITES],[BIO,MACHINE],[BIO,CHAOS],[MACHINE,CHAOS],
	[DOUBLE,INVASION],[SINGLE,LIMITED],[ISOLATED,MACHINE],[BLOOD,PURSUIT],[TOXIC,FIRE],[GLASS,NIGHTMARE]]

# One of the two ways out may bend the rules for that region alone, and its
# Alpha then drops one rare part more. Choosing the way is choosing the rule.
const TWISTS={
	BLOOD:["Horde comes early","Bầy tới sớm"],GLASS:["Everyone hits harder","Ai cũng đánh đau hơn"],
	DARK:["Blackout","Mất điện"],FAST:["Fast infected","Zombie chạy nhanh"],
	ARMORED:["Armored infected","Zombie bọc giáp"],ELITES:["More elites","Nhiều con tinh anh"],
	DOUBLE:["Two Alphas","Hai Alpha"],PURSUIT:["Short breaks","Ít lúc nghỉ"],
	TOXIC:["Acid blood","Máu axit"],FIRE:["Burning dead","Xác bốc cháy"],
	BIO:["Poison horde","Bầy độc"],MACHINE:["Electric horde","Bầy điện"],
	CHAOS:["Shifting horde","Bầy đổi liên tục"],STAND:["Bigger last horde","Bầy cuối đông hơn"],
	INVASION:["Hunted by an Alpha","Bị Alpha săn"]}
const HARSH=[DOUBLE,CHAOS,STAND,INVASION,MACHINE]

# One entry for each way. The first way of a first run is always plain.
static func ways(g,rng):
	var s=g.op.s
	var out=[]
	for i in s.route.size():out.append(0)
	if out.size()<2 or g.room==0 and not g.account.history:return out
	var pool=[]
	for id in TWISTS:
		if active(s,id) or id in s.get("twisted",[]) or g.room==0 and id in HARSH:continue
		if not ids(s).any(func(have):return id in enemies(have)):pool.append(id)
	if pool:out[rng.randi_range(0,1)]=pool[rng.randi_range(0,pool.size()-1)]
	return out

static func said(id,vi):return TWISTS[id][int(vi)] if TWISTS.has(id) else ""

static func active(s,id):
	var more=s.get("mods",[])
	if s.condition==id or id in more or id and s.get("twist",0)==id:return true
	return id in PART_OF_NIGHTMARE and (s.condition==NIGHTMARE or NIGHTMARE in more)

static func enemies(id):
	var out=[]
	for pair in CLASH:
		if id in pair:out.append(pair[0] if pair[1]==id else pair[1])
	return out

# The first chosen rule that forbids this one, or 0.
static func clash(ids,id):
	for other in ids:
		if other!=id and other in enemies(id):return other
	return 0

static func ids(s):return ([s.condition] if s.condition else [])+s.get("mods",[])
# Rules multiply the danger of each other a little, so a set pays one step more.
static func weight(list):
	if not list:return 0
	return list.reduce(func(sum,id):return sum+RATING[id],0)+list.size()-1

static func valid(account,list):
	for i in list.size():
		if not unlocked(account,list[i]) or list.count(list[i])>1 or clash(list,list[i]):return false
	return list.size()<=MOST

static func setup(game):
	var o=game.op
	o.s.start_gun=game.primary
	if active(o.s,RANDOM):
		game.primary=o.stream(game,76).randi_range(1,game.CAPACITY.size()-1)
		o.s.start_gun=game.primary

static func tick(game,dt):
	var o=game.op
	var s=o.s
	var ex=game.expedition
	if s.endless or ex.phase>=5:return
	if active(s,CHAOS) and ex.phase==4 and ex.battle>=s.shuffle_at:
		s.shuffle_at+=16.
		s.horde=o.rng.randi_range(1,19)
		o.threat.wave=s.horde
		ex.horde.warning=3.
		ex.horde.choose(game)
		game.story.say(game,o.C.HORDES[s.horde][0].to_upper())
	var extra=(active(s,DOUBLE) and ex.phase==4 and ex.surge) or (active(s,INVASION) and ex.phase<=2 and ex.explored>=24.)
	if not extra or s.invaded:return
	s.retry=maxf(0.,s.retry-dt)
	if s.retry>0:return
	s.retry=1.
	if game.enemies.size()>=o.threat.cap or game.enemies.any(func(z):return z.kind==7):return
	var h=ex.horde
	for i in 8:
		var p=h.point(game,(s.map+i)%8)
		if p==null:continue
		o.threat.boss(game,p,(s.boss+11)%36,100+s.condition)
		s.invaded=true
		game.story.say(game,"ALPHA INBOUND")
		ex.dirty=true
		break

static func on_kill(game,z):
	var s=game.op.s
	if game.kills%5!=3:return
	if active(s,FIRE):game.op.threat.add_alert(game,game.flat(z),"fire",1.6,1.3,7,game.attack_id(z))
	if active(s,TOXIC):game.op.threat.add_alert(game,game.flat(z),"acid",1.9,1.3,7,game.attack_id(z))
