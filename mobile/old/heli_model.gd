extends RefCounted
# The transport helicopter. One table of cross sections gives the intact skin,
# the rivets and panel lines on it, and the torn shell that is left after the
# crash, so the wreck is recognisably the same machine. Forward is +Z.
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const Garage=preload("res://old/garage.gd")
const COAT=Garage.COAT
const DEEP=Garage.DEEP
const PALE=Garage.PALE
const TRIM=Garage.TRIM
const DARK=Garage.DARK
const BLACK=Garage.BLACK
const SEAM="2f322c"
const BARE="8e897b"
const STRAP="b9a77c"
const PADS="6d6048"
const STENCIL="d6cba6"
enum { SAR, EVAC, GUNSHIP }
# z, belly y, then five points from the chine to the roof edge, then roof y.
const FRAMES=[
	[-2.55,-.42,.3,-.4,.5,-.2,.56,.2,.48,.6,.3,.78,.82],
	[-1.95,-.98,.68,-.95,1.,-.62,1.,-.01,.88,.78,.6,.98,1.02],
	[-1.14,-1.05,.76,-1.02,1.09,-.68,1.1,-.02,.98,.82,.68,1.03,1.07],
	[.2,-1.05,.76,-1.02,1.09,-.68,1.1,-.02,.98,.82,.68,1.03,1.07],
	[.95,-1.05,.76,-1.02,1.08,-.68,1.09,-.02,.97,.82,.66,1.02,1.06],
	[1.5,-1.05,.74,-1.02,1.03,-.68,1.04,-.04,.92,.74,.6,.94,.98],
	[2.2,-1.,.68,-.97,.95,-.66,.95,-.1,.84,.08,.5,.17,.2],
	[2.6,-.9,.56,-.86,.8,-.62,.8,-.22,.7,-.08,.4,0.,.02],
	[2.98,-.62,.3,-.6,.42,-.5,.42,-.34,.34,-.26,.2,-.22,-.2]]
const OPEN=[-1.14,.2]
static var meshes={}
static var paints={}

static func row(i,k):
	var f=FRAMES[i]
	if k<=0:return Vector2(0,f[1])
	if k>=6:return Vector2(0,f[12])
	return Vector2(f[2*k],f[2*k+1])

# A point of the skin: k runs from the keel (0) up the side to the roof (6).
static func pt(z,k,side):
	var i=0
	while i<FRAMES.size()-2 and z>FRAMES[i+1][0]:i+=1
	var u=clampf((z-FRAMES[i][0])/(FRAMES[i+1][0]-FRAMES[i][0]),0.,1.)
	var a=int(minf(floorf(k),5.))
	var v=row(i,a).lerp(row(i,a+1),k-a).lerp(row(i+1,a).lerp(row(i+1,a+1),k-a),u)
	return Vector3(v.x*side,v.y,z)

static func out(z,k,side):
	var a=floorf(minf(k,5.99))
	var up=pt(z,a+.98,side)-pt(z,a+.02,side)
	var along=pt(minf(z+.06,2.97),k,side)-pt(maxf(z-.06,-2.54),k,side)
	var n=along.cross(up).normalized()
	return n if n.dot(pt(z,k,side)-Vector3(0,-.05,z))>0. else -n

# Strip of paint between two points of the skin, folded over every edge.
static func line(g,z0,k0,z1,k1,side,wide,tint,off=.008):
	var cuts=[0.,1.]
	if absf(k1-k0)>.01:
		for k in range(1,6):
			var u=(k-k0)/(k1-k0)
			if u>.01 and u<.99:cuts.append(u)
	if absf(z1-z0)>.01:
		for f in FRAMES:
			var u=(f[0]-z0)/(z1-z0)
			if u>.01 and u<.99:cuts.append(u)
	cuts.sort()
	for i in cuts.size()-1:
		var m=(cuts[i]+cuts[i+1])*.5
		var n=out(lerpf(z0,z1,m),lerpf(k0,k1,m),side)
		var a=pt(lerpf(z0,z1,cuts[i]),lerpf(k0,k1,cuts[i]),side)+n*off
		var b=pt(lerpf(z0,z1,cuts[i+1]),lerpf(k0,k1,cuts[i+1]),side)+n*off
		var w=n.cross((b-a).normalized())*wide*.5
		Garage.face(g,[a-w,b-w,b+w,a+w],tint,n)

static func rivets(g,z0,k0,z1,k1,side,count,tint=BARE):
	for i in count:
		var u=(i+.5)/count
		var z=lerpf(z0,z1,u)
		var k=lerpf(k0,k1,u)
		var n=out(z,k,side)
		var p=pt(z,k,side)+n*.012
		var w=n.cross(Vector3.BACK).normalized()*.017
		var d=n.cross(w).normalized()*.017
		Garage.face(g,[p-w-d,p+w-d,p+w+d,p-w+d],tint,n)

# Chipped paint with a bright edge, always in the same places.
static func chips(g,z0,z1,k0,k1,side,count,salt=0.,size=.13):
	for i in count:
		var z=lerpf(z0,z1,.5+.5*sin(i*2.4+salt))
		var k=lerpf(k0,k1,.5+.5*cos(i*3.7+salt*1.7))
		var n=out(z,k,side)
		var p=pt(z,k,side)+n*.01
		var w=n.cross(Vector3.BACK).normalized()
		var d=n.cross(w).normalized()
		var l=size*(.5+absf(sin(i*1.9+salt)))
		var h=size*(.16+.2*absf(cos(i*2.7)))
		var ring=[]
		for j in 6:
			var a=j*TAU/6.
			var r=.6+.4*sin(j*2.7+i+salt)
			ring.append(p+d*cos(a)*l*r+w*sin(a)*h*r)
		Garage.face(g,ring,BARE if i%3 else "5b4a38",n)

