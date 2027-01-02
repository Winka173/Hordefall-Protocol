extends RefCounted
# Growth that only exists after the Expedition is won. Two authored stages per
# piece of gear, then small numbered steps, so a long stay keeps offering
# choices without an unlimited multiplier. All of it ends with the run.
const Post=preload("res://old/post.gd")
const FORMS=[
	["THUNDERSTORM","APEX STORMBRINGER"],["BULWARK","APEX FORTRESS"],["WRAITH","APEX SPECTRE"],
	["LIFELINE","APEX SANCTUM"],["TESLA SWARM","APEX CARRIER"]]
const FORMS_TEXT=[
	["Lightning jumps to 2 more targets","Every 24th round calls a storm burst"],
	["Being hit shocks a wide area","Regain 1 armor every 20 s, up to 3"],
	["Dashing ends in a shockwave","Dash recovers 25% faster"],
	["Restore 1 more HP each second","Using a skill restores 20 HP"],
	["Allies deal 20% more damage","Allies arc to nearby infected"]]
const FORMS_VI=[
	["Sét lan thêm 2 địch","Mỗi 24 viên gọi một đợt sét nổ"],
	["Trúng đòn thì phóng điện diện rộng","Hồi 1 giáp mỗi 20 giây, tối đa 3"],
	["Lướt xong phát sóng xung kích","Lướt hồi nhanh hơn 25%"],
	["Hồi thêm 1 máu mỗi giây","Dùng chiêu hồi 20 máu"],
	["Đồng đội tăng 20% sát thương","Đồng đội phóng điện sang địch gần"]]
const STEP=["+4% damage","-1% damage taken","+1% speed","Skills 0.12 s faster","+4% ally damage"]
const STEP_VI=["+4% sát thương","Đỡ thêm 1% sát thương","+1% tốc độ","Chiêu hồi nhanh hơn 0,12 giây","+4% sát thương đồng đội"]
const GATE=[2,4]
const NODES=["FIREPOWER","VITALITY","TEMPO","COMMAND"]
const NODES_TEXT=["+4% damage","+8 max HP","+3% fire rate","+5% ally damage"]
const NODES_VI=["+4% sát thương","+8 máu tối đa","+3% tốc độ bắn","+5% sát thương đồng đội"]
const NODE_CAP=10
const PACT_CAP=5

static func fresh():
	return {"gear":[0,0,0,0,0],"node":[0,0,0,0],"pact":0,"shots":0,"plate":20.,"arc":2.}

static func on(g):return g.op.enabled and g.op.s.endless
static func has(b,i,stage):return b.s.rise.gear[i]>=stage
static func extra(b,i):return maxi(0,b.s.rise.gear[i]-2)

static func cost(b,i):return 26+12*b.s.rise.gear[i]
static func gate(b,i):return GATE[b.s.rise.gear[i]] if b.s.rise.gear[i]<2 else 1

static func upgrade(g,i):
	var b=g.op.build
	if not on(g) or b.s.gear[i]<4 or g.op.s.tier<gate(b,i) or g.scrap<cost(b,i):return false
	g.scrap-=cost(b,i)
	b.s.rise.gear[i]+=1
	var stage=b.s.rise.gear[i]
	if stage<=2:
		g.notify_player(FORMS[i][stage-1])
		g.op.discover(g,"form",i*2+stage-1)
	if i==1:g.armor=mini(4,g.armor+1)
	g.sound.play("pickup")
	return true

static func learn(g,i):
	var b=g.op.build
	var r=b.s.rise
	if not on(g) or i<0 or i>=4 or b.s.points<1 or b.s.nodes.size()<12 or r.node[i]>=NODE_CAP:return
	b.s.points-=1
	r.node[i]+=1
	if i==1:g.heal(8.)
	g.sound.play("pickup")

# The pact trades permanent health for this run against damage.
static func pact(g):
	var b=g.op.build
	if not on(g) or b.s.rise.pact>=PACT_CAP or g.scrap<20:return
	g.scrap-=20
	b.s.rise.pact+=1
	g.player.health=minf(g.player.health,b.max_health())
	g.sound.play("howl")

# Ranks above 3 only come from here, one part at a time.
static func fuse(g):
	if not on(g) or g.op.s.tier<3 or g.scrap<30:return
	var best=-1
	for i in g.parts.size():
		if g.ranks[i]>=3 and g.ranks[i]<5 and (best<0 or g.ranks[i]>g.ranks[best]):best=i
	if best<0:
		g.notify_player("RANK 3 PART REQUIRED")
		return
	g.scrap-=30
	g.ranks[best]+=1
	g.op.s.mutations+=1
	g.notify_player(g.PARTS[g.parts[best]]+"    x"+str(g.ranks[best]))
	g.sound.play("pickup")

# Two tagged sources are enough for a synergy. In Endless each active one
# also resonates, up to four.
static func resonance(g):
	if not on(g) or g.op.s.tier<3:return 0
	var mask=g.Adapt.tags(g)
	var n=0
	for i in 8:n+=int(g.Adapt.active(mask,i))
	return mini(4,n)

static func damage(b,g):
	var r=b.s.rise
	return .04*extra(b,0)+.04*r.node[0]+.12*r.pact+.04*resonance(g) if on(g) else 0.
