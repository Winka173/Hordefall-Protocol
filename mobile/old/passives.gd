extends RefCounted
# Thirty passive items. Ids 0..7 are the original ones and keep their places in
# old saves. Every bonus grows more slowly with each stack or has a cap, and
# three of a kind add one extra effect.
const Adapt=preload("res://old/adaptation.gd")
const CORE=8
const LOOT=["JACKETED ROUNDS","FAST MAG","OPTICS","MED GEL","KEVLAR","CAPACITOR","LIGHT FRAME","RECOVERY CHIP",
	"BARBED ROUNDS","PHOSPHOR TIPS","COOLANT FLASK","VENOM VIAL","TRAUMA PLATE","SPRING SOLES","SHRAPNEL POUCH","SCRAP MAGNET",
	"FIELD WELDER","SIGNAL BOOSTER","TRIGGER SPRING","TRACER ROUNDS","DRUM MAG","BLOOD PACK","BAYONET","GHILLIE WRAP",
	"CARBON FILTER","DOG TAGS","LOADED DICE","SPORE POD","RAZOR VEST","GROUND COIL"]
# effect | effect of three | the same in Vietnamese
const TEXT=[
	"+6% gun and ally damage|Hits strip 8 shield|+6% sát thương súng và đồng đội|Đạn bóc thêm 8 khiên",
	"Reload faster|Reloading: +20% damage, 3 s|Nạp đạn nhanh hơn|Nạp xong: +20% sát thương, 3 giây",
	"+2.5% critical chance|+12% beyond 8 m|+2,5% tỉ lệ chí mạng|+12% ngoài 8 m",
	"Every fourth kill heals 1 HP|Below 30% HP: heal 30, once per zone|Mỗi 4 lần hạ hồi 1 máu|Dưới 30% máu: hồi 30, một lần mỗi khu",
	"Take less damage|+1 armor in every new zone|Đỡ bớt sát thương|+1 giáp khi vào khu mới",
	"Criticals arc to others|Arcs jump to one more|Chí mạng phóng điện lan|Tia điện lan thêm một địch",
	"+3% movement speed|Dashing shoves enemies|+3% tốc độ chạy|Lướt xô ngã địch",
	"Skill ready 1 s sooner|Skill: +22% fire rate, 2.5 s|Chiêu hồi nhanh hơn 1 giây|Dùng chiêu: bắn nhanh 22%, 2,5 giây",
	"Criticals cause bleeding|+12% to bleeding targets|Chí mạng gây chảy máu|+12% lên địch chảy máu",
	"Every tenth hit ignites|Burning kills spread fire|Mỗi 10 phát trúng gây cháy|Địch cháy chết sẽ lan lửa",
	"Reloading chills nearby enemies|+12% to frozen targets|Nạp xong làm chậm địch gần|+12% lên địch bị đóng băng",
	"Kills poison the nearest enemy|-6% damage near poisoned foes|Hạ địch truyền độc sang con gần nhất|Đỡ 6% sát thương khi gần địch trúng độc",
	"Hits over 18 lose 3 HP|A heavy hit returns 1 armor, every 25 s|Đòn trên 18 đỡ được 3 máu|Đòn nặng trả lại 1 giáp, mỗi 25 giây",
	"Dash recovers faster|After a dash: +18% speed, 2 s|Lướt hồi nhanh hơn|Sau khi lướt: chạy nhanh 18%, 2 giây",
	"+8% explosion damage|+10% blast radius|+8% sát thương nổ|+10% bán kính nổ",
	"Extra scrap every 12 kills|+6 scrap in every new zone|Thêm phế liệu mỗi 12 lần hạ|+6 phế liệu khi vào khu mới",
	"Allies recover 1 HP/s|+10% ally damage|Đồng đội hồi 1 máu/giây|+10% sát thương đồng đội",
	"A support call every 130 kills|Never enter a zone without a call|Thêm một lượt yểm trợ mỗi 130 lần hạ|Luôn có ít nhất một lượt khi vào khu",
	"+3% fire rate|Last quarter of a magazine: +15% more|+3% tốc độ bắn|Phần tư băng cuối: bắn nhanh thêm 15%",
	"Last quarter of a magazine: +9% damage|The last round is always critical|Phần tư băng cuối: +9% sát thương|Viên cuối luôn chí mạng",
	"+6% magazine size|Criticals return a round|Băng đạn lớn hơn 6%|Chí mạng trả lại một viên",
	"+6 maximum HP|+25% healing below half HP|+6 máu tối đa|Dưới nửa máu: hồi thêm 25%",
	"+7% within 3.5 m|Close kills heal 2 HP|+7% trong 3,5 m|Hạ địch ở gần hồi 2 máu",
	"Standing still: -5% damage taken|Standing still: +10% critical chance|Đứng yên: đỡ 5% sát thương|Đứng yên: +10% tỉ lệ chí mạng",
	"-12% acid, fire and blast damage|Slows end twice as fast|Đỡ 12% sát thương axit, lửa, nổ|Hết bị chậm nhanh gấp đôi",
	"Each elite killed: +0.3% damage|Elites pay 3 scrap|Mỗi tinh anh đã hạ: +0,3% sát thương|Tinh anh cho 3 phế liệu",
	"6% chance of a second elite item|+1 reroll in every new zone|6% cơ hội nhận thêm món từ tinh anh|+1 lần đổi khi vào khu mới",
	"Every 14th kill bursts into spores|Spore bursts heal 2 HP|Mỗi 14 lần hạ nổ bào tử|Bào tử nổ hồi 2 máu",
	"Being hit cuts nearby enemies|The cuts keep bleeding|Bị đánh sẽ cứa địch ở gần|Vết cứa gây chảy máu",
	"Dashing arcs to 2 enemies|One more arc, and it slows|Lướt phóng điện sang 2 địch|Thêm một tia, làm chậm địch"]
