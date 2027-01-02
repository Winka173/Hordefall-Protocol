extends RefCounted
# Gun x element x form. Every gun, merged gun, grenade and underbarrel goes
# through this one file. Guns are data: how they fire (body) and what leaves
# the barrel (shell). Side effects never start another form.
enum {FIRE,ARC,ICE,ACID}
enum {BOUNCE,SPREAD,PIERCE,BURST,SPLIT}
enum {SAWBLADE=1,BOOMSTICK,TORCH,JAW}
const Look=preload("res://old/combo_look.gd")
const ELEMENTS=[["FIRE","LỬA"],["SHOCK","ĐIỆN"],["ICE","BĂNG"],["ACID","AXIT"]]
const FORMS=[["BOUNCE","NẢY"],["SPREAD","LAN"],["PIERCE","XUYÊN"],["BURST","NỔ"],["SPLIT","TÁCH"]]
const NAMES=[
	[["Ember Hop","Đốm Nhảy"],["Wildfire","Cháy Rừng"],["Fire Lane","Vệt Lửa"],["Fireball","Cầu Lửa"],["Cinder Bloom","Tàn Hoa"]],
	[["Skip Bolt","Sét Nảy"],["Storm","Bão Điện"],["Live Wire","Dây Cao Thế"],["Ball Lightning","Bóng Sét"],["Forked Bolt","Nhánh Sét"]],
	[["Skip Shard","Mảnh Nảy"],["Deep Winter","Mùa Đông"],["Ice Row","Hàng Băng"],["Shatter","Vỡ Vụn"],["Frost Spikes","Gai Sương"]],
	[["Skip Drop","Giọt Nảy"],["Plague","Dịch Bệnh"],["Acid Scar","Vết Rạch"],["Acid Pool","Đầm Axit"],["Acid Rain","Mưa Axit"]]]
const UNDER=[["NONE","TRỐNG"],["SAW BLADE","LƯỠI CƯA"],["BOOMSTICK","SÚNG SĂN MINI"],["TORCH","VÒI LỬA"],["ZOMBIE JAW","HÀM ZOMBIE"],["BUG ZAPPER","VỢT MUỖI"],["SPRING GLOVE","GĂNG LÒ XO"]]
const TITLES={0:["PISTOL","SÚNG LỤC"],4:["SHOTGUN","SÚNG SĂN"],9:["BELT FED LMG","SÚNG MÁY"],10:["LONGSHOT","SÚNG BẮN XA"],
	16:["ROCKET TUBE","ỐNG RỐC KÉT"],18:["ARC RIFLE","SÚNG ĐIỆN"],20:["RECALL BOW","CUNG THU HỒI"],21:["SAW LAUNCHER","SÚNG LƯỠI CƯA"]}
const GUNS=[0,4,9,10,18,20,21,16]
const INNATE={3:FIRE,27:FIRE,18:ARC,28:ARC,19:ICE,26:ICE}
# speed, range, damage share, enemies passed, hops, blast radius
const SHELL={0:[52.,20.,1.,0,0,0.],4:[46.,11.,.46,0,0,0.],9:[60.,20.,.92,1,0,0.],10:[84.,24.,.9,5,0,0.],
	16:[24.,20.,.62,0,0,2.3],18:[44.,18.,.9,0,0,0.],20:[27.,11.5,.72,9,0,0.],21:[21.,18.,.72,1,3,0.],
	1:[60.,20.,.9,0,0,0.],2:[46.,11.,.46,0,0,0.],3:[19.,6.4,1.,2,0,0.],5:[58.,20.,1.,2,0,0.],6:[56.,20.,.9,0,0,0.],7:[60.,20.,.9,1,0,0.],8:[62.,20.,.9,0,0,0.],
	11:[46.,11.,.46,0,0,0.],12:[64.,22.,1.,0,0,0.],13:[46.,20.,.9,0,0,0.],14:[38.,11.,.46,0,0,0.],15:[19.,11.,.6,0,0,2.4],17:[46.,18.,.95,0,0,0.],19:[40.,16.,.9,0,0,0.],
	22:[34.,15.,.8,3,0,0.],23:[24.,6.4,.8,9,0,0.],24:[34.,17.,.9,0,0,0.],25:[96.,24.,.9,8,0,0.],26:[44.,6.6,.46,0,0,0.],27:[54.,20.,1.,0,0,0.],28:[46.,18.,.9,0,0,0.],
	29:[40.,17.,.9,0,0,0.],30:[19.,11.,.5,0,0,2.1],31:[58.,20.,.9,0,0,0.],32:[46.,7.5,.46,0,0,0.]}
const SCATTER=[2,4,11,14,26,32]
const CONE=[3,23]
const LOB=[15,30]
# Short Vietnamese names, so a merged gun still fits on one line.
const VI=["SÚNG LỤC","SÚNG TRƯỜNG","SÚNG SĂN TỰ ĐỘNG","SÚNG PHUN LỬA","SÚNG SĂN","SÚNG Ổ QUAY","TIỂU LIÊN ĐÔI","SÚNG BẮN LOẠT","SÚNG ĐÒN BẨY","SÚNG MÁY","SÚNG BẮN XA","SÚNG HAI NÒNG","SÚNG HƠI","SÚNG BA HỆ","PHÁO SẮT VỤN","SÚNG PHÓNG LỰU","ỐNG RỐC KÉT","SÚNG BẮN ĐINH","SÚNG ĐIỆN","SÚNG BĂNG","CUNG THU HỒI","SÚNG LƯỠI CƯA","SÚNG LAO","PHÁO SÓNG ÂM","SÚNG Ổ BỌ","SÚNG ĐIỆN TỪ","SÚNG SĂN BĂNG","SÚNG LỤC LỬA","SÚNG SÉT KÉP","SÚNG ĐÓNG CỌC","CỐI CHÙM","SÚNG HÚT MÁU","SÚNG MẢNH VỠ"]
const REACTIONS={1:["OVERLOAD","QUÁ TẢI"],2:["STEAM BURST","HƠI NƯỚC"],3:["CHEMICAL BLAST","NỔ HÓA CHẤT"],6:["SHATTER","VỠ VỤN"],7:["LIVE ACID","AXIT DẪN ĐIỆN"],11:["BRITTLE","GIÁP GIÒN"]}
const HOPS=2
const LINKS=3
const CYCLE=.28
const MEMORY=4.2
const REST=1.3
const REGEN=10.
const SHOTS=90

class Shot:
	var p:Vector2
	var o:Vector2
	var d:Vector2
	var v:float
	var left:float
	var wall=false
	var run=0.
	var high=1.2
	var dmg:float
	var shell=0
	var el=[]
	var form=-1
	var load
	var hops=0
	var passes=0
	var hit={}
	var back=false
	var child=false
	var size=1.
	var pot=1.
	var drop=0.
	var age=0.
	var links=[]
	var second=-1
	var bend=0.

