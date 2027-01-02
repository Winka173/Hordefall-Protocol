extends Node3D
# Freight hoist of an underground region: two steel leaves in the floor part, a
# deck rises with its load and sinks again. It stands in for every machine that
# would have to fly through rock. Five draws, meshes shared.
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const DEEP=2.75
const IRON="343739"
const STEEL="70777a"
const YEL="d9a13f"
const OLIVE="5f6646"
static var made={}
var engine
var deck
var head
var leaves=[]
var tip=Vector3(0,1.5,1.)
var up=0.

static func raise(g,what,p):
	var n=new()
	g.level.add_child(n)
	n.position=g.surface(p)
	n.construct(g,what)
	return n

func piece(key,parent,draw):
	if not is_instance_valid(made.get(key)):
		var m=Geo.new()
		draw.call(m)
		made[key]=m.mesh()
	var node=MeshInstance3D.new()
	node.mesh=made[key]
	parent.add_child(node)
	return node

func construct(g,what):
	piece("frame",self,frame)
	for s in [-1,1]:
		var leaf=piece("leaf",self,func(m):
			m.box(Vector3(0,.07,0),Vector3(1.5,.07,3.),STEEL)
			for i in 4:m.box(Vector3(0,.112,-1.1+i*.74),Vector3(1.3,.02,.09),IRON)
			P.hazard(m,Vector3(-.66,.115,0),2.9,.16,9,YEL,IRON,Vector3(-PI*.5,PI*.5,0)))
		leaf.rotation.y=0. if s>0 else PI
		leaves.append(leaf)
	deck=piece("deck",self,floor_plate)
	head=Node3D.new()
	deck.add_child(head)
	var shape={"guns":guns,"rockets":rockets,"medic":medic,"scan":scan,"crew":crew,"crate":crate}[what]
	piece(what,head,shape)
	tip={"guns":Vector3(0,1.42,1.5),"rockets":Vector3(0,1.9,.7)}.get(what,tip)
	engine=AudioStreamPlayer.new()
	engine.bus="World"
	add_child(engine)
	engine.stream=preload("res://old/sounds/motor.wav").duplicate()
	g.sound.loop(engine.stream)
	engine.pitch_scale=.7
	engine.volume_db=-24.
	if g.setting_fx:engine.play()
	pose(0.)

# 0 is a closed floor, 1 the deck level with it. The leaves run ahead of the deck.
func pose(v):
	up=clampf(v,0.,1.)
	var open=smoothstep(0.,.35,up)
	for i in 2:leaves[i].position.x=(.75+1.42*open)*(1. if i else -1.)
	deck.position.y=lerpf(-DEEP,.1,smoothstep(.2,1.,up))
	deck.visible=up>.02
	visible=up>0.

func look(from,to):
	var way=to-from
	if way.length()>.1:head.rotation.y=lerp_angle(head.rotation.y,atan2(way.x,way.y)-rotation.y,.5)

func muzzle(side=0.):return head.to_global(tip+Vector3(side,0,0))

static func frame(m):
	m.box(Vector3(0,.012,0),Vector3(3.1,.03,3.1),"0d0e0f")
	for i in 4:
		var old=P.turn(m,Vector3.ZERO,Vector3(0,i*PI*.5,0))
		m.box(Vector3(0,.05,1.66),Vector3(3.6,.1,.28),IRON)
		P.hazard(m,Vector3(0,.108,1.66),3.5,.2,12,YEL,IRON,Vector3(-PI*.5,0,0))
		m.box(Vector3(1.66,.2,1.66),Vector3(.3,.4,.3),IRON)
		m.solid(Vector3(1.66,.46,1.66),Vector3(.2,.14,.2),"ffb54a",.7,Vector3.ZERO,8)
		m.frame=old

static func floor_plate(m):
	m.box(Vector3.ZERO,Vector3(2.96,.1,2.96),"5b6163")
	for i in 7:m.box(Vector3(-1.26+i*.42,.056,0),Vector3(.06,.02,2.8),IRON)
	for s in [-1,1]:
		m.box(Vector3(0,.06,s*1.4),Vector3(2.9,.03,.1),YEL)
		for t in [-1,1]:m.rod(Vector3(s*1.38,0,t*1.38),Vector3(s*1.38,.9,t*1.38),.035,YEL,1.,5)
		m.rod(Vector3(s*1.38,.88,-1.38),Vector3(s*1.38,.88,1.38),.03,YEL,1.,5)
		m.rod(Vector3(s*1.38,.46,-1.38),Vector3(s*1.38,.46,1.38),.022,YEL,1.,5)

