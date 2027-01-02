extends RefCounted
# Codex pages beyond the original catalog groups, and what an undiscovered
# entry shows: a shape or a name already known elsewhere, and where to look.
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const Passives=preload("res://old/passives.gd")
const Pacts=preload("res://old/pacts.gd")
const Gallery=preload("res://old/art/gallery.gd")
const Spoils=preload("res://old/spoils.gd")
# Appended to Interface.CODEX and its group names, in this order.
const GROUPS=["branch","corrupt","fusion","variant","form","status","material"]
const TOTALS=[32,8,20,8,10,8,12]
const TITLES={"mix":"GUN COMBINATIONS","part":"GUN PARTS","enemy":"ZOMBIES","boss":"ALPHAS","map":"PLACES","weapon":"GUNS","secret":"BLACK BOXES","branch":"SPECIALIZATIONS","corrupt":"CORRUPTED ITEMS","fusion":"FUSED MUTATIONS","variant":"ALPHA VARIANTS","form":"ADVANCED FORMS","status":"STATUS EFFECTS","material":"MATERIALS"}
const STATUS=[["Burning","Fire damage each second. Spreads when a burning enemy dies."],["Poisoned","Slow damage that cannot be healed. Hive foes resist it."],["Bleeding","Loses health while it moves. Medical builds feed on it."],["Frozen","Moves slower, stops when deep. Shotguns hit twice as hard."],
	["Shielded","Takes a quarter of the damage until the shield breaks."],["Slowed","You move 38% slower. Webs, cold and acid cause it."],["Wounded","You lose 3 HP each second until it closes."],["Adrenaline","You fire 22% faster for a few seconds."]]
const STATUS_VI=[["Đang cháy","Mất máu mỗi giây. Con cháy chết sẽ lan lửa."],["Trúng độc","Mất máu chậm, không hồi được. Quái trong ổ chịu tốt."],["Chảy máu","Càng chạy càng mất máu. Quân y ăn theo hiệu ứng này."],["Đóng băng","Đi chậm, lạnh quá thì đông cứng. Súng săn bắn đau gấp đôi."],
	["Có khiên","Chỉ nhận một phần tư sát thương cho tới khi khiên vỡ."],["Bị chậm","Đi chậm 38%. Do tơ, băng hoặc axit."],["Bị thương","Mất 3 máu mỗi giây tới khi cầm máu."],["Hưng phấn","Bắn nhanh hơn 22% trong vài giây."]]
# Surface names returned by Wreckage.shot.
const SURFACE=["house","car","pump","pole","fence","bags","barrel","stone","rig","works","timber","growth"]
const MATERIAL=[["House wall","Breaks where it is hit. Opens a way for both sides."],["Car body","Stops small rounds. Sheds doors and wheels."],["Fuel pump","Catches fire and feeds the flames."],["Steel post","Stops bullets. Falls to heavy blasts."],["Fence","Slows a horde. Gives way to a few hits."],["Sandbags","Soaks up rounds and blast."],["Fuel drum","One shot sets it off."],["Concrete","Bullets only chip it. Only blasts break it."],["Heavy machine","Holds against anything but explosives."],["Plant steel","Rings, sparks and holds."],["Logs","Splinters under heavy fire."],["Nest tissue","Bleeds when shot. Fire works best."]]
const MATERIAL_VI=[["Tường nhà","Vỡ đúng chỗ trúng đạn, mở lối cho cả hai bên."],["Vỏ xe","Chặn đạn nhỏ. Văng cửa và bánh."],["Trụ xăng","Bén lửa và nuôi đám cháy."],["Cột thép","Chặn đạn. Đổ khi nổ mạnh."],["Hàng rào","Cản bầy địch. Đổ sau vài phát."],["Bao cát","Hút đạn và sức nổ."],["Thùng nhiên liệu","Một phát là nổ."],["Bê tông","Đạn chỉ làm mẻ. Chỉ chất nổ phá được."],["Máy hạng nặng","Chịu được mọi thứ trừ chất nổ."],["Thép nhà máy","Tóe lửa và đứng vững."],["Gỗ súc","Vỡ vụn dưới hỏa lực mạnh."],["Mô ổ dịch","Chảy máu khi trúng đạn. Lửa hiệu quả nhất."]]
const HINT={"enemy":"Not met yet|Chưa gặp","boss":"Not met yet|Chưa gặp","elite":"Carried by elite infected|Có trên địch tinh anh","event":"Answer radio calls|Trả lời lời gọi trên bộ đàm","map":"Choose this road between regions|Chọn đường này giữa hai khu","item":"Dropped by elites, caches and Alphas|Rơi từ tinh anh, kho đồ và Alpha",
	"building":"Search buildings in the field|Vào nhà lục đồ","extraction":"Extract from more regions|Rút quân ở nhiều khu hơn","mutation":"Take this organ from the infected|Lấy bộ phận này từ địch","evolution":"Raise this gear to level 4|Nâng trang bị này lên cấp 4","badges":"Not earned yet|Chưa đạt",
	"sites":"Enter more buildings|Vào nhiều nhà hơn","secret":"A black box lies off the road here|Có hộp đen nằm xa đường","class":"Play this class|Chơi lớp này","weapon":"Find or research this weapon|Tìm hoặc nghiên cứu súng này","ally":"Deploy or rescue it|Gọi ra hoặc cứu được","support":"Call this support|Gọi loại yểm trợ này",
	"horde":"Survive more extractions|Sống sót qua nhiều lần rút quân","synergy":"Fit two parts that match|Gắn hai món cùng nhóm","reaction":"Break things near each other|Phá các vật ở gần nhau","branch":"Pick mostly cards of this side|Chọn phần lớn thẻ của nhánh này","corrupt":"Offered after an Alpha falls|Có thể gặp sau khi hạ Alpha",
	"fusion":"Fuse this organ to rank 3|Ghép bộ phận này tới bậc 3","variant":"Alphas carry strains from danger 5|Alpha mang biến thể từ nguy hiểm 5","form":"Upgrade evolved gear in Endless|Nâng trang bị tiến hóa trong Vô tận","status":"Not seen in a fight yet|Chưa gặp khi chiến đấu","material":"Shoot more of the scenery|Bắn thử nhiều loại vật cản"}