static func block(g,z0,z1,k0,k1,side,tint,off=.006):
	for k in range(int(k0),int(ceilf(k1))):
		var a=maxf(k0,k)
		var b=minf(k1,k+1)
		var stops=[z0]
		for f in FRAMES:
			if f[0]>z0+.01 and f[0]<z1-.01:stops.append(f[0])
		stops.append(z1)
		for i in stops.size()-1:
			var n=out((stops[i]+stops[i+1])*.5,(a+b)*.5,side)
			Garage.face(g,[pt(stops[i],a,side)+n*off,pt(stops[i+1],a,side)+n*off,pt(stops[i+1],b,side)+n*off,pt(stops[i],b,side)+n*off],tint,n)

static func window(g,z0,z1,k0,k1,side,look=0,shift=0.):
	var n=out((z0+z1)*.5,(k0+k1)*.5,side)*.012
	var q=[pt(z0,k0,side)+n,pt(z1,k0,side)+n,pt(z1-shift,k1,side)+n,pt(z0,k1,side)+n]
	Garage.pane(g,q,n.normalized(),look,z0*3.)
	for i in 4:g.rod(q[i],q[(i+1)%4],.022,DARK,1.,4)

# ---- the intact machine

static func shell(g,low):
	for i in FRAMES.size()-1:
		var a=FRAMES[i][0]
		var b=FRAMES[i+1][0]
		for k in 6:
			for side in [-1,1]:
				# Doorways on both sides of the cabin.
				if a>=OPEN[0]-.01 and b<=OPEN[1]+.01 and k in [2,3]:continue
				var tint=DEEP if k<2 else (PALE if k>3 else COAT)
				Garage.face(g,[pt(a,k,side),pt(b,k,side),pt(b,k+1,side),pt(a,k+1,side)],tint,out((a+b)*.5,k+.5,side))
	var nose=[]
	for side in [-1,1]:
		for k in (range(0,7) if side>0 else range(5,0,-1)):nose.append(pt(2.98,k,side))
	Garage.face(g,nose,DEEP,Vector3.BACK)
	for side in [-1,1]:
		# Glass: chin bubble, windscreen, quarter light, crew door, roof lights.
		window(g,2.24,2.78,1.1,1.95,side)
		window(g,1.56,2.13,3.12,3.86,side,0,.42)
		window(g,.44,1.36,3.1,3.88,side)
		window(g,-1.84,-1.28,3.2,3.84,side)
		window(g,1.04,1.4,4.2,5.4,side)
		for pane in [[4.06,4.95],[5.07,5.93]]:
			var q=[pt(2.14,pane[0],side),pt(2.14,pane[1],side),pt(1.54,pane[1],side),pt(1.54,pane[0],side)]
			var n=(q[1]-q[0]).cross(q[3]-q[0]).normalized()
			if n.y<0.:n=-n
			for j in 4:q[j]+=n*.012
			Garage.pane(g,q,n,0,side*1.)
			for j in 4:g.rod(q[j],q[(j+1)%4],.026,DARK,1.,4)
		# Panel lines.
		for z in [-1.95,-1.22,.27,1.45]:line(g,z,.1,z,3. if z>.3 else 5.9,side,.03,SEAM)
		line(g,.36,1.2,.36,3.95,side,.028,SEAM)
		line(g,.36,1.2,1.45,1.2,side,.028,SEAM)
		line(g,-2.5,2.02,-1.2,2.02,side,.026,SEAM)
		line(g,1.45,2.02,2.9,2.02,side,.026,SEAM)
		line(g,2.2,3.,2.2,5.95,side,.03,SEAM)
		line(g,-1.9,4.9,.95,4.9,side,.026,SEAM)
		# Door rails with their stops, sill plate and boarding scuffs.
		g.rod(pt(-2.1,2.06,side)+Vector3(side*.05,0,0),pt(.26,2.06,side)+Vector3(side*.05,0,0),.028,DARK,1.,5)
		g.rod(pt(-2.05,4.,side)+Vector3(side*.05,.02,0),pt(.26,4.,side)+Vector3(side*.05,.02,0),.026,DARK,1.,5)
		block(g,OPEN[0],OPEN[1],1.62,2.,side,BARE)
		# Crew door handle, hinges, step.
		var h=pt(.52,2.72,side)
		g.box(h+Vector3(side*.03,0,0),Vector3(.05,.045,.2),DARK)
		if not low:
			for k in [2.3,3.0]:g.box(pt(1.42,k,side)+Vector3(side*.02,0,0),Vector3(.05,.1,.06),DARK)
			rivets(g,-2.4,2.16,-1.24,2.16,side,8)
			rivets(g,.42,1.34,1.4,1.34,side,8)
			rivets(g,1.52,2.14,2.86,2.14,side,9)
			rivets(g,-1.86,5.02,.9,5.02,side,18)
			for z in [-1.86,-1.3,.3,1.52]:rivets(g,z,1.1,z,2.9 if z>.2 else 3.1,side,9)
			rivets(g,2.28,3.1,2.28,5.8,side,7)
			chips(g,-1.9,1.4,1.05,2.4,side,11,side*1.3)
			chips(g,1.5,2.8,2.1,3.2,side,7,side*2.+3.)
			chips(g,-1.9,1.,4.1,5.6,side,8,side+5.)
			# Fuel filler, vents, static ports.
			var f=pt(-1.6,2.55,side)
			g.rod(f,f+Vector3(side*.03,0,0),.1,BARE,1.,10)
			g.rod(f,f+Vector3(side*.045,0,0),.05,DARK,1.,8)
			for j in 5:line(g,1.62+j*.07,2.3,1.62+j*.07,2.62,side,.028,SEAM,.01)
		# Navigation light, door mirror, cockpit step.
		g.solid(pt(.1,1.05,side)+Vector3(side*.06,-.02,0),Vector3(.09,.08,.16),"ff5a34" if side<0 else "8fe06a",.8)
		g.rod(pt(1.6,2.7,side),pt(1.6,2.7,side)+Vector3(side*.34,.26,.12),.02,DARK,1.,4)
		g.solid(pt(1.6,2.7,side)+Vector3(side*.36,.3,.12),Vector3(.13,.24,.07),DARK,.9)
	# Windscreen post, wipers, wire cutter, pitots, hood panel.
	g.rod(pt(2.16,6,1)+Vector3(0,.02,0),pt(1.52,6,1)+Vector3(0,.02,0),.045,DARK,1.,5)
	for side in [-1,1]:
		g.rod(Vector3(side*.12,.22,2.2),Vector3(side*.42,.6,1.88),.014,BLACK,1.,4)
		g.rod(Vector3(side*.26,-.16,2.86),Vector3(side*.26,-.12,3.24),.02,BARE,.6,5)
	Garage.face(g,[Vector3(-.03,.98,1.4),Vector3(.03,.98,1.4),Vector3(.03,1.3,1.16),Vector3(-.03,1.3,1.16)],DARK,Vector3(1,0,0))
	Garage.face(g,[Vector3(-.03,.98,1.4),Vector3(.03,.98,1.4),Vector3(.03,1.3,1.16),Vector3(-.03,1.3,1.16)],DARK,Vector3(-1,0,.2))
	# Searchlight, landing light and belly aerials.
	g.solid(Vector3(0,-1.02,2.05),Vector3(.3,.24,.3),DARK,.8)
	g.rod(Vector3(0,-1.04,2.12),Vector3(0,-1.1,2.36),.13,"3f423f",1.1,10)
	g.rod(Vector3(0,-1.1,2.36),Vector3(0,-1.11,2.39),.11,"fff0c4",1.,10)
	for side in [-1,1]:Garage.lamps(g,Vector3(side*.2,-.46,2.98),Vector3(.18,.12,.05),Garage.LAMP)
	g.box(Vector3(0,-1.18,-.5),Vector3(.03,.26,.22),BLACK,Vector3(-.3,0,0))