var open=true
var calling=preload("res://old/calling.gd").new()
var core=-1
var core2=-1
var form=-1
var form2=-1
# Strength of the element, of the shape and of the grenade. Doubles raise it.
var pot=[1.,1.,1.]
var stock=1
var broods=[]
var under=0
var nade=-1
var shells={}
var shots=[]
var pools=[]
var later=[]
var marks={}
var sick={}
var lobs=[]
var seen=[]
var charge=0.
var ready=0.
var bay=0.
var jab=0.
var look=Look.new()
var secret=preload("res://old/recipes.gd").new()
var stats={}

func mine(g):return calling.wild>=0 or core>=0 or form>=0 or shells.has(g.gun) or g.bag.grip() in ["eye","hive"]
func live(g):return g.bag.on or open and not g.drill.profile.is_empty()
func name_of(g,id):return VI[id] if g.language==1 else g.GUNS[id]
func fits(body,shell):return body!=shell and body>0 and shell>0
# Fused parts and cards both feed one element or one shape.
func heat(g,e):return pot[0]*(1.+.35*g.op.build.perk("el%d"%e)) *calling.heat(g) if e>=0 else 1.
func card(g,f):return g.op.build.perk("fo%d"%f)

# Evens out the twenty pairs so that none clears a crowd much faster than the
# others. Rows fire, shock, ice, acid. Measured by qa/combo_power.gd.
static var BAL=[[.337,.673,.229,.938,1.62],[1.52,1.36,.373,1.68,2.34],[1.66,3.98,2.72,1.25,2.11],[.191,.339,.17,.269,.938]]
func bal(e,f):return BAL[e][f] if e>=0 and f>=0 else 1.
func first(s):return s.el[0][0] if s.el else -1

func clear():
	core=-1
	core2=-1
	form=-1
	form2=-1
	under=0
	nade=-1
	pot=[1.,1.,1.]
	stock=1
	shells.clear()
	secret.forget()
	seen.clear()
	stats.clear()
	calling.clear()
	ready=0.
	sweep()

func sweep():
	for r in pools:
		if is_instance_valid(r.node):r.node.queue_free()
	for l in [shots,pools,later,lobs,broods]:l.clear()
	marks.clear()
	sick.clear()
	look.reset()
	secret.sweep()

# Slot first, then what the gun brings along. The same twice is super.
func elements(gun):
	var have=[]
	if core>=0:have.append([core,false])
	if core2>=0:have.append([core2,false])
	for id in ([gun,shells[gun]] if shells.has(gun) else [gun]):
		if not INNATE.has(id):continue
		var old=have.filter(func(r):return r[0]==INNATE[id])
		if old:old[0][1]=true
		else:have.append([INNATE[id],false])
	if calling.wild>=0 and have.size()<2 and not have.any(func(r):return r[0]==calling.wild):have.append([calling.wild,false])
	return have.slice(0,2)

func title(g,gun=-1):
	var k=1 if g.language==1 else 0
	if gun<0:gun=g.gun
	if secret.shown(self,g,gun)>=0:return secret.title(self,g,gun)
	var words=[]
	words.append(name_of(g,gun))
	if shells.has(gun):words.append(["OF","RUỘT"][k]+" "+name_of(g,shells[gun]))
	if core2>=0:words.append([ELEMENTS[core][k],ELEMENTS[core2][k]][0]+"+"+ELEMENTS[core2][k]+((" "+FORMS[form][k]) if form>=0 else ""))
	elif core>=0 and form>=0:words.append(NAMES[core][form][k].to_upper())
	elif core>=0:words.append(ELEMENTS[core][k])
	elif form>=0:words.append(FORMS[form][k]+("+"+FORMS[form2][k] if form2>=0 else ""))
	if elements(gun).any(func(r):return r[1]):words.insert(1,["SUPER","SIÊU"][k])
	return " ".join(words)

func count(key,n=1):stats[key]=stats.get(key,0)+n

func hue(el):return look.TINT[el[0][0]] if el else "ffdc83"

# ---------------------------------------------------------------- firing
func fire(g,start,muzzle):
	var body=g.gun
	var shell=shells.get(body,body)
	var spec=SHELL[shell]
	var el=elements(body)
	if shell==13 and el.size()<2:
		var e=g.ammo[body]%3
		if not el.any(func(r):return r[0]==e):el.append([e,false])
	# Fast guns save up for a form. It is spent by a shot that lands, never by a miss.
	var share=maxf(CYCLE,g.RATE[body])
	charge=minf(charge+g.RATE[body],share*2.)
	var big=clampf(sqrt(share/CYCLE),1.,1.9)*pot[1]
	var budget={BOUNCE:7 if share>CYCLE else 1,SPREAD:1,PIERCE:3,BURST:1,SPLIT:2,"share":share,"paid":false}
	if body in CONE and shell==body:
		cone(g,start,body,el,big,budget)
		return
	if body in LOB and shell==body:
		toss(g,start,body,el,big)
		return
	var n=7 if body in SCATTER else 1
	var fan=g.shot_spread() if body in SCATTER else (.013 if body in [10,12,20,25] else .035)
	if body==6:fan=.078+g.walking.length()*.03
	var dmg=g.DAMAGE[body]*(1. if shell==body else spec[2])
	if shell in SCATTER and not body in SCATTER:
		n=3
		fan=.12
	# The last round of a living Screamer is a scream.
	if g.bag.s and g.bag.s.fit.form and g.bag.s.fit.form[0]==10 and g.ammo[body]==0:scream(g,start)
	var reach=0.
	for i in n:
		var s=Shot.new()
		s.d=g.aim.rotated(lerpf(-fan,fan,(i+.5)/n)+randf_range(-.03,.03) if n>1 else randf_range(-fan,fan))
		s.p=start
		s.o=start
		s.v=spec[0]
		var far=6.4+randf()*1.3 if body in SCATTER and shell in SCATTER else spec[1]
		s.left=g.shot_limit(start,s.d,far)
		s.wall=s.left<far-.01
		reach=maxf(reach,s.left)
		s.high=muzzle.y-g.arena.terrain.height(start)
		s.dmg=dmg
		s.shell=shell
		s.el=el
		s.form=form
		s.second=form2
		s.load=budget
		s.passes=spec[3]+(5 if form==PIERCE else 0)+int(shell==body and body==7 and g.burst_left==0)
		s.hops=spec[4]+((HOPS+card(g,BOUNCE)) if form==BOUNCE else 0)
		s.bend={"eye":2.4+.8*g.bag.grip_rank(),"hive":4.}.get(g.bag.grip(),0.)
		s.size=clampf(sqrt(dmg/34.),.62,1.7)
		s.pot=big
		s.run=-g.player.muzzle_length
		secret.mark(self,g,s)
		if shots.size()<SHOTS:shots.append(s)
	if g.op.enabled:g.op.threat.alpha.moves.shot(g,start,g.aim,reach)
	if el.any(func(r):return r[1]):g.sound.play("boom",-21.,.62)
	if el and charge>=share:g.sound.play(look.VOICE[el[0][0]],-19.,1.1)

