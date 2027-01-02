extends RefCounted
# Meshes for the building modules and hidden rooms in annex.gd. Every builder
# draws in the frame of its house or room: +X right, +Z towards the entrance.
const Geo=preload("res://old/geometry.gd")
const Rooms=preload("res://old/rooms.gd")
const WOOD="80593a"
const PLANK="a77e57"
const DARK="342f2b"
const STEEL="5f6260"
const TIN="938469"
const RUST="84492f"
const PALE="cdbf9f"
const CONCRETE="8b867a"
const GLOW="ffd98a"

static func corrugated(g,from,to,y,h,tint,step=.31):
	# A sheet between two floor points with a rib every `step`.
	var run=to-from
	var yaw=atan2(-run.z,run.x)
	var n=maxi(1,roundi(run.length()/step))
	g.box((from+to)*.5+Vector3(0,y+h*.5,0),Vector3(run.length(),h,.1),tint,Vector3(0,yaw,0))
	for i in n+1:g.box(from.lerp(to,float(i)/n)+Vector3(0,y+h*.5,0),Vector3(.06,h,.16),Color(tint).darkened(.2),Vector3(0,yaw,0))

static func planks(g,from,to,y,h,tint,step=.24):
	var run=to-from
	var yaw=atan2(-run.z,run.x)
	var n=maxi(1,roundi(h/step))
	for i in n:g.box((from+to)*.5+Vector3(0,y+(i+.5)*h/n,0),Vector3(run.length(),h/n-.018,.13),Color(tint).darkened(.03+.07*absf(sin(i*2.3+from.x))),Vector3(0,yaw,0))

# Lean-to roof falling from the house wall to the outer edge along local X.
static func lean(r,cx,cz,w,d,s,low,tint):
	var tilt=Vector3(0,0,-s*.16)
	r.box(Vector3(cx,low+.19,cz),Vector3(w+.36,.13,d+.4),tint,tilt)
	for i in 10:r.box(Vector3(cx,low+.28,cz+(i-4.5)*d/9.),Vector3(w+.36,.07,.08),Color(tint).darkened(.18),tilt)
	r.box(Vector3(cx+s*w*.5,low-.02,cz),Vector3(.12,.2,d+.44),DARK)
	for i in 5:r.box(Vector3(cx+w*.36*sin(i*2.4),low+.27-s*.16*w*.36*sin(i*2.4),cz+d*.4*cos(i*3.1)),Vector3(.5,.03,.24),RUST,tilt+Vector3(0,i,0))

static func tyre(g,p,r=.4):
	g.solid(p,Vector3(r*2.,.26,r*2.),"302e2f",.96,Vector3.ZERO,12)
	g.solid(p+Vector3.UP*.135,Vector3(r*1.1,.03,r*1.1),"17181a",1.,Vector3.ZERO,10)

static func lantern(g,p):
	g.solid(p+Vector3.UP*.04,Vector3(.24,.08,.24),DARK)
	g.solid(p+Vector3.UP*.19,Vector3(.17,.22,.17),GLOW,.9)
	g.solid(p+Vector3.UP*.33,Vector3(.23,.08,.23),DARK,.5)
	for s in [-1,1]:g.rod(p+Vector3(.1*s,.33,0),p+Vector3(0,.5,0),.012,STEEL,1.,4)

static func chest(g,p,tint):
	g.solid(p+Vector3(0,.29,0),Vector3(1.12,.54,.68),tint)
	g.box(p+Vector3(0,.6,0),Vector3(1.16,.12,.71),Color(tint).lightened(.12))
	for s in [-1,1]:
		g.box(p+Vector3(.38*s,.33,0),Vector3(.07,.62,.74),DARK)
		g.box(p+Vector3(.38*s,.47,.37),Vector3(.13,.17,.05),PALE)

