extends RefCounted
# Animated layers share meshes across loadouts. Keys only include visible inputs.
const DARK="272b30"
const TRIM="ae9b75"
const EDGE="53575a"
const RED="b93629"

static func layer(a,bone,key,draw):
	a.clothing.append(a.piece(bone,"wear-"+key,draw))

static func clear(a):
	for item in a.clothing:item.free()
	a.clothing.clear()

static func jacket(a,c,rank):
	var cloth=Color(c).darkened([.46,.12,.34,.61][rank])
	var trim="edb34c" if rank==3 else "d5c8a2"
	layer(a,a.torso,"coat%s%d"%[c,rank],func(m):
		m.loft([[.14,.55,.43,0],[.31,.54,.46,0],[.56,.65,.53,0],[.642,.55,.39,-.014]],cloth)
		for s in [-1,1]:
			m.rod(Vector3(.16*s,.646,.099),Vector3(.146*s,.206,.245),.045,"584433")
			m.box(Vector3(.161*s,.487,.239),Vector3(.091,.068,.043),TRIM)
			m.box(Vector3(.156*s,.314,.254),Vector3(.12,.17,.071),DARK)
			m.box(Vector3(.156*s,.366,.298),Vector3(.122,.045,.021),c)
		if rank==1:
			m.solid(Vector3(0,.612,0),Vector3(.62,.048,.507),trim)
			m.solid(Vector3(0,.67,0),Vector3(.492,.16,.464),c,.77)
		if rank==2:
			m.solid(Vector3(0,.648,0),Vector3(.504,.17,.45),EDGE,.82)
			m.box(Vector3(0,.645,.24),Vector3(.335,.135,.061),DARK)
		if rank==3:
			m.loft([[-.13,.718,.55,-.071],[.18,.564,.484,-.023],[.338,.533,.469,-.017]],cloth)
			m.solid(Vector3(0,.668,0),Vector3(.586,.18,.48),c,.81)
			m.solid(Vector3(0,.74,0),Vector3(.496,.039,.408),trim)
			for s in [-1,1]:
				m.box(Vector3(.24*s,.659,0),Vector3(.233,.065,.376),trim,Vector3(0,0,-.244*s))
	)
	for i in 2:
		var s=2*i-1
		layer(a,a.arms[i],"sleeve%s%d%d"%[c,rank,i],func(m):
			var elbow=Vector3(.105*s,-.266,.14)
			m.rod(Vector3.ZERO,elbow,.148,cloth,.829)
			m.rod(elbow*.56,elbow*.7,.142,c if rank==0 else trim,.965)
			if rank>=2:
				m.solid(Vector3(.025*s,.025,0),Vector3(.301,.196,.333),DARK,.69,Vector3(0,0,-.21*s))
				m.solid(Vector3(.04*s,.062,0),Vector3(.31,.177,.349),c,.72,Vector3(0,0,-.21*s))
				for j in rank-1:m.box(Vector3(.03*s,.159,-.06+j*.084),Vector3(.191,.026,.034),trim,Vector3(0,0,-.21*s))
		)

static func armor(a,level,boots):
	if level>1:
		layer(a,a.torso,"plate%d"%level,func(m):
			m.loft([[.189,.578,.425,.054],[.401,.628,.55,.057],[.552,.672,.555,.018],[.621,.526,.481,.026]],DARK)
			for j in level:
				m.solid(Vector3(0,.521-j*.071,.33),Vector3(.444,.086,.062),EDGE if j%2 else "717675",.91,Vector3(.18,0,0))
			for s in [-1,1]:
				m.box(Vector3(.224*s,.424,.282),Vector3(.063,.238,.067),TRIM)
				if level>=3:m.rod(Vector3(.255*s,.605,.176),Vector3(.255*s,.699,-.21),.079,EDGE)
				if level==4:
					m.box(Vector3(.278*s,.43,.202),Vector3(.123,.232,.242),DARK)
					for j in 3:m.box(Vector3(.291*s,.362+j*.066,.329),Vector3(.086,.039,.012),"d39639")
		)
	if boots<=1:return
	for i in 2:
		layer(a,a.calves[i],"boots%d"%boots,func(m):
			m.loft([[-.496,.211,.357,.072],[-.417,.221,.36,.074],[-.31,.205,.217,.012],[-.172,.211,.214,0]],DARK)
			m.solid(Vector3(0,-.183,0),Vector3(.233,.067,.235),TRIM)
			for j in 3:m.box(Vector3(0,-.28-j*.058,.123+j*.032),Vector3(.171,.025,.036),EDGE)
			if boots>=3:
				m.solid(Vector3(0,-.049,.102),Vector3(.222,.224,.138),EDGE,.72,Vector3(.09,0,0))
				m.box(Vector3(0,-.04,.179),Vector3(.106,.027,.015),TRIM)
			if boots==4:
				m.solid(Vector3(0,-.303,-.127),Vector3(.181,.277,.123),EDGE,.87)
				for j in 2:m.box(Vector3(0,-.36+j*.06,-.198),Vector3(.144,.032,.027),"6ddce9")
		)