# Names the player already sees elsewhere stay readable.
const OPEN=["map","mutation","evolution","badges","secret","class","weapon","support","branch","fusion"]

static func entry(g,group,k):
	var vi=g.language==1
	var b=g.op.build
	var row=["",""]
	match group:
		"item":row=[Passives.LOOT[k],Passives.text(k,vi)+"  ×3: "+Passives.text(k,vi,1)]
		"corrupt":row=[Pacts.LOOT[k],Pacts.text(k,vi)+"  •  "+Pacts.text(k,vi,1)]
		"branch":
			var job=C.CLASSES[k/2]
			var note=b.Identity.text(k/2,1+k%2,vi)
			row=[job.branch[k%2].to_upper(),(h_vi(g,job.name) if vi else job.name)+"  •  "+(note if note else (h_vi(g,job.ultimate) if vi else job.ultimate))]
		"fusion":row=[g.PARTS[k]+" ×3",g.TRAITS[k]]
		"variant":
			var strain=C.ELITES[g.op.tactics.STRAINS[k][0]]
			row=[strain[0].to_upper(),strain[1]]
		"form":row=[b.Ascend.FORMS[k/2][k%2],(b.Ascend.FORMS_VI if vi else b.Ascend.FORMS_TEXT)[k/2][k%2]]
		"status":row=(STATUS_VI if vi else STATUS)[k]
		"material":row=(MATERIAL_VI if vi else MATERIAL)[k]
		"map":row=[C.MAPS[k][0].to_upper(),""]
		"mutation":row=[g.PARTS[k],""]
		"evolution":row=[b.EVOLVED[k],""]
		"badges":row=[g.Prestige.Archive.BADGES[k],""]
		"secret":row=[C.MAPS[k][0].to_upper(),""]
		"class":row=[C.CLASSES[k].name.to_upper(),""]
		"weapon":row=[g.GUNS[k],""]
		"support":row=[C.SUPPORT[k][0].to_upper(),""]
	return row

static func h_vi(g,word):return g.hud.Locale.vi(word)
static func hint(g,group):return HINT[group].get_slice("|",int(g.language==1)) if HINT.has(group) else "—"

# Every id a group can hold. Allies are numbered by family.
static func ids(group,total):
	if group!="ally":return range(total)
	var out=[]
	for i in 4:
		for k in [C.TURRETS,C.DRONES,C.ALLIES,C.MINIONS][i].size():out.append(i*100+k)
	return out

static func missing(g,group,total):
	if group=="badges":return range(g.Prestige.Archive.BADGES.size()).filter(func(i):return not g.achievements.has(g.Prestige.Archive.BADGES[i]))
	var have={}
	for key in g.account.codex:
		if key.get_slice(".",0)==group:have[int(key.get_slice(".",1))]=true
	return ids(group,total).filter(func(k):return not have.has(k))

static func found(g,group):
	var out=[]
	for key in g.account.codex:
		if key.get_slice(".",0)==group:out.append(int(key.get_slice(".",1)))
	return out

static func title(group):return TITLES.get(group,group.to_upper())