# Everyone in front at once: flame and sound.
func cone(g,start,body,el,big,budget):
	var reach=g.shot_limit(start,g.aim,6.38)
	if body==3:
		var hot=Color(look.TINT[el[0][0]]) if el else Color.WHITE
		for j in (5 if g.reduced else 8):
			var ratio=j/8.
			var pos=g.surface(start,1.2)+g.world(g.aim.rotated(randf_range(-.09,.09))*(ratio*minf(4.8,reach)+g.player.muzzle_length))
			if core in [-1,FIRE]:g.pyro.emit(g.Pyro.TONGUE,pos,g.world(g.aim*1.21,.48),.49+ratio*.89,.43+.14*ratio,.95-ratio*.25,.94)
			else:g.particle(pos,g.world(g.aim*randf_range(2.,5.),randf_range(-.2,.6)),.1+.12*ratio,"#"+hot.to_html(false),.3,false)
	var hits=[]
	for z in g.enemies.duplicate():
		var gap=g.flat(z)-start
		var along=g.aim.dot(gap)
		if z.health<=0 or not z.visible or along<=0. or along>reach or absf(g.aim.cross(gap))>.41+.192*along:continue
		hits.append(z)
	for barrel in g.arena.barrels.duplicate():
		var gap=barrel[0]-start
		if g.aim.dot(gap)>0. and gap.length()<minf(reach,5.) and absf(g.aim.cross(gap))<.5:g.explode(barrel)
	var s=Shot.new()
	s.d=g.aim
	s.o=start
	s.p=start+g.aim*reach
	s.dmg=g.DAMAGE[body]*2.2
	s.shell=body
	s.el=el
	s.form=form
	s.second=form2
	s.load=budget
	s.pot=big
	s.hops=HOPS
	for z in hits:
		s.links.append(g.flat(z))
		strike(g,z,g.DAMAGE[body],g.aim,true)
		for e in el:touch(g,z,e[0],e[1],g.aim)
		quirk(g,z,body,start)
	if hits and secret.cone(self,g,s):hits=[]
	if hits:
		if form==BOUNCE and claim(s,BOUNCE):
			# The tongue jumps on to whoever stands behind.
			s.load[BOUNCE]-=1
			var from=hits[-1]
			var used={}
			for z in hits:if is_instance_valid(z):used[z.get_instance_id()]=true
			if is_instance_valid(from):
				var next=near(g,g.flat(from),6.4,used)
				if next:
					mark_hop(g,s,g.flat(from),g.flat(next))
					strike(g,next,s.dmg*2.,g.aim,false)
					for e in el:touch(g,next,e[0],e[1],g.aim)
		for f in [form,form2]:
			if f in [SPREAD,BURST,SPLIT] and is_instance_valid(hits[0]):effect(g,s,g.flat(hits[0]),hits[0],f)
	lane(g,s)
	if g.op.enabled:g.op.threat.alpha.moves.shot(g,start,g.aim,reach)

# Launchers arc over cover and carry element and shape in the shell.
func toss(g,start,body,el,big):
	var dest=start+g.aim*6.8
	var z=g.lob_target(start)
	if z==null:z=g.nearest(dest,3.8)
	if z:dest=g.flat(z)
	for j in (3 if body==30 else 1):
		var to=dest+(g.aim.orthogonal()*(j-1)*1.67 if body==30 else Vector2.ZERO)
		lobs.append({"a":start,"b":to,"t":0.,"life":.55+.15*j,"slot":-1,"el":el,"f":form,"f2":form2,"dmg":g.DAMAGE[body]*1.,"pot":big,"d":g.aim,"small":false,"hops":HOPS if form==BOUNCE else 0,"gun":body})

func scream(g,start):
	for z in g.enemies.duplicate():
		var gap=g.flat(z)-start
		if z.health<=0 or gap.length()>6.5 or gap.normalized().dot(g.aim)<.6:continue
		if z.kind!=7:z.knock+=gap.normalized()*(15.-gap.length())
		strike(g,z,30.*pot[1],gap.normalized(),false,"SCREAM")
	look.cone(g,start+g.aim*.9,g.aim,5.5,"d9a6ff")
	g.sound.play("howl",-9.,1.5)
	count("scream")

# The spare arm fires the other gun once.
func extra(g,gun,z):
	var spec=SHELL[gun]
	var s=Shot.new()
	s.p=g.flat(g.player)
	s.o=s.p
	s.d=s.p.direction_to(g.flat(z))
	s.v=maxf(26.,spec[0])
	s.left=g.shot_limit(s.p,s.d,maxf(9.,spec[1]))
	s.dmg=g.DAMAGE[gun]*(3. if gun in SCATTER else 1.)*.62
	s.shell=gun
	s.el=[[INNATE[gun],false]] if INNATE.has(gun) else []
	s.load={BOUNCE:0,SPREAD:0,PIERCE:0,BURST:0,SPLIT:0,"share":9.,"paid":false}
	s.passes=mini(2,spec[3])
	s.child=true
	if shots.size()<SHOTS:shots.append(s)
	count("arm")
	g.sound.play("gun_pistol",-19.,1.2)

# What each gun does on a hit by itself, whatever is fitted to it.
func quirk(g,z,gun,start):
	match gun:
		18:
			if form<0:g.chain(g.flat(z),24,3,z)
		28:g.chain(g.flat(z),16,4,z)
		29:z.knock=g.aim*15.8
		31:
			if z.health<=0 and g.player.health>0:g.heal(2.)
		32:z.bleed=3.1
		17:z.frozen=maxf(z.frozen,.38)
		22:z.knock=-g.aim*14.
		23:z.knock=g.aim*19.
		8:g.blast(start,1.78,21,z)
		24:
			if z.health<=0:hatch(g,g.flat(z))

# A small thing crawls out and bites whoever is near.
func hatch(g,p):
	if broods.size()>=5:broods.pop_front()
	broods.append({"p":p,"d":Vector2.RIGHT,"left":7.,"bite":.3})
	count("hatch")
	look.splash(g,p,.5)
	g.sound.play("spit",-14.,1.5)

func crawlers(g,dt):
	for b in broods.duplicate():
		b.left-=dt
		b.bite-=dt
		var z=near(g,b.p,9.)
		if b.left<=0.:
			broods.erase(b)
			look.splash(g,b.p,.35)
			continue
		if not z:continue
		var gap=g.flat(z)-b.p
		if gap.length()>.7:
			b.d=gap.normalized()
			b.p+=b.d*minf(gap.length()-.6,dt*6.4)
		elif b.bite<=0.:
			b.bite=.45
			strike(g,z,16.*pot[1],b.d,false,"LARVA")
			if core>=0:touch(g,z,core,false,b.d)

