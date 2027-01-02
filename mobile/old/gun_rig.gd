extends RefCounted
# Moves the parts of the gun in the hero's hands: action cycling, reload by
# family, spinning cylinders, barrel heat, ejection. It only reads the reload
# clock and the shot, so timing and damage stay in main.gd and weapons.gd.
const Arsenal=preload("res://old/arsenal.gd")
const Pose=preload("res://old/arm_pose.gd")
const Litter=preload("res://old/litter.gd")
const Dress=preload("res://old/gun_dress.gd")
const Geo=preload("res://old/geometry.gd")
const STYLE=["mag","mag","mag","mag","shell","cylinder","mag","mag","shell","mag","mag","hinge","mag","drum","pour","drum","front","mag","cells","mag","bow","mag","front","mag","mag","mag","shell","cylinder","mag","ram","mag","mag","top"]
# Case per shot: kind, radius, length. Guns that keep their cases until reload
# list them in DUMP.
const CASE={0:[0,.017,.055],1:[0,.021,.1],2:[1,.032,.1],4:[1,.032,.1],6:[0,.017,.055],7:[0,.021,.095],8:[0,.025,.115],9:[0,.022,.105],10:[0,.029,.17],26:[1,.032,.1],31:[0,.021,.09]}
const DUMP={5:[0,.022,.095,6],11:[1,.034,.11,2],13:[1,.036,.13,5],15:[2,.046,.12,6],27:[0,.024,.1,6]}
# Barrel heating per shot, only where powder burns.
const HEAT={0:.05,1:.05,2:.11,3:.03,4:.1,5:.09,6:.032,7:.045,8:.09,9:.034,10:.2,11:.16,13:.1,27:.1,29:.12,31:.055}
var a
var game
var index=0
const ToolProps=preload("res://old/tool_props.gd")
var nodes={}
var pivots={}
var boxes={}
var grips=[]
var clock=0.
var last=99.
var kick=0.
var spin=0.
var goal=0.
var speed=0.
var heat=0.
var hot
var puff=0.
var queue=[]
var prop
var dropped=false
var before=-1.
var clicks=0
var bolting=false
var loaded=true
static var props={}

func mount(actor,id):
	a=actor
	index=id
	var kit=Arsenal.build(id)
	pivots=kit.pivot
	grips=a.grips.duplicate()
	for key in kit.mesh:
		if key=="body":continue
		var node=MeshInstance3D.new()
		node.mesh=Dress.paint(id,key,kit.mesh[key],a.gun_finish)
		a.weapon.add_child(node)
		nodes[key]=node
		boxes[key]=node.mesh.get_aabb()
	if index==20:nodes.bolt.visible=false
	# A longer magazine hangs below the standard one and moves with it.
	if a.gun_long and index!=12 and STYLE[index]=="mag" and nodes.has("mag"):
		var b=boxes.mag
		var more=ToolProps.node("mag",nodes.mag)
		more.position=Vector3(b.get_center().x,b.position.y+.012,b.get_center().z)
		more.scale=Vector3(b.size.x,.2,minf(b.size.z,.17))

func put(key,off=Vector3.ZERO,turn=Basis.IDENTITY):
	var n=nodes.get(key)
	if n:n.transform=Transform3D(turn,pivots[key]+off-turn*pivots[key])

func show(key,on):
	if nodes.has(key):nodes[key].visible=on

func fire(left):
	last=0.
	kick=1.
	loaded=left>0
	if index in [5,27,15,30]:goal+=TAU/6.
	if index==13:speed=17.
	if index in [21,22]:speed=34.
	if index in [28]:speed=16.
	var power=HEAT.get(index,0.)
	heat=minf(1.25,heat+power)
	if CASE.has(index):
		var wait={4:.2,8:.17,10:.33,26:.2}.get(index,0.)
		queue.append([wait,1])

