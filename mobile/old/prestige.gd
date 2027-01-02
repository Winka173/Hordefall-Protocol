extends RefCounted
# Recognition and starting options kept by the account. Nothing here multiplies
# damage: a starting kit is one small item chosen instead of another.
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const Archive=preload("res://old/archive.gd")
const Mastery=preload("res://old/mastery.gd")
const MARKS=["WIN","DANGER 3","DANGER 6","DANGER 10","ENDLESS 3","ENDLESS 6","ENDLESS 10","SIX ALPHA FAMILIES","APEX ALPHA","FULL GEAR","FIELD CROSS"]
const MARKS_VI=["Thắng","Nguy hiểm 3","Nguy hiểm 6","Nguy hiểm 10","Vô tận 3","Vô tận 6","Vô tận 10","Đủ 6 họ Alpha","Alpha Apex","Tiến hóa đủ trang bị","Huân chương chiến trường"]
# Two lines over each column. DANGER and ENDLESS sit over three columns.
const HEADS=["|WIN","|3","DANGER|6","|10","|3","ENDLESS TIER|6","|10","SIX ALPHA|FAMILIES","APEX|ALPHA","EVOLVED|GEAR","FIELD|CROSS"]
const HEADS_VI=["|THẮNG","|3","ĐỘ NGUY HIỂM|6","|10","|3","CẤP VÔ TẬN|6","|10","ĐỦ 6 HỌ|ALPHA","ALPHA|APEX","TIẾN HÓA|ĐỒ","HUÂN|CHƯƠNG"]
const FAMILIES=[8,16,24,30,36,40,42,44]
const SUPPLY=["STANDARD","ARMOR PLATE","SCRAP TIN","MED GEL"]
const SUPPLY_TEXT=["Nothing extra","+1 armor","+8 scrap","+1 Med Gel"]
const SUPPLY_VI=["Không mang thêm","+1 giáp","+8 phế liệu","+1 Gel y tế"]
const CALLS=[0,2,4,1]
const VARIANTS=["STANDARD","RAPID","HEAVY"]
const VARIANTS_TEXT=["Normal strength and recovery","30% weaker and shorter, recovers 35% faster","40% stronger and longer, recovers 40% slower"]
const VARIANTS_VI=["Mạnh và hồi như thường","Yếu và ngắn hơn 30%, hồi nhanh hơn 35%","Mạnh và dài hơn 40%, hồi chậm hơn 40%"]
const VARIANT_ZONES=[0,8,16]
const FINISH=["FIELD","BRASS","ARCTIC","BLACK ARCHIVE"]
const FINISH_TINT=["","d8a94a","b9d7e2","8b2f3b"]
const DANGERS=["Standard Expedition","More infected at once","More specialists","More elites","Hordes use a second road","Alphas may carry a strain","Lost events raise the threat","Elites often carry two traits","Larger extraction hordes","Apex infected join every region","Nightmare. Every rule above, in the dark"]
const DANGERS_VI=["Viễn chinh thường","Nhiều địch cùng lúc hơn","Nhiều địch đặc biệt hơn","Nhiều tinh anh hơn","Bầy đánh thêm từ một đường nữa","Alpha có thể mang biến thể","Lỡ sự kiện thì đe dọa tăng","Tinh anh thường có hai đặc tính","Bầy lúc rút quân đông hơn","Địch Apex xuất hiện ở mọi khu","Ác mộng. Gộp mọi luật trên, trong bóng tối"]

static func kit(a):
	return a.get("kit",{})

static func supplies(a):
	var ids=[0]
	for i in 3:
		if 18+i in a.research:ids.append(1+i)
	return ids

static func calls(a):
	var ids=[0]
	for i in 3:
		if 21+i in a.research:ids.append(1+i)
	return ids

static func variants(a,job):
	return range(3).filter(func(i):return Mastery.zones(a,job)>=VARIANT_ZONES[i])

static func boxes(a):
	return a.codex.filter(func(key):return key.begins_with("secret.")).size()

static func finishes(a):
	var ids=[0]
	if a.wins>0:ids.append(1)
	if a.marks.size()>=4:ids.append(2)
	if boxes(a)>=5:ids.append(3)
	return ids