# ---- garage -----------------------------------------------------------------
static func garage(g,low,high,roof,s,cx,cz,w,d,tint):
	var x0=cx-w*.5
	var x1=cx+w*.5
	var outer=x1 if s>0 else x0
	var zf=cz+d*.5
	var zb=cz-d*.5
	g.box(Vector3(cx,.035,cz),Vector3(w,.07,d),"77736a")
	for i in 3:g.box(Vector3(cx,.075,cz+(i-1)*d*.32),Vector3(w-.2,.012,.03),"5c5850")
	g.box(Vector3(cx,.03,zf+.7),Vector3(w-.5,.05,1.4),"8a8478",Vector3(.03,0,0))
	for k in 5:g.solid(Vector3(cx+.5*sin(k*2.4),.083,cz+.7*cos(k*2.4)),Vector3(.8,.012,.6),"3c3834",.7,Vector3(0,k,0),7)
	var a=Vector3(outer-s*.05,0,zf)
	var b=Vector3(outer-s*.05,0,zb)
	corrugated(low,a,b,0.,.52,tint)
	corrugated(low,Vector3(x0,0,zb+.05),Vector3(x1,0,zb+.05),0.,.52,tint)
	corrugated(high,a,b,.52,1.98,tint)
	# Its own lining on the house side, or the shed would open up whenever the
	# walls of the house step aside.
	var lining=cx-s*(w*.5-.03)
	low.box(Vector3(lining,.26,cz),Vector3(.06,.52,d),"6c5f4e")
	high.box(Vector3(lining,1.5,cz),Vector3(.06,1.98,d),"6c5f4e")
	corrugated(high,Vector3(x0,0,zb+.05),Vector3(x1,0,zb+.05),.52,1.98,tint)
	for k in [x0+.15,x1-.15]:
		low.box(Vector3(k,.26,zf-.06),Vector3(.32,.52,.26),CONCRETE)
		high.box(Vector3(k,1.5,zf-.06),Vector3(.3,1.98,.24),"6c5f4e")
	high.box(Vector3(cx,2.42,zf-.02),Vector3(w,.34,.3),"5e5345")
	for i in 7:high.box(Vector3(cx+(i-3)*w*.14,2.42,zf+.14),Vector3(.16,.27,.03),"d39c3e" if i%2 else DARK,Vector3(0,0,-.5))
	high.rod(Vector3(x0+.3,2.16,zf-.1),Vector3(x1-.3,2.16,zf-.1),.13,STEEL,1.,9)
	# Barred window and downpipe on the outer side.
	high.box(Vector3(outer+s*.02,1.62,cz-.4),Vector3(.12,.82,1.2),"2b3436")
	for i in 4:high.rod(Vector3(outer+s*.1,1.2,cz-.85+.3*i),Vector3(outer+s*.1,2.04,cz-.85+.3*i),.024,STEEL,1.,4)
	high.rod(Vector3(outer+s*.12,.2,zb+.3),Vector3(outer+s*.12,2.4,zb+.3),.06,STEEL)
	lean(roof,cx,cz,w,d,s,2.5,tint)
	# Bench along the back wall, tyres and a hoist along the outer side.
	var old=g.frame
	g.frame=old*Transform3D(Basis.IDENTITY,Vector3(cx-s*.32,0,zb+.62))
	Rooms.fit(g,"vice",15)
	g.frame=old
	g.box(Vector3(cx-s*.2,1.7,zb+.16),Vector3(2.,.9,.05),"6f563d")
	for i in 6:g.box(Vector3(cx-s*.2+(i-2.5)*.3,1.72,zb+.2),Vector3(.07,.5-.05*(i%3),.04),[STEEL,RUST,PALE][i%3],Vector3(0,0,.2*sin(i*2.)))
	for j in 4:tyre(g,Vector3(outer-s*.55,.14+.27*j,zb+1.72+.03*(j%2)))
	for j in 2:tyre(g,Vector3(outer-s*.55,.14+.27*j,zb+2.62))
	g.solid(Vector3(cx-s*w*.34,.33,cz+d*.24),Vector3(.44,.66,.34),"a93f2c")
	g.box(Vector3(cx-s*w*.34,.72,cz+d*.24),Vector3(.18,.1,.09),DARK)

static func shutter(g,w):
	# Origin sits at the drum so that rolling up is a scale towards the lintel.
	for i in 9:
		g.box(Vector3(0,-.12-.235*i,0),Vector3(w,.225,.1),["7f8480","747a77","868a82"][i%3],Vector3(.1,0,0))
		g.box(Vector3(0,-.225-.235*i,.05),Vector3(w,.025,.05),"4e5351")
	g.box(Vector3(0,-2.1,.05),Vector3(w,.1,.16),DARK)
	g.box(Vector3(0,-1.75,.1),Vector3(.44,.07,.08),"d39c3e")
	for i in 4:g.box(Vector3((i-1.5)*w*.2,-1.2+.2*sin(i*2.),.065),Vector3(.3,.34,.012),RUST,Vector3(0,0,i))