func eject(count,data,back=false):
	if game==null:return
	var frame=a.weapon.global_transform
	var port=pivots.get("bolt",pivots.get("spin",pivots.get("break",Vector3(0,0,.4))))
	if index in [4,26]:port=Arsenal.point(index,163,75)
	if index==8:port=Arsenal.point(index,158,64)
	var rng=game.gun_fx.litter.rng
	for i in count:
		var side=-1. if not back else rng.randf_range(-.6,.6)
		var v=Vector3(side*rng.randf_range(1.5,2.6),rng.randf_range(1.7,2.7),rng.randf_range(-.9,.1))
		if back:v=Vector3(side,rng.randf_range(.3,1.1),rng.randf_range(-1.4,-.4))
		game.gun_fx.litter.casing(data[0],frame*(port+Vector3(-.07 if not back else rng.randf_range(-.05,.05),.02,0)),frame.basis.orthonormalized()*v,data[1]*1.15,data[2]*1.15)

func bump(x,from,to):
	return sin(PI*clampf((x-from)/(to-from),0.,1.))

func tick(dt):
	clock+=dt
	last+=dt
	kick=maxf(0.,kick-dt*15.)
	for i in range(queue.size()-1,-1,-1):
		queue[i][0]-=dt
		if queue[i][0]<=0.:
			queue.remove_at(i)
			eject(1,CASE[index])
	a.grips[0]=grips[0]
	a.grips[1]=grips[1]
	turn(dt)
	cycle()
	warm(dt)
	var p=a.load_phase
	if p<0.:
		if before>=0.:finish()
	else:
		if before<0. or p<before-.2:begin()
		call(STYLE[index],p)
	before=p

func turn(dt):
	if index in [5,27,15,30]:
		spin=lerpf(spin,goal,1.-exp(-dt*26.))
		put("spin",Vector3.ZERO,Basis(Vector3.BACK,spin))
		return
	if index not in [13,21,22,28]:return
	var idle={21:5.,28:3.}.get(index,0.)
	speed=maxf(idle,speed-dt*(26. if index==22 else 13.))
	spin+=speed*dt
	put("spin",Vector3.ZERO,Basis(Vector3.RIGHT if index==21 else Vector3.BACK,spin))

func cycle():
	var t=last
	match index:
		4,26:
			var back=Vector3(0,0,-.115*bump(t,.13,.42))
			put("bolt",back)
			a.grips[1]=grips[1]+back
		8:
			put("bolt",Vector3.ZERO,Basis(Vector3.RIGHT,-1.05*bump(t,.09,.37)))
			a.grips[0]=grips[0]+Vector3(0,-.05,.07)*bump(t,.09,.37)
		10:
			var lift=smoothstep(.16,.24,t)*(1.-smoothstep(.6,.68,t))
			var pull=Vector3(0,0,-.12*smoothstep(.24,.36,t)*(1.-smoothstep(.42,.56,t)))
			put("bolt",pull,Basis(Vector3.BACK,-1.0*lift))
			var busy=t>.08 and t<.7 and a.load_phase<0.
			if busy:
				Pose.hold(a,0,pivots.bolt+pull+Vector3(-.09,-.01+.07*lift,-.1),.08,a.weapon,Vector3(1,-.4,.2))
			elif bolting:Pose.release(a,0,.09)
			bolting=busy
		9:
			put("bolt",Vector3(0,0,-.07*kick))
			put("spin",Vector3(0,.026*(1.-kick),0))
		20:
			# The bow snaps straight, then the latch takes the string again.
			var cocked=loaded and t>.3 and a.load_phase<0.
			show("string",cocked)
			show("bolt",not cocked)
			show("load",cocked)
		22:show("load",loaded and t>.34 and a.load_phase<0.)
		16:show("load",loaded and t>.55 and a.load_phase<0.)
		29:put("bolt",Vector3(0,0,.17*kick+.02*bump(t,.1,.4)))
		14:show("load",loaded and a.load_phase<0.)
		17:put("bolt",Vector3(0,0,-.05*kick))
		11:pass
		32:put("bolt",Vector3(0,.0,-.05*kick))
		_:put("bolt",Vector3(0,0,-(.085 if index==0 else .075)*kick))
	if index==0 and not loaded and a.load_phase<0. and t<9.:put("bolt",Vector3(0,0,-.07))

