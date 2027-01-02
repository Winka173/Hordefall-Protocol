extends "res://old/hud_shapes.gd"
const Gallery=preload("res://old/art/gallery.gd")
const Locale=preload("res://old/locale.gd")
const Front=preload("res://old/post_front.gd")
const Options=preload("res://old/post_options.gd")
const Card=preload("res://old/post_card.gd")
const BOLD=preload("res://old/BarlowCondensed-Bold.ttf")
const HEAVY=preload("res://old/BarlowCondensed-ExtraBold.ttf")
const GOLD="ffe85c"
const PAPER="fff4df"
const INK="171516"
const LIME="c0fb45"
var game
var actions=[]
var view=Vector2(1440,810)
var left=0.
var right=1440.
var bottom=810.
var top=0.
var mouse=Vector2.ZERO
var vignette
# Menus are drawn larger than the fight HUD: their panels leave room to spare.
var zoom=1.
var sharp=0.
var motion=preload("res://old/post_motion.gd").new()
var loading_card=Card.new()

func _ready():
	texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	motion.setup(self)
	var grad=Gradient.new()
	grad.colors=PackedColorArray([Color(0,0,0,0),Color(0,0,0,0),Color.WHITE])
	grad.offsets=PackedFloat32Array([0.,.59,1.])
	vignette=GradientTexture2D.new()
	vignette.gradient=grad
	vignette.fill=GradientTexture2D.FILL_RADIAL
	vignette.fill_from=Vector2(.5,.5)
	vignette.fill_to=Vector2(.51,1.09)

func hit(p):
	p/=zoom
	var best=-1
	for i in actions.size():
		if actions[i][0].has_point(p):
			best=i
			break
	if best<0 and not game.state in ["play","touch_layout"]:best=close_to(p)
	if best<0:return false
	motion.keyed=false
	press(best)
	return true

# A finger is wide: every menu button answers in at least 88 px at 1280 x 720.
func close_to(p):
	var need=99./zoom
	var best=-1
	var score=INF
	for i in actions.size():
		var box=actions[i][0]
		var more=Vector2(maxf(0.,need-box.size.x),maxf(0.,need-box.size.y))*.5
		if not box.grow_individual(more.x,more.y,more.x,more.y).has_point(p):continue
		var far=p.distance_squared_to(p.clamp(box.position,box.end))
		if far<score:
			score=far
			best=i
	return best

# The player pressed button i, by hand, key or pad.
func press(i):
	var entry=actions[i]
	if game.state!="play":
		game.focus=i
		motion.touch(entry[0])
	motion.asked=true
	game.choice(entry[1])
	motion.asked=false

func text_size(sz):
	if zoom>1.:sz=maxi(sz,18)
	return roundi(sz*game.text_scale) if sz<=24 else sz

func text_width(s,sz):
	if s is String and game.language==1:s=Locale.vi(s)
	return (HEAVY if sz>25 else BOLD).get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,text_size(sz)).x

# Same as label, but a long text steps down in size until it fits.
func fit(s,p,w,sz=22,tint=PAPER,anchor=.5,outline=3):
	while sz>15 and text_width(s,sz)>w:sz-=1
	label(s,p,sz,tint,anchor,outline)

# Button titles are all capitals. Numbers keep their unit: 12s, 3.1 km/h.
func caps(text):
	text=str(Locale.vi(text) if text is String and game.language==1 else text)
	return " ".join(Array(text.split(" ")).map(func(w):return w if w.trim_prefix("x").left(1).is_valid_int() else w.to_upper()))

func clock(t):
	return "%d:%02d"%[int(t)/60,int(t)%60]

func screen_zoom():
	if game.loading_action or game.state in ["play","menu","touch_layout","departure","flight","evac"]:return 1.
	var size=get_viewport_rect().size
	var desk=game.state in game.desk.PANELS or game.state in ["death","victory"] and game.op.enabled or game.state=="death" and game.last_hits.fatal
	return maxf(1.,minf(size.y/(696. if desk else 740.),size.x/(1160. if desk else 1330.)))

func label(s,p,sz=22,tint=PAPER,anchor=.5,outline=3,opacity=1.):
	var font=HEAVY if sz>25 else BOLD
	sz=text_size(sz)
	if s is String and game.language==1:s=Locale.vi(s)
	var w=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var pos=(p+Vector2(-w*anchor,sz*.345)).round()
	if outline>0:draw_string_outline(font,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,outline,Color("180f0c",opacity),3,0,0,sharp)
	draw_string(font,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(tint)*Color(1,1,1,opacity),3,0,0,sharp)

# One flat dark plate with a thin border.
func panel(p,w,h,r=9,lit=false):
	r=minf(r,7.)
	bevel(p,w,h,r,"d9a63a" if lit else "57503f")
	bevel(p+Vector2(1.5,1.5),w-3,h-3,r-.8,"1c1a17f2")

func rivet(p,r=4.):
	disk(p+Vector2(0,1.4),r+1.,Color("0b0909"))
	disk(p,r,Color("80786a"))
	disk(p-Vector2(1,1.2),r*.45,Color("c9c0a9"))

# The name of a part of a panel.
func tape(p,w,text,tint="d9cba6",anchor=.5):
	fit(text,p+Vector2(2,15),w,19,GOLD,0,0)

func sheet(p,w,h,tint="cfc19c",clip=true):
	bevel(p,w,h,5,"24211c")

func stamp(p,text,tint="a8321f",sz=30,turn=0.):
	label(text,p,sz,Color(tint).lightened(.2),.5,0)

func plate(p,w,h,hot,quiet=false):
	if hot:
		bevel(p,w,h,6,"f0b932")
		return
	bevel(p,w,h,6,"57503f" if quiet else "7d745c")
	bevel(p+Vector2(1.5,1.5),w-3,h-3,5,"2a2721")

# A round control with a picture. Yellow edge: ready. The dark wedge and the
# number run out as it recharges.
func badge(p,r,icon,caption,action,ready=true,left_over=0.,seconds=0.,count=-1,hint=""):
	var active=Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.).has_point(mouse)
	disk(p,r,Color("332d24e0" if active else "1c1a17c8"))
	arc_band(p,r-1.,0.,TAU,40,Color("f0b932" if ready else "7d745c"),2.5)
	if seconds<=0.:glyph(icon,p,r*.54,PAPER if ready else "a39a86")
	if left_over>0.:arc_band(p,r-1.,-PI*.5,-PI*.5+TAU*left_over,40,Color(INK),3.5)
	if seconds>0.:label("%.1f"%seconds if seconds<10. else str(ceili(seconds)),p,roundi(r*.66),PAPER,.5,4)
	if count>=0:
		var q=p+Vector2(r*.72,-r*.7)
		disk(q,12,Color(GOLD if count>0 else "7a7263"))
		label(count,q,18,INK,.5,0)
	if hint and not game.mobile:label(hint,p+Vector2(0,r+13),17,"d3c8b2",.5,4)
	actions.append([Rect2(p-Vector2(r+3,r+3),Vector2(r*2+6,r*2+6)),action])