# ---- greenhouse ---------------------------------------------------------------
static func greenhouse(g,low,high,glass,s,cx,cz,w,d,tint):
	var x0=cx-w*.5
	var x1=cx+w*.5
	var outer=x1 if s>0 else x0
	var inner=x0 if s>0 else x1
	var zf=cz+d*.5
	var zb=cz-d*.5
	g.box(Vector3(cx,.03,cz),Vector3(w,.06,d),"5b4a37")
	for j in 5:g.box(Vector3(cx-s*.35,.07,zb+.5+j*d*.2),Vector3(1.3,.04,d*.17),"9d8a6b",Vector3(0,.04*sin(j*2.),0))
	planks(low,Vector3(outer-s*.06,0,zb),Vector3(outer-s*.06,0,zf),0.,.5,"8b5b43")
	planks(low,Vector3(x0,0,zb+.06),Vector3(x1,0,zb+.06),0.,.5,"8b5b43")
	for k in [[x0,x0+.62],[x1-.62,x1]]:planks(low,Vector3(k[0],0,zf-.06),Vector3(k[1],0,zf-.06),0.,.5,"8b5b43")
	# White painted frame, glazing bars and a pitched ridge.
	var ridge=3.
	for i in 6:
		var z=lerpf(zb+.05,zf-.05,i/5.)
		high.rod(Vector3(outer-s*.05,.5,z),Vector3(outer-s*.05,2.1,z),.045,PALE,1.,4)
		high.rod(Vector3(outer-s*.05,2.1,z),Vector3(inner+s*.1,ridge,z),.045,PALE,1.,4)
		if i<5 and i%2==0:high.rod(Vector3(outer-s*.05,.55,z),Vector3(outer-s*.05,2.05,lerpf(zb,zf,(i+1)/5.)),.018,PALE,1.,4)
	for y in [.55,1.3,2.1]:high.rod(Vector3(outer-s*.05,y,zb),Vector3(outer-s*.05,y,zf),.04,PALE,1.,4)
	for t in [0.,.5,1.]:
		var p=Vector3(outer-s*.05,2.1,0).lerp(Vector3(inner+s*.1,ridge,0),t)
		high.rod(p+Vector3(0,0,zb),p+Vector3(0,0,zf),.045,PALE,1.,4)
	for z in [zb+.05,zf-.05]:
		for i in 4:
			var x=lerpf(outer-s*.05,inner+s*.1,i/3.)
			if z>cz and i in [1,2]:x=cx+(-.9 if (i==1)==(s<0) else .9)
			high.rod(Vector3(x,.5 if z<cz or i in [0,3] else .02,z),Vector3(x,lerpf(2.1,ridge,absf(x-outer)/w),z),.045,PALE,1.,4)
	high.box(Vector3(cx,2.14,zf-.05),Vector3(w,.12,.1),PALE)
	# Broken panes: the glass mesh is separate because it falls at the first hit.
	for i in 5:
		var z=lerpf(zb,zf,(i+.5)/5.)
		if i!=3:glass.box(Vector3(outer-s*.05,1.3,z),Vector3(.02,1.5,d/5.-.09),"9fc7b4")
		else:glass.solid(Vector3(outer-s*.05,.8,z),Vector3(.02,.5,d/5.-.1),"9fc7b4",.2,Vector3.ZERO,4)
		for k in 2:
			if (i*2+k)%5==2:continue
			var p=Vector3(outer-s*.05,2.1,z).lerp(Vector3(inner+s*.1,ridge,z),.25+.5*k)
			glass.box(p,Vector3(w*.52,.02,d/5.-.09),"b5d6c2",Vector3(0,0,-s*atan2(ridge-2.1,w-.15)))
	for i in 3:glass.box(Vector3(cx+(i-1)*w*.31,1.35,zb+.05),Vector3(w*.29,1.6,.02),"9fc7b4")
	# Raised beds along the outer glass and the back.
	var bed=func(p,size):
		g.box(p+Vector3(0,.24,0),Vector3(size.x,.48,size.y),"6f4d35")
		g.box(p+Vector3(0,.5,0),Vector3(size.x-.1,.05,size.y-.1),"3f3227")
		var n=int(maxf(size.x,size.y)/.38)
		for i in n:
			var off=(i-(n-1)*.5)*.38
			var q=p+Vector3(off if size.x>size.y else .1*sin(i*2.),.52,0. if size.x>size.y else off)
			if size.x>size.y:q.z+=.1*sin(i*2.)
			for k in 5:
				var a=k*TAU/5.+i
				g.rod(q,q+Vector3(cos(a)*.24,.24+.12*sin(i*3.+k),sin(a)*.24),.07,["5f7a35","7d9440","4e6a32"][(i+k)%3],.1,4)
			if i%3==0:
				g.rod(q,q+Vector3.UP*.85,.018,PLANK,1.,4)
				for k in 3:g.solid(q+Vector3(.1*sin(k*2.),.35+.18*k,.1*cos(k*2.)),Vector3(.13,.13,.13),["c4402c","d58a34","8fa63c"][(i+k)%3],.8,Vector3.ZERO,6)
			elif i%3==1:g.solid(q+Vector3.UP*.3,Vector3(.16,.2,.16),"b989c4" if i%2 else "e2d9a1",.4,Vector3.ZERO,6)
	bed.call(Vector3(outer-s*.42,0,cz+.1),Vector2(.6,d-.5))
	g.solid(Vector3(inner+s*.38,.2,zb+.45),Vector3(.36,.4,.36),"6b7f84",1.1,Vector3.ZERO,9)
	g.rod(Vector3(inner+s*.38,.36,zb+.45),Vector3(inner+s*.8,.46,zb+.5),.03,"6b7f84")
	for i in 3:g.solid(Vector3(inner+s*.36,.12,zf-.5-.36*i),Vector3(.27,.24,.27),"a3563a",1.2,Vector3.ZERO,8)

