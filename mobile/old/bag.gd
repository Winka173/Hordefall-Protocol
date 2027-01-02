extends RefCounted
# What a run carries: guns, one bag of gun parts, armor, boots, the leftover
# tray and the cards. Everything lives in op.s.bag, so checkpoints keep it.
#
# For screens (read state through `s`, change it only through these calls):
#   slots()                 -> [[key,EN,VI]...] key: core form grip under nade
#   fitted(key)             -> [id,rank] or null
#   s.hold                  -> [[id,rank]...] in the bag, hold_cap() places
#   s.tray                  -> [{kind,id,rank,lock}...] kind: item gun gear
#   s.guns                  -> [{id,tier,shell}...], gun_cap() places
#   accepts(key,id)         -> does the slot take this item
#   place(g,key,i)          -> bag item i into a slot, the old one goes back
#   strip(g,key)            -> slot into bag (or tray when full)
#   stow(g,i) / toss(g,i)   -> tray item i into bag / bag item i to tray
#   take_back(g,i)          -> a gun or gear from the tray is used again
#   lock(i)                 -> keep a tray row from being scrapped
#   scrap(g,i) / scrap_all(g) and worth(row)
#   price(what) / buy(g,what,arg) what: gun armor boots pack heal
#   can_merge() / merge(g,a,b) -> gun index a keeps its body, b is eaten
#   cards(g) / pick(g,i)    -> three card rows [key,EN,VI,textEN,textVI]
#   leave_check()           -> locked rows that still need a place
const Talents=preload("res://old/talents.gd")
const Look=preload("res://old/bag_look.gd")
const RARE=["d8d4c4","56a8f5","b46bf0","f5b81f"]
const RARE_NAME=[["COMMON","THƯỜNG"],["FINE","TỐT"],["RARE","HIẾM"],["ALPHA","ALPHA"]]
const SLOTS=[["core","BARREL","NÒNG"],["form","BODY","THÂN"],["grip","GRIP","BÁNG"],["under","UNDER","DƯỚI NÒNG"],["nade","GRENADE","LỰU ĐẠN"]]
# slot, value, rarity, living, picture among the grafts, names, effect. The order is permanent.
const ITEMS=[
	["core",[0],1,true,14,"Flame Gland","Tuyến Lửa","Shots burn","Đạn gây cháy"],
	["core",[1],1,true,11,"Raw Nerve","Dây Thần Kinh","Shots shock","Đạn giật điện"],
	["core",[2],1,true,16,"Frost Organ","Nội Tạng Băng","Shots freeze","Đạn đóng băng"],
	["core",[3],1,true,3,"Bile Sac","Túi Axit","Shots corrode","Đạn ăn mòn"],
	["core",[0],1,false,-1,"Fuel Can","Bình Xăng","Shots burn","Đạn gây cháy"],
	["core",[1],1,false,-1,"Coil","Cuộn Dây","Shots shock","Đạn giật điện"],
	["core",[2],1,false,-1,"Nitrogen Tank","Bình Nitơ","Shots freeze","Đạn đóng băng"],
	["core",[3],1,false,-1,"Acid Tank","Bình Axit","Shots corrode","Đạn ăn mòn"],
	["form",[0],0,true,7,"Tendon","Gân","Shots bounce","Đạn nảy"],
	["form",[1],2,true,13,"Parasite Core","Lõi Ký Sinh","Hits spread, kills hatch","Trúng thì lan, hạ thì nở con non"],
	["form",[2],1,true,1,"Screamer","Đầu Gào","Shots pierce, the last one screams","Đạn xuyên, viên cuối là tiếng thét"],
	["form",[3],2,true,15,"Volatile Organ","Nội Tạng Nổ","Hits explode","Trúng thì nổ"],
	["form",[4],1,true,10,"Spine","Cột Sống","Hits split","Trúng thì tách"],
	["form",[0],0,false,-1,"Rubber Rounds","Đạn Cao Su","Shots bounce","Đạn nảy"],
	["form",[2],1,false,-1,"Steel Core","Lõi Thép","Shots pierce","Đạn xuyên"],
	["form",[4],1,false,-1,"Flared Muzzle","Nòng Loe","Hits split","Trúng thì tách"],
	["form",[3],2,false,-1,"Blast Charge","Thuốc Nổ","Hits explode","Trúng thì nổ"],
	["grip","arm",0,true,0,"Spare Arm","Tay Thừa","Fires your other gun","Tự bắn khẩu súng còn lại"],
	["grip","lung",0,true,9,"Lung","Lá Phổi","Reloading pushes foes back","Nạp đạn thì đẩy lùi"],
	["grip","marrow",1,true,2,"Marrow","Tủy","More damage","Tăng sát thương"],
	["grip","eye",2,true,5,"Hunter Eye","Mắt Thợ Săn","Shots bend, more criticals","Đạn tự bẻ hướng, dễ chí mạng"],
	["grip","heart",2,true,6,"Second Heart","Tim Thứ Hai","Kills heal","Hạ zombie thì hồi máu"],
	["grip","mag",0,false,-1,"Long Magazine","Băng Đạn Dài","Bigger magazine","Băng đạn lớn hơn"],
	["grip","plate",1,false,-1,"Arm Plate","Tấm Giáp","Less damage taken","Giảm sát thương nhận"],
	["grip","scope",1,false,-1,"Scope","Ống Ngắm","More damage from afar","Bắn xa mạnh hơn"],
	["grip","quiet",1,false,-1,"Silencer","Giảm Thanh","Quiet, hits unaware foes hard","Ít tiếng động, bắn lén mạnh hơn"],
	["under",1,1,false,-1,"Saw Blade","Lưỡi Cưa","Saws anyone close","Cưa con áp sát"],
	["under",2,0,false,-1,"Boomstick","Súng Săn Mini","Blasts anyone close","Bắn bật con áp sát"],
	["under",3,1,false,-1,"Torch","Vòi Lửa","Burns anyone close","Đốt con áp sát"],
	["under",4,2,true,8,"Zombie Jaw","Hàm Zombie","Bites anyone close, heals on a kill","Cắn con áp sát, hạ được thì hồi máu"],
	["core",[0,1],3,true,19,"Alpha Brain","Não Alpha","Fire and shock at once","Lửa và điện cùng lúc"],
	["core",[3,2],3,true,3,"Twin Gland","Tuyến Kép","Acid and ice at once","Axit và băng cùng lúc"],
	["form",[2,3],3,true,1,"Alpha Jaw","Hàm Alpha","Pierces, then explodes","Xuyên rồi nổ"],
	["form",[0,1],3,true,13,"Tentacle","Xúc Tu","Bounces, spreads every time","Nảy, mỗi lần nảy lại lan"],
	["grip","twin",3,true,6,"Twin Heart","Tim Đôi","Reactions heal","Phản ứng hồi máu"],
	["grip","hive",3,true,5,"Hive Eye","Mắt Bầy Đàn","Criticals set off reactions","Chí mạng gây phản ứng"],
	["under",5,1,false,-1,"Bug Zapper","Vợt Muỗi","Zaps anyone close, jumps to two more","Giật con áp sát, lan thêm hai con"],
	["under",6,0,false,-1,"Spring Glove","Găng Lò Xo","Punches anyone close into those behind","Đấm văng con áp sát, húc ngã con phía sau"]]