# Floor, bulkheads, fold-down seats and harness seen through the doorway.
static func cabin(g,kind,low):
	g.box(Vector3(0,-.76,-.42),Vector3(1.98,.1,1.6),"66624f")
	if not low:
		for i in 7:g.box(Vector3(0,-.7,-1.1+i*.21),Vector3(1.9,.012,.05),"2f302c")
	g.box(Vector3(0,.1,-1.19),Vector3(1.96,1.6,.05),"4c4637")
	g.box(Vector3(0,.1,.25),Vector3(1.96,1.6,.05),"3f3f38")
	g.box(Vector3(0,.94,-.46),Vector3(1.5,.05,1.4),"3a3933")
	for x in [-.64,0.,.64]:
		Garage.chair(g,x,-.62,-.82,false,.54,PADS)
		for side in [-1,1]:
			g.rod(Vector3(x+side*.22,-.7,-.62),Vector3(x+side*.24,-.52,-.62),.018,DARK,1.,4)
			if low:continue
			# Shoulder straps meeting at the buckle.
			Garage.face(g,[Vector3(x+side*.17,.12,-.93),Vector3(x+side*.23,.12,-.93),Vector3(x+side*.05,-.38,-.72),Vector3(x,-.38,-.72)],STRAP,Vector3(0,.4,1))
		if not low:g.box(Vector3(x,-.4,-.7),Vector3(.12,.09,.04),"c9a03c")
	if not low:
		# Quilted soundproofing on the rear bulkhead.
		for i in 7:g.box(Vector3(-.84+i*.28,.42,-1.155),Vector3(.02,.7,.015),"2f2b22")
		for i in 3:g.box(Vector3(0,.18+i*.24,-1.155),Vector3(1.8,.02,.015),"2f2b22")
		for side in [-1,1]:g.rod(Vector3(side*.86,-.7,.18),Vector3(side*.84,.9,.18),.025,"c9a03c",1.,5)
	match kind:
		EVAC:
			g.box(Vector3(.1,-.62,-.12),Vector3(1.5,.07,.46),"b5552f")
			for z in [-.32,.1]:g.rod(Vector3(-.78,-.6,z),Vector3(.98,-.6,z),.025,BARE,1.,5)
			g.box(Vector3(.62,.36,.2),Vector3(.42,.34,.07),"d9cfb4")
			g.box(Vector3(.62,.36,.16),Vector3(.07,.22,.02),"b0402c")
			g.box(Vector3(.62,.36,.16),Vector3(.22,.07,.02),"b0402c")
		_:P.crate(g,Vector3(.5,-.7,-.06),Vector3(.7,.34,.4),"5c6040",.1)

static func door(g,kind,low):
	# Drawn on the port side around the middle of the closed door.
	for part in [[Vector3(0,-.46,0),Vector3(.06,.67,1.33),Vector3.ZERO],[Vector3(.055,.28,0),Vector3(.06,.84,1.33),Vector3(0,0,-.14)]]:
		g.box(part[0],part[1],COAT,part[2])
	for z in [-.32,.32]:
		var q=[]
		for v in [[.0,-.27],[.0,.27],[.5,.27],[.5,-.27]]:q.append(Vector3(-.036+.055+(v[0]-.24)*.14,.04+v[0],z+v[1]))
		Garage.pane(g,q,Vector3(-1,.12,0).normalized(),0,z)
		for j in 4:g.rod(q[j],q[(j+1)%4],.022,DARK,1.,4)
	g.box(Vector3(-.06,-.24,-.5),Vector3(.05,.05,.2),DARK)
	for z in [-.5,.5]:
		g.box(Vector3(-.02,-.8,z),Vector3(.09,.07,.12),DARK)
		g.box(Vector3(.1,.72,z),Vector3(.09,.07,.12),DARK)
	for z in [-.6,.6]:g.box(Vector3(-.034,-.46,z),Vector3(.012,.62,.025),SEAM)
	for y in [-.14,-.76]:g.box(Vector3(-.034,y,0),Vector3(.012,.025,1.24),SEAM)
	if kind==EVAC:
		g.box(Vector3(-.036,-.46,0),Vector3(.016,.46,.15),TRIM)
		g.box(Vector3(-.036,-.46,0),Vector3(.017,.15,.46),TRIM)
	else:
		Garage.letters(g,"07" if kind==SAR else "21",Vector3(-.036,-.45,.1),Vector3(0,0,1),Vector3.UP,.34,STENCIL)
	if low:return
	for i in 9:
		for y in [-.2,-.7]:g.box(Vector3(-.034,y,-.54+i*.135),Vector3(.014,.026,.026),BARE)
	for i in 6:g.box(Vector3(-.0325,-.56+.2*sin(i*2.3),.46*cos(i*1.7)),Vector3(.006,.03+.03*absf(sin(i*3.)),.12+.1*absf(cos(i))),BARE,Vector3(.4*sin(i*4.),0,0))

