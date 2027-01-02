extends RefCounted
# Set pieces of Vesper Hill: terrace walls and vines that follow the slopes, the
# roofless church with its bell tower, cellar doors in the bank, the great tun of
# the estate and the feast under its lanterns. `b` is the builder in
# area_build.gd. Local x runs to the right and z towards the camera when the yaw
# is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const R=preload("res://old/area_reactor_parts.gd")
const M=preload("res://old/area_modern.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const Wild=preload("res://old/area_wild_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Town=preload("res://old/area_country_parts.gd")
const Far=preload("res://old/far_props.gd")
const Garage=preload("res://old/garage.gd")
const STONE=["ab9670","988462","bba67d","8a7656"]
const LIME=["cdbb92","bba67d","d8c9a2"]
const TILE=["b4573a","9c4c33","a8603f"]
const OAK=["7d5a3a","6b4a30","8a6844"]
const LEAF=["6d7a35","55682d","8b8439","9c6f35"]
const WINE="5a2030"

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func shed(b,p,yaw=0.,y=0.):return R.shed(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func face(g,pts,tint,out):Garage.face(g,pts,tint,out)
static func hash_(a,c):return fposmod(sin(a*12.9898+c*78.233)*43758.5453,1.)
static func vec(v):return Vector2(v[0],v[1])

static func furnish(b,plan):
	Pine.plant(b)
	var glows=[]
	b.arena.get_meta("landmark").root.position.y=b.area.height(vec(plan.MARK))
	terraces(b,plan)
	church(b,plan,glows)
	crowns(b,glows)
	for i in plan.OLD.size():
		var v=plan.OLD[i]
		Town.closed(b,"casa",vec(v),deg_to_rad(v[2]),v[3],v[4],v[5],i)
	piazza(b,glows)
	cellars(b,plan,glows)
	estate(b)
	feast(b,glows)
	rest(b)
	for v in plan.HALLS:Base.hall(b,vec(v),deg_to_rad(v[2]),Vector2(v[3],v[4]))
	Kit.plots(b,func(_p):return ["9a8e74",""])
	for v in plan.SHUT:pillars(b,vec(v))
	for v in plan.DRUMS:Pine.drum(b,vec(v))
	Pine.markers(b)
	Dawn.lamps(b,[],glows)

# ---- slopes ---------------------------------------------------------------------
# Three metres of dry wall, facing out along +z, one step high.
static func course(g,n,high,plain):
	if plain:
		# Seen from behind and above: only the coping shows.
		for i in 5:g.solid(Vector3(-1.24+i*.62,high-.02,-.05),Vector3(.68,.26,.62),STONE[(i+n)%4],.86,Vector3(0,.1*sin(i*3.+n),0),6)
		g.box(Vector3(0,high*.5-.1,-.1),Vector3(3.1,high-.1,.4),"85724f")
		return
	g.box(Vector3(0,high*.5-.1,-.2),Vector3(3.1,high+.1,.4),"6f5f44")
	for j in 3:
		for i in 5:
			if n==2 and j==2 and i in [2,3]:continue
			var x=-1.3+i*.62+.22*(j%2)
			var h=high/3.
			g.solid(Vector3(x,h*(j+.5),.04-.05*j+.03*sin(i*4.+j+n)),Vector3(.65+.09*sin(i*3.+j),h+.03,.42),Color(STONE[(i+j*2+n)%4]).darkened(.06*(2-j)),.9,Vector3(.04*sin(i*2.),.1*sin(i*5.+j+n),0),5)
	for i in 3:g.solid(Vector3(-1.+i*.9,high+.02,-.06),Vector3(.9,.18,.6),STONE[(i+n)%4],.9,Vector3(0,.1*sin(i+n),0),6)
	for i in 3:g.solid(Vector3(sin(i*2.4+n)*1.3,high-.15-.3*(i%2),.16),Vector3(.5,.3,.3),["5d7237","7a7a3c","6d8240"][i%3],.5,Vector3(.2,i,0),6)
	if n==2:
		# A bulge gave way and lies at the foot.
		for i in 6:g.solid(Vector3(sin(i*2.)*.7,.12,.5+.12*i),Vector3(.4,.26,.36),STONE[i%4],.6,Vector3(.1,i,.1),6)

# One row of vines between two posts. n 3 went wild, 4 is dead.
static func row(g,n):
	g.solid(Vector3(0,.05,0),Vector3(5.1,.14,.7),"7a5a3b",.7,Vector3.ZERO,6)
	for x in [-2.3,0.,2.3]:g.rod(Vector3(x,0,0),Vector3(x+.06*sin(x+n),1.35,.05*cos(n)),.05,"7d6549",.9,5)
	g.rod(Vector3(-2.5,1.15,0),Vector3(2.5,1.12,0),.014,"8b8d88",1.,3)
	for i in 8:
		if (i*5+n*3)%8==1:continue
		var x=-2.2+i*.63
		var h=.86+.2*sin(i*1.9+n)
		if n==4:
			g.rod(Vector3(x,.05,0),Vector3(x+.12*sin(i*2.),1.1,.1*cos(i*3.)),.04,"4f3d2e",.5,4)
			continue
		var s=1.35 if n==3 else 1.
		g.solid(Vector3(x,h,.1*sin(i*3.)),Vector3(.72,.62,.52)*s,LEAF[(i*3+n)%4],.6,Vector3(.3*sin(i*2.),i*1.3,.2*cos(i)),5)
		if i%3==0:g.solid(Vector3(x+.08,.58,.24),Vector3(.19,.34,.19),"4d2f52" if i%2 else "3a2540",.2,Vector3(PI,0,0),5)
		if i%2==0:g.rod(Vector3(x,.05,0),Vector3(x+.06,.7,0),.04,"5a432e",.7,4)

# Walks along the outline of a slope at this many metres above its foot.
static func contour(line,m,step,draw):
	for poly in (Geometry2D.offset_polygon(line,-m) if m>0. else [line]):
		for i in poly.size():
			var a=poly[i]
			var c=poly[(i+1)%poly.size()]
			var span=a.distance_to(c)
			var n=maxi(1,roundi(span/step))
			if span<.7:continue
			var out=a.direction_to(c).orthogonal()
			if Geometry2D.is_point_in_polygon((a+c)*.5+out*.2,poly):out=-out
			for k in n:draw.call(a.lerp(c,(k+.5)/n),out,span/n,k+i*3)

static func seen(b,p):return b.area.inside(p) or b.area.edge_gap(p)<16.

static func terraces(b,plan):
	for i in plan.hills.size():
		var h=plan.hills[i]
		for k in h[2]:
			contour(h[0],k*plan.WIDE+.45,3.,func(p,out,w,no):
				if not seen(b,p) or plan.ramp(i,p,.7):return
				var yaw=atan2(out.x,out.y)
				var v=int(hash_(p.x,p.y)*5.)%4
				var plain=out.y<-.35
				var y=plan.STEP*k
				b.own(p)
				var key="terrace %d %s"%[v,plain]
				if not b.stamps.has(key):b.stamps[key]=Pine.stamp(func(g):course(g,v,plan.STEP,plain),[])
				# Stretched to the piece, so that no gap opens at a bend.
				b.arena.stock.copy(Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(Vector3(w/3.+.02,1.,1.)),Vector3(p.x,y,p.y)),b.stamps[key][0],-1)
				if b.area.inside(p):b.low(p,yaw,Vector2(w*.5+.05,.4)))
			if k==0:continue
			# Two rows on every step, some left out as ways through.
			for m in [2.9,5.5]:
				contour(h[0],(k-1)*plan.WIDE+m,5.1,func(p,out,w,no):
					var luck=hash_(p.x*1.3,p.y)
					if w<3.6 or luck<.2 or not seen(b,p) or plan.ramp(i,p,2.6) or b.area.road_gap(p)<1.4:return
					var yaw=atan2(out.x,out.y)
					if b.area.inside(p) and not b.open(p,[w*.46,.3],yaw,.1):return
					var v=4 if luck>.93 else int(luck*37.)%4
					Wild.lay(b,"vine %d"%v,func(g):row(g,v),p,yaw,"stock",plan.STEP*k)
					if b.area.inside(p):b.low(p,yaw,Vector2(2.4,.22)))
		# Above the last wall the rows go on over the crown, wider apart.
		if i>0:
			for n in 7:
				contour(h[0],h[2]*plan.WIDE+3.+n*4.,5.1,func(p,out,w,no):
					var luck=hash_(p.x*1.3,p.y)
					if w<3.6 or luck<.24 or not seen(b,p) or crown(p):return
					var yaw=atan2(out.x,out.y)
					if b.area.inside(p) and not b.open(p,[w*.46,.3],yaw,.1):return
					var v=4 if luck>.9 else int(luck*37.)%4
					Wild.lay(b,"vine %d"%v,func(g):row(g,v),p,yaw,"stock",b.area.height(p))
					if b.area.inside(p):b.low(p,yaw,Vector2(2.4,.22)))
		# Ways up: earth between low cheeks, a sleeper at every stride.
		for u in h[3]:
			for k in h[2]:
				for s in [-1,1]:
					for j in 3:
						var t=k*plan.WIDE+(j+.5)*plan.UP/3.
						var p=u[0]+u[1]*(t+along(plan,i,u))+u[1].orthogonal()*s*(u[2]+.3)
						if not b.area.inside(p):continue
						var g=earth(b,p,-u[1].angle(),plan.STEP*k)
						var y=(j+.5)/3.*plan.STEP
						g.box(Vector3(0,y*.5+.62,0),Vector3(1.8,1.5,.5),STONE[(j+k)%4],Vector3(0,.04*sin(j*3.+k),0))
						for x in 3:g.solid(Vector3((x-1)*.6,1.42,0),Vector3(.62,.2,.62),STONE[(x+j)%4],.9,Vector3(0,x,0),6)
						b.low(p,-u[1].angle(),Vector2(.95,.26))
				for j in 6:
					var p=u[0]+u[1]*(k*plan.WIDE+along(plan,i,u)+(j+.5)*plan.UP/6.)
					if b.area.inside(p):
						var g=earth(b,p,-u[1].angle()+PI*.5,b.area.height(p))
						g.box(Vector3(0,.03,0),Vector3(u[2]*1.8,.16,.3),OAK[(j+k)%3],Vector3(0,.04*sin(j*2.),0))

# What stands on the crowns of the two outer slopes instead of vines.
const CROWNS=[[-138,-22,9.],[-138,-58,6.],[-140,8,6.],[136,-24,8.],[122,-34,4.]]
static func crown(p):return CROWNS.any(func(v):return vec(v).distance_to(p)<v[2])

# A vintners' hut with its wind wheel, trestles of the last picking, a lookout.
static func crowns(b,glows):
	for v in [[-138,-24,.2,1],[136,-25,-.3,0],[-139,-60,.5,2]]:
		var p=vec(v)
		var y=b.area.height(p)
		if not b.open(p,[2.8,2.4],v[2],.05):
			b.missed.append(["hut",p])
			continue
		Town.lay(b,"casa 5.4 4.4 3.0 %d"%v[3],func(g):Town.casa(g,5.4,4.4,3.,v[3]),p,v[2],"shells")
		b.wall(p,v[2],Vector2(2.7,2.2))
		b.doors.append([off(p,v[2],0,3.6),v[2],Vector2(.45,1.6)])
		glows.append([p.x+1.4,p.y+3.,y+2.,3.4,"ffb765"])
		olive(b,off(p,v[2],-4.6,.6))
		cypress(b,off(p,v[2],4.2,-1.4),5.6)
		for k in 3:
			var q=off(p,v[2],-3.+k*3.,5.4+.4*sin(k*2.))
			if not b.open(q,[.9,.6],0.,.1):continue
			Wild.lay(b,"baskets %d"%k,func(g):
				g.box(Vector3(0,.7,0),Vector3(1.8,.1,.9),OAK[k])
				for x in [-.7,.7]:g.box(Vector3(x,.35,0),Vector3(.1,.7,.8),OAK[1])
				for j in 3:
					g.solid(Vector3(-.55+j*.55,.95,0),Vector3(.46,.4,.5),"9a7a4c",1.2,Vector3.ZERO,8)
					for t in 4:g.solid(Vector3(-.55+j*.55+.1*sin(t*2.),1.18,.12*cos(t*2.)),Vector3(.2,.18,.2),"4d2f52" if (j+k)%3 else "6d7a35",.5,Vector3(0,t,0),6),q,.2*sin(k*3.))
			b.low(q,0.,Vector2(.9,.45))
	# A lookout of poles and thatch for whoever kept the birds away.
	for v in [[-140,9],[122,-35]]:
		var p=vec(v)
		if not b.open(p,[1.4,1.4],0.,.05):continue
		var g=Pine.wood(b,p,.3,b.area.height(p))
		for s in [-1,1]:
			for t in [-1,1]:
				g.rod(Vector3(s*1.2,0,t*1.2),Vector3(s*.9,3.9,t*.9),.1,OAK[1],1.,6)
				b.wall(p+Vector2(s*1.2,t*1.2),0.,Vector2(.18,.18))
		g.box(Vector3(0,2.3,0),Vector3(2.4,.14,2.4),OAK[0])
		for s in [-1,1]:g.box(Vector3(0,4.3,s*.7),Vector3(3.,.2,1.7),"a08a52",Vector3(s*.55,0,0))
		P.ladder(g,Vector3(0,0,1.9),Vector3(0,2.3,1.1),.5,6,OAK[2],Vector3.RIGHT)

# The foot of a way up lies a little before the slope begins.
static func along(plan,i,u):
	for k in 40:
		if plan.inside(i,u[0]+u[1]*k*.25)>0.:return k*.25
	return 0.

# ---- church -------------------------------------------------------------------------
# The nave lost its roof with the first spring. Three arches, a rose window, the
# altar still lit by somebody.
static func church(b,plan,glows):
	var mid=Vector2(-6,-88)
	var y=b.area.height(mid)
	var half=Vector2(11.,5.2)
	var stone=func(p,yaw,w,h,n):
		var g=shed(b,p,yaw,y)
		g.box(Vector3(0,h*.5,0),Vector3(w,h,.6),LIME[n%3])
		for j in int(h/.55):
			for s in [-1,1]:g.box(Vector3(s*(w*.24+.1*(j%2)),.3+j*.55,.31),Vector3(w*.36,.4,.05),Color(STONE[(j+n)%4]).lightened(.08))
		for k in 3:g.solid(Vector3((k-1)*w*.3,h+.12,0),Vector3(w*.34,.36+.4*hash_(k,n),.56),STONE[(k+n)%4],.6,Vector3(0,k,.1),6)
		b.wall(p,yaw,Vector2(w*.5,.32))
	# Long walls with windows, broken lower towards the camera.
	for k in 8:
		var x=-half.x+1.4+k*2.74
		stone.call(mid+Vector2(x,-half.y),0.,1.5,4.6-1.6*hash_(k,3),k)
		if k!=3 and k!=6:stone.call(mid+Vector2(x,half.y),0.,1.5,.8+.9*hash_(k,5),k+3)
		if k<7:
			var g=shed(b,mid+Vector2(x+1.37,-half.y),0.,y)
			g.box(Vector3(0,.6,0),Vector3(1.3,1.2,.5),LIME[k%3])
			# Pointed heads of the windows that are left, a rest of blue glass.
			if k%3!=1:
				for s in [-1,1]:g.box(Vector3(s*.36,3.1,0),Vector3(.26,1.,.5),LIME[(k+1)%3],Vector3(0,0,s*.62))
				g.box(Vector3(.1,1.9,0),Vector3(.9,1.2,.05),"4f6f8a" if k%2 else "7a4a58")
			b.wall(mid+Vector2(x+1.37,-half.y),0.,Vector2(.66,.28))
	# West front with the rose, east end with the altar.
	for s in [-1,1]:
		stone.call(mid+Vector2(-half.x,s*3.7),PI*.5,2.8,5.4 if s<0 else 2.4,s+4)
		stone.call(mid+Vector2(half.x,s*3.6),PI*.5,3.,3.8 if s<0 else 1.4,s+5)
	var g=shed(b,mid+Vector2(-half.x,0),PI*.5,y)
	for k in 9:
		var a=PI*k/8.
		g.box(Vector3(cos(a)*2.1,3.4+sin(a)*1.6,0),Vector3(.7,.5,.62),LIME[k%3],Vector3(0,0,a-PI*.5))
	P.ring(g,Vector3(0,6.2,0),1.1,.16,LIME[0],16,Vector3.BACK)
	for k in 6:g.rod(Vector3(0,6.2,0),Vector3(cos(k*TAU/6.)*1.1,6.2+sin(k*TAU/6.)*1.1,0),.05,LIME[1],1.,4)
	for x in 7:
		for z in 4:
			if hash_(x,z+9)<.12:continue
			var p=mid+Vector2(-half.x+1.8+x*3.,-3.6+z*2.4)
			earth(b,p,.03*sin(x*3.+z),y).box(Vector3(0,.03,0),Vector3(2.86,.1,2.26),Color("a0947a").darkened(.12*hash_(z,x)))
	# Pillars, two of them in drums on the floor.
	for k in 4:
		for s in [-1,1]:
			var p=mid+Vector2(-6.6+k*4.2,s*2.5)
			g=shed(b,p,0.,y)
			g.solid(Vector3(0,.2,0),Vector3(1.1,.4,1.1),LIME[1],.9,Vector3.ZERO,8)
			var down=k==1 and s>0 or k==2 and s<0
			g.rod(Vector3(0,.3,0),Vector3(0,.9 if down else 3.+hash_(k,s),0),.36,LIME[2],.94,9)
			if down:
				for j in 3:
					g.rod(Vector3(.9+j*1.1,.36,.3*sin(j*3.)),Vector3(1.8+j*1.1,.36,.3*sin(j*3.)+.2),.36,LIME[j%3],.96,9)
				b.low(p+Vector2(1.9,.1),0.,Vector2(1.7,.45))
			b.wall(p,0.,Vector2(.4,.4))
	for k in 5:
		for s in [-1,1]:
			var p=mid+Vector2(-5.+k*2.,s*1.1)
			if hash_(k,s+3)<.3 or absf(p.x-mid.x)<.8:continue
			g=at(b,p,PI*.5+.2*sin(k*4.+s),y)
			g.box(Vector3(0,.45,0),Vector3(1.6,.1,.45),OAK[k%3])
			g.box(Vector3(0,.8,-.2),Vector3(1.6,.6,.08),OAK[(k+1)%3])
			for t in [-.7,.7]:g.box(Vector3(t,.25,0),Vector3(.08,.5,.44),OAK[1])
			b.low(p,PI*.5,Vector2(.8,.3))
	var altar=mid+Vector2(half.x-2.4,0)
	g=shed(b,altar,PI*.5,y)
	g.box(Vector3(0,.2,.2),Vector3(4.4,.4,2.6),LIME[1])
	g.box(Vector3(0,.95,0),Vector3(2.6,1.1,.9),LIME[2])
	g.box(Vector3(0,1.54,0),Vector3(2.9,.12,1.1),"e0d8c2")
	for k in 9:
		g.solid(Vector3(-1.2+k*.3,1.72,.2*sin(k*2.)),Vector3(.09,.2+.12*(k%3),.09),"e4dcc4" if k%2 else "b03a2c",.95,Vector3.ZERO,6)
		if k%2:g.solid(Vector3(-1.2+k*.3,1.9,.2*sin(k*2.)),Vector3(.05,.1,.05),"ffcf6a",.1,Vector3.ZERO,5)
	b.low(altar,PI*.5,Vector2(1.5,.6))
	glows.append([altar.x-1.,altar.y,y+1.8,3.,"ffb765"])
	# Stones of the roof and a few old crosses outside.
	for k in 16:
		var p=mid+Vector2.from_angle(k*2.4)*(3.+k*.75)
		if absf(b.area.height(p)-y)>.05 or not b.open(p,[.6,.6],0.,.1):continue
		P.rock(earth(b,p,0.,y),Vector3.ZERO,Vector3.ONE*(.5+.5*hash_(k,2)),STONE[k%4],k)
	for k in 7:
		var p=Vector2(-22.+k*2.2,-76.+.5*sin(k*2.))
		if absf(b.area.height(p)-y)>.05 or not b.open(p,[.4,.7],0.,.1):continue
		Wild.lay(b,"cross %d"%(k%3),func(g2):
			g2.box(Vector3(0,.7,0),Vector3(.18,1.4,.16),STONE[k%3],Vector3(0,0,.08*sin(k)))
			g2.box(Vector3(0,1.,0),Vector3(.76,.16,.16),STONE[k%3],Vector3(0,0,.08*sin(k)))
			g2.solid(Vector3(0,.08,.8),Vector3(.8,.2,1.6),"75683f",.7,Vector3.ZERO,8),p,.05*sin(k*2.),"stock",y)
	for v in [[-24,-92,5.6],[-23,-84,5.],[24,-80,5.4],[26,-92,5.8],[2,-99,5.]]:
		var p=vec(v)
		if absf(b.area.height(p)-y)<.05 and b.open(p,[.4,.4],0.,.1):
			cypress(b,p,v[2])
			b.wall(p,0.,Vector2(.3,.3))

static func cypress(b,p,h):
	var step=clampi(roundi(h),2,7)
	var v=int(absf(p.x*3.1+p.y))%3
	Wild.lay(b,"cypress %d %d"%[step,v],func(g):Far.cypress(g,float(step),v*2.1,step>3),p,p.x,"stock")

static func olive(b,p):
	var v=int(absf(p.x*2.3+p.y))%3
	Wild.lay(b,"olive %d"%v,func(g):Far.olive(g,v*2.1,false),p,p.x,"stock")

# ---- piazza ----------------------------------------------------------------------------
static func piazza(b,glows):
	# Loggia on the north side: five arches under a tiled lean-to.
	var p=Vector2(12.6,-22.)
	if b.open(p,[5.6,1.9],0.,.0):
		var g=shed(b,p)
		g.box(Vector3(0,1.7,-1.7),Vector3(11.2,3.4,.4),LIME[0])
		for k in 6:
			var x=-5.4+k*2.16
			g.rod(Vector3(x,0,1.5),Vector3(x,2.3,1.5),.2,LIME[2],.92,8)
			g.box(Vector3(x,2.4,1.5),Vector3(.6,.2,.6),LIME[1])
			b.wall(p+Vector2(x,1.5),0.,Vector2(.24,.24))
			if k<5:
				for s in [-1,1]:g.box(Vector3(x+1.08+s*.62,2.72,1.5),Vector3(.7,.34,.4),LIME[(k+1)%3],Vector3(0,0,-s*.5))
				g.box(Vector3(x+1.08,1.5,-1.48),Vector3(1.3,2.,.05),["6b4a30","4f6f60","7a2f35"][k%3])
		g.box(Vector3(0,3.1,1.5),Vector3(11.2,.3,.44),LIME[1])
		for k in 14:g.box(Vector3(-5.2+k*.8,3.55,-.1),Vector3(.6,.12,4.),Color(TILE[k%3]).darkened(.05*(k%2)),Vector3(.2,0,0))
		b.wall(p+Vector2(0,-1.7),0.,Vector2(5.6,.25))
	# Festoons from the loggia over the square.
	strings(b,[Vector2(-14,-16),Vector2(-2,-17),Vector2(8,-17)],glows,3.6)
	strings(b,[Vector2(20,-10),Vector2(22,2),Vector2(17,14)],glows,3.6)
	# Market stands down both sides, a cafe before the loggia, planes in rings.
	for v in [[-19,-6,90],[-19.6,1.6,90],[-17,10,70],[19.6,-3.4,-90],[19,9.4,-80]]:Base.stall(b,vec(v),deg_to_rad(v[2]),int(absf(v[0]*3.+v[1]))%4)
	for v in [[-8,-15.6],[21,-11],[-13.4,17],[13,17.6]]:
		var q=vec(v)
		if not b.open(q,[.9,.9],0.,.1):continue
		var g=earth(b,q)
		for k in 8:g.solid(Vector3(cos(k*TAU/8.)*1.1,.1,sin(k*TAU/8.)*1.1),Vector3(.7,.3,.4),STONE[k%4],.9,Vector3(0,PI*.5-k*TAU/8.,0),5)
		b.put(["oak"],q,v[0])
	for v in [[5,-15.4,0],[9,-13.8,1],[14.6,-15.4,2],[-3.6,14.6,3],[4.4,16.8,1]]:
		var q=vec(v)
		if not b.open(q,[1.2,1.2],0.,.05):continue
		var g=at(b,q,v[0])
		var over=v[2]==1
		g.solid(Vector3(0,.7 if not over else .4,0),Vector3(1.2,.07,1.2),"cdc5ae",1.,Vector3(0,0,1.3 if over else 0.),12)
		if not over:g.rod(Vector3.ZERO,Vector3(0,.7,0),.05,"4a4a48",1.,6)
		for k in 3:
			var a=k*2.1+v[0]
			var c=Vector3(cos(a)*1.05,0,sin(a)*1.05)
			var fell=(k+v[2])%3==0
			g.box(c+Vector3(0,.42 if not fell else .2,0),Vector3(.44,.05,.44),["7a4438","4f6f60","8a6a3a"][k],Vector3(0,-a,1.4*float(fell)))
			g.box(c*1.18+Vector3(0,.7 if not fell else .24,0),Vector3(.05,.5,.44),["7a4438","4f6f60","8a6a3a"][k],Vector3(0,-a,1.4*float(fell)))
		if v[2]==2:
			g.rod(Vector3(0,.7,0),Vector3(0,2.5,0),.04,"cdc5ae",1.,5)
			g.solid(Vector3(0,2.5,0),Vector3(3.,.6,3.),"a8503c",.08,Vector3(.06,0,.1),8)
		b.low(q,0.,Vector2(.6,.6))
	# The well where the lanes meet.
	p=Vector2(-36,-6)
	if b.open(p,[1.3,1.3],0.,.1):
		var g=shed(b,p)
		for k in 10:
			var a=k*TAU/10.
			g.box(Vector3(cos(a)*1.,.45,sin(a)*1.),Vector3(.66,.9,.3),STONE[k%4],Vector3(0,PI*.5-a,0))
		g.solid(Vector3(0,.5,0),Vector3(1.6,.05,1.6),"1f2a2a",1.,Vector3.ZERO,10)
		for s in [-1,1]:g.rod(Vector3(s*1.,.6,0),Vector3(s*1.,2.3,0),.08,OAK[1],1.,6)
		g.rod(Vector3(-1.1,2.2,0),Vector3(1.1,2.2,0),.1,OAK[0],1.,7)
		for s in [-1,1]:g.box(Vector3(0,2.75,s*.55),Vector3(2.7,.1,1.3),TILE[1],Vector3(s*.6,0,0))
		b.low(p,0.,Vector2(1.1,1.1))

# Poles with lanterns between them, some still burning.
static func strings(b,points,glows,high=3.4):
	for i in points.size():
		var p=points[i]
		if b.open(p,[.2,.2],0.,.05):
			var g=at(b,p)
			g.rod(Vector3.ZERO,Vector3(0,high+.2,0),.07,OAK[i%3],.8,6)
			b.low(p,0.,Vector2(.12,.12))
		if i==0:continue
		var a=points[i-1]
		var g=at(b,(a+p)*.5)
		var d=(p-a)*.5
		var last=Vector3(-d.x,high,-d.y)
		for k in 8:
			var u=(k+1)/8.
			var next=Vector3(lerpf(-d.x,d.x,u),high-1.1*sin(u*PI),lerpf(-d.y,d.y,u))
			g.rod(last,next,.018,"3a332c",1.,3)
			if k<7:g.solid(next-Vector3(0,.18,0),Vector3(.24,.3,.24),["e8b85a","c8583c","d8c48a","6f8a6a"][(k+i)%4],.8,Vector3.ZERO,7)
			last=next
		var q=(a+p)*.5
		glows.append([q.x,q.y,high-1.2,3.2,"ffc070"])

# ---- cellars ----------------------------------------------------------------------------------
# Doors set into the foot of the bank, each with its number and its lamp.
static func cellars(b,plan,glows):
	var line=plan.hills[2][0]
	var no=0
	for v in [[90.4,-39],[88.8,-31],[89.8,-13],[92,-5.4],[101,2.6],[109,7],[118,10.6]]:
		var from=vec(v)
		var best=INF
		var p=from
		var out=Vector2.LEFT
		for i in line.size():
			var q=Geometry2D.get_closest_point_to_segment(from,line[i],line[(i+1)%line.size()])
			if q.distance_to(from)<best:
				best=q.distance_to(from)
				p=q
				out=line[i].direction_to(line[(i+1)%line.size()]).orthogonal()
		if Geometry2D.is_point_in_polygon(p+out,line):out=-out
		var yaw=atan2(out.x,out.y)
		no+=1
		if plan.ramp(2,p,2.4):continue
		var g=shed(b,p,yaw)
		# A stone front that stands before the terrace, with a tiled cap.
		for s in [-1,1]:
			g.box(Vector3(s*1.75,1.3,.5),Vector3(1.2,2.6,1.6),LIME[no%3])
			for j in 4:g.box(Vector3(s*1.75,.4+j*.6,1.32),Vector3(.9-.2*(j%2),.42,.05),STONE[(j+no)%4])
			b.wall(off(p,yaw,s*1.75,.5),yaw,Vector2(.6,.8))
		for k in 7:
			var a=PI*k/6.
			g.box(Vector3(cos(a)*1.25,1.75+sin(a)*.95,1.3),Vector3(.52,.42,.24),LIME[(k+1)%3],Vector3(0,0,a-PI*.5))
		g.box(Vector3(0,3.,.4),Vector3(4.7,.5,1.9),LIME[(no+1)%3])
		for k in 7:g.box(Vector3(-2.1+k*.7,3.36,.45),Vector3(.52,.12,2.2),TILE[(k+no)%3],Vector3(.16,0,0))
		var open_=no in [2,5]
		g.box(Vector3(0,1.3,.2),Vector3(2.4,2.6,.1),"17120f")
		b.wall(off(p,yaw,0,.1),yaw,Vector2(1.3,.3))
		if open_:
			g.box(Vector3(-1.15,1.2,1.5),Vector3(.1,2.3,1.1),OAK[1],Vector3(0,-.4,0))
			for k in 3:g.solid(Vector3(-.6+k*.6,.42+.7*float(k==1),.55),Vector3(.8,.8,.8),OAK[k%3],1.,Vector3(PI*.5,0,0),10)
			P.stain(earth(b,off(p,yaw,.3,2.6),yaw),Vector3.ZERO,Vector2(2.4,1.8),WINE,no)
		else:
			for s in [-1,1]:
				g.box(Vector3(s*.56,1.15,.95),Vector3(1.08,2.3,.12),["5b3a2a","4f5f50","6b3035"][no%3])
				for y in [.5,1.8]:g.box(Vector3(s*.56,y,1.03),Vector3(1.,.1,.04),P.IRON)
			for k in 3:g.box(Vector3(0,.7+k*.5,1.08),Vector3(2.3,.16,.06),OAK[k],Vector3(0,0,.12*sin(k*4.+no)))
		var q=off(p,yaw,1.5,1.5)
		at(b,q,yaw).solid(Vector3(0,2.3,0),Vector3(.3,.42,.3),"e8b85a" if no%2 else "5b554a",.7,Vector3.ZERO,6)
		if no%2:glows.append([q.x,q.y+.3,2.,3.2,"ffb765"])
		Town.words(b,str(no),Vector3(p.x,2.98,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,1.38),yaw,.0075,"4a3a2c")
	# Rolling rails and a hand hoist before the doors.
	for k in 3:
		var p=Vector2(84.6,-26.+k*13.)
		if b.open(p,[1.4,.6],.4*k,.1):b.put(["casks"],p,.4*k)

# ---- estate ----------------------------------------------------------------------------------------
# The great tun: as tall as a house, forty years the pride of the valley.
static func estate(b):
	var p=Vector2(-106,95.4)
	if b.open(p,[3.6,2.6],0.,.0):
		var g=shed(b,p)
		var r=2.5
		for x in [-1.9,1.9]:
			g.box(Vector3(x,.4,0),Vector3(.7,.8,4.6),OAK[1])
			for s in [-1,1]:g.box(Vector3(x,1.,s*1.9),Vector3(.7,.9,.7),OAK[0],Vector3(s*-.5,0,0))
		for k in 22:
			if k in [4,5]:continue
			var a=k*TAU/22.
			var c=(k+1)*TAU/22.
			var tint=Color(OAK[k%3]).darkened(.08*hash_(k,1))
			for j in 4:
				var x0=-3.2+j*1.6
				var x1=x0+1.6
				var r0=r*(1.-.055*pow(absf(x0)/3.2,2.)*2.)
				var r1=r*(1.-.055*pow(absf(x1)/3.2,2.)*2.)
				face(g,[Vector3(x0,3.1+sin(a)*r0,cos(a)*r0),Vector3(x1,3.1+sin(a)*r1,cos(a)*r1),Vector3(x1,3.1+sin(c)*r1,cos(c)*r1),Vector3(x0,3.1+sin(c)*r0,cos(c)*r0)],tint,Vector3(0,sin((a+c)*.5),cos((a+c)*.5)))
		for s in [-1,1]:
			for k in 9:g.box(Vector3(s*3.1,3.1,-2.+k*.5),Vector3(.12,2.*sqrt(maxf(.1,5.-pow(-2.+k*.5,2.))),.48),OAK[(k+1)%3])
			g.box(Vector3(s*3.2,3.1,0),Vector3(.14,.5,4.2),OAK[1])
		for x in [-2.9,-1.7,0.,1.7,2.9]:P.ring(g,Vector3(x,3.1,0),r*(1.012-.11*pow(absf(x)/3.2,2.)),.07,P.RUST,24,Vector3.RIGHT)
		# Two staves burst towards the yard.
		for k in 2:g.box(Vector3(.4*k-.2,.9+k*.4,3.+.3*k),Vector3(5.6,.12,.6),OAK[k],Vector3(.5+.3*k,.1*k,.05))
		P.stain(earth(b,p+Vector2(.6,4.6)),Vector3.ZERO,Vector2(7.4,4.6),WINE,3.)
		P.stain(earth(b,p+Vector2(3.6,6.8)),Vector3.ZERO,Vector2(3.4,3.),"4a1c2a",5.)
		b.wall(p,0.,Vector2(3.4,2.4))
	# Press with its screw under the lean-to.
	p=Vector2(-94,82.6)
	if b.open(p,[1.8,1.8],0.,.0):
		var g=shed(b,p)
		g.solid(Vector3(0,.3,0),Vector3(3.2,.6,3.2),STONE[1],.96,Vector3.ZERO,10)
		for k in 16:
			var a=k*TAU/16.
			g.box(Vector3(cos(a)*1.05,1.2,sin(a)*1.05),Vector3(.09,1.3,.32),OAK[k%3],Vector3(0,-a,0))
		for y in [.8,1.6]:P.ring(g,Vector3(0,y,0),1.12,.05,P.IRON,16)
		g.rod(Vector3(0,.6,0),Vector3(0,3.4,0),.13,P.CAST,1.,8)
		g.box(Vector3(0,2.,0),Vector3(2.2,.26,.5),OAK[1])
		g.rod(Vector3(-1.5,3.,.3),Vector3(1.5,3.,-.3),.07,OAK[0],1.,6)
		b.low(p,0.,Vector2(1.5,1.5))
	# Wall of the estate with its gate piers towards the road.
	for v in [[-124,66],[-118,64.6],[-112,63.4],[-106,62.2]]:drywall(b,vec(v),.2,4.2)

static func drywall(b,p,yaw,long):
	if not b.area.inside(p) or b.area.road_gap(p)<.5 or not b.open(p,[long*.45,.25],yaw,.05):return
	Wild.lay(b,"drystone",func(g):
		for v in Far.draw(g,"drystone",[],1.):pass,p,yaw,"stock")
	b.low(p,yaw,Vector2(2.2,.24))

# ---- feast ---------------------------------------------------------------------------------------------
static func feast(b,glows):
	strings(b,[Vector2(54,51),Vector2(67,52),Vector2(80,52),Vector2(92,56)],glows)
	strings(b,[Vector2(55,78),Vector2(67,79),Vector2(80,79),Vector2(91,77)],glows)
	strings(b,[Vector2(67,52),Vector2(67.4,63),Vector2(67,79)],glows)
	# The treading vat stands in the middle, still half full.
	var p=Vector2(76,65)
	if b.open(p,[2.2,2.2],0.,.0):
		var g=shed(b,p)
		for k in 18:
			var a=k*TAU/18.
			g.box(Vector3(cos(a)*2.1,.6,sin(a)*2.1),Vector3(.12,1.2,.76),OAK[k%3],Vector3(0,-a,0))
		g.solid(Vector3(0,.8,0),Vector3(4.1,.1,4.1),"4d2136",1.,Vector3.ZERO,18)
		for k in 20:g.solid(Vector3(sin(k*2.4)*1.5,.9,cos(k*1.9)*1.5),Vector3(.4,.18,.4),"4d2f52" if k%3 else "6d7a35",.5,Vector3(0,k,0),6)
		for y in [.3,1.]:P.ring(g,Vector3(0,y,0),2.18,.05,P.RUST,18)
		g.box(Vector3(2.7,.3,0),Vector3(1.,.16,1.),OAK[1])
		b.low(p,0.,Vector2(1.9,1.9))
		glows.append([p.x,p.y,2.4,3.4,"ffc070"])
	# Boards of the dance floor with the band's chairs.
	p=Vector2(97,78)
	if b.open(p,[3.6,2.6],0.,.0):
		var g=shed(b,p)
		for k in 9:g.box(Vector3(-3.4+k*.85,.16,0),Vector3(.8,.2,5.),Color("9a7a52").darkened(.06*(k%3)))
		for k in 4:
			var q=Vector3(-2.4+k*1.6,.26,-1.4+.4*sin(k*3.))
			g.box(q+Vector3(0,.4,0),Vector3(.5,.06,.5),OAK[k%3],Vector3(0,k,1.4*float(k==2)))
			g.box(q+Vector3(0,.7,-.22),Vector3(.5,.6,.05),OAK[k%3],Vector3(0,k,1.4*float(k==2)))
		g.solid(Vector3(1.6,.6,.9),Vector3(.7,.9,.4),"a8602c",.8,Vector3(.9,.4,.3),9)

# ---- graves -------------------------------------------------------------------------------------------------
static func rest(b):
	for v in [[108,-117,.1,0],[128,-118,-.1,1],[138,-90,-.3,2]]:
		var p=vec(v)
		if not b.open(p,[1.9,1.9],v[2],.05):
			b.missed.append(["tomb",p])
			continue
		var g=shed(b,p,v[2])
		g.box(Vector3(0,.15,0),Vector3(3.8,.3,3.6),STONE[v[3]])
		g.box(Vector3(0,1.5,-.2),Vector3(3.,2.6,2.8),LIME[v[3]])
		g.box(Vector3(0,1.2,1.24),Vector3(1.1,1.9,.06),"22201d" if v[3]!=1 else "5f6f60")
		for s in [-1,1]:
			g.rod(Vector3(s*1.3,.3,1.5),Vector3(s*1.3,2.7,1.5),.17,LIME[2],.9,8)
			g.box(Vector3(s*.86,3.25,.1),Vector3(2.1,.16,3.7),TILE[v[3]],Vector3(0,0,-s*.42))
		g.box(Vector3(0,2.85,1.5),Vector3(3.1,.26,.4),LIME[1])
		face(g,[Vector3(-1.6,2.95,1.62),Vector3(1.6,2.95,1.62),Vector3(0,3.66,1.62)],LIME[0],Vector3.BACK)
		b.wall(p,v[2],Vector2(1.7,1.8))

# Stone piers and an iron leaf where a road leaves the valley.
static func pillars(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.
	for s in [-1,1]:
		var p=off(near.p,yaw,s*wide,0)
		var g=shed(b,p,yaw)
		for j in 5:g.box(Vector3(0,.3+j*.6,0),Vector3(1.1-.06*(j%2),.58,1.1-.06*(j%2)),STONE[(j+int(s))&3])
		g.box(Vector3(0,3.1,0),Vector3(1.4,.2,1.4),LIME[1])
		g.solid(Vector3(0,3.6,0),Vector3(.8,.8,.8),LIME[0],.7,Vector3.ZERO,10)
		var m=at(b,p,yaw)
		for k in 6:m.rod(Vector3(-s*(.7+k*.18),.1,.3+k*.36),Vector3(-s*(.7+k*.18),2.+.12*k,.3+k*.36),.04,"33343a",1.,5)
		m.rod(Vector3(-s*.7,1.9,.3),Vector3(-s*1.6,2.2,2.1),.05,"33343a",1.,5)
		b.wall(p,yaw,Vector2(.55,.55))

# ---- beyond ----------------------------------------------------------------------------------------------------
# A dry wall on the outline, then olives, cypress rows and more slopes.
static func edge(b):
	Town.round_(b,3.6,func(p,out,yaw,w,k,_i):
		var q=p+out*.4
		if b.area.road_gap(q)<1. or b.area.entries.any(func(e):return e.distance_to(q)<3.4):return
		var v=(k*7)%3
		Wild.lay(b,"rim wall %d"%v,func(g):course(g,v,1.1,false),q,yaw+(0. if out.y<0. else PI),"stock"))
	Wild.belt(b,6,3.9,func(p,free_,_out,row_):
		if b.rng.randf()<.24:return
		var h=Wild.ceiling(b,p,free_,b.rng.randf_range(4.2,6.6))
		var luck=b.rng.randf()
		if luck<.34 and h>2.2:cypress(b,p,h)
		elif luck<.74 and h>1.6:olive(b,p)
		elif luck<.9:Pine.shrub(b,p)
		elif row_>0:P.rock(earth(b,p,0.,b.area.height(p)),Vector3.ZERO,Vector3(1.3,.9,1.1),STONE[int(luck*90.)%4],luck*20.))
