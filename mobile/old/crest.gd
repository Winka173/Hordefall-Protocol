extends RefCounted
# The two sides of every class as a picture and a colour. The same sign stands
# on the cards that speak for a side, on the skill button and in the bag. The
# left side is round and amber, the right one a diamond in teal, so the shape
# alone is enough for eyes that do not tell the colours apart.
const Bag=preload("res://old/post_bag.gd")
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const TINT=["ffb43c","4fd6c4"]
const DIM="7d745c"
const SIGN=[["gun","eye"],["shield","rocket"],["swarm","heavy"],["crew","rain"],["shield","burst"],["drop","claw"],["lance","blade"],["rain","burst"],
	["shield","cross"],["drop","dash"],["swarm","crown"],["drop","bolt"],["crew","blade"],["bolt","shield"],["gem","turret"],["clover","dice"]]

static func name(h,job,which):return h.caps(C.CLASSES[job].branch[which])

static func badge(h,p,r,job,which,on=true):
	var tint=TINT[which] if on else DIM
	if which==0:
		h.disk(p,r,Color(tint))
		h.disk(p,r-2.5,Color("16140f"))
	else:
		var k=r*1.22
		for e in [[k,tint],[k-3.4,"16140f"]]:h.poly([p+Vector2(0,-e[0]),p+Vector2(e[0],0),p+Vector2(0,e[0]),p+Vector2(-e[0],0)],e[1])
	draw(h,SIGN[job][which],p,r*(.56 if which==0 else .5),tint)

# How far each side has come: sign, name and one pip for every card.
static func scale(h,p,w,b,which):
	var n=b.Identity.tally(b)
	var on=n[0]+n[1]>0 and b.Identity.side(b)==which
	var s=1. if which==0 else -1.
	badge(h,p+Vector2(s*24,0),21.,b.job,which,on)
	h.fit(name(h,b.job,which),p+Vector2(s*56,-10),w-56,21,TINT[which] if on else Post.FADED,float(which),0)
	for i in maxi(1,n[which]):
		var at=p+Vector2(s*(56+i*16)-(10. if which else 0.),7)
		h.rect(at,10,10,"565140" if i>=n[which] else (TINT[which] if on else DIM))

