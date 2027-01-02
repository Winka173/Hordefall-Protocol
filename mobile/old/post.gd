extends RefCounted
# Pieces shared by every menu. Flat and quiet: one dark panel, thin edges,
# plain words. Yellow paint marks the one thing to press.
const Gallery=preload("res://old/art/gallery.gd")
const Wild=preload("res://old/sector_wild.gd")
const PEN="fff4df"
const FADED="c9bda3"
const RED="ff9073"
const GREEN="b9ea62"
const QUIET="c9bda3"
const DIM="a89c88"

static func w(h,en,vi):
	return vi if h.game.language==1 else en

# Keyboard and controller see where they are. A finger needs no marker.
static func focused(h):
	return h.game.focus==h.actions.size() and (h.game.controller or not h.game.mobile or h.motion.keyed)

static func panel(h,c,w=1132.,high=655.):
	var p=c-Vector2(w,high)*.5
	h.bevel(p,w,high,7,"5a5442")
	h.bevel(p+Vector2(1.5,1.5),w-3,high-3,6,"1c1b17")

# A quiet field that groups what belongs together.
static func paper(h,p,w,high,_clip=true,tint="26241e"):
	h.bevel(p,w,high,5,"26241e" if tint=="dccfab" else tint)

static func wood(h,p,w,high,_rows=3):
	h.bevel(p,w,high,5,"26241e")

static func bracket(h,p,w,high):
	for i in 2:
		var g=5.-i*1.5
		var tint=["0d0b0b","fff4df"][i]
		var t=[6.,3.][i]
		h.line(p+Vector2(-g,-g),p+Vector2(w+g,-g),tint,t)
		h.line(p+Vector2(-g,high+g),p+Vector2(w+g,high+g),tint,t)
		h.line(p+Vector2(-g,-g),p+Vector2(-g,high+g),tint,t)
		h.line(p+Vector2(w+g,-g),p+Vector2(w+g,high+g),tint,t)

# The surface of a button. Only the yellow one shows wear.
static func plate(h,p,w,high,main=false,on=false,near=false):
	if main:
		h.bevel(p,w,high,6,"8a6516")
		h.skin(p+Vector2(1.5,1.5),w-3,high-3,5,"f0bb3c",h.Worn.PAINT)
		for k in [[5.,.5],[9.,.75],[13.,.92]]:h.bevel(p+Vector2(k[0]*1.4,k[0]*.7),w-k[0]*2.8,high-k[0]*1.4,5,Color("eeb735",k[1]))
		return
	h.bevel(p,w,high,6,"b3cd62" if on else ("8d8669" if near else "565140"))
	h.bevel(p+Vector2(1.5,1.5),w-3,high-3,5,"454d28" if on else ("3a372d" if near else "2d2b24"))

# Returns the colour for words on it.
static func slab(h,p,w,high,action,main=false,on=false,off=false):
	var area=Rect2(p,Vector2(w,high))
	plate(h,p,w,high,main,on,area.has_point(h.mouse) and not h.game.mobile)
	# Under the finger it goes dark for a moment.
	if h.motion.down(area):h.bevel(p+Vector2(1.5,1.5),w-3,high-3,5,Color(.03,.025,.02,.5))
	if focused(h):bracket(h,p,w,high)
	h.actions.append([area,action])
	return h.INK if main else (DIM if off else PEN)

static func key(h,p,w,text,action,main=false,high=54,sz=23,on=false):
	var tint=slab(h,p,w,high,action,main,on)
	var room=w-24
	var shift=0.
	if on:
		tick(h,p+Vector2(24,high*.5-1),h.LIME)
		room-=40
		shift=12.
	h.fit(h.caps(text),p+Vector2(w*.5+shift,high*.5-1),room,sz,tint,.5,0)

static func tick(h,p,tint,k=1.):
	h.line(p+Vector2(-7,0)*k,p+Vector2(-2,6)*k,tint,3.6*k)
	h.line(p+Vector2(-3,6)*k,p+Vector2(8,-7)*k,tint,3.6*k)

static func chevron(h,p,tint,way=1.,k=1.):
	h.line(p+Vector2(-4*way,-8)*k,p+Vector2(4*way,.6)*k,tint,3.4*k)
	h.line(p+Vector2(-4*way,8)*k,p+Vector2(4*way,-.6)*k,tint,3.4*k)

