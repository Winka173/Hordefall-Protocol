extends RefCounted
# The title, the pause page and the end of a run. As few words as possible.
const Post=preload("res://post.gd")
const C=preload("res://catalog.gd")
const Spoils=preload("res://spoils.gd")

# The right edge of the column of entries. The figure stands beside it.
static func edge(wide):return maxf(56.,wide*.055)+440.

# The name of the game over the live scene, and three or four big entries.
static func title(h):
	var g=h.game
	var x=h.left+maxf(56.,h.view.x*.055)
	var dark=Color(.045,.043,.05,.9)
	var none=Color(dark,0.)
	var a=x+230.
	var b=x+760.
	h.rect(Vector2(-60,-60),a+60,h.view.y+120,dark)
	h.quad(Vector2(a,-60),Vector2(b,-60),Vector2(b,h.view.y+60),Vector2(a,h.view.y+60),PackedColorArray([dark,none,none,dark]))
	h.quad(Vector2(-60,h.view.y-170),Vector2(h.view.x+60,h.view.y-170),Vector2(h.view.x+60,h.view.y+60),Vector2(-60,h.view.y+60),PackedColorArray([none,none,Color(dark,.62),Color(dark,.62)]))
	var quit=not g.mobile
	var y=h.view.y*.5-(334. if quit else 284.)
	logo(h,Vector2(x-6,y+74))
	var run=g.expedition_saved
	var kept=run.get("protocol",{}).get("s",{})
	var p=Vector2(x,y+212)
	var tint=Post.slab(h,p,440,132,"hq",true)
	h.fit(Post.w(h,"PLAY","CHƠI") if run.is_empty() else Post.w(h,"CONTINUE","CHƠI TIẾP"),p+Vector2(28,50),384,60,tint,0,0)
	var hero=h.caps(C.CLASSES[clampi(int(kept.get("job",g.job)),0,15)].name)
	if not run.is_empty():hero+="    /    "+h.caps(C.MAPS[clampi(int(kept.get("map",12)),0,C.MAPS.size()-1)][0])
	h.fit(hero,p+Vector2(30,102),380,22,"4a3512",0,0)
	Post.chevron(h,p+Vector2(404,64),tint,1.,2.1)
	var rows=[[Post.w(h,"BASE","CĂN CỨ"),"archive"],["SETTINGS","options"]]
	if quit:rows.append(["QUIT","quit"])
	p.y+=146.
	for row in rows:
		var ink=Post.slab(h,p,440,99,row[1])
		h.fit(h.caps(row[0]),p+Vector2(30,48),380,36,ink,0,0)
		p.y+=112.

# Paint on a road sign, torn by four claws.
static func logo(h,p):
	h.draw_set_transform(p,-.045)
	h.label("HORDEFALL",Vector2(0,0),142,h.GOLD,0,14)
	h.poly([Vector2(4,72),Vector2(438,72),Vector2(424,118),Vector2(0,118)],"8c2f1f")
	h.label("PROTOCOL",Vector2(22,94),46,h.PAPER,0,0)
	for i in 4:
		var s=Vector2(330+i*34,-64+i*7)
		var e=s+Vector2(-74,134-i*9)
		var side=(e-s).orthogonal().normalized()*(5.5-absf(i-1.4)*1.5)
		var m=s.lerp(e,.42)+Vector2(-5,0)
		h.quad(s,m+side,e,m-side,PackedColorArray([Color("0d0c0e")]))
	h.draw_set_transform(Vector2.ZERO)

static func pause(h):
	var g=h.game
	var c=h.view*.5
	Post.panel(h,c,900,500)
	h.label(h.caps("PAUSED"),c+Vector2(-410,-204),42,Post.PEN,0,0)
	var p=c+Vector2(-410,-160)
	Post.key(h,p,390,Post.w(h,"CONTINUE","CHƠI TIẾP"),"pause",true,130,46)
	Post.key(h,p+Vector2(0,144),390,"SETTINGS","options",false,94,30)
	Post.key(h,p+Vector2(0,252),390,Post.w(h,"MAIN SCREEN","MÀN HÌNH CHÍNH"),"menu",false,94,30)
	var bags=g.desk.bags
	if bags.live(g):bags.glance(h,c+Vector2(20,-160),390)
	else:carried(h,c+Vector2(20,-204),390)