static func skid(g,side,low):
	g.rod(Vector3(0,-1.52,-2.06),Vector3(0,-1.52,2.1),.088,"4d4f49",1.,8)
	P.tube(g,[Vector3(0,-1.52,2.1),Vector3(0,-1.46,2.4),Vector3(0,-1.28,2.62)],.082,"4d4f49",8)
	g.rod(Vector3(0,-1.6,-1.8),Vector3(0,-1.6,1.9),.045,BARE,1.,4)
	for z in [1.3,-1.14]:
		P.tube(g,[Vector3(0,-1.5,z),Vector3(-side*.16,-1.3,z),Vector3(-side*.5,-1.08,z),Vector3(-side*.8,-1.,z)],.07,"4d4f49",7)
		g.rod(Vector3(0,-1.52,z-.13),Vector3(0,-1.52,z+.13),.115,DARK,1.,8)
	g.box(Vector3(-side*.02,-1.18,.12),Vector3(.3,.05,1.24),"4b4c45")
	for z in [-.36,.6]:g.rod(Vector3(-side*.02,-1.18,z),Vector3(-side*.34,-1.02,z),.03,DARK,1.,5)
	if low:return
	for i in 9:g.box(Vector3(-side*.02,-1.15,-.42+i*.135),Vector3(.27,.012,.05),BLACK)
	P.ring(g,Vector3(0,-1.42,-1.95),.07,.018,BARE,8,Vector3.RIGHT)

# Engine deck: cowling, intakes, latches, louvres, exhausts and mast fairing.
const DECK=[[-2.55,.3,.84,.1],[-2.2,.52,.92,.42],[-1.3,.72,1.,.58],[-.2,.74,1.02,.6],[.62,.66,1.02,.5],[1.02,.46,1.03,.12]]
static func deck(g,low,drop=0.):
	for i in DECK.size()-1:
		var a=DECK[i]
		var b=DECK[i+1]
		for side in [-1,1]:
			var ring=func(s):return [Vector3(side*s[1],s[2]-.04+drop,s[0]),Vector3(side*s[1]*.97,s[2]+s[3]*.6+drop,s[0]),Vector3(side*s[1]*.68,s[2]+s[3]+drop,s[0]),Vector3(0,s[2]+s[3]*1.05+drop,s[0])]
			var u=ring.call(a)
			var v=ring.call(b)
			for k in 3:Garage.face(g,[u[k],v[k],v[k+1],u[k+1]],[DEEP,COAT,PALE][k],[Vector3(side,0,0),Vector3(side,1,0),Vector3(0,1,0)][k])
			if i==1 or i==2:
				# Latches and hinge line of the access doors.
				g.box((u[1]+v[1])*.5+Vector3(side*.01,0,0),Vector3(.03,.03,.86),SEAM)
				if not low:
					for z in [-.32,.32]:g.box((u[1]+v[1])*.5+Vector3(side*.02,-.1,z),Vector3(.03,.09,.05),BARE)
			if i<4:g.rod(v[0]+Vector3(side*.005,0,0),v[1],.014,SEAM,1.,3)
	for side in [-1,1]:
		for i in (4 if low else 8):
			var p=Vector3(side*.725,1.2+drop,-1.12+i*.1*(2. if low else 1.))
			g.box(p,Vector3(.03,.26,.045),BLACK,Vector3(0,side*.5,0))
		# Intake with a guard.
		g.solid(Vector3(side*.62,1.3+drop,.56),Vector3(.44,.42,.56),DEEP,.86,Vector3(-.06,0,0))
		g.box(Vector3(side*.62,1.3+drop,.85),Vector3(.34,.3,.03),"161718")
		for i in (2 if low else 4):g.box(Vector3(side*.62,1.19+i*.075*(2. if low else 1.)+drop,.872),Vector3(.33,.014,.014),BARE)
		if not low:
			for i in 3:g.box(Vector3(side*.62-.1+i*.1,1.3+drop,.872),Vector3(.014,.29,.014),BARE)
		# Exhaust stub, bent outwards, blued by heat.
		g.rod(Vector3(side*.44,1.3+drop,-1.72),Vector3(side*.56,1.36+drop,-2.36),.21,"6a5444",1.,10)
		g.rod(Vector3(side*.56,1.36+drop,-2.36),Vector3(side*.68,1.4+drop,-2.66),.215,"51413a",1.08,10)
		g.rod(Vector3(side*.68,1.4+drop,-2.66),Vector3(side*.684,1.401+drop,-2.67),.185,"121212",1.,10)
		if not low:P.ring(g,Vector3(side*.56,1.36+drop,-2.36),.225,.018,"8a6a4a",10,Vector3(side*.2,.06,-1.))
	# Oil cooler grille, mast fairing and the beacon.
	for i in (4 if low else 7):g.box(Vector3(0,1.62+drop-.0*i,-1.24+i*.1*(1.8 if low else 1.)),Vector3(.7,.03,.05),SEAM)
	g.solid(Vector3(0,1.7+drop,-.2),Vector3(.86,.22,1.04),DEEP,.7)
	g.rod(Vector3(0,1.7+drop,-.2),Vector3(0,2.02+drop,-.2),.11,"77736a",1.,9)
	g.solid(Vector3(0,1.6+drop,-1.62),Vector3(.15,.16,.15),"ff4a30",.7)