func warm(dt):
	heat=maxf(0.,heat-dt*(.13 if last<.4 else .24))
	var red=clampf((heat-.32)/.6,0.,1.)
	if red>0. and hot==null and HEAT.has(index):hot=glow()
	if hot:
		hot.visible=red>0.
		ember_mat.set_shader_parameter("heat",red)
	if game==null or heat<.34 or a.kind:return
	puff-=dt
	if puff>0.:return
	# Thin while it fires, a real plume once the trigger is let go. The fire
	# batch hides its smoke around the hero, so this one belongs to air.gd.
	var idle=last>.16
	puff=(.16 if game.reduced else .07)*(1. if idle else 1.7)
	var tip=a.weapon.to_global(Vector3(0,.03,a.muzzle_length-.02))
	var full=clampf((heat-.3)/.6,0.,1.)
	var rng=game.air.rng
	game.air.puff(tip,Vector3(rng.randf_range(-.1,.1),rng.randf_range(.75,1.05),rng.randf_range(-.1,.1)),game.air.STEAM,.09+.05*full,rng.randf_range(.4,.58)+.3*full,.9+.7*full,Color("cfcbc4"),(.38+.3*full)*(1. if idle else .55),.9,.12,.45,1.)

# Barrel sleeve that fades from cold steel at the back to orange at the tip.
func glow():
	var end=Arsenal.muzzle(index)
	var r=[.02,.022,.036,.075,.034,.028,.028,.03,.024,.031,.034,.042,.02,.05,.1,.06,.06,.044][index] if index<18 else .05
	var rows=[-.05,.05] if index==6 else ([-.043,.043] if index==11 else [0.])
	if index==13:rows=[]
	if index==29:r=.06
	var span={3:.18,0:.12,5:.2,27:.12,2:.14,6:.13}.get(index,.3)
	var out=Geo.new()
	var steps=["1c0300","5a1003","b83408","ff8a2a"]
	for x in rows:
		for i in 4:
			var from=end-span*(1.-i/4.)
			out.rod(Vector3(x,0,from),Vector3(x,0,from+span/4.),r*1.12,steps[i],1.,8)
	if index==13:
		for i in 4:
			var c=Vector3(cos(TAU*(i+.5)/4.),sin(TAU*(i+.5)/4.),0)*.078
			for j in 4:out.rod(c+Vector3(0,0,end-.22+j*.055),c+Vector3(0,0,end-.165+j*.055),.05,steps[j],1.,8)
	var node=out.build(nodes.spin if index==13 else a.weapon)
	node.material_override=ember()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

static var ember_mat
static func ember():
	if ember_mat==null:
		ember_mat=ShaderMaterial.new()
		ember_mat.shader=preload("res://old/ember.gdshader")
	return ember_mat

# ---- reload ----------------------------------------------------------------
# Every family runs on p, 0 to 1 over the gun's own reload time.
func begin():
	dropped=false
	clicks=0
	loaded=true
	if bolting:
		Pose.release(a,0,.05)
		bolting=false

func finish():
	if a.toss<=0.:Pose.release(a,1,.12)
	Pose.release(a,0,.1)
	if game and before>.5 and game.reload_time<=0.:ready()
	for key in nodes:
		nodes[key].visible=not (index==20 and key=="bolt")
		put(key)
	if prop:prop.visible=false
	last=9.

# Loaded: the action slams home, metal glints at the port and the hands take
# the knock, so the eye learns it without looking at the bar.
func ready():
	kick=1.
	a.stagger=maxf(a.stagger,.05)
	var port=a.weapon.to_global(pivots.get("bolt",pivots.get("spin",pivots.get("break",Vector3(0,.02,.3)))))+Vector3.UP*.09
	var fx=game.gun_fx
	fx.flare(fx.IMPACT,port,.3,"fff1cf",.09)
	for i in (2 if game.reduced else 5):
		var v=game.world(game.aim.orthogonal().rotated(fx.noise.randf_range(-.7,.7))*fx.noise.randf_range(1.2,3.2),fx.noise.randf_range(1.2,2.9))
		fx.ribbon(fx.TRACE,port,port+v*.05,.045,"ffd98a",fx.noise.randf_range(.12,.22),.9,0.,v)
	game.feel.buzz(game,"loot")