func strike(g,z,amount,dir,direct=false,source=""):
	if not is_instance_valid(z) or z.health<=0:return false
	var crit=direct and randf()<.108+g.op.build.crit_bonus()+g.op.build.Identity.critical(g.op.build,g)+.084*g.power(5)
	var m=marks.get(z.get_instance_id())
	if m and m.brittle>0.:amount*=1.5
	amount=amount*(1.+.26*g.power(2))*(1.78 if crit else 1.)
	if direct:
		amount*=g.op.build.damage(g,z,crit)
		if g.op.Rules.active(g.op.s,g.op.Rules.GLASS):amount*=1.4
	g.damage(z,maxi(1,roundi(amount)),dir,crit,direct and amount>90.,source if source else g.GUNS[g.gun])
	if direct:
		g.op.build.hit(g,z,crit)
		if z.health<=0 and g.op.Threat.eligible(z) and not g.drill.profile:g.mastery[g.gun]=g.mastery.get(g.gun,0)+1
	return crit

func area(g,p,r,amount,source,push=0.,skip=null):
	for z in g.enemies.duplicate():
		var gap=g.flat(z)-p
		if z==skip or z.health<=0 or gap.length()>r+.3*z.scale.x:continue
		strike(g,z,amount*(1.-.35*gap.length()/r),gap.normalized(),false,source)
		if push>0. and z.kind!=7:z.knock+=gap.normalized()*push

func near(g,p,r,skip={}):
	var best=null
	for z in g.enemies:
		if z.health<=0 or not z.visible or skip.has(z.get_instance_id()):continue
		var d=p.distance_to(g.flat(z))
		if d<r and g.shot_limit(p,p.direction_to(g.flat(z)),d)>=d-.3:
			r=d
			best=z
	return best

func advance(g,s,dt):
	s.age+=dt
	if s.back:
		var home=g.flat(g.player)-s.p
		if home.length()<.8:return true
		s.d=home.normalized()
		s.left=home.length()
	if s.drop>0.:
		s.drop-=dt
		if s.drop<=0.:return finish(g,s)
	if s.bend>0. and s.run>0. and not s.back:
		var z=near(g,s.p+s.d*3.,3.6,s.hit)
		if z:
			var want=s.d.angle_to(g.flat(z)-s.p)
			if absf(want)<1.1:
				s.d=s.d.rotated(clampf(want,-s.bend*dt*2.,s.bend*dt*2.))
				var free=g.shot_limit(s.p,s.d,s.left)
				s.wall=s.wall and free>=s.left-.01 or free<s.left-.01
				s.left=free
	var step=minf(s.v*dt,s.left)
	var found=[]
	for z in g.enemies:
		if z.health<=0 or not z.visible or s.hit.has(z.get_instance_id()):continue
		var diff=g.flat(z)-s.p
		var along=s.d.dot(diff)
		if along>-.35 and along<step+.12 and absf(s.d.cross(diff))<.46*z.scale.x+.1*s.size:found.append([along,z])
	found.sort_custom(func(a,b):return a[0]<b[0])
	if not s.child:
		for barrel in g.arena.barrels:
			var diff=barrel[0]-s.p
			if s.d.dot(diff)>0. and s.d.dot(diff)<step+.2 and absf(s.d.cross(diff))<.46:
				g.explode(barrel)
				return true
	for f in found:
		if land(g,s,f[1]):return not s.back
		if s.run==0.:return false
	s.p+=s.d*step
	s.run+=step
	s.left-=step
	return s.left<=.001 and finish(g,s)

# Something was hit. True when the shot is spent.
func land(g,s,z):
	var at=g.flat(z)
	s.hit[z.get_instance_id()]=true
	s.links.append(at)
	var whole=not s.child and calling.job(g)==6 and z.health>=z.vitality
	var crit=strike(g,z,s.dmg*(.6 if s.back else 1.),s.d,not s.child)
	count("hits")
	if s.form==PIERCE and not s.child and s.links.size()==1:s.dmg*=lerpf(1.,bal(first(s),PIERCE),.8)
	for e in s.el:touch(g,z,e[0],e[1],s.d)
	if not s.child:quirk(g,z,s.shell,s.o)
	if crit and s.el and g.bag.grip()=="hive" and marks.has(z.get_instance_id()) and marks[z.get_instance_id()].rest<=0.:
		# The hive sees a weak spot and answers with the element that fits.
		var other=[ACID,ACID,ARC,FIRE][s.el[0][0]]
		marks[z.get_instance_id()].rest=REST
		react(g,z,mini(other,s.el[0][0])*4+maxi(other,s.el[0][0]),false)
	if s.shell==20 and s.back:return false
	if s.child:
		s.passes-=1
		return s.passes<0
	if SHELL[s.shell][5]>0.:
		rocket(g,s,at,z)
	if secret.skips(self,g,s,at,z):return true
	if s.form==BOUNCE and s.load[BOUNCE]>0 and s.hops>0:
		var next=near(g,at,6.4,s.hit)
		if s.second==SPREAD and z:effect(g,s,at,z,SPREAD,true)
		if next:
			s.load[BOUNCE]-=1
			hop(g,s,at,g.flat(next))
			return false
	if whole and s.form>=0:effect(g,s,at,z,s.form if s.form in [SPREAD,BURST,SPLIT] else BURST,true)
	if s.form in [SPREAD,BURST,SPLIT]:effect(g,s,at,z,s.form)
	s.passes-=1
	if s.passes>=0:return false
	if s.second==BURST:effect(g,s,at,z,BURST)
	if s.hops>0:
		var next=near(g,at,6.4,s.hit)
		if next:
			hop(g,s,at,g.flat(next))
			return false
	if s.shell==20:
		s.back=true
		s.hit.clear()
		return true
	lane(g,s)
	return true

func hop(g,s,at,to):
	s.p=at
	s.d=at.direction_to(to)
	s.o=at
	s.run=0.
	s.hops-=1
	s.dmg*=.8*(lerpf(1.,bal(first(s),BOUNCE),.8) if s.links.size()==1 and s.form==BOUNCE else 1.)
	s.left=at.distance_to(to)+1.4
	s.wall=false
	count("hop")
	mark_hop(g,s,at,to)

func mark_hop(g,s,at,to):
	if not s.el or s.form!=BOUNCE:return
	var sup=s.el[0][1]
	match s.el[0][0]:
		FIRE:pool(g,FIRE,at,at,.62,2.4,sup,false,bal(FIRE,BOUNCE))
		ACID:pool(g,ACID,at,at,.66,3.2,sup,false,bal(ACID,BOUNCE))
		ICE:look.shards(g,at,.8)
		ARC:
			look.bolt(g,at,to,1.,sup)
			for i in 2:look.bolt(g,at,at+Vector2.from_angle(randf()*TAU)*1.1,.5,sup)

