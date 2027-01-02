extends RefCounted
# One row per class, one entry per node: "effect | English | Vietnamese".
# Nodes 0..5 and 6..11 are the two specializations. The order is permanent
# because checkpoints store node numbers. Effects are named, so a node can be
# rebalanced here without touching the code that applies it.
const TREE=[
	["power|+9% gun damage|+9% sát thương súng","reload|+12% reload speed|Nạp đạn nhanh hơn 12%","momentum|Kill streak lasts 6 s, stacks to 11|Chuỗi hạ địch giữ 6 giây, cộng dồn 11","freeze|Hits slow enemies|Đạn làm chậm địch","reload_power|Reloading: +31% damage, 2.4 s|Nạp xong: +31% sát thương, 2,4 giây","adrenaline|Kills: +22% fire rate, 2.5 s|Hạ địch: bắn nhanh 22%, 2,5 giây",
	"magazine|+30% magazine size|Băng đạn lớn hơn 30%","crit|+4% critical chance|+4% tỉ lệ chí mạng","critical|+18% critical damage|+18% sát thương chí mạng","execute|+34% to targets below 35% HP|+34% lên địch dưới 35% máu","elite|+21% to elites and Alphas|+21% lên tinh anh và Alpha","relentless|Hold fire: up to +22% rate|Giữ bắn: nhanh dần tới 22%"],
	["ally|+13% ally damage|Đồng đội +13% sát thương","health|+25% ally HP, +1 armor|Đồng đội +25% máu, +1 giáp","cooldown|Skill ready 1.7 s sooner|Chiêu hồi nhanh hơn 1,7 giây","extra|+1 turret per call|Mỗi lần gọi thêm 1 ụ súng","repair|Machines repair 3 HP/s|Máy tự sửa 3 máu/giây","network|Near a turret: -14% damage taken|Gần ụ súng: đỡ 14% sát thương",
	"targeting|Turrets reach further, crit more|Ụ súng bắn xa, dễ chí mạng hơn","shells|Every third turret shot explodes|Cứ 3 phát, ụ súng bắn một phát nổ","overclock|Skill: turrets fire 80% faster, 7 s|Dùng chiêu: ụ súng bắn nhanh 80%, 7 giây","blast|-16% blast, fire, acid damage|Đỡ 16% sát thương nổ, lửa, axit","siege|Allies: +30% to elites, Alphas|Đồng đội +30% lên tinh anh, Alpha","evolve|Deploys an advanced turret|Dựng ụ súng cao cấp"],
	["ally|+13% drone damage|Drone +13% sát thương","duration|Drones and skill last longer|Drone và chiêu kéo dài hơn","cooldown|Skill ready 1.7 s sooner|Chiêu hồi nhanh hơn 1,7 giây","link|+20% when drones share a target|+20% khi drone bắn chung mục tiêu","extra|+1 drone per call|Mỗi lần gọi thêm 1 drone","swarm|+7% damage per other drone|+7% sát thương mỗi drone khác",
	"airframe|Drones fly 30% faster|Drone bay nhanh hơn 30%","health|+25% drone HP, +1 armor|Drone +25% máu, +1 giáp","module|+28% drone damage|Drone +28% sát thương","inherit|Drones share more of your items|Drone nhận thêm hiệu ứng vật phẩm","priority|Drones hunt elites, +25% damage|Drone ưu tiên tinh anh, +25%","evolve|Launches an advanced drone|Thả drone cao cấp"],
	["ally|+13% squad damage|Đội +13% sát thương","health|+25% squad HP, +1 armor|Đội +25% máu, +1 giáp","cooldown|Skill ready 1.7 s sooner|Chiêu hồi nhanh hơn 1,7 giây","orders|+30% to the focused target|+30% lên mục tiêu tập trung bắn","extra|+1 soldier per call|Mỗi lần gọi thêm 1 lính","medic|A medic joins each call|Mỗi lần gọi có thêm quân y",
	"gunner|A heavy gunner joins each call|Mỗi lần gọi có thêm xạ thủ nặng","radio|+1 support call, 3 s sooner|+1 lượt yểm trợ, hồi nhanh 3 giây","airpower|Air support adds a bombing run|Yểm trợ không quân thả thêm bom","barrage|Artillery: 4 more shells|Pháo binh thêm 4 quả","supply|+2 tools, more scrap|+2 dụng cụ, thêm phế liệu","combined|Support: squad +30% damage, 10 s|Gọi yểm trợ: đội +30%, 10 giây"],
	["guard|-6% damage taken|Đỡ 6% sát thương","steadfast|Slows end twice as fast, -6% damage taken|Hết chậm nhanh gấp đôi, đỡ 6% sát thương","frame|+30 maximum HP|+30 máu tối đa","counter|Being hit: +30% damage, 4 s|Bị đánh: +30% sát thương, 4 giây","advance|Moving forward: -12% damage taken|Tiến lên: đỡ 12% sát thương","reflect|Shocks attackers|Giật điện kẻ tấn công",
	"shield|Skill grants +1 armor|Dùng chiêu: +1 giáp","close|+18% within 4 m|+18% trong 4 m","push|Hits knock enemies back|Đạn đẩy lùi địch","retaliate|Being hit releases a shockwave|Bị đánh: phát sóng xung kích","revive|Survive one fatal hit|Sống sót một đòn chí tử","convert|+7% damage per armor point|+7% sát thương mỗi điểm giáp"],
	["affinity|+3% damage per organ|+3% sát thương mỗi bộ phận","heal|Every fourth kill heals more|Mỗi 4 lần hạ hồi thêm máu","poison|Hits poison|Đạn gây độc","cooldown|Skill ready 1.7 s sooner|Chiêu hồi nhanh hơn 1,7 giây","spread|Poison jumps on kills|Độc lan khi hạ địch","acid|Hits corrode shields|Đạn ăn mòn khiên",
	"rupture|Poisoned kills burst|Địch trúng độc chết sẽ nổ","tissue|Being hit: -20% damage taken, 3 s|Bị đánh: đỡ 20% sát thương, 3 giây","regen|Recover 1 HP/s|Hồi 1 máu/giây","fusion|+6% damage per fusion, up to 5|+6% sát thương mỗi lần ghép, tối đa 5","apex|+10% per evolved gear|+10% mỗi trang bị tiến hóa","sacrifice|Thrown organs hit 50% harder|Ném bộ phận mạnh hơn 50%"],
	["crit|+4% critical chance|+4% tỉ lệ chí mạng","focus|Criticals: +4% chance, up to 5|Chí mạng: +4% tỉ lệ, cộng dồn 5","critical|+18% critical damage|+18% sát thương chí mạng","breaker|Bullets ignore shields|Đạn bỏ qua khiên","steady|Standing still: +25% damage|Đứng yên: +25% sát thương","mark|Hits mark: +18% damage, 4 s|Trúng đạn là bị đánh dấu: +18%, 4 giây",
	"range|+23% beyond 6 m|+23% ngoài 6 m","pierce|Bullets pierce one more|Đạn xuyên thêm một địch","rate|+7% fire rate|+7% tốc độ bắn","evasive|After a dash: +30% damage, 2 s|Sau khi lướt: +30%, 2 giây","elite|+21% to elites and Alphas|+21% lên tinh anh và Alpha","perfect|+40% to targets at full HP|+40% lên địch còn đầy máu"],
	["blasting|+15% explosion damage|+15% sát thương nổ","radius|+14% blast radius|+14% bán kính nổ","blast|-16% blast, fire, acid damage|Đỡ 16% sát thương nổ, lửa, axit","payload|Launched shells: +25% damage|Đạn phóng: +25% sát thương","fragments|Explosions throw fragments|Vụ nổ văng mảnh trúng thêm địch","delay|Shells leave a second charge|Đạn để lại khối nổ thứ hai",
	"extra|+1 skill bomblet pair|Chiêu thêm 2 quả nổ","breach|+25% to explosions and walls|+25% cho vụ nổ và phá tường","chainblast|Blown-up enemies explode|Địch chết vì nổ sẽ phát nổ","embers|Explosions set enemies on fire|Vụ nổ đốt cháy địch","shockwave|Explosions hurl enemies away|Vụ nổ hất văng địch","elite|+21% gun damage to elites|Súng +21% lên tinh anh"],
	["heal|Every fourth kill heals more|Mỗi 4 lần hạ hồi thêm máu","recovery|+30% healing received|Hồi máu nhiều hơn 30%","aid|Below 35% HP: heal 40, once per zone|Dưới 35% máu: hồi 40, một lần mỗi khu","regen|Recover 1 HP/s|Hồi 1 máu/giây","radius|Larger healing field|Vùng hồi máu rộng hơn","repair|Allies recover 3 HP/s|Đồng đội hồi 3 máu/giây",
	"shield|Skill grants +1 armor|Dùng chiêu: +1 giáp","stimulant|Healing: +22% fire rate, 3 s|Khi hồi máu: bắn nhanh 22%, 3 giây","overheal|Excess healing becomes armor|Máu thừa chuyển thành giáp","frame|+30 maximum HP|+30 máu tối đa","revive|Survive one fatal hit|Sống sót một đòn chí tử","cooldown|Skill ready 1.7 s sooner|Chiêu hồi nhanh hơn 1,7 giây"],
	["rage|Gain rage 50% faster|Tích cuồng nộ nhanh hơn 50%","close|+18% within 4 m|+18% trong 4 m","heal|Every fourth kill heals more|Mỗi 4 lần hạ hồi thêm máu","guard|-6% damage taken|Đỡ 6% sát thương","bleed|Hits cause bleeding|Đạn gây chảy máu","hunter|Hits on bleeding targets heal|Bắn địch chảy máu hồi máu",
	"execute|+34% to targets below 35% HP|+34% lên địch dưới 35% máu","push|Hits knock enemies back|Đạn đẩy lùi địch","sprint|Kills: +18% speed, 2.5 s|Hạ địch: chạy nhanh 18%, 2,5 giây","rate|+7% fire rate|+7% tốc độ bắn","revive|Survive one fatal hit|Sống sót một đòn chí tử","fury|Below 40% HP: +30% damage|Dưới 40% máu: +30% sát thương"],
	["biomass|Raise after 5 kills instead of 7|Hạ 5 con là dựng được xác, thay vì 7","cooldown|Skill ready 1.7 s sooner|Chiêu hồi nhanh hơn 1,7 giây","health|+25% minion HP, +1 armor|Tay sai +25% máu, +1 giáp","ally|+13% minion damage|Tay sai +13% sát thương","extra|+1 minion per call|Mỗi lần gọi thêm 1 tay sai","swarm|+7% damage per other minion|+7% sát thương mỗi tay sai khác",
	"inherit|Minions share more of your items|Tay sai nhận thêm hiệu ứng vật phẩm","alpha|Skill brings a Bound Alpha|Chiêu gọi thêm một Alpha bị trói","heavy|Raised infected are heavies|Xác dựng dậy là loại hạng nặng","plague|Minion attacks poison|Đòn của tay sai gây độc","burst|Fallen minions explode|Tay sai gục xuống sẽ nổ","evolve|Skill summons advanced minions|Chiêu gọi tay sai cao cấp"],
	["chem|+40% burn, bleed, poison damage|+40% sát thương cháy, chảy máu, độc","duration|Skill lasts 1.8 s longer|Chiêu kéo dài thêm 1,8 giây","poison|Hits poison|Đạn gây độc","acid|Hits corrode shields|Đạn ăn mòn khiên","spread|Poison jumps on kills|Độc lan khi hạ địch","blast|-16% blast, fire, acid damage|Đỡ 16% sát thương nổ, lửa, axit",
	"reaction|Burning poisoned targets explode|Địch vừa cháy vừa độc sẽ nổ","burn|Hits set targets on fire|Đạn đốt cháy địch","shock|Criticals arc to others|Chí mạng phóng điện lan","freeze|Hits slow enemies|Đạn làm chậm địch","catalyst|Status kills cut 0.6 s of cooldown|Hạ bằng hiệu ứng: chiêu hồi nhanh 0,6 giây","synthesis|The cloud also burns and chills|Đám mây gây thêm cháy và lạnh"],
	["dash|Dash recovers 22% faster|Lướt hồi nhanh hơn 22%","cooldown|Skill ready 1.7 s sooner|Chiêu hồi nhanh hơn 1,7 giây","evasive|After a dash: +30% damage, 2 s|Sau khi lướt: +30%, 2 giây","step|Dash 35% further|Lướt xa hơn 35%","charge|Hold a second dash|Giữ thêm một lần lướt","decoy|Skill leaves a decoy|Chiêu để lại mồi nhử",
	"speed|+4.5% movement speed|+4,5% tốc độ chạy","ambush|After a dash: +50% to healthy targets|Sau khi lướt: +50% lên địch đầy máu","escape|Criticals ready the dash sooner|Chí mạng rút ngắn hồi lướt","phase|Dashing through enemies cuts them|Lướt xuyên địch gây sát thương","trail|Dashes leave a burning trail|Lướt để lại vệt lửa","evasion|15% chance to avoid a hit|15% cơ hội tránh đòn"],
	["storage|Store 18 energy instead of 12|Chứa 18 năng lượng thay vì 12","voltage|+30% arc damage|+30% sát thương điện","cooldown|Skill ready 1.7 s sooner|Chiêu hồi nhanh hơn 1,7 giây","static|Nearby enemies are slowed every second|Địch gần bị chậm mỗi giây","reach|Arcs jump to 2 more|Tia điện lan thêm 2 địch","shock|Criticals arc to others|Chí mạng phóng điện lan",
	"storm|EMP deals burst damage|EMP gây thêm sát thương","shield|Skill grants +1 armor|Dùng chiêu: +1 giáp","discharge|Losing armor releases lightning|Mất giáp sẽ phóng sét","rate|+7% fire rate|+7% tốc độ bắn","radius|Larger electrical field|Vùng điện rộng hơn","reactor|Generate 1 energy per second|Tự nạp 1 năng lượng mỗi giây"],
	["supply|+2 tools, more scrap|+2 dụng cụ, thêm phế liệu","salvager|Loot sites pay 50% more scrap|Lục đồ được thêm 50% phế liệu","scan|Reveal the area for 40 s|Quét khu vực 40 giây","stash|An extra item in every new zone|Thêm một món khi vào khu mới","detect|Scan each new zone|Quét khi vào mỗi khu","quality|25% chance of a second item|25% cơ hội nhận món thứ hai",
	"bounty|Elites pay 6 scrap|Tinh anh cho 6 phế liệu","craft|Upgrades cost 2 less|Nâng cấp rẻ hơn 2","harvest|Elites drop an organ, 35%|Tinh anh rơi bộ phận, 35%","adapt|+2.5% damage per gear level|+2,5% sát thương mỗi cấp trang bị","workshop|Evolve gear without a part|Tiến hóa trang bị không cần bộ phận","aid|Below 35% HP: heal 40, once per zone|Dưới 35% máu: hồi 40, một lần mỗi khu"],
	["crit|+4% critical chance|+4% tỉ lệ chí mạng","reroll|+2 route rerolls|+2 lần đổi đường","hedge|-3% damage taken per risk|Đỡ 3% sát thương mỗi điểm rủi ro","odds|Skill pays out 85% of the time|Chiêu ăn 85% số lần","stash|An extra item in every new zone|Thêm một món khi vào khu mới","quality|25% chance of a second item|25% cơ hội nhận món thứ hai",
	"revive|Survive one fatal hit|Sống sót một đòn chí tử","corrupt|+5% damage per risk|+5% sát thương mỗi điểm rủi ro","cashout|Leaving a zone pays 4 scrap per risk|Rời khu nhận 4 phế liệu mỗi điểm rủi ro","rate|+7% fire rate|+7% tốc độ bắn","harvest|Elites drop an organ, 35%|Tinh anh rơi bộ phận, 35%","final|Below 35% HP: +35% damage|Dưới 35% máu: +35% sát thương"]]