# names, rarity, main guns, part places, med bags, spare grenades
const PACKS=[["Cloth Sack","Túi Vải",0,1,4,0,0],["Army Pack","Ba Lô Lính",1,2,5,0,0],["Medic Bag","Túi Cứu Thương",1,1,6,1,0],
	["Marksman Pack","Ba Lô Xạ Thủ",2,3,6,0,1],["Field Doctor Pack","Ba Lô Quân Y",2,2,8,2,0],["Alpha Pack","Ba Lô Alpha",3,3,10,2,1]]
const GEAR=[["ARMOR","GIÁP"],["BOOTS","GIÀY"],["BACKPACK","BA LÔ"]]
const WORTH=[3,6,12,25]
const COST={"gun":[0,50,110],"armor":[0,40,85],"boots":[0,40,85],"pack":[40,85]}
const HEAL_COST=12
const LATE=50.   # seconds with the pistol alone
const HEAL=45
# Parts that may fall in each region, and how far doubles may be fused there.
const BUDGET=[2,2,3,3]
const FUSE=[1,2,3,3]
const POTENCY=[1.,1.,1.25,1.5,1.75]
# Elements often met on a map. Shown when choosing the next region.
const NATIVE={0:3,1:1,2:3,3:0,4:3,5:1,6:1,7:0,8:1,9:1,10:0,11:1,12:2,13:0,14:3,15:0,16:2,17:0,18:1,19:0,20:3,21:3,22:1,23:1,24:2,25:3,26:0,27:1,28:2,29:0,30:0,31:2,32:3}
const GUNS=[[1,2,4,5,6,7,8,11,12],[3,9,10,17,20,21,31],[13,14,15,18,19,22,24,27,32],[16,23,25,26,28,29,30]]
const GUN_TIER=[1,1,2,3]
# Cards from the class tree that belong to systems which are gone, or only add gun damage.
const DEAD=["power","rate","crit","critical","apex","harvest","scan","reroll","stash","quality","radio","orders","workshop","cashout","inherit","burn","freeze","shock","poison","bleed","acid","magazine","reload"]
# Cards whose effect reads differently now that parts are fitted to the gun.
const WORDS={"affinity":["+3% damage for each rank of a living part","+3% sát thương cho mỗi bậc của bộ phận zombie"],"fusion":["+6% damage per fused double, up to 5","+6% sát thương mỗi lần gộp đồ trùng, tối đa 5"],
	"craft":["Upgrades cost 3 less","Nâng cấp rẻ hơn 3"],"salvager":["Scrapped things pay 50% more","Đổi phế liệu được thêm 50%"],"supply":["Kills pay more scrap","Hạ zombie được thêm phế liệu"]}
const CARDS=[
	["el0","Pyromaniac","Cuồng Lửa","Fire is 35% stronger","Lửa mạnh hơn 35%"],["el1","Conductor","Dây Dẫn","Shock is 35% stronger","Điện mạnh hơn 35%"],
	["el2","Deep Freeze","Giá Rét","Ice is 35% stronger","Băng mạnh hơn 35%"],["el3","Corrosion","Ăn Mòn","Acid is 35% stronger","Axit mạnh hơn 35%"],
	["fo0","One More Bounce","Nảy Thêm","One more bounce","Nảy thêm một lần"],["fo1","Contagion","Lây Lan","Spreads to one more","Lan thêm một con"],
	["fo2","Long Lane","Vệt Dài","Lines on the ground last longer","Vệt trên đất giữ lâu hơn"],["fo3","Big Bang","Nổ Lớn","Bursts reach 25% further","Nổ rộng hơn 25%"],
	["fo4","Shrapnel","Nhiều Mảnh","Two more fragments","Tách thêm hai mảnh"],
	["nade2","Second Grenade","Hai Quả","Carry one more grenade","Mang thêm một quả lựu đạn"],["naderange","Heavy Charge","Nhồi Thuốc Nổ","Grenades reach 30% further","Lựu đạn nổ rộng hơn 30%"],
	["nadefast","Quick Hands","Nhanh Tay","Grenades regrow 30% faster","Lựu đạn hồi nhanh hơn 30%"],
	["frame","Tough","Trâu Bò","+30 maximum HP","+30 máu tối đa"],["dash","Light Feet","Nhẹ Chân","Dash recovers 22% faster","Lướt hồi nhanh hơn 22%"],
	["regen","Slow Healer","Tự Lành","Recover 1 HP/s","Hồi 1 máu mỗi giây"]]

