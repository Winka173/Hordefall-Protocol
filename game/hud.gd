extends "res://hud_shapes.gd"
const Locale=preload("res://locale.gd")
const BOLD=preload("res://BarlowCondensed-Bold.ttf")
const HEAVY=preload("res://BarlowCondensed-ExtraBold.ttf")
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

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var grad=Gradient.new()
	grad.colors=PackedColorArray([Color(0,0,0,0),Color(0,0,0,0),Color.WHITE])
	grad.offsets=PackedFloat32Array([0.,.59,1.])
	vignette=GradientTexture2D.new()
	vignette.gradient=grad
	vignette.fill=GradientTexture2D.FILL_RADIAL
	vignette.fill_from=Vector2(.5,.5)
	vignette.fill_to=Vector2(.51,1.09)

func hit(p):
	for entry in actions:
		if entry[0].has_point(p):
			game.choice(entry[1])
			return true
	return false

func label(s,p,sz=22,tint=PAPER,anchor=.5,outline=3,opacity=1.):
	var font=HEAVY if sz>25 else BOLD
	if sz<=24:sz=roundi(sz*game.text_scale)
	if s is String and game.language==1:s=Locale.vi(s)
	var w=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var pos=(p+Vector2(-w*anchor,sz*.345)).round()
	if outline>0:draw_string_outline(font,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,outline,Color("180f0c",opacity))
	draw_string(font,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(tint)*Color(1,1,1,opacity))

func panel(p,w,h,r=9,lit=false):
	bevel(p+Vector2(0,5),w,h,r,"161416")
	bevel(p,w,h,r,"dfc9a1" if lit else "9d917d")
	bevel(p+Vector2(1,2),w-2,h-2,r,"594334" if lit else "494442")
	bevel(p+Vector2(4,4),w-8,h-9,r-2,"91633d" if lit else "6f6558")
	bevel(p+Vector2(8,8),w-16,h-16,r-4,"241e1b")
	bevel(p+Vector2(11,11),w-22,h-22,maxf(r-6,1),"171414")
	line(p+Vector2(r+2,2),p+Vector2(w*.58,2),"ffe7bf" if lit else "c5ba9f",1.5)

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
	var w=HEAVY.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+122
	draw_set_transform(p,-.025)
	var base=Vector2(-w*.5,-sz*.83)
	bevel(base+Vector2(3,6),w,sz*1.72,4,"15121289")
	bevel(base,w,sz*1.72,4,"1b1816")
	stripe(base,w)
	stripe(base+Vector2(0,sz*1.72-10),w)
	label(title,Vector2.ZERO,sz,GOLD)
	draw_set_transform(Vector2.ZERO)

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
	var start=Vector2(left+35,top+39)
	draw_set_transform(start,-.51)
	bevel(Vector2(-19,-13),36,31,4,"573630")
	bevel(Vector2(-19,-17),34,29,4,"af6c56")
	arc_band(Vector2(-3,-2),10,0,TAU,16,Color("e8bb89"),2)
	line(Vector2(-10,4),Vector2(4,-9),"e3b98e",3)
	draw_set_transform(Vector2.ZERO)
	label(game.scrap,start+Vector2(32,-1),43,PAPER,0,5)
	for i in (4 if game.op.enabled else (2 if game.mode=="expedition" else 8)):
		var p=start+Vector2(34*i-12,49)
		var col="8c8283" if i<game.room else (LIME if i==game.room else PAPER)
		if i in [1,5]:
			rect(p-Vector2(6,1),12,9,col)
			poly([p-Vector2(10,-1),p-Vector2(0,9),p+Vector2(10,1)],col)
			rect(p+Vector2(-1,3),3,6,INK)
		elif i==7:
			for j in 3:arc_band(p,7,j*2.094,j*2.094+1.05,8,Color(col),8)
			disk(p,2,Color(col))
		else:skull(p,col)

func counter():
	var p=Vector2(view.x*.5,top+56)
	panel(p+Vector2(-121,40),242,56,6)
	var text=str(game.pending+game.enemies.size())+" LEFT"
	if game.room==4:text=str(maxi(0,ceili(48-game.timer)))+" SECONDS"
	if game.room==5:text=str(mini(100,int(game.timer*100/26)))+"%"
	if game.room==7:text="THE BUTCHER"
	label(text,p+Vector2(0,67),19)
	gear(p+Vector2(-58,2),34,"a49471",22)
	gear(p+Vector2(58,1),29,"817968",17)
	gear(p,51,"897b69",18)
	for item in [[49,"393335"],[45,"70635f"],[42,"211e21"],[37,"bd3929"],[34,"191516"]]:octagon(p,item[0],item[1],10)
	label("ROOM",p-Vector2(0,19),12)
	label(game.room+1,p+Vector2(0,5),36)
	if game.room==5 and game.banner==0 and game.player.position.length()>4.65:label("GET INSIDE THE ZONE",p+Vector2(0,120),24,GOLD)