# Synergy tags. A later item only counts once two of it are stacked.
const TAG=[32,2048,128,64,16,1,2048,512, 8,2,256,4,16,2048,32,512,512,512,2048,128,32,64,8,16,64,128,128,1024,16,1]
# Two items that suit each class best, weighted up by drops, never guaranteed.
const AFFINITY=[[18,20,19],[16,15,17],[16,10,25],[17,16,14],[12,28,21],[27,21,8],[19,23,25],[14,9,20],[21,24,16],[22,8,21],[27,11,16],[11,9,24],[13,29,19],[29,10,16],[15,25,26],[26,25,15]]
# The same order as Focus.TITLES.
const FAVOR=[[],[29,17],[9,14],[10,23],[27,11,8],[16,15],[17,25],[12,23,28],[19,18,25],[14,20]]
var g
var still=0.
var shots=0
var hits=0
var refund=0.
var ammo=[-1,0]
var plate=0.
var nested=false
var known={}

static func text(id,vi,part=0):return TEXT[id].get_slice("|",part+(2 if vi else 0))
static func n(b,id):return b.count(id)
static func three(b,id):return b.count(id)>=3
# cap * (1 - k^stacks): the first stack is worth most.
static func grow(b,id,cap,k):return cap*(1.-pow(k,b.count(id)))

# Which item a drop turns into. The original pick is still made first, so the
# run's own number sequence and older saves stay as they were.
static func widen(b,game,item):
	if not game.op.tactics.paired(game) or item==3 and game.player.health<60.:return item
	var rng=RandomNumberGenerator.new()
	rng.seed=hash("%d.%d.%d.%d"%[game.run_seed,game.room,game.op.loot_rng.state,b.total()])
	if rng.randf()<.34:return item
	return pick(b,game,rng)

