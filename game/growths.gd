extends RefCounted
# Organs, trophies and scrap that turn a plain body into a species, an elite or
# an Alpha. Every piece is drawn into the caller's mesh. Sizes are larger than
# life: at the play camera one metre is 38 pixels, so a mark under .25 is lost.
# Colours with less than full alpha glow, see art/surface.gdshader.
const BONE="dccda4"
const IRON="4b4f52"
const DARK="26262a"
const RUST="85492c"
const FLAME="ff7a1e"
const SPARK="6d9cff"
const FROST="a8eaff"
const ACID="b4d92c"
const GORE="a8252b"

static func lit(col,k=.7):
	var c=Color(col)
	c.a=1.-k
	return c

static func tone(col,i,step=.07):return Color(col).lightened(step*(i%3)) if i%2 else Color(col).darkened(step*(i%4))

# A rope of points. r shrinks to r*end.
static func rope(g,pts,r,col,end=.3,sides=6):
	var n=pts.size()-1
	for i in n:
		var a=lerpf(1.,end,float(i)/n)
		var b=lerpf(1.,end,(i+1.)/n)
		g.rod(pts[i],pts[i+1],r*a,tone(col,i,.04),b/a,sides)

# Curved horn or claw: leaves along dir and bends towards bend.
static func horn(g,p,dir,bend,length,r,col,steps=4):
	var pts=[p]
	for i in steps:
		var k=float(i)/maxf(1.,steps-1.)
		pts.append(pts[-1]+(dir.lerp(bend,k)).normalized()*length/steps)
	rope(g,pts,r,col,.08,6)
	return pts[-1]

static func fan(g,p,dir,side,n,open,length,r,col,tip=""):
	for i in n:
		var t=(float(i)/maxf(1.,n-1.)-.5)*2.
		var way=(dir.normalized()*cos(t*open)+side.normalized()*sin(t*open)).normalized()
		var end=p+way*length*(1.-.22*absf(t)+.1*(i%2))
		g.rod(p+way*.05,end,r,tone(col,i),.12 if tip=="" else .5,5)
		if tip:g.rod(end,end+way*length*.28,r*.55,tip,.08,5)

# Swollen bag with a bright side and cords holding it down.
static func sac(g,p,r,col,k=.45,cords=3):
	var size=r if r is Vector3 else Vector3.ONE*r
	g.solid(p-Vector3(0,size.y*.24,0),Vector3(size.x*1.5,size.y,size.z*1.5),Color(col).darkened(.2),1.32,Vector3.ZERO,8)
	g.solid(p+Vector3(0,size.y*.52,0),Vector3(size.x*1.98,size.y*.9,size.z*1.98),lit(col,k),.5,Vector3.ZERO,8)
	for i in cords:
		var a=i*2.4+p.x*7.
		var out=Vector3(cos(a),0,sin(a))
		g.rod(p+Vector3(0,size.y*.95,0)+out*size*.35,p+out*size*1.02+Vector3(0,-size.y*.3,0),size.x*.1,Color(col).darkened(.55),.8,4)

static func cluster(g,p,spread,n,r,col,k=.45):
	for i in n:
		var a=i*2.4
		var d=sqrt((i+.4)/n)
		sac(g,p+Vector3(cos(a)*spread.x,sin(a)*spread.y,.4*spread.z*sin(i*1.7))*d,r*(1.-.4*d+.12*(i%2)),tone(col,i),k,0)

static func crystals(g,p,dir,n,length,r,col=FROST,k=.5):
	var b=Basis(Quaternion(Vector3.UP,dir.normalized()))
	for i in n:
		var a=i*2.4
		var way=(b*Vector3(cos(a)*.62*float(i>0),1.,sin(a)*.62*float(i>0))).normalized()
		var h=length*(1. if i==0 else .52+.2*(i%3))
		var w=r*(1. if i==0 else .7)
		g.rod(p,p+way*h*.72,w,lit(tone(col,i,.05),k*.6),1.12,5)
		g.rod(p+way*h*.72,p+way*h,w*1.12,lit(Color(col).lightened(.4),k),.04,5)

static func flames(g,p,n,h,spread=.16):
	for i in n:
		var a=i*2.4
		var q=p+Vector3(cos(a),0,sin(a))*spread*sqrt(float(i)/n)
		var top=h*(1.-.13*(i%4))
		var lean=Vector3(.12*sin(i*1.7),0,-.16)*top
		g.solid(q+Vector3(0,top*.22,0),Vector3(.2,top*.44,.2),lit("ff5a14",.85),1.15,Vector3.ZERO,6,lean*.2)
		g.solid(q+Vector3(0,top*.7,0)+lean*.3,Vector3(.23,top*.56,.23),lit(FLAME,.95),.05,Vector3.ZERO,6,lean)
		g.solid(q+Vector3(0,top*.36,.06),Vector3(.12,top*.5,.12),lit("ffe08a",1.),.05,Vector3.ZERO,5,lean*.4)