func weapon_icon(p,index,k=1.):
	draw_set_transform(p,0,Vector2.ONE*k)
	var metal="686967"
	var dark="383939"
	var wood=game.Arms.TONES[index]
	if index==0:
		bevel(Vector2(-28,-11),58,13,2,dark)
		rect(Vector2(-27,-10),56,4,metal)
		line(Vector2(-16,-4),Vector2(-23,20),dark,13)
		line(Vector2(-16,-3),Vector2(-22,17),"584936",6)
		arc_band(Vector2(-7,1),7,0,PI,12,Color(metal),2)
	else:
		poly([Vector2(-72,-6),Vector2(-44,-6),Vector2(-35,0),Vector2(-68,14),Vector2(-73,14)],wood if index==1 else dark)
		rect(Vector2(-46,-6),103,6,dark)
		rect(Vector2(-36,-9),48,15,metal)
		rect(Vector2(6,-7),35,11,wood if index!=3 else metal)
		rect(Vector2(34,-5),41,4,metal)
		rect(Vector2(62,-11),4,9,dark)
		line(Vector2(-30,4),Vector2(-35,20),dark,8)
		line(Vector2(-7,5),Vector2(2,23),metal,10)
		for i in 5:rect(Vector2(11+5*i,-6),2,9,dark)
	if index>=25:
		match index:
			25:
				for y in [-9,0]:rect(Vector2(3,y),71,3,wood)
				rect(Vector2(-20,-16),31,6,metal)
			26,28:
				for j in 4:rect(Vector2(20+j*6,-13),4,21,wood)
				if index==28:
					for side in [-1,1]:line(Vector2(43,-3),Vector2(66,-3+side*10),wood,4)
			27,31:
				disk(Vector2(3,-1),11,Color(wood))
				if index==31:line(Vector2(2,4),Vector2(-18,17),wood,5)
			29,30:
				bevel(Vector2(1,-15),58,24,5,"565345")
				for j in 4:rect(Vector2(9+j*11,-14),5,21,wood)
			32:
				for j in 5:line(Vector2(17,0),Vector2(56,-15+j*6),wood,4)
	if index==4:
		rect(Vector2(4,2),59,4,metal)
		rect(Vector2(13,1),26,9,wood)
	if index==3:bevel(Vector2(-31,-5),32,19,5,"b9482b")
	draw_set_transform(Vector2.ZERO)

func part(p,index):
	var color=game.TINT[index]
	if index>4:
		octagon(p,16,color)
		label(game.PARTS[index].left(1),p,23,INK,.5,0)
		return
	match index:
		0:
			line(p+Vector2(-5,15),p+Vector2(1,-2),color,7)
			line(p+Vector2(1,0),p+Vector2(4,-14),color,5)
			for j in 3:line(p+Vector2(4,-10),p+Vector2(1+4*j,-18+j),color,2)
		1:
			octagon(p,14,color)
			for s in [-1,1]:rect(p+Vector2(s*5-3,-5),6,4,GOLD)
			rect(p+Vector2(-6,4),11,5,INK)
		2:line(p+Vector2(-5,14),p+Vector2(5,-14),color,12)
		3:
			octagon(p,14,color)
			disk(p-Vector2(4,4),4,Color("deff7d"))

func southpaw():
	return game.mobile and game.left_handed

func action_edge():
	return right-359 if southpaw() else left+19

func lower():
	var flip=southpaw()
	var hp=Vector2(right-352 if flip else left+24,bottom-79)
	panel(hp,346,71,9)
	rect(hp+Vector2(12,12),(game.player.health/120.)*322,46,"811911")
	rect(hp+Vector2(12,12),(game.player.health/120.)*322,12,"b3331c")
	line(hp+Vector2(9,10),hp+Vector2(322,10),"f2c58c")
	octagon(hp+Vector2(26,33),44,"877b68")
	octagon(hp+Vector2(26,33),39,"292222")
	octagon(hp+Vector2(26,33),31,"9c2115")
	rect(hp+Vector2(20,14),12,38,PAPER)
	rect(hp+Vector2(7,27),38,12,PAPER)
	label(ceili(game.player.health),hp+Vector2(193,34),38,PAPER,.5,5)
	for y in [19,53]:bolt(hp+Vector2(332,y))
	var card=Vector2(left+6 if flip else right-336,bottom-140)
	panel(card,330,134,10,true)
	label(game.GUNS[game.gun],card+Vector2(22,25),15,PAPER,0)
	weapon_icon(card+Vector2(101,57),game.gun)
	var count=game.ammo[game.gun]
	var cap=game.CAPACITY[game.gun]
	label(count,card+Vector2(308,46),46,PAPER if count>cap*.22 else "ee6242",1)
	label("/ "+str(cap),card+Vector2(306,75),20,PAPER,1)
	var pitch=278./minf(cap,42)
	for j in mini(cap,42):
		var a=card+Vector2(22+j*pitch,95)
		var w=minf(pitch-2,10)
		rect(a,w,23,"0d0c0d")
		if j<count*minf(1,42./cap):
			bevel(a,w,23,2,"b54235" if game.gun in [2,4] else "bb925f")
			rect(a+Vector2(1,1),1.5,22,"ffe3a5")
			rect(a+Vector2(0,18),w,4,"e8ca8a")
	if game.reload_time>0:
		var progress=1-game.reload_time/game.reload_duration()
		rect(card+Vector2(22,92),282,28,INK)
		rect(card+Vector2(22,92),282*progress,4,GOLD)
		label("RELOADING",card+Vector2(163,107),18,GOLD)
	for i in 2:
		var b=card+Vector2(5+101*(1-i) if flip else 128+101*i,-91)
		var active=(game.gun>0)==(i==1)
		panel(b,96,74,14,active)
		if active:bevel(b+Vector2(11,11),74,52,9,"60391c")
		weapon_icon(b+Vector2(48,36),game.primary if i else 0,.47 if i else .81)
		rect(b+Vector2(38,60),22,20,PAPER if active else "796f65")
		label(i+1,b+Vector2(49,70),17,INK,.5,0)
		if not active or game.mobile:actions.append([Rect2(b,Vector2(96,81)),"current_gun" if active else "switch"])
	actions.append([Rect2(card,Vector2(330,133)),"reload"])
	var rack=card+Vector2(324 if flip else -316,58)
	panel(rack,322,73)
	label("ON GUN",rack+Vector2(287 if flip else 35,-19),20)
	for i in 3:
		var c=rack+Vector2(220-86*i if flip else 102+86*i,36)
		for pair in [[44,"948975"],[40,"4b4440"],[34,"292526"],[30,"100f10"]]:octagon(c,pair[0],pair[1])
		if i<game.parts.size():
			octagon(c,27,GOLD if i==game.selected else LIME)
			actions.append([Rect2(c-Vector2.ONE*40,Vector2.ONE*80),"slot_"+str(i)])
			octagon(c,23,INK)
			part(c,game.parts[i])
			if game.ranks[i]>1:label("x"+str(game.ranks[i]),c+Vector2(20,17),17,GOLD)
	for j in 4:rect(rack+Vector2(280 if flip else 11,14+j*12),31,7,"806040")
	if game.parts.size():
		label("THROW" if game.mobile else ("RB   THROW" if game.controller else OS.get_keycode_string(game.binds[12])+"   THROW"),rack+Vector2(395 if flip else -76,36),20)
		actions.append([Rect2(rack+Vector2(280 if flip else -146,0),Vector2(188,80)),"throw"])

