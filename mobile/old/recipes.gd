extends RefCounted
# Twelve secret recipes on top of combo.gd: a certain gun with a certain element
# and shape (two also ask for a living part) does one thing no other gun does.
# Nothing is chosen or pressed. The first time it happens the gun gets its name.
#   made()   which recipe the gun in hand is, known or not
#   shown()  the same, but only after it was found
# Between two of its tricks the gun keeps firing the ordinary combination at
# EASE of its strength, so a recipe is another way to win, not a stronger one.
const Draw=preload("res://old/recipes_look.gd")
enum {FIRE,ARC,ICE,ACID}
enum {BOUNCE,SPREAD,PIERCE,BURST,SPLIT}
# The same order as in recipes_look.gd. Saved in the collection, so permanent.
enum {WHEEL,FUSE,PIN,LINE,CLOUD,THUNDER,NAILS,SNOW,GATE,SIXTH,JELLY,BUBBLE}
enum {HOW,GUNS,EL,SHAPE,PART,WAIT,MOST,LIFE,REACH,HURT,LAST}
const FIRST=20    # collection number of the first one, after the 20 pairs
const EASE=.85
# seconds between two, how many at once, seconds it lives, reach in metres,
# damage per touch, damage when it ends. All before part ranks and cards.
const LIST=[
	["wheel",[3],FIRE,BOUNCE,"",1.6,4,2.2,.62,26.,18.],
	["fuse",[0,7,8],FIRE,SPREAD,"",1.5,3,5.,1.5,20.,0.],
	["pin",[21],FIRE,SPLIT,"",1.9,2,1.6,3.1,14.,24.],
	["line",[8,10,25],ARC,PIERCE,"",1.6,2,3.3,.45,11.,0.],
	["cloud",[2,4,11,32],ARC,SPREAD,"",2.6,2,2.5,2.7,23.,0.],
	["thunder",[18,28],ARC,BURST,"",2.6,2,2.6,3.6,11.,26.],
	["nails",[17,20],ICE,SPLIT,"",1.4,3,2.1,1.7,30.,16.],
	["snow",[9,19,26],ICE,BURST,"",2.4,2,2.1,2.,14.,24.],
	["gate",[2,4,11,14,26],ICE,PIERCE,"",3.2,2,2.8,1.5,12.,28.],
	["sixth",[5,27],ACID,BURST,"",0.,2,5.,2.6,9.,30.],
	["jelly",[1,6,7,31],ACID,BOUNCE,"tendon",2.2,2,9.,1.1,19.,34.],
	["bubble",[12,23],ACID,SPLIT,"lung",2.2,6,1.7,1.6,0.,32.]]
# Fitted part and the item numbers in bag.gd that will do.
const PARTS={"tendon":["form",[8,33]],"lung":["grip",[18]]}
const NAMES=[
	["FLAME WHEELS","BÁNH XE LỬA","Burning wheels roll down the road and off the walls","Bánh lửa lăn dọc đường, đụng tường thì bật lại"],
	["SLOW FUSE","NGÒI NỔ CHẬM","A fuse burns from body to body, each one pops","Ngòi cháy chạy từ con này sang con khác, tới đâu nổ tới đó"],
	["CATHERINE WHEEL","PHÁO HOA XOAY","The saw spins in place and throws arms of fire","Lưỡi cưa xoay tại chỗ, phun lửa ra ba phía"],
	["CLOTHESLINE","DÂY PHƠI XÁC","A live wire stays strung between two bodies","Dây điện căng giữa hai con, con nào vướng vào là giật"],
	["PRIVATE STORM","CƠN GIÔNG RIÊNG","A small thundercloud follows them and strikes","Đám mây nhỏ bám theo bầy và giáng sét"],
	["ROLLING THUNDER","SẤM LĂN","A ball of lightning rolls on and shocks all it passes","Cầu sét lăn đi, giật mọi con nó lướt qua"],
	["ICICLE NAILS","ĐINH BĂNG","Nails them to the wall, icicles grow around","Đóng zombie lên tường, gai băng mọc quanh"],
	["SNOWBALL","CẦU TUYẾT","Rolls on, sweeps them up and grows","Lăn tới, cuốn zombie theo, càng cuốn càng to"],
	["ICE BARRICADE","LŨY BĂNG","Raises a wall of ice that nobody walks through","Dựng tường băng chắn ngang, zombie không qua được"],
	["SIXTH ROUND","VIÊN THỨ SÁU","Every sixth round melts a pit that drags them in","Cứ viên thứ sáu, đất tan thành hố và kéo zombie xuống"],
	["JUMPING JELLY","THẠCH NHẢY","A lump of acid hops from head to head and grows","Cục thạch axit nhảy từ đầu này sang đầu kia, càng nhảy càng to"],
	["BUBBLE GUN","SÚNG BONG BÓNG","Acid bubbles lift them off the ground, then burst","Bong bóng axit nhấc bổng zombie rồi vỡ"]]