const EXPLOSIVE=["BLAST","SKILL","GRENADE LAUNCHER","ROCKET TUBE","CLUSTER MORTAR","DELAY","CHAIN"]

static func key(job,i):return TREE[job][i].get_slice("|",0)
static func text(job,i,vi):return TREE[job][i].get_slice("|",2 if vi else 1)

static func risk(b,g):return mini(6,g.op.s.risk+b.s.bank)

# Bonus for direct gun hits, added to the shared total in skills.gd.
static func damage(b,g,z):
	var s=b.s
	var p=s.perk
	var n=.004*s.rage
	# What a recon drone points at takes more, see squad.spot().
	if z.get_meta("spotted",0.)>g.run_time_total:n+=.15
	if not p:return n
	var hp=g.player.health/g.max_health()
	if p.has("affinity"):n+=.03*g.bag.organs(g)
	if p.has("fusion"):n+=.06*mini(5,g.op.s.mutations)
	if p.has("apex"):n+=.1*s.gear.count(4)
	if p.has("adapt"):n+=.025*(s.gear.reduce(func(a,v):return a+v,0)-s.gear.size())
	if p.has("counter") and s.counter>0.:n+=.3
	if p.has("convert"):n+=.07*mini(5,g.armor)
	if p.has("steady") and g.walking.length()<.1:n+=.25
	if p.has("mark") and z.get_meta("marked",0.)>g.run_time_total:n+=.18
	if s.evade>0.:
		if p.has("evasive"):n+=.3
		if p.has("ambush") and z.health>=z.vitality:n+=.5
	if p.has("perfect") and z.health>=z.vitality:n+=.4
	if p.has("fury") and hp<.4:n+=.3
	if p.has("final") and hp<.35:n+=.35
	if p.has("corrupt"):n+=.05*risk(b,g)
	return n

