extends RefCounted
const Post=preload("res://old/post.gd")
const District=preload("res://old/district.gd")
const Geo=preload("res://old/geometry.gd")
const IDS=[2,5,4,0,6,3,1,7,9,8,6,7]
const NAMES=["AMBULANCE KEY","CASSETTE","CREASED MAP","BLOOD BAG","VENDING COIN","LOCKBOX","STAFF PASS","INSTANT CAMERA","SHORTWAVE","NIGHT TICKET"]
const EN=[
	["TAKE MEDICAL SUPPLIES","SOUND THE SIREN"],["PLAY THE TAPE","STRIP FOR PARTS   +9"],["SCOUT THE NEXT ROUTE","TRADE FOR ARMOR"],
	["HEAL   +50","THROW TO THE HOUNDS"],["ENERGY DRINK","THROW A NOISY CAN"],["OPEN THE SAFE","CUT THE HINGES   /   ALERT"],
	["CUT DEFENSE TIME IN HALF","CALL AN ELITE FOR A BOUNTY"],["RECORD THE NEXT ALPHA KILL","TRADE FOR TWO TOOLS"],["ANSWER THE DISTRESS CALL","DISMANTLE RADIO   +12"],
	["CALL A FREIGHT TRAIN","CLAIM STATION SUPPLIES"]]
const VI=[
	["LẤY TÚI CỨU THƯƠNG","BẬT CÒI XE"],["NGHE BĂNG","THÁO LẤY LINH KIỆN   +9"],["XEM ĐƯỜNG PHÍA TRƯỚC","ĐỔI LẤY GIÁP"],
	["HỒI MÁU   +50","NÉM MỒI NHỬ CHÓ"],["NƯỚC TĂNG LỰC","NÉM LON GÂY ỒN"],["MỞ KÉT","PHÁ KHÓA GÂY TIẾNG ĐỘNG"],
	["GIẢM NỬA THỜI GIAN PHÒNG THỦ","GỌI TINH ANH SĂN THƯỞNG"],["GHI LẠI LẦN HẠ ALPHA SAU","ĐỔI LẤY HAI DỤNG CỤ"],["ĐÁP LỜI CẦU CỨU","THÁO BỘ ĐÀM   +12"],
	["GỌI TÀU HÀNG","LẤY ĐỒ TIẾP TẾ"]]
const PICTURE=[3,17,-1,21,26,12,25,2,17,-1]
var slot=-1
var active=null
var pending=false
var energy=0.
var photo=false
var pass_used=false
var code=0
var dial=0
var elite
var tape=false

func place(game,story):
	slot=IDS[story.zone]
	active=null
	energy=0.
	pass_used=false
	tape=false
	pending=false
	elite=null
	code=100+story.route_seed%900
	dial=0
	var p=District.street(13.58,-5.71)
	for i in 22:
		var trial=District.street(13.58-i*.82,-5.71)
		if game.resolve(trial,.57).distance_to(trial)<.01 and game.arena.barrels.all(func(d):return trial.distance_to(d[0])>1.25):
			p=trial
			break
	var g=Geo.new()
	g.solid(Vector3(0,.38,0),Vector3(.91,.69,.671),"283a39",.92)
	g.box(Vector3(0,.751,0),Vector3(.912,.117,.689),"b87932")
	for side in [-1,1]:
		g.box(Vector3(.306*side,.47,0),Vector3(.072,.735,.698),"665442")
		g.box(Vector3(.306*side,.58,.356),Vector3(.111,.158,.032),"c4aa7a")
	g.box(Vector3(0,.48,.351),Vector3(.381,.223,.042),"f2d863")
	g.box(Vector3(0,.48,.381),Vector3(.097,.152,.024),"6c3f21")
	for i in 3:g.box(Vector3(-.14+i*.14,.874,0),Vector3(.094,.153,.187),"e0ceab")
	var node=g.build(game.level)
	node.position=game.world(p,.04)
	node.rotation.y=-District.FORWARD.angle()
	active={"pos":p,"node":node,"kind":"relic","id":slot,"done":false}
	story.spots.append(active)