static func pack(a,radio,power):
	if radio>1:
		layer(a,a.torso,"relay%d"%radio,func(m):
			m.box(Vector3(-.281,.469,-.408),Vector3(.187,.351,.246),DARK)
			m.rod(Vector3(-.29,.623,-.431),Vector3(-.362,.799+.103*radio,-.51),.021,EDGE,.6)
			for j in radio:m.box(Vector3(-.286,.527-j*.055,-.536),Vector3(.106,.028,.016),"8cca97")
			if radio==4:medical(m,Vector3(-.3,.257,-.453))
		)
	if power>1:
		layer(a,a.torso,"power%d"%power,func(m):
			m.rod(Vector3(.293,.184,-.351),Vector3(.293,.67,-.351),.116,DARK)
			for j in power:m.rod(Vector3(.293,.254+j*.084,-.351),Vector3(.293,.3+j*.084,-.351),.126,"d09b40" if power<4 else "50cbe2")
			if power==4:
				for s in [-1,1]:m.rod(Vector3(.293,.63,-.351),Vector3(.326+s*.07,.859,-.414),.038,TRIM,.42)
		)

static func medical(m,p):
	m.solid(p,Vector3(.324,.254,.174),"ddd0b1",.96)
	for i in 2:m.box(p+Vector3(0,0,-.094),Vector3(.05,.167,.022),RED,Vector3(0,0,i*PI*.5))

static func kit(a,id):
	if id<0:return
	if id==0:
		armor(a,1,3)
		return
	if id==1:
		armor(a,3,1)
		return
	var bone=a.head if id in [4,5] else (a.arms[0] if id in [2,8,9] else a.torso)
	layer(a,bone,"kit%d"%id,func(m):
		match id:
			2:
				for i in 4:m.rod(Vector3(-.045,-.192,.46),Vector3(-.17+.075*i,-.134,.548),.034,"d69d47",.49)
			3:
				m.rod(Vector3(.27,.671,-.228),Vector3(-.19,.178,.276),.052,TRIM)
				m.rod(Vector3(.27,.671,-.228),Vector3(-.19,.178,-.577),.055,TRIM)
			4:
				m.solid(Vector3(0,-.039,.183),Vector3(.406,.312,.219),DARK,.72)
				for side in [-1,1]:
					m.rod(Vector3(.094*side,.021,.23),Vector3(.094*side,.021,.302),.081,"91d1c3")
					m.rod(Vector3(.1*side,-.097,.26),Vector3(.204*side,-.125,.33),.092,"a1894e")
			5:
				m.solid(Vector3(0,.113,0),Vector3(.477,.107,.491),DARK)
				m.rod(Vector3(0,.132,.191),Vector3(0,.132,.319),.101,TRIM)
				m.rod(Vector3(0,.132,.319),Vector3(0,.132,.337),.081,"ffefb5")
			6:
				m.loft([[.18,.526,.485,0],[.542,.664,.542,0],[.65,.562,.467,0]],"df6926")
				for s in [-1,1]:m.rod(Vector3(.176*s,.687,-.16),Vector3(.176*s,.567,.274),.054,"e6d670")
			7:medical(m,Vector3(0,.359,-.617))
			8:
				m.rod(Vector3(-.099,-.227,.294),Vector3(-.003,-.19,.394),.103,DARK)
				m.rod(Vector3(-.073,-.194,.36),Vector3(-.101,-.112,.381),.086,"e3c173")
			9:
				for i in 4:m.rod(Vector3(-.065+i*.052,-.239+i*.017,.197+i*.069),Vector3(-.034+i*.052,-.229+i*.017,.241+i*.069),.114,"55bbda" if i%2 else EDGE)
	)