static func titles(g):
	return [""]+Archive.BADGES.filter(func(name):return g.achievements.has(name))+(["ARCHIVIST"] if boxes(g.account)>=10 else [])

static func pick(a,key,allowed,fallback=0):
	var id=kit(a).get(key,fallback)
	return id if id in allowed else fallback

static func variant(a,job):return pick(a,"variant%d"%job,variants(a,job))

# Granted once when a new run begins. A reload never reaches this.
static func outfit(g):
	var a=g.account
	g.op.s.support=CALLS[pick(a,"call",calls(a))]
	g.op.build.s.variant=variant(a,g.op.s.job)

static func cycle(g,action):
	var a=g.account
	if not a.has("kit"):a["kit"]={}
	var key={"kitsupply":"supply","kitcall":"call","kitform":"variant%d"%g.job,"kitfinish":"finish","kittitle":"title"}[action]
	var list
	match action:
		"kitsupply":list=supplies(a)
		"kitcall":list=calls(a)
		"kitform":list=variants(a,g.job)
		"kitfinish":list=finishes(a)
		"kittitle":list=titles(g)
	var now=a.kit.get(key,list[0])
	a.kit[key]=list[(list.find(now)+1)%list.size()]
	g.save_game()

static func score(a,job):
	var r=a.service.get(job,{})
	var b=a.board.get(job,{})
	var danger=b.get("danger",0 if job in a.marks else -1)
	var tier=b.get("tier",0)
	return [job in a.marks,danger>=3,danger>=6,danger>=10,tier>=3,tier>=6,tier>=10,b.get("families",[]).size()>=6,b.get("apex",false),b.get("gear",false),r.get("cross",false)]

# Marks are only ever added, so later content cannot take one away.
static func finish(g,extracted):
	preload("res://old/cosmetics.gd").finish(g)
	preload("res://old/feats.gd").finish(g)
	var a=g.account
	var s=g.op.s
	if not a.has("board"):a["board"]={}
	var b=a.board.get(s.job,{"danger":-1,"tier":0,"families":[],"apex":false,"gear":false})
	if s.won:b.danger=maxi(b.danger,s.danger)
	b.tier=maxi(b.tier,s.tier)
	for key in s.seen:
		if not key.begins_with("boss."):continue
		var id=int(key.get_slice(".",1))
		for i in FAMILIES.size():
			if id<FAMILIES[i]:
				if i not in b.families:b.families.append(i)
				if i==5:b.apex=true
				break
	if g.op.build.s.gear.min()>=4:b.gear=true
	a.board[s.job]=b
	if not a.has("records"):a["records"]={}
	if not a.has("splits"):a["splits"]={}
	# The same records again by danger, by class and by number of rules.
	for key in ["d%d"%s.danger,"c%d"%s.job,"m%d"%g.op.Rules.ids(s).size()]:
		if not a.splits.has(key):a.splits[key]={}
		record(g,s,a.splits[key])
	record(g,s,a.records)

static func record(g,s,r):
	r["runs"]=r.get("runs",0)+1
	r["wins"]=r.get("wins",0)+int(s.won)
	if s.won and s.won_at>0:r["fastest"]=mini(r.get("fastest",s.won_at),s.won_at)
	if s.won:r["danger"]=maxi(r.get("danger",0),s.danger)
	var dealt=0
	for row in s.sources.values():dealt+=row[0]
	for pair in [["endless",int(s.overtime)],["tier",s.tier],["kills",g.kills],["bosses",s.bosses],["rescued",s.rescued],["dealt",dealt],["healed",int(s.healed)],["blocked",int(s.blocked)]]:
		r[pair[0]]=maxi(r.get(pair[0],0),pair[1])