static func pick(b,game,rng,skip=[]):
	var mask=Adapt.tags(game)
	var weights=[]
	var sum=0.
	for id in LOOT.size():
		var w=1.
		var have=b.count(id)
		if id in skip or id==17 and game.op.Rules.active(game.op.s,game.op.Rules.ISOLATED):w=0.
		if id in AFFINITY[b.job]:w*=2.2
		if id in FAVOR[game.op.s.preference]:w*=2.
		if mask&TAG[id]:w*=1.25
		if have in [1,2]:w*=1.9
		elif have>=5:w*=.45
		weights.append(w)
		sum+=w
	var roll=rng.randf()*sum
	for id in weights.size():
		roll-=weights[id]
		if roll<=0. and weights[id]>0.:return id
	return 0

func low_mag(share=.25):
	return g!=null and g.reload_time<=0. and g.ammo[g.gun]<maxi(1,ceili(g.capacity(g.gun)*share))

func damage(b,game,z,dist):
	var bonus=0.
	if three(b,2) and dist>8.:bonus+=.12
	if three(b,8) and z.bleed>0.:bonus+=.12
	if three(b,10) and z.frozen>0.:bonus+=.12
	if n(b,19) and low_mag():bonus+=minf(.45,.09*n(b,19))
	if dist<3.5:bonus+=minf(.35,.07*n(b,22))
	if n(b,25):bonus+=minf(.24,.003*n(b,25)*mini(20,game.op.s.elite+3*game.op.s.bosses))
	return bonus

func crit(b):
	var bonus=.1 if still>.35 and three(b,23) else 0.
	if three(b,19) and g!=null and g.reload_time<=0. and g.ammo[g.gun]==0:bonus+=1.
	return bonus

func rate(b):return grow(b,18,.17,.82)+(.15 if three(b,18) and low_mag() else 0.)
func magazine(b):return 1.+minf(.36,.06*n(b,20))
func health(b):return minf(42.,6.*n(b,21))
func explosive(b):return grow(b,14,.42,.81)
func radius(b):return .1 if three(b,14) else 0.
func ally(b):return .1 if three(b,16) else 0.
func healing(b,game):return 1.25 if three(b,21) and game.player.health<game.max_health()*.5 else 1.

func resist(b,game,reason):
	var bonus=minf(.2,.05*n(b,23)) if still>.35 else 0.
	if reason in ["ACID","FIRE","BLAST"]:bonus+=grow(b,24,.42,.71)
	if three(b,11):
		var p=game.flat(game.player)
		for z in game.enemies:
			if z.poison>0. and game.flat(z).distance_squared_to(p)<16.:
				bonus+=.06
				break
	return bonus

func absorb(b,game,amount):
	if amount<=18 or not n(b,12):return amount
	if three(b,12) and plate<=0. and game.armor<3:
		plate=25.
		game.armor+=1
	return maxi(12,amount-mini(12,3*n(b,12)))

func hit(b,game,z,critical):
	if three(b,0) and z.shield>0. and z.kind!=7:
		z.shield=maxf(0.,z.shield-8.)
		if z.shield==0. and z.guard:z.guard.visible=false
	if critical and three(b,20) and refund<=0. and game.reload_time<=0.:
		refund=.12
		game.ammo[game.gun]=mini(game.capacity(game.gun),game.ammo[game.gun]+1)
	if z.health<=0:return
	if critical and n(b,8):z.bleed=maxf(z.bleed,.8+.4*mini(6,n(b,8)))
	if n(b,9):
		hits+=1
		if hits>=maxi(4,12-2*n(b,9)):
			hits=0
			z.burning=maxf(z.burning,2.1)