# Underbarrel pieces that live here. Numbers as in combo.gd UNDER.
enum {ZAPPER=5,GLOVE}
const ZAP=[50.,34.,22.]
const PUNCH=[62.,28.]

var things=[]
var rest=[]
var known={}
var asked=false
var art=Draw.new()

func _init():
	rest.resize(LIST.size())
	rest.fill(0.)

func forget():
	known.clear()
	asked=false
	sweep()

func sweep():
	things.clear()
	rest.fill(0.)
	art.sweep()

# ---------------------------------------------------------------- which one
func has(g,part):
	if part=="" or not g.bag.on:return true
	var row=g.bag.s.fit[PARTS[part][0]]
	return row!=null and row[0] in PARTS[part][1]

func made(c,g,gun=-1):
	if c.form<0:return -1
	if gun<0:gun=g.gun
	for i in LIST.size():
		var r=LIST[i]
		if r[SHAPE]!=c.form and r[SHAPE]!=c.form2 or not gun in r[GUNS] or not has(g,r[PART]):continue
		if c.elements(gun).any(func(q):return q[0]==r[EL]):return i
	return -1

func learned(g):
	if not asked:
		asked=true
		for i in LIST.size():
			if "mix.%d"%(FIRST+i) in g.account.codex:known[i]=true
	return known

func shown(c,g,gun=-1):
	var i=made(c,g,gun)
	return i if i>=0 and learned(g).has(i) else -1

func title(c,g,gun=-1):
	var i=shown(c,g,gun)
	return NAMES[i][int(g.language==1)] if i>=0 else ""

func reveal(c,g,i):
	if learned(g).has(i):return
	known[i]=true
	if g.bag.on:g.op.discover(g,"mix",FIRST+i)
	var k=int(g.language==1)
	g.note=NAMES[i][k]
	g.detail=NAMES[i][2+k]
	g.toast=3.4
	g.sound.found(3)
	art.birth(g,c,LIST[i][EL])

# ---------------------------------------------------------------- hooks of combo.gd
# A round leaves the barrel. The marked ones are drawn as what they carry.
func mark(c,g,s):
	var i=made(c,g)
	if i<0:return
	s.set_meta("recipe",i)
	if i==SIXTH:
		if (int(g.capacity(g.gun))-int(g.ammo[g.gun]))%6==0:s.set_meta("hot",true)
	elif rest[i]<=0.:s.set_meta("hot",true)

# Spread, burst and split. True when the recipe took the place of the effect.
func takes(c,g,s,at,z,f):
	var i=s.get_meta("recipe") if s.has_meta("recipe") else made(c,g)
	if i<0 or LIST[i][SHAPE]!=f:return false
	if attempt(c,g,i,s,at,z):return true
	s.pot*=EASE
	return false

# A bouncing round has hit somebody. True when it turned into something else.
func skips(c,g,s,at,z):
	if s.child or s.get_meta("recipe",-1)!=JELLY:return false
	return attempt(c,g,JELLY,s,at,z)

# A piercing round is spent.
func lane(c,g,s):
	var i=s.get_meta("recipe",-1)
	if i<0 or LIST[i][SHAPE]!=PIERCE or s.links.is_empty():return false
	# The other pellets of the same shot do not leave their lines as well.
	if i==GATE and rest[i]>LIST[i][WAIT]-.35:return true
	return attempt(c,g,i,s,s.links[0],null)

# The flamethrower licks somebody.
func cone(c,g,s):
	return made(c,g)==WHEEL and attempt(c,g,WHEEL,s,s.o,null)

func attempt(c,g,i,s,at,z):
	var r=LIST[i]
	if rest[i]>0. or i==SIXTH and not s.has_meta("hot"):return false
	if things.filter(func(t):return t.k==i).size()>=r[MOST]:return false
	if not call(r[HOW],c,g,s,at,z):return false
	rest[i]=r[WAIT]
	c.count("recipe%d"%i)
	reveal(c,g,i)
	return true

