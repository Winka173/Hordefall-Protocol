extends RefCounted
# The mixing table of the firing range: pick a gun, pick a square, shoot.
const Post=preload("res://old/post.gd")
const Combo=preload("res://old/combo.gd")
const Look=preload("res://old/combo_look.gd")
var pack=true
var wait=0.

func k(g):return 1 if g.language==1 else 0

func choose(g,a):
	var c=g.mix
	match a:
		"testmixgun":
			var i=Combo.GUNS.find(g.primary if g.gun else 0)
			take(g,Combo.GUNS[(i+1)%Combo.GUNS.size()])
		"testmixshell":
			var gun=g.gun
			var list=[-1]+Combo.GUNS.filter(func(i):return i!=gun)
			var next=list[(list.find(c.shells.get(gun,-1))+1)%list.size()]
			if next<0:c.shells.erase(gun)
			else:c.shells[gun]=next
		"testmixunder":c.under=(c.under+1)%Combo.UNDER.size()
		"testmixnade":c.nade=-1 if c.nade==8 else c.nade+1
		"testmixpack":pack=not pack
		_:
			if a.begins_with("testmix_"):
				var bits=a.split("_")
				var e=int(bits[1])
				var f=int(bits[2])
				if c.core==e and c.form==f:
					e=-1
					f=-1
				c.core=e
				c.form=f
	c.look.dress(g,c)
	g.sound.play("click")

func take(g,gun):
	g.op.panel(g,"play")
	if gun>0:
		g.primary=gun
		g.ammo[gun]=g.CAPACITY[gun]
	g.switch_gun(gun)
	g.op.panel(g,"drill")

func render(h,c):
	var g=h.game
	var m=g.mix
	var i=k(g)
	var gun=g.gun
	var p=c+Vector2(-526,-250)
	var w=316
	var rows=[
		[["GUN","SÚNG"][i],Combo.TITLES[gun][i] if gun in Combo.GUNS else g.GUNS[gun],"testmixgun"],
		[["MERGED WITH","GHÉP RUỘT"][i],Combo.TITLES[m.shells[gun]][i] if m.shells.has(gun) else ["NONE","KHÔNG"][i],"testmixshell"],
		[["UNDER THE BARREL","DƯỚI NÒNG"][i],Combo.UNDER[m.under][i],"testmixunder"],
		[["GRENADE","LỰU ĐẠN"][i],["PLAIN","THƯỜNG"][i] if m.nade<0 else (Combo.ELEMENTS[m.nade][i] if m.nade<4 else Combo.FORMS[m.nade-4][i]),"testmixnade"],
		[["HORDE","BẦY ZOMBIE"][i],["KEEPS COMING","TỰ KÉO TỚI"][i] if pack else ["OFF","TẮT"][i],"testmixpack"]]
	for r in rows.size():Post.field(h,p+Vector2(0,r*75),w,67,rows[r][0],rows[r][1],rows[r][2])
	var o=p+Vector2(w+16,0)
	var side=112
	var cell=121
	for f in 5:Post.key(h,o+Vector2(side+f*cell,0),cell-7,Combo.FORMS[f][i],"testmix_-1_"+str(f),false,50,21,m.form==f and m.core<0)
	for e in 4:
		var y=55+e*80
		Post.key(h,o+Vector2(0,y),side-7,Combo.ELEMENTS[e][i],"testmix_%d_-1"%e,false,73,21,m.core==e and m.form<0)
		h.rect(o+Vector2(4,y+65),side-15,4,Look.TINT[e])
		for f in 5:
			var at=o+Vector2(side+f*cell,y)
			var on=m.core==e and m.form==f
			var tint=Post.slab(h,at,cell-7,73,"testmix_%d_%d"%[e,f],false,on)
			h.rect(at+Vector2(4,65),cell-15,4,Look.TINT[e])
			h.fit(Combo.NAMES[e][f][i],at+Vector2((cell-7)*.5,33),cell-19,20,tint,.5,0)
	Post.paper(h,p+Vector2(0,384),1052,104,false)
	h.fit(m.title(g),p+Vector2(526,435),1010,36,h.GOLD if m.mine(g) else Post.PEN,.5,0)
	Post.key(h,p+Vector2(190,507),326,["SHOOT","BẮN THỬ"][i],"return",true,60,27)
	Post.key(h,p+Vector2(532,507),254,["OTHER TESTS","BÀI THỬ KHÁC"][i],"testmixmore",false,60)
	Post.key(h,p+Vector2(798,507),254,"LEAVE TRAINING","testexit",false,60)

# Bodies to try it on, a few at a time.
func feed(g,dt):
	if not pack or g.preview or g.state!="play":return
	wait-=dt
	if wait>0.:return
	wait=.35
	if g.enemies.size()>=16:return
	var t=g.op.threat
	var p=g.flat(g.player)
	for i in 8:
		var at=p+Vector2.from_angle(randf()*TAU)*randf_range(9.,13.)
		if g.resolve(at,.6).distance_to(at)>.05 or not g.flow.has(g.nav_cell(at)):continue
		if t.spawn(g,at,0,false,[0,1,2,3][randi()%4]):return