# Cut herbs in a shallow tray. The only thing in the greenhouse worth a stop.
static func tray(g):
	g.box(Vector3(0,.5,0),Vector3(1.,.08,.56),PLANK)
	for x in [-1,1]:
		for z in [-1,1]:g.rod(Vector3(.42*x,0,.2*z),Vector3(.42*x,.48,.2*z),.035,WOOD,1.,4)
	for i in 4:
		var p=Vector3(-.33+.22*i,.56,.04*sin(i*3.))
		for k in 4:g.rod(p,p+Vector3(.09*cos(k*1.6+i),.26,.16*sin(k*1.6+i)),.05,["8fb04a","6f9340"][k%2],.1,4)
		g.box(p+Vector3(0,.03,0),Vector3(.13,.06,.2),"d9cba7")

# ---- wall fittings ------------------------------------------------------------
static func fire_escape(g,s,x,z,wall):
	# A steel landing under an upper window, a stair flight and a drop ladder.
	var top=minf(2.35,wall-.35)
	var out=x+s*1.02
	for k in [-1,1]:
		g.rod(Vector3(out,0,z+k*1.18),Vector3(out,top+.86,z+k*1.18),.05,RUST,1.,6)
		g.rod(Vector3(x,top-.6,z+k*1.18),Vector3(out,top,z+k*1.18),.04,RUST,1.,5)
		g.rod(Vector3(x,top+.86,z+k*1.18),Vector3(out,top+.86,z+k*1.18),.03,RUST,1.,5)
	for i in 9:g.box(Vector3((x+out)*.5,top,z-1.12+.28*i),Vector3(1.02,.05,.18),"6d6458" if i%2 else "5b5650")
	for y in [.43,.86]:g.rod(Vector3(out,top+y,z-1.18),Vector3(out,top+y,z+1.18),.03,RUST,1.,5)
	for i in 6:g.rod(Vector3(out,top,z-1.+.4*i),Vector3(out,top+.86,z-1.+.4*i),.018,RUST,1.,4)
	for k in 2:
		g.rod(Vector3(x+s*(.24+.5*k),.05,z+1.08),Vector3(x+s*(.24+.5*k),top,z-.72),.04,STEEL,1.,5)
	for i in 8:g.box(Vector3(x+s*.49,.2+i*(top-.2)/8.,z+.98-1.7*i/8.),Vector3(.6,.05,.24),"7a7266")
	g.box(Vector3(x+s*.03,top+.55,z-.2),Vector3(.08,1.05,1.0),"2c3436")
	g.box(Vector3(x+s*.07,top+.55,z-.2),Vector3(.05,1.1,.06),PALE)
	g.box(Vector3(x+s*.09,top+.02,z-.2),Vector3(.18,.08,1.16),PALE)
	g.solid(Vector3(out-s*.3,top+.17,z+.85),Vector3(.32,.3,.32),"a3563a",1.2,Vector3.ZERO,8)
	for k in 4:g.rod(Vector3(out-s*.3,top+.3,z+.85),Vector3(out-s*.3+.16*cos(k*1.6),top+.6,z+.85+.16*sin(k*1.6)),.05,"8a7a3c",.1,4)

