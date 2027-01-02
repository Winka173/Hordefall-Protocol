extends RefCounted
# The last page of a run. A lost one shows who did it, the gun in hand and one
# number. A won one shows the place, the road there and numbers that count up.
# The big button leads straight back out.
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const Card=preload("res://old/post_card.gd")
const Hits=preload("res://old/last_hits.gd")
const Art=preload("res://old/post_bag.gd")
static var told=0

static func render(h,c):
	var g=h.game
	var o=g.op
	if o.s.won if o.enabled else g.state=="victory":won(h,c)
	else:lost(h,c)

# Kills of the best earlier run, or -1 without one.
static func record(g):
	if g.op.enabled:
		var top=-1
		for i in range(1,g.account.history.size()):top=maxi(top,int(g.account.history[i].get("kills",0)))
		return top
	return -1

static func news(h):
	var o=h.game.op
	if not o.enabled or not o.s.get("opened",[]):return ""
	return Post.w(h,"NEW CLASS: ","LỚP MỚI: ")+", ".join(o.s.opened.map(func(i):return h.caps(C.CLASSES[i].name)))

static func frame(h,p,w,high,title):
	Post.paper(h,p,w,high)
	h.fit(title,p+Vector2(w*.5,26),w-24,20,Post.FADED,.5,0)

static func lost(h,c):
	var g=h.game
	Post.panel(h,c,1052,640)
	var note=news(h)
	h.fit(Post.w(h,"YOU DIED","GỤC NGÃ"),c+Vector2(0,-262 if not note else -276),960,64 if not note else 54,Post.RED,.5,0)
	if note:h.fit(note,c+Vector2(0,-222),960,24,h.LIME,.5,0)
	var top=-200.
	var p=c+Vector2(-496,top)
	killer(h,p,320,268)
	arms(h,p+Vector2(336,0),320,268)
	# One number, and whether it is the best so far.
	var q=p+Vector2(672,0)
	frame(h,q,320,268,Post.w(h,"KILLED","ĐÃ HẠ"))
	h.label(str(g.kills),q+Vector2(160,112),112,Post.PEN,.5,0)
	var old=record(g)
	if old>=0 and g.kills>old:h.fit(Post.w(h,"YOUR BEST YET","KỶ LỤC MỚI"),q+Vector2(160,192),296,27,h.GOLD,.5,0)
	elif old>0:h.fit(Post.w(h,"Best: %d","Kỷ lục: %d")%old,q+Vector2(160,192),296,22,Post.FADED,.5,0)
	if g.op.enabled:
		var text="+%d"%g.op.s.reward
		var wide=h.text_width(text,26)+30.
		Post.icon(h,q+Vector2(160-wide*.5+10,234),"credit",1.05)
		h.label(text,q+Vector2(160-wide*.5+30,234),26,h.GOLD,0,0)
	buttons(h,c+Vector2(-496,84),false)

static func buttons(h,p,loop):
	var g=h.game
	Post.key(h,p,992,Post.w(h,"PLAY AGAIN","CHƠI LẠI"),"again" if g.op.enabled else "retry",true,112,50)
	var n=3 if loop else 2
	var wide=(992.-(n-1)*14.)/n
	Post.key(h,p+Vector2(0,126),wide,Post.w(h,"MAIN SCREEN","MÀN HÌNH CHÍNH"),"menu",false,88,27)
	Post.key(h,p+Vector2(wide+14,126),wide,Post.w(h,"DETAILS","CHI TIẾT"),"afterword",false,88,27)
	if loop:Post.key(h,p+Vector2((wide+14)*2,126),wide,Post.w(h,"KEEP GOING","ĐI TIẾP"),"loop",false,88,27)