# Fitted parts and found items: pictures and counts, nothing else.
static func carried(h,p,w):
	var g=h.game
	h.fit(Post.w(h,"FITTED PARTS","ĐỒ ĐANG GẮN"),p,w,22,Post.FADED,0,0)
	var edge=(w-28.)/3.
	for i in 3:
		var at=p+Vector2(i*(edge+14),26)
		Post.paper(h,at,edge,112)
		if i>=g.parts.size():
			h.rect(at+Vector2(edge*.5-9,54),18,3,"6b6553")
			continue
		h.part(at+Vector2(edge*.5,42),g.parts[i],70.)
		h.fit(g.PARTS[g.parts[i]],at+Vector2(edge*.5,93),edge-10,18,Post.PEN,.5,0)
	if not g.op.enabled:return
	h.fit(Post.w(h,"ITEMS","VẬT PHẨM"),p+Vector2(0,172),w,22,Post.FADED,0,0)
	var owned=Spoils.owned(g)
	if not owned:
		h.fit(Post.w(h,"None yet","Chưa có"),p+Vector2(0,212),w,22,Post.PEN,0,0)
		return
	var cols=6 if owned.size()<=18 else 9
	var side=(w-(cols-1)*8.)/cols
	for i in owned.size():
		var at=p+Vector2((i%cols)*(side+8),198+(i/cols)*(side+8))
		Post.paper(h,at,side,side)
		Spoils.icon(h,at+Vector2.ONE*3,side-6,owned[i])
		if owned[i][2]>1:h.label("×%d"%owned[i][2],at+Vector2(side-4,side-11),18,Post.PEN,1,5)

static func result(h):ending(h,h.view*.5)

# One page for every way a run can end.
static func ending(h,c):
	var g=h.game
	if g.desk.afterword==g.run_time_total:after(h,c)
	else:load("res://post_end.gd").render(h,c)

# Behind DETAILS: what the run was, and the last hits taken.
static func after(h,c):
	var g=h.game
	var o=g.op
	Post.panel(h,c)
	Post.header(h,c,Post.w(h,"DETAILS","CHI TIẾT"))
	var recap=g.last_hits.fatal
	var rows=[]
	if o.enabled:
		rows=[[h.caps(C.CLASSES[o.s.job].name),Post.w(h,"Class","Lớp")],[o.s.cleared,Post.w(h,"Zones","Khu đã dọn")],[o.s.bosses,Post.w(h,"Alphas","Alpha")],[o.s.events,Post.w(h,"Events","Sự kiện")],[o.s.danger,Post.w(h,"Danger","Nguy hiểm")]]
		if o.s.endless:rows.append([h.clock(o.s.overtime),Post.w(h,"Endless","Vô tận")])
	else:
		rows=[[h.caps(g.CHARACTERS[g.pilot]),Post.w(h,"Operator","Nhân vật")],[g.room+1,Post.w(h,"Room","Phòng")],[g.fx_field.stats.damage,Post.w(h,"Damage","Sát thương")]]
	rows.push_front([h.clock(g.run_time_total),Post.w(h,"Time","Thời gian")])
	if o.enabled:rows.insert(1,["+%d"%o.s.reward,Post.w(h,"Money","Tiền")])
	rows.append([g.run_seed,Post.w(h,"Seed","Mã trận")])
	var wide=1052./rows.size()
	for i in rows.size():Post.tag(h,c+Vector2(-526+i*wide,-222),wide,rows[i][0],rows[i][1])
	if recap:g.LastHits.render(h,c+Vector2(-505,-100),recap)
	elif g.state=="death" and g.death_reason:h.fit(Post.w(h,"Final hit: ","Đòn cuối: ")+(h.Locale.vi(g.death_reason) if g.language else str(g.death_reason)),c+Vector2(0,-40),900,28,Post.RED,.5,0)
	Post.back(h,c,"BACK","afterword")
