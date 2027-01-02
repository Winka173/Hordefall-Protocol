extends RefCounted
# What hangs on a gun: workshop tiers, the tuned core, up to three grafted
# organs and the paint job. Everything is measured against the gun it sits on.
const Geo=preload("res://old/geometry.gd")
const Smith=preload("res://old/smith.gd")
const Arsenal=preload("res://old/arsenal.gd")
const CORE=["c7a353","a3cf3b","70ceff","ff5822"]
# Guns whose front end is a machine of its own take a clamp, not a muzzle device.
const ODD=[3,14,16,18,19,20,21,22,23,24,25,26,28,29,30,31,32]
const FLESH="9c4a42"
const BONE="d9cba4"
static var cache={}

# Highest, lowest and widest point of the still body around one z.
static func rim(index,z,half=.05):
	var key="%d:%.2f"%[index,z]
	if not cache.has(key):
		var up=-9.
		var down=9.
		var wide=.03
		for p in Arsenal.build(index).mesh.body.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if absf(p.z-z)>half:continue
			up=maxf(up,p.y)
			down=minf(down,p.y)
			wide=maxf(wide,absf(p.x))
		if up<-1.:
			up=.05
			down=-.05
		cache[key]=Vector3(wide,up,down)
	return cache[key]

static func reach(index,tier):
	# Extra length a tier adds in front of the muzzle.
	return .0 if tier<3 or index in ODD else (.1 if index in [0,5,27] else .15)

static func fit(index,mods,tier,mod):
	var hard=Geo.new()
	var lit=Geo.new()
	var soft=Geo.new()
	if tier>1 or mod:workshop(hard,lit,index,tier,CORE[mod])
	graft(soft,lit,index,mods,tier)
	if hard.vertices.is_empty() and lit.vertices.is_empty() and soft.vertices.is_empty():return null
	var mesh=ArrayMesh.new()
	for pair in [[hard,Geo.Paint.surface(Geo.Paint.RIFLE)],[soft,Geo.Paint.surface(Geo.Paint.MUTATION)],[lit,Smith.lamp()]]:
		var g=pair[0]
		if g.vertices.is_empty():continue
		var data=[]
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX]=g.vertices
		data[Mesh.ARRAY_NORMAL]=g.normals
		data[Mesh.ARRAY_COLOR]=g.colors
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		mesh.surface_set_material(mesh.get_surface_count()-1,pair[1])
	return mesh