func button(p,w,text,action,primary=false):
	var area=Rect2(p,Vector2(w,65))
	var active=area.has_point(mouse) or actions.size()==game.focus
	actions.append([area,action])
	var light=primary or active
	bevel(p+Vector2(0,5),w,65,7,"171315")
	bevel(p,w,65,7,GOLD if light else "958876")
	bevel(p+Vector2(2,2),w-4,61,6,("ffef84" if active else "edbf3f") if light else "201d1c")
	label(text,p+Vector2(w*.5,31),29,INK if light else PAPER,.5,0)
	if active:
		for x in [12,w-12]:bolt(p+Vector2(x,32))

func options(p):
	button(p,195,"SFX   "+("ON" if game.setting_fx else "OFF"),"effects")
	button(p+Vector2(207,0),195,"MUSIC   "+("ON" if game.setting_music else "OFF"),"music")

func overlay():
	var c=view*.5
	if game.desk.draw(self,c):return
	rect(Vector2.ZERO,view.x,view.y,"100e1128" if game.state=="menu" else "100e11bd")
	if game.state=="menu":
		title_screen()
		return
	if game.state in ["modes","options","route","armory","journal","parts","advanced","keys","credits"]:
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
		var full=game.player.health>=120
		small(c+Vector2(-310,-116),300,("HEALTH FULL" if full else "HEAL  +45    /    12"),"heal",game.focus==2)
		small(c+Vector2(0,-116),310,"TOOLS  +3    /    5","restock",game.focus==3)
		var item=game.selections[0]
		button(c+Vector2(-310,-46),620,"BOLT ON    "+game.PARTS[item]+"      /      8","mod")
		label(game.TRAITS[item]+"    /    Match parts to fuse",c+Vector2(0,54),23)
		var equipped=[]
		for i in game.parts.size():equipped.append(game.PARTS[game.parts[i]]+" x"+str(game.ranks[i]))
		label("    +    ".join(equipped),c+Vector2(0,98),23,LIME)
		small(c+Vector2(-310,148),300,"REROLL   /   "+str(3+game.supply.rerolls*2),"roll",game.focus==5)
		small(c+Vector2(0,148),310,game.TOOL_NAMES[game.tool]+"   x"+str(game.tools),"cycle_tool",game.focus==6)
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
		panel(c-Vector2(566,327),1132,655,11)
		banner("OVERRUN",c-Vector2(0,302),45)
		game.LastHits.results(self,c)
		return
	var paused=game.state=="pause"
	if game.state=="death":label("FINAL HIT    /    "+game.death_reason,c+Vector2(0,-69),19,"ff9073")
	if not paused:
		var stats=game.fx_field.stats
		label(str(stats.damage)+" DAMAGE    /    "+str(stats.crits)+" CRITS    /    "+str(stats.explosions)+" BLASTS    /    SEED "+str(game.run_seed),c+Vector2(0,320),21,GOLD)
	banner("PAUSED" if paused else (("LAST FILL REACHED" if game.mode=="expedition" and not game.op.enabled else "YOU SURVIVED") if game.state=="victory" else "OVERRUN"),c-Vector2(0,225))
	var summary="ROOM %d     /     %d "+("KILL" if game.kills==1 else "KILLS")+"     /     %d PTS"
	if game.language:summary="PHÒNG %d     /     HẠ %d     /     %d ĐIỂM"
	label(summary%[game.room+1,game.kills,game.score],c-Vector2(0,108),28)
	button(c+Vector2(-201,-45),402,"RESUME" if paused else "NEW RUN","pause" if paused else "retry",true)
	button(c+Vector2(-201,38),402,"MAIN MENU","menu")
	button(c+Vector2(-201,121),402,"SETTINGS","options")
	if game.state=="victory" and game.mode!="expedition":small(c+Vector2(235,38),263,"KEEP GOING    +","loop",game.focus==3)
	label(stick_hint(false) if game.mobile or game.controller else "WASD   Move     E   Search     G   Tool     R   Reload     Q   Switch     F   Slot     Space   Throw     Tab   Log",c+Vector2(0,261),24)