static func standpipe(g,s,x,z):
	g.rod(Vector3(x+s*.16,.1,z),Vector3(x+s*.16,2.7,z),.085,"5f7f86",1.,8)
	for y in [.5,1.5,2.4]:g.box(Vector3(x+s*.12,y,z),Vector3(.26,.07,.26),DARK)
	g.rod(Vector3(x+s*.16,.62,z),Vector3(x+s*.46,.62,z),.09,"5f7f86",1.,8)
	g.solid(Vector3(x+s*.5,.62,z),Vector3(.2,.26,.24),"4b6970")
	g.rod(Vector3(x+s*.5,.7,z),Vector3(x+s*.5,.92,z),.03,STEEL,1.,5)
	for k in 5:
		var a=k*TAU/5.
		var b=(k+1)*TAU/5.
		g.rod(Vector3(x+s*.5+.2*cos(a),.92,z+.2*sin(a)),Vector3(x+s*.5+.2*cos(b),.92,z+.2*sin(b)),.035,"b8432c",1.,5)
		g.rod(Vector3(x+s*.5,.92,z),Vector3(x+s*.5+.2*cos(a),.92,z+.2*sin(a)),.02,"b8432c",1.,4)
	g.rod(Vector3(x+s*.5,.6,z),Vector3(x+s*.5,.3,z+.2),.07,"4b6970",1.,7)
	g.solid(Vector3(x+s*.52,.03,z+.4),Vector3(.7,.03,.9),"3f4a42",.7,Vector3.ZERO,8)

static func water_tank(r,x,y,z):
	for a in [-1,1]:
		for b in [-1,1]:r.rod(Vector3(x+.55*a,y-.1,z+.55*b),Vector3(x+.45*a,y+.8,z+.45*b),.06,STEEL,1.,5)
		r.rod(Vector3(x-.55,y+.05,z+.55*a),Vector3(x+.45,y+.75,z+.45*a),.03,STEEL,1.,4)
	r.box(Vector3(x,y+.82,z),Vector3(1.2,.09,1.2),WOOD)
	r.solid(Vector3(x,y+1.5,z),Vector3(1.3,1.28,1.3),"8a5a3c",.94,Vector3.ZERO,12)
	for k in 3:r.solid(Vector3(x,y+1.05+.42*k,z),Vector3(1.34-.02*k,.06,1.34-.02*k),DARK,1.,Vector3.ZERO,12)
	r.solid(Vector3(x,y+2.35,z),Vector3(1.48,.42,1.48),"5d5046",.06,Vector3.ZERO,12)
	r.box(Vector3(x,y+1.5,z+.64),Vector3(.5,.42,.05),PALE)
	r.solid(Vector3(x,y+1.48,z+.67),Vector3(.2,.28,.04),"4e89a0",.1)