static func board(h,c,desk):
	if desk.more:
		tallies(h,c,desk)
		return
	var g=h.game
	var vi=g.language==1
	var done=score(g.account,g.job)
	var p=c+Vector2(-526,-236)
	for i in 2:
		var at=p+Vector2(i*250,120)
		Post.slab(h,at,60,110,["prev","forward"][i])
		Post.chevron(h,at+Vector2(30,54),Post.PEN,i*2-1,1.6)
	Post.photo(h,p+Vector2(68,88),Vector2(174,174),"operators",g.job)
	h.fit(h.caps(C.CLASSES[g.job].name),p+Vector2(155,304),310,32,Post.PEN,.5,0)
	h.label("%d / 11"%done.count(true),p+Vector2(155,346),26,Post.FADED,.5,0)
	for i in 11:
		var at=c+Vector2(-190+(i%2)*362,-236+(i/2)*78)
		Post.paper(h,at,354,68,false,"343c20" if done[i] else "26241e")
		if done[i]:Post.tick(h,at+Vector2(34,33),h.LIME,1.2)
		else:h.rect(at+Vector2(26,31),16,3,"6b6553")
		h.fit(h.caps((MARKS_VI if vi else MARKS)[i]),at+Vector2(66,33),276,22,Post.PEN if done[i] else Post.FADED,0,0)
	Post.key(h,c+Vector2(236,248),290,Post.w(h,"RECORDS","KỶ LỤC"),"extras",false,58)

static func tallies(h,c,desk):
	var g=h.game
	var a=g.account
	var vi=g.language==1
	var cuts=[""]+["d","c","m"].reduce(func(out,kind):return out+range(16).map(func(i):return kind+str(i)).filter(func(key):return a.get("splits",{}).has(key)),[])
	desk.split=wrapi(desk.split,0,cuts.size())
	var cut=cuts[desk.split]
	var r=a.splits[cut] if cut else a.get("records",{})
	var view=Post.w(h,"ALL RUNS","MỌI LƯỢT CHƠI")
	if cut:
		var n=int(cut.substr(1))
		view={"d":("NGUY HIỂM %d" if vi else "DANGER %d")%n,"c":h.Locale.vi(C.CLASSES[n].name) if vi else C.CLASSES[n].name,"m":("%d LUẬT" if vi else "%d RULES")%n}[cut.left(1)]
	Post.field(h,c+Vector2(-526,-226),1052,84,Post.w(h,"SHOW","XEM"),view,"splitview")
	var rows=[[h.clock(r.fastest) if r.has("fastest") else "—",Post.w(h,"Fastest win","Thắng nhanh nhất")],[h.clock(r.get("endless",0)),Post.w(h,"Endless","Vô tận")],[r.get("danger",0),Post.w(h,"Danger","Nguy hiểm")],[r.get("kills",0),Post.w(h,"Killed","Đã hạ")],[r.get("bosses",0),Post.w(h,"Alphas","Alpha")],[r.get("rescued",0),Post.w(h,"Rescued","Đã cứu")]]
	for i in 6:
		var at=c+Vector2(-526+(i%3)*356,-122+(i/3)*160)
		Post.paper(h,at,340,146)
		h.fit(rows[i][0],at+Vector2(170,58),310,44,Post.PEN,.5,0)
		h.fit(rows[i][1],at+Vector2(170,108),310,21,Post.FADED,.5,0)

static func locker(h,c,_desk):
	var g=h.game
	var a=g.account
	var vi=g.language==1
	var hero=C.CLASSES[g.job]
	var supply=pick(a,"supply",supplies(a))
	var call_id=pick(a,"call",calls(a))
	var form=variant(a,g.job)
	var finish=pick(a,"finish",finishes(a))
	var title=pick(a,"title",titles(g),"")
	var next=VARIANT_ZONES.filter(func(n):return n>Mastery.zones(a,g.job))
	var rows=[
		[Post.w(h,"EXTRA SUPPLY","ĐỒ MANG THÊM"),SUPPLY[supply],(SUPPLY_VI if vi else SUPPLY_TEXT)[supply],"kitsupply"],
		["FIRST SUPPORT CALL",C.SUPPORT[CALLS[call_id]][0],"","kitcall"],
		[hero.active,VARIANTS[form],(VARIANTS_VI if vi else VARIANTS_TEXT)[form] if form or not next else ("Dọn %d khu để có kiểu mới" if vi else "Clear %d zones for a new type")%next[0],"kitform"],
		["WEAPON FINISH",FINISH[finish],"","kitfinish"],
		["TITLE",title if title else "NONE","","kittitle"],
		["","COSMETICS","","looks"]]
	for i in rows.size():line(h,c+Vector2(-526+(i%2)*534,-226+(i/2)*148),rows[i])

static func line(h,p,row):
	Post.field(h,p,518,134,row[0],row[1],row[3],"",false,true,row[2])