static func coil(g,p,h,r,col=SPARK,rings=4):
	g.rod(p,p+Vector3(0,h,0),r*.42,IRON,1.,7)
	for i in rings:g.solid(p+Vector3(0,h*(.16+.62*i/rings),0),Vector3(2.,.34*h/rings/r,2.)*r*(1.-.1*i),"a8623a" if i%2 else "c98a4c",.94,Vector3.ZERO,9)
	g.solid(p+Vector3(0,h,0),Vector3.ONE*r*1.5,lit(col,.95),.75,Vector3.ZERO,8)

static func arc(g,a,b,col=SPARK,r=.026):
	var last=a
	for i in 5:
		var next=a.lerp(b,(i+1)/5.)+Vector3(.09*sin(i*4.1),.11*sin(PI*(i+1)/5.)+.05*cos(i*3.3),.05*cos(i*5.7))*float(i<4)
		g.rod(last,next,r,lit(Color(col).lightened(.35),1.),1.,4)
		last=next

static func drum(g,p,h,r,col,tilt=Vector3.ZERO,mark=""):
	var b=Basis.from_euler(tilt)
	var up=b*Vector3.UP
	g.rod(p-up*h*.5,p+up*h*.5,r,col,1.,10)
	for y in [-.42,0.,.42]:g.rod(p+up*h*(y-.035),p+up*h*(y+.035),r*1.09,DARK,1.,10)
	g.rod(p+up*h*.5,p+up*h*.62,r*.34,"a9a08a",.8,7)
	if mark:g.box(p-b.z*r*1.02,Vector3(r*1.05,h*.32,.03),mark,tilt)

# Glass jar of something that glows, in an iron cage.
static func jar(g,p,h,r,col,k=.7):
	g.rod(p-Vector3(0,h*.5,0),p+Vector3(0,h*.5,0),r,lit(col,k),.96,9)
	for y in [-.5,.5]:g.rod(p+Vector3(0,h*(y-.05),0),p+Vector3(0,h*(y+.05),0),r*1.12,IRON,1.,9)
	for i in 4:
		var a=i*PI*.5+.6
		var q=Vector3(cos(a),0,sin(a))*r*1.08
		g.rod(p+q-Vector3(0,h*.5,0),p+q+Vector3(0,h*.5,0),.017,IRON,1.,4)

static func maw(g,p,size,dir,col=GORE,teeth=9):
	var b=Basis(Quaternion(Vector3.BACK,dir.normalized()))
	var ring=[]
	for i in teeth:
		var a=i*TAU/teeth
		ring.append(p+b*Vector3(cos(a)*size.x*.5,sin(a)*size.y*.5,0))
	for i in teeth:
		var j=(i+1)%teeth
		g.rod(ring[i],ring[j],size.x*.12,tone(col,i),1.,5)
		g.tri(ring[i],ring[j],p-b.z*size.z,Color("2a0c10"))
		g.tri(ring[j],ring[i],p-b.z*size.z,Color("2a0c10"))
		g.rod(ring[i],ring[i].lerp(p,.42)+b.z*size.z*.45,size.x*.062,BONE,.06,5)

static func cap(g,p,r,col,lean=Vector3.ZERO,k=0.):
	g.rod(p,p+Vector3(0,r*.95,0)+lean,r*.26,"d8c8a0",.8,7)
	var top=p+Vector3(0,r*1.05,0)+lean
	var c=lit(col,k) if k>0. else Color(col)
	g.solid(top-Vector3(0,r*.06,0),Vector3(r*2.1,r*.16,r*2.1),Color("e4d6b0"),1.06,Vector3.ZERO,9)
	g.solid(top+Vector3(0,r*.24,0),Vector3(r*2.3,r*.5,r*2.3),c,.42,Vector3.ZERO,9)
	for i in 5:
		var a=i*2.4
		g.solid(top+Vector3(cos(a)*r*.62,r*.34,sin(a)*r*.62),Vector3.ONE*r*.3,Color("efe3c0"),.6,Vector3.ZERO,5)

static func pauldron(g,s,size,col,trim=IRON,y=.6,x=.33):
	for j in 3:
		var p=Vector3(s*(x+.055*j),y+.06-.11*j,-.01)
		g.solid(p,Vector3(size*(1.1-.1*j),size*.38,size*(1.35-.13*j)),tone(col,j,.05),.8,Vector3(0,0,-s*(.24+.2*j)),6)
		g.box(p+Vector3(s*size*.42,-size*.1,0),Vector3(size*.12,size*.12,size*(1.2-.12*j)),trim,Vector3(0,0,-s*(.24+.2*j)))

