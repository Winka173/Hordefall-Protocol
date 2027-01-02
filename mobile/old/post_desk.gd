extends RefCounted
# Class and difficulty, headquarters, workshop, skills and the last decision.
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const Gallery=preload("res://old/art/gallery.gd")
const Spoils=preload("res://old/spoils.gd")

# Choose a class, choose how hard, go. The chosen one stands in the scene
# behind the page, see stage.gd. Without the scene a picture takes its place.
const MODES=[["EASY","DỄ THỞ","Blows hurt less. Good for a first run.","Đòn đánh nhẹ hơn. Hợp với lượt đầu."],
	["STANDARD","CHUẨN","Harder blows, more elites, 30% more money.","Đòn nặng hơn, nhiều tinh anh, tiền +30%."],
	["NIGHTMARE","ÁC MỘNG","Brutal blows, packs of elites, 80% more money.","Đòn rất nặng, đầy tinh anh, tiền +80%."]]
# What Nightmare says after it has been beaten once and twice.
const WORSE=[["Beaten once. Apex infected come early, 90% more money.","Đã thắng một lần. Dị thể Apex tới sớm, tiền +90%."],
	["Beaten twice. Every region goes dark, 100% more money.","Đã thắng hai lần. Khu nào cũng mất điện, tiền +100%."]]
static func brief(h,c,_desk):
	var g=h.game
	var a=g.account
	var hero=C.CLASSES[g.job]
	var ready=g.job in a.classes
	var live=g.stage.on(g)
	var side=c+Vector2(64,-318)
	if live:
		h.bevel(side,502,636,7,"5a5442")
		h.bevel(side+Vector2(1.5,1.5),499,633,6,"1c1b17")
	# The first button is the one that leads on.
	var q=side+Vector2(20,0)
	if ready:Post.key(h,q+Vector2(0,466),462,Post.w(h,"START","BẮT ĐẦU"),"deploy",true,150,64)
	else:
		var rich=a.credits>=35
		var tint=Post.slab(h,q+Vector2(0,466),462,112,"unlock",rich,false,not rich)
		h.fit(Post.w(h,"HIRE","TUYỂN"),q+Vector2(32,521),250,46,tint,0,0)
		Post.icon(h,q+Vector2(350,521),"credit",1.7)
		h.label("35",q+Vector2(430,521),44,tint if rich else Post.RED,1,0)
		h.fit(Post.w(h,"You have %d","Bạn có %d")%a.credits,q+Vector2(231,600),440,22,Post.FADED,.5,0)
	for i in 2:
		var at=c+Vector2(-526 if i==0 else -60,-65)
		Post.slab(h,at,84,130,["prev","forward"][i])
		Post.chevron(h,at+Vector2(42,64),Post.PEN,i*2-1,2.1)
	if not live:Post.photo(h,c+Vector2(-424,-240),Vector2(346,470),"operators",g.job)
	if not ready:Post.icon(h,c+Vector2(-251,-40),"lock",5.)
	h.fit(h.caps(hero.name),q+Vector2(231,42),456,50,Post.PEN,.5,0)
	Post.words(h,preload("res://old/calling.gd").WAY[g.job][int(g.language==1)],q+Vector2(231,92),446,23,h.GOLD,2,.5)
	if ready:
		for i in 3:
			var at=q+Vector2(0,154+i*100)
			var tint=Post.slab(h,at,462,90,"level_%d"%i,false,i==level(g))
			h.fit(MODES[i][int(g.language==1)],at+Vector2(22,30),300,31,tint,0,0)
			var step=g.desk.steep(g,i)
			h.fit((WORSE[step-9] if step>8 else MODES[i].slice(2))[int(g.language==1)],at+Vector2(22,65),418,20,Post.PEN if i==level(g) else Post.FADED,0,0)
			for j in i+1:Post.icon(h,at+Vector2(432-j*34,30),"skull",1.2)
	else:
		var note=preload("res://old/feats.gd").line(g,g.job)
		if note:
			h.fit(Post.w(h,"OPENS WHEN YOU","MỞ KHI BẠN"),q+Vector2(231,196),440,21,Post.FADED,.5,0)
			var used=Post.words(h,note.get_slice("•",0).strip_edges(),q+Vector2(231,236),440,27,Post.PEN,2,.5)
			if "•" in note:h.fit(note.get_slice("•",1).strip_edges(),q+Vector2(231,240+used*34),440,27,h.GOLD,.5,0)
			h.fit(Post.w(h,"OR","HOẶC"),q+Vector2(231,420),440,22,Post.FADED,.5,0)

static func level(g):
	var steps=g.desk.LEVELS
	return 2 if g.danger>=steps[2] else int(g.danger>=steps[1])