# Plain silhouettes, k is half the width.
func glyph(id,p,k,tint):
	if id is int:
		part(p,id,k*2.5)
		return
	match id:
		"dash":
			for i in 3:
				var q=p+Vector2((i-1)*k*.62+k*.2,0)
				poly([q+Vector2(k*.3,0),q+Vector2(-k*.3,k*.72),q+Vector2(-k*.02,0),q+Vector2(-k*.3,-k*.72)],Color(tint,[.4,.7,1.][i]))
		"skill","ultimate":
			if id=="ultimate":
				for i in 8:
					var a=Vector2.from_angle(i*TAU/8.+.2)
					line(p+a*k*.95,p+a*k*1.25,GOLD,3.)
			poly([p+Vector2(k*.3,-k),p+Vector2(-k*.62,k*.18),p+Vector2(-k*.02,k*.18)],tint)
			poly([p+Vector2(-k*.3,k),p+Vector2(k*.62,-k*.18),p+Vector2(k*.02,-k*.18)],tint)
			poly([p+Vector2(-k*.1,-k*.2),p+Vector2(k*.3,-k*.2),p+Vector2(k*.1,k*.2),p+Vector2(-k*.3,k*.2)],tint)
		"air":
			poly([p+Vector2(0,-k),p+Vector2(k*.17,-k*.5),p+Vector2(k*.17,k*.8),p+Vector2(-k*.17,k*.8),p+Vector2(-k*.17,-k*.5)],tint)
			for s in [-1,1]:
				poly([p+Vector2(0,-k*.35),p+Vector2(s*k,k*.25),p+Vector2(s*k,k*.45),p+Vector2(0,k*.2)],tint)
				poly([p+Vector2(0,k*.5),p+Vector2(s*k*.46,k*.82),p+Vector2(s*k*.46,k*.96),p+Vector2(0,k*.82)],tint)
		"order0":
			for i in 2:poly([p+Vector2(0,-k*.8+i*k*.7),p+Vector2(k*.72,-k*.1+i*k*.7),p+Vector2(0,-k*.4+i*k*.7),p+Vector2(-k*.72,-k*.1+i*k*.7)],tint)
		"order1":
			line(p+Vector2(-k*.5,-k*.9),p+Vector2(-k*.5,k*.9),tint,4.)
			poly([p+Vector2(-k*.4,-k*.9),p+Vector2(k*.85,-k*.42),p+Vector2(-k*.4,k*.06)],tint)
		"order2":
			for i in 4:
				var a=Vector2.from_angle(i*PI*.5+PI*.25)
				poly([p+a*k*.28,p+a*k+a.orthogonal()*k*.3,p+a*k-a.orthogonal()*k*.3],tint)
		"order3":
			poly([p+Vector2(-k*.9,0),p+Vector2(-k*.1,-k*.72),p+Vector2(-k*.1,k*.72)],tint)
			rect(p+Vector2(-k*.15,-k*.24),k,k*.48,tint)
		"map":
			for i in 3:
				var x=(i-1.5)*k*.66
				var y=k*.16*(1 if i%2 else -1)
				poly([p+Vector2(x,-k*.7+y),p+Vector2(x+k*.62,-k*.7-y),p+Vector2(x+k*.62,k*.7-y),p+Vector2(x,k*.7+y)],Color(tint).darkened(.22*(i%2)))
			line(p+Vector2(-k*.7,k*.3),p+Vector2(k*.1,-k*.1),"b23a22",2.5)
			line(p+Vector2(k*.1,-k*.1),p+Vector2(k*.6,-k*.4),"b23a22",2.5)
		"skillpoint":
			rect(p+Vector2(-k*.2,-k*.85),k*.4,k*1.7,tint)
			rect(p+Vector2(-k*.85,-k*.2),k*1.7,k*.4,tint)
		"gift":
			rect(p+Vector2(-k*.8,-k*.2),k*1.6,k,tint)
			rect(p+Vector2(-k*.95,-k*.55),k*1.9,k*.42,tint)
			rect(p+Vector2(-k*.14,-k*.55),k*.28,k*1.35,"b23a22")

func bolt(p):
	disk(p,7,Color("2b2420"))
	disk(p,5,Color("918476"))
	line(p-Vector2(3,3),p+Vector2(3,3),INK)
	line(p-Vector2(-3,3),p+Vector2(-3,3),INK)

func stripe(p,w):
	rect(p,w,10,INK)
	for j in int((w-14)/33):
		var a=p+Vector2(j*33,0)
		poly([a+Vector2(1,10),a+Vector2(11,0),a+Vector2(28,0),a+Vector2(18,10)],GOLD)

func banner(title,p,sz=69):
	if game.language==1:title=Locale.vi(title)
	label(title,p,sz,GOLD,.5,6)

func gear(p,r,tint,teeth):
	for i in teeth:
		var axis=Vector2.from_angle(TAU*i/teeth)
		line(p+axis*(r-5),p+axis*(r+4),tint,r*.19)
	disk(p,r,Color(tint))
	disk(p,r*.89,Color("342e2d"))
	disk(p,r*.8,Color("827865"))
	disk(p,r*.64,Color("242123"))

func octagon(p,r,tint,n=8):
	var points=[]
	for i in n:points.append(p+Vector2.from_angle(TAU*(i+.5)/n)*r)
	poly(points,tint)

func skull(p,tint):
	disk(p,7.6,Color(tint))
	rect(p+Vector2(-4,3),8,6,tint)
	for s in [-1,1]:
		disk(p+Vector2(3.4*s,1.6),2.25,Color(INK))
		line(p+Vector2(1.4*s,6),p+Vector2(1.4*s,9),INK,1)

func route():
	if game.mode=="range" or game.op.enabled:return
	label(str(game.scrap),Vector2(left+28,top+39),34,GOLD,0,5)
	for i in (2 if game.mode=="expedition" else 8):
		disk(Vector2(left+34+22*i,top+76),6.,Color("8c8283" if i<game.room else (LIME if i==game.room else PAPER)))

func counter():
	var p=Vector2(view.x*.5,top+20)
	var text=str(game.pending+game.enemies.size())+" INFECTED LEFT"
	if game.room==4:text=str(maxi(0,ceili(48-game.timer)))+" SECONDS"
	if game.room==5:text=str(mini(100,int(game.timer*100/26)))+"%"
	if game.room==7:text="THE BUTCHER"
	panel(p+Vector2(-140,0),280,50)
	label(text,p+Vector2(0,25),25)
	if game.room==5 and game.banner==0 and game.player.position.length()>4.65:label("GET INSIDE THE ZONE",p+Vector2(0,120),24,GOLD)

const ARMORY=preload("res://old/armory.png")
func weapon_art(p,index,k=1.):
	var size=Vector2(132,62)*k
	if index>0 and Gallery.tile(self,"arsenal",index-1,p-size*.5,size,.004):return
	weapon_icon(p,index,k*.86)

func weapon_icon(p,index,k=1.):
	var size=Vector2(150,75)*k*(.62 if index in [0,5,27] else 1.)
	var src=Rect2(Vector2((index%4)*256,(index/4)*128),Vector2(256,128))
	draw_texture_rect_region(ARMORY,Rect2(p-size*.5,size),src)

func part(p,index,edge=34.):
	if index<0:return
	Gallery.tile(self,"grafts",index,p-Vector2.ONE*edge*.5,Vector2.ONE*edge,.034)

func southpaw():
	return game.mobile and game.left_handed

func action_edge():
	return right-359 if southpaw() else left+19

# Health on one side, the gun in hand on the other. Nothing else stays there.
func lower():
	var flip=southpaw()
	var hp=Vector2(right-324 if flip else left+24,bottom-62)
	panel(hp,300,40)
	var life=clampf(game.player.health/game.max_health(),0.,1.)
	rect(hp+Vector2(5,5),life*290,30,"d23a1f" if life<.3 else "a32a19")
	label(ceili(game.player.health),hp+Vector2(16,20),28,PAPER,0,5)
	# Each armor plate stands at the end of the bar.
	for i in mini(game.armor,5):
		var q=hp+Vector2(282-i*23,20)
		for size in [1.2,1.]:poly([q+Vector2(0,12)*size,q+Vector2(-9,4)*size,q+Vector2(-9,-10)*size,q+Vector2(9,-10)*size,q+Vector2(9,4)*size],INK if size>1. else "c9d3d6")
	if game.bag.on:
		carried(hp,flip)
		return
	var card=Vector2(left+20 if flip else right-272,bottom-96)
	panel(card,252,74)
	bevel(card+Vector2(1.5,1.5),249,71,6,"110f0e")
	weapon_art(card+Vector2(82,37),game.gun,.84)
	var count=game.ammo[game.gun]
	var cap=game.capacity(game.gun)
	label(count,card+Vector2(202,33),42,(PAPER if count>cap*.22 else "ee6242") if game.reload_time<=0. else "8d8673",1,4)
	label("/"+str(cap),card+Vector2(206,39),20,"c9bfa8",0,3)
	actions.append([Rect2(card,Vector2(252,74)),"reload"])
	# The other gun waits above. A press swaps.
	var spare=0 if game.gun>0 else game.primary
	var b=Vector2(card.x if flip else card.x+162,card.y-66)
	panel(b,90,58)
	weapon_icon(b+Vector2(45,29),spare,.44 if spare else .76)
	actions.append([Rect2(b-Vector2(2,6),Vector2(94,66)),"switch"])
	if game.mix.live(game):
		var c=game.mix
		var at=b+Vector2(45+(1. if flip else -1.)*92,27)
		disk(at,33,Color("1c1a17c8"))
		var fill=1.-c.ready/c.REGEN
		var tint=c.look.TINT[c.nade] if c.nade in [0,1,2,3] else "e8c98a"
		arc_band(at,32.,-PI*.5,-PI*.5+TAU*maxf(fill,.001),40,Color(tint if fill>=1. else "8d8673"),3.5)
		disk(at+Vector2(0,3),12,Color("6f7d45" if fill>=1. else "4a4b41"))
		rect(at+Vector2(-4,-16),8,8,"c9c7b4" if fill>=1. else "6a6a60")
		if fill<1.:label(ceili(c.ready),at+Vector2(0,2),24,PAPER,.5,4)
		elif not game.mobile:label("RB" if game.controller else OS.get_keycode_string(game.binds[12]),at+Vector2(0,46),17,"d3c8b2",.5,4)
		actions.append([Rect2(at-Vector2.ONE*38,Vector2.ONE*76),"throw"])
		if c.mine(game):fit(c.title(game),Vector2(card.x+(0. if flip else 252.),card.y-86),430,22,GOLD,0. if flip else 1.,4)
	# A carried part is thrown with a press. The rest wait as small pictures.
	elif game.parts.size():
		var side=1. if flip else -1.
		var at=b+Vector2(45+side*92,27)
		var now=clampi(game.selected,0,game.parts.size()-1)
		disk(at,33,Color("1c1a17c8"))
		arc_band(at,32.,0.,TAU,40,Color("9cd13c"),2.5)
		part(at,game.parts[now],38.)
		if not game.mobile:label("RB" if game.controller else OS.get_keycode_string(game.binds[12]),at+Vector2(0,46),17,"d3c8b2",.5,4)
		actions.append([Rect2(at-Vector2.ONE*38,Vector2.ONE*76),"throw"])
		var step=0
		for i in game.parts.size():
			if i==now:continue
			var c=at+Vector2(side*(62+step*50),6)
			disk(c,21,Color("1c1a17a8"))
			part(c,game.parts[i],27.)
			actions.append([Rect2(c-Vector2.ONE*25,Vector2.ONE*50),"slot_"+str(i)])
			step+=1