static func hit(b,g,z,critical):
	var s=b.s
	var p=s.perk
	if b.job==9:s.rage=minf(100.,s.rage+(4. if g.flat(z).distance_to(g.flat(g.player))<5. else 1.5)*(1.5 if p.has("rage") else 1.))
	if critical:
		if p.has("focus"):
			s.focus=mini(5,s.focus+1)
			s.focus_time=4.
		if p.has("escape"):g.dash_wait=maxf(0.,g.dash_wait-.12)
	if z.health<=0:return
	if p.has("mark"):z.set_meta("marked",g.run_time_total+4.)
	if p.has("hunter") and z.bleed>0. and s.sip<=0.:
		s.sip=.5
		g.heal(1.)
	if p.has("reaction") and z.poison>0. and z.burning>0. and s.react<=0.:
		s.react=.6
		z.poison=0.
		g.fx_field.ignite(g,g.flat(z),1.6)
		g.blast(g.flat(z),2.2,34,null,"REACTION")

static func resist(b,g):
	var s=b.s
	var p=s.perk
	var n=0.
	if p.has("steadfast"):n+=.06
	if p.has("advance") and g.walking.dot(g.aim)>.2:n+=.12
	if p.has("tissue") and s.tissue>0.:n+=.2
	if p.has("hedge"):n+=.03*risk(b,g)
	if p.has("network"):
		for u in g.op.team.units:
			if u.family==0 and u.hp>0 and g.flat(u.node).distance_to(g.flat(g.player))<4.5:return n+.14
	return n