# Tail boom, stabiliser, fin and gearbox. "torn" gives the piece that breaks off.
static func boom(g,kind,low,torn=false):
	var c=func(z):return Vector3(0,lerpf(.2,.86,(z+2.4)/-5.),z)
	var r=func(z):return lerpf(.5,.17,(z+2.4)/-5.)
	var from=-2.42 if not torn else -2.7
	var stops=[from,-3.7,-4.9,-6.1,-7.4]
	for i in 4:
		var a=stops[i]
		var b=stops[i+1]
		g.rod(c.call(a),c.call(b),r.call(a),COAT if i%2 else DEEP.lerp(COAT,.7),r.call(b)/r.call(a),10)
		if i>0:g.rod(c.call(a+.02),c.call(a-.02),r.call(a)+.006,SEAM,1.,10)
	g.rod(c.call(-5.2),c.call(-5.55),r.call(-5.2)+.008,TRIM,r.call(-5.55)/r.call(-5.2),10)
	# Drive shaft cover along the spine, with clamps.
	var spine=func(z):return c.call(z)+Vector3(0,r.call(z)*.93+.05,0)
	for i in 4:g.rod(spine.call(stops[i]),spine.call(stops[i+1]),.1 if i<2 else .08,DEEP,1.,6)
	for i in (3 if low else 8):
		var z=lerpf(from-.3,-7.1,i/7.*(2.3 if low else 1.))
		g.box(spine.call(z),Vector3(.23,.17,.05),DARK)
	for side in [-1,1]:
		var word=["SAR 07","RESCUE","ARMY 21"][kind]
		var z=-4.28
		var n=Vector3(side,.0,0)
		Garage.letters(g,word,c.call(z)+n*(r.call(-3.72)+.014),Vector3(0,.13,-side).normalized() if side>0 else Vector3(0,-.13,1).normalized(),Vector3(0,1,.13).normalized() if side>0 else Vector3(0,1,.13).normalized(),.3,TRIM if kind==EVAC else STENCIL)
		if not low:
			for i in 14:
				var q=-2.8-i*.32
				g.box(c.call(q)+Vector3(side*r.call(q)*.9,-r.call(q)*.3,0),Vector3(.03,.03,.03),BARE)
			# Soot drawn back from the exhaust.
			for i in 4:P.scab(g,c.call(-2.9-i*.5)+Vector3(side*r.call(-3.)*.55,r.call(-2.9-i*.5)*.8+.01,0),.62,.17,"47463a",i+side,0.)
		if torn and side>0:
			g.rod(c.call(-6.),c.call(-6.)+Vector3(.44,-.02,.05),.06,DARK,.5,5)
			continue
		var s=P.turn(g,c.call(-6.05)+Vector3(side*.2,-.05,0),Vector3(0,0,side*(.35 if torn else .02)))
		g.solid(Vector3(side*.72,0,0),Vector3(1.44,.075,.58),COAT,.9,Vector3.ZERO,4)
		g.box(Vector3(side*.7,.042,-.2),Vector3(1.36,.012,.022),SEAM)
		g.box(Vector3(side*1.42,.02,-.02),Vector3(.06,.24,.66),TRIM)
		g.box(Vector3(side*.7,.04,.2),Vector3(1.3,.012,.05),BLACK)
		g.frame=s
	# Swept fin.
	var fin=[Vector2(-6.95,.98),Vector2(-7.5,2.66),Vector2(-8.02,2.66),Vector2(-7.86,.72),Vector2(-7.2,.55)]
	for side in [-1,1]:
		var low_side=[]
		for v in fin:low_side.append(Vector3(side*.075,v.y,v.x))
		Garage.face(g,low_side,COAT,Vector3(side,0,0))
		var band=[]
		for v in [Vector2(-7.32,2.1),Vector2(-7.5,2.66),Vector2(-8.02,2.66),Vector2(-7.975,2.1)]:band.append(Vector3(side*.082,v.y,v.x))
		Garage.face(g,band,TRIM,Vector3(side,0,0))
		g.box(Vector3(side*.08,1.4,-7.62),Vector3(.012,.03,.5),SEAM,Vector3(.1,0,0))
		if not low:
			for i in 6:g.box(Vector3(side*.082,1.05+i*.18,-7.12-i*.058),Vector3(.014,.026,.026),BARE)
	for i in fin.size():
		var a=fin[i]
		var b=fin[(i+1)%fin.size()]
		g.rod(Vector3(0,a.y,a.x),Vector3(0,b.y,b.x),.078,DEEP,1.,6)
	g.solid(Vector3(-.14,2.11,-7.61),Vector3(.3,.24,.26),DARK,.9)
	g.solid(Vector3(0,2.76,-7.78),Vector3(.12,.14,.2),"ff4a30",.7)
	# Tail bumper and trailing aerial.
	P.tube(g,[Vector3(0,.62,-7.2),Vector3(0,.2,-7.5),Vector3(0,.22,-7.95)],.035,DARK,5)
	if not torn and not low:
		for side in [-1,1]:
			g.rod(Vector3(side*.34,.72,-2.7),Vector3(side*.22,1.06,-5.9),.009,BLACK,1.,3)
	if torn:
		# Ragged end: peeled skin, stringers and the sheared shaft.
		var e=c.call(from)
		g.rod(e+Vector3(0,0,.01),e+Vector3(0,.0,.03),r.call(from)*.93,"171514",1.,10)
		for j in 9:
			var a=j*TAU/9.+.2
			var d=Vector3(cos(a),sin(a),0)*r.call(from)
			var length=.22+.3*absf(sin(j*2.3))
			var w=Vector3(-sin(a),cos(a),0)*.15
			var tip=e+d*(1.05+.24*sin(j*1.7))+Vector3(0,0,length)
			Garage.face(g,[e+d-w,e+d+w,tip],DEEP,d)
			Garage.face(g,[e+d-w,e+d+w,tip],"3a3532",-d)
			if j%2:g.rod(e+d*.9,e+d*.8+Vector3(0,.05*sin(j),length+.2),.02,"6b5a4c",.7,4)
		g.rod(e+Vector3(0,r.call(from)+.03,-.1),e+Vector3(.06,r.call(from)+.1,.5),.05,BARE,.8,6)