# A run with a bag: medkits and scrap, the gun in hand, the next one, a grenade.
func carried(hp,flip):
	var kit=game.bag
	var mix=game.mix
	for i in kit.s.med:
		var q=hp+Vector2(-20-i*30 if flip else 320+i*30,20)
		disk(q,14,Color("1c1a17c8"))
		Front.Post.icon(self,q,"health",.9)
	Front.Post.icon(self,Vector2(left+40,top+46),"scrap",1.3)
	label(game.scrap,Vector2(left+62,top+46),28,PAPER,0,5)
	var card=Vector2(left+20 if flip else right-292,bottom-100)
	panel(card,272,80)
	bevel(card+Vector2(1.5,1.5),269,77,6,"110f0e")
	weapon_art(card+Vector2(86,40),game.gun,.96)
	var count=game.ammo[game.gun]
	var cap=game.capacity(game.gun)
	label(count,card+Vector2(222,36),42,(PAPER if count>cap*.22 else "ee6242") if game.reload_time<=0. else "8d8673",1,4)
	label("/"+str(cap),card+Vector2(226,42),20,"c9bfa8",0,3)
	var side=1. if flip else -1.
	var next=kit.next_gun(game)
	var edge=card.x+(0. if flip else 272.)
	fit(mix.title(game),Vector2(edge,card.y-(20. if next==game.gun else 86.)),400,22,GOLD if mix.mine(game) else PAPER,0. if flip else 1.,4)
	var at=Vector2(edge+side*(50. if next==game.gun else 144.),card.y-(76. if next==game.gun else 38.))
	if next!=game.gun:
		var b=Vector2(edge if flip else edge-96.,card.y-68)
		panel(b,96,60)
		weapon_icon(b+Vector2(48,30),next,.47 if next else .8)
		if not game.mobile:label("Y" if game.controller else OS.get_keycode_string(game.binds[11]),b+Vector2(14,12),16,"d3c8b2",.5,3)
		actions.append([Rect2(b-Vector2(2,6),Vector2(100,68)),"switch"])
		actions.append([Rect2(card,Vector2(166,80)),"switch"])
		actions.append([Rect2(card+Vector2(166,0),Vector2(106,80)),"reload"])
	else:actions.append([Rect2(card,Vector2(272,80)),"reload"])
	if game.touch.single(game):return
	# The wedge fills while the next grenade regrows.
	var ready=mix.stock>0
	var most=mix.limit(game)
	var fill=1. if mix.stock>=most else 1.-clampf(mix.ready/mix.pause(game),0.,1.)
	var tint=mix.look.TINT[mix.nade] if mix.nade in [0,1,2,3] else "f0b932"
	disk(at,36,Color("1c1a17c8"))
	arc_band(at,35.,-PI*.5,-PI*.5+TAU*maxf(fill,.001),40,Color(tint if ready else "8d8673"),3.5)
	disk(at+Vector2(0,4),13,Color("6f7d45" if ready else "4a4b41"))
	rect(at+Vector2(-4,-17),8,8,"c9c7b4" if ready else "6a6a60")
	if not ready:label(ceili(mix.ready),at+Vector2(0,2),26,PAPER,.5,4)
	elif most>1:
		disk(at+Vector2(26,-25),12,Color(GOLD))
		label(mix.stock,at+Vector2(26,-25),18,INK,.5,0)
	if not game.mobile:label("RB" if game.controller else OS.get_keycode_string(game.binds[12]),at+Vector2(side*46.,24),17,"d3c8b2",1. if flip==false else 0.,4)
	actions.append([Rect2(at-Vector2.ONE*39,Vector2.ONE*78),"throw"])

# The nearest thing to press in a direction, for keys and the pad. Falls back
# to the next in order when nothing lies that way.
func step(way):
	if actions.is_empty():return 0
	var now=clampi(game.focus,0,actions.size()-1)
	var here=actions[now][0].get_center()
	var best=-1
	var score=INF
	for i in actions.size():
		if i==now:continue
		var box=actions[i][0]
		# Measured to the closest edge, so a wide button below is still below.
		var gap=box.get_center()-here
		var ahead=gap.dot(way)
		if ahead<8.:continue
		var near=here.clamp(box.position,box.end)-here
		var aside=absf(near.dot(way.orthogonal()))
		var far=maxf(near.dot(way),0.)+aside*2.6+absf(gap.dot(way.orthogonal()))*.05
		if far<score:
			score=far
			best=i
	motion.moved(game)
	return best if best>=0 else wrapi(now+(1 if way.x+way.y>0. else -1),0,actions.size())

func button(p,w,text,action,primary=false):
	var area=Rect2(p,Vector2(w,65))
	var active=area.has_point(mouse) or actions.size()==game.focus
	actions.append([area,action])
	var light=primary or active
	plate(p,w,65,light)
	fit(caps(text),p+Vector2(w*.5,32),w-22,29,INK if light else PAPER,.5,0)

func options(p):
	button(p,195,"SFX   %d%%"%(game.fx_level if game.setting_fx else 0),"effects")
	button(p+Vector2(207,0),195,"MUSIC   %d%%"%(game.music_level if game.setting_music else 0),"music")

func overlay():
	var c=view*.5
	if game.desk.draw(self,c):return
	if game.state=="menu":
		title_screen()
		return
	if game.state in ["modes","options","route","armory","journal","parts","advanced","keys","credits","licenses"]:
		extra_panel(c)
		return
	if game.state=="relic":
		game.story.relics.draw(self,c)
		return
	if game.state=="shop":
		banner("SECTOR CLEAR" if game.story_mode else "ROOM CLEAR",c-Vector2(0,316),51)
		label(str(game.scrap)+" SCRAP     /     "+str(ceili(game.player.health))+" HP",c-Vector2(0,235),29,GOLD)
		button(c+Vector2(-310,263),620,"CONTINUE","next",true)
		if game.mode=="scavenge":
			label("SCAVENGE   /   FIELD LOOT ONLY",c,27)
			return
		button(c+Vector2(-310,-195),620,"ARMORY      /      "+game.GUNS[game.primary],"armory")
		var full=game.player.health>=game.max_health()
		small(c+Vector2(-310,-116),300,("HEALTH FULL" if full else "HEAL  +45    /    12"),"heal",game.focus==2)
		small(c+Vector2(0,-116),310,"TOOLS  +3    /    5","restock",game.focus==3)
		var item=game.selections[0]
		button(c+Vector2(-310,-46),620,"BOLT ON    "+game.PARTS[item]+"      /      8","mod")
		part(c+Vector2(-271,-14),item,42.)
		label(game.TRAITS[item]+"    /    Match parts to fuse",c+Vector2(0,54),23)
		var equipped=[]
		for i in game.parts.size():equipped.append(game.PARTS[game.parts[i]]+" x"+str(game.ranks[i]))
		label("    +    ".join(equipped),c+Vector2(0,98),23,LIME)
		small(c+Vector2(-310,148),300,"REROLL   /   "+str(3+game.supply.rerolls*2),"roll",game.focus==5)
		small(c+Vector2(0,148),310,game.TOOL_NAMES[game.tool]+"   x"+str(game.tools),"cycle_tool",game.focus==6)
		part(c+Vector2(32,175),20+game.tool,36.)
		var stock=game.supply
		var left_rows=[["UNPIN OFFER" if stock.locked else "PIN OFFER","pin"],["MYSTERY CRATE   /   6","crate"],["BOUNTY   /   6","contract"],["SERUM   /   -20 HP","serum"]]
		var right_rows=[["SCRAP GUN   /   +9","salvage"],["INSURE GUN   /   11","insurance"],["UPGRADE   /   "+str(14+stock.bonus*4),"tune"]]
		for j in 2:
			var rows=right_rows if j else left_rows
			var start=c+Vector2(352 if j else -635,-188)
			label("WORKBENCH" if j else "BLACK MARKET",start+Vector2(142,-42),23,GOLD)
			for i in rows.size():
				small(start+Vector2(0,i*84),282,rows[i][0],rows[i][1],game.focus==actions.size())
			if j:
				label("DAMAGE   +"+str(15*int(stock.infection)+stock.bonus*6)+"%",start+Vector2(141,281),21,LIME)
				if stock.policy>=0:label(game.GUNS[stock.policy]+"   INSURED",start+Vector2(141,319),18)
		if stock.notice:label(stock.notice,c+Vector2(0,233),21,GOLD)
		return
	if game.state=="death" and game.last_hits.fatal:
		game.LastHits.results(self,c)
		return
	if game.state=="pause":Front.pause(self)
	else:Front.result(self)

