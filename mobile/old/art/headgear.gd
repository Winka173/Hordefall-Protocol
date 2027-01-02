extends RefCounted

# Model-space Z points toward the face. Keep each accessory parented to
# the skull through reload, crawl, tumble and dismemberment.
const DARK="252831"
const EDGE="756b56"
const BONE="d9bb89"

static func shell(g,c,wide=false):
	g.loft([[.095,.477,.492,0],[.21,.457,.497,-.011],[.301,.331,.376,-.019],[.34,.192,.226,-.034]],c,10)
	g.solid(Vector3(0,.125,.015),Vector3(.487,.043,.51),DARK)
	if wide:g.solid(Vector3(0,.112,.041),Vector3(.621,.054,.687),c,.92)
	for s in [-1,1]:
		g.box(Vector3(.205*s,.081,-.012),Vector3(.061,.178,.145),c)
		g.box(Vector3(.238*s,.098,-.012),Vector3(.015,.069,.115),EDGE)

static func goggles(g,col,y):
	for s in [-1,1]:
		g.rod(Vector3(.098*s,y,.172),Vector3(.098*s,y,.26),.094,DARK,.97,8)
		g.rod(Vector3(.098*s,y,.26),Vector3(.098*s,y,.269),.068,col,.9,8)
		g.box(Vector3(.103*s,y+.031,.274),Vector3(.056,.015,.01),"dddccb",Vector3(0,0,.25))

static func mask(g,c):
	g.solid(Vector3(0,-.096,.171),Vector3(.335,.202,.203),c,1.1)
	for x in [-.087,0,.087]:g.box(Vector3(x,-.108,.274),Vector3(.034,.099,.017),DARK)
	for s in [-1,1]:
		g.rod(Vector3(.143*s,-.113,.19),Vector3(.224*s,-.14,.276),.084,EDGE)
		g.rod(Vector3(.224*s,-.14,.276),Vector3(.234*s,-.143,.286),.063,DARK)

static func operator_gear(g,job,c,rank):
	if rank<2:
		match job:
			0,1,4,7,8:
				shell(g,["72593a","df9d29","","","434852","","","a35131","e5d9ae"][job],job==1)
			3,14,15:
				var cloth=["615a3a","a57945","803529"][[3,14,15].find(job)]
				g.solid(Vector3(0,.214,0),Vector3(.462,.235,.476),cloth,.88,Vector3(-.109,.01,-.061))
				g.solid(Vector3(0,.119,.015),Vector3(.735 if job==15 else .491,.077,.687 if job==15 else .505),cloth)
				if job==3:g.box(Vector3(0,.096,.245),Vector3(.353,.035,.225),DARK)
			6,10,12:
				g.loft([[.076,.551,.535,-.012],[.234,.528,.51,-.01],[.358,.36,.408,-.073],[.414,.104,.182,-.091]],c,8)
				for s in [-1,1]:g.solid(Vector3(s*.211,-.007,-.051),Vector3(.111,.39,.425),c,.93)
				if job==6:
					for j in 17:
						var a=j*2.4
						g.solid(Vector3(.234*sin(a),.189+.051*sin(j),.225*cos(a)),Vector3(.103,.25,.132),["606434","8c8640","39462d"][j%3],.17,Vector3(.41*cos(a),a,-.44*sin(a)),5)
			_:
				g.solid(Vector3(0,.135,0),Vector3(.427,.071,.448),c)
	match job:
		0:goggles(g,"64757a",.206)
		1:
			for i in [-1,0,1]:g.box(Vector3(.087*i,.325,-.013),Vector3(.042,.048,.279),"f2b841")
		2,4,7:
			var visor="53d6de" if job==2 else ("d38936" if job==7 else "39434c")
			g.box(Vector3(0,.043,.224),Vector3(.466,.173,.095),DARK)
			g.box(Vector3(0,.052,.278),Vector3(.39,.091,.016),visor)
			g.box(Vector3(-.062,.077,.292),Vector3(.205,.019,.007),"dee2ce")
		3:g.box(Vector3(0,.187,.233),Vector3(.082,.082,.031),"ffce68",Vector3(0,0,.785))
		5,9:
			for s in [-1,1]:g.rod(Vector3(.159*s,.16,0),Vector3(.241*s,.29,-.12),.048,"c0dc57" if job==5 else "875535",.04)
		6,11,12:goggles(g,"d59842" if job!=12 else "9acbe1",.03)
		8:
			for j in 2:g.box(Vector3(0,.216,.245),Vector3(.046,.148,.024),"bf3724",Vector3(0,0,PI*.5*j))
		10,13:mask(g,c)
		14,15:g.box(Vector3(.124,.152,.2),Vector3(.086,.121,.029),BONE,Vector3(.2,.35,-.23))
	if job in [4,11]:mask(g,c)
	if job in [2,13]:
		for s in [-1,1]:
			g.rod(Vector3(.182*s,.008,0),Vector3(.287*s,.008,0),.123,DARK)
			g.rod(Vector3(.287*s,.008,0),Vector3(.302*s,.008,0),.087,"56b4ce")
		g.rod(Vector3(.255,.054,-.037),Vector3(.279,.438,-.147),.013,EDGE)