func finish(g,s):
	if s.child:
		match (s.el[0][0] if s.el else -1):
			ACID:pool(g,ACID,s.p,s.p,.6,3.,s.el[0][1])
			FIRE:pool(g,FIRE,s.p,s.p,.42,1.5,s.el[0][1])
			ICE:look.shards(g,s.p,.35)
		return true
	if s.wall:
		if s.hops>0:
			var n=normal(g,s.p,s.d)
			var out=s.d.bounce(n) if n!=Vector2.ZERO else -s.d
			var p=s.p-s.d*.12
			# Off a wall it leans toward whoever stands near its way out.
			var z=near(g,p+out*2.5,4.6,s.hit)
			if z and p.direction_to(g.flat(z)).dot(out)>.35:out=p.direction_to(g.flat(z))
			hop(g,s,p,p+out*3.)
			var far=SHELL[s.shell][1]*.7
			s.left=g.shot_limit(p,out,far)
			s.wall=s.left<far-.01
			g.gun_fx.contact(g,g.surface(p,s.high),s.d,"car" if s.shell==21 else "house",true)
			return false
		var end=s.p
		var kind=g.arena.wreckage.shot(g,end,s.d,roundi(s.dmg))
		if kind!="":g.gun_fx.contact(g,g.surface(end,s.high)-g.world(s.d*.08),s.d,kind,s.size<.8)
		if s.form in [BURST,SPLIT]:effect(g,s,end-s.d*.3,null,s.form)
	if s.second==BURST and not s.links.is_empty():effect(g,s,s.p-s.d*.3,null,BURST)
	if SHELL[s.shell][5]>0.:rocket(g,s,s.p-s.d*.2,null)
	if s.shell==20 and not s.back:
		s.back=true
		s.hit.clear()
		lane(g,s)
		return false
	lane(g,s)
	return true

# Which way a wall faces, by feeling along both sides of the way in.
func normal(g,p,d):
	var from=p-d*.6
	var side=d.orthogonal()
	var a=g.shot_limit(from+side*.09,d,1.6)
	var b=g.shot_limit(from-side*.09,d,1.6)
	if a>=1.6 or b>=1.6 or absf(a-b)>.6:return -d
	var edge=(side*.18+d*(a-b)).normalized()
	var n=edge.orthogonal()
	return n if n.dot(d)<0. else -n

func rocket(g,s,at,z):
	var r=SHELL[s.shell][5]*clampf(s.size,.7,1.5)
	look.fireball(g,at,.3*r*s.size**.5,false)
	area(g,at,r,s.dmg*.7,"ROCKET TUBE",4.,z)
	g.sound.play("boom",-15.,1.25)

# ---------------------------------------------------------------- forms
func claim(s,f):
	if s.load[f]<=0:return false
	if not s.load.paid:
		if charge<s.load.share-.001:return false
		charge-=s.load.share
		s.load.paid=true
	return true

func effect(g,s,at,z,f,free=false):
	if not free:
		if not claim(s,f):return
		s.load[f]-=1
	var e=s.el[0][0] if s.el else -1
	var sup=bool(s.el and s.el[0][1])
	count(form_key(e,f))
	if e>=0 and f>=0 and g.bag.on:g.op.discover(g,"mix",e*5+f)
	if secret.takes(self,g,s,at,z,f):return
	match f:
		BURST:burst(g,at,e,sup,s.dmg,s.pot,z)
		SPREAD:
			if z:spread(g,z,e,sup,s.dmg,s.pot)
		SPLIT:split(g,s,at,e,sup)

func form_key(e,f):return str(e)+"/"+str(f)

func burst(g,at,e,sup,dmg,pot,z=null,big=1.):
	var r=(2.5+.35*float(sup))*sqrt(pot)*big*(1.+.25*card(g,BURST))
	var k=bal(e,BURST)
	var hurt=(14.+dmg*.34)*pot*(1.5 if sup else 1.)*heat(g,e)*k
	match e:
		FIRE:
			look.fireball(g,at,.24*r,sup)
			area(g,at,r,hurt*1.25,"FIREBALL",3.,z)
			g.sound.play("boom",-15.,.8 if sup else 1.15)
		ARC:
			look.orb(g,at,r,sup)
			area(g,at,r,hurt*.8,"BALL LIGHTNING",0.,z)
			g.sound.play("shock",-13.,.75)
		ICE:
			look.shards(g,at,r,sup)
			pool(g,ICE,at,at,r*.55,1.5,sup,false,k)
			for o in g.enemies.duplicate():
				if o.health<=0 or g.flat(o).distance_to(at)>r:continue
				var brittle=o.frozen>.3
				strike(g,o,hurt*(2.3 if brittle else .55),at.direction_to(g.flat(o)),false,"SHATTER")
				if brittle:look.shards(g,g.flat(o),1.)
			g.sound.play("ice",-9.,.7)
		ACID:
			look.splash(g,at,r)
			pool(g,ACID,at,at,r*.92,6.5 if sup else 5.,sup,false,k)
			area(g,at,r,hurt*.45,"ACID POOL",0.,z)
			g.sound.play("spit",-10.,.7)
		_:
			g.burst(at,.22*r,true)
			area(g,at,r,hurt,"BLAST",4.,z)
	if e<0:return
	for o in g.enemies.duplicate():
		if o==z or o.health<=0 or g.flat(o).distance_to(at)>r:continue
		touch(g,o,e,sup,at.direction_to(g.flat(o)))
		if e==ARC and o.kind!=7:stun(o,.75)
		if e==ICE and o.kind!=7:o.frozen=maxf(o.frozen,1.1)

func spread(g,z,e,sup,dmg,pot):
	var used={z.get_instance_id():true}
	var links=LINKS+int(sup)+card(g,SPREAD)+int(e==ARC and calling.job(g)==13)
	pot*=heat(g,e)*bal(e,SPREAD)
	match e:
		ARC:
			# The whole pack at once.
			var from=z
			for i in links+1:
				var next=near(g,g.flat(from),5.4,used)
				if not next:break
				used[next.get_instance_id()]=true
				look.bolt(g,g.flat(from),g.flat(next),1.25 if sup else .95,sup)
				strike(g,next,(10.+dmg*.42)*pot*(1.5 if sup else 1.),g.flat(from).direction_to(g.flat(next)),false,"STORM")
				touch(g,next,ARC,sup,Vector2.ZERO)
				from=next
			g.sound.play("shock",-12.,.8 if sup else 1.2)
		FIRE,ICE:crawl(g,z,e,sup,(8.+dmg*.3)*pot,used,links)
		ACID:
			sick[z.get_instance_id()]=[z,2,sup]
			z.poison=maxf(z.poison,5.)
			look.splash(g,g.flat(z),.7)
		_:
			for i in 2:
				var next=near(g,g.flat(z),3.4,used)
				if not next:break
				used[next.get_instance_id()]=true
				g.beam(z.position+Vector3.UP,next.position+Vector3.UP,.03,"ffdc83",.1)
				strike(g,next,dmg*.4,g.flat(z).direction_to(g.flat(next)))

