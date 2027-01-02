extends RefCounted
# One local hazard per far region, built on the systems the player knows:
# tar burns like spilled fuel, brine carries shock and frost, the bell calls.
const Wild=preload("res://old/sector_wild.gd")
const Road=preload("res://old/district.gd")
const Geo=preload("res://old/geometry.gd")
const TAR=[[-13.2,.9],[4.6,1.7],[17.6,-1.6],[-19.4,-2.2],[27.2,.8]]
const BRINE=[[3.6,1.8],[-12.4,-2.2],[20.4,-1.4],[-24.6,1.6]]
const REST=9.
var id=-1
var total=0.
var wait=0.

func enter(g,saved):
	id=g.arena.region-Wild.FIRST
	if id<0:return
	# A planned map says itself where its tar and brine lie.
	var own=g.arena.area.plan.get("PERIL") if g.arena.area else null
	if id==0 and not saved:
		for spot in own if own else TAR:
			var p=Vector2(spot[0],spot[1]) if own else Road.street(spot[0],spot[1])
			for i in 3:g.fx_field.add_oil(g,p+Vector2.from_angle(i*2.2)*.62*i)
	elif id==1:
		var spots=own if own else BRINE
		for i in spots.size():
			var p=Vector2(spots[i][0],spots[i][1]) if own else Road.street(spots[i][0],spots[i][1])
			g.fx_field.wet.append(p)
			g.fx_field.extinguish(p,3.5)
			pool(g,p,i*2.3)
	elif id==2:total=strength(g)

# Shallow sea water in a sunken patch of road, crusted with salt.
func pool(g,p,n):
	var geo=Geo.new()
	geo.at(Vector3(p.x,0,p.y),-Road.FORWARD.angle())
	var rows=[]
	for layer in 4:
		var row=[]
		for i in 22:
			var a=TAU*i/22.
			var r=[1.,.88,.7,.42][layer]*(1.+.13*sin(a*3.+n)+.08*sin(a*7.-n*2.)+.05*sin(a*11.+n))
			row.append(Vector3(cos(a)*3.3*r,.022+.006*layer,sin(a)*2.05*r))
		rows.append(row)
	for i in 22:
		var j=(i+1)%22
		if (i*5+int(n))%7>1:quad(geo,rows[0][i],rows[0][j],rows[1][j],rows[1][i],"b9b7aa" if i%3 else "d4d0c0")
		quad(geo,rows[1][i],rows[1][j],rows[2][j],rows[2][i],"6d8480")
		quad(geo,rows[2][i],rows[2][j],rows[3][j],rows[3][i],"4a6a70")
		geo.tri(geo.frame*Vector3(0,.04,0),geo.frame*rows[3][i],geo.frame*rows[3][j],Color("375761"))
	for i in 9:geo.solid(Vector3(sin(i*2.4+n)*2.9,.03,cos(i*2.4+n)*1.8),Vector3(.3+.2*sin(i*3.),.08,.2),"d9d5c6",.6,Vector3(0,i,0),6)
	for i in 5:geo.box(Vector3(sin(i*2.1+n)*1.5,.046,cos(i*3.1+n)*.9),Vector3(.9+.3*sin(i),.004,.05),"a9c6c6",Vector3(0,.2*sin(i*3.),0))
	geo.build(g.level)

static func quad(geo,a,b,c,d,tint):
	var t=geo.frame
	geo.tri(t*d,t*a,t*b,Color(tint))
	geo.tri(t*d,t*b,t*c,Color(tint))

func strength(g):
	var sum=0.
	for v in g.arena.get_meta("landmark").target.hp:sum+=maxf(0.,v)
	return sum

# Any hit on the tower swings the bell. Rounds from far off work as a lure.
func tick(g,dt):
	if id!=2:return
	wait=maxf(0.,wait-dt)
	var now=strength(g)
	if now>=total-.5:return
	total=now
	if wait>0.:return
	wait=REST
	ring(g)

func ring(g):
	var p=g.arena.get_meta("landmark").pos
	for i in 3:g.sound.warning("metal",p-g.flat(g.player),-6.-4.*i,.42+.11*i)
	g.op.threat.noise(p,"bell",30.,5.,8.)
	g.story.say(g,"The bell is calling them to the tower.")