static func guns(m):
	m.solid(Vector3(0,.3,0),Vector3(1.1,.5,1.1),IRON,.6,Vector3.ZERO,8)
	m.rod(Vector3(0,.5,0),Vector3(0,1.15,0),.16,STEEL,1.,8)
	m.box(Vector3(0,1.32,-.1),Vector3(.9,.36,.8),OLIVE)
	m.box(Vector3(0,1.5,.36),Vector3(1.5,.9,.08),"6b6a4c",Vector3(-.16,0,0))
	m.box(Vector3(0,1.52,.41),Vector3(.5,.34,.08),"181a1b",Vector3(-.16,0,0))
	for s in [-1,1]:
		m.rod(Vector3(s*.2,1.42,.3),Vector3(s*.2,1.42,1.5),.05,"232527",1.,7)
		m.rod(Vector3(s*.2,1.42,.5),Vector3(s*.2,1.42,1.),.085,"3d4143",1.,8)
		m.rod(Vector3(s*.46,1.34,-.1),Vector3(s*.74,1.34,-.1),.26,"54593f",1.,10)
		for i in 3:m.box(Vector3(s*(.44-.07*i),1.5,.1+.05*i),Vector3(.05,.05,.16),"c9a24a")
	m.box(Vector3(0,1.62,-.5),Vector3(.3,.24,.2),IRON)

static func rockets(m):
	m.solid(Vector3(0,.3,0),Vector3(1.3,.5,1.3),IRON,.6,Vector3.ZERO,8)
	for s in [-1,1]:m.box(Vector3(s*.66,.85,0),Vector3(.12,.9,.5),STEEL)
	var old=P.turn(m,Vector3(0,1.35,0),Vector3(-.5,0,0))
	m.box(Vector3.ZERO,Vector3(1.24,.86,1.5),OLIVE)
	m.box(Vector3(0,.45,0),Vector3(1.0,.06,1.2),"6b6a4c")
	for x in 3:
		for y in 2:
			var q=Vector3((x-1)*.38,(y-.5)*.38,.74)
			m.rod(q,q+Vector3(0,0,.05),.16,"181a1b",1.,10)
			m.rod(q,q+Vector3(0,0,.12),.1,"a8442f",.2,8)
	m.frame=old

static func medic(m):
	m.box(Vector3(-.5,.95,-.5),Vector3(1.4,1.8,.7),"c9c4b2")
	for s in [-1,1]:m.box(Vector3(-.5+s*.34,.95,-.13),Vector3(.62,1.6,.05),"d6d1c0")
	m.box(Vector3(-.5,1.15,-.09),Vector3(.5,.16,.03),"a8342a")
	m.box(Vector3(-.5,1.15,-.09),Vector3(.16,.5,.04),"a8342a")
	m.box(Vector3(.2,.5,.6),Vector3(1.9,.1,.66),"8f9a98")
	m.box(Vector3(.2,.62,.6),Vector3(1.8,.14,.6),"b8bcae")
	m.box(Vector3(-.5,.74,.6),Vector3(.34,.12,.46),"dcd6c4")
	for x in [-.6,1.]:
		for z in [.35,.85]:m.rod(Vector3(x,.05,z),Vector3(x,.46,z),.03,STEEL,1.,5)
	m.rod(Vector3(1.,.06,-.7),Vector3(1.,.9,-.7),.18,"5f8a94",1.,10)

static func scan(m):
	m.box(Vector3(0,.4,0),Vector3(.9,.7,.8),OLIVE)
	for i in 3:m.box(Vector3(-.24+i*.24,.5,.42),Vector3(.14,.16,.03),["6fd0ff","9dffb0","ffb54a"][i])
	m.rod(Vector3(0,.7,0),Vector3(0,1.6,0),.07,STEEL,1.,8)
	m.solid(Vector3(0,1.7,.16),Vector3(1.3,.3,1.3),"b9bdb4",.3,Vector3(-PI*.5+.35,0,0),14)
	m.rod(Vector3(0,1.7,.2),Vector3(0,1.55,.75),.03,IRON,1.,5)
	m.solid(Vector3(0,1.54,.78),Vector3(.14,.14,.14),"d8432e",1.,Vector3.ZERO,6)

static func crew(m):
	P.crate(m,Vector3(-.8,.06,-.8),Vector3(1.,.5,.6),"6b6a48",.1)
	P.crate(m,Vector3(-.8,.56,-.8),Vector3(.7,.4,.5),"5c6040",-.2)
	m.rod(Vector3(.95,.06,-.95),Vector3(.95,.7,-.95),.26,"4f5c60",1.,10)

static func crate(m):
	P.crate(m,Vector3(0,.06,0),Vector3(1.7,1.,1.2),"6d6f46",.06)
	P.crate(m,Vector3(.1,1.06,0),Vector3(1.,.55,.8),"80593a",-.12)
	m.box(Vector3(0,.6,.64),Vector3(.7,.3,.04),"d6c8a0")