func title_screen():
	var c=view*.5
	var x=c.x-435
	for i in 40:
		rect(Vector2(0,0),x+70+i*11,view.y,"15121412")
	draw_set_transform(Vector2(x,c.y-246),-.048)
	label("HORDEFALL",Vector2(10,-42),98,GOLD,.5,10)
	label("PROTOCOL",Vector2(10,35),74,PAPER,.5,9)
	stripe(Vector2(-194,88),426)
	draw_set_transform(Vector2.ZERO)
	var p=Vector2(x-188,c.y-130)
	button(p,402,"EXPEDITION" if game.expedition_saved.is_empty() else "RESUME EXPEDITION","hq",true)
	p.y+=77
	button(p,402,"HEADQUARTERS","archive")
	p.y+=77
	if not game.saved.is_empty():
		button(p,402,"CONTINUE   /   "+str(game.saved.room+1),"continue")
		p.y+=77
	button(p,402,"FIRING RANGE","mode_range")
	button(p+Vector2(0,77),402,"SETTINGS","options")
	if not game.mobile:small(p+Vector2(0,154),402,"QUIT","quit",game.focus==actions.size())
	if game.best:label("BEST   "+str(game.best),Vector2(x,c.y+359),22,GOLD)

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
	for item in options:
		var pin=item[1]
		var nameplate=game.PARTS[item[2]]
		if game.language:nameplate=Locale.vi(nameplate)
		var width=BOLD.get_string_size(nameplate,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(18*game.text_scale)).x+19.
		var bounds=Rect2(pin-Vector2(width*.5,16.),Vector2(width,32.))
		if bounds.position.x<left or bounds.end.x>right or taken.any(func(box):return box.intersects(bounds)):continue
		bevel(bounds.position+Vector2(0,2),width,28.,5,"1a1614c0")
		label(nameplate,pin,18,GOLD if item[2]>=12 else PAPER)
		taken.append(bounds)
		if taken.size()>=(2 if crowded else 5):break