# After a hit lands on armor or HP. Never during a dodge or a full block.
static func struck(b,g,armored):
	var s=b.s
	var p=s.perk
	var at=g.flat(g.player)
	if b.job==9:s.rage=minf(100.,s.rage+14.)
	if p.has("counter"):s.counter=4.
	if p.has("tissue"):s.tissue=3.
	if p.has("discharge") and armored:g.chain(at,34,4)
	if p.has("retaliate") and s.riposte<=0.:
		s.riposte=4.
		g.blast(at,3.2,28,null,"COUNTER")
		push(g,at,3.2,11.)
	if p.has("aid") and g.player.health>0. and g.player.health<g.max_health()*.35:
		var window=4+g.op.s.tier if g.op.s.endless else g.room
		if s.relief!=window:
			s.relief=window
			g.heal(40.)
			g.notify_player("EMERGENCY SUPPLIES    /    +40 HP")

static func push(g,at,r,force):
	for z in g.enemies:
		if z.kind!=7 and g.flat(z).distance_to(at)<r:z.knock=at.direction_to(g.flat(z))*force

static func killed(b,g,z):
	var s=b.s
	var p=s.perk
	var at=g.flat(z)
	var how=z.get_meta("last_hit","")
	if b.job==9:s.rage=minf(100.,s.rage+(9. if p.has("rage") else 6.))
	if p.has("adrenaline"):s.adrenal=maxf(s.adrenal,2.5)
	if p.has("sprint"):s.haste=2.5
	if p.has("catalyst") and how in ["STATUS","REACTION"]:s.cool=maxf(0.,s.cool-.6)
	if z.has_meta("elite"):
		if p.has("bounty"):g.scrap+=6
		if p.has("harvest") and g.op.loot_rng.randf()<.35:g.drop(at,b.Adapt.organ(g,z))
	# A kill made by one of these blasts must not start another.
	if s.nested:return
	s.nested=true
	if p.has("rupture") and z.poison>0.:
		g.blast(at,2.4,30,z,"INFECTION")
		for foe in g.enemies:
			if g.flat(foe).distance_to(at)<2.4:foe.poison=maxf(foe.poison,2.)
	if p.has("chainblast") and how in EXPLOSIVE:
		g.fx_field.ignite(g,at,1.7)
		g.burst(at,.5,true)
		g.blast(at,2.5,48,z,"CHAIN")
	s.nested=false