# ---------------------------------------------------------------- shared
func add(c,g,i,s,p,more={}):
	var r=LIST[i]
	var sup=s.el.any(func(q):return q[0]==r[EL] and q[1])
	var t={"k":i,"p":p,"d":s.d,"left":r[LIFE],"age":0.,"tick":0.,"r":r[REACH],"sup":sup,"f":c.pot[1]*c.heat(g,r[EL])*(1.3 if sup else 1.),"hit":{},"turn":0.,"big":.5,"walls":0}
	t.merge(more,true)
	things.append(t)
	return t

func hurt(c,g,t,z,amount,dir):
	if amount>0.:c.strike(g,z,amount*t.f,dir,false,NAMES[t.k][0])
	c.touch(g,z,LIST[t.k][EL],t.sup,dir)

func blow(c,g,t,p,r,amount,push=0.):
	for z in g.enemies.duplicate():
		var gap=g.flat(z)-p
		if z.health<=0 or not z.visible or gap.length()>r+.3*z.scale.x:continue
		hurt(c,g,t,z,amount*(1.-.35*minf(1.,gap.length()/r)),gap.normalized())
		if push>0. and z.health>0 and z.kind!=7:z.knock+=gap.normalized()*push

# Bodies that can be thrown, nailed and lifted. Alphas and giants cannot.
func light(z):return is_instance_valid(z) and z.health>0 and z.kind!=7 and z.scale.x<1.35 and z.airborne<=0.

# One step along the ground. True when it came off a wall.
func roll(c,g,t,dt,speed):
	var go=speed*dt
	var free=g.shot_limit(t.p,t.d,go+t.big)
	if free<go+t.big-.001 or g.within_map(t.p+t.d*go).distance_to(t.p+t.d*go)>.05:
		var n=c.normal(g,t.p+t.d*free,t.d) if free<go+t.big-.001 else -t.d
		t.d=t.d.bounce(n) if n!=Vector2.ZERO else -t.d
		t.walls+=1
		t.hit.clear()
		return true
	t.p+=t.d*go
	t.turn+=go/t.big
	return false

func tick(c,g,dt):
	for i in rest.size():rest[i]=maxf(0.,rest[i]-dt)
	for i in range(things.size()-1,-1,-1):
		if i>=things.size():break
		var t=things[i]
		t.age+=dt
		t.left-=dt
		t.tick-=dt
		if call("go_"+LIST[t.k][HOW],c,g,t,dt) and i<things.size():things.remove_at(i)

# ---------------------------------------------------------------- fire
func wheel(c,g,s,_at,_z):
	if g.shot_limit(s.o,s.d,2.2)<2.1:return false
	var p=s.o+s.d*1.3
	add(c,g,WHEEL,s,p,{"big":LIST[WHEEL][REACH],"from":p})
	g.sound.play("flame",-9.,.62)
	return true

func go_wheel(c,g,t,dt):
	var bump=roll(c,g,t,dt,lerpf(5.,10.,clampf(t.left,0.,1.)))
	for z in g.enemies.duplicate():
		var id=z.get_instance_id()
		if z.health<=0 or not z.visible or t.hit.has(id):continue
		var gap=g.flat(z)-t.p
		if gap.length()>t.big+.38*z.scale.x:continue
		t.hit[id]=true
		hurt(c,g,t,z,LIST[WHEEL][HURT],t.d)
		var side=t.d.orthogonal()
		if z.kind!=7:z.knock+=side*signf(side.dot(gap)+.001)*6.
	if bump:g.sound.play("thud",-13.,1.2)
	if bump or t.p.distance_to(t.from)>2.6:
		c.pool(g,FIRE,t.from,t.p,.34,1.4,t.sup,false,.45)
		t.from=t.p
	if t.left>0. and t.walls<5:return false
	c.look.fireball(g,t.p,.34,t.sup)
	blow(c,g,t,t.p,1.5,LIST[WHEEL][LAST],3.)
	return true