const COVER=preload("res://old/art/lastflight.jpg")
func cover(opacity):
	if opacity<=0.:return
	var source=COVER.get_size()
	var size=source*maxf(view.x/source.x,view.y/source.y)
	draw_texture_rect(COVER,Rect2((view-size)*Vector2(.68,.39),size),false,Color(1,1,1,opacity))

func title_screen():
	if not game.stage.on(game):cover(1.)
	elif not game.preview and game.title_time<.8:rect(Vector2.ZERO,view.x,view.y,Color(.03,.03,.04,1.-smoothstep(.1,.8,game.title_time)))
	Front.title(self)

func draw_drops(p):
	# Preserve the ground rings. Only annotate unobstructed nearby items,
	# prioritising the one the interaction button would select.
	var options=[]
	var crowded=game.enemies.size()>7 or game.numbers.size()>4
	for d in game.drops:
		var distance=p.distance_squared_to(d[0])
		if distance>100.:continue
		var pin=game.screen(d[0],1.12)
		if pin.y<top+120 or pin.y>bottom-106 or pin.x<left+40 or pin.x>right-40:continue
		var medical=d[1]==4
		if distance>(12.25 if crowded else 42.) and not (medical and game.player.health<65):
			if medical:
				line(pin-Vector2(6,0),pin+Vector2(6,0),"ffeace",4)
				line(pin-Vector2(0,6),pin+Vector2(0,6),"ffeace",4)
			elif d[1]>=12:disk(pin,4.,Color(GOLD))
			continue
		options.append([distance,pin,d[1]])
	options.sort_custom(func(a,b):return a[0]<b[0])
	var taken=[]
	var me=game.screen(p,1.)
	for item in options:
		var pin=item[1]
		# In a crowd the picture is enough, a name would cover somebody.
		var nameplate=game.PARTS[item[2]] if not crowded else ""
		if game.language:nameplate=Locale.vi(nameplate)
		var width=BOLD.get_string_size(nameplate,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(18*game.text_scale)).x+(48. if nameplate else 33.)
		# The plate steps aside for the body it belongs to.
		if absf(pin.x-me.x)<width*.5+44. and absf(pin.y-me.y)<78.:pin.x=me.x+(width*.5+50.)*(1. if pin.x>=me.x else -1.)
		var bounds=Rect2(pin-Vector2(width*.5,16.),Vector2(width,32.))
		if bounds.position.x<left or bounds.end.x>right or taken.any(func(box):return box.intersects(bounds)):continue
		bevel(bounds.position+Vector2(0,2),width,28.,5,"1a1614c0")
		part(bounds.position+Vector2(17,16),item[2],24.)
		if nameplate:label(nameplate,pin+Vector2(13,0),18,GOLD if item[2]>=12 else PAPER)
		taken.append(bounds)
		break

func _draw():
	if not game or not game.player:return
	compose()
	if game.loading_action:return
	loading_card.leave(self)
	# A page that shrank must not lose the marker.
	if game.state!="play" and not game.preview and actions and game.focus>=actions.size():game.focus=0

func compose():
	zoom=screen_zoom()
	sharp=get_viewport().get_oversampling()*zoom if zoom>1. else 0.
	scale=Vector2.ONE*zoom
	view=get_viewport_rect().size/zoom
	mouse=get_global_mouse_position()/zoom
	actions.clear()
	if game.mourning():return
	var shown=motion.step(self)
	self_modulate.a=1.-smoothstep(0.,.25,game.hud_arrival) if game.state=="play" else shown
	left=0.
	top=0.
	right=view.x
	bottom=view.y
	if game.mobile:
		var safe=DisplayServer.get_display_safe_area()
		var scale_factor=view/Vector2(DisplayServer.window_get_size())
		if safe.size.x>0:
			left=safe.position.x*scale_factor.x
			right=minf(right,safe.end.x*scale_factor.x)
			top=safe.position.y*scale_factor.y
			bottom=minf(bottom,safe.end.y*scale_factor.y)
	if game.loading_action:
		loading_card.render(self)
		return
	if game.state=="touch_layout":
		layout_editor()
		return
	if game.state=="departure":
		loading_card.travel(self)
		return
	if game.state in ["flight","evac"]:
		film()
		return
	if game.state!="play":
		overlay()
		return
	var p=game.flat(game.player)
	draw_heat(p)
	if game.touch.throwing(game):throw_preview(p)
	var reach=game.shot_limit(p,game.aim,14)
	var muzzle=game.player.barrel_position(game.aim)
	var from=game.camera.unproject_position(muzzle)
	var end_point=p+game.aim*reach
	var to=game.camera.unproject_position(game.surface(end_point,1.23))
	if (not game.convoy.driving or game.convoy.gunner()) and reach>game.player.muzzle_length and game.reload_time<=0.:
		line(from,to,"ff294576",2)
		if game.gun in [2,4,11,14,26,32]:
			for sign_value in [-1.,1.]:
				var axis=game.aim.rotated(game.shot_spread()*sign_value)
				var dist=game.shot_limit(p,axis,minf(6.,reach))
				if dist<game.player.muzzle_length:continue
				var tip=game.camera.unproject_position(game.surface(p+axis*dist,1.23))
				line(from,tip,"ffab5d6a",1.6)
	var mark=game.camera.unproject_position(game.surface(p+game.aim*4,1.23))
	if not game.mobile and game.mouse_mode:mark=mouse
	var fx=game.fx_field
	var gap=6+fx.spread*8
	for s in ([] if game.convoy.driving and not game.convoy.gunner() else [-1,1]):
		for j in [-1,1]:
			var arm=Vector2(s,j)
			line(mark+arm*gap,mark+arm*(gap+6),"ff533e",3)
			if fx.hit_time>0:line(mark+arm*2,mark+arm*6,"fff6c1",3)
			# A kill opens the cross for a moment. A lucky hit is gold.
			if game.feel.kill_mark>0.:
				var open=smoothstep(.2,.0,game.feel.kill_mark)
				line(mark+arm*(7.+7.*open),mark+arm*(15.+9.*open),Color("2a0c0a",1.-open),7)
				line(mark+arm*(7.+7.*open),mark+arm*(15.+9.*open),Color("ff3b28",1.-open*open),4)
			elif game.feel.crit_mark>0.:line(mark+arm*4,mark+arm*12,Color("ffca51",game.feel.crit_mark/.13),4)
	game.feel.draw(self)
	if fx.caption_time>0 and game.captions and game.story.train_time<0:
		label(fx.warning,Vector2(view.x*.5,top+249),20,"ffd17c")
	draw_drops(p)
	# In a crowd the player keeps a mark overhead, and only the latest hits count.
	var near=0
	for z in game.enemies:near+=int(z.health>0 and game.flat(z).distance_squared_to(p)<12.)
	if near>=4 and not game.convoy.driving:
		var top_at=game.screen(p,2.75)
		for size in [1.45,1.]:poly([top_at+Vector2(0,9)*size,top_at+Vector2(-12,-7)*size,top_at+Vector2(0,-2)*size,top_at+Vector2(12,-7)*size],INK if size>1. else "7fe9ff")
	for n in game.numbers.slice(-7):
		var age=.61-n[4]
		var bump=1.+.13*sin(clampf(age/.14,0.,1.)*PI)
		var pos=game.screen(n[0],1.97+.36*(1.-exp(-age*9.))+age*1.66)+Vector2(n[5],0.)
		label(n[1],pos,roundi(n[3]*bump*(.76 if game.numbers.size()>8 else 1.)),n[2],.5,5,smoothstep(0.,.165,n[4]))
	if game.mode!="expedition" and (game.enemies.size()<5 or game.room==7):
		for z in game.enemies:
			if game.room==7 and z.kind!=7:continue
			var a=game.screen(game.flat(z))
			var b=a.clamp(Vector2(38,60),view-Vector2(38,134))
			if a.distance_to(b)>36:
				var dir=(a-b).normalized()
				poly([b+dir*14,b+dir.orthogonal()*9,b-dir.orthogonal()*9],GOLD)
	draw_texture_rect(vignette,Rect2(Vector2.ZERO,view),false,Color(.012,.025,.043,.51))
	if game.hurt>0:draw_texture_rect(vignette,Rect2(Vector2.ZERO,view),false,Color(.87,.11,.045,game.hurt))
	route()
	if game.story_mode:sector()
	elif game.mode!="range":counter()
	lower()
	accessory_bar()
	transport()
	var pause_pos=Vector2(right-51,top+49)
	disk(pause_pos,28,Color("1c1a17c8"))
	for s in [-1,1]:line(pause_pos+Vector2(6*s,-11),pause_pos+Vector2(6*s,11),PAPER,7)
	actions.append([Rect2(pause_pos-Vector2.ONE*45,Vector2.ONE*90),"pause"])
	if game.mobile:
		for side in (1 if game.touch.single(game) else 2):draw_stick(side)
		if game.touch.single(game):big_button()
	if game.touch.throwing(game):throw_prompt()
	elif game.toast>0 and not (game.story_mode and game.story.near) and not game.convoy.nearby(game):
		var words=Locale.vi(game.note) if game.language else game.note
		label(words,Vector2(view.x*.5,bottom-206),24,GOLD)
		if game.detail:label(game.detail,Vector2(view.x*.5,bottom-180),18,PAPER)
	if game.banner>.48:banner(game.MISSION[game.room],Vector2(view.x*.5,top+224),65)
	elif game.banner>0:label(game.MISSION[game.room],Vector2(view.x*.5,top+195),26,GOLD)
	elif not game.story_mode and game.mode!="range" and game.room==0 and game.run_time<6:
		label(stick_hint(true) if game.mobile or game.controller else "WASD   MOVE      /      LEFT CLICK   FIRE      /      Q   SWITCH",Vector2(view.x*.5,top+188),20,GOLD)