static func back(h,c,text="BACK",action="return",w=170):
	key(h,c+Vector2(-526,248),w,text,action,false,58)

static func header(h,c,title,edge=566,sz=42):
	h.fit(h.caps(title),c+Vector2(-edge+42,-281),edge*1.2,sz,PEN,0,0)
	return c.x

static func icon(h,p,kind,k=1.):
	match kind:
		"scrap":
			h.bevel(p+Vector2(-10,-10)*k,20*k,20*k,4*k,"b87159")
			h.arc_band(p,5.2*k,0,TAU,13,Color("f0c79c"),1.8*k)
		"credit":
			h.disk(p,10*k,Color("e5b93c"))
			h.disk(p,7*k,Color("a67c1b"))
			h.poly([p+Vector2(0,-5)*k,p+Vector2(5,0)*k,p+Vector2(0,5)*k,p+Vector2(-5,0)*k],"ffe89a")
		"sample":
			h.bevel(p+Vector2(-6,-11)*k,12*k,23*k,4*k,"d9e2dc")
			h.bevel(p+Vector2(-4,-3)*k,8*k,13*k,3*k,"63a92c")
			h.rect(p+Vector2(-7,-12)*k,14*k,5*k,"8d8673")
		"health":
			h.rect(p+Vector2(-3.4,-10)*k,6.8*k,20*k,"e8604a")
			h.rect(p+Vector2(-10,-3.4)*k,20*k,6.8*k,"e8604a")
		"danger":
			h.poly([p+Vector2(0,-11)*k,p+Vector2(12,10)*k,p+Vector2(-12,10)*k],"f3a02f")
			h.rect(p+Vector2(-1.6,-4)*k,3.2*k,7*k,"1c1b17")
			h.rect(p+Vector2(-1.6,4.8)*k,3.2*k,3*k,"1c1b17")
		"skull":
			h.disk(p-Vector2(0,2)*k,9*k,Color(PEN))
			h.rect(p+Vector2(-5,3)*k,10*k,7*k,PEN)
			for s in [-1,1]:h.disk(p+Vector2(3.8*s,-1)*k,2.6*k,Color("1c1b17"))
		"clock":
			h.disk(p,10*k,Color(PEN))
			h.disk(p,7.6*k,Color("1c1b17"))
			h.line(p,p+Vector2(0,-5)*k,PEN,2*k)
			h.line(p,p+Vector2(4,1)*k,PEN,2*k)
		"ally":
			h.disk(p-Vector2(0,5)*k,4.6*k,Color(PEN))
			h.bevel(p+Vector2(-9,1)*k,18*k,9*k,4*k,PEN)
		"lock":
			h.arc_band(p-Vector2(0,3)*k,5*k,PI,TAU,9,Color("c9bda3"),2.6*k)
			h.bevel(p+Vector2(-8,-3)*k,16*k,12*k,2*k,"c9bda3")
			h.rect(p+Vector2(-1.4,0)*k,2.8*k,5*k,"1c1b17")
		"plus":
			h.rect(p+Vector2(-2,-9)*k,4*k,18*k,"c0fb45")
			h.rect(p+Vector2(-9,-2)*k,18*k,4*k,"c0fb45")
		"gun":
			h.rect(p+Vector2(-10,-5)*k,20*k,5.4*k,PEN)
			h.poly([p+Vector2(-8,0)*k,p+Vector2(-2,0)*k,p+Vector2(-4,9)*k,p+Vector2(-9.6,9)*k],PEN)

# A price. Right edge at p. Without enough of it the number turns red and says
# how much is missing by staying outside the yellow frame.
static func chip(h,p,amount,kind="scrap",have=INF,sz=23):
	var text=str(amount)
	var wide=h.text_width(text,sz)+48
	var at=p-Vector2(wide,17)
	var able=have>=amount
	if able:
		h.bevel(at,wide,34,5,"c79a35")
		h.bevel(at+Vector2(1.5,1.5),wide-3,31,4,"3a321c")
	icon(h,at+Vector2(18,17),kind,.82)
	h.label(text,at+Vector2(wide-11,17),sz,h.GOLD if able else RED,1,0)
	return wide

static func pips(h,p,n,total,tint="ffe85c",edge=13.,gap=5.):
	for i in total:
		var at=p+Vector2(i*(edge+gap),-edge*.5)
		h.rect(at,edge,edge,tint if i<n else "6b6553")
		if i>=n:h.rect(at+Vector2(2,2),edge-4,edge-4,"1c1b17")