func _draw():
	if not game or not game.player:return
	view=get_viewport_rect().size
	mouse=get_global_mouse_position()
	actions.clear()
	self_modulate.a=1.-smoothstep(0.,.25,game.hud_arrival) if game.state=="play" else 1.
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
		rect(Vector2.ZERO,view.x,view.y,"110f10b8")
		var title="DEPLOYING" if game.loading_action in ["deploy","hq","continue"] else "LOADING RANGE"
		banner(title,view*.5,48)
		return
	if game.state=="touch_layout":
		layout_editor()
		return
	if game.state=="departure":
		var d=game.op.departure
		rect(Vector2.ZERO,view.x,72,"100f12")
		rect(Vector2(0,view.y-72),view.x,72,"100f12")
		label(game.op.C.MAPS[game.op.s.map][0].to_upper()+"    /    "+d.Names[d.kind],Vector2(left+36,36),24,GOLD,0)
		var skip=Vector2(right-111,36)
		label("SKIP   >>",skip,22)
		actions.append([Rect2(skip-Vector2(99,34),Vector2(196,69)),"skip"])
		var dest=game.op.C.MAPS[game.op.s.route[d.route]][0].to_upper() if d.route>=0 else "HEADQUARTERS"
		label("NEXT SECTOR    /    "+dest,Vector2(view.x*.5,view.y-35),28)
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
	if not game.convoy.driving and reach>game.player.muzzle_length and game.reload_time<=0.:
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
	for s in ([] if game.convoy.driving else [-1,1]):
		for j in [-1,1]:
			var arm=Vector2(s,j)
			line(mark+arm*gap,mark+arm*(gap+6),"ff533e",3)
			if fx.hit_time>0:line(mark+arm*2,mark+arm*6,"fff6c1",3)
	if game.hurt>0 and fx.injury!=Vector2.ZERO:
		var a=view*.5+fx.injury*154
		var wing=fx.injury.orthogonal()*27
		poly([a+fx.injury*14,a-wing,a+wing],"f95336")
	if fx.caption_time>0 and game.captions and game.story.train_time<0:
		label(fx.warning,Vector2(view.x*.5,top+249),20,"ffd17c")
	draw_drops(p)
	for n in game.numbers:
		var age=.61-n[4]
		var bump=1.+.13*sin(clampf(age/.14,0.,1.)*PI)
		var pos=game.screen(n[0],1.97+.36*(1.-exp(-age*9.))+age*1.66)+Vector2(n[5],0.)
		label(n[1],pos,roundi(n[3]*bump),n[2],.5,5,smoothstep(0.,.165,n[4]))
	if game.mode!="expedition" and (game.enemies.size()<5 or game.room==7):
		for z in game.enemies:
			if game.room==7 and z.kind!=7:continue
			var a=game.screen(game.flat(z))
			var b=a.clamp(Vector2(38,60),view-Vector2(38,134))
			if a.distance_to(b)>36:
				var dir=(a-b).normalized()
				poly([b+dir*14,b+dir.orthogonal()*9,b-dir.orthogonal()*9],GOLD)
	draw_texture_rect(vignette,Rect2(Vector2.ZERO,view),false,Color(.05,.02,.02,.31))
	if game.hurt>0:draw_texture_rect(vignette,Rect2(Vector2.ZERO,view),false,Color(.87,.11,.045,game.hurt))
	route()
	if game.story_mode:sector()
	elif game.mode!="range":counter()
	lower()
	accessory_bar()
	transport()
	var pause_pos=Vector2(right-51,top+49)
	disk(pause_pos,30,Color("191516a1"))
	for s in [-1,1]:line(pause_pos+Vector2(6*s,-11),pause_pos+Vector2(6*s,11),PAPER,7)
	actions.append([Rect2(pause_pos-Vector2.ONE*45,Vector2.ONE*90),"pause"])
	if game.mobile:
		for side in 2:draw_stick(side)
	if game.touch.throwing(game):throw_prompt()
	elif game.toast>0 and not (game.story_mode and game.story.near) and not game.convoy.nearby(game):
		var base=Vector2(view.x*.5-235,bottom-238)
		rect(base+Vector2(67,4),399,71,INK)
		rect(base+Vector2(67,3),399,5,"f9b243")
		panel(base,83,82)
		part(base+Vector2(41,41),game.part_icon)
		label(game.note,base+Vector2(94,26),25,PAPER,0)
		label(game.detail,base+Vector2(94,53),19,PAPER,0)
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
	var shade=PackedColorArray([Color(tint,.12)])
	var points=unit_circle(48)
	for i in range(48):
		var a=center+points[i]*Vector2(rx,ry)
		var b=center+points[i+1]*Vector2(rx,ry)
		quad(center,a,b,center,shade)
		if armed or i%2==0:line(a,b,tint,2.)
	line(game.screen(player_pos,1.),center,Color(tint,.76),3)
	disk(center,5.,tint)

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
	label("ARROWS   /   MOVE        CROSSHAIR   /   FIRE",c+Vector2(0,41),18)
	for side in 2:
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
	disk(origin,r,stick_color("19141139"))
	arc_band(origin,r,0,TAU,48,stick_color("fff0d267"),2.5,true)
	for i in 4:
		var d=Vector2.from_angle(i*PI*.5)
		arc_band(origin,r-3.,d.angle()-.18,d.angle()+.18,6,accent,4.,true)
		if not held:
			var a=origin+d*(r-13.)
			if side==0:
				for j in [-1,1]:line(a,a-d*7.+d.orthogonal()*6.*j,accent,3.)
			else:line(a,a-d*12.,accent,3.)
	disk(cap,32.*k,stick_color("231d19ab" if held else "e8dfc43d"))
	arc_band(cap,32.*k,0,TAU,32,accent,2.3,true)
	if side:
		disk(cap,4.5*k,accent)
		for i in 4:
			var d=Vector2.from_angle(i*PI*.5)
			line(cap+d*10.*k,cap+d*21.*k,accent,3.)
	else:
		for i in 4:
			var d=Vector2.from_angle(i*PI*.5)
			poly([cap+d*22.*k,cap+d*10.*k+d.orthogonal()*6.*k,cap+d*10.*k-d.orthogonal()*6.*k],accent)

# Mark damaging fuel only. Decorative embers and wreck fires never get a warning.
func draw_heat(p):
	if game.pilot==3:return
	for fire in game.fx_field.fires:
		if p.distance_squared_to(fire[0])>64.:continue
		var c=game.screen(fire[0],game.arena.terrain.height(fire[0])+.045)
		var unit=view.y/game.camera.size
		var radius=Vector2(1.,absf(game.camera.basis.y.z))*unit*game.fx_field.FIRE_RADIUS
		for i in 12:
			var a=TAU*i/12.
			var start=c+Vector2.from_angle(a)*radius
			var end=c+Vector2.from_angle(a+.32)*radius
			line(start,end,"491712c9",5)
			line(start,end,"ffbf64",2)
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
	bevel(p+Vector2(0,4),w,54,6,"191413")
	bevel(p,w,54,6,GOLD if active else "958471")
	bevel(p+Vector2(2,2),w-4,50,5,"efc443" if active else "211e1c")
	label(text,p+Vector2(w*.5,26),22,INK if active else PAPER,.5,0)
	actions.append([Rect2(p,Vector2(w,56)),action])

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
		disk(mark,23,Color("211d1be6"))
		arc_band(mark,21,0,TAU,28,Color(GOLD),2)
		poly([mark+dir*13,mark-dir*9+dir.orthogonal()*9,mark-dir*3,mark-dir*9-dir.orthogonal()*9],GOLD)
		label(str(ceili(goal.distance_to(player)))+" m",mark+Vector2(0,-35),19)
	sector_items(data,player,x)