func stick_hint(short_form):
	var swapped=game.mobile and game.left_handed and not game.controller
	if short_form:
		return "RIGHT   MOVE       /       LEFT   AIM + FIRE" if swapped else "LEFT   MOVE       /       RIGHT   AIM + FIRE"
	return "Move with the right stick. Aim and fire with the left." if swapped else "Move with the left stick. Aim and fire with the right."

func throw_preview(player_pos):
	var touch=game.touch
	var dest=game.throw_target(touch.throw_direction(game))
	var radius=game.throw_radius(touch.throw_kind)
	var center=game.screen(dest,.05)
	var rx=radius*view.y/game.camera.size
	var ry=rx*absf(game.camera.basis.z.y)
	var armed=game.throw_vec.length()>=28.
	var tint=Color(LIME if armed else ("f87356" if touch.throw_pulled else GOLD))
	# Four ticks sit at the reach of the blast. The cross is where it lands.
	for i in 4:
		var way=Vector2.from_angle(i*PI*.5)
		var tip=center+way*Vector2(rx,ry)
		var wing=way.orthogonal()*9.
		if armed or i%2==0:poly([tip,tip+way*13.+wing,tip+way*13.-wing],tint)
	line(game.screen(player_pos,1.),center,Color(tint,.76),3)
	for i in 2:
		var arm=Vector2(9,9 if i else -9)
		line(center-arm,center+arm,tint,3.)

func throw_prompt():
	var touch=game.touch
	var armed=game.throw_vec.length()>=28.
	var tint=Color(LIME if armed else ("f87356" if touch.throw_pulled else GOLD))
	arc_band(game.throw_origin,28.,0,TAU,28,tint,2.,true)
	var hint="RELEASE TO THROW" if armed else ("CANCEL" if touch.throw_pulled else "DRAG TO THROW")
	var center=Vector2(view.x*.5,bottom-119)
	bevel(center-Vector2(122,23),244,46,7,tint)
	bevel(center-Vector2(120,21),240,42,6,INK)
	label(hint,center,21,tint)

func stick_home(side):
	var on_left=(side==0)!=game.left_handed
	var inset=168.
	if on_left and game.mode=="range":inset=270.+89.*game.stick_scale
	return Vector2(left+inset if on_left else right-inset,bottom-350.)

func limit_stick(side,p):
	var on_left=(side==0)!=game.left_handed
	var margin=89.*game.stick_scale+10.
	var above=top+180.
	var inset=margin
	if game.mode=="range":
		above=top+290.
		if on_left:inset=204.+margin
	elif on_left and game.op.enabled:above=top+(320. if game.drill.profile else 253.)
	var below=bottom-(231. if side==1 else (227. if game.op.enabled else 155.))
	var limit=minf(430.,view.x*.5-190.-margin)
	var dist=p.x-left if on_left else right-p.x
	dist=clampf(dist,inset,maxf(inset,limit))
	p.x=left+dist if on_left else right-dist
	p.y=clampf(p.y,above+margin,below-margin) if below-above>=margin*2. else (below+above)*.5
	return p

func stick_pos(side):
	return limit_stick(side,stick_home(side)+game.stick_offset[side])

func layout_editor():
	rect(Vector2.ZERO,view.x,view.y,"100f11bd")
	var c=Vector2(view.x*.5,top+56)
	label("DRAG THE STICKS",c,36,GOLD)
	fit("ARROWS   /   MOVE        CROSSHAIR   /   FIRE",c+Vector2(0,43),view.x-80.,24)
	for side in (1 if game.one_hand else 2):
		var center=stick_pos(side)
		arc_band(center,99.*game.stick_scale,0,TAU,48,Color("edbf474a"),1.)
		draw_stick(side)
	var y=view.y*.5-136.
	var opacity=("ĐỘ RÕ" if game.language else "OPACITY")+"    %d%%"%roundi(game.stick_opacity*100)
	var size_text=("CỠ CẦN" if game.language else "STICK SIZE")+"    %d%%"%roundi(game.stick_scale*100)
	var hand=("TAY TRÁI" if game.language else "LEFT HAND")+"   "+(["TẮT","BẬT"] if game.language else ["OFF","ON"])[int(game.left_handed)]
	for item in [[size_text,"stick_size"],[opacity,"stick_opacity"],[hand,"hand"],["RESET LAYOUT","reset_layout"]]:
		small(Vector2(c.x-159,y),318,item[0],item[1],actions.size()==game.focus)
		y+=68.
	button(Vector2(c.x-159,y+4),318,"DONE","close_layout",true)

# One hand: next to the stick, within reach of the same thumb.
func big_button():
	var home=stick_pos(0)
	var at=home+Vector2((-1. if game.left_handed else 1.)*(88.*game.stick_scale+92.),52.)
	at.y=minf(at.y,bottom-138.)
	var nade=game.touch.pack(game)
	var full=1.39 if game.gear==8 else 2.18
	disk(at,58,Color("1c1a17c8"))
	if nade:
		arc_band(at,57.,0.,TAU,48,Color("f0b932"),4.)
		disk(at+Vector2(0,7),23,Color("6f7d45"))
		rect(at+Vector2(-7,-29),14,15,"c9c7b4")
		line(at+Vector2(7,-27),at+Vector2(21,-10),"c9c7b4",4.)
	else:
		var ready=game.dash_wait<=0.
		arc_band(at,57.,-PI*.5,-PI*.5+TAU*maxf(.001,1.-clampf(game.dash_wait/full,0.,1.)),48,Color("f0b932" if ready else "8d8673"),4.)
		glyph("dash",at,31.,PAPER if ready else "a39a86")
	actions.append([Rect2(at-Vector2.ONE*64,Vector2.ONE*128),"big"])

func stick_color(color):
	var tint=Color(color)
	tint.a*=game.stick_opacity
	return tint

func draw_stick(side):
	var held=(game.move_id if side==0 else game.aim_id)>=0
	var origin=stick_pos(side)
	var v=game.stick if side==0 else game.cross
	var k=game.stick_scale
	var r=88.*k
	if held:
		origin=game.move_base if side==0 else game.aim_base
		# Keep floating-stick artwork clear of the weapon and ability cards.
		var safe=stick_pos(side)
		if absf(origin.x-safe.x)<r+205.:
			origin.y=minf(origin.y,safe.y+maxf(0.,bottom-safe.y-241.-r))
	var accent=stick_color("f6ca57cb" if held else "ffefd78e")
	var cap=origin+v*57.*k
	disk(origin,r,stick_color("19141126"))
	arc_band(origin,r,0,TAU,48,stick_color("fff0d24a"),2.,true)
	disk(cap,32.*k,stick_color("231d19ab" if held else "e8dfc43d"))
	arc_band(cap,32.*k,0,TAU,32,accent,2.,true)
	if side:disk(cap,5.*k,accent)

# Mark damaging fuel only. Decorative embers and wreck fires never get a warning.
func draw_heat(p):
	if game.pilot==3:return
	for fire in game.fx_field.fires:
		if p.distance_squared_to(fire[0])>64.:continue
		var c=game.screen(fire[0],game.arena.terrain.height(fire[0])+.045)
		var unit=view.y/game.camera.size
		var radius=Vector2(1.,absf(game.camera.basis.y.z))*unit*game.fx_field.FIRE_RADIUS
		if p.distance_squared_to(fire[0])<8.:
			var top_point=c+Vector2(0.,radius.y+9.)
			poly([top_point+Vector2(0,-14),top_point+Vector2(13,9),top_point+Vector2(-13,9)],"ffcc61")
			label("!",top_point,17,INK,.5,0)