# The one that struck last, with its picture where one was painted.
static func killer(h,p,w,high):
	var g=h.game
	var recap=g.last_hits.fatal
	frame(h,p,w,high,Post.w(h,"KILLED BY","KẺ RA TAY"))
	var hit=recap.hits[0] if recap else {}
	var who=str(hit.get("attacker",""))
	var edge=132.
	var at=p+Vector2((w-edge)*.5,46)
	h.rect(at-Vector2(2,2),edge+4,edge+4,"565140")
	h.rect(at,edge,edge,"141311")
	if not face(h,at,edge,who):Post.icon(h,at+Vector2.ONE*edge*.5,"skull",4.2)
	var name=""
	var move=""
	if hit:
		name=Hits.source_name(who) if who else str(hit.reason)
		if who:
			move=str(hit.reason)
			if hit.move:move=Hits.MOVES.get(hit.move,hit.move.to_upper()) if g.language==1 else hit.move.to_upper()
	else:name=str(g.death_reason) if g.death_reason else Post.w(h,"UNKNOWN","KHÔNG RÕ")
	h.fit(h.caps(name),p+Vector2(w*.5,206 if move else 220),w-28,30,Post.RED,.5,0)
	if move:h.fit(h.caps(move),p+Vector2(w*.5,240),w-28,20,Post.FADED,.5,0)

static func face(h,p,edge,who):
	if not who.contains("."):return false
	var id=who.get_slice(".",1)
	if not id.is_valid_int():return false
	var n=int(id)
	match who.get_slice(".",0):
		"enemy":return Post.Gallery.tile(h,"hosts",n,p,Vector2.ONE*edge)
		"boss":return Post.Gallery.tile(h,"titan" if n>39 else "alpha",n-40 if n>39 else n,p,Vector2.ONE*edge)
	return false

# The gun as it was at the end: its full name and what was mounted on it.
static func arms(h,p,w,high):
	var g=h.game
	var recap=g.last_hits.fatal
	var gun=int(recap.weapon) if recap else g.gun
	frame(h,p,w,high,Post.w(h,"YOUR GUN","SÚNG CỦA BẠN"))
	h.rect(p+Vector2(16,46),w-32,132,"141311")
	h.weapon_art(p+Vector2(w*.5,112),gun,1.85)
	var mixed=g.mix.live(g)
	var title=g.mix.title(g,gun) if mixed else g.GUNS[gun]
	var lines=Post.words(h,h.caps(title),p+Vector2(w*.5,206),w-24,26,h.GOLD if mixed and g.mix.mine(g) else Post.PEN,2,.5,28.)
	var x=p.x+w*.5
	var y=p.y+(246. if lines<2 else 253.)
	if mixed:
		var found=g.mix.elements(gun)
		var count=found.size()+int(g.mix.form>=0)
		x-=(count-1)*21.
		for e in found:
			Art.element(h,Vector2(x,y),e[0],10.,g.mix.look.TINT[e[0]])
			x+=42.
		if g.mix.form>=0:Art.form(h,Vector2(x,y),g.mix.form,10.)
	elif recap:
		x-=(recap.parts.size()-1)*21.
		for part in recap.parts:
			h.part(Vector2(x,y),part,28.)
			x+=42.

static func beat(h,start,long=.55):return clampf((h.motion.age(h.game)-start)/long,0.,1.)