func fuse(c,g,s,at,z):
	if not is_instance_valid(z):return false
	var used={z.get_instance_id():true}
	var path=[[at,z]]
	for i in 4+c.card(g,SPREAD):
		var next=c.near(g,path[-1][0],5.4,used)
		if not next:break
		used[next.get_instance_id()]=true
		path.append([g.flat(next),next])
	if path.size()<2:return false
	add(c,g,FUSE,s,at,{"path":path,"at":0})
	g.sound.play("sizzle",-8.,1.2)
	return true

func go_fuse(c,g,t,dt):
	for row in t.path:
		if is_instance_valid(row[1]) and row[1].health>0:row[0]=g.flat(row[1])
	var to=t.path[t.at+1][0]
	var go=dt*11.
	if t.p.distance_to(to)>go:
		t.p+=t.p.direction_to(to)*go
		return t.left<=0.
	t.p=to
	t.at+=1
	c.look.fireball(g,to,.32,t.sup)
	blow(c,g,t,to,t.r,LIST[FUSE][HURT],4.)
	g.sound.play("boom",-18.,1.35+.1*t.at)
	return t.at>=t.path.size()-1

func pin(c,g,s,at,_z):
	add(c,g,PIN,s,at)
	g.sound.play("gun_saw",-10.,1.3)
	g.sound.play("flame",-12.,1.3)
	return true

func go_pin(c,g,t,dt):
	t.turn+=dt*7.
	if g.shot_limit(t.p,t.d,.9)>=.9:t.p+=t.d*dt*1.2
	if t.tick<=0.:
		t.tick=.15
		for z in g.enemies.duplicate():
			var gap=g.flat(z)-t.p
			if z.health<=0 or not z.visible or gap.length()>t.r+.3*z.scale.x:continue
			# Three arms a third of a turn apart.
			var off=absf(wrapf((gap.angle()-t.turn)*3.,-PI,PI))/3.
			if gap.length()<.9 or off<.42:hurt(c,g,t,z,LIST[PIN][HURT],Vector2.from_angle(t.turn+PI*.5))
	if t.left>0.:return false
	c.look.fireball(g,t.p,.4,t.sup)
	blow(c,g,t,t.p,2.,LIST[PIN][LAST],4.)
	g.sound.play("boom",-16.,1.3)
	return true

# ---------------------------------------------------------------- shock
func line(c,g,s,at,_z):
	var who=s.hit.keys().map(func(id):return instance_from_id(id))
	if who.is_empty():return false
	var a=[at,who[0]]
	var b=[s.links[-1],who[-1]]
	if s.links.size()<2:
		# One body only: the other end finds somebody close, or a stake.
		var next=c.near(g,at,6.,s.hit)
		b=[g.flat(next),next] if next else [at+s.d*minf(5.,at.distance_to(s.p)),null]
	if a[0].distance_to(b[0])<1.2:return false
	add(c,g,LINE,s,at,{"a":a,"b":b})
	g.sound.play("shock",-10.,1.35)
	return true

func go_line(c,g,t,dt):
	for pair in [[t.a,t.b],[t.b,t.a]]:
		var z=pair[0][1]
		if not is_instance_valid(z) or z.health<=0:continue
		pair[0][0]=g.flat(z)
		if light(z):z.knock=z.knock.move_toward(pair[0][0].direction_to(pair[1][0])*2.6,dt*60.)
	if t.a[0].distance_to(t.b[0])>10.:return true
	if t.tick<=0.:
		t.tick=.3
		for z in g.enemies.duplicate():
			if z.health<=0 or not z.visible:continue
			var p=g.flat(z)
			var q=Geometry2D.get_closest_point_to_segment(p,t.a[0],t.b[0])
			if p.distance_to(q)>t.r+.3*z.scale.x:continue
			hurt(c,g,t,z,LIST[LINE][HURT],Vector2.ZERO)
			if is_instance_valid(z) and z.kind!=7:c.stun(z,.24)
	return t.left<=0.

func cloud(c,g,s,at,z):
	if not z:return false
	add(c,g,CLOUD,s,at,{"puff":0.,"tick":.3})
	g.sound.play("shock",-11.,.5)
	return true