var s={}
var on=false
var nodes={}
var arm=0.
var look=Look.new()
var screamed=false

static func blank():
	return {"pack":0,"fit":{"core":null,"form":null,"grip":null,"under":null,"nade":null},"hold":[],"tray":[],"guns":[],"ground":[],"plan":[],"house":[],
		"given":0,"med":0,"pistol":1,"cards":[],"due":0,"offer":[],"found":[],"told":[],"kills":0,"serial":0,"late":false}

# ---------------------------------------------------------------- begin, load
func setup(g,resume):
	nodes={}
	on=g.op.enabled and g.drill.profile.is_empty()
	s={}
	g.mix.clear()
	if not on:return
	if g.op.s.has("bag"):s=g.op.s.bag
	else:
		s=blank()
		g.op.s.bag=s
		if resume:adopt(g)
		else:g.primary=0
	for key in blank():if not s.has(key):s[key]=blank()[key]

# The rule set may still hand out a gun.
func start(g):
	if not on:return
	if g.op.Rules.active(g.op.s,g.op.Rules.SINGLE) and g.primary==0:g.primary=g.op.build.START[g.op.s.job]
	if g.primary>0:s.guns.append({"id":g.primary,"tier":1,"shell":-1})
	g.op.s.start_gun=g.primary

# A run saved before the bag keeps what it had, in the new shape.
func adopt(g):
	if g.primary>0:s.guns.append({"id":g.primary,"tier":clampi(g.op.build.s.gear[0],1,4),"shell":-1})
	s.pack=1
	for i in g.parts.size():
		var id=ITEMS.find_custom(func(row):return row[4]==g.parts[i] and row[2]<3)
		if id<0:
			g.scrap+=6
			continue
		var key=ITEMS[id][0]
		if s.fit[key]==null:s.fit[key]=[id,clampi(g.ranks[i],1,3)]
		else:s.hold.append([id,clampi(g.ranks[i],1,3)])
	var stacks=0
	for n in g.op.build.s.loot:stacks+=n
	g.scrap+=stacks*2
	for i in g.op.build.s.loot.size():g.op.build.s.loot[i]=0
	s.due+=mini(3,g.op.build.s.points)
	g.op.build.s.points=0
	g.op.build.s.mod=0

# A new region: who carries what, where the guns lie.
func enter(g):
	if not on:return
	for r in s.ground.duplicate():lift(r)
	s.ground=[]
	s.plan=[]
	s.house=[]
	s.given=0
	s.med=PACKS[s.pack][5]
	g.mix.sweep()
	apply(g)
	var rng=g.op.stream(g,9071)
	var room=g.room
	if room==1 and not g.op.taught(g,2):g.notify_player(g.op.C.CLASSES[g.op.build.job].active)
	var native=NATIVE.get(g.op.s.map,room%4)
	# First what the player lacks, then what the region is known for.
	var element=native if rng.randf()<.65 else rng.randi_range(0,3)
	var wish=[]
	if not has("core"):wish.append(element if room==0 else native)
	else:wish.append(element)
	var shape=form_item(rng,room)
	match room:
		0:s.plan=[["time",28.,wish[0]]]
		1:s.plan=[["time",35.,shape if has("core") else wish[0]]]
		2:s.plan=[["time",30.,shape],["horde",.45,[19,20,21,29][rng.randi_range(0,3)]]]
		3:s.plan=[["time",30.,wish[0]],["horde",.4,[20,21,29,9][rng.randi_range(0,3)]]]
	if g.op.build.job==14:s.plan.append(["time",55.,[17,18,8][rng.randi_range(0,2)] if room==0 else [19,20,21,29,10,12][rng.randi_range(0,5)]])
	# One house holds an ordinary part, one holds clothing or a bag.
	var store=[[4,5,6,7][native],[13,14,15,16][rng.randi_range(0,2 if room==0 else 3)],[22,23,24,25][rng.randi_range(0,3)],[26,27,28,36,37][rng.randi_range(0,4)]]
	s.house=[["gear",[2,0,1,0][room],mini(3,1+(room+1)/2)],["item",store[[3,2,1,0][room] if rng.randf()<.5 else rng.randi_range(0,3)],1]]
	guns_out(g,rng)

func form_item(rng,room):
	var have=s.fit.form
	var pool=[8,10,12] if room<1 else [8,9,10,11,12]
	if have:pool=pool.filter(func(i):return ITEMS[i][1]!=ITEMS[have[0]][1])
	return pool[rng.randi_range(0,pool.size()-1)]

func has(key):return s.fit[key]!=null or s.hold.any(func(r):return ITEMS[r[0]][0]==key)