func film():
	var rescue=game.state=="evac"
	var t=game.story.craft.t
	var text=""
	var speaker="RESCUE 07"
	if rescue:
		speaker="RESCUE 12"
		text="I see the flare. Keep your heads down."
		if t>4.3:text="You're aboard, Seven. We've got the survivors."
		if t>6.9:text="First light over Black Pine. We're going home."
	else:
		text="Control, this is Seven. Approaching Black Pine."
		if t>3.24:text="Tail rotor failure! Mayday, Mayday!"
		if t>5.71:text="Taking her down on the highway. Brace!"
		if t>7.83:text=""
		if t>10.31:
			speaker="UNKNOWN   /   91.7 MHz"
			text="Seven, the relay is on the highway. Gear up." if game.mode=="expedition" else "Seven? If you can hear me, find the dispatch radio."
	var opacity=1. if rescue else 1.-smoothstep(13.98,14.48,t)
	var edge=77.*opacity
	rect(Vector2.ZERO,view.x,edge,"100f12")
	rect(Vector2(0,view.y-edge),view.x,edge,"100f12")
	label("DAWN FIELD    /    06.12" if rescue else "BLACK PINE    /    17.42",Vector2(left+36,38),23,GOLD,0,3,opacity)
	var skip=Vector2(right-106,37)
	label("SKIP   >>",skip,21,PAPER,.5,3,opacity)
	actions.append([Rect2(skip-Vector2(94,34),Vector2(185,69)),"skip"])
	if game.captions and text!="":
		label(speaker,Vector2(view.x*.5,view.y-61),17,GOLD,.5,3,opacity)
		label(text,Vector2(view.x*.5,view.y-31),26,PAPER,.5,3,opacity)
	if not rescue:
		if t>=3.24 and t<=7.76:
			var pulse=smoothstep(3.24,3.42,t)*(1.-smoothstep(7.51,7.76,t))
			label("ROTOR   /   FAILURE",Vector2(view.x*.5,126),27,"ff6341",.5,3,pulse*(.77+.23*cos(t*9.)))
			draw_texture_rect(vignette,Rect2(Vector2.ZERO,view),false,Color(.92,.2,.03,.27*pulse))
		if t>=7.85 and t<8.16:
			var flash=smoothstep(7.85,7.918,t)*(1.-smoothstep(7.918,8.16,t))
			rect(Vector2(0,edge),view.x,view.y-2.*edge,Color(1.,.827,.52,flash*(.19 if game.shake_setting else .055)))
		if t>=9. and t<10.62:rect(Vector2.ZERO,view.x,view.y,Color(.035,.029,.024,smoothstep(9.,9.6,t)*(1.-smoothstep(9.78,10.62,t))))

func small(p,w,text,action,hot=false):
	var active=hot or Rect2(p,Vector2(w,54)).has_point(mouse)
	plate(p,w,54,active,true)
	var tool=action in ["utility","cycle_tool"]
	fit(caps(text),p+Vector2(w*.5+(18 if tool else 0),26),w-(56 if tool else 20),20 if tool else 22,INK if active else PAPER,.5,0)
	actions.append([Rect2(p,Vector2(w,56)),action])

# What the hands can do right here: no wider than its words, so that it hides
# little of the fight. The key stands on a yellow tab in front.
func offer(x,key,verb):
	var words=caps(verb)
	var wide=clampf(BOLD.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(21*game.text_scale)).x+40.,128.,340.)
	var tab=0. if key=="" else maxf(44.,BOLD.get_string_size(key,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(21*game.text_scale)).x+24.)
	var p=Vector2(x-(wide+tab)*.5,bottom-239)
	bevel(p,wide+tab,48,6,"f0b932")
	bevel(p+Vector2(2,2),wide+tab-4,44,5,"2a2721f0")
	if tab>0.:
		bevel(p+Vector2(2,2),tab,44,5,"f0b932")
		fit(key,p+Vector2(tab*.5+2,23),tab-8,21,INK,.5,0)
	fit(words,p+Vector2(tab+wide*.5,23),wide-20,21,"ffe08a",.5,0)
	actions.append([Rect2(p-Vector2(0,4),Vector2(wide+tab,56)),"interact"])

# A tall button with its explanation inside.
func card(p,w,high,title,note,action,lit=false,dim=false):
	var area=Rect2(p,Vector2(w,high))
	var active=lit or actions.size()==game.focus or area.has_point(mouse)
	plate(p,w,high,active,true)
	if game.focus==actions.size():rect(p+Vector2(6,9),5,high-18,"9b341d")
	fit(title,p+Vector2(w*.5,high*.5-13),w-24,22,INK if active else ("b3a895" if dim else PAPER),.5,0)
	fit(note,p+Vector2(w*.5,high*.5+14),w-24,18,"3a2a12" if active else ("a89c88" if dim else "e0cfa2"),.5,0)
	actions.append([area,action])

func sector():
	var data=game.story
	var x=view.x*.5
	var title=data.District.TITLES[data.zone]
	if game.mode=="expedition":
		expedition_panel()
		sector_items(data,game.flat(game.player),x)
		return
	var task=data.objective()
	var guarding=data.guard_goal>data.guard_time
	var outside=guarding and game.flat(game.player).distance_to(data.target)>=data.SIGNAL_RADIUS
	if outside:task="RETURN TO THE RING"
	panel(Vector2(x-246,top+11),492,90,8)
	label(title+"     /     "+str(game.room+1)+" OF 8",Vector2(x,top+34),18,GOLD)
	label(task,Vector2(x,top+66),29,GOLD if outside else PAPER)
	if data.guard_goal>data.guard_time:
		rect(Vector2(x-229,top+89),458*data.guard_time/data.guard_goal,6,GOLD if outside else "74dcf9")
		if outside:
			for dx in [149,158]:rect(Vector2(x+dx,top+27),5,15,GOLD)
		label(str(ceili(data.guard_goal-data.guard_time))+" s",Vector2(x+201,top+34),21,"8ddaf6")
	var player=game.flat(game.player)
	var goal=data.target
	var anchor=game.screen(goal,1.36)
	var edge=anchor.clamp(Vector2(left+74,top+222 if data.radio_time>0 else top+157),Vector2(right-74,bottom-202))
	var dir=(anchor-edge).normalized()
	if dir==Vector2.ZERO:dir=game.screen(player,1.36).direction_to(anchor)
	if outside or (not guarding and (data.stage<3 or not data.boss_sent) and player.distance_to(goal)>1.74):
		var mark=edge+dir*sin(data.clock*4)*4
		pointer(mark,dir,GOLD)
		label(str(ceili(goal.distance_to(player)))+" m",mark+Vector2(0,-35),19)
	sector_items(data,player,x)

# An arrow with a dark edge. No ring around it.
func pointer(at,dir,tint):
	for size in [1.5,1.]:
		var back=at-dir*9.*size
		var side=dir.orthogonal()*10.*size
		poly([at+dir*14.*size,back+side,at-dir*3.*size,back-side],INK if size>1. else tint)

func sector_items(data,player,x):
	for item in data.spots:
		if item.done or item.kind in ["exit","objective"] or player.distance_to(item.pos)>5.6:continue
		if game.op.enabled:
			var spot=game.screen(item.pos,1.48)
			var color={"cache":GOLD,"weapon":GOLD,"gear":"88efff","survivor":"88efff","part":"e79aff"}.get(item.kind,LIME)
			if item.has("type"):color=game.story.Salvage.COLOR[item.type]
			bevel(spot-Vector2(15,15),30,30,5,color)
			bevel(spot-Vector2(13,13),26,26,4,"211d1b")
			var symbol={"med":"+","fuse":"A" if item.get("side",0)<0 else "B","power":"*","intel":"?","organ":"X"}.get(item.get("type",""),"+" if item.kind=="supplies" else "!")
			label(symbol,spot,22,"fff4cc")
		else:label("+" if item!=data.near else "",game.screen(item.pos,1.46),30,LIME)
	if data.near:
		var key="" if game.mobile else ("A" if game.controller else OS.get_keycode_string(game.binds[5]))
		var verb=data.action_name()
		if game.language:verb=Locale.vi(verb)
		offer(x,key,verb)
	# Words step below the name and life of an alpha.
	var low_at=48. if is_instance_valid(game.current_boss) and game.current_boss.health>0 else -20.
	if data.radio_time>0:
		var w=BOLD.get_string_size(Locale.vi(data.message) if game.language else data.message,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(21*game.text_scale)).x+64
		bevel(Vector2(x-w*.5,top+100+low_at),w,40,4,"1b1816df")
		label(data.message,Vector2(x,top+120+low_at),21,PAPER)
	if data.train_time>=0 and data.train_time<2.42:
		label("CLEAR THE TRACKS",Vector2(x,top+246),29,"ff6e43")
		line(game.screen(data.District.street(-20,3.6)),game.screen(data.District.street(20,3.6)),"ea543790",48)