static func hull(g,kind,low):
	shell(g,low)
	cabin(g,kind,low)
	deck(g,low)
	boom(g,kind,low)
	for side in [-1,1]:
		var old=P.turn(g,Vector3(side*1.24,0,0))
		skid(g,side,low)
		g.frame=old
	# The starboard door is slid back and stays there.
	var turn=P.turn(g,Vector3(1.19,.142,-1.76),Vector3(0,PI,0))
	door(g,kind,low)
	g.frame=turn
	if kind==EVAC or kind==SAR:
		# Rescue hoist over the port door.
		g.rod(Vector3(-.7,1.06,.12),Vector3(-1.42,1.12,.12),.055,"4d4f49",1.,7)
		g.solid(Vector3(-1.38,1.12,.12),Vector3(.24,.22,.42),"b98f3a" if kind==SAR else TRIM,.86)
		g.rod(Vector3(-1.42,1.02,.12),Vector3(-1.42,.76,.12),.012,BLACK,1.,4)
		g.solid(Vector3(-1.42,.72,.12),Vector3(.07,.1,.07),"b98f3a",.6)
	if kind==GUNSHIP:
		for side in [-1,1]:
			g.box(Vector3(1.4*side,-.52,.5),Vector3(.9,.1,.5),DEEP,Vector3(0,0,side*-.08))
			g.rod(Vector3(side*1.02,-.9,.5),Vector3(side*1.6,-.54,.5),.04,DARK,1.,5)
			g.rod(Vector3(side*1.68,-.74,-.24),Vector3(side*1.68,-.74,1.16),.25,"5c6040",1.,10)
			g.rod(Vector3(side*1.68,-.74,1.16),Vector3(side*1.68,-.74,1.19),.22,"1d1e1d",1.,10)
			for j in 6:g.rod(Vector3(side*1.68+.13*cos(j*TAU/6.),-.74+.13*sin(j*TAU/6.),1.1),Vector3(side*1.68+.13*cos(j*TAU/6.),-.74+.13*sin(j*TAU/6.),1.24),.045,"b0402c",.3,6)
		# Door gun on its pintle, muzzle where gunship.gd draws the flash.
		g.rod(Vector3(-1.04,-.7,.0),Vector3(-1.08,.16,.06),.04,DARK,1.,6)
		g.box(Vector3(-1.12,.24,.1),Vector3(.12,.17,.52),"34363a")
		g.rod(Vector3(-1.14,.28,.34),Vector3(-1.2,.32,.86),.035,"232528",1.,7)
		g.box(Vector3(-.94,.18,.08),Vector3(.2,.22,.26),"6b6a48")

static func rotor(g,low):
	g.solid(Vector3(0,.02,0),Vector3(.46,.2,.46),"6d6a62",.9)
	g.solid(Vector3(0,.18,0),Vector3(.24,.14,.24),DARK,.7)
	P.ring(g,Vector3(0,-.2,0),.27,.035,"85807a",10)
	for j in 4:
		var a=j*PI*.5
		g.at(Vector3.ZERO,a)
		# Grip, damper, pitch link and drooping blade with a worn leading edge.
		g.box(Vector3(0,.02,.44),Vector3(.2,.12,.62),"5f5f58")
		g.rod(Vector3(0,.04,.3),Vector3(0,.12,.3),.075,"a08c62",1.,7)
		g.rod(Vector3(0,.04,.62),Vector3(0,.12,.62),.06,"a08c62",1.,7)
		g.rod(Vector3(.24,-.19,.12),Vector3(.2,.04,.5),.025,BARE,1.,5)
		g.rod(Vector3(-.17,.04,.2),Vector3(-.13,.05,.74),.034,DARK,1.,5)
		blade(g,.7,5.86,low)
	g.at()

static func blade(g,from,to,low,bend=0.):
	var parts=3 if low else 5
	for i in parts:
		var u=float(i)/parts
		var v=float(i+1)/parts
		var a=lerpf(from,to,u)
		var b=lerpf(from,to,v)
		var y=func(s):return .03-.16*s*s+bend*s*s
		var q=[]
		for w in [[-.17,a,u],[.17,a,u],[.17,b,v],[-.17,b,v]]:q.append(Vector3(w[0],y.call(w[2])+w[0]*lerpf(.2,.04,w[2]),w[1]))
		var tint="2f3231" if i%2 else "34373a"
		Garage.face(g,q,tint,Vector3.UP)
		Garage.face(g,q.map(func(p):return p-Vector3(0,.035,0)),"232527",Vector3.DOWN)
		for e in [[0,3],[1,2]]:g.rod(q[e[0]]-Vector3(0,.017,0),q[e[1]]-Vector3(0,.017,0),.022,"6f6c62" if e[0] else "26282a",1.,4)
		if i==parts-1:
			for band in [[.62,.8,"d9a13f"],[.8,1.,"a4402c"]]:
				var t=[q[0].lerp(q[3],band[0]),q[1].lerp(q[2],band[0]),q[1].lerp(q[2],band[1]),q[0].lerp(q[3],band[1])]
				Garage.face(g,t.map(func(p):return p+Vector3(0,.006,0)),band[2],Vector3.UP)

static func fan(g,low):
	g.solid(Vector3(0,.02,0),Vector3(.2,.16,.2),"6d6a62",.8)
	for j in (3 if low else 4):
		g.at(Vector3.ZERO,j*TAU/(3. if low else 4.))
		g.box(Vector3(0,0,.16),Vector3(.09,.07,.2),DARK)
		g.box(Vector3(0,0,.62),Vector3(.16,.035,.78),"34373a",Vector3(0,0,.12))
		g.box(Vector3(0,0,.94),Vector3(.165,.042,.14),"d9a13f",Vector3(0,0,.12))
	g.at()

# ---- the wreck

# Moves triangles near a point, like Garage.crush but at any height.
static func crush(g,at,r,push,rough=.3):
	var v=g.vertices
	var n=g.normals
	for i in range(0,v.size(),3):
		var moved=false
		for j in 3:
			var p=v[i+j]
			var d=(p-at).length()
			if d>=r:continue
			var t=1.-d/r
			t=t*t*(3.-2.*t)
			var wave=sin(p.x*9.1+p.z*7.3)*cos(p.y*8.7+p.x*4.1)
			v[i+j]=p+push*t*(1.+rough*wave)+Vector3(wave*.06,rough*.14*sin(p.z*11.+p.x*6.),wave*.05)*t
			moved=true
		if moved:
			var normal=(v[i+2]-v[i]).cross(v[i+1]-v[i]).normalized()
			for j in 3:n[i+j]=normal
	g.vertices=v
	g.normals=n