static func archive(h,c,_desk):
	var g=h.game
	Post.purse(h,c,[["credit",g.account.credits]])
	var rows=[["service",Post.w(h,"CLASSES AND LOOKS","LỚP VÀ NGOẠI HÌNH")],["database",Post.w(h,"COLLECTION","SỔ SƯU TẬP")],["practice_build",Post.w(h,"FIRING RANGE","TRƯỜNG BẮN")],["options","SETTINGS"]]
	var top=-196 if g.saved.is_empty() else -230
	for i in 4:
		var at=c+Vector2(-526+i*266,top)
		var tint=Post.slab(h,at,254,356,rows[i][0])
		var pic=at+Vector2(10,10)
		match i:
			0:Post.photo(h,pic,Vector2(234,264),"operators",g.job)
			1:Post.photo(h,pic,Vector2(234,264),"hosts",33)
			2:Post.gun(h,pic,234,264,9,1.5)
			3:
				h.rect(pic,234,264,"141311")
				for j in 3:
					var y=80+j*52
					h.rect(pic+Vector2(42,y-3),150,6,"6b6553")
					h.rect(pic+Vector2(42,y-3),[100,44,78][j],6,"f0bb3c")
					h.disk(pic+Vector2(42+[100,44,78][j],y),13,Color(Post.PEN))
		h.fit(h.caps(rows[i][1]),at+Vector2(127,314),234,28,tint,.5,0)
	if not g.saved.is_empty():Post.key(h,c+Vector2(-526,146),1052,Post.w(h,"CONTINUE ARCADE","TIẾP TỤC CHẾ ĐỘ CŨ")+"   •   %d"%(g.saved.room+1),"continue",false,72,24)
	memorial(h,c+Vector2(-340,248))

# Those who did not come back: one scratch each, the last three by name. The
# strip opens the history of all runs.
static func memorial(h,p):
	var runs=h.game.account.history
	if runs.is_empty():return
	var lost=runs.filter(func(r):return not r.get("win",false) and not r.get("extract",false))
	Post.slab(h,p,866,58,"records18")
	if lost.is_empty():
		h.fit("RUN HISTORY",p+Vector2(433,29),700,24,Post.PEN,.5,0)
		return
	h.fit(Post.w(h,"IN MEMORY","TƯỞNG NHỚ"),p+Vector2(22,29),170,22,Post.FADED,0,0)
	for i in mini(lost.size(),15):
		var at=p+Vector2(200+i*8+(i/5)*10,17)
		if i%5==4:h.line(at+Vector2(-36,20),at+Vector2(-2,4),Color(Post.PEN,.75),2.)
		else:h.line(at,at+Vector2(1.5*sin(i*2.),24),Color(Post.PEN,.75),2.)
	var names=lost.slice(0,3).map(func(r):return h.caps(C.CLASSES[int(r.job)].name)+"  "+h.clock(r.time))
	h.fit("     ".join(names),p+Vector2(844,29),480,21,Post.PEN,1,0)

static func forge(h,c,desk):
	var g=h.game
	var b=g.op.build
	var s=b.s
	Post.purse(h,c,[["scrap",g.scrap]])
	if desk.more:
		bench(h,c)
		return
	for i in 5:Post.gear(h,c+Vector2(-526,-236+i*67),560,60,Spoils.GEAR_ICON[i],b.KIT[i],"","",s.gear[i],4,b.cost(i) if s.gear[i]<4 else -1,g.scrap,"gear_"+str(i))
	var hurt=g.player.health<g.max_health()
	Post.gear(h,c+Vector2(-526,117),560,60,3,Post.w(h,"HEAL","HỒI MÁU")+"   %d / %d"%[ceili(maxf(0.,g.player.health)),roundi(g.max_health())],"" if hurt else Post.w(h,"FULL","ĐẦY MÁU"),"",0,0,12 if hurt else -1,g.scrap,"heal18")
	Spoils.bag(h,c+Vector2(58,-236),desk)
	if b.Ascend.on(g):
		Post.key(h,c+Vector2(-120,248),310,"ADVANCED GEAR","ascend",false,58,23)
		Post.key(h,c+Vector2(206,248),320,Post.w(h,"MORE","KHÁC"),"extras",false,58,23)
	else:Post.key(h,c+Vector2(206,248),320,Post.w(h,"MORE","KHÁC"),"extras",false,58,23)

static func bench(h,c):
	var g=h.game
	var b=g.op.build
	var s=b.s
	var kinds=["NONE","TOXIN","FROST","FIRE"]
	var at=c+Vector2(-526,-216)
	Post.field(h,at,518,104,Post.w(h,"BULLET EFFECT","HIỆU ỨNG ĐẠN"),kinds[s.mod],"refit","",false,false)
	Post.chip(h,at+Vector2(500,51),6,"scrap",g.scrap)
	Post.field(h,at+Vector2(534,0),518,104,Post.w(h,"FIGHTS BESIDE YOU","ĐI CÙNG BẠN"),g.op.team.NAMES[s.family][s.subtype][0],"subtype")
	at.y+=118
	var loose=s.mod or s.gear[0]>1
	var tint=Post.slab(h,at,518,84,"recycle",false,false,not loose)
	h.fit(Post.w(h,"TAKE GUN UPGRADES OFF","THÁO ĐỒ TRÊN SÚNG"),at+Vector2(20,41),370,24,tint,0,0)
	h.label("+5",at+Vector2(454,41),24,h.LIME if loose else Post.DIM,1,0)
	Post.icon(h,at+Vector2(480,41),"scrap")
	Post.key(h,at+Vector2(534,0),518,"SYNERGIES","links",false,84,25)
	Post.key(h,at+Vector2(0,98),1052,"FITTING ROOM","fitting",false,84,25)