func sector_items(data,player,x):
	for item in data.spots:
		if item.done or item.kind in ["exit","objective"] or player.distance_to(item.pos)>5.6:continue
		if game.op.enabled:
			var spot=game.screen(item.pos,1.48)
			var color={"cache":GOLD,"weapon":GOLD,"gear":"88efff","survivor":"88efff","part":"e79aff"}.get(item.kind,LIME)
			if item.has("type"):color=game.story.Salvage.COLOR[item.type]
			disk(spot,14.+sin(game.run_time*4.)*2.,Color(color,.24))
			arc_band(spot,12.,0,TAU,24,Color(color),2.)
			var symbol={"med":"+","fuse":"A" if item.get("side",0)<0 else "B","power":"*","intel":"?","organ":"X"}.get(item.get("type",""),"+" if item.kind=="supplies" else "!")
			label(symbol,spot,22,"fff4cc")
		else:label("+" if item!=data.near else "",game.screen(item.pos,1.46),30,LIME)
	if data.near:
		var key="" if game.mobile else ("A   /   " if game.controller else OS.get_keycode_string(game.binds[5])+"   /   ")
		var verb=data.action_name()
		if game.language:verb=Locale.vi(verb)
		small(Vector2(x-178,bottom-251),356,key+verb,"interact",true)
	if data.radio_time>0:
		var w=BOLD.get_string_size(Locale.vi(data.message) if game.language else data.message,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(21*game.text_scale)).x+64
		bevel(Vector2(x-w*.5,top+112),w,46,4,"1b1816df")
		label(data.message,Vector2(x,top+134),21,PAPER)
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
			label("DRIVE",at,21,LIME)
	if fleet.nearby(game) and (not game.story_mode or not game.story.near):
		var key="" if game.mobile else ("A   /   " if game.controller else OS.get_keycode_string(game.binds[5])+"   /   ")
		var verb="EXIT CAR" if fleet.driving else "DRIVE"
		if game.language:verb=Locale.vi(verb)
		small(Vector2(x-147,bottom-251),294,key+verb,"interact",true)
	if fleet.driving:
		label("%d HP     /     %d km/h"%[maxi(0,100-fleet.wear),roundi(absf(fleet.speed)*3.6)],Vector2(x,bottom-274),23,GOLD)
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
	if game.convoy.driving:
		small(Vector2(right-204,top+23),104,"MAP" if game.op.enabled else "LOG","journal")
		return
	small(p,197,game.TOOL_NAMES[game.tool]+"  x"+str(game.tools),"tool")
	small(p+Vector2(209,0),131,"DASH" if game.dash_wait<=0 else "%.1f s"%game.dash_wait,"dash",game.dash_wait<=0)
	if not game.mobile:
		label(OS.get_keycode_string(game.binds[7]) if not game.controller else "B",p+Vector2(98,-16),18)
		label(OS.get_keycode_string(game.binds[6]) if not game.controller else "LB",p+Vector2(274,-16),18)
	small(Vector2(right-204,top+23),104,"MAP" if game.op.enabled else "LOG","journal")
	if game.mode=="range":
		small(Vector2(left+18,top+132),162,"WEAPONS","armory")
		small(Vector2(left+18,top+195),162,"GRAFT","graft")
		small(Vector2(left+18,top+258),162,"WAVE","wave")
		small(Vector2(left+18,top+318),162,"RESET","reset_range")
		small(Vector2(left+18,top+378),162,"MUTANTS","feral")
		var stats=game.fx_field.stats
		label(("%d ST    /    %d CHÍ MẠNG" if game.language else "%d DMG    /    %d CRIT")%[stats.damage,stats.crits],Vector2(left+21,top+460),18,GOLD,0)
		label(("%d PHÁT    /    %.1f ms" if game.language else "%d SHOTS    /    %.1f ms")%[stats.shots,stats.max_ms],Vector2(left+21,top+484),18,PAPER,0)
	if game.message_time>0:
		label(game.message,Vector2(view.x*.5,bottom-295),22,GOLD)
	if game.armor>0:label("ARMOR",Vector2(left+88,bottom-46),17,"ffe488",0)
	if game.combo>2 and game.run_time-game.last_kill<2.7:label("x"+str(game.combo),Vector2(left+209,top+37),31,GOLD)
	if game.reload_time>0:
		var c=game.screen(game.flat(game.player))
		arc_band(c,34,-PI*.5,TAU*(1.-game.reload_time/game.reload_duration())-PI*.5,42,Color(GOLD),4,true)
	var boss=game.current_boss
	if is_instance_valid(boss) and boss.health>0:
		var y=top+176
		var x=view.x*.5
		rect(Vector2(x-210,y),420,14,"191316")
		rect(Vector2(x-208,y+2),416*boss.health/boss.vitality,10,"c63824")
		for i in [1,2]:rect(Vector2(x-210+i*140,y),3,14,INK)
		var title=game.op.C.BOSSES[boss.get_meta("boss",2)][0].to_upper() if game.op.enabled else game.BOSSES[boss.boss_type]
		if boss.has_meta("alpha_state"):
			var a=boss.get_meta("alpha_state")
			for i in 2:
				var cx=x+(-233 if i==0 else 233)
				rect(Vector2(cx-15,y),30,14,"322627")
				rect(Vector2(cx-14,y+2),28*clampf(a.organs[i]/(boss.vitality*.125),0.,1.),10,GOLD)
			if boss.shield>0:rect(Vector2(x-208,y-5),416*minf(1.,boss.shield/260.),4,"8be6ef")
			title+="    /    "+["I","II","III"][a.phase]
			if a.cast:title+="    /    "+a.cast.to_upper()
			elif a.rest>0:title+="    /    "+("SƠ HỞ" if game.language else "EXPOSED")
		label(title,Vector2(x,y+30),21)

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
		"options":
			banner("SETTINGS",c-Vector2(0,315),53)
			var on=["OFF","ON"]
			var rows=[
				["SHAKE     "+["OFF","LIGHT","MEDIUM","HIGH"][game.shake_setting],"shake"],
				["BLOOD     "+["OFF","LOW","FULL"][game.blood],"blood"],
				["VIBRATION     "+on[int(game.vibration)],"vibrate"],
				["LEFT HAND     "+on[int(game.left_handed)],"hand"],
				["FIXED STICKS     "+on[int(game.fixed_sticks)],"fixed"],
				["STICK SIZE     "+str(roundi(game.stick_scale*100))+"%","stick_size"],
				["DEAD ZONE     "+str(roundi(game.zone_dead*100))+"%","dead"],
				[("TRỢ NGẮM     "+["TẮT","NHẸ","MẠNH"][int(game.aim_assist)] if game.language else "ASSIST     "+["OFF","LIGHT","STRONG"][int(game.aim_assist)]),"assist"],
				["DETAIL     "+("LOW" if game.reduced else "HIGH"),"quality"],
				["FPS     "+(str(game.frame_limit) if game.frame_limit else "AUTO"),"limit"],
				["SFX     "+on[int(game.setting_fx)],"effects"],
				["MUSIC     "+on[int(game.setting_music)],"music"]]
			if not game.mobile:rows.append(["FULLSCREEN","fullscreen"])
			else:rows.append(["SUBTITLES     "+on[int(game.captions)],"captions"])
			rows.append(["MORE SETTINGS","advanced"])
			for i in rows.size():
				small(c+Vector2(-393+(i%2)*399,-239+68*(i/2)),386,rows[i][0],rows[i][1],game.focus==i)
		"advanced","keys","credits":
			more_settings(c)
			return
		"parts":
			banner("RACK FULL",c-Vector2(0,282),58)
			label("REPLACE A PART WITH "+game.PARTS[game.pending_part],c-Vector2(0,166),30,GOLD)
			label(game.TRAITS[game.pending_part],c-Vector2(0,122),23)
			for i in 3:button(c+Vector2(-251,-61+i*85),502,game.PARTS[game.parts[i]]+"   x"+str(game.ranks[i]),"slot_"+str(i))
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
				small(pos,531,game.GUNS[idx]+"     /     "+str(game.DAMAGE[idx])+" DMG     "+str(game.CAPACITY[idx])+" RDS","gun_"+str(idx),game.focus==i)
				label(game.Arms.INFO[idx],pos+Vector2(266,80),21)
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
				entries=["TOP SCORE    "+str(game.best),"LONGEST CHAIN    "+str(game.high_combo),"GRAFTS FOUND    "+str(game.recovered.size())+" / 11"]
				entries.append_array(game.album)
				entries.append_array(game.achievements)
			if entries.size()==0:entries.append("Encounter enemies to record their traits.")
			for i in mini(entries.size(),30):
				var pos=c+Vector2(0,-215+i*45)
				if entries.size()>11:pos=c+Vector2(-311+(i/15)*622,-222+(i%15)*32)
				label(entries[i],pos,20 if entries.size()>11 else 24,GOLD if i%2==0 else PAPER)
			button(c+Vector2(12,274),269,"NEXT PAGE","more")
	button(c+Vector2(-287 if game.state in ["journal","armory"] else -148,273),273,"BACK","back")