func killed(b,game,z):
	var at=game.flat(z)
	var close=at.distance_to(game.flat(game.player))<3.5
	var credited=game.kills-game.op.s.unpaid
	if n(b,15) and credited%maxi(6,14-2*n(b,15))==0:game.scrap+=1
	if n(b,17) and credited%maxi(70,145-15*n(b,17))==0 and not game.op.Rules.active(game.op.s,game.op.Rules.ISOLATED):
		game.op.s.calls+=1
		game.notify_player("SUPPORT CALL    +1")
	if z.has_meta("elite") and three(b,25):game.scrap+=3
	if close and three(b,22) and game.hurt<=0. and game.player.health>0.:game.heal(2.)
	if n(b,11):
		var foe=game.nearest(at,3.6,z)
		if foe:foe.poison=maxf(foe.poison,1.+.5*mini(6,n(b,11)))
	if three(b,9) and z.burning>0.:
		for foe in game.enemies:
			if game.flat(foe).distance_squared_to(at)<4.4:foe.burning=maxf(foe.burning,1.6)
	if n(b,27) and not nested and credited%maxi(6,16-2*n(b,27))==0:
		nested=true
		game.burst(at,.32,true)
		for foe in game.enemies:
			if game.flat(foe).distance_squared_to(at)<6.:foe.poison=maxf(foe.poison,2.)
		game.blast(at,2.4,18+4*mini(8,n(b,27)),z,"SPORES")
		if three(b,27):game.heal(2.)
		nested=false

# A second item from an elite uses its own numbers and never repeats itself.
func lucky(b,game):
	if not n(b,26):return
	var rng=RandomNumberGenerator.new()
	rng.seed=hash("dice.%d.%d.%d"%[game.run_seed,game.kills,b.total()])
	if rng.randf()<grow(b,26,.24,.75):b.loot(game,pick(b,game,rng))

func struck(b,game):
	var at=game.flat(game.player)
	if n(b,28):
		if three(b,28):
			for z in game.enemies:
				if game.flat(z).distance_to(at)<2.7:z.bleed=maxf(z.bleed,2.)
		game.blast(at,2.7,12+7*mini(8,n(b,28)),null,"RAZOR VEST")
	if three(b,3) and game.player.health>0. and game.player.health<game.max_health()*.3:
		var window=4+game.op.s.tier if game.op.s.endless else game.room
		if b.s.first_aid!=window:
			b.s.first_aid=window
			game.heal(30.)
			game.notify_player("MED GEL    /    +30 HP")

func reloaded(b,game):
	if not n(b,10):return
	var at=game.flat(game.player)
	for z in game.enemies:
		if game.flat(z).distance_to(at)<3.4:z.frozen=maxf(z.frozen,.35+.22*mini(6,n(b,10)))

func dashed(b,game):
	game.dash_wait*=1.-grow(b,13,.3,.78)
	if three(b,13):b.s.haste=maxf(b.s.haste,2.)
	if n(b,29):
		var at=game.flat(game.player)
		game.chain(at,12+5*mini(8,n(b,29)),2+int(three(b,29)))
		if three(b,29):
			for z in game.enemies:
				if z.kind!=7 and game.flat(z).distance_to(at)<3.2:z.frozen=maxf(z.frozen,.6)

func activated(b):
	if three(b,7):b.s.adrenal=maxf(b.s.adrenal,2.5)

func arrive(b,game):
	if three(b,4):game.armor=mini(4,game.armor+1)
	if three(b,15):game.scrap+=6
	if three(b,17) and game.op.s.calls<1 and not game.op.Rules.active(game.op.s,game.op.Rules.ISOLATED):game.op.s.calls=1
	if three(b,26):game.op.s.rerolls=mini(4,game.op.s.rerolls+1)

func tick(b,game,dt):
	g=game
	still=still+dt if game.walking.length()<.1 and game.dash_time<=0. else 0.
	refund=maxf(0.,refund-dt)
	plate=maxf(0.,plate-dt)
	if three(b,24):game.op.s.slow=maxf(0.,game.op.s.slow-dt)
	# Rounds fired, read from the magazine so every weapon counts the same way.
	var now=game.ammo[game.gun]
	if ammo[0]==game.gun and now<ammo[1]:b.Pacts.fired(b,game,ammo[1]-now)
	ammo=[game.gun,now]

func pulse(b,game):
	preload("res://old/codex.gd").watch(b,game)
	if n(b,16):
		for u in game.op.team.units:
			if u.hp>0:u.hp=mini(u.maxhp,u.hp+mini(5,n(b,16)))