static func workshop(g,lit,index,tier,color):
	var end=Arsenal.muzzle(index)
	var short=index in [0,5,27]
	var hold=Arsenal.point(index,Arsenal.SPEC[index][3][0],80).z
	var mid=.42 if short else clampf(hold,.45,end-.12)
	var m=rim(index,mid)
	# Tier 2: lamp on the left flank, laser on the right, colour tape.
	if tier>=2 or color!="":
		var z=mid+(.02 if short else .07)
		var x=rim(index,z).x+.028
		g.box(Vector3(x-.014,.0,z),Vector3(.026,.05,.09),"2d3136")
		g.rod(Vector3(x+.014,0,z-.05),Vector3(x+.014,0,z+.075),.031,"3d4248",1.,9)
		g.rod(Vector3(x+.014,0,z+.075),Vector3(x+.014,0,z+.1),.031,"24272b",1.3,9)
		lit.rod(Vector3(x+.014,0,z+.1),Vector3(x+.014,0,z+.105),.034,"fff1c0",1.,9)
		g.box(Vector3(-x,.012,z),Vector3(.044,.044,.11),"2d3136")
		lit.rod(Vector3(-x-.004,.012,z+.055),Vector3(-x-.004,.012,z+.064),.015,color,1.,7)
		lit.box(Vector3(-x-.022,.022,z-.01),Vector3(.004,.012,.05),color)
	if tier>=2:
		var y=(m.y+m.z)*.5
		for k in 2:g.box(Vector3(0,y,mid-.075-k*.032),Vector3(m.x*2.+.012,(m.y-m.z)*.98,.022),color,Vector3(.12-.2*k,0,0))
	# Tier 3: optic, muzzle device and a cartridge carrier on the stock.
	if tier>=3:
		var sz=.3 if short else .36
		if index in [10,12,25]:sz=.13
		var top=rim(index,sz,.07).y
		g.box(Vector3(0,top+.012,sz),Vector3(.05,.026,.15),"2d3136")
		g.box(Vector3(0,top+.03,sz-.02),Vector3(.066,.026,.09),"4d555c")
		for s in [-1,1]:g.box(Vector3(.037*s,top+.075,sz+.03),Vector3(.013,.085,.035),"2d3136")
		g.box(Vector3(0,top+.122,sz+.03),Vector3(.087,.014,.04),"2d3136")
		lit.box(Vector3(0,top+.078,sz+.03),Vector3(.062,.068,.006),Color(color).lightened(.35).to_html(false))
		if index in ODD:
			var z=clampf(end-.13,.5,.86)
			var r=rim(index,z)
			var c=(r.y+r.z)*.5
			var half=minf(.2,maxf(r.x,(r.y-r.z)*.5))
			for k in 2:
				for i in 10:
					var a=TAU*i/10.
					var q=TAU*(i+1)/10.
					g.rod(Vector3(cos(a)*half,c+sin(a)*half,z+k*.05),Vector3(cos(q)*half,c+sin(q)*half,z+k*.05),.017,"2d3136" if k else color,1.,5)
		else:
			var gap=.05 if index==6 else (.043 if index==11 else 0.)
			var fat=.05 if index in [2,4,11,15,26,13] else .036
			for x in ([-gap,gap] if gap>0. else [0.]):
				var l=reach(index,tier)
				if index in [0,1,6,7,9,12]:
					# Suppressor sleeve.
					g.rod(Vector3(x,0,end-.05),Vector3(x,0,end+l),fat,"2b2f34",1.,10)
					for i in 3:g.rod(Vector3(x,0,end+l*(.2+.25*i)),Vector3(x,0,end+l*(.26+.25*i)),fat*1.12,"4d555c",1.,10)
				else:
					# Slotted brake.
					g.rod(Vector3(x,0,end-.03),Vector3(x,0,end+l*.25),fat*.9,"4d555c",1.,10)
					for i in 3:g.box(Vector3(x,0,end+l*(.35+.24*i)),Vector3(fat*3.1,fat*1.7,l*.12),"2b2f34")
					g.rod(Vector3(x,0,end),Vector3(x,0,end+l),fat*.7,"626c75",1.,9)
				g.rod(Vector3(x,0,end+l),Vector3(x,0,end+l+.004),fat*.6,"131417",1.,9)
	# Tier 4: armour over the barrel with live conduits, blade below, core behind.
	if tier>=4:
		var from=.3 if short else mid+.05
		var to=end-.05 if index!=16 else end-.02
		if index in [23,24,31,32]:to=.72
		var r=rim(index,(from+to)*.5,.12)
		for s in [-1,1]:
			var x=s*(r.x+.022)
			g.solid(Vector3(x,.012,(from+to)*.5),Vector3(.026,(r.y-r.z)*.46,to-from),"8d9498",.86)
			for k in 3:g.box(Vector3(x+s*.012,.012,lerpf(from,to,.2+.3*k)),Vector3(.014,(r.y-r.z)*.5,.03),"2d3136")
			lit.rod(Vector3(x+s*.014,.045,from+.02),Vector3(x+s*.014,.045,to-.02),.011,color,1.,6)
			g.solid(Vector3(s*(r.x+.03),r.y*.72+.03,to-.1),Vector3(.02,.09,.18),"a4aaaa",.25,Vector3(.5,0,-s*.5),4)
		var tip=end+reach(index,tier)
		if index not in [3,14,16,19,20,21,22,23,24,29,31,32]:
			var low=rim(index,minf(to,end-.06)).z
			g.box(Vector3(0,low-.018,to-.1),Vector3(.03,.036,.14),"2d3136")
			g.solid(Vector3(0,low-.024,to+.12),Vector3(.014,.3,.05),"d0d6d4",.12,Vector3(PI*.5,0,0),4)
		var back=.12
		var b=rim(index,back)
		if index not in [0,5,27]:
			g.rod(Vector3(0,b.y+.02,back-.07),Vector3(0,b.y+.02,back+.09),.032,"3d4248",1.,9)
			lit.rod(Vector3(0,b.y+.02,back-.03),Vector3(0,b.y+.02,back+.05),.035,color,1.,9)
		if index in [0,5,27]:lit.box(Vector3(0,rim(index,.4).y+.006,.44),Vector3(.02,.01,.16),color)