# One place per region with two or three guns. Take one, the others are gone.
func guns_out(g,rng):
	var story=g.story
	var best=null
	var far=INF
	for i in story.spots.size():
		var spot=story.spots[i]
		if spot.done or not (spot.kind in ["weapon","cache"]):continue
		# The old single finds only stay as the last resort.
		var d=absf(spot.pos.distance_to(g.flat(g.player))-26.)
		if d<far:
			far=d
			best=spot.pos
		spot.done=true
		story.collected.append(i)
		if is_instance_valid(spot.node):spot.node.visible=false
	if g.op.Rules.active(g.op.s,g.op.Rules.SINGLE):return
	if best==null:
		for spot in story.spots:
			if spot.kind=="supplies":best=spot.pos+Vector2(1.8,.6)
	# The run opens with the pistol alone, the first guns turn up later.
	if g.room==0:s.late=true
	else:guns_down(g,rng,best)

func guns_down(g,rng,best):
	s.late=false
	# On the way to a door well away from the start: a gun has to be looked for.
	var doors=[]
	var dist=g.story.district
	var near=[36.,64.] if g.room==0 else [30.,48.]
	for b in (dist.buildings if dist else []):
		if not b[4].has("address"):continue
		var front=Vector2.DOWN.rotated(-b[3])
		var p=b[0]+front*5.4
		var gap=p.distance_to(g.flat(g.player))
		if gap>near[0] and gap<near[1] and g.within_map(p).distance_to(p)<.1 and g.resolve(p,.5).distance_to(p)<.3:doors.append(p)
	if doors:best=doors[rng.randi_range(0,doors.size()-1)]
	if best==null and g.room==0:
		# No door at that distance: open ground on the far side of the map
		var me=g.flat(g.player)
		for i in 16:
			var p=g.resolve(g.within_map(me+Vector2.from_angle(TAU*i/16.)*45.),.5)
			if best==null or absf(p.distance_to(me)-45.)<absf(best.distance_to(me)-45.):best=p
	if best==null:return
	var own=[]
	for row in s.guns:own.append(row.id)
	var pool=GUNS[g.room].filter(func(i):return i not in own)
	var pick=[]
	if g.room==0 and g.op.build.START[g.op.s.job] not in own:pick.append(g.op.build.START[g.op.s.job])
	pool=pool.filter(func(i):return i not in pick)
	while pick.size()<3 and pool:pick.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	s.serial+=1
	var group=s.serial
	for i in pick.size():
		var p=g.resolve(best+Vector2((i-1)*1.75,0).rotated(-.7),.4)
		lay(g,{"kind":"gun","id":pick[i],"rank":mini(3,GUN_TIER[g.room]+int(rng.randf()<.25)),"pos":p,"set":group})
	if g.room==0:g.story.say(g,"SOMEBODY LEFT A GUN    /    "+g.feel.haunt.toward(g.flat(g.player),best))

# ---------------------------------------------------------------- numbers
func slots():return SLOTS
func fitted(key):return s.fit[key]
func hold_cap():return PACKS[s.pack][4]
func gun_cap():return PACKS[s.pack][3]
func med_cap():return PACKS[s.pack][5]
func grenades(g):return 1+PACKS[s.pack][6]+g.op.build.perk("nade2")
func accepts(key,id):return ITEMS[id][0]==key or key=="nade" and ITEMS[id][0] in ["core","form"] and ITEMS[id][2]<3
func magazine():return 1.+.35*grip_rank() if grip()=="mag" else 1.
func guard():return .9-.05*grip_rank() if grip()=="plate" else 1.
func damage(z,dist):
	if not on:return 0.
	var n=.12 if nature()==1 else 0.
	if grip()=="scope" and dist>6.5:n+=.22*grip_rank()
	if grip()=="quiet" and z.has_meta("sleep"):n+=1.
	return n
func grip():return ITEMS[s.fit.grip[0]][1] if on and s.fit.grip else ""
func grip_rank():return s.fit.grip[1] if on and s.fit.grip else 0
func rare(row):
	match row.kind:
		"item":return ITEMS[row.id][2]
		"gun":return row.rank-1
		"gear":return PACKS[row.rank][2] if row.id==2 else row.rank-1
	return 0
func worth(row):return WORTH[clampi(rare(row),0,3)]*(row.rank if row.kind=="item" else 1)
func label(g,row):
	var k=1 if g.language==1 else 0
	match row.kind:
		"item":return ITEMS[row.id][5+k]+(" ×%d"%row.rank if row.rank>1 else "")
		"gun":return g.mix.name_of(g,row.id)
		"gear":return PACKS[row.rank][k] if row.id==2 else GEAR[row.id][k].capitalize()+" "+["","I","II","III","IV"][row.rank]
		"med":return ["Medkit","Túi Máu"][k]
		"plate":return ["Armor Plate","Giáp Tấm"][k]
	return ["Scrap","Phế Liệu"][k]
func note(g,id):return ITEMS[id][7+(1 if g.language==1 else 0)]
# 1 living, -1 clean, 0 mixed.
func nature():
	if not on:return 0
	var n=0
	for key in ["core","form","grip"]:
		if s.fit[key]==null:return 0
		n+=1 if ITEMS[s.fit[key][0]][3] else -1
	return 1 if n==3 else (-1 if n==-3 else 0)

# Living parts at work, counted by rank. Mutants live off them.
func organs(g):
	if not on:return g.parts.size()
	var n=0
	for key in s.fit:if s.fit[key] and ITEMS[s.fit[key][0]][3]:n+=s.fit[key][1]
	return n