static func health(b):return 8.*b.s.rise.node[1]-10.*b.s.rise.pact
static func rate(b):return .03*b.s.rise.node[2]
static func ally(b):return .05*b.s.rise.node[3]+.04*extra(b,4)+(.2 if has(b,4,1) else 0.)
static func resist(b):return .01*extra(b,1)
static func move(b):return .01*extra(b,2)
static func haste(b):return .12*extra(b,3)

static func shot(b,g,point,z):
	if not has(b,0,2):return
	var r=b.s.rise
	r.shots+=1
	if r.shots>=24:
		r.shots=0
		g.blast(point,2.7,64,null,"STORM")
		g.chain(point,22,4,z)

static func struck(b,g):
	b.items.struck(b,g)
	if has(b,1,1):
		g.blast(g.flat(g.player),3.,20,null,"COUNTER")
		g.chain(g.flat(g.player),24,4)

static func pulse(b,g):
	var r=b.s.rise
	if has(b,1,2):
		r.plate-=1.
		if r.plate<=0.:
			r.plate=20.
			if g.armor<3:g.armor+=1
	if has(b,4,2):
		r.arc-=1.
		if r.arc<=0.:
			r.arc=3.
			for u in g.op.team.units:
				if u.hp>0 and g.nearest(g.flat(u.node),4.5):g.chain(g.flat(u.node),20,2)

static func dashed(b,g):
	if has(b,2,1):g.blast(g.flat(g.player)+g.dash_dir*2.,2.3,46,null,"SHOCKWAVE")

static func title(b,i):
	var n=b.s.rise.gear[i]
	return b.EVOLVED[i] if n==0 else FORMS[i][mini(n,2)-1]+(" +%d"%(n-2) if n>2 else "")

static func render(h,c,desk):
	var g=h.game
	var b=g.op.build
	var vi=g.language==1
	var r=b.s.rise
	var pick=desk.pick.get("ascend",0)
	var taught=b.s.nodes.size()>=12
	Post.purse(h,c,[["skull",("VÔ TẬN %d" if vi else "ENDLESS %d")%g.op.s.tier],["plus",b.s.points],["scrap",g.scrap]])
	# Gear and the pact on the left, points and fusion beside them.
	var list=[0,1,2,3,4,5,10,11,12,13,14]
	for n in list.size():
		var id=list[n]
		var p=c+Vector2(-526+(336 if id>9 else 0),-236+(id%10)*78)
		Post.slab(h,p,322,68,"see_%d"%id)
		if pick==id:h.rect(p+Vector2(5,6),5,56,h.GOLD)
		var x=20.
		if id<10 or id==14:
			Post.Gallery.tile(h,"items",{5:30,14:33}.get(id,[0,4,13,17,16][id%5]),p+Vector2(16,8),Vector2(52,52))
			x=80.
		h.fit(h.caps(label(b,id)),p+Vector2(x,22 if id<14 else 34),312-x,21,Post.PEN,0,0)
		if id<5:Post.pips(h,p+Vector2(x,50),mini(r.gear[id],2),2)
		elif id==5:Post.pips(h,p+Vector2(x,50),r.pact,PACT_CAP)
		elif id<14:Post.pips(h,p+Vector2(x,50),r.node[id-10],NODE_CAP)
	var text=""
	var stop=""
	var cost=-1
	var action="rise_%d"%pick
	var able=true
	if pick<5:
		var stage=r.gear[pick]
		text=(FORMS_VI if vi else FORMS_TEXT)[pick][stage] if stage<2 else (STEP_VI if vi else STEP)[pick]
		if b.s.gear[pick]<4:stop=Post.w(h,"Finish its 4 upgrades first","Nâng đủ 4 bậc trước")
		elif g.op.s.tier<gate(b,pick):stop=("Cần Vô tận %d" if vi else "Needs Endless %d")%gate(b,pick)
		cost=price(b,pick)
		able=g.scrap>=cost
	elif pick==5:
		text="+12% sát thương, −10 máu tối đa" if vi else "+12% damage, −10 max HP"
		if r.pact>=PACT_CAP:stop=Post.w(h,"All taken","Đã lấy hết")
		cost=20
		able=g.scrap>=cost
		action="pact"
	elif pick<14:
		text=(NODES_VI if vi else NODES_TEXT)[pick-10]
		if not taught:stop=Post.w(h,"Learn all 12 skills first","Học đủ 12 kỹ năng trước")
		elif r.node[pick-10]>=NODE_CAP:stop=Post.w(h,"All taken","Đã lấy hết")
		able=b.s.points>0
		action="core_%d"%(pick-10)
	else:
		text="Đưa một bộ phận bậc 3 lên bậc 5" if vi else "Raise a rank 3 part up to rank 5"
		if g.op.s.tier<3:stop="Cần Vô tận 3" if vi else "Needs Endless 3"
		cost=30
		able=g.scrap>=cost
		action="apexfuse"
	var q=c+Vector2(150,-236)
	Post.detail(h,q,376,470,label(b,pick),text,"" if stop else (Post.w(h,"UPGRADE","NÂNG CẤP") if cost>0 else Post.w(h,"USE A POINT","DÙNG 1 ĐIỂM")),action,able,cost,g.scrap)
	if stop:h.fit(stop,q+Vector2(24,424),328,21,h.GOLD,0,0)

static func price(b,i):return cost(b,i)

static func label(b,id):
	if id<5:return title(b,id)
	if id<10:return "CORRUPTED PACT"
	return NODES[id-10] if id<14 else "APEX FUSION"
