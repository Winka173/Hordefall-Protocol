extends RefCounted
# Settings: the five that matter, the rest one page further.
const Post=preload("res://post.gd")

static func frame(h,c,title):
	Post.panel(h,c)
	Post.header(h,c,title)

static func grid(h,p,rows,pitch=84):
	for i in rows.size():Post.option(h,p+Vector2((i%2)*534,(i/2)*pitch),518,rows[i][0],rows[i][1],pitch-12)

static func main(h,c):
	var g=h.game
	var on=["OFF","ON"]
	frame(h,c,"SETTINGS")
	grid(h,c+Vector2(-526,-200),[
		["SFX   "+on[int(g.setting_fx)],"effects"],
		["LANGUAGE   "+("TIẾNG VIỆT" if g.language else "ENGLISH"),"lang"],
		["MUSIC   "+on[int(g.setting_music)],"music"],
		["TEXT   "+str(roundi(g.text_scale*100))+"%","text_scale"],
		["DETAIL   "+("LOW" if g.reduced else "HIGH"),"quality"],
		["MORE SETTINGS","advanced"]],104)
	Post.back(h,c,"BACK","back")

static func more(h,c):
	var g=h.game
	var on=["OFF","ON"]
	if g.state=="advanced":
		frame(h,c,"MORE SETTINGS")
		var tab=g.desk.tab%2
		for i in 2:Post.key(h,c+Vector2(-8+i*270,-306),264,[Post.w(h,"CONTROLS","ĐIỀU KHIỂN"),Post.w(h,"DISPLAY","HIỂN THỊ")][i],"tab_%d"%i,false,54,22,i==tab)
		var rows=[]
		if tab==0:
			rows=[["ASSIST   "+["OFF","LIGHT","STRONG"][int(g.aim_assist)] if not g.language else "TRỢ NGẮM   "+["TẮT","NHẸ","MẠNH"][int(g.aim_assist)],"assist"],["VIBRATION   "+on[int(g.vibration)],"vibrate"],["BARREL SAFETY   "+on[int(g.barrel_safe)],"safe_aim"]]
			# Size, clearness and the left hand are set in the layout editor.
			if g.mobile:rows+=[["ONE HAND   "+on[int(g.one_hand)],"one_hand"],["STICK LAYOUT","touch_layout"],["FIXED STICKS   "+on[int(g.fixed_sticks)],"fixed"],["DEAD ZONE   "+str(roundi(g.zone_dead*100))+"%","dead"],["3 FINGER PAUSE   "+on[int(g.three_pause)],"three_pause"]]
			else:rows+=[["PAD DEAD ZONE   "+str(roundi(g.pad_dead*100))+"%","pad_dead"],["KEY BINDINGS","keys"]]
		else:
			rows=[["BLOOD   "+["OFF","LOW","FULL"][g.blood],"blood"],["SHAKE   "+["OFF","LIGHT","MEDIUM","HIGH"][g.shake_setting],"shake"],["DAMAGE NUMBERS   "+["ALL","CRITICAL","OFF"][g.damage_numbers],"damage_numbers"],["SUBTITLES   "+on[int(g.captions)],"captions"],["FPS   "+(str(g.frame_limit) if g.frame_limit else "AUTO"),"limit"]]
			if not g.mobile:rows.append(["FULLSCREEN","fullscreen"])
			if g.option_origin=="menu":rows.append(["PROFILE   "+str(1+g.profile)+" / 3","profile"])
			Post.key(h,c+Vector2(262,248),264,"ABOUT","credits",false,58)
		grid(h,c+Vector2(-526,-222),rows,100)
	elif g.state=="keys":
		frame(h,c,"PRESS A KEY" if g.binding>=0 else "KEY BINDINGS")
		for i in g.KEY_NAMES.size():
			var p=c+Vector2(-526+(i%2)*534,-236+(i/2)*66)
			var tint=Post.slab(h,p,518,58,"key_"+str(i),false,g.binding==i)
			h.fit(g.KEY_NAMES[i],p+Vector2(22,28),300,22,tint,0,0)
			h.fit("..." if g.binding==i else OS.get_keycode_string(g.binds[i]),p+Vector2(496,28),170,23,h.GOLD,1,0)
		Post.key(h,c+Vector2(8,248),518,"RESET CONTROLS","defaults",false,58)
	else:
		frame(h,c,"ABOUT")
		var rows=[["HORDEFALL PROTOCOL",str(ProjectSettings.get_setting("application/config/version"))],["ENGINE","Godot 4.7.2"],["LICENSE","godotengine.org/license"],["TYPE","Barlow Condensed, Jeremy Tribby"],["","SIL Open Font License"]]
		for i in rows.size():Post.entry(h,c+Vector2(-400,-150+i*62),800,rows[i][0],rows[i][1],Post.PEN,25)
	Post.back(h,c,"BACK","settings")

# A full rack: the new part on the left, the three fitted ones to give up.
static func parts(h,c):
	var g=h.game
	Post.panel(h,c,1000,600)
	h.fit(h.caps(Post.w(h,"REPLACE ONE PART","THAY MỘT BỘ PHẬN")),c+Vector2(-460,-252),900,38,Post.PEN,0,0)
	var p=c+Vector2(-460,-206)
	Post.paper(h,p,340,394)
	h.part(p+Vector2(170,110),g.pending_part,164.)
	h.fit(h.caps(g.PARTS[g.pending_part]),p+Vector2(170,226),300,32,h.LIME,.5,0)
	Post.words(h,g.TRAITS[g.pending_part],p+Vector2(170,274),296,22,Post.FADED,4,.5)
	for i in 3:
		var at=c+Vector2(-104,-206+i*134)
		var tint=Post.slab(h,at,564,126,"slot_"+str(i))
		h.part(at+Vector2(66,62),g.parts[i],96.)
		h.fit(h.caps(g.PARTS[g.parts[i]]),at+Vector2(134,34),330,26,tint,0,0)
		Post.pips(h,at+Vector2(484,34),g.ranks[i],maxi(3,g.ranks[i]))
		Post.words(h,g.TRAITS[g.parts[i]],at+Vector2(134,68),410,20,Post.FADED,2)
	Post.key(h,c+Vector2(-460,218),340,Post.w(h,"KEEP WHAT I HAVE","GIỮ ĐỒ CŨ"),"back",false,58,23)