# ---------------------------------------------------------------- picking up
func gain(g,id,rank=1):
	var key=ITEMS[id][0]
	if not id in s.found:
		s.found.append(id)
		g.op.discover(g,"part",id)
	var cap=FUSE[clampi(g.room,0,3)] if not g.op.s.endless else 3
	# A double of what is worn or carried makes that one stronger.
	for row in [s.fit[key]]+s.hold:
		if row and row[0]==id and row[1]<cap:
			row[1]=mini(cap,row[1]+rank)
			g.op.s.mutations+=1
			if g.op.Rules.active(g.op.s,g.op.Rules.UNSTABLE):g.op.s.risk=mini(6,g.op.s.risk+1)
			g.notify_player(label(g,{"kind":"item","id":id,"rank":row[1]}))
			apply(g)
			return
	if s.fit[key]==null:
		s.fit[key]=[id,rank]
		g.notify_player(label(g,{"kind":"item","id":id,"rank":rank}))
		apply(g)
		g.op.discover(g,"mutation",maxi(0,ITEMS[id][4]))
		if not key in s.told:
			s.told.append(key)
			g.note=ITEMS[id][5+(1 if g.language==1 else 0)]
			g.detail=note(g,id)
			g.toast=2.4
	elif s.hold.size()<hold_cap():s.hold.append([id,rank])
	else:s.tray.append({"kind":"item","id":id,"rank":rank,"lock":false})

func wear(g,type,tier):
	var b=g.op.build
	if type==2:
		if PACKS[tier][2]>PACKS[s.pack][2]:
			if s.pack>0:s.tray.append({"kind":"gear","id":2,"rank":s.pack,"lock":false})
			s.pack=tier
			s.med=med_cap()
			while s.hold.size()<hold_cap() and s.tray.any(func(r):return r.kind=="item"):
				var i=s.tray.find_custom(func(r):return r.kind=="item")
				var r=s.tray.pop_at(i)
				s.hold.append([r.id,r.rank])
		else:s.tray.append({"kind":"gear","id":2,"rank":tier,"lock":false})
	else:
		var at=type+1
		if tier>b.s.gear[at]:
			if b.s.gear[at]>1:s.tray.append({"kind":"gear","id":type,"rank":b.s.gear[at],"lock":false})
			b.s.gear[at]=tier
			if type==0:g.armor+=1
		else:s.tray.append({"kind":"gear","id":type,"rank":tier,"lock":false})
	g.refresh_outfit()
	apply(g)

func take_gun(g,id,tier,shell=-1):
	if s.guns.size()>=gun_cap():
		var i=maxi(0,s.guns.find_custom(func(r):return r.id==g.gun))
		var old=s.guns.pop_at(i)
		s.tray.append({"kind":"gun","id":old.id,"rank":old.tier,"lock":false,"shell":old.shell})
	s.guns.append({"id":id,"tier":tier,"shell":shell})
	g.primary=id
	g.ammo[id]=g.capacity(id)
	apply(g)
	g.op.discover(g,"weapon",id)
	if g.gun==id:g.player.equip(id,g.parts)
	else:
		var was=g.state
		g.state="play"
		g.switch_gun(id)
		g.state=was

# The press that swaps goes round: main guns, then the pistol.
func next_gun(g):
	var ring=s.guns.map(func(r):return r.id)+[0]
	return ring[(ring.find(g.gun)+1)%ring.size()]

func drawn(g):
	var row=s.guns.filter(func(r):return r.id==g.gun)
	g.op.build.s.gear[0]=row[0].tier if row else s.pistol
	if row:g.primary=g.gun

# A mutant feeds the living parts.
func kin(g,id):return int(ITEMS[id][3] and g.op.build.job==5)

# Everything worn becomes numbers in one place.
func apply(g):
	if not on or g.drill.profile and g.mix.open:return
	var m=g.mix
	var f=s.fit
	m.core=-1
	m.core2=-1
	m.form=-1
	m.form2=-1
	m.under=ITEMS[f.under[0]][1] if f.under else 0
	m.nade=-1
	m.pot=[1.,1.,1.]
	if f.core:
		var v=ITEMS[f.core[0]][1]
		m.core=v[0]
		if v.size()>1:m.core2=v[1]
		m.pot[0]=POTENCY[f.core[1]+kin(g,f.core[0])]
	if f.form:
		var v=ITEMS[f.form[0]][1]
		m.form=v[0]
		if v.size()>1:m.form2=v[1]
		m.pot[1]=POTENCY[f.form[1]+kin(g,f.form[0])]
	if f.nade:
		var row=ITEMS[f.nade[0]]
		m.nade=row[1][0]+(4 if row[0]=="form" else 0)
		m.pot[2]=POTENCY[f.nade[1]+kin(g,f.nade[0])]
	m.shells.clear()
	for r in s.guns:if r.shell>=0:m.shells[r.id]=r.shell
	# Old organs that are still plain numbers keep working through power().
	var old={"lung":9,"marrow":2,"eye":5,"heart":6,"hive":5,"twin":6}.get(grip(),-1)
	g.parts=[old] if old>=0 else []
	g.ranks=[grip_rank()] if old>=0 else []
	g.selected=0
	drawn(g)

# ---------------------------------------------------------------- the helicopter screen
func place(g,key,i):
	if i<0 or i>=s.hold.size() or not accepts(key,s.hold[i][0]):return false
	var old=s.fit[key]
	s.fit[key]=s.hold.pop_at(i)
	if old:s.hold.insert(i,old)
	done(g)
	return true

