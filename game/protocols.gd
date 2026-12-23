extends RefCounted
# Stable IDs preserve old 1.8 saves. One optional rule can be selected per run.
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

static func active(s,id):
	return s.condition==id or (s.condition==NIGHTMARE and id in [DARK,FAST,ARMORED,ELITES])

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