func more_settings(c):
	var on=["OFF","ON"]
	var rows=[]
	if game.state=="advanced":
		banner("MORE SETTINGS",c-Vector2(0,315),52)
		rows=[["LANGUAGE   /   "+("VI" if game.language else "EN"),"lang"],["TEXT   "+str(roundi(game.text_scale*100))+"%","text_scale"],
		["CAPTIONS   "+on[int(game.captions)],"captions"],["3 FINGER PAUSE   "+on[int(game.three_pause)],"three_pause"],
		["PAD DEAD ZONE   "+str(roundi(game.pad_dead*100))+"%","pad_dead"],["BARREL SAFETY   "+on[int(game.barrel_safe)],"safe_aim"]]
		if game.mobile:
			rows.append(["STICK LAYOUT","touch_layout"])
			rows.append([("ĐỘ RÕ" if game.language else "OPACITY")+"    %d%%"%roundi(game.stick_opacity*100),"stick_opacity"])
		else:
			for i in 4:
				rows.append([("MOVE" if i<2 else "AIM")+(" X   " if i%2==0 else " Y   ")+str(int(game.stick_offset[i/2][i%2])),"shift_"+str(i)])
		rows.append(["KEY BINDINGS","keys"])
		rows.append(["CREDITS","credits"])
		if game.option_origin=="menu":
			rows.append(["PROFILE   "+str(1+game.profile)+" / 3","profile"])
			rows.append(["ARCADE SEED    "+(str(game.chosen_seed) if game.chosen_seed else "RANDOM"),"seed"])
	elif game.state=="keys":
		banner("PRESS A KEY" if game.binding>=0 else "KEY BINDINGS",c-Vector2(0,315),50)
		for i in game.KEY_NAMES.size():
			rows.append([game.KEY_NAMES[i]+"   /   "+("..." if game.binding==i else OS.get_keycode_string(game.binds[i])),"key_"+str(i)])
		rows.append(["RESET CONTROLS","defaults"])
	else:
		banner("HORDEFALL PROTOCOL",c-Vector2(0,267),55)
		for i in 6:
			label(["FLIGHT 07    /    "+str(ProjectSettings.get_setting("application/config/version")),"HORDEFALL PROTOCOL","ENGINE    /    GODOT 4.7.2","TYPE    /    BARLOW CONDENSED","Jeremy Tribby    /    SIL Open Font License","godotengine.org/license"][i],c+Vector2(0,-131+i*53),25,GOLD if i%2==0 else PAPER)
	for i in rows.size():
		small(c+Vector2(-393+(i%2)*399,-239+68*(i/2)),386,rows[i][0],rows[i][1],game.focus==i)
	button(c+Vector2(-144,273),288,"BACK","settings")