func click(n,pitch=1.4,db=-17.):
	if clicks>=n:return
	clicks=n
	if game:game.sound.play("click",db,pitch)

func pouch():
	# Belt pocket on the left hip, seen from the gun.
	return a.weapon.transform.affine_inverse()*Vector3(.27,.06,.13)

func hand(p,palm=null):Pose.hold(a,1,p,.1,a.weapon,palm)

func leg(p,from,to):return smoothstep(from,to,p)

func stand(key):
	# Where the left hand takes hold of a part.
	var b=boxes[key]
	var c=b.get_center()
	return Vector3(clampf(b.end.x*.4,0.,.05),lerpf(b.position.y,b.end.y,.28),c.z)

func mag(p):
	if not nodes.has("mag"):return cells(p)
	take_mag(p,Vector3(0,-1,-.12))

func top(p):take_mag(p,Vector3(.35,1,0))

func take_mag(p,way):
	var at=stand("mag")
	if way.y>0.:at=Vector3(0,boxes.mag.end.y,boxes.mag.get_center().z)
	var out=way*.24
	var rack=nodes.has("bolt") and index not in [32,9]
	if p<.16:hand(at)
	elif p<.27:
		var k=leg(p,.16,.27)
		put("mag",out*k)
		hand(at+out*k)
	elif p<.44:
		if not dropped:
			dropped=true
			click(1,1.1)
			show("mag",false)
			if index==9:show("spin",false)
			if game:
				var t=nodes.mag.global_transform
				game.gun_fx.litter.magazine(index,t,t.basis*Vector3(.35,-.5,.2))
		hand((at+out).lerp(pouch(),leg(p,.27,.42)))
	elif p<.6:
		var k=leg(p,.44,.6)
		var h=pouch().lerp(at+out*.8,k)
		show("mag",true)
		put("mag",h-at,Basis(Vector3.RIGHT,.5*(1.-k)))
		hand(h)
	elif p<.68:
		var k=leg(p,.6,.68)
		put("mag",out*.8*(1.-k))
		hand(at+out*.8*(1.-k))
	else:
		put("mag")
		click(2,.9,-14.)
		if index==9:show("spin",true)
		if rack and p<.93:
			var side=-1. if index not in [0,6] else 0.
			var knob=pivots.bolt+Vector3(.045 if side==0. else -.09,.05,0)
			var back=Vector3(0,0,-.095*leg(p,.76,.83)*(1.-leg(p,.86,.89)))
			put("bolt",back)
			hand(knob+back)
			if p>.87:click(3,1.5,-15.)
		else:Pose.release(a,1,.12)

func shell(p):
	var port=Arsenal.point(index,158,98) if index!=8 else Arsenal.point(index,160,86,.05)
	inserts(p,3 if index!=8 else 4,port,"shell" if index!=8 else "round")

func pour(p):
	inserts(p,2,Vector3(0,.05,a.muzzle_length-.16),"scrap")

func cells(p):
	inserts(p,3,Arsenal.point(index,168,84,.1),"cell")

func inserts(p,n,port,kind):
	var item=stock(kind)
	if p<.05:
		hand(pouch())
		item.visible=false
		return
	if p>.8:
		item.visible=false
		Pose.release(a,1,.1)
		if index in [4,26]:
			var back=Vector3(0,0,-.115*bump(p,.86,.98))
			put("bolt",back)
			a.grips[1]=grips[1]+back
			if p>.92:click(20,.8,-13.)
		elif index==8:
			put("bolt",Vector3.ZERO,Basis(Vector3.RIGHT,-1.05*bump(p,.84,.98)))
			if p>.92:click(20,.8,-13.)
		return
	var x=(p-.05)/.75*n
	var step=int(x)
	x-=step
	var h
	if x<.4:h=pouch().lerp(port+Vector3(.02,-.1,-.05),smoothstep(0.,.4,x))
	elif x<.62:h=(port+Vector3(.02,-.1,-.05)).lerp(port,smoothstep(.4,.62,x))
	else:
		h=port.lerp(pouch(),smoothstep(.64,1.,x))
		click(step+1,1.1+.06*step,-18.)
	item.visible=x<.62
	item.position=h+Vector3(0,.035,.03)
	hand(h)