# How much of the skin is gone at a point. Above zero there is only frame.
static func burn(z,k,side):
	var b=-.62+.36*smoothstep(.9,1.7,z)+.2*float(side<0)+.16*k-.05*k*float(z<-1.2)
	if z>1.4 and k>3.:b+=.6
	return b+.34*sin(z*5.3+k*2.1+side*1.7)*cos(k*3.1-z*2.2)+.16*sin(z*13.+k*7.)

static func wreck(g,low):
	var rib="4d4944"
	var step=.36 if low else .24
	# What is left of the skin: scorched outside, black inside, torn along the edge.
	for side in [-1,1]:
		for i in int(ceilf(5.4/step)):
			var a=-2.5+i*step
			var b=minf(2.97,a+step)
			for h in 12:
				var k=h*.5
				var hole=[burn(a,k,side)>0.,burn(b,k,side)>0.,burn(b,k+.5,side)>0.,burn(a,k+.5,side)>0.]
				if a>OPEN[0]-.2 and b<OPEN[1]+.25 and k>=2. and k<4.:continue
				var gone=hole.count(true)
				if gone>2:continue
				var q=[pt(a,k,side),pt(b,k,side),pt(b,k+.5,side),pt(a,k+.5,side)]
				if gone>0:
					var keep=[]
					for j in 4:
						if not hole[j]:keep.append(q[j])
						else:keep.append(q[j].lerp(q[(j+2)%4],.38+.4*absf(sin(i*2.3+h*1.9+j))))
					q=keep
				var n=out((a+b)*.5,k+.25,side)
				Garage.face(g,q,(DEEP if k<2. else COAT) if gone==0 else "302c2a",n)
				Garage.face(g,q.map(func(p):return p-n*.02),"1f1c1b",-n)
	# Bare hoops and stringers of the cockpit and cabin.
	for z in [-1.95,-1.3,-.5,.3,.95,1.5,1.86,2.2,2.6]:
		for side in [-1,1]:
			var last=null
			for h in 13:
				var k=h*.5
				if z in [1.5,.3] and side<0 and h in [7,8] or z==1.86 and h>10:
					last=null
					continue
				var p=pt(z,k,side)*Vector3(.975,.975,1.)
				if last!=null:g.rod(last,p,.038 if z in [-1.95,.3,1.5] else .027,rib if h%3 else "6e5a49",1.,4)
				last=p
	for side in [-1,1]:
		for k in [1.,2.,3.,4.,5.]:
			for i in 7:
				if (i*3+int(k)*2+int(side>0))%7==2:continue
				var z=-1.95+i*.65
				g.rod(pt(z,k,side)*Vector3(.97,.97,1.),pt(minf(2.6,z+.65),k,side)*Vector3(.97,.97,1.),.024,rib if i%2 else "5c4c40",1.,4)
	# Floor with its beams, burnt seats, panel, sticks and pedals.
	g.box(Vector3(0,-.82,.3),Vector3(1.86,.07,4.),"2b2726")
	for i in 9:g.box(Vector3(0,-.77,-1.5+i*.45),Vector3(1.84,.05,.05),"48403a")
	for side in [-1,1]:
		Garage.chair(g,side*.5,-.72,1.02,true,.56)
		g.solid(Vector3(side*.5,-.62,1.02),Vector3(.5,.12,.46),"2f2521",.8)
		P.tube(g,[Vector3(side*.46,-.76,1.5),Vector3(side*.45,-.5,1.52),Vector3(side*.42,-.28,1.42)],.025,"5b524a",5)
		g.solid(Vector3(side*.42,-.24,1.41),Vector3(.09,.14,.08),"1e1c1b",.8)
		for j in 2:g.box(Vector3(side*(.38+.22*j),-.62,2.02),Vector3(.14,.16,.04),"5b524a",Vector3(-.5,0,0))
	for x in [-.62,0.,.62]:Garage.chair(g,x,-.76,-.8,true,.54)
	g.box(Vector3(.04,-.3,1.94),Vector3(1.34,.4,.22),"2c2928",Vector3(.16,-.07,.05))
	g.box(Vector3(.0,-.52,1.42),Vector3(.26,.4,.9),"262322",Vector3(0,0,.04))
	for i in (4 if low else 9):
		var p=Vector3(-.5+i*.13*(2. if low else 1.),-.24+.09*(i%2),1.83)
		g.rod(p,p+Vector3(0,.0,-.03),.05,["7b7466","a0824e","52504a"][i%3],1.,7)
	# Gearbox and stub mast standing in an open engine bay.
	g.solid(Vector3(0,.82,-.28),Vector3(.72,.5,.8),"3c3936",.76)
	for j in 6:g.box(Vector3(.37*cos(j*TAU/6.),.92,-.28+.4*sin(j*TAU/6.)),Vector3(.07,.4,.07),"5b524a")
	g.rod(Vector3(0,1.,-.26),Vector3(-.12,1.52,-.36),.12,"6f685e",.9,9)
	g.rod(Vector3(-.12,1.52,-.36),Vector3(-.2,1.64,-.4),.17,"4a4641",.6,7)
	g.box(Vector3(0,.96,-1.1),Vector3(1.3,.06,1.5),"2b2726",Vector3(.05,0,.04))
	g.rod(Vector3(.36,1.12,-.86),Vector3(.44,1.06,-1.8),.24,"4e4843",.9,10)
	for i in (2 if low else 5):g.rod(Vector3(.37+.016*i,1.115-.012*i,-.95-.17*i),Vector3(.372+.016*i,1.114-.012*i,-1.-.17*i),.258,"7a5a41" if i%2 else "655d55",1.,10)
	# Cables, hoses, hanging insulation.
	for i in (4 if low else 10):
		var x=sin(i*2.4)*.8
		var z=-1.7+i*.36*(2.2 if low else 1.)
		P.tube(g,[Vector3(x,.9,z),Vector3(x*1.05,.55,z+.12*sin(i)),Vector3(x*.9+.1,.2-.2*absf(cos(i*1.7)),z+.2*cos(i*2.))],.016,["1f1c1b","6b3a2a","4b443d"][i%3],4)
	# Fused debris on the floor and around the belly.
	for i in (6 if low else 14):
		g.solid(Vector3(sin(i*2.4)*.8,-.72,-1.6+i*.28*(2. if low else 1.)),Vector3(.2+.16*absf(sin(i)),.1+.1*absf(cos(i*2.)),.26),["332e2b","5d4636","272321"][i%3],.5,Vector3(.2*sin(i),i*1.3,0),6)
	# Nose folded in, roof stove in to port, belly squashed.
	crush(g,Vector3(.1,-.35,3.),1.25,Vector3(-.16,.26,-.62),.5)
	crush(g,Vector3(-.7,1.05,1.),1.35,Vector3(.22,-.46,-.1),.45)
	crush(g,Vector3(.9,.9,-1.7),1.,Vector3(-.2,-.26,.16),.5)
	crush(g,Vector3(-1.1,-1.,-.6),1.1,Vector3(.24,.14,0),.4)