# Fire and frost walk from body to body, slowly enough to watch.
func crawl(g,z,e,sup,amount,used,left):
	if left<=0:return
	var at=g.flat(z)
	later.append([.2 if e==FIRE else .15,func():
		var next=near(g,at,3.9 if sup else 3.4,used)
		if not next:return
		used[next.get_instance_id()]=true
		var to=g.flat(next)
		if e==FIRE:look.lick(g,at,to,sup)
		else:look.frost(g,at,to,sup)
		strike(g,next,amount,at.direction_to(to),false,"WILDFIRE" if e==FIRE else "DEEP WINTER")
		touch(g,next,e,sup,Vector2.ZERO)
		if e==ICE and next.kind!=7:next.frozen=maxf(next.frozen,1.7)
		pool(g,e,to,to,.5,1.8 if e==FIRE else 1.2,sup)
		crawl(g,next,e,sup,amount*.9,used,left-1)])

func split(g,s,at,e,sup):
	var kinds={FIRE:[5,15.,.32,.9],ARC:[4,70.,0.,.45],ICE:[4,34.,0.,.0],ACID:[5,9.,.42,.9],-1:[3,36.,0.,.0]}
	var row=kinds[e]
	var n=row[0]+int(sup)+2*card(g,SPLIT)
	for i in n:
		var c=Shot.new()
		var turn=lerpf(-.8,.8,i/float(n-1))
		if e in [FIRE,ACID]:turn=TAU*i/n+randf_range(-.4,.4)
		if e==ICE:turn=lerpf(-.42,.42,i/float(n-1))
		c.d=s.d.rotated(turn)
		c.p=at+c.d*.1
		c.o=c.p
		c.v=row[1]*randf_range(.7,1.15)
		c.left=g.shot_limit(at,c.d,[4.,4.6,7.5,4.,4.][e])
		c.drop=row[2]
		c.dmg=(6.+s.dmg*.3)*s.pot*(1.4 if sup else 1.)*heat(g,e)*bal(e,SPLIT)
		c.el=s.el.slice(0,1)
		c.child=true
		c.shell=-1
		c.high=1.1
		c.passes=1 if e==ICE else 0
		c.size=.55
		c.hit=s.hit.duplicate()
		c.pot=s.pot
		if e==ARC:
			# A branch is there at once.
			var to=at+c.d*c.left
			var z=null
			for o in g.enemies:
				if o.health<=0 or c.hit.has(o.get_instance_id()):continue
				var diff=g.flat(o)-at
				if diff.length()<4.6 and c.d.angle_to(diff)>-.4 and c.d.angle_to(diff)<.4:
					z=o
					break
			if z:
				to=g.flat(z)
				s.hit[z.get_instance_id()]=true
				strike(g,z,c.dmg*1.2,c.d,false,"FORKED BOLT")
				touch(g,z,ARC,sup,c.d)
			look.bolt(g,at,to,.8,sup)
			continue
		if shots.size()<SHOTS:shots.append(c)
	if e==ARC:g.sound.play("shock",-15.,1.4)

# Piercing shots leave their path behind.
func lane(g,s):
	if s.form!=PIERCE or s.child or not s.el or not claim(s,PIERCE):return
	s.load[PIERCE]-=1
	var long=1.+.6*card(g,PIERCE)
	if g.bag.on:g.op.discover(g,"mix",s.el[0][0]*5+PIERCE)
	if secret.lane(self,g,s):return
	var from=s.o+s.d*minf(1.3,s.o.distance_to(s.p)*.5)
	var to=s.p if s.o.distance_to(s.p)<15. else s.o+s.d*15.
	var sup=s.el[0][1]
	count(form_key(s.el[0][0],PIERCE))
	if s.el[0][0]==ARC:
		if s.links.size()<1:return
		var path=[from]+s.links.slice(0,6)
		if path[-1].distance_to(to)>1.:path.append(to)
		pools.append({"e":ARC,"a":from,"b":to,"r":.55,"left":1.7*long,"tick":0.,"sup":sup,"node":null,"path":path,"mix":false,"k":bal(ARC,PIERCE)})
		trim()
	else:pool(g,s.el[0][0],from,to,.42 if s.el[0][0]==FIRE else .56,(3.2 if s.el[0][0]!=ICE else 2.2)*long,sup,false,bal(s.el[0][0],PIERCE))

# ---------------------------------------------------------------- ground
func pool(g,e,a,b,r,life,sup=false,mix=false,k=1.):
	for old in pools:
		if old.e!=e or old.mix!=mix or old.has("path"):continue
		if old.a.distance_to(a)<maxf(.8,old.r*.7) and old.b.distance_to(b)<maxf(1.6,old.r*.7):
			old.left=maxf(old.left,life)
			return old
	var row={"e":e,"a":a,"b":b,"r":r,"left":life,"tick":.12,"sup":sup,"mix":mix,"node":look.ground(g,e,a,b,r,sup,mix),"puff":0.,"k":k}
	pools.append(row)
	trim()
	return row

func trim():
	while pools.size()>18:
		var old=pools.pop_front()
		if is_instance_valid(old.node):old.node.queue_free()

func soak(g,r,dt):
	r.left-=dt
	look.keep(g,r,dt)
	r.tick-=dt
	if r.tick>0.:return
	r.tick=.38
	for z in g.enemies.duplicate():
		if z.health<=0:continue
		var p=g.flat(z)
		var q=Geometry2D.get_closest_point_to_segment(p,r.a,r.b)
		if r.has("path"):
			q=r.path[0]
			for i in r.path.size()-1:
				var c=Geometry2D.get_closest_point_to_segment(p,r.path[i],r.path[i+1])
				if c.distance_squared_to(p)<q.distance_squared_to(p):q=c
		if p.distance_to(q)>r.r+.3*z.scale.x:continue
		var k=(1.6 if r.sup else 1.)*heat(g,r.e)*r.k
		strike(g,z,[7.,9.,2.,8.][r.e]*k*(1.8 if r.mix else 1.),Vector2.ZERO,false,"GROUND")
		if r.mix:
			look.bolt(g,q,p,.6,r.sup)
			if z.kind!=7:stun(z,.3)
		touch(g,z,r.e,r.sup,Vector2.ZERO,not r.mix)

# ---------------------------------------------------------------- status
# Held still by current. It keeps its own look, ice stays for ice.
func stun(z,time):
	if z.frozen<=.05:z.set_meta("jolt",true)
	z.frozen=maxf(z.frozen,time)

# What a body is made of, read from its looks: it burns, sparks, freezes or
# drips. Its own element hardly bothers it, the opposite one bites deeper.
const ELITE_EL={0:FIRE,1:ARC,2:ACID,3:ICE,4:ACID}
const LINE_EL={4:ACID,5:ARC,6:FIRE,7:ICE}
func native(g,z):
	if z.has_meta("made_of"):return z.get_meta("made_of")
	var e=-1
	if z.has_meta("elite"):e=ELITE_EL.get(z.get_meta("elite"),-1)
	var id=z.get_meta("type_id",-1)
	if e<0 and z.kind!=7 and id>=0 and id<g.op.build.Adapt.LINEAGE.size():e=LINE_EL.get(g.op.build.Adapt.LINEAGE[id],-1)
	z.set_meta("made_of",e)
	return e