func go_cloud(c,g,t,dt):
	var next=c.near(g,t.p,6.)
	if next:t.p=t.p.move_toward(g.flat(next),dt*2.)
	if t.tick<=0.:
		t.tick=.38
		var pack=g.enemies.filter(func(z):return z.health>0 and z.visible and g.flat(z).distance_to(t.p)<t.r)
		if pack:
			var z=pack[randi()%pack.size()]
			var p=g.flat(z)
			art.thunderbolt(g,c,t.p,p,t.sup)
			hurt(c,g,t,z,LIST[CLOUD][HURT],Vector2.ZERO)
			if is_instance_valid(z) and z.kind!=7:c.stun(z,.3)
			for o in pack:
				if o==z or not is_instance_valid(o) or g.flat(o).distance_to(p)>1.2:continue
				hurt(c,g,t,o,LIST[CLOUD][HURT]*.5,p.direction_to(g.flat(o)))
			g.sound.play("shock",-13.,randf_range(.8,1.1))
	return t.left<=0.

func thunder(c,g,s,at,_z):
	add(c,g,THUNDER,s,at-s.d*.3,{"big":.55})
	g.sound.play("shock",-8.,.6)
	return true

func go_thunder(c,g,t,dt):
	roll(c,g,t,dt,4.4)
	if t.tick<=0.:
		t.tick=.26
		var used={}
		for i in 2+int(t.sup):
			var z=c.near(g,t.p,t.r,used)
			if not z:break
			used[z.get_instance_id()]=true
			c.look.bolt(g,t.p,g.flat(z),.8,t.sup,.2)
			hurt(c,g,t,z,LIST[THUNDER][HURT],t.p.direction_to(g.flat(z)))
		if used:g.sound.play("el_shot_shock",-19.,1.3)
	if t.left>0. and t.walls<4:return false
	c.look.orb(g,t.p,2.6,t.sup)
	for z in g.enemies.duplicate():
		if z.health>0 and z.kind!=7 and g.flat(z).distance_to(t.p)<2.6:c.stun(z,.6)
	blow(c,g,t,t.p,2.6,LIST[THUNDER][LAST],3.)
	g.sound.play("shock",-9.,.75)
	return true

# ---------------------------------------------------------------- ice
func nails(c,g,s,at,z):
	var body=z if light(z) else null
	if not body:
		var next=c.near(g,at,1.9)
		if light(next):body=next
	if body:at=g.flat(body)
	var gap=g.shot_limit(at,s.d,6.)
	var wall=gap<5.99
	var to=g.resolve(at+s.d*(maxf(0.,gap-.42) if wall else 1.6),.35)
	# n points from the wall to the shooter.
	add(c,g,NAILS,s,at,{"from":at,"to":to,"z":body,"wall":wall,"n":c.normal(g,at+s.d*gap,s.d) if wall else -s.d,"stuck":false})
	return true

func go_nails(c,g,t,_dt):
	if not t.stuck:
		var k=clampf(t.age/.13,0.,1.)
		if light(t.z):
			t.z.position=g.surface(t.from.lerp(t.to,k))
			t.z.frozen=maxf(t.z.frozen,.4)
		if k<1.:return false
		t.stuck=true
		blow(c,g,t,t.to,t.r,LIST[NAILS][HURT],3.)
		c.look.shards(g,t.to,1.1,t.sup)
		g.sound.play("crack_ice",-6.,1.1)
		g.sound.play("thud",-9.,.9)
	if light(t.z):
		t.z.position=g.surface(t.to)
		t.z.knock=Vector2.ZERO
		t.z.frozen=maxf(t.z.frozen,.3)
	if t.left>0.:return false
	c.look.shards(g,t.to,1.3,t.sup)
	blow(c,g,t,t.to,t.r,LIST[NAILS][LAST],2.)
	g.sound.play("ice",-13.,1.1)
	return true

func snow(c,g,s,at,_z):
	add(c,g,SNOW,s,at-s.d*.4,{"big":.45,"got":0})
	g.sound.play("thud",-11.,.7)
	return true

func go_snow(c,g,t,dt):
	var bump=roll(c,g,t,dt,6.6)
	for z in g.enemies.duplicate():
		if z.health<=0 or not z.visible or z.airborne>0.:continue
		var id=z.get_instance_id()
		if g.flat(z).distance_to(t.p)>t.big+.5*z.scale.x:continue
		if not t.hit.has(id):
			t.hit[id]=true
			t.got+=1
			t.big=minf(1.2,.45+.13*t.got)
			hurt(c,g,t,z,LIST[SNOW][HURT],t.d)
			g.sound.play("crack_ice",-16.,1.4)
			# It breaks on whoever is too heavy to carry.
			if z.kind==7 or z.scale.x>=1.35:t.left=0.
		if light(z):
			z.knock=t.d*8.
			z.frozen=maxf(z.frozen,.4)
	if t.left>0. and not bump and t.got<8:return false
	var r=t.r+.12*t.got
	c.look.shards(g,t.p,r,t.sup)
	c.pool(g,ICE,t.p,t.p,r*.5,1.4,t.sup,false,.6)
	blow(c,g,t,t.p,r,LIST[SNOW][LAST]+4.*t.got,6.)
	g.sound.play("ice",-7.,.7)
	g.sound.play("thud",-9.,.6)
	return true

