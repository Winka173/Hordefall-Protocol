extends RefCounted
const Geo=preload("res://geometry.gd")
const ACTIONS=[
	"SEARCH PANTRY","OPEN LUGGAGE","STRIP ENGINE","RAID STORE","OPEN RATIONS",
	"TAKE HOT MEAL","READ DISPATCH","OPEN LOCKER","SEARCH BAGS","POLICE ARMORY",
	"TAKE MEDICINE","USE TRAUMA KIT","TAKE PLASMA","OPEN QUARANTINE","SAMPLE TISSUE",
	"TUNE WEAPON","OPEN FREIGHT","USE HYDRAULICS","INSTALL FUSE","SIPHON FUEL",
	"TAKE REAGENT","RECYCLE STEEL","OPEN SPRINKLERS","INSTALL FUSE","RALLY INFANTRY",
	"OPEN ARMORY","AUTHORIZE SUPPORT","BROADCAST","USE SPOTTER SCOPE","TAKE BODY ARMOR",
	"CALL FIELD MEDIC","GROUND PATROL","REQUEST AIR COVER","TAKE MUNITIONS","EXTRACT PARASITE",
	"RECOVER RESEARCH","OPEN TEST CELL","BREAK CONTAINMENT","CHARGE CAPACITOR","BUILD PROTOTYPE"]
const TYPES=[
	"food","kit","scrap","food","food","food","intel","kit","kit","gun",
	"med","med","organ","organ","organ","scrap","kit","scrap","fuse","fuel",
	"organ","scrap","water","fuse","support","gun","support","intel","intel","kit",
	"med","support","support","kit","organ","intel","organ","organ","power","scrap"]
const COLOR={"food":"859954","med":"c54b38","kit":"917247","scrap":"ad6933","intel":"587e87","organ":"9562af","gun":"536045","support":"60744d","fuse":"d49d3e","fuel":"cc522c","water":"558cb1","power":"489997"}

static func make(g,address,lot,side):
	var id=lot.address
	var dual=id in [4,18,23]
	var p=address[0]+(Vector2(1.17*side if dual else 0.,-.52 if dual else -.92)*lot.footprint).rotated(-address[3])
	var type=TYPES[id]
	var m=Geo.new()
	var tint=COLOR[type]
	var metal="373b39"
	var trim="c5b798"
	var width=.78 if dual else 1.08
	m.solid(Vector3(0,.312,0),Vector3(width,.531,.623),metal)
	m.box(Vector3(0,.583,0),Vector3(width,.095,.604),tint)
	for sign_x in [-1,1]:
		var x=sign_x*width*.363
		m.box(Vector3(x,.318,0),Vector3(.052,.503,.642),tint)
		m.box(Vector3(x,.49,.331),Vector3(.093,.142,.034),trim)
		m.box(Vector3(x,.59,.344),Vector3(.111,.024,.023),"f6db82")
	match type:
		"med":
			m.box(Vector3(0,.655,0),Vector3(.492,.059,.133),"fff4ce")
			m.box(Vector3(0,.661,0),Vector3(.125,.056,.429),"fff4ce")
		"organ","water","power","fuel":
			for j in 3:
				var p1=Vector3(.229*(j-1),.752,.063*sin(j*2.))
				m.solid(p1,Vector3(.181,.281,.19),tint,.91)
				m.solid(p1+Vector3.UP*.152,Vector3(.14,.081,.14),trim)
		"intel","support":
			m.box(Vector3(0,.814,-.246),Vector3(.622,.439,.066),metal,Vector3(-.17,0,0))
			m.box(Vector3(0,.823,-.198),Vector3(.551,.329,.025),"75bc9a",Vector3(-.17,0,0))
			for i in 3:m.box(Vector3(0,.637,.142-i*.086),Vector3(.472,.021,.034),trim)
			m.rod(Vector3(.416,.621,-.167),Vector3(.467,1.217,-.164),.016,metal)
		"fuse":
			for j in 2:
				var x=.149*(j*2-1)
				m.box(Vector3(x,.687,0),Vector3(.163,.195,.39),metal)
				if j==int(side>0):m.rod(Vector3(x,.82,-.23),Vector3(x,.82,.23),.081,trim)
				m.box(Vector3(x,.443,.323),Vector3(.125,.114,.051),tint)
		"gun":
			m.box(Vector3(-.088,.683,0),Vector3(.655,.114,.126),metal)
			m.rod(Vector3(.21,.683,0),Vector3(.509,.683,0),.031,metal)
			m.box(Vector3(-.31,.675,0),Vector3(.288,.132,.146),"996241")
			m.box(Vector3(.043,.681,.127),Vector3(.085,.085,.183),metal)
		_:
			for i in 3:m.box(Vector3(0,.644,i*.126-.121),Vector3(width*.34,.024,.05),trim if i==0 else metal)
	var node=m.build(g.level)
	node.rotation.y=address[3]
	node.position=g.surface(p,.083)
	var weapon=g.op.Focus.weapon(g,lot.weapon,id) if type=="gun" else lot.weapon
	var label=ACTIONS[id]
	var kind="building"
	if type=="gun":
		label="TAKE "+g.GUNS[weapon]
		kind="cache"
	elif type=="fuse":label+="   /   "+("A" if side<0 else "B")
	return {"pos":p,"node":node,"address":id,"kind":kind,"id":weapon,"done":false,"label":label,"type":type,"side":side}

