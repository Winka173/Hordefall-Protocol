extends RefCounted
# What sets each class apart before any node is learned, and how its ultimate
# changes with the chosen specialization. The side with more nodes decides.
const PRECISION=10
# Class: passive | left ultimate | right ultimate, in English and Vietnamese.
const TEXT={
	4:["Each armor plate and Kevlar: +3% damage, up to 30%|Mỗi tấm giáp và Kevlar: +3% sát thương, tối đa 30%",
		"Counterattacks push further and restore armor|Đòn phản công đẩy xa hơn và hồi giáp","Counterattacks hit 80% harder and speed up fire|Đòn phản công mạnh hơn 80% và tăng tốc độ bắn"],
	6:["Each hit in a row: +2% damage, up to 10. Criticals count twice|Trúng liên tiếp: +2% sát thương, cộng dồn 10. Chí mạng tính hai lần",
		"Bullets pierce two more and gain 20% beyond 6 m|Đạn xuyên thêm hai địch, thêm 20% ngoài 6 m","Kills extend the skill and ready the dash|Hạ địch kéo dài chiêu và hồi lướt"],
	12:["For 2 s after a dash: +15% damage, +10% critical chance|2 giây sau khi lướt: +15% sát thương, +10% tỉ lệ chí mạng",
		"Leaves a second decoy and lasts 2 s longer|Để lại thêm mồi nhử, kéo dài thêm 2 giây","+45% damage while the skill lasts|+45% sát thương khi chiêu còn hiệu lực"],
	15:["More risk: free items come sooner, +1% critical chance per point|Rủi ro càng cao: vật phẩm đến càng nhanh, +1% chí mạng mỗi điểm",
		"Always pays, plus one item|Luôn thắng, thêm một vật phẩm","+10% damage per risk point while active|+10% sát thương mỗi điểm rủi ro khi đang dùng"],
	0:["","Every kill fills the magazine|Hạ một con là đầy lại băng đạn","+25% critical chance while it lasts|+25% tỉ lệ chí mạng khi chiêu còn hiệu lực"],
	1:["","A Bastion joins: it draws the horde and gives you armor|Thêm ụ khiên: hút zombie và cho bạn giáp","A rocket turret joins|Thêm ụ tên lửa"],
	3:["","The squad hits 30% harder for 10 s|Cả đội mạnh hơn 30% trong 10 giây","Six shells fall ahead of you|Sáu quả pháo rơi trước mặt bạn"],
	7:["","A second salvo lands further out|Loạt thứ hai rơi xa hơn","Every bomb goes off twice|Mỗi quả nổ hai lần"],
	9:["","Every hit heals|Mỗi phát trúng đều hồi máu","Run 25% faster and throw foes aside|Chạy nhanh hơn 25%, hất văng địch"],
	10:["","Two more minions|Thêm hai tay sai","A Bound Alpha with double health|Một Alpha bị trói, gấp đôi máu"],
	11:["","The cloud reaches 2 m further|Đám mây rộng thêm 2 m","Lightning runs through the cloud|Sét chạy trong đám mây"],
	14:["","Ten more scrap, once per region|Thêm 10 phế liệu, một lần mỗi khu","A turret is built from it|Dựng thêm một ụ súng"],
	2:["","A carrier and two light drones, all drones +35% damage|Drone mẹ và hai drone nhẹ, mọi drone +35% sát thương","Heavy drones with double HP and 45% more damage|Drone hạng nặng, gấp đôi máu, thêm 45% sát thương"],
	5:["","The infection spreads through the field each second|Mỗi giây lây nhiễm ra cả vùng","+5% damage per organ and heal on hits|+5% sát thương mỗi bộ phận, hồi máu khi bắn trúng"],
	8:["","Allies in the field take 40% less damage|Đồng đội trong vùng giảm 40% sát thương","+25% damage in the field, infected inside are hurt|+25% sát thương trong vùng, địch bên trong mất máu"],
	13:["","Lightning strikes twice as often, two more targets|Sét đánh nhanh gấp đôi, thêm hai địch","Restores armor and every fourth shot arcs|Hồi giáp, mỗi phát thứ tư phóng điện"]}

static func text(job,part,vi):
	if not TEXT.has(job):return ""
	return TEXT[job][part].get_slice("|",int(vi))

# The side with more of its skills. Runs with cards learn skills without nodes.
static func tally(b):
	var own=b.s.nodes
	if own.is_empty():own=range(12).filter(func(i):return b.perk(b.Talents.key(b.job,i))>0)
	var left=own.filter(func(i):return i<6).size()
	return [left,own.size()-left]