static func won(h,c):
	var g=h.game
	var o=g.op
	Post.panel(h,c,1052,640)
	# Where it ended, as wide as the page.
	var p=c+Vector2(-516,-310)
	var size=Vector2(1032,218)
	if o.enabled:Post.scene(h,int(o.s.map),p,size)
	else:
		var full=h.COVER.get_size()
		var high=full.x*size.y/size.x
		h.draw_texture_rect_region(h.COVER,Rect2(p,size),Rect2(Vector2(0,(full.y-high)*.35),Vector2(full.x,high)))
	var clear=Color(.11,.106,.09,0.)
	var solid=Color(.11,.106,.09,1.)
	h.quad(p+Vector2(0,70),p+Vector2(size.x,70),p+size,p+Vector2(0,size.y),PackedColorArray([clear,clear,solid,solid]))
	h.quad(p,p+Vector2(620,0),p+Vector2(620,size.y),p+Vector2(0,size.y),PackedColorArray([Color(solid,.8),clear,clear,Color(solid,.8)]))
	var x=30.
	if o.enabled:
		Post.photo(h,p+Vector2(26,26),Vector2(168,176),"operators",int(o.s.job))
		x=220.
	var grow=1.-pow(1.-beat(h,.05,.4),3.)
	h.label(Post.w(h,"YOU MADE IT","SỐNG SÓT RỒI"),p+Vector2(x,104),roundi(lerpf(96.,76. if g.language==0 else 66.,grow)),h.GOLD,0,8)
	var name=h.caps(C.CLASSES[o.s.job].name)+"    /    "+h.caps(Card.region(int(o.s.map))) if o.enabled else h.caps(g.CHARACTERS[g.pilot])
	h.fit(name,p+Vector2(x+4,172),size.x-x-60,26,Post.PEN,0,5)
	var note=news(h)
	if note:
		var wide=minf(560.,h.text_width(note,24)+44.)
		h.bevel(p+Vector2(size.x-wide-22,20),wide,44,5,"33420f")
		h.fit(note,p+Vector2(size.x-wide*.5-22,42),wide-24,24,h.LIME,.5,0)
	if o.enabled:road(h,c+Vector2(-496,-80),o.s.zones)
	var rows=[["clock",g.run_time_total,Post.w(h,"Time","Thời gian")],["skull",float(g.kills),Post.w(h,"Killed","Đã hạ")],["credit",float(o.s.reward if o.enabled else g.score),Post.w(h,"Money","Tiền") if o.enabled else Post.w(h,"Points","Điểm")]]
	var y=16. if o.enabled else -14.
	var done=0
	for i in 3:
		var t=beat(h,.35+.38*i)
		done+=int(t>=1.)
		var value=rows[i][1]*(1.-pow(1.-t,2.))
		var text=h.clock(value) if i==0 else ("+" if i==2 and o.enabled else "")+str(roundi(value))
		var at=c+Vector2(-330+i*330,y)
		var wide=h.text_width(text,50)
		Post.icon(h,at+Vector2(-wide*.5-26,0),rows[i][0],1.5)
		h.label(text,at,50,(h.GOLD if t>=1. else Post.PEN) if i==2 else Post.PEN,.5,0)
		var quick=i==0 and t>=1. and o.enabled and g.account.history.size()>1 and g.account.history[0].win and g.account.history[0].time==preload("res://old/archive.gd").low(g.account.history,"time")
		var most=i==1 and t>=1. and record(g)>=0 and g.kills>record(g)
		h.fit(Post.w(h,"YOUR BEST YET","KỶ LỤC MỚI") if quick or most else rows[i][2],at+Vector2(0,41),240,20,h.GOLD if quick or most else Post.FADED,.5,0)
	# A soft knock as each number stops.
	if done!=told:
		if done>told and not g.preview and h.motion.age(g)<3.:g.sound.play("pickup",-17.,.86+.12*done,true)
		told=done
	buttons(h,c+Vector2(-496,84),not o.enabled and g.mode!="expedition")

# Every region of the run in order. Each gets its tick as the eye passes.
static func road(h,p,zones):
	var list=zones.slice(-9)
	var gap=12.
	var wide=minf(150.,(992.-(list.size()-1)*gap)/maxf(1.,list.size()))
	var x=p.x+(992.-list.size()*wide-(list.size()-1)*gap)*.5
	for i in list.size():
		var at=Vector2(x+i*(wide+gap),p.y)
		var t=beat(h,.2+.12*i,.2)
		h.rect(at-Vector2(1.5,1.5),wide+3,61,"7d8f3c" if t>=1. else "565140")
		Post.scene(h,int(list[i]),at,Vector2(wide,58))
		if t<1.:h.rect(at,wide,58,Color(.07,.065,.06,.7*(1.-t)))
		else:
			h.disk(at+Vector2(wide-14,44),12.,Color("33420f"))
			Post.tick(h,at+Vector2(wide-14,44),h.LIME,.72)