# Money, top right, in plain numbers.
static func purse(h,c,rows,edge=522,y=-281):
	var x=c.x+edge
	for i in range(rows.size()-1,-1,-1):
		var text=str(rows[i][1])
		h.label(text,Vector2(x,c.y+y),26,PEN,1,0)
		x-=h.text_width(text,26)+20
		icon(h,Vector2(x,c.y+y),rows[i][0],1.05)
		x-=34
	return x

static func scene(h,id,p,size):
	var far=id>=Wild.FIRST
	var tex=Gallery.texture("far" if far else "sector",id-Wild.FIRST if far else id)
	if not tex:return
	var i=id-Wild.FIRST if far else id
	var stride=tex.get_size()/4.
	var span=stride*.96
	var high=span.x*size.y/size.x
	var from=stride*Vector2(i%4,(i/4)%4)+stride*.02+Vector2(0,(span.y-high)*.45)
	h.draw_texture_rect_region(tex,Rect2(p,size),Rect2(from,Vector2(span.x,high)))

static func photo(h,p,size,series,index,_turn=0.,_held=""):
	h.rect(p,size.x,size.y,"565140")
	if series=="scene":scene(h,index,p+Vector2(1.5,1.5),size-Vector2(3,3))
	else:Gallery.tile(h,series,index,p+Vector2(1.5,1.5),size-Vector2(3,3))

static func gun(h,p,w,high,index,k=1.):
	h.rect(p,w,high,"141311")
	h.weapon_art(p+Vector2(w,high)*.5,index,k)

# Name on the left, value on the right.
static func entry(h,p,w,name,value,tint=PEN,sz=22,mark=""):
	var x=0.
	if mark:
		icon(h,p+Vector2(11,0),mark,.9)
		x=34.
	var used=minf(h.text_width(value,sz),w*.62)
	h.fit(name,p+Vector2(x,0),w-x-used-14,20,FADED,0,0)
	h.fit(value,p+Vector2(w,0),w*.62,sz,tint,1,0)

# A number over its word.
static func tag(h,p,w,value,name,tint=PEN):
	h.fit(value,p+Vector2(w*.5,18),w-8,27,tint,.5,0)
	h.fit(name,p+Vector2(w*.5,43),w-4,18,FADED,.5,0)

static func lever(h,p,on):
	h.bevel(p+Vector2(-29,-14),58,28,13,"8fb03f" if on else "6b6553")
	h.bevel(p+Vector2(-27,-12),54,24,11,"4d6a1f" if on else "1c1b17")
	h.disk(p+Vector2(15 if on else -15,0),9.5,Color(PEN if on else "a89c88"))

static func gauge(h,p,w,value,tint="ffe85c",high=8.):
	h.rect(p,w,high,"4b4638")
	if value>0.:h.rect(p,w*clampf(value,0.,1.),high,tint)

# Several lines of text in a column. Returns how many were used.
static func words(h,text,p,w,sz=20,tint=PEN,limit=3,anchor=0.,pitch=0.):
	var full=h.Locale.vi(text) if h.game.language==1 else str(text)
	var lines=[""]
	for word in full.split(" "):
		var next=(lines[-1]+" "+word).strip_edges()
		if lines[-1] and h.text_width(next,sz)>w and lines.size()<limit:lines.append(word)
		else:lines[-1]=next
	if pitch<=0.:pitch=h.text_size(sz)*1.28
	for i in lines.size():h.fit(lines[i],p+Vector2(0,i*pitch),w,sz,tint,anchor,0)
	return lines.size()

# A plate with a small name above its value, and an arrow.
static func field(h,p,w,high,name,value,action,mark="",on=false,more=true,note=""):
	var tint=slab(h,p,w,high,action,false,on)
	var x=20.
	if mark:
		icon(h,p+Vector2(32,high*.5-1),mark,1.2)
		x=60.
	var room=w-x-(38. if more else 16.)
	if more:chevron(h,p+Vector2(w-22,high*.5-1),FADED,1.,.9)
	var big=1.2 if high>90 else 1.
	if not name:
		h.fit(h.caps(value),p+Vector2(x,high*.5-1),room,24*big,tint,0,0)
		return
	var top=high*.5-(15. if not note else 27.)*big
	h.fit(name,p+Vector2(x,top),room,18*big,FADED,0,0)
	h.fit(h.caps(value),p+Vector2(x,top+27.*big),room,24*big,tint,0,0)
	if note:h.fit(note,p+Vector2(x,top+53.*big),room,18*big,FADED,0,0)