func bite(g,z,e):
	var own=native(g,z)
	var k=1.
	if own==e:k=.35
	elif own>=0 and own+e==FIRE+ICE and own!=ARC:k=1.5
	if e==ICE and z.scale.x>1.3:k*=.65
	return k

func touch(g,z,e,sup,dir,mix=true):
	if not is_instance_valid(z) or z.health<=0:return
	var tough=z.kind==7
	var h=heat(g,e)*bite(g,z,e)
	match e:
		FIRE:z.burning=maxf(z.burning,(4.4 if sup else 2.6)*h)
		ARC:
			if not tough and h>=.5:stun(z,.26 if sup else .13)
		ICE:
			z.frozen=maxf(z.frozen,(1.2 if sup else .65)*h)
			z.remove_meta("jolt")
		ACID:
			z.poison=maxf(z.poison,(4.4 if sup else 2.8)*h)
			if z.shield>0.:
				z.shield=maxf(0.,z.shield-(34. if sup else 20.))
				if z.shield<=0. and z.plate:z.plate.visible=false
	var id=z.get_instance_id()
	if not marks.has(id):marks[id]={"z":z,"t":[0.,0.,0.,0.],"rest":0.,"brittle":0.,"show":randf()*.1}
	var m=marks[id]
	m.t[e]=MEMORY
	if not mix or m.rest>0.:return
	for other in 4:
		if other==e or m.t[other]<=0.:continue
		m.t[other]=0.
		m.t[e]=0.
		m.rest=REST
		# One beat later, so the first colour is seen before the answer.
		var a=mini(e,other)
		var b=maxi(e,other)
		later.append([.07,func():react(g,z,a*4+b,sup)])
		return

func react(g,z,key,sup):
	if not is_instance_valid(z):return
	var p=g.flat(z)
	var k=(1.4 if sup else 1.)*sqrt(maxf(heat(g,key/4),heat(g,key%4))*calling.reaction(g))
	calling.reacted(g,p,key,sup)
	if g.bag.grip()=="twin":g.heal(1.+g.bag.grip_rank())
	count("react"+str(key))
	look.event(g,key,p,k,sup)
	if g.bag.on:g.op.discover(g,"react",key)
	if not "r"+str(key) in seen:
		seen.append("r"+str(key))
		g.notify_player(REACTIONS[key][1 if g.language==1 else 0])
	match key:
		1:
			look.fireball(g,p,.56*k,sup)
			look.orb(g,p,2.6*k,sup)
			area(g,p,2.8*k,44.*k,"OVERLOAD",5.)
			g.sound.play("boom",-12.,1.3)
			g.sound.play("shock",-12.)
		2:
			look.steam(g,p,3.2*k)
			area(g,p,3.4*k,14.*k,"STEAM BURST",15.)
			g.sound.play("flame",-9.,1.7)
		3:
			look.fireball(g,p,.68*k,sup)
			look.splash(g,p,2.6*k)
			area(g,p,3.1*k,58.*k,"CHEMICAL BLAST",7.)
			g.sound.play("boom",-10.,.9)
		6:
			look.shards(g,p,2.2*k,sup)
			strike(g,z,52.*k,Vector2.ZERO,false,"SHATTER")
			var used={z.get_instance_id():true}
			var from=p
			for i in 3+int(sup)+int(calling.job(g)==13):
				var next=near(g,from,7.6,used)
				if not next:break
				used[next.get_instance_id()]=true
				look.bolt(g,from,g.flat(next),1.1,sup)
				strike(g,next,30.*k,from.direction_to(g.flat(next)),false,"SHATTER")
				from=g.flat(next)
			g.sound.play("ice",-8.,1.2)
		7:
			pool(g,ACID,p,p,2.1*k,3.4,sup,true)
			look.splash(g,p,1.6)
			g.sound.play("shock",-11.,.8)
		11:
			if marks.has(z.get_instance_id()):marks[z.get_instance_id()].brittle=5.5
			z.shield=0.
			if z.plate:z.plate.visible=false
			look.shards(g,p,.9,sup)
			look.splash(g,p,.8)
			g.sound.play("ice",-9.,.6)

# ---------------------------------------------------------------- grenade
var grow=0.
func limit(g):return g.bag.grenades(g) if g.bag.on else 1
func pause(g):return REGEN*(.7 if g.op.build.perk("nadefast") else 1.)

func throw(g,direction):
	if stock<=0 or g.state!="play" or g.convoy.driving:return false
	if stock==limit(g):grow=pause(g)
	stock-=1
	ready=grow if stock==0 else 0.
	g.player.toss=.37
	g.player.Poses.play(g.player,"throw","ball")
	var from=g.flat(g.player)
	var to=g.throw_target(direction)
	var gap=g.shot_limit(from,from.direction_to(to),from.distance_to(to))
	lobs.append({"a":from,"b":from+from.direction_to(to)*(gap-.2),"t":0.,"life":.52,"slot":nade,"d":from.direction_to(to),"small":false,"hops":HOPS+card(g,BOUNCE) if nade==4+BOUNCE else 0})
	return true

func crack(g,l):
	if l.has("gun"):
		shelled(g,l)
		return
	var e=l.slot if l.slot in [0,1,2,3] else calling.grenade(g)
	var f=l.slot-4 if l.slot>3 else -1
	var p=l.b
	var k=(.55 if l.small else 1.)*(1.+.3*g.op.build.perk("naderange"))*sqrt(pot[2])
	look.fireball(g,p,(.72 if e in [-1,FIRE] else .34)*k,false)
	area(g,p,(4.2 if f==BURST else 3.1)*k,(92. if f==BURST else 74.)*k,"GRENADE",8.)
	g.arena.wreckage.pressure(g,p,2.6*k,roundi(80*k))
	g.sound.play("boom",-9.,1.1)
	count("grenade")
	if e>=0:burst(g,p,e,false,60.,1.3*pot[2],null,1.25*(1.+.3*g.op.build.perk("naderange")))
	match f:
		BOUNCE:
			if l.hops>0:
				var z=near(g,p+l.d*2.,5.5)
				var to=g.flat(z) if z else p+l.d*2.6
				var gap=g.shot_limit(p,p.direction_to(to),p.distance_to(to))
				lobs.append({"a":p,"b":p+p.direction_to(to)*maxf(.1,gap-.2),"t":0.,"life":.36,"slot":l.slot,"d":l.d,"small":true,"hops":l.hops-1})
		SPLIT:
			for i in 4:
				var d=l.d.rotated(TAU*i/4.+.78)
				lobs.append({"a":p,"b":p+d*maxf(.2,g.shot_limit(p,d,2.7)-.2),"t":0.,"life":.4,"slot":-1,"d":d,"small":true,"hops":0})
		SPREAD:
			var z=near(g,p,4.5)
			if z:spread(g,z,-1,false,90.,1.)
			for i in 3:
				var o=near(g,p,7.,{z.get_instance_id():true} if z else {})
				if o:strike(g,o,40.,p.direction_to(g.flat(o)),false,"GRENADE")
		PIERCE:
			for i in 10:
				var c=Shot.new()
				c.d=Vector2.from_angle(TAU*i/10.)
				c.p=p
				c.o=p
				c.v=44.
				c.left=g.shot_limit(p,c.d,8.)
				c.dmg=30.
				c.child=true
				c.passes=5
				c.shell=-1
				c.size=.7
				if shots.size()<SHOTS:shots.append(c)