func open(game):
	game.state="relic"
	game.focus=0
	game.release_controls()
	pending=true

func select(game,choice):
	if not pending:return
	if choice<0:
		game.state="play"
		pending=false
		return
	var story=game.story
	var pos=game.flat(game.player)
	if slot==5 and choice==0 and dial!=code:
		game.sound.play("click")
		return
	match slot:
		0,3,4:
			if choice==1:
				var p=game.resolve(pos+game.aim*6.,.2)
				if slot==0:
					for t in game.arena.wreckage.targets:
						if t.kind=="car":p=t.pos;break
				game.fx_field.alarms.append([p,game.fx_field.marker(game,p,"ff502c",1.83),8.])
				game.fx_field.hint(game,"DECOY","alarm",p)
			elif slot==4:energy=34.
			else:
				game.heal(50)
				if slot==0:game.tools+=2
		1:
			if choice==0:
				tape=true
				game.sound.play("radio")
			else:game.scrap+=9
		2:
			if choice==1:game.armor+=1
			else:
				story.say(game,"LAST FILL   /   FUEL     +     TOLLWAY   /   POWER")
				game.scrap+=5
				for point in story.spots:
					if not point.done and point.kind!="relic":game.disc(point.pos,1.29,"fada69",.14)
		5:
			if choice==1:
				game.fx_field.hint(game,"ALARM","alarm",pos)
				for i in 7:game.spawn(1+i%5,game.resolve(pos+Vector2.from_angle(i)*5.,.38))
			else:game.unlock("SAFECRACKER")
			game.scrap+=23
			game.armor+=1
		6:
			if choice==0:
				pass_used=true
				story.guard_goal*=.5
			else:
				game.spawn(6,game.resolve(pos+game.aim*5.,.47))
				elite=game.enemies[-1]
				elite.health=300
				elite.vitality=300
				elite.scale*=1.24
		7:
			if choice==0:photo=true
			else:game.tools+=2
		8:
			if choice==0:
				story.allies+=1
				story.companion(game)
				game.fx_field.hint(game,"SURVIVOR","radio",pos)
			else:game.scrap+=12
		9:
			if choice==0:
				story.train_time=0.
				for i in 3:game.drop(District.street(-5+i*3,3.6),game.random_part())
			else:game.tools+=4
	pending=false
	active.done=true
	active.node.scale.y=.32
	story.collected.append(story.spots.find(active))
	if not game.finds.has(NAMES[slot]):game.finds.append(NAMES[slot])
	game.sound.play("pickup")
	game.state="play"
	game.focus=0
	if not game.preview:game.checkpoint()

func draw(h,c):
	var game=h.game
	Post.panel(h,c,800,520)
	h.fit(h.caps(NAMES[slot]),c+Vector2(0,-212),700,42,Post.PEN,.5,0)
	var rows=VI[slot] if game.language else EN[slot]
	if slot==5:
		for i in 3:
			var at=c+Vector2(-155+i*107,-168)
			var tint=Post.slab(h,at,97,104,"digit_"+str(i))
			h.label(("%03d"%dial)[i],at+Vector2(48,50),64,tint,.5,0)
		h.label(Post.w(h,"RECEIPT    ","MÃ TRÊN HÓA ĐƠN    ")+str(code),c+Vector2(0,-24),25,h.GOLD,.5,0)
	else:
		var art=PICTURE[slot]
		Post.photo(h,c+Vector2(-86,-172),Vector2(172,172),"scene" if art<0 else "items",game.op.s.map if art<0 else art)
	for i in 2:Post.key(h,c+Vector2(-360,24+80*i),720,rows[i],"take_"+str(i),i==0,70,26)
	Post.key(h,c+Vector2(-360,186),200,"BACK","leave")

func change_digit(i):
	var place=[100,10,1][i]
	dial+=place if (dial/place)%10<9 else -9*place