static func infected(z,id,boss):
	if boss:return # Alphas bring their own heads, see alpha_forms.gd.
	# Feral variants already have jaw, hood and eye pieces of their own.
	if not boss and (z.mutation>=21 or z.mutation in [1,3,8,11,16,17,20]):return
	var style=-1
	if boss and id<40:style=[0,1,2,3,3,4,2,2,5,6,5,3,4,2,6,7,7,4,3,7,4,7,6,4,3,7,2,0,6,0,4,4,2,1,1,6,3,7,6,4][id]
	elif id in [3,13,17,50,51,61]:style=0
	elif id in [5,6,22,25,28,52,76,77]:style=1
	elif id in [18,19,26,27,57,64]:style=3
	elif id in [30,31,37,40,41,45,48,49,54,59,65]:style=7
	elif id in [34,35,46,55,66,70,71,78]:style=6
	if style<0:return
	var tint=preload("res://old/alpha_rig.gd").PAINT[id] if boss else ["716048","596352","6a615c","bcad87","9a5c46","9c9b50","5f97ab","8f8b45"][style]
	z.piece(z.head,("crown" if boss else "strain")+str(id),func(g):
		match style:
			0:
				g.loft([[.08,.565,.55,0],[.229,.526,.556,0],[.358,.292,.384,-.053]],tint)
				for s in [-1,1]:g.solid(Vector3(s*.204,0,-.068),Vector3(.137,.418,.462),tint,.97)
			1,2:
				shell(g,tint)
				if style==1:
					g.box(Vector3(0,.008,.248),Vector3(.425,.211,.038),"424e52")
					g.box(Vector3(0,.017,.274),Vector3(.314,.055,.02),"1f2225")
				else:mask(g,tint)
			3,4:
				var paint=BONE if style==3 else tint
				for i in 7:
					var a=i*TAU/7.
					var p=Vector3(.174*sin(a),.16,.171*cos(a))
					g.rod(p,p*Vector3(1.62,1.,1.41)+Vector3.UP*(.15+.052*(i%3)),.079,paint,.06,5)
				g.solid(Vector3(0,.17,0),Vector3(.456,.106,.478),paint)
			5:
				mask(g,tint)
				goggles(g,EDGE,.048)
			6:
				for s in [-1,1]:
					for j in 2:
						var p=Vector3(s*.164,.065,-.147*j)
						g.rod(p,p+Vector3(s*.123,.342-.106*j,-.078),.04,EDGE,.75)
						g.solid(p+Vector3(s*.123,.342-.106*j,-.078),Vector3.ONE*.081,tint)
			7:
				for i in 9:
					var a=i*2.4
					g.solid(Vector3(.185*sin(a),.165+.1*cos(a),.129*cos(a)),Vector3(.142,.152,.19),Color(tint).lightened(.088*(i%3)),.65,Vector3(.086,0,a),6)
	)