# ---- the pieces thrown clear, drawn around their own middle

static func turbine(g):
	g.rod(Vector3(0,0,-.76),Vector3(0,0,.5),.36,"57514b",.94,12)
	for j in 6:g.rod(Vector3(0,0,j*.2-.72),Vector3(0,0,j*.2-.655),.385-.008*j,"8d877b" if j%2 else "6d4f3c",1.,12)
	g.rod(Vector3(0,0,.5),Vector3(0,0,.86),.3,"6d5a4c",.7,12)
	g.rod(Vector3(0,0,-.76),Vector3(0,0,-.79),.31,"141313",1.,12)
	for j in 10:
		var d=Vector3(cos(j*TAU/10.),sin(j*TAU/10.),0)
		Garage.face(g,[Vector3(0,0,-.8),d*.29+Vector3(0,0,-.81),(d+Vector3(-d.y,d.x,0)*.3)*.27+Vector3(0,0,-.8)],"9a9386",Vector3.FORWARD)
	for j in 4:
		var d=Vector3(cos(j*1.7),sin(j*1.7),0)
		P.tube(g,[d*.38+Vector3(0,0,-.5),d*.47+Vector3(0,0,0),d*.36+Vector3(0,0,.48)],.026,["7a4a32","4b443d"][j%2],4)

static func cowling(g):
	# The roof of the engine deck in one bent sheet, seen from both sides.
	var top=Geo.new()
	for i in range(1,DECK.size()-1):
		var a=DECK[i]
		var b=DECK[i+1]
		for side in [-1,1]:
			for k in 2:
				var ring=func(s):return [Vector3(side*s[1]*.97,s[3]*.6-.4,s[0]+.7),Vector3(side*s[1]*.68,s[3]-.4,s[0]+.7),Vector3(0,s[3]*1.05-.4,s[0]+.7)]
				var u=ring.call(a)
				var v=ring.call(b)
				var n=Vector3(side*(1-k),1,0)
				Garage.face(top,[u[k],v[k],v[k+1],u[k+1]],COAT if k==0 else PALE,n)
				Garage.face(top,[u[k],v[k],v[k+1],u[k+1]].map(func(p):return p-Vector3(0,.025,0)),"3a3733",-n)
	for i in 6:top.box(Vector3(0,.21,-.6+i*.12),Vector3(.7,.03,.05),SEAM)
	for side in [-1,1]:
		for i in 4:top.box(Vector3(side*.66,-.05,-.5+i*.34),Vector3(.04,.08,.06),BARE)
	crush(top,Vector3(.5,.1,.7),1.,Vector3(-.1,-.3,-.1),.6)
	crush(top,Vector3(-.6,0,-.8),.8,Vector3(.2,.22,.1),.6)
	g.vertices.append_array(top.vertices)
	g.normals.append_array(top.normals)
	g.colors.append_array(top.colors)

# ---- shared meshes and paint

static func mesh(part,kind=SAR,low=false):
	var key=[part,kind if part in ["hull","door","boom"] else 0,low]
	if meshes.has(key):return meshes[key]
	var g=Geo.new()
	match part:
		"hull":hull(g,kind,low)
		"door":door(g,kind,low)
		"rotor":rotor(g,low)
		"fan":fan(g,low)
		"wreck":wreck(g,low)
		"turbine":turbine(g)
		"cowling":cowling(g)
		"boom":
			g.at(Vector3(0,-.611,4.936))
			boom(g,kind,low,true)
		"skid":
			g.at(Vector3(0,1.36,0))
			skid(g,-1,low)
		"blade":
			blade(g,-1.7,1.7,low,.24)
			for i in 3:g.rod(Vector3(-.1+.1*i,.0,-1.7),Vector3(-.12+.12*i,.05*i,-1.95-.12*i),.02,BARE,.6,4)
	meshes[key]=g.mesh(Geo.Paint.AIRCRAFT)
	return meshes[key]

const LIVERY=[["7f8264","b25a30"],["cfc7ae","b0402c"],["6f7352","b9a46a"]]
# state: 0 in service, 1 thrown off in the crash, 2 burnt out.
static func paint(kind,state=0):
	var key=[kind,state]
	if not paints.has(key):
		var c=LIVERY[kind]
		paints[key]=Garage.material([Garage.colour(c[0]),Garage.colour(c[1]),[Vector4(.22,.2,.12,0),Vector4(.3,.34,.1,.34),Vector4(.2,.5,.1,.86)][state],3.+kind])
	return paints[key]

static func place(parent,part,kind,state=0,low=false):
	var node=MeshInstance3D.new()
	node.mesh=mesh(part,kind,low)
	node.material_override=paint(kind,state)
	parent.add_child(node)
	return node