static func pole(g,p,h,cloth,mark="",lean=Vector3.ZERO,w=.62):
	var top=p+Vector3(0,h,0)+lean
	g.rod(p,top,.034,"5a4531",1.,5)
	g.rod(top-Vector3(w*.5,.03,0),top+Vector3(w*.5,-.03,0),.026,"5a4531",1.,5)
	for i in 4:
		var y=top.y-.13-.17*i
		g.solid(Vector3(top.x,y,top.z-.02*i),Vector3(w*(.94-.05*(i%2)),.18,.035),tone(cloth,i,.05),1.,Vector3(.08*sin(i*2.),0,.03*(i%2)),4)
	for i in 3:g.solid(Vector3(top.x+(i-1)*w*.3,top.y-.88+.05*(i%2),top.z-.08),Vector3(w*.24,.2,.03),Color(cloth).darkened(.15),.1,Vector3(PI,0,0),4)
	if mark:
		g.solid(Vector3(top.x,top.y-.36,top.z+.01),Vector3(w*.44,w*.44,.05),mark,.6,Vector3.ZERO,6)
		for s in [-1,1]:g.box(Vector3(top.x+s*w*.09,top.y-.33,top.z+.045),Vector3(w*.09,w*.1,.03),DARK)
	horn(g,top,Vector3.UP,Vector3(0,1,.3),.2,.04,BONE,2)

static func dish(g,p,r,dir,col="b9bcb0",tip="ff5a3c"):
	var b=Basis(Quaternion(Vector3.UP,dir.normalized()))
	var last=[]
	for k in 3:
		var ring=[]
		for i in 10:
			var a=i*TAU/10.
			ring.append(p+b*Vector3(cos(a)*r*(.22+.39*k),r*.13*k*k,sin(a)*r*(.22+.39*k)))
		if last:
			for i in 10:
				var j=(i+1)%10
				for f in [[last[i],ring[j],last[j]],[last[i],ring[i],ring[j]]]:
					g.tri(f[0],f[1],f[2],Color(tone(col,i,.06)))
					g.tri(f[2],f[1],f[0],Color(col).darkened(.4))
		last=ring
	for i in 3:g.rod(last[i*3],p+b*Vector3(0,r*.85,0),.018,IRON,1.,4)
	g.solid(p+b*Vector3(0,r*.85,0),Vector3.ONE*r*.32,lit(tip,.9),.7,Vector3.ZERO,7)
	g.rod(p,p-b.y*r*.4,.05,IRON,1.,6)

static func ribs(g,p,n,wide,rise,col=BONE,back=-.1):
	for i in n:
		for s in [-1,1]:
			var a=p+Vector3(.03*s,i*rise,back)
			rope(g,[a,a+Vector3(wide*.72*s,.08,-.05),a+Vector3(wide*s,.02,.13),a+Vector3(wide*.6*s,-.03,.27)],.045,tone(col,i,.05),.35,5)

static func cowl(g,col,deep=1.):
	# On the head: open face, peak thrown back.
	g.loft([[-.2,.52,.5,-.05],[0,.5,.5,-.05],[.17,.44,.46,-.06],[.3,.24,.3,-.14*deep],[.4,.06,.08,-.3*deep]],col,9)
	g.solid(Vector3(0,.0,.2),Vector3(.31,.3,.06),"121216",.8)
	for s in [-1,1]:g.solid(Vector3(.07*s,.03,.235),Vector3(.06,.04,.02),lit("ffe08a",1.),.8)

static func cape(g,col,length=.75,wide=.56,rag=.12):
	var rows=[]
	for r in 4:
		var row=[]
		for i in 7:
			var a=PI+(i-3)*.42
			var y=.62-length*r/3.+(rag*sin(i*2.7) if r==3 else 0.)
			row.append(Vector3(sin(a)*wide*(.72+.12*r),y,cos(a)*(.3+.1*r)))
		rows.append(row)
	for r in 3:
		for i in 6:
			var c=Color(tone(col,i+r,.05))
			var q=[rows[r][i],rows[r][i+1],rows[r+1][i+1],rows[r+1][i]]
			for t in [[0,1,2],[0,2,3]]:
				g.tri(q[t[0]],q[t[1]],q[t[2]],c)
				g.tri(q[t[2]],q[t[1]],q[t[0]],c)

# An eye that looks back. The only small mark that reads, because it is lit.
static func eye(g,p,r,col,dir=Vector3.BACK):
	var d=dir.normalized()
	g.solid(p,Vector3.ONE*r*2.,"cdb9a2",.75,Vector3.ZERO,8)
	g.rod(p+d*r*.6,p+d*r*1.04,r*.62,lit(col,1.),.9,8)
	g.rod(p+d*r*1.02,p+d*r*1.12,r*.26,"120c0c",1.,6)

static func boulder(g,p,size,col,n=3):
	for i in n:
		var a=i*2.4
		g.solid(p+Vector3(cos(a)*size.x*.28,size.y*.14*(i%3),sin(a)*size.z*.25),size*(.78-.12*(i%3)),tone(col,i,.06),.66,Vector3(.3*sin(i*2.),i*.9,.25*cos(i)),6)