# Organs keep one place each, so the same part is always read the same way.
static func graft(g,lit,index,mods,tier):
	var end=Arsenal.muzzle(index)+reach(index,tier)
	var short=index in [0,5,27]
	var used={}
	for n in mods.size():
		var id=mods[n]
		var spot={0:"left",1:"front",2:"right",3:"under",4:"back",5:"top",6:"left",7:"top",8:"blade",9:"flanks",10:"top",11:"front",12:"flanks",13:"right",14:"under",15:"left",16:"front",17:"right",18:"back",19:"top"}[id]
		var k=used.get(spot,0)
		used[spot]=k+1
		var z={"left":.44,"right":.4,"front":end-.13,"under":.5,"back":.1,"top":.34,"blade":end-.09,"flanks":.5}[spot]
		if short:z={"left":.42,"right":.4,"under":.5,"back":.3,"top":.38,"flanks":.44}.get(spot,z)
		z-=k*.13 if spot in ["front","blade"] else -k*.15
		var r=rim(index,z,.07)
		var mid=(r.y+r.z)*.5
		match id:
			0:
				# A spare hand that works the action.
				g.rod(Vector3(r.x+.02,mid-.05,z-.16),Vector3(r.x+.07,mid,z-.02),.034,"8d9a72",.85,7)
				g.rod(Vector3(r.x+.07,mid,z-.02),Vector3(r.x+.03,mid+.03,z+.1),.028,"8d9a72",.8,7)
				g.solid(Vector3(r.x+.015,mid+.04,z+.13),Vector3(.05,.06,.075),"7a865f")
				for i in 4:g.rod(Vector3(r.x+.02,mid+.065,z+.1+i*.02),Vector3(r.x-.02,mid+.085,z+.1+i*.02),.011,"8d9a72",.7,5)
			1:
				# Screaming jaw around the muzzle.
				for i in 9:
					var a=TAU*i/9.
					var c=Vector3(cos(a),sin(a),0)
					g.solid(c*(r.x+.03)+Vector3(0,0,z),Vector3(.055,.055,.11),"8a5aa0",.8,Vector3(PI*.5,0,0),6)
					g.rod(c*(r.x+.034)+Vector3(0,0,z+.05),c*(r.x+.012)+Vector3(0,0,z+.13),.014,BONE,.08,5)
			2:
				for i in 3:g.rod(Vector3(-r.x-.012,mid-.03+i*.03,z-.1),Vector3(-r.x-.012,mid-.03+i*.03,z+.18),.014,BONE,1.,6)
				for e in [-.1,.18]:g.solid(Vector3(-r.x-.014,mid,z+e),Vector3(.045,.12,.045),"efe3c2",.8)
			3:
				g.solid(Vector3(0,r.z-.055,z),Vector3(.13,.13,.2),"8fae3a",.7,Vector3.ZERO,8)
				for i in 3:lit.solid(Vector3([-.055,.055,.0][i],r.z-.055-.02*i,z-.05+i*.05),Vector3(.045,.045,.05),"c6ec4c",.7,Vector3.ZERO,6)
				g.rod(Vector3(0,r.z-.01,z-.1),Vector3(0,r.z-.05,z-.05),.018,FLESH)
			4:
				g.box(Vector3(r.x+.026,mid,z),Vector3(.05,.11,.13),"e6dcc2")
				for q in 2:g.box(Vector3(r.x+.053,mid,z),Vector3(.006,.03,.08) if q else Vector3(.006,.08,.03),"c0392b")
				g.rod(Vector3(-r.x-.02,mid,z-.05),Vector3(-r.x-.02,mid,z+.06),.022,"c0392b",1.,7)
			5:
				# Hunter eye on a stalk, always open.
				g.rod(Vector3(0,r.y-.01,z-.03),Vector3(0,r.y+.05,z),.026,FLESH,.8,7)
				g.solid(Vector3(0,r.y+.085,z),Vector3(.105,.1,.1),"c4ab8a",.8,Vector3.ZERO,9)
				g.solid(Vector3(0,r.y+.13,z-.01),Vector3(.11,.03,.11),FLESH,.6,Vector3.ZERO,9)
				lit.rod(Vector3(0,r.y+.085,z+.042),Vector3(0,r.y+.085,z+.06),.034,"ffae2b",.8,9)
				g.box(Vector3(0,r.y+.085,z+.062),Vector3(.01,.05,.006),"16120f")
			6:
				g.solid(Vector3(r.x+.035,mid,z),Vector3(.085,.13,.125),"b3202b",.62,Vector3(.2,0,-.25),8)
				g.solid(Vector3(r.x+.045,mid+.065,z+.02),Vector3(.05,.05,.05),"d24148",.8)
				for i in 2:g.rod(Vector3(r.x+.03,mid+.05,z-.02+i*.05),Vector3(r.x-.01,r.y+.02,z-.1+i*.17),.014,"7e1f28",.8,6)
			7:
				for s in [-1,1]:
					g.rod(Vector3(s*.03,r.y+.01,z-.2),Vector3(s*.02,r.y+.045,z+.02),.013,"d28a8a",1.,5)
					g.rod(Vector3(s*.02,r.y+.045,z+.02),Vector3(s*.03,r.y+.0,z+.28),.013,"d28a8a",1.,5)
				for i in 3:g.solid(Vector3(0,r.y+.012,z-.19+i*.22),Vector3(.09,.035,.04),FLESH)
			8:
				# Fang bayonet.
				var low=Vector3(0,r.z-.02,z)
				g.solid(low,Vector3(.07,.07,.09),FLESH,.8)
				g.rod(low+Vector3(0,0,.03),low+Vector3(0,-.025,.17),.034,BONE,.8,7)
				g.rod(low+Vector3(0,-.025,.17),low+Vector3(0,.02,.33),.027,"f3ead0",.05,7)
			9:
				for s in [-1,1]:
					g.solid(Vector3(s*(r.x+.03),mid-.01,z),Vector3(.065,.12,.22),"c98079",.7,Vector3(0,0,-s*.15),8)
					for i in 3:g.rod(Vector3(s*(r.x+.062),mid+.035,z-.07+i*.06),Vector3(s*(r.x+.055),mid-.05,z-.05+i*.06),.007,"8f3f42",1.,4)
			10:
				for i in 7:
					g.solid(Vector3(0,r.y+.018,z-.2+i*.075),Vector3(.062,.04,.05),"efe3c2",.75)
					g.rod(Vector3(0,r.y+.025,z-.2+i*.075),Vector3(0,r.y+.105-.006*absf(i-3),z-.235+i*.075),.018,BONE,.1,5)
			11:
				for i in 5:
					var a=TAU*i/5.
					var last=Vector3(cos(a),sin(a),0)*(r.x+.01)+Vector3(0,mid,z-.32)
					for j in 4:
						var b=a+(j+1)*.7
						var p=Vector3(cos(b),sin(b),0)*(r.x+.014+.014*(j%2))+Vector3(0,mid,z-.32+(j+1)*.1)
						lit.rod(last,p,.008,"6fe6ff",.9,4)
						last=p
				g.solid(Vector3(0,r.y+.02,z-.3),Vector3(.07,.06,.09),"5a86a0",.7)
			12:
				for s in [-1,1]:
					for i in 3:g.solid(Vector3(s*(r.x+.02),mid+.005,z-.11+i*.1),Vector3(.034,(r.y-r.z)*.92,.12),["6a4a2c","7f5a34","96703f"][i],.72,Vector3(-.14,0,s*.12),6)
			13:
				g.solid(Vector3(-r.x-.04,mid,z),Vector3(.09,.1,.11),"5c2f6b",.8)
				lit.solid(Vector3(-r.x-.07,mid,z),Vector3(.05,.055,.06),"d27cff",.7,Vector3.ZERO,7)
				for i in 5:
					var a=PI*.5+(i-2)*.7
					g.rod(Vector3(-r.x-.03,mid+.04*sin(a),z+.05*(i-2)*.6),Vector3(-r.x+.005,mid+.09*sin(a+.6*(i-2)),z+.075*(i-2)),.012,"3f2149",.3,5)
			14:
				g.solid(Vector3(0,r.z-.04,z+.05),Vector3(.11,.1,.17),"8b3a22",.8)
				lit.rod(Vector3(0,r.z-.04,z+.13),Vector3(0,r.z-.03,z+.2),.03,"ff8a2a",.5,8)
				for s in [-1,1]:lit.box(Vector3(s*.056,r.z-.04,z+.05),Vector3(.006,.03,.1),"ffb347")
			15:
				g.solid(Vector3(r.x+.05,mid,z),Vector3(.12,.13,.13),"d4622c",.8,Vector3.ZERO,8)
				lit.solid(Vector3(r.x+.095,mid,z),Vector3(.045,.07,.07),"ffd04f",.7,Vector3.ZERO,7)
				for i in 5:
					var a=TAU*i/5.
					g.rod(Vector3(r.x+.05,mid+.05*sin(a),z+.05*cos(a)),Vector3(r.x+.07,mid+.11*sin(a),z+.11*cos(a)),.016,"5e2417",.05,5)
			16:
				for i in 8:
					var a=TAU*i/8.
					var c=Vector3(cos(a),sin(a),0)
					g.rod(c*(r.x-.005)+Vector3(0,mid,z-.05*(i%3)),c*(r.x+.075+.03*(i%2))+Vector3(0,mid,z-.02+.05*(i%3)),.026,["bfe8f4","8fcbe4"][i%2],.05,5)
				lit.rod(Vector3(0,mid,z-.06),Vector3(0,mid,z-.04),r.x+.012,"b9f4ff",1.,10)
			17:
				for i in 5:g.solid(Vector3(-r.x-.014,mid-.03+.03*sin(i*2.),z-.14+i*.07),Vector3(.035,.075,.085),["7fae55","9cc56a"][i%2],.7,Vector3(0,0,.2),7)
				lit.box(Vector3(-r.x-.033,mid,z),Vector3(.004,.016,.24),"c9f58a")
			18:
				g.rod(Vector3(-r.x-.03,mid,z-.09),Vector3(-r.x-.03,mid,z+.08),.036,"d8b23a",1.,8)
				g.rod(Vector3(-r.x-.03,mid,z+.08),Vector3(-r.x-.03,mid,z+.15),.012,"a4aaaa",.4,6)
				lit.rod(Vector3(-r.x-.03,mid,z-.03),Vector3(-r.x-.03,mid,z+.03),.038,"fff07a",1.,8)
			19:
				# Brain under a glass lid.
				g.box(Vector3(0,r.y+.012,z),Vector3(.1,.028,.16),"3d4248")
				for s in [-1,1]:
					for i in 3:g.solid(Vector3(s*.024,r.y+.055,z-.045+i*.042),Vector3(.05,.062,.055),["d98fa8","c6738f"][i%2],.75,Vector3(.2*i,0,s*.3),7)
				for i in 3:lit.box(Vector3(0,r.y+.09,z-.05+i*.045),Vector3(.04,.006,.012),"ff9fd8")