func cylinder(p):
	var out=leg(p,.04,.14)*(1.-leg(p,.8,.88))
	var swing=Vector3(.085,-.03,0)*out
	put("spin",swing,Basis(Vector3.BACK,spin+(p-.8)*40.*leg(p,.8,.84)*(1.-leg(p,.92,.99))))
	var at=pivots.spin+swing+Vector3(.03,-.02,-.07)
	var item=stock("loader")
	if p<.16:hand(pivots.spin+swing+Vector3(.05,-.04,0))
	elif p<.27:
		if not dropped:
			dropped=true
			click(1,1.2)
			eject(DUMP[index][3],DUMP[index],true)
		hand(at+Vector3(0,0,-.05*bump(p,.16,.27)))
	elif p<.45:hand(at.lerp(pouch(),leg(p,.27,.43)))
	elif p<.72:
		var k=leg(p,.45,.66)
		var h=pouch().lerp(at,k)
		item.visible=true
		item.position=h+Vector3(-.02,.02,.04)
		hand(h)
	elif p<.9:
		item.visible=false
		click(2,.8,-14.)
		hand(pivots.spin+swing+Vector3(.06,-.03,0))
	else:
		click(3,1.3,-15.)
		Pose.release(a,1,.1)

func hinge(p):
	var open=leg(p,.03,.14)*(1.-leg(p,.78,.88))
	var tip=Basis(Vector3.RIGHT,.62*open)
	put("break",Vector3.ZERO,tip)
	var c=pivots["break"]
	var breech=c+tip*(pivots.load-c)+Vector3(0,.02,-.06)
	var load_at=Vector3.ZERO
	if p<.2:
		hand(c+tip*(grips[1]-c))
	elif p<.42:
		if not dropped:
			dropped=true
			click(1,1.)
			show("load",false)
			eject(2,DUMP[index],true)
		hand((c+tip*(grips[1]-c)).lerp(pouch(),leg(p,.2,.38)))
	elif p<.72:
		var h=pouch().lerp(breech,leg(p,.42,.64))
		show("load",true)
		load_at=h-breech
		hand(h)
	else:
		click(2,.9,-14.)
		if p>.86:click(3,.7,-12.)
		if p<.76:hand(breech)
		else:hand(c+tip*(grips[1]-c))
	nodes.load.transform=Transform3D(tip,c-tip*c+load_at)

func drum(p):
	if not dropped and p>.06:
		dropped=true
		click(1,.8)
		eject(DUMP[index][3],DUMP[index],true)
	var n=3
	put("spin",Vector3.ZERO,Basis(Vector3.BACK,spin+floorf(clampf((p-.05)/.75,0.,1.)*n)*TAU/(6. if index==15 else 8.)))
	var c=pivots.spin
	inserts(p,n,Vector3(.13,c.y-.02,boxes.spin.position.z+.03 if index==15 else Arsenal.point(index,146,90).z),"bomb" if index==15 else "shell")

# Rockets and harpoons go in from the muzzle.
func front(p):
	var seat=Vector3(.02,-.02,boxes.load.get_center().z*.86)
	if p<.12:
		hand(seat)
		show("load",false)
	elif p<.32:
		hand(seat.lerp(pouch()+Vector3(0,.1,-.2),leg(p,.12,.3)))
	elif p<.76:
		var start=pouch()+Vector3(0,.1,-.2)
		var mid=seat+Vector3(.12,.04,.34 if index==16 else .2)
		var k=leg(p,.32,.56)
		var h=start.lerp(mid,k).lerp(seat,leg(p,.58,.74))
		show("load",true)
		put("load",h-seat,Basis(Vector3.UP,.7*(1.-k)))
		hand(h)
	else:
		show("load",true)
		put("load")
		click(2,.7,-13.)
		if p>.84:Pose.release(a,1,.14)
	if index==22:put("spin",Vector3.ZERO,Basis(Vector3.BACK,spin+p*9.))