# Called once per player explosion. Follow-up damage uses its own sources.
static func exploded(b,g,at,r,amount,source):
	var p=b.s.perk
	if p.has("embers"):
		for z in g.enemies:
			if g.flat(z).distance_to(at)<r+.4:z.burning=maxf(z.burning,2.6)
	if p.has("shockwave"):push(g,at,r+.6,14.)
	if p.has("fragments"):
		var hits=0
		for z in g.enemies.duplicate():
			var d=g.flat(z).distance_to(at)
			if hits>=4 or d<r or d>r+3.6 or g.shot_limit(at,at.direction_to(g.flat(z)),d)<d-.1:continue
			hits+=1
			g.beam(g.surface(at,.7),z.position+Vector3.UP,.04,"ffb25a",.1)
			g.damage(z,roundi(amount*.35),at.direction_to(g.flat(z)),false,false,"FRAGMENT")
	if p.has("delay") and source in ["GRENADE LAUNCHER","CLUSTER MORTAR","SKILL"]:g.lob(at,at,roundi(amount*.45),.85,"DELAY")

static func tick(b,g,dt):
	var s=b.s
	for timer in ["counter","tissue","haste","evade","riposte","focus_time","sip","react","overclock","combined"]:s[timer]=maxf(0.,s[timer]-dt)
	if s.focus_time<=0.:s.focus=0
	s.rage=maxf(0.,s.rage-dt*(3. if s.active>0. else 7.))
	s.sustain=minf(1.5,s.sustain+dt) if g.firing and g.reload_time<=0. else maxf(0.,s.sustain-dt*3.)
	if s.perk.has("steadfast"):g.op.s.slow=maxf(0.,g.op.s.slow-dt)
	if g.dash_wait<=0.:s.spare_dash=true
	for mark in s.trail.duplicate():
		mark[1]-=dt
		if mark[1]<=0.:s.trail.erase(mark)
		else:
			for z in g.enemies:
				if g.flat(z).distance_squared_to(mark[0])<1.2:z.burning=maxf(z.burning,1.6)
			mark[2]-=dt
			if mark[2]<=0.:
				mark[2]=.16
				g.pyro.flame(g.surface(mark[0],.2),.62)
	if g.dash_time>0.:
		var at=g.flat(g.player)
		if s.perk.has("trail") and (not s.trail or at.distance_to(s.trail[-1][0])>.8):s.trail.append([at,2.4,0.])
		if s.perk.has("phase"):
			for z in g.enemies.duplicate():
				if z.get_meta("cut",0)!=s.dashes and g.flat(z).distance_to(at)<1.25:
					z.set_meta("cut",s.dashes)
					g.damage(z,58,g.dash_dir,false,false,"PHASE")