static func side(b):
	var n=tally(b)
	return int(n[1]>n[0])

# The side a card speaks for, -1 when it counts for none or for both.
static func lean(b,key):
	var out=-1
	for i in 12:
		if b.Talents.key(b.job,i)!=key:continue
		if out>=0 and out!=i/6:return -1
		out=i/6
	return out

# The branch effects belong to the ultimate, never to the basic skill.
static func branch(b,job,which):
	return b.job==job and b.s.ultimate and b.s.active>0. and side(b)==which

static func risk(b,g):return b.Talents.risk(b,g)

static func damage(b,g,z):
	var n=0.
	match b.job:
		4:n+=minf(.3,.03*(g.armor+b.s.loot[4]+b.s.gear[1]-1))
		5:if branch(b,5,1):n+=.05*g.bag.organs(g)
		6:
			n+=.02*b.s.precision
			if branch(b,6,0) and g.flat(z).distance_to(g.flat(g.player))>6.:n+=.2
		8:if branch(b,8,1):n+=.25
		12:
			if b.s.evade>0.:n+=.15
			if branch(b,12,1):n+=.45
		15:if branch(b,15,1):n+=.1*risk(b,g)
	return n

static func critical(b,g):
	if b.job==12 and b.s.evade>0.:return .1
	if branch(b,0,1):return .25
	return .01*risk(b,g) if b.job==15 else 0.

static func hit(b,g,z,crit):
	if b.job==6:
		b.s.precision=mini(PRECISION,b.s.precision+(2 if crit else 1))
		b.s.precision_time=3.5
	if (branch(b,5,1) or branch(b,9,0)) and b.s.sip<=0.:
		b.s.sip=.5
		g.heal(1.)
	if branch(b,13,1):
		b.s.surge+=1
		if b.s.surge%4==0:g.chain(g.flat(z),34,3,z)

static func killed(b,g,_z):
	if branch(b,0,0):g.ammo[g.gun]=g.capacity(g.gun)
	if branch(b,6,1):
		b.s.active=minf(9.,b.s.active+.35)
		g.dash_wait=maxf(0.,g.dash_wait-.25)

# Kills between two free items for the Gambler.
static func stake(b,g):return maxi(5,10-risk(b,g))

static func tick(b,g,dt):
	b.s.precision_time=maxf(0.,b.s.precision_time-dt)
	if b.s.precision_time<=0.:b.s.precision=0
	if branch(b,13,0):
		b.s.storm-=dt
		if b.s.storm<=0.:
			b.s.storm=1.
			g.chain(g.flat(g.player),29+b.s.discharge,6)

static func pulse(b,g):
	var p=g.flat(g.player)
	if branch(b,5,0):
		for z in g.enemies.duplicate():
			if z.poison<=0. or p.distance_to(g.flat(z))>9.:continue
			for foe in g.enemies:
				if foe!=z and g.flat(foe).distance_to(g.flat(z))<2.6:foe.poison=maxf(foe.poison,3.)
	if branch(b,9,1):b.Talents.push(g,p,2.6,10.)
	if branch(b,11,1):g.chain(p,30,5)
	if branch(b,8,1):
		for z in g.enemies.duplicate():
			if p.distance_to(g.flat(z))<b.field_radius():g.damage(z,24,p.direction_to(g.flat(z)),false,false,"SKILL")
	if branch(b,13,1) and g.armor<2:
		b.s.guard_step+=1
		if b.s.guard_step%3==0:g.armor+=1

# Fortress answers a blow. Returns radius, damage.
static func counter(b,g,radius,amount):
	if branch(b,4,0):
		if g.armor<3:g.armor+=1
		b.Talents.push(g,g.flat(g.player),radius+1.4,13.)
		return [radius+1.4,amount]
	if branch(b,4,1):
		b.s.adrenal=maxf(b.s.adrenal,2.5)
		return [radius,roundi(amount*1.8)]
	return [radius,amount]

# Damage an ally takes, after its own rules.
static func shelter(b,g,u,n):
	if branch(b,8,0) and g.flat(u.node).distance_to(g.flat(g.player))<=b.field_radius():n*=.6
	return n

static func ally(b,u):
	if u.family!=1 or b.job!=2:return 1.
	return 1.45 if branch(b,2,1) else (1.35 if branch(b,2,0) else 1.)