func bow(p):
	var hook=Vector3(0,pivots["string"].y,pivots["string"].z)
	var slack=Vector3(0,hook.y,boxes.bolt.get_center().z)
	var item=nodes.load
	if p<.2:
		show("string",false)
		show("bolt",true)
		show("load",false)
		hand(slack+Vector3(.03,0,0))
	elif p<.44:
		var k=leg(p,.2,.42)
		draw_string(k,slack,hook)
		hand(slack.lerp(hook,k)+Vector3(.02,.02,0))
	else:
		show("bolt",false)
		show("string",true)
		nodes["string"].transform=Transform3D.IDENTITY
		click(1,.8,-14.)
		var seat=Vector3(.02,.02,pivots.load.z)
		if p<.6:hand(hook.lerp(pouch(),leg(p,.44,.58)))
		elif p<.88:
			var h=pouch().lerp(seat,leg(p,.6,.84))
			show("load",true)
			item.transform=Transform3D(Basis.IDENTITY,h-seat)
			hand(h)
		else:
			show("load",true)
			put("load")
			click(2,1.3,-15.)
			Pose.release(a,1,.1)

# Scale the drawn string between slack and latched so it follows the hand.
func draw_string(k,slack,hook):
	show("bolt",k<.12)
	show("string",k>=.12)
	var n=nodes["string"]
	var tip=boxes["string"].position.z if hook.z>boxes["string"].get_center().z else boxes["string"].end.z
	n.transform=Transform3D(Basis.from_scale(Vector3(1,1,k)),Vector3(0,0,tip*(1.-k)))

func ram(p):
	var out=.14*leg(p,.02,.12)*(1.-leg(p,.42,.72))
	put("bolt",Vector3(0,0,out))
	var at=Vector3(.05,.0,pivots.bolt.z-.03+out)
	if p<.3:hand(grips[1].lerp(at,leg(p,.08,.28)))
	elif p<.74:hand(at)
	else:
		click(1,.6,-12.)
		Pose.release(a,1,.16)

func stock(kind):
	if not props.has(kind):
		var g=Geo.new()
		match kind:
			"shell":
				g.rod(Vector3(0,0,-.05),Vector3(0,0,.06),.036,"c63a2a",1.,8)
				g.rod(Vector3(0,0,-.056),Vector3(0,0,-.015),.039,"d3a24a",1.,8)
			"round":
				g.rod(Vector3(0,0,-.05),Vector3(0,0,.05),.027,"dca547",1.,7)
				g.rod(Vector3(0,0,.05),Vector3(0,0,.09),.024,"a8623c",.3,7)
			"bomb":
				g.rod(Vector3(0,0,-.07),Vector3(0,0,.04),.052,"8a9554",1.,9)
				g.rod(Vector3(0,0,.04),Vector3(0,0,.09),.052,"d8a24a",.4,9)
			"cell":
				g.rod(Vector3(0,0,-.07),Vector3(0,0,.07),.04,"3d4248",1.,9)
				g.rod(Vector3(0,0,-.035),Vector3(0,0,.035),.044,"ffb04a",1.,9)
			"loader":
				g.rod(Vector3(0,0,-.03),Vector3(0,0,-.005),.05,"33383c",1.,9)
				for i in 6:
					var c=Vector3(cos(i*TAU/6.),sin(i*TAU/6.),0)*.036
					g.rod(c+Vector3(0,0,-.01),c+Vector3(0,0,.05),.014,"dca547",.7,6)
			"scrap":
				g.solid(Vector3.ZERO,Vector3(.13,.16,.13),"8c5a38",1.05)
				g.solid(Vector3(0,.07,0),Vector3(.14,.02,.14),"9aa09c")
				for i in 5:g.box(Vector3(.035*cos(i*2.4),.1,.035*sin(i*2.4)),Vector3(.05,.05,.02),"a9a29a",Vector3(i,i*.6,0))
		props[kind]=g.mesh(Geo.Paint.RIFLE)
	if prop==null:
		prop=MeshInstance3D.new()
		a.weapon.add_child(prop)
	prop.mesh=props[kind]
	return prop