# Repaint the gun itself. Edges, lenses, bores and rubber keep their own wear.
static var painted={}
static func paint(index,key,mesh,finish):
	if finish=="":return mesh
	var id="%d%s%s"%[index,key,finish]
	if painted.has(id):return painted[id]
	if painted.size()>40:painted.clear()
	var result=ArrayMesh.new()
	var coat=Color(finish)
	for s in mesh.get_surface_count():
		var data=mesh.surface_get_arrays(s)
		if s==0:
			var v=data[Mesh.ARRAY_VERTEX]
			var c=data[Mesh.ARRAY_COLOR]
			for i in range(0,v.size(),3):
				var m=(v[i]+v[i+1]+v[i+2])/3.
				var top=maxf(c[i].r,maxf(c[i].g,c[i].b))
				if top<.17:continue
				var shade=clampf(top*1.35,.5,1.12)
				var band=0
				match finish:
					"d8a94a":
						# Brass with engraved dark scrolls.
						band=int(absf(sin(m.z*21.+sin(m.y*46.)*1.6))<.16)
					"b9d7e2":
						# Arctic splinter camouflage.
						band=int(fposmod(m.z*6.1+m.y*9.3+absf(m.x)*4.,1.)<.36)+2*int(fposmod(m.z*4.7-m.y*12.,1.)<.2)
					_:
						# Archive red over black hardware.
						band=int(fposmod(m.z*3.3+m.y*2.1,1.)<.42)
				var tone=coat
				if finish=="d8a94a":tone=coat if band==0 else Color("6d4a1d")
				elif finish=="b9d7e2":tone=[Color("dfe9ec"),Color("7f9dad"),Color("4a5f6d"),Color("7f9dad")][band]
				else:tone=coat if band==0 else Color("2b2a2f")
				var face=(v[i+2]-v[i]).cross(v[i+1]-v[i])
				var worn=face.length()<.00006 and fposmod(m.z*37.+m.y*91.,1.)<.3
				for j in 3:c[i+j]=c[i+j] if worn else Color(tone.r*shade,tone.g*shade,tone.b*shade)
			data[Mesh.ARRAY_COLOR]=c
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		result.surface_set_material(s,mesh.surface_get_material(s))
	painted[id]=result
	return result
