extends RefCounted
# What stands on the screen while a region is being laid out: its picture, its
# name and one thing worth knowing. No bar, because nobody could say how full
# it is. The film between two regions shows the same three things in its frame.
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const FIRST=12           # every new run begins in the forest
# Each line is a rule of the game, see main.injure, combo.react and haunt.gd.
const TIPS=[
	["Nothing can hurt you while you dash.","Đang lướt thì không gì làm bạn bị thương."],
	["You never run out of ammo, only of rounds in the magazine.","Đạn không bao giờ hết, chỉ hết băng thôi."],
	["Fire and shock on the same target blow up.","Lửa gặp điện trên cùng một mục tiêu sẽ nổ."],
	["Ice and shock on the same target shatter it.","Băng gặp điện trên cùng một mục tiêu sẽ vỡ vụn."],
	["Fire and acid on the same target blow up.","Lửa gặp axit trên cùng một mục tiêu sẽ nổ."],
	["Shock travels further over wet ground.","Điện lan xa hơn trên mặt đất ướt."],
	["One armor plate stops one ordinary blow completely.","Một tấm giáp chặn trọn một đòn thường."],
	["Shots wake the ones asleep in dark houses.","Tiếng súng đánh thức những con ngủ trong nhà tối."],
	["Your last body is still out there, with its scrap.","Xác của bạn ở lượt trước vẫn còn đó, kèm phế liệu."],
	["Your grenade grows back by itself.","Lựu đạn tự hồi, cứ ném đi."]]
var left=0.
var last=0

static func region(id):return C.MAPS[clampi(id,0,C.MAPS.size()-1)][0]

static func tip(g,id):
	return TIPS[posmod(id*3+g.room+g.account.history.size(),TIPS.size())][int(g.language==1)]

func where(g):
	match g.loading_action:
		"deploy","again":return FIRST
		"hq":return int(g.expedition_saved.get("protocol",{}).get("s",{}).get("map",FIRST))
		"travel":
			var way=g.op.departure.route
			return int(g.op.s.route[way]) if way>=0 and way<g.op.s.route.size() else int(g.op.s.map)
	return -1

func render(h):
	var g=h.game
	left=1.
	h.rect(Vector2.ZERO,h.view.x,h.view.y,"131210")
	var c=h.view*.5
	var id=where(g)
	var size=Vector2(672,370)
	var p=c-Vector2(size.x*.5,size.y*.5+92)
	h.rect(p-Vector2(3,3),size.x+6,size.y+6,"565140")
	if id>=0:Post.scene(h,id,p,size)
	else:
		var full=h.COVER.get_size()
		var high=full.x*size.y/size.x
		h.draw_texture_rect_region(h.COVER,Rect2(p,size),Rect2(Vector2(0,maxf(0.,(full.y-high)*.4)),Vector2(full.x,minf(high,full.y))))
	var name=region(id) if id>=0 else Post.w(h,"FIRING RANGE","TRƯỜNG BẮN") if g.loading_action in ["practice_build","mode_range"] else Post.w(h,"ARCADE","CHẾ ĐỘ CŨ")
	h.fit(h.caps(name),Vector2(c.x,p.y+size.y+58),h.view.x-160,58,Post.PEN,.5,0)
	Post.words(h,tip(g,maxi(id,0)),Vector2(c.x,p.y+size.y+116),minf(880.,h.view.x-120),24,Post.FADED,2,.5)
	h.label(Post.w(h,"Loading","Đang tải"),Vector2(c.x,h.view.y-46),20,"8d8673",.5,0)

# The page gives way in a moment once the place stands.
func leave(h):
	var now=Time.get_ticks_msec()
	var dt=minf((now-last)*.001,.05)
	last=now
	if left<=0.:return
	left-=dt*3.4
	if h.game.preview or left<=0.:
		left=0.
		return
	h.rect(Vector2.ZERO,h.view.x,h.view.y,Color(.075,.07,.063,smoothstep(0.,1.,left)))

# The film between two regions: where you leave from, and what comes next.
func travel(h):
	var g=h.game
	var d=g.op.departure
	var foot=116.
	h.rect(Vector2.ZERO,h.view.x,72,"100f12")
	h.rect(Vector2(0,h.view.y-foot),h.view.x,foot,"100f12")
	h.fit(h.caps(region(g.op.s.map))+"    /    "+h.caps(d.Names[d.kind]),Vector2(h.left+36,36),h.right-h.left-300,24,h.GOLD,0,3)
	var skip=Rect2(Vector2(h.right-218,0),Vector2(218,100))
	h.label(Post.w(h,"SKIP","BỎ QUA"),Vector2(h.right-58,36),24,h.PAPER,1,3)
	for i in 2:Post.chevron(h,Vector2(h.right-41+i*12,36),h.PAPER,1.,.8)
	h.actions.append([skip,"skip"])
	var p=Vector2(h.left+36,h.view.y-foot+11)
	if d.route<0:
		h.fit(Post.w(h,"GOING HOME","VỀ NHÀ"),Vector2(h.view.x*.5,h.view.y-foot*.5),h.view.x-200,40,h.GOLD,.5,0)
		return
	var next=int(g.op.s.route[d.route])
	h.rect(p-Vector2(2,2),172,98,"565140")
	Post.scene(h,next,p,Vector2(168,94))
	var wide=h.right-p.x-230
	h.fit(h.caps(region(next)),p+Vector2(194,28),wide,38,Post.PEN,0,0)
	var ways=g.op.s.get("ways",[])
	var twist=ways[d.route] if d.route<ways.size() else 0
	if twist:
		Post.icon(h,p+Vector2(206,70),"danger",1.1)
		h.fit(g.op.Rules.said(twist,g.language==1),p+Vector2(230,70),wide-36,24,Post.RED,0,0)
	else:h.fit(tip(g,next),p+Vector2(194,70),wide,22,Post.FADED,0,0)

# Shows the card, lets it reach the screen, then lays out the next region.
static func move(g,index):
	if not g.preview and DisplayServer.get_name()!="headless":
		g.loading_action="travel"
		g.hud.actions.clear()
		g.hud.queue_redraw()
		await RenderingServer.frame_post_draw
		if not is_instance_valid(g) or not g.is_inside_tree():return
		await g.get_tree().process_frame
		g.loading_action=""
		g.hud.queue_redraw()
	g.op.travel(g,index)