static func skills(h,c,desk):
	var g=h.game
	var b=g.op.build
	var hero=C.CLASSES[b.job]
	var vi=g.language==1
	Post.purse(h,c,[["plus",Post.w(h,"%d POINT" if b.s.points==1 else "%d POINTS","%d ĐIỂM")%b.s.points]])
	var open=range(12).filter(func(i):return b.eligible(i))
	var pick=desk.pick.get("skills",open[0] if open else 0)
	desk.pick["skills"]=pick
	for col in 2:
		var x=c.x-526+col*336
		h.fit(h.caps(hero.branch[col]),Vector2(x+2,c.y-222),320,24,h.GOLD,0,0)
		for j in 6:
			var i=col*6+j
			var p=Vector2(x,c.y-198+j*66)
			var own=b.has_skill(i)
			var can=b.eligible(i)
			var tint=Post.slab(h,p,322,58,"see_"+str(i),false,own,not own and not can)
			if pick==i:h.rect(p+Vector2(5,6),5,46,h.GOLD)
			if own:Post.tick(h,p+Vector2(32,28),h.LIME)
			elif can:Post.icon(h,p+Vector2(32,28),"plus")
			else:Post.icon(h,p+Vector2(32,29),"lock",.9)
			h.fit(h.caps(hero.skill[i]),p+Vector2(58,28),252,21,tint,0,0)
	# Seven skills and one finished branch wake the ultimate.
	var done=b.s.ultimate
	var p=c+Vector2(-326,248)
	var tint=Post.slab(h,p,458,58,"see_12",false,done,not done)
	if pick==12:h.rect(p+Vector2(5,6),5,46,h.GOLD)
	Post.icon(h,p+Vector2(32,28),"skull" if done else "lock")
	h.fit(h.caps(hero.ultimate),p+Vector2(58,28),256 if not done else 386,22,tint,0,0)
	if not done:Post.pips(h,p+Vector2(326,28),mini(7,b.s.nodes.size()),7,"ffe85c",12.,5.)
	var q=c+Vector2(150,-236)
	if pick==12:
		var text=b.Identity.text(b.job,0,vi)
		if not done:text=Post.w(h,"Learn 7 skills and finish one branch.","Học 7 kỹ năng và xong một nhánh.")+(" "+text if text else "")
		Post.detail(h,q,376,470,hero.ultimate,text)
		for i in 2:
			var tail=b.Identity.text(b.job,1+i,vi)
			if tail:Post.words(h,h.caps(hero.branch[i])+": "+tail,q+Vector2(24,280+i*92),328,20,h.GOLD if done and b.Identity.side(b)==i else Post.FADED,3)
	else:
		var can=b.eligible(pick)
		var own=b.has_skill(pick)
		Post.detail(h,q,376,470,hero.skill[pick],b.Talents.text(b.job,pick,vi),Post.w(h,"LEARN","HỌC") if can else "","node_"+str(pick))
		if own:
			Post.tick(h,q+Vector2(36,424),h.LIME,1.2)
			h.fit(Post.w(h,"LEARNED","ĐÃ HỌC"),q+Vector2(60,424),290,24,h.LIME,0,0)
		elif not can:h.fit(Post.w(h,"No points left","Hết điểm kỹ năng") if pick%6==0 or b.has_skill(pick-1) else Post.w(h,"Learn the one above first","Học kỹ năng phía trên trước"),q+Vector2(24,424),328,21,Post.DIM,0,0)
	Post.key(h,c+Vector2(150,248),376,"WORKSHOP","forge",false,58,24)

static func decision(h,c):
	var g=h.game
	var o=g.op
	Post.photo(h,c+Vector2(-526,-236),Vector2(1052,220),"scene",o.s.map)
	for i in 2:
		var at=c+Vector2(-526+i*534,4)
		var tint=Post.slab(h,at,518,216,["evacuate","stay"][i],i==0)
		h.fit(h.caps(["EXTRACT","STAY & FIGHT"][i]),at+Vector2(259,82),470,48,tint,.5,0)
		var note=[["Go home with the win and the pay.","Về nhà, mang theo chiến thắng và tiền công."],["Endless waves. The win stays yours.","Bầy kéo tới không dứt. Trận thắng vẫn được tính."]][i][int(g.language==1)]
		h.fit(note,at+Vector2(259,138),470,22,"3a2a12" if i==0 else Post.FADED,.5,0)
	if g.desk.bags.live(g):Post.key(h,c+Vector2(8,248),518,Post.w(h,"CHOOSE A CARD","CHỌN MỘT THẺ") if g.bag.s.due>0 else Post.w(h,"OPEN THE BAG","MỞ BA LÔ"),"bag",false,58)
	elif o.s.picks:Post.key(h,c+Vector2(8,248),518,"REWARD READY    ×%d"%o.s.picks.size(),"claim",false,58)