func strip(g,key):
	var old=s.fit[key]
	if not old:return false
	s.fit[key]=null
	if s.hold.size()<hold_cap():s.hold.append(old)
	else:s.tray.append({"kind":"item","id":old[0],"rank":old[1],"lock":false})
	done(g)
	return true

func stow(g,i):
	if i<0 or i>=s.tray.size() or s.tray[i].kind!="item" or s.hold.size()>=hold_cap():return false
	var r=s.tray.pop_at(i)
	s.hold.append([r.id,r.rank])
	done(g)
	return true

func toss(g,i):
	if i<0 or i>=s.hold.size():return false
	var r=s.hold.pop_at(i)
	s.tray.append({"kind":"item","id":r[0],"rank":r[1],"lock":false})
	done(g)
	return true

func take_back(g,i):
	if i<0 or i>=s.tray.size():return false
	var r=s.tray[i]
	match r.kind:
		"gun":
			s.tray.remove_at(i)
			take_gun(g,r.id,r.rank,r.get("shell",-1))
		"gear":
			s.tray.remove_at(i)
			if r.id==2:
				var old=s.pack
				s.pack=r.rank
				s.tray.append({"kind":"gear","id":2,"rank":old,"lock":false})
				shrink(g)
			else:
				var at=r.id+1
				s.tray.append({"kind":"gear","id":r.id,"rank":g.op.build.s.gear[at],"lock":false})
				g.op.build.s.gear[at]=r.rank
			g.refresh_outfit()
		_:return stow(g,i)
	done(g)
	return true

func shrink(g):
	while s.hold.size()>hold_cap():
		var r=s.hold.pop_back()
		s.tray.append({"kind":"item","id":r[0],"rank":r[1],"lock":false})
	while s.guns.size()>gun_cap():
		var r=s.guns.pop_front()
		s.tray.append({"kind":"gun","id":r.id,"rank":r.tier,"lock":false,"shell":r.shell})
	s.med=mini(s.med,med_cap())
	if g.gun>0 and not s.guns.any(func(r):return r.id==g.gun):
		g.primary=s.guns[0].id if s.guns else 0
		g.gun=g.primary
		g.player.equip(g.gun,g.parts)

func lock(i):if i>=0 and i<s.tray.size():s.tray[i].lock=not s.tray[i].lock

func scrap(g,i):
	if i<0 or i>=s.tray.size() or s.tray[i].lock:return 0
	var n=roundi(worth(s.tray[i])*(1.5 if g.op.build.perk("salvager") else 1.))
	s.tray.remove_at(i)
	g.scrap+=n
	g.sound.play("metal")
	return n

func scrap_all(g):
	var n=0
	for i in range(s.tray.size()-1,-1,-1):n+=scrap(g,i)
	return n

func leave_check():return s.tray.filter(func(r):return r.lock)

# The next tier, or -1 when scrap cannot buy it. Gold only falls from alphas.
func price(g,what):
	var n=full_price(g,what)
	return maxi(1,n-3) if n>0 and what!="heal" and g.op.build.perk("craft") else n

func full_price(g,what):
	var b=g.op.build
	match what:
		"heal":return HEAL_COST if g.player.health<g.max_health() else -1
		"gun":
			var t=gun_row(g)
			t=t.tier if t else s.pistol
			return COST.gun[t] if t<3 else -1
		# Endless only: when the gun cannot rise any further, scrap still makes it hotter.
		"over":return 90+45*int(s.get("over",0)) if g.op.s.endless and full_price(g,"gun")<0 else -1
		"armor":return COST.armor[b.s.gear[1]] if b.s.gear[1]<3 else -1
		"boots":return COST.boots[b.s.gear[2]] if b.s.gear[2]<3 else -1
		"pack":return COST.pack[PACKS[s.pack][2]] if PACKS[s.pack][2]<2 else -1
	return -1

func gun_row(g):
	var row=s.guns.filter(func(r):return r.id==g.primary)
	return row[0] if row else null

func next_packs():
	var out=[]
	for i in PACKS.size():if PACKS[i][2]==PACKS[s.pack][2]+1 and PACKS[i][2]<3:out.append(i)
	return out

func buy(g,what,arg=-1):
	var n=price(g,what)
	if n<0 or g.scrap<n:return false
	if what=="pack" and arg not in next_packs():return false
	g.scrap-=n
	var b=g.op.build
	match what:
		"heal":g.heal(HEAL)
		"gun":
			var row=gun_row(g)
			if row:row.tier+=1
			else:s.pistol+=1
		"over":s["over"]=int(s.get("over",0))+1
		"armor":
			b.s.gear[1]+=1
			g.armor+=1
		"boots":b.s.gear[2]+=1
		"pack":
			s.pack=arg
			s.med=med_cap()
	g.refresh_outfit()
	done(g)
	g.sound.play("pickup")
	return true

func can_merge(g):return (g.room>=1 or g.op.s.endless) and guns_all().size()>=2
# Guns in hand and in the tray: [where,index,id].
func guns_all():
	var out=[]
	for i in s.guns.size():out.append(["guns",i,s.guns[i].id])
	for i in s.tray.size():if s.tray[i].kind=="gun":out.append(["tray",i,s.tray[i].id])
	return out