static func draw(h,kind,p,k,tint):
	var dark="16140f"
	match kind:
		"gun":
			h.rect(p+Vector2(-k,-k*.5),k*2.,k*.55,tint)
			h.poly([p+Vector2(-k*.8,0),p+Vector2(-k*.15,0),p+Vector2(-k*.4,k*.95),p+Vector2(-k*.98,k*.95)],tint)
		"eye":
			h.arc_band(p,k*.72,0.,TAU,20,Color(tint),k*.26)
			for i in 4:
				var a=Vector2.from_angle(i*PI*.5)
				h.line(p+a*k*.55,p+a*k*1.15,tint,k*.26)
			h.disk(p,k*.18,Color(tint))
		"shield":h.poly([p+Vector2(-k*.82,-k*.8),p+Vector2(0,-k),p+Vector2(k*.82,-k*.8),p+Vector2(k*.7,k*.25),p+Vector2(0,k*1.05),p+Vector2(-k*.7,k*.25)],tint)
		"rocket":
			h.poly([p+Vector2(0,-k*1.1),p+Vector2(k*.36,-k*.45),p+Vector2(k*.36,k*.6),p+Vector2(-k*.36,k*.6),p+Vector2(-k*.36,-k*.45)],tint)
			for s in [-1,1]:h.poly([p+Vector2(s*k*.36,0),p+Vector2(s*k*.85,k*.95),p+Vector2(s*k*.36,k*.6)],tint)
		"swarm":for i in 5:h.disk(p+(Vector2.ZERO if i==4 else Vector2.from_angle(i*PI*.5+PI*.25)*k*.82),k*.31,Color(tint))
		"heavy":
			for i in 4:h.line(p,p+Vector2.from_angle(i*PI*.5+PI*.25)*k*1.1,tint,k*.3)
			h.disk(p,k*.68,Color(tint))
			h.disk(p,k*.24,Color(dark))
		"crew":
			for s in [-1,1]:
				h.disk(p+Vector2(s*k*.5,-k*.45),k*.36,Color(tint))
				h.bevel(p+Vector2(s*k*.5-k*.44,0),k*.88,k*.85,k*.25,tint)
		"rain":
			for i in 3:
				var q=p+Vector2((i-1)*k*.72,(i%2)*k*.4-k*.2)
				h.poly([q+Vector2(0,k*.75),q+Vector2(-k*.28,k*.15),q+Vector2(-k*.2,-k*.7),q+Vector2(k*.2,-k*.7),q+Vector2(k*.28,k*.15)],tint)
		"burst":Bag.form(h,p,3,k,tint)
		"lance":Bag.form(h,p,2,k,tint)
		"drop":
			h.disk(p+Vector2(0,k*.3),k*.66,Color(tint))
			h.poly([p+Vector2(0,-k),p+Vector2(k*.58,k*.06),p+Vector2(-k*.58,k*.06)],tint)
		"bolt":Bag.element(h,p,1,k,tint)
		"claw":for i in 3:h.poly([p+Vector2((i-1)*k*.62+k*.3,-k),p+Vector2((i-1)*k*.62+k*.12,k*.2),p+Vector2((i-1)*k*.62-k*.3,k),p+Vector2((i-1)*k*.62-k*.16,-k*.1)],tint)
		"blade":
			h.poly([p+Vector2(k*.95,-k*.95),p+Vector2(k*.55,-k*.05),p+Vector2(-k*.25,k*.6),p+Vector2(-k*.6,k*.25),p+Vector2(k*.05,-k*.55)],tint)
			h.line(p+Vector2(-k*.75,-k*.02),p+Vector2(k*.02,k*.75),tint,k*.24)
			h.line(p+Vector2(-k*.4,k*.4),p+Vector2(-k*.95,k*.95),tint,k*.3)
		"cross":
			h.rect(p+Vector2(-k*.3,-k*.9),k*.6,k*1.8,tint)
			h.rect(p+Vector2(-k*.9,-k*.3),k*1.8,k*.6,tint)
		"dash":h.glyph("dash",p,k,tint)
		"crown":
			for i in 3:h.poly([p+Vector2((i-1)*k*.72,-k*(.95 if i==1 else .65)),p+Vector2((i-1)*k*.72+k*.42,k*.3),p+Vector2((i-1)*k*.72-k*.42,k*.3)],tint)
			h.rect(p+Vector2(-k,k*.2),k*2.,k*.55,tint)
		"gem":
			h.poly([p+Vector2(-k*.6,-k*.75),p+Vector2(k*.6,-k*.75),p+Vector2(k,-k*.2),p+Vector2(0,k*.95),p+Vector2(-k,-k*.2)],tint)
			h.line(p+Vector2(-k*.8,-k*.2),p+Vector2(k*.8,-k*.2),dark,k*.13)
		"turret":
			h.rect(p+Vector2(-k*.45,-k*.6),k*.95,k*.62,tint)
			h.rect(p+Vector2(k*.3,-k*.48),k*.85,k*.26,tint)
			for x in [-.6,0.,.6]:h.line(p+Vector2(0,k*.05),p+Vector2(k*x,k*.95),tint,k*.22)
		"clover":
			for i in 4:h.disk(p+Vector2.from_angle(i*PI*.5+PI*.25)*k*.52-Vector2(0,k*.15),k*.42,Color(tint))
			h.line(p,p+Vector2(k*.25,k),tint,k*.2)
		"dice":
			h.bevel(p-Vector2.ONE*k*.8,k*1.6,k*1.6,k*.3,tint)
			for q in [Vector2(-.4,-.4),Vector2.ZERO,Vector2(.4,.4)]:h.disk(p+q*k,k*.19,Color(dark))