func transport():
	var fleet=game.convoy
	if not fleet.vehicle:return
	var x=view.x*.5
	if fleet.ready() and not fleet.driving:
		var at=game.screen(fleet.vehicle.pos,2.68)
		if at.x>left+64 and at.x<right-64 and at.y>top+125 and at.y<bottom-165:
			label(fleet.ride.title(),at,21,LIME)
	if fleet.nearby(game) and (not game.story_mode or not game.story.near):
		var key="" if game.mobile else ("A" if game.controller else OS.get_keycode_string(game.binds[5]))
		var verb="EXIT CAR" if fleet.driving else "DRIVE"
		if game.language:verb=Locale.vi(verb)
		offer(x,key,verb)
	if fleet.driving:
		label("%d HP     /     %d km/h"%[maxi(0,fleet.ride.spec.hold-fleet.wear),roundi(absf(fleet.speed)*3.6)],Vector2(x,bottom-274),23,GOLD)
	if fleet.driving and fleet.ride.kind!="":
		var note=("XĂNG %d%%" if game.language else "FUEL %d%%")%ceili(100.*fleet.ride.fuel/fleet.ride.spec.fuel)
		if fleet.ride.gun:note+=("     /     SÚNG %d" if game.language else "     /     GUN %d")%fleet.ride.rounds
		label(note,Vector2(x,bottom-302),19,PAPER if fleet.ride.fuel>12. else "ff8060")
	if not game.op.enabled and (fleet.charges>0 or fleet.run!=null):
		var title="AIR SUPPORT"
		if game.language:title=Locale.vi(title)
		var key="" if game.mobile else ("↑  " if game.controller else "V  ")
		if fleet.run!=null or fleet.delay>0:
			label("AIR   %.1f s"%(fleet.delay if fleet.run==null else 3.1-fleet.run.time),Vector2(right-135,top+124),22,GOLD)
		else:small(Vector2(right-244,top+99),222,key+title,"airstrike",true)
	if game.mode=="range":
		var choices=[["AIRFIELD","airfield"],["FORT 07","fort"],["FIRING RANGE","range_map"]]
		var y=top+166
		for i in 3:
			if game.practice==[11,4,-2][i]:continue
			small(Vector2(right-184,y),162,choices[i][0],choices[i][1])
			y+=61


func accessory_bar():
	var p=Vector2(action_edge(),bottom-155)
	badge(Vector2(right-120,top+49),28,"map","","journal",false,0.,0.,-1,"" if game.controller else "Tab")
	if game.convoy.driving:return
	var row=p+Vector2(136,34)
	if game.mix.live(game):row.x-=98
	else:badge(row,36,20+game.tool,game.TOOL_NAMES[game.tool],"tool",game.tools>0,0.,0.,game.tools,"B" if game.controller else OS.get_keycode_string(game.binds[7]))
	if game.touch.single(game):pass
	else:badge(row+Vector2(98,0),36,"dash","DASH","dash",game.dash_wait<=0.,clampf(game.dash_wait/(1.39 if game.gear==8 else 2.18),0.,1.),maxf(0.,game.dash_wait),-1,"LB" if game.controller else OS.get_keycode_string(game.binds[6]))
	if game.mode=="range":
		small(Vector2(left+18,top+132),162,"WEAPONS","armory")
		small(Vector2(left+18,top+195),162,"GRAFT","graft")
		small(Vector2(left+18,top+258),162,"WAVE","wave")
		small(Vector2(left+18,top+318),162,"RESET","reset_range")
		small(Vector2(left+18,top+378),162,"MUTANTS","feral")
		var stats=game.fx_field.stats
		label(("%d ST    /    %d CHÍ MẠNG" if game.language else "%d DMG    /    %d CRIT")%[stats.damage,stats.crits],Vector2(left+21,top+460),18,GOLD,0)
		label(("%d PHÁT    /    %.1f ms" if game.language else "%d SHOTS    /    %.1f ms")%[stats.shots,stats.max_ms],Vector2(left+21,top+484),18,PAPER,0)
	if game.message_time>0 and game.toast<=0:
		label(game.message,Vector2(view.x*.5,bottom-268),22,GOLD)
	if game.reload_time>0:
		var c=game.screen(game.flat(game.player))+Vector2(-32,24)
		rect(c-Vector2(2,2),68,9,INK)
		rect(c,64*clampf(1.-game.reload_time/game.reload_duration(),0.,1.),5,GOLD)
	if game.op.enabled:game.op.threat.alpha.moves.overlay(self)
	var boss=game.current_boss
	if is_instance_valid(boss) and boss.health>0:
		# Name and life. "Exposed" only while it lasts.
		var y=top+92
		var x=view.x*.5
		var title=game.op.tactics.title(boss,game.op.C.BOSSES[boss.get_meta("boss",2)][0].to_upper()) if game.op.enabled else game.BOSSES[boss.boss_type]
		label(title,Vector2(x,y),20)
		rect(Vector2(x-190,y+16),380,12,INK)
		rect(Vector2(x-188,y+18),376*boss.health/boss.vitality,8,"c63824")
		if boss.has_meta("alpha_state"):
			var a=boss.get_meta("alpha_state")
			if boss.shield>0:rect(Vector2(x-188,y+18),376*minf(1.,boss.shield/260.),3,"8be6ef")
			if not a.cast and a.rest>0:label("SƠ HỞ" if game.language else "EXPOSED",Vector2(x,y+42),20,LIME)
		for z in game.enemies:
			if z.kind!=7 or z==boss or z.health<=0 or not game.op.enabled:continue
			rect(Vector2(x-130,y+31),260,8,INK)
			rect(Vector2(x-128,y+33),256*z.health/z.vitality,4,"d9732e")
			break

func extra_panel(c):
	match game.state:
		"modes":
			banner("FIELD OPERATIONS",c-Vector2(0,308),51)
			var modes=["classic","daily","boss","endless","range","scavenge"]
			var names=["ARCADE","DAILY RUN","BOSS RUSH","ENDLESS","FIRING RANGE","SCAVENGE"]
			for i in modes.size():
				button(c+Vector2(-391+(i%2)*396,-213+78*(i/2)),382,names[i],"mode_"+modes[i])
			small(c+Vector2(420,-213),237,"ONE LIFE","mode_hardcore",game.focus==6)
			button(c+Vector2(-391,45),782,"SURVIVOR    /    "+game.CHARACTERS[game.pilot],"hero")
			label(game.PERKS[game.pilot],c+Vector2(0,141),24,GOLD)
			button(c+Vector2(-391,182),782,"TOOL    /    "+game.TOOL_NAMES[game.tool],"cycle_tool")
			part(c+Vector2(-347,215),20+game.tool,44.)
		"options":
			Options.main(self,c)
			return
		"advanced","keys","credits":
			Options.more(self,c)
			return
		"licenses":
			Options.licenses(self,c)
			return
		"parts":
			Options.parts(self,c)
			return
		"route":
			banner("CHOOSE A ROUTE",c-Vector2(0,234),62)
			for i in 2:
				var zone=game.Story.PATHS[game.room+1][i]
				button(c+Vector2(-310,-105+i*163),620,game.story.District.TITLES[zone],"path"+str(i))
				label(game.story.COMMS[zone][0],c+Vector2(0,-6+i*163),23)
			return
		"armory":
			banner("ARMORY",c-Vector2(0,313),52)
			for i in 8:
				var idx=1+i+game.chosen_page*8
				if idx>=game.GUNS.size():break
				var pos=c+Vector2(-538+(i%2)*545,-236+125*(i/2))
				var action="gun_"+str(idx)
				var active=game.focus==i or Rect2(pos,Vector2(531,109)).has_point(mouse)
				panel(pos,531,109,8,active)
				weapon_art(pos+Vector2(87,53),idx,1.05)
				var center=pos+Vector2(337,26)
				label(game.GUNS[idx],center,24,GOLD if active else PAPER)
				var stats=("%d SÁT THƯƠNG    /    %d VIÊN" if game.language else "%d DMG    /    %d RDS")%[game.DAMAGE[idx],game.CAPACITY[idx]]
				label(stats,center+Vector2(0,27),18,LIME)
				label(game.Arms.INFO[idx],center+Vector2(0,52),17)
				actions.append([Rect2(pos,Vector2(531,109)),action])
			button(c+Vector2(11,273),278,"NEXT PAGE","more")
		"journal":
			banner(["FIELD LOG","BESTIARY","GRAFT LAB","RECORDS","ARSENAL","RUN HISTORY"][game.chosen_page],c-Vector2(0,306),54)
			var entries=[]
			if game.chosen_page==0:
				entries.append(game.CHARACTERS[game.pilot]+"    /    "+game.PERKS[game.pilot])
				entries.append(game.GUNS[game.gun]+"    /    "+game.Arms.INFO[game.gun])
				entries.append("TOOL    /    "+game.TOOL_NAMES[game.tool]+"  x"+str(game.tools))
				if game.gear>=0:entries.append(game.KIT[game.gear]+"    /    "+game.KIT_INFO[game.gear])
				if game.story_mode:
					entries.append("SURVIVORS   "+str(game.story.allies)+"     /     "+(game.expedition.objective() if game.mode=="expedition" else game.story.objective()))
					entries.append("CARGO    /    "+"   +   ".join(game.story.bag))
				for i in game.parts.size():entries.append(game.PARTS[game.parts[i]]+"    /    "+game.TRAITS[game.parts[i]])
				entries.append("SEED   "+str(game.run_seed)+"       /       "+str(int(game.run_time))+" s")
			elif game.chosen_page==1:
				for i in game.bestiary:entries.append(game.MUTANTS[i]+"    /    "+game.MUTANT_HINTS[i])
			elif game.chosen_page==2:
				for pair in game.RECIPES:
					var title=game.PARTS[pair[0]]+" + "+game.PARTS[pair[1]]
					entries.append(title+"    /    "+pair[2])
			elif game.chosen_page==4:
				for i in game.GUNS.size():
					var count=game.mastery.get(i,0)
					var pair=game.GUNS[i]+"    /    "+str(count)+("   MASTER" if count>=50 else "")
					label(pair,c+Vector2(-414+(i/11)*416,-208+(i%11)*41),22,GOLD if count>=50 else PAPER)
				button(c+Vector2(12,274),269,"NEXT PAGE","more")
				button(c+Vector2(-287,273),273,"BACK","back")
				return
			elif game.chosen_page==5:
				for key in game.records:
					var r=game.records[key]
					entries.append(key.to_upper()+"     /     "+str(r.score)+" PTS     /    "+str(r.kills)+" KILLS     /    "+str(r.time)+" s     /    "+str(r.seed))
				entries.append("RELICS   "+str(game.finds.size())+" / 10")
				entries.append_array(game.finds)
			else:
				entries=["TOP SCORE    "+str(game.best),"LONGEST CHAIN    "+str(game.high_combo),"GRAFTS FOUND    "+str(game.recovered.size())+" / "+str(game.PARTS.size())]
				entries.append_array(game.album)
				entries.append_array(game.achievements)
			if entries.size()==0:entries.append("Encounter enemies to record their traits.")
			for i in mini(entries.size(),30):
				var pos=c+Vector2(0,-215+i*45)
				if entries.size()>11:pos=c+Vector2(-311+(i/15)*622,-222+(i%15)*32)
				label(entries[i],pos,20 if entries.size()>11 else 24,GOLD if i%2==0 else PAPER)
			button(c+Vector2(12,274),269,"NEXT PAGE","more")
	button(c+Vector2(-287 if game.state in ["journal","armory"] else -148,273),273,"BACK","back")