# Known entries first, then the ones still to find.
static func list(h,c,desk,group,total,rows):
	var g=h.game
	var gone=missing(g,group,total)
	var art=group in ["item","corrupt","fusion","mutation"]
	var known=found(g,group) if art or group in GROUPS else []
	var count=(known.size() if known else rows.size())+gone.size()
	var plain=not art and not group in GROUPS and rows and not rows.any(func(row):return " / " in row)
	var per=16 if plain else 8
	var pages=maxi(1,ceili(count/float(per)))
	desk.page=wrapi(desk.page,0,pages)
	var first=desk.page*per
	var seen=count-gone.size()
	Post.paper(h,c+Vector2(-526,-172),1052,414)
	for i in mini(per,count-first):
		var n=first+i
		var col=i%2 if plain else 0
		var line=i/2 if plain else i
		var p=c+Vector2(-506+516*col,-162+49*line)
		var wide=496 if plain else 1012
		if line<7:h.line(p+Vector2(4,47),p+Vector2(wide-4,47),"4b463888",1.2)
		var name=""
		var note=""
		var lost=n>=seen
		var id=gone[n-seen] if lost else (known[n] if known else -1)
		if lost:
			name=entry(g,group,id)[0] if group in OPEN else "?????"
			note=hint(g,group) if group!="badges" else preload("res://old/honors.gd").how(g,id)
		elif known:
			var row=entry(g,group,id)
			name=row[0]
			note=row[1] if row[1] else g.TRAITS[id]
		else:
			var cut=rows[n].find(" / ")
			name=rows[n].left(cut).strip_edges() if cut>=0 else rows[n]
			note=rows[n].substr(cut+2).strip_edges() if cut>=0 else ""
		var x=20
		if art:
			x=64
			h.rect(p+Vector2(8,1),44,44,"141311")
			if lost and not group in OPEN:h.label("?",p+Vector2(30,23),27,"a89c88",.5,0)
			else:Spoils.icon(h,p+Vector2(9,2),42,[{"corrupt":"pact","item":"item"}.get(group,"part"),id,1])
			if lost:h.rect(p+Vector2(8,1),44,44,Color(.09,.08,.075,.72))
		if group=="weapon":
			x=132
			var gun=id if lost else g.GUNS.find(name)
			h.rect(p+Vector2(6,1),114,44,"141311")
			h.weapon_art(p+Vector2(62,23),gun,.68)
			if lost:h.rect(p+Vector2(6,1),114,44,Color(.09,.08,.075,.72))
		var tint=Post.FADED if lost else ("e9a5e4" if group=="corrupt" else Post.PEN)
		if plain:
			h.fit(name,p+Vector2(x,24),wide-x-14,22,tint,0,0)
		else:
			h.fit(name,p+Vector2(x,24),322-x,21,tint,0,0)
			h.fit(note,p+Vector2(334,24),662,19,Post.FADED if lost else Post.PEN,0,0)
	if pages>1:Post.pager(h,c+Vector2(266,248),desk.page,pages,260)

# The formula book: element down, form across. A square opens its name once made.
# A gold line under it is the secret of that square, and page two tells them all.
static func mixes(h,c,desk):
	var g=h.game
	desk.page=wrapi(desk.page,0,2)
	Post.pager(h,c+Vector2(266,248),desk.page,2,260)
	if desk.page==1:
		secrets(h,c)
		return
	var i=int(g.language==1)
	var Combo=g.mix.get_script()
	var Secret=g.mix.secret.get_script()
	var tints=g.mix.look.TINT
	var p=c+Vector2(-526,-166)
	for f in 5:h.fit(Combo.FORMS[f][i],p+Vector2(136+f*185+88,14),170,23,Post.FADED,.5,0)
	for e in 4:
		var y=38+e*92
		h.rect(p+Vector2(0,y+8),6,66,tints[e])
		h.fit(Combo.ELEMENTS[e][i],p+Vector2(20,y+41),108,27,tints[e],0,0)
		for f in 5:
			var at=p+Vector2(136+f*185,y)
			var made="mix.%d"%(e*5+f) in g.account.codex
			var own=Secret.LIST.find_custom(func(r):return r[Secret.EL]==e and r[Secret.SHAPE]==f)
			var found_out=own>=0 and "mix.%d"%(Secret.FIRST+own) in g.account.codex
			Post.paper(h,at,176,82,false,"343c20" if made else "26241e")
			if made:
				h.rect(at+Vector2(8,72),160,4,tints[e])
				h.fit(Combo.NAMES[e][f][i],at+Vector2(88,24 if own>=0 else 38),160,25,Post.PEN,.5,0)
				if found_out:h.fit(Secret.NAMES[own][i],at+Vector2(88,53),160,19,h.GOLD,.5,0)
				elif own>=0:h.label("?",at+Vector2(88,53),19,"8d7a45",.5,0)
			else:h.label("?",at+Vector2(88,41),30,"6b6553",.5,0)