func gate(c,g,s,at,_z):
	var p=at-s.d*.8
	var side=s.d.orthogonal()
	var a=g.shot_limit(p,side,2.4)
	var b=g.shot_limit(p,-side,2.4)
	if a+b<1.6:return false
	add(c,g,GATE,s,p,{"a":a,"b":b,"cool":{}})
	g.sound.play("crack_ice",-5.,.7)
	return true

func go_gate(c,g,t,_dt):
	var side=t.d.orthogonal()
	for z in g.enemies.duplicate():
		if z.health<=0 or not z.visible or z.airborne>0.:continue
		var rel=g.flat(z)-t.p
		var across=rel.dot(side)
		var along=rel.dot(t.d)
		var keep=.4+.3*z.scale.x
		if across>t.a+.25 or across<-t.b-.25 or absf(along)>=keep:continue
		if z.kind==7:
			t.left=0.
			break
		var way=-1. if along<0. else 1.
		z.position=g.surface(g.resolve(t.p+side*across+t.d*way*keep,.3))
		z.knock=Vector2.ZERO
		var id=z.get_instance_id()
		if t.cool.get(id,0.)>t.age:continue
		t.cool[id]=t.age+.5
		hurt(c,g,t,z,LIST[GATE][HURT],t.d*way)
	if t.left>0.:return false
	var from=t.p+side*t.a
	var to=t.p-side*t.b
	for i in 3:c.look.shards(g,from.lerp(to,(i+.5)/3.),1.2,t.sup)
	for z in g.enemies.duplicate():
		if z.health<=0 or not z.visible:continue
		var p=g.flat(z)
		var q=Geometry2D.get_closest_point_to_segment(p,from,to)
		if p.distance_to(q)>t.r+.3*z.scale.x:continue
		hurt(c,g,t,z,LIST[GATE][LAST],q.direction_to(p))
	g.sound.play("ice",-7.,.8)
	return true

# ---------------------------------------------------------------- acid
func sixth(c,g,s,at,_z):
	# The ground really gives way, like under an explosion.
	g.arena.wreckage.excavate(g,at,.9)
	for z in g.enemies:
		if g.flat(z).distance_to(at)<5.:z.position.y=g.arena.terrain.height(g.flat(z))
	if g.state=="play":g.player.position.y=g.arena.terrain.height(g.flat(g.player))
	var t=add(c,g,SIXTH,s,at)
	c.look.splash(g,at,2.4)
	c.pool(g,ACID,at,at,1.7,t.left,t.sup,false,.7)
	blow(c,g,t,at,2.,LIST[SIXTH][LAST])
	g.sound.play("sizzle",-4.,.7)
	g.sound.play("splash",-8.,.7)
	return true

func go_sixth(c,g,t,dt):
	var bite=t.tick<=0.
	if bite:t.tick=.45
	for z in g.enemies.duplicate():
		if z.health<=0 or not z.visible:continue
		var gap=t.p-g.flat(z)
		var far=gap.length()
		if far<t.r and far>.25 and light(z):z.knock=z.knock.move_toward(gap/far*3.4,dt*70.)
		if bite and far<1.5:hurt(c,g,t,z,LIST[SIXTH][HURT],Vector2.ZERO)
	return t.left<=0.

func jelly(c,g,s,at,z):
	if not is_instance_valid(z):return false
	var id=z.get_instance_id()
	var t=add(c,g,JELLY,s,at,{"n":0,"hop":0.,"dur":.4,"from":at,"to":at,"last":id,"hit":{id:true}})
	leap(c,g,t)
	c.look.splash(g,at,.8)
	g.sound.play("splat",-9.,1.4)
	return true