# ---- inside the house -----------------------------------------------------------
static func partition(low,high,half,gap,z,tint,n):
	for s in [-1,1]:
		var a=Vector3(s*gap*.5,0,z)
		var b=Vector3(s*half,0,z)
		planks(low,a,b,.06,.42,tint)
		low.box((a+b)*.5+Vector3(0,.51,0),Vector3(absf(b.x-a.x),.07,.2),PALE)
		high.box((a+b)*.5+Vector3(0,1.6,0),Vector3(absf(b.x-a.x),2.12,.12),"b9a987")
		low.box(a+Vector3(0,.52,0),Vector3(.13,1.04,.24),WOOD)
		high.box(a+Vector3(0,1.6,0),Vector3(.13,1.1,.24),WOOD)
		# Studs show through where the plaster has come off.
		for i in 3:
			var x=lerpf(a.x,b.x,.25+.27*i)
			high.box(Vector3(x,1.3+.5*sin(i*2.+n),z+.07),Vector3(.42,.5,.02),"7a5b3f",Vector3(0,0,.3*sin(i+n)))
	high.box(Vector3(0,2.2,z),Vector3(gap+.2,.16,.24),WOOD)
	high.box(Vector3(0,2.5,z),Vector3(gap,.44,.12),"b9a987")
	# The inner door leans off its hinges beside the opening.
	low.box(Vector3(gap*.5+.48,.94,z+.24),Vector3(.94,1.8,.07),"7d5f42",Vector3(-.12,0,.05))
	for y in [.6,1.32]:low.box(Vector3(gap*.5+.48,y,z+.3-.12*(y-.9)),Vector3(.66,.5,.03),"6a4e35",Vector3(-.12,0,.05))
	low.solid(Vector3(gap*.5+.13,.9,z+.32),Vector3(.09,.09,.09),"c0a05a")
	if n%2:
		low.box(Vector3(-gap*.5-.6,.35,z+.32),Vector3(.86,.62,.36),"6a4b33")
		low.box(Vector3(-gap*.5-.6,.69,z+.32),Vector3(.93,.06,.42),PLANK)
		low.solid(Vector3(-gap*.5-.75,.84,z+.3),Vector3(.2,.26,.2),"6f8a83",.7)
	else:
		for i in 4:low.rod(Vector3(-gap*.5-.35-.24*i,.99,z+.12),Vector3(-gap*.5-.35-.24*i,.92,z+.26),.025,STEEL,1.,4)
		low.box(Vector3(-gap*.5-.7,1.02,z+.1),Vector3(1.1,.1,.05),WOOD)
		low.solid(Vector3(-gap*.5-.6,.66,z+.2),Vector3(.42,.62,.16),"576248",.7)

static func landing(low,high,s,x,z,n):
	# Two steps, a platform behind a rail, and the flight that used to go up.
	for i in 5:low.box(Vector3(x,.68,z-.5+.25*i),Vector3(1.44,.07,.235),PLANK if i%2 else "8d6846")
	low.box(Vector3(x,.33,z),Vector3(1.4,.64,1.12),"6f4f37")
	for i in 3:low.box(Vector3(x-s*.74,.33,z-.38+.38*i),Vector3(.05,.6,.3),"5a3f2c")
	for i in 2:low.box(Vector3(x-s*(.88+.24*i),.36-.2*i,z-.1),Vector3(.26,.14,.74),PLANK)
	for k in 3:low.rod(Vector3(x+s*(.66-.62*k),.7,z+.52),Vector3(x+s*(.66-.62*k),1.38,z+.52),.045,WOOD,1.,5)
	low.box(Vector3(x,1.38,z+.52),Vector3(1.46,.08,.1),PLANK)
	for i in 3:low.solid(Vector3(x-.42+.42*i,.82,z+.3),Vector3(.46,.22,.34),["b48a58","a87c4d"][i%2],.8,Vector3(0,.1*sin(i*2.+n),0),7)
	low.solid(Vector3(x+.1,1.02,z+.3),Vector3(.46,.2,.32),"b9905e",.8,Vector3(0,.2,0),7)
	low.solid(Vector3(x+s*.42,.93,z-.25),Vector3(.46,.44,.46),"5c6547")
	low.box(Vector3(x+s*.42,1.16,z-.25),Vector3(.48,.06,.48),"7c8560")
	for i in 7:high.box(Vector3(x+s*.35,.95+.25*i,z-.55-.2*i),Vector3(.74,.06,.24),PLANK)
	high.rod(Vector3(x-s*.04,1.1,z-.55),Vector3(x-s*.04,2.6,z-1.8),.04,WOOD,1.,5)

# Boards over a back door that has no free ground behind it.
static func boarded(g,w):
	for i in 5:g.box(Vector3(.04*(i%3-1),.35+.45*i,0),Vector3(w,.3,.08),["a98557","8f6d47","9c784d"][i%3],Vector3(0,0,[.06,-.08,.03,-.05,.09][i]))
	for s in [-1,1]:g.box(Vector3(s*w*.38,1.2,-.07),Vector3(.12,2.3,.07),WOOD)