static func reward(g,item):
	var id=item.address
	var o=g.op
	var b=o.build
	var s=o.s
	var p=item.pos
	var isolated=s.condition==o.Rules.ISOLATED
	var bonus=1 if s.condition==4 else 2
	match id:
		0,3,4,5,10,11,30:
			var hp={0:18,3:12,4:16,5:38,10:42,11:60,30:50}[id]
			g.player.health=minf(120.,g.player.health+hp)
			if id in [10,11,30]:s.wound=0.
			if id==30:
				for u in o.team.units:u.hp=mini(u.maxhp,u.hp+36)
			if id==5:b.loot(g,3)
			elif id==4 and item.side<0:g.scrap+=7
			else:g.tools+=1
			g.notify_player(item.label+"   /   +%d HP"%hp)
		1,7,8,16,29:
			if id==29:g.armor+=2
			elif id==7:g.tools+=bonus
			elif id==16:g.scrap+=14
			else:b.loot(g,6 if id==1 else 4)
			b.smart_loot(g)
		2,15,17,21,39:
			g.scrap+={2:15,15:8,17:12,21:26,39:14}[id]
			if id in [15,39]:
				var index=0 if id==15 else b.s.gear.find(b.s.gear.min())
				if b.s.gear[index]<4:
					var price=b.cost(index)
					b.loot(g,0 if id==15 else 7)
					g.scrap+=price
					b.upgrade(g,index)
				else:b.smart_loot(g)
			elif id==17:b.loot(g,0)
			elif id==2:g.tools+=1
			g.notify_player(item.label+"   /   %d SCRAP"%g.scrap)
		6,27,28,35:
			s.scan=maxf(s.scan,50. if id==28 else 24.)
			if id==27:
				o.threat.noise(p,"radio",25.,6.,6.)
				if not isolated:s.calls+=1
			if id==6:s.rerolls+=1
			if id==35:
				b.gain(g,70)
				s.rerolls+=1
			b.loot(g,2 if id in [6,28] else 7)
		12,13,14,20,34,36,37:
			var pool={12:[6,17],13:[3,8],14:[10,12],20:[3,15],34:[13,19],36:[16,18],37:[14,19]}[id]
			g.drop(p,pool[item.id%2])
			if id in [13,14,37]:o.threat.send(g,1,38 if id!=37 else 77)
			if id==20 and b.s.mod==0:b.s.mod=1
		18,23:
			o.front.grid.install(g,item)
		19:
			g.tools+=bonus
			g.fx_field.add_oil(g,p+Vector2(.4,.7))
			g.drop(p,14)
		22:
			o.front.water(g,p)
			o.front.sprinklers.append(p)
			g.notify_player("SPRINKLERS ON")
		24,26,31,32:
			if isolated:
				g.scrap+=16
				b.smart_loot(g)
			elif id==24:
				if not o.team.soldier(g,0,g.resolve(p+Vector2(0,1.),.4),52.):s.calls+=1
			elif id==26:s.calls+=2
			else:
				var model=0 if id==31 else 6
				if o.military.busy(g) or not o.military.deploy(g,model):s.calls+=1
		33:
			g.ammo[g.primary]=g.CAPACITY[g.primary]
			g.tools+=bonus
			b.loot(g,1)
		38:
			b.loot(g,5)
			g.chain(p,42,4)
	g.expedition.dirty=true