static func pulse(b,g):
	var s=b.s
	var p=s.perk
	if p.has("reactor"):s.energy=mini(b.storage(),s.energy+1)
	if p.has("static"):
		for z in g.enemies:
			if z.kind!=7 and g.flat(z).distance_to(g.flat(g.player))<3.6:z.frozen=maxf(z.frozen,.3)

static func arrive(b,g):
	if b.perk("stash"):b.smart_loot(g)
	if b.perk("detect"):g.op.s.scan=40.
	b.s.trail=[]
	b.s.sustain=0.

# Multipliers for friendly units. The gun-hit path is never used by allies.
static func ally(b,g,u,foe):
	var p=b.s.perk
	var team=g.op.team
	var n=b.Identity.ally(b,u)
	var tough=foe.kind==7 or foe.has_meta("elite")
	if p.has("siege") and tough:n+=.3
	if b.s.combined>0. and u.family==2:n+=.3
	if p.has("orders") and team.command==2 and foe==team.target:n+=.3
	if u.family==1:
		if p.has("module"):n+=.28
		if p.has("priority") and tough:n+=.25
		if p.has("link") and team.units.any(func(o):return o!=u and o.family==1 and o.brain.foe==foe):n+=.2
	if p.has("swarm") and u.family==(3 if b.job==10 else 1):
		n+=.07*(mini(6,team.units.filter(func(o):return o.family==u.family).size())-1)
	return n