# a: index in s.guns. b: a row of guns_all().
func merge(g,a,b):
	if not can_merge(g) or a<0 or a>=s.guns.size() or s.guns[a].shell>=0 or b[0]=="guns" and b[1]==a:return false
	var body=s.guns[a]
	if not g.mix.fits(body.id,b[2]):return false
	body.shell=b[2]
	if b[0]=="guns":
		body.tier=mini(4,maxi(body.tier,s.guns[b[1]].tier))
		s.guns.remove_at(b[1])
	else:
		body.tier=mini(4,maxi(body.tier,s.tray[b[1]].rank))
		s.tray.remove_at(b[1])
	g.primary=body.id
	g.gun=body.id
	g.player.equip(g.gun,g.parts)
	done(g)
	g.sound.play("reload")
	return true

func done(g):
	apply(g)
	g.player.equip(g.gun,g.parts)
	g.sound.play("click")

# ---------------------------------------------------------------- cards
func earn(g):
	s.due+=1
	g.notify_player("+1 CARD")
	g.sound.play("pickup")

func deck(g):
	var b=g.op.build
	var out=[]
	for row in CARDS:
		if b.perk(row[0])>0 and row[0] not in ["frame"]:continue
		# An element or shape card is only shown for something the player has.
		if row[0].begins_with("el") and not s.fit.core and rngless(g,row[0]):continue
		if row[0].begins_with("fo") and not s.fit.form and rngless(g,row[0]):continue
		out.append(row)
	for i in 12:
		var key=Talents.key(b.job,i)
		if key in DEAD or b.perk(key)>0 or out.any(func(r):return r[0]==key):continue
		var en=WORDS[key][0] if WORDS.has(key) else Talents.text(b.job,i,false)
		var vi=WORDS[key][1] if WORDS.has(key) else Talents.text(b.job,i,true)
		out.append([key,g.op.C.CLASSES[b.job].skill[i],"",en,vi])
	return out

func rngless(g,key):return (key.unicode_at(2)+g.room+s.cards.size())%2==0

func cards(g):
	if s.due<=0:return []
	if not s.offer:
		var rng=g.op.stream(g,6607+s.cards.size())
		var all=deck(g)
		# One card always speaks to the gun as it is now.
		var own=all.filter(func(r):return s.fit.core and r[0]=="el%d"%ITEMS[s.fit.core[0]][1][0] or s.fit.form and r[0]=="fo%d"%ITEMS[s.fit.form[0]][1][0])
		if own:s.offer.append(own[rng.randi_range(0,own.size()-1)][0])
		while s.offer.size()<3 and s.offer.size()<all.size():
			var key=all[rng.randi_range(0,all.size()-1)][0]
			if key not in s.offer:s.offer.append(key)
	var out=[]
	for row in deck(g)+CARDS:if row[0] in s.offer and not out.any(func(r):return r[0]==row[0]):out.append(row)
	return out

func pick(g,i):
	var rows=cards(g)
	if i<0 or i>=rows.size():return false
	var key=rows[i][0]
	var b=g.op.build
	s.cards.append(key)
	s.offer=[]
	s.due-=1
	b.s.perk[key]=b.perk(key)+1
	if key=="frame":g.heal(30.)
	if key=="health":g.armor+=1
	b.s.ultimate=s.cards.size()>=4
	if b.s.ultimate:g.op.discover(g,"branch",b.job*2+b.Identity.side(b))
	g.sound.play("pickup")
	return true

# ---------------------------------------------------------------- the field
func lay(g,row):
	s.serial+=1
	row.n=s.serial
	s.ground.append(row)
	show(g,row)

func show(g,row):nodes[row.n]=look.model(g,self,row)

func lift(row):
	var n=nodes.get(row.n)
	if is_instance_valid(n):n.queue_free()
	nodes.erase(row.n)

func remove(row):
	lift(row)
	s.ground.erase(row)

func spill(g,p,kind,id=0,rank=1):
	lay(g,{"kind":kind,"id":id,"rank":rank,"pos":g.loot_position(p),"set":0})

func restore(g):
	if not on:return
	for r in s.ground:show(g,r)
	apply(g)

# Marks the next foe as the one who carries a part. It shows on the body.
func spawned(g,z):
	if not on or g.drill.profile or z.kind>=7 or z.has_meta("reinforcement") or not s.plan:return
	var row=s.plan[0]
	var ex=g.expedition
	if row[0]=="time" and ex.explored<row[1] and ex.phase<3:return
	if row[0]=="horde" and (ex.phase<4 or ex.horde.issued<ex.horde.total*row[1]):return
	s.plan.pop_front()
	bear(g,z,row[2])

func bear(g,z,id):
	z.set_meta("carry",id)
	z.health=roundi(z.health*1.7)
	z.vitality=z.health
	look.brand(g,z,id,ITEMS)

# Paid kills only. Ordinary bodies leave scrap and now and then a medkit.
func killed(g,z,p,paid):
	if not on or not paid:return
	s.kills+=1
	if z.has_meta("carry"):
		spill(g,p,"item",z.get_meta("carry"))
		s.given+=1
	elif z.kind==7:
		if not z.has_meta("incursion"):alpha(g,p)
		else:spill(g,p,"scrap",0,10)
	elif z.has_meta("elite"):
		spill(g,p,"scrap",0,5)
		if s.kills%4==0:spill(g,p+Vector2(.7,.3),"plate")
	elif s.kills%19==0:spill(g,p,"med")
	elif s.kills%6==0:spill(g,p,"scrap",0,2)
	# The living parts of the gun feed on this.
	if grip()=="heart" and s.kills%4==0:g.heal(2.+grip_rank())
	if nature()==1 and s.kills%8==0:g.heal(3.)
	if g.mix.form==1 and s.fit.form and ITEMS[s.fit.form[0]][3] and s.kills%5==0:g.mix.hatch(g,p)

