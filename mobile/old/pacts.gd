extends RefCounted
# Corrupted items for an ordinary run. Each one is a voluntary trade, taken at
# most once, three to a run. Endless keeps its own numbered pact in ascend.gd.
const MAX=3
const LOOT=["BLOOD TRIGGER","HOLLOW BONES","BLACK HEART","HUNGRY METAL","MARKED PREY","ROTTEN PLATE","FEVER GLAND","SWARM CALL"]
# gain | price | the same in Vietnamese
const TEXT=[
	"+16% fire rate|Every 20 rounds cost 1 HP|+16% tốc độ bắn|Mỗi 20 viên mất 1 máu",
	"+13% movement speed|-18 maximum HP|+13% tốc độ chạy|-18 máu tối đa",
	"Every third kill heals 2 HP|-35% from all other healing|Mỗi 3 lần hạ hồi 2 máu|Giảm 35% mọi nguồn hồi máu khác",
	"+20% gun damage|-25% magazine size|+20% sát thương súng|Băng đạn nhỏ hơn 25%",
	"Elites pay 7 scrap|More infected arrive as elites|Tinh anh cho 7 phế liệu|Nhiều tinh anh xuất hiện hơn",
	"-13% damage taken|-9% movement speed|Đỡ 13% sát thương|-9% tốc độ chạy",
	"Skill recovers 22% faster|Dash recovers 25% slower|Chiêu hồi nhanh hơn 22%|Lướt hồi chậm hơn 25%",
	"+25% ally damage|-10% gun damage|+25% sát thương đồng đội|-10% sát thương súng"]
const ELITES=.07

static func text(id,vi,part=0):return TEXT[id].get_slice("|",part+(2 if vi else 0))
static func held(b):return b.s.pacts.count(1)
static func open(b):return range(LOOT.size()).filter(func(i):return not b.cursed(i)) if held(b)<MAX else []

static func take(b,g,id):
	if id not in open(b):return false
	b.s.pacts[id]=1
	g.player.health=minf(g.player.health,g.max_health())
	for gun in g.ammo.size():g.ammo[gun]=mini(g.ammo[gun],g.capacity(gun))
	g.op.discover(g,"corrupt",id)
	g.notify_player(LOOT[id])
	g.sound.play("howl")
	g.refresh_outfit()
	return true

static func damage(b):return .2*b.cursed(3)-.1*b.cursed(7)
static func rate(b):return .16*b.cursed(0)
static func move(b):return .13*b.cursed(1)-.09*b.cursed(5)
static func health(b):return -18.*b.cursed(1)
static func healing(b):return .65 if b.cursed(2) else 1.
static func magazine(b):return .75 if b.cursed(3) else 1.
static func resist(b):return .13*b.cursed(5)
static func ally(b):return .25*b.cursed(7)
static func recharge(b):return .78 if b.cursed(6) else 1.
static func dash(b):return 1.25 if b.cursed(6) else 1.

static func fired(b,g,rounds):
	if not b.cursed(0):return
	b.items.shots+=rounds
	while b.items.shots>=20:
		b.items.shots-=20
		if g.player.health>12. and g.hurt<=0.:g.player.health-=1.

static func killed(b,g,z):
	if b.cursed(2) and (g.kills-g.op.s.unpaid)%3==0 and g.player.health>0.:
		var had=g.player.health
		g.player.health=maxf(had,minf(g.max_health(),had+2.))
		g.op.s.healed+=g.player.health-had
	if b.cursed(4) and z.has_meta("elite"):g.scrap+=7