func expedition_panel():
	var ex=game.expedition
	var wave=ex.horde
	var ph=ex.Phase
	var x=view.x*.5
	var line1=game.story.District.TITLES[game.story.zone]
	if game.op.enabled:line1=game.op.C.MAPS[game.op.s.map][0].to_upper()
	var line2=ex.objective()
	var tint=GOLD
	var timer=0.
	var approaching=ex.phase in [ph.THREAT_ESCALATION,ph.EXTRACTION_WARNING,ph.EXTRACTION_PREPARATION,ph.HORDE_ASSAULT]
	if ex.phase<=ph.EXTRACTION_WARNING:
		timer=(ex.deadline if ex.available() else ex.OPEN)-ex.explored
		if ex.phase==ph.EXPLORATION:line2="FORCED EXTRACTION" if ex.available() else "RELAY OPENS"
		if ex.phase==ph.EXTRACTION_WARNING:tint="ff9268"
		if ex.available():line1+="    /    RELAY ONLINE"
	elif ex.phase==ph.EXTRACTION_PREPARATION:
		timer=ex.PREP-ex.battle
	elif ex.phase==ph.HORDE_ASSAULT:
		tint="ff9268"
		timer=maxf(0.,(ex.ALPHA if ex.surge else ex.SURGE)-ex.battle)
		line1+="    /    %d / %d"%[mini(wave.cleared,wave.QUOTA),wave.QUOTA]
		if wave.warning>0.:
			timer=wave.warning
			line2="NEW APPROACH"
		elif timer<=0.:line2="CLEAR THE HORDE"
	elif ex.rewarded:tint=LIME
	if game.op.enabled:
		game.desk.combat(self)
		if game.op.s.endless:line2="ENDLESS    /    %d    /    %ds"%[game.op.s.tier,int(game.op.s.overtime)]
		if game.op.threat.second>=0 and (ex.phase==ph.HORDE_ASSAULT or game.op.s.endless):
			waypoint(wave.entry(game.op.threat.second),wave.HEADINGS[game.op.threat.second],"ff9865")
	panel(Vector2(x-246,top+11),492,90,8)
	label(line1,Vector2(x,top+34),18,tint)
	if timer>0.:line2+="    /    %d s"%ceili(timer)
	label(line2,Vector2(x,top+66),29,PAPER)
	if ex.phase==ph.HORDE_ASSAULT:rect(Vector2(x-229,top+89),458*minf(1.,float(wave.cleared)/wave.QUOTA),6,tint)
	if ex.available() or ex.rewarded:
		var goal=ex.evac.destination(game)
		if game.flat(game.player).distance_to(goal)>ex.RANGE:
			waypoint(goal,"RELAY" if goal==Vector2.ZERO else "FIELD EVAC",GOLD)
	elif ex.evac.kind and not ex.evac.s.settled:
		var e=ex.evac
		waypoint(e.s.pos,e.NAMES[e.kind],"fdc254",true)
		label("%s    /    %d%%    /    %d HP"%[e.NAMES[e.kind],int(e.s.work*100),int(e.s.hp)],Vector2(x,top+(243 if ex.phase==ph.BOSS_ENCOUNTER else 182)),22,GOLD)
	if wave.lane>=0 and ((approaching and (wave.issued<wave.TOTAL or wave.cleared>=wave.QUOTA)) or game.op.s.endless):
		waypoint(wave.entry(wave.lane),wave.HEADINGS[wave.lane],"ff7750")
	elif ex.phase==ph.BOSS_ENCOUNTER:
		waypoint(game.flat(game.current_boss),"ALPHA","ff7750",true)
	elif ex.phase==ph.HORDE_ASSAULT and wave.issued>=wave.TOTAL and wave.cleared<wave.QUOTA:
		for z in game.enemies:
			if z.has_meta("assault"):
				waypoint(game.flat(z),"","ff7750",true)
				break

func waypoint(goal,title,tint,offscreen=false):
	var at=game.screen(goal,1.36)
	var lower_bound=bottom-200
	if at.x>right-370:lower_bound=bottom-261
	elif at.x>view.x*.5-220 and at.x<view.x*.5+220:lower_bound=bottom-294
	var edge=at.clamp(Vector2(left+94,top+235 if is_instance_valid(game.current_boss) else top+206),Vector2(right-94,lower_bound))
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
	disk(mark,23,Color("211d1be6"))
	arc_band(mark,21,0,TAU,28,Color(tint),2)
	poly([mark+dir*13,mark-dir*9+dir.orthogonal()*9,mark-dir*3,mark-dir*9-dir.orthogonal()*9],tint)
	label(title,mark+Vector2(0,-36),19,tint)
