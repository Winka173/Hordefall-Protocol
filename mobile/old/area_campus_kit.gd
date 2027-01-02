extends RefCounted
# What the set pieces of Silent Campus and the Tollway share: drawing a thing
# once and copying it, light signs, and small furniture.
const Kit=preload("res://old/area_modern.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const BRICK="8a5a48"
const STONE="b3ab99"
const GOWN="2b2d36"
const SPINES=["7a3f34","4a5f55","46566a","8a7446","6b4a5a","5b5b52","93614a","39464a"]

static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)

# A small thing drawn once per variant and copied from then on.
static func lay(b,key,draw,p,yaw,into="hard"):
	key="campus "+key
	b.own(p)
	if not b.stamps.has(key):
		var g=Geo.new()
		draw.call(g)
		if Geo.lazy:g.dispatch()
		b.stamps[key]=[g,null,null,null]
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else (b.cast if into=="cast" else (b.shells if into=="shells" else b.hard)),p,yaw,b.area.height(p))

static func shells(b,p,yaw=0.,y=0.):
	b.own(p)
	b.shells.at(Vector3(p.x,y,p.y),yaw)
	return b.shells

# Things that shine by themselves, one mesh for each call.
static func shine(b,p,yaw,draw):
	var g=Geo.new()
	draw.call(g)
	var node=g.build(b.arena)
	node.material_override=Kit.lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(p.x,0,p.y)
	node.rotation.y=yaw

static func plate(b,at,text,tint,size,yaw=0.):
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=Kit.FONT
	label.font_size=72
	label.pixel_size=size
	label.outline_size=0
	label.modulate=Color(tint)
	label.text=text
	label.position=at
	label.rotation.y=yaw

static func light(b,kind,p,yaw,opt=null):b.arena.fixtures.append([kind,p,yaw,opt])

# ---- small furniture ------------------------------------------------------
static func chair(g,x,n):
	# Folding chair looking along +z.
	var old=g.frame
	var fallen=n%7==3
	if fallen:g.frame=old*Transform3D(Basis.from_euler(Vector3(-1.4,.5*sin(n),0)),Vector3(x,.24,.1))
	else:g.frame=old*Transform3D(Basis(Vector3.UP,.09*sin(n*2.3)),Vector3(x,0,.05*sin(n*3.1)))
	g.box(Vector3(0,.45,0),Vector3(.44,.04,.42),"c9c5b6")
	g.box(Vector3(0,.76,-.21),Vector3(.44,.24,.03),"c9c5b6",Vector3(-.12,0,0))
	for s in [-1,1]:
		g.box(Vector3(s*.21,.44,-.02),Vector3(.03,.98,.03),"6c7274",Vector3(-.42,0,0))
		g.box(Vector3(s*.21,.23,.03),Vector3(.03,.56,.03),"6c7274",Vector3(.5,0,0))
	if n%5==1:
		# A gown thrown over the back, a cap on the seat.
		g.solid(Vector3(0,.68,-.19),Vector3(.5,.52,.16),GOWN,.8,Vector3(-.1,0,0),6)
		g.box(Vector3(.02,.52,.02),Vector3(.34,.03,.34),GOWN,Vector3(0,.6,.05))
		g.box(Vector3(.16,.5,.1),Vector3(.03,.08,.03),"c39a37")
	elif n%5==2:g.box(Vector3(.03,.48,.02),Vector3(.18,.015,.26),"d6cfb6",Vector3(0,.3,0))
	g.frame=old

static func desk(g,n):
	g.box(Vector3(0,.74,0),Vector3(1.24,.06,.62),["a58a62","9a7f59","b0946a"][n%3])
	g.box(Vector3(0,.5,-.26),Vector3(1.1,.36,.03),"6c7274")
	for s in [-1,1]:
		for z in [-.24,.24]:g.rod(Vector3(s*.54,0,z),Vector3(s*.54,.72,z),.025,"565c5e",1.,5)
	if n:g.box(Vector3(.1*n,.79,.05),Vector3(.4,.05,.28),SPINES[n*2],Vector3(0,.4*n,0))