func shelled(g,l):
	var e=l.el[0][0] if l.el else -1
	var sup=bool(l.el and l.el[0][1])
	var k=.6 if l.small else 1.
	g.detonate(l.b,2.9*k,roundi(l.dmg*k*.8),false,g.GUNS[l.gun])
	if e>=0:burst(g,l.b,e,sup,l.dmg*.5*k,l.pot*k)
	var z=near(g,l.b,4.)
	for f in [l.f,l.f2]:
		match f:
			BOUNCE:
				if l.hops<=0:continue
				var next=near(g,l.b+l.d*2.,5.5)
				var to=g.flat(next) if next else l.b+l.d*2.6
				var row=l.duplicate()
				row.merge({"a":l.b,"b":to,"t":0.,"life":.36,"small":true,"hops":l.hops-1},true)
				lobs.append(row)
			SPREAD:
				if z:spread(g,z,e,sup,l.dmg*.6,l.pot)
			BURST:burst(g,l.b,e,sup,l.dmg*.6,l.pot,null,1.3)
			SPLIT,PIERCE:
				if l.small:continue
				for i in 4:
					var d=l.d.rotated(TAU*i/4.+.78)
					var row=l.duplicate()
					row.merge({"a":l.b,"b":l.b+d*maxf(.2,g.shot_limit(l.b,d,2.8)-.2),"t":0.,"life":.4,"small":true,"f":-1,"f2":-1,"dmg":l.dmg*.5},true)
					lobs.append(row)

# ---------------------------------------------------------------- underbarrel
func guard(g,dt):
	bay=maxf(0.,bay-dt)
	jab=maxf(0.,jab-dt*4.)
	if bay>0. or g.convoy.driving:return
	var from=g.flat(g.player)
	var z=near(g,from,2.0 if under!=BOOMSTICK else 2.9)
	if not z:return
	var d=from.direction_to(g.flat(z))
	var tip=from+d*1.1
	var el=[[core,INNATE.get(g.gun,-1)==core]] if core>=0 else []
	jab=1.
	count("under"+str(under))
	match under:
		0:
			bay=2.6
			for o in g.enemies:
				if g.flat(o).distance_to(from)<2.2 and o.kind!=7:o.knock+=from.direction_to(g.flat(o))*11.
			g.sound.play("hit",-14.)
		SAWBLADE:
			bay=.62
			for o in g.enemies.duplicate():
				var gap=g.flat(o)-from
				if gap.length()<2.3 and gap.normalized().dot(d)>.2:
					strike(g,o,46.,d,false,"SAW BLADE")
					for e in el:touch(g,o,e[0],e[1],d)
			look.grind(g,tip,d,el)
			g.sound.play("metal",-12.,1.5)
		BOOMSTICK:
			bay=1.7
			for o in g.enemies.duplicate():
				var gap=g.flat(o)-from
				if gap.length()<4.2 and gap.normalized().dot(d)>.82:
					strike(g,o,lerpf(64.,26.,gap.length()/4.2),d,false,"BOOMSTICK")
					if o.kind!=7:o.knock+=d*13.
					for e in el:touch(g,o,e[0],e[1],d)
			look.cone(g,tip,d,3.2,hue(el))
			g.sound.play("gun_shotgun",-9.,1.2)
		TORCH:
			bay=1.5
			for i in 3:later.append([i*.13,func():
				for o in g.enemies.duplicate():
					var gap=g.flat(o)-g.flat(g.player)
					if gap.length()<3.5 and gap.normalized().dot(d)>.72:
						strike(g,o,13.,d,false,"TORCH")
						touch(g,o,FIRE,false,d)
						for e in el:touch(g,o,e[0],e[1],d)
				look.torch(g,g.flat(g.player)+d*.9,d)])
			g.sound.play("flame",-9.)
		JAW:
			bay=1.4
			strike(g,z,96.,d,false,"ZOMBIE JAW")
			for e in el:touch(g,z,e[0],e[1],d)
			if is_instance_valid(z) and z.health<=0:g.heal(4.)
			look.bite(g,g.flat(z),d)
			g.sound.play("crush",-6.)
		_:secret.under(self,g,z,from,d,el)

# ----------------------------------------------------------------
func tick(g,dt):
	if not live(g):return
	if stock<limit(g):
		grow-=dt
		if grow<=0.:
			stock+=1
			grow=pause(g)
	else:stock=limit(g)
	ready=grow if stock==0 else 0.
	if g.drill.profile:g.drill.table.feed(g,dt)
	crawlers(g,dt)
	secret.tick(self,g,dt)
	calling.tick(g,dt)
	guard(g,dt)
	for i in range(later.size()-1,-1,-1):
		later[i][0]-=dt
		if later[i][0]<=0.:later.pop_at(i)[1].call()
	for s in shots.duplicate():
		if advance(g,s,dt):shots.erase(s)
	for i in range(pools.size()-1,-1,-1):
		soak(g,pools[i],dt)
		if pools[i].left<=0.:
			if is_instance_valid(pools[i].node):pools[i].node.queue_free()
			pools.remove_at(i)
	for l in lobs.duplicate():
		l.t+=dt/l.life
		if l.t>=1.:
			lobs.erase(l)
			crack(g,l)
	for id in sick.keys():
		var row=sick[id]
		if not is_instance_valid(row[0]):sick.erase(id)
		elif row[0].health<=0:
			sick.erase(id)
			pass_on(g,row)
		elif row[0].poison<=0.:sick.erase(id)
	for id in marks.keys():
		var m=marks[id]
		if not is_instance_valid(m.z) or m.z.health<=0:
			marks.erase(id)
			continue
		m.rest-=dt
		m.brittle-=dt
		for e in 4:m.t[e]-=dt
		m.show-=dt
		if m.show<=0.:
			m.show=.13
			look.status(g,m)
	look.draw(g,self,dt)

# The dead hand their acid to the next.
func pass_on(g,row):
	var p=g.flat(row[0])
	count("plague")
	look.splash(g,p,1.5)
	pool(g,ACID,p,p,.8,2.5,row[2])
	var used={}
	for i in LINKS:
		var next=near(g,p,4.4,used)
		if not next:break
		used[next.get_instance_id()]=true
		look.drip(g,p,g.flat(next))
		strike(g,next,18.,p.direction_to(g.flat(next)),false,"PLAGUE")
		touch(g,next,ACID,row[2],Vector2.ZERO)
		if is_instance_valid(next) and row[1]>0 and not sick.has(next.get_instance_id()):
			next.poison=maxf(next.poison,5.)
			sick[next.get_instance_id()]=[next,row[1]-1,row[2]]
	g.sound.play("spit",-11.)