func alpha(g,p):
	earn(g)
	var rng=g.op.stream(g,3301+g.op.s.bosses)
	# Nothing the region still owed is lost.
	for row in s.plan:spill(g,p+Vector2.from_angle(rng.randf()*TAU)*1.3,"item",row[2])
	s.plan=[]
	var id
	if g.room==0 and not g.op.s.endless:id=[9,11][rng.randi_range(0,1)] if not has("form") else [20,21,29][rng.randi_range(0,2)]
	else:
		var gold=range(30,36).filter(func(i):return i not in s.found)
		if not gold:gold=range(30,36)
		id=gold[rng.randi_range(0,gold.size()-1)]
	spill(g,p,"item",id)
	# What the harder way promised, once.
	if g.op.s.get("twist",0) and not g.op.s.get("twist_paid",-1)==g.room:
		g.op.s.twist_paid=g.room
		var pool=[9,11,20,21,29].filter(func(i):return i!=id and i not in s.found)
		if not pool:pool=[9,11,20,21,29]
		spill(g,p+Vector2(.2,1.3),"item",pool[rng.randi_range(0,pool.size()-1)])
	spill(g,p+Vector2(1.1,.4),"scrap",0,12)
	if g.room==2:spill(g,p+Vector2(-1.1,.6),"gear",2,5)
	elif g.room>0:spill(g,p+Vector2(-1.1,.6),"gear",rng.randi_range(0,1),4)

# Every place that used to hand out passives or experience.
func find(g,n=1):
	# What went to the far prize (prizes.gd) is not found here a second time.
	if s.house and s.house[0][0]=="sold":s.house.pop_front()
	elif s.house and not g.drill.profile and g.room<4:
		var r=s.house.pop_front()
		var p=g.flat(g.player)+g.aim*1.4
		if r[0]=="gear":
			# The first bag is a choice between two, side by side.
			if r[1]==2 and s.pack==0:
				s.serial+=1
				var group=s.serial
				for i in 2:lay(g,{"kind":"gear","id":2,"rank":1+i,"pos":g.loot_position(p+Vector2(i*1.7-.85,.4)),"set":group})
			else:spill(g,p,"gear",r[1],r[2])
		else:spill(g,p,"item",r[1])
		return
	g.scrap+=3*n
	g.notify_player("+%d SCRAP"%(3*n))

func collect(g,row):
	var n=nodes.get(row.n)
	if is_instance_valid(n):
		var worthy=row.kind in ["item","gun","gear"]
		nodes.erase(row.n)
		g.feel.grab(g,n,Color(RARE[clampi(rare(row),0,3)]) if worthy else Color({"med":"ff6d5c","plate":"9ad0ff"}.get(row.kind,"e8c98a")),clampi(rare(row),0,3) if worthy else 0)
	remove(row)
	match row.kind:
		"item":gain(g,row.id,row.rank)
		"gear":wear(g,row.id,row.rank)
		"gun":take_gun(g,row.id,row.rank)
		"med":g.heal(26)
		"plate":g.armor+=1
		"scrap":
			g.scrap+=row.rank
			g.add_float(g.flat(g.player),"+%d"%row.rank,"e8c98a",30)
	if row.kind in ["item","gear"]:g.notify_player(label(g,row))
	g.sound.found(ITEMS[row.id][2] if row.kind=="item" else (clampi(row.rank-1,0,3) if row.kind in ["gun","gear"] else 0))
	if row.set:
		for other in s.ground.duplicate():if other.get("set",0)==row.set:remove(other)
	g.expedition.dirty=true

# A choice waits for the hand. Everything else comes on its own.
func touch(g,row):
	for r in s.ground:
		if r.n==row.n:
			collect(g,r)
			return

func offer(g):
	if g.story.near or g.convoy.driving or g.state!="play":return
	var best=1.7
	for row in s.ground:
		var d=g.flat(g.player).distance_to(row.pos)
		if row.set and d<best:
			best=d
			g.story.near={"kind":"bag","label":label(g,row),"row":row}

func tick(g,dt):
	if not on or g.drill.profile:return
	if s.late and (g.expedition.explored>=LATE or g.expedition.phase>=3):guns_down(g,g.op.stream(g,9072),null)
	var me=g.flat(g.player)
	var calm=g.expedition.rewarded or g.expedition.lull>0.
	for row in s.ground.duplicate():
		var d=me.distance_to(row.pos)
		if row.set:continue
		if row.kind=="med" and g.player.health>=g.max_health()-1.:pass
		elif d<1.05:
			collect(g,row)
			continue
		elif not g.convoy.driving and (d<3.4 or calm):
			row.pos=row.pos.move_toward(me,dt*(7.+8.*float(calm)))
	look.tick(g,self,dt)
	if g.player.health>0. and g.player.health<g.max_health()*.3 and s.med>0:
		s.med-=1
		g.heal(HEAL)
		g.notify_player(["MEDKIT","TÚI MÁU"][1 if g.language==1 else 0])
	hand(g,dt)

# The spare arm works the other gun by itself.
func hand(g,dt):
	if grip()!="arm" or g.state!="play" or g.convoy.driving:return
	arm-=dt
	if arm>0.:return
	arm=.3
	var other=next_gun(g)
	if other==g.gun:return
	var z=g.nearest(g.flat(g.player),9.)
	if not z:return
	arm=clampf(g.RATE[other]*3.2,.55,1.6)/(1.+.3*(grip_rank()-1))
	g.mix.extra(g,other,z)