# The twelve guns with a name of their own. The gun shows before the rest does.
static func secrets(h,c):
	var g=h.game
	var i=int(g.language==1)
	var Secret=g.mix.secret.get_script()
	Post.paper(h,c+Vector2(-526,-172),1052,414)
	for n in Secret.LIST.size():
		var r=Secret.LIST[n]
		var known="mix.%d"%(Secret.FIRST+n) in g.account.codex
		var p=c+Vector2(-512+520*(n%2),-164+67*(n/2))
		h.rect(p,6,56,g.mix.look.TINT[r[Secret.EL]] if known else "3c382e")
		h.rect(p+Vector2(12,2),104,52,"141311")
		h.weapon_art(p+Vector2(64,28),r[Secret.GUNS][0],.7)
		if not known:
			h.rect(p+Vector2(12,2),104,52,Color(.09,.08,.075,.78))
			h.label("?",p+Vector2(136,28),28,"6b6553",.5,0)
			continue
		h.fit(Secret.NAMES[n][i],p+Vector2(126,15),376,23,h.GOLD,0,0)
		Post.words(h,Secret.NAMES[n][2+i],p+Vector2(126,36),378,16,Post.PEN,2,0.,17.)

# Gun parts found in any run. Older accounts knew the living ones as organs.
static func parts_seen(g):
	var out=[]
	for i in g.bag.ITEMS.size():
		var graft=g.bag.ITEMS[i][4]
		if "part.%d"%i in g.account.codex or i<30 and graft>=0 and "mutation.%d"%graft in g.account.codex:out.append(i)
	return out

static func parts(h,c,desk):
	var g=h.game
	var known=parts_seen(g)
	for i in g.bag.ITEMS.size():
		var p=c+Vector2(-526+(i%10)*105.6,-172+(i/10)*103)
		var row={"kind":"item","id":i,"rank":1}
		var own=i in known
		h.rect(p+Vector2(13,0),76,76,g.bag.RARE[g.bag.rare(row)] if own else "3c382e")
		h.rect(p+Vector2(15,2),72,72,"141311")
		if own:desk.bags.pic(h,p+Vector2(51,38),row,34.)
		else:h.label("?",p+Vector2(51,38),30,"6b6553",.5,0)
		h.fit(g.bag.ITEMS[i][5+int(g.language==1)] if own else "",p+Vector2(51,88),102,17,Post.PEN if own else Post.FADED,.5,0)

# Portrait pages keep a dark shape for hosts and Alphas not met yet.
static func portraits(h,c,desk,rows,total):
	var g=h.game
	var group="boss" if desk.filter==2 else "enemy"
	var all=rows+missing(g,group,total).map(func(k):return "%s.%d"%[group,k])
	desk.page=wrapi(desk.page,0,all.size())
	if desk.page<rows.size():
		g.op.threat.Specimens.show(h,c,desk,all)
		return
	var id=int(all[desk.page].get_slice(".",1))
	var at=c+Vector2(-526,-168)
	Post.photo(h,at,Vector2(400,400),("titan" if id>39 else "alpha") if group=="boss" else "hosts",id-40*int(group=="boss" and id>39))
	h.rect(at+Vector2(1.5,1.5),397,397,Color(.07,.065,.06,.93))
	h.label("?",at+Vector2(200,196),130,"a89c88",.5,0)
	h.fit(Post.w(h,"NOT MET YET","CHƯA GẶP"),at+Vector2(428,32),620,42,Post.PEN,0,0)
	Post.words(h,hint(g,group),at+Vector2(428,84),620,22,Post.FADED,2)
	Post.pager(h,c+Vector2(266,248),desk.page,all.size(),260)

# Once a second in the field: which states are on show right now.
static func watch(b,g):
	var seen=[false,false,false,false,false,g.op.s.slow>0.,g.op.s.wound>0.,b.s.adrenal>0.]
	for z in g.enemies:
		if z.burning>0.:seen[0]=true
		if z.poison>0.:seen[1]=true
		if z.bleed>0.:seen[2]=true
		if z.frozen>0.:seen[3]=true
		if z.shield>0.:seen[4]=true
	for i in 8:
		if seen[i]:note(b,g,"status",i)

static func note(b,g,group,id):
	var key=group+str(id)
	if b.items.known.has(key):return
	b.items.known[key]=true
	g.op.discover(g,group,id)

static func surface(b,g,kind):
	var id=SURFACE.find(kind)
	if id>=0:note(b,g,"material",id)