func leap(c,g,t):
	var z=c.near(g,t.p,6.2,t.hit)
	if not z:
		# Everybody had a turn. Start over, but not on the same head.
		t.hit={t.last:true}
		z=c.near(g,t.p,6.2,t.hit)
	var to=g.resolve(t.p+t.d*maxf(0.,minf(2.2,g.shot_limit(t.p,t.d,2.6)-.4)),.3)
	if z:
		to=g.flat(z)
		t.last=z.get_instance_id()
		t.hit[t.last]=true
	var far=t.p.distance_to(to)
	if far>.1:t.d=t.p.direction_to(to)
	t.from=t.p
	t.to=to
	t.hop=0.
	t.dur=clampf(.3+.035*far,.32,.5)

func go_jelly(c,g,t,dt):
	t.hop+=dt/t.dur
	t.p=t.from.lerp(t.to,minf(1.,t.hop))
	if t.hop<1.:return false
	t.n+=1
	var full=t.n>=5+c.card(g,BOUNCE)
	blow(c,g,t,t.p,(t.r+.1*t.n)*(1.4 if full else 1.),LIST[JELLY][LAST] if full else LIST[JELLY][HURT]+3.*t.n,3.)
	g.sound.play("splat",-10.,1.45-.13*t.n)
	c.look.splash(g,t.p,2.2 if full else .7)
	c.pool(g,ACID,t.p,t.p,1.2 if full else .5,3. if full else 1.6,t.sup,false,.4)
	if full:return true
	leap(c,g,t)
	return false

func bubble(c,g,s,at,_z):
	var used={}
	var got=false
	for i in 3:
		var z=c.near(g,at,3.4,used)
		if not z:break
		used[z.get_instance_id()]=true
		if not light(z) or things.any(func(t):return t.k==BUBBLE and is_same(t.z,z)):continue
		var t=add(c,g,BUBBLE,s,g.flat(z),{"z":z,"h":0.,"n":i})
		t.left+=i*.17
		got=true
	if got:g.sound.play("gurgle",-8.,1.4)
	return got

func go_bubble(c,g,t,_dt):
	if is_instance_valid(t.z):
		t.p=g.flat(t.z)
		var floor_y=g.arena.terrain.height(t.p)
		if t.z.health>0 and t.left>0.:
			t.h=1.8*smoothstep(0.,.7,t.age)+.1*sin(t.age*4.+t.n)
			t.z.position.y=floor_y+maxf(0.,t.h)
			t.z.knock*=.8
			c.stun(t.z,.25)
			return false
		t.z.position.y=floor_y
	c.look.splash(g,t.p,1.3)
	c.pool(g,ACID,t.p,t.p,.6,2.2,t.sup,false,.4)
	blow(c,g,t,t.p,t.r,LIST[BUBBLE][LAST],4.)
	g.sound.play("splat",-10.,1.2)
	return true

# ---------------------------------------------------------------- under the barrel
# Called by guard() in combo.gd once somebody stands close. d points at him.
func under(c,g,z,from,d,el):
	match c.under:
		ZAPPER:
			c.bay=1.15
			var p=from+d*1.
			var used={}
			for i in ZAP.size():
				var at=g.flat(z)
				used[z.get_instance_id()]=true
				c.look.bolt(g,p,at,1.,false)
				c.strike(g,z,ZAP[i],p.direction_to(at),false,"BUG ZAPPER")
				if z.health>0 and z.kind!=7:c.stun(z,.5)
				c.touch(g,z,ARC,false,d)
				for e in el:c.touch(g,z,e[0],e[1],d)
				p=at
				z=c.near(g,p,3.4,used)
				if not z:break
			g.sound.play("shock",-9.,1.5)
		GLOVE:
			c.bay=1.7
			var at=g.flat(z)
			c.strike(g,z,PUNCH[0],d,false,"SPRING GLOVE")
			if z.kind!=7:z.knock=d*(22. if light(z) else 12.)
			for e in el:c.touch(g,z,e[0],e[1],d)
			# Whoever stands behind him goes down with him.
			for o in g.enemies.duplicate():
				var gap=g.flat(o)-at
				if o==z or o.health<=0 or gap.dot(d)<0. or gap.dot(d)>3.6 or absf(gap.cross(d))>.8:continue
				c.strike(g,o,PUNCH[1],d,false,"SPRING GLOVE")
				if o.kind!=7:o.knock+=d*11.
			art.punch(g,c,at,d)
			g.sound.play("pw_slam",-9.,1.4)
			g.sound.play("thud",-7.,.8)