# Picture, name, rank squares, price. A price below zero: nothing to buy.
static func gear(h,p,w,high,index,name,state,_note,n,total,cost,have,action,series="items",on=false):
	var tint=slab(h,p,w,high,action,false,on)
	var edge=high-14.
	Gallery.tile(h,series,index,p+Vector2(7,7),Vector2.ONE*edge)
	var x=edge+24.
	var side=14.
	if cost>=0:side+=chip(h,p+Vector2(w-12,high*.5-1),cost,"scrap",have)
	elif state:
		h.fit(state,p+Vector2(w-18,high*.5-1),190,19,FADED,1,0)
		side+=minf(h.text_width(state,19),190.)
	elif total and n>=total:
		tick(h,p+Vector2(w-32,high*.5-1),h.LIME)
		side+=40.
	var wide=total*18.
	if total:pips(h,p+Vector2(w-146.-wide,high*.5-1),n,total)
	h.fit(h.caps(name),p+Vector2(x,high*.5-1),(w-146.-wide if total else w-side)-x-12,23,tint,0,0)

# What the chosen thing does, and the button that gets it.
static func detail(h,p,w,high,title,text,button="",action="",able=true,cost=-1,have=INF,kind="scrap"):
	paper(h,p,w,high)
	words(h,h.caps(title),p+Vector2(24,42),w-48,30,PEN,2)
	words(h,text,p+Vector2(24,116),w-48,24,FADED,5)
	if not button:return
	var at=p+Vector2(20,high-92)
	var tint=slab(h,at,w-40,72,action,able,false,not able)
	if cost>=0:
		var text_w=h.text_width(str(cost),28)
		h.label(cost,at+Vector2(w-62,35),28,tint,1,0)
		icon(h,at+Vector2(w-82-text_w,35),kind,1.1)
		h.fit(h.caps(button),at+Vector2(24,35),w-160-text_w,28,tint,0,0)
	else:h.fit(h.caps(button),at+Vector2((w-40)*.5,35),w-80,28,tint,.5,0)

# A setting: its name, then a lever, a slider or the chosen word.
static func option(h,p,w,text,action,high=62):
	var cut=text.rfind("   ")
	if cut<0:
		var ink=slab(h,p,w,high,action)
		h.fit(h.caps(text),p+Vector2(22,high*.5-1),w-70,23,ink,0,0)
		chevron(h,p+Vector2(w-24,high*.5-1),FADED,1.,.9)
		return
	var value=text.substr(cut).strip_edges().trim_prefix("/").strip_edges()
	var name=text.left(cut).strip_edges().trim_suffix("/").strip_edges()
	var tint=slab(h,p,w,high,action)
	var at=p+Vector2(w-20,high*.5-1)
	var used=0.
	if value in ["ON","OFF"]:
		lever(h,at-Vector2(30,0),value=="ON")
		used=90.
	elif value.ends_with("%"):
		var n=clampf(int(value)/200.,0.,1.) if int(value)>100 or "TEXT" in name or "SIZE" in name else int(value)/100.
		h.rect(at-Vector2(190,3),120,6,"5f5a48")
		h.rect(at-Vector2(190,3),120*n,6,"f0bb3c")
		h.disk(at+Vector2(-190+120*n,0),9,Color(PEN))
		h.fit(value,at,62,21,PEN,1,0)
		used=212.
	else:
		h.fit(value,at,w*.5,22,h.GOLD,1,0)
		used=minf(h.text_width(value,22),w*.5)
	h.fit(h.caps(name),p+Vector2(22,high*.5-1),w-60-used,22,tint,0,0)

static func pager(h,p,page,pages,w=230):
	for i in 2:
		var at=p+Vector2(i*(w-66),0)
		slab(h,at,66,58,["prevpage","nextpage"][i])
		chevron(h,at+Vector2(33,28),PEN,i*2-1,1.2)
	h.fit("%d / %d"%[page+1,pages],p+Vector2(w*.5,28),w-140,21,FADED,.5,0)