func expedition_panel():
	var ex=game.expedition
	var wave=ex.horde
	var ph=ex.Phase
	var x=view.x*.5
	var goal_text=ex.objective()
	var tint=PAPER
	var timer=0.
	var approaching=ex.phase in [ph.THREAT_ESCALATION,ph.EXTRACTION_WARNING,ph.EXTRACTION_PREPARATION,ph.HORDE_ASSAULT]
	if ex.phase<=ph.EXTRACTION_WARNING:
		timer=(ex.deadline if ex.available() else ex.opens)-ex.explored
		if ex.phase==ph.EXPLORATION:goal_text="FORCED EXTRACTION" if ex.available() else "RELAY OPENS"
		if ex.phase==ph.EXTRACTION_WARNING:tint="ff9268"
	elif ex.phase==ph.EXTRACTION_PREPARATION:
		timer=ex.PREP-ex.battle
	elif ex.phase==ph.HORDE_ASSAULT:
		tint="ff9268"
		timer=maxf(0.,(ex.ALPHA if ex.surge else ex.SURGE)-ex.battle)
		if wave.warning>0.:
			timer=wave.warning
			goal_text="NEW APPROACH"
		elif timer<=0.:goal_text="CLEAR THE HORDE"
	elif ex.rewarded:tint=LIME
	if ex.lull>0. and ex.phase==ph.HORDE_ASSAULT:
		tint=GOLD
		timer=ex.lull
		goal_text="ALPHA SẮP TỚI" if game.language else "ALPHA INCOMING"
	var beat=ex.beat.line(game) if ex.phase in [ph.EXTRACTION_PREPARATION,ph.HORDE_ASSAULT,ph.BOSS_ENCOUNTER] else null
	if beat:
		goal_text=beat.text
		timer=beat.time
		tint=PAPER if beat.get("hurt",1.)>.4 else "ff9268"
	elif ex.beat.s.get("done",false) and ex.phase==ph.HORDE_ASSAULT and ex.lull<=0.:
		goal_text="CLEAR THE HORDE"
		timer=0.
	if game.op.enabled:
		game.desk.combat(self)
		if game.op.s.endless:
			goal_text="%s %d"%["VÔ TẬN" if game.language else "ENDLESS",game.op.s.tier]
			timer=game.op.s.overtime
		if game.op.threat.second>=0 and (ex.phase==ph.HORDE_ASSAULT or game.op.s.endless):
			waypoint(wave.entry(game.op.threat.second),"","ff9865")
		if ex.phase==ph.HORDE_ASSAULT or game.op.s.endless:
			for road in game.op.tactics.s.wings:
				if road!=wave.lane:waypoint(wave.entry(road),"","ff9865")
	# One line: where the run stands, what to do, how long.
	var at=Vector2(x-190,top+16)
	panel(at,380,46)
	if not game.op.s.endless or not game.op.enabled:label("%d/%d"%[game.room+1,4 if game.op.enabled else 2],at+Vector2(16,23),20,GOLD,0,0)
	if timer>0.:label(clock(timer),at+Vector2(364,23),25,tint,1,0)
	fit(goal_text,Vector2(x-(2. if timer>0. else -20.),top+39),236 if timer>0. else 300,24,tint,.5,0)
	if beat:
		rect(at+Vector2(3,40),374*clampf(beat.share,0.,1.),4,GOLD)
		for m in beat.marks:waypoint(m,"",GOLD,true)
	elif ex.phase==ph.HORDE_ASSAULT:rect(at+Vector2(3,40),374*minf(1.,float(wave.cleared)/wave.quota),4,tint)
	if ex.available() or ex.rewarded:
		var goal=ex.evac.destination(game)
		if game.flat(game.player).distance_to(goal)>ex.RANGE:
			waypoint(goal,"RELAY" if goal==Vector2.ZERO else "FIELD EVAC",GOLD)
	elif ex.evac.kind and not ex.evac.s.settled:
		var e=ex.evac
		waypoint(e.s.pos,"%s   %d%%"%[Locale.vi(e.NAMES[e.kind]) if game.language else e.NAMES[e.kind],int(e.s.work*100)],"fdc254",true)
	if wave.lane>=0 and ((approaching and (wave.issued<wave.total or wave.cleared>=wave.quota)) or game.op.s.endless):
		waypoint(wave.entry(wave.lane),"","ff7750")
	elif ex.phase==ph.BOSS_ENCOUNTER and is_instance_valid(game.current_boss) and not(beat and beat.marks):
		waypoint(game.flat(game.current_boss),"ALPHA","ff7750",true)
	elif ex.phase==ph.HORDE_ASSAULT and wave.issued>=wave.total and wave.cleared<wave.quota:
		for z in game.enemies:
			if z.has_meta("assault"):
				waypoint(game.flat(z),"","ff7750",true)
				break

func waypoint(goal,title,tint,offscreen=false):
	var at=game.screen(goal,1.36)
	var lower_bound=bottom-200
	if at.x>right-370:lower_bound=bottom-261
	elif at.x>view.x*.5-220 and at.x<view.x*.5+220:lower_bound=bottom-294
	var edge=at.clamp(Vector2(left+94,top+176 if is_instance_valid(game.current_boss) else top+130),Vector2(right-94,lower_bound))
	if offscreen and edge.distance_to(at)<40:return
	if game.op.enabled:
		# Leave room for the caption as well as the marker. The ability
		# button and stick centers are both inside the original edge clamp.
		if edge.x<left+346 and edge.y<top+302:edge.y=top+308
		if edge.x>right-336 and edge.y<top+228:edge.y=top+228
		if edge.x<left+367 and edge.y>bottom-270:edge.y=bottom-276
		if game.mobile:
			for side in 2:
				var stick=stick_pos(side)
				if edge.distance_to(stick)<105.*game.stick_scale+49.:
					edge.x=clampf(stick.x+(165. if stick.x<view.x*.5 else -165.),left+120.,right-120.)
					if edge.x<left+380:edge.y=minf(edge.y,bottom-276.)
		if absf(edge.x-view.x*.5)<237. and edge.y<top+264:edge.y=top+264
	var dir=game.screen(game.flat(game.player),1.36).direction_to(at)
	var mark=edge+dir*sin(game.story.clock*4)*4
	pointer(mark,dir,tint)
	if title:label(title,mark+Vector2(0,-34),19,tint)
