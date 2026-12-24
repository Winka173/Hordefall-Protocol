extends "res://hud.gd"
# The game HUD with a memory: every text, panel and button of the last frame,
# so qa/screens.gd can find collisions, clipping and missing translations.
var trace=[]
var boxes=[]
var raw={}
var in_button=0
var tilted=false

func banner(title,p,sz=69):
	tilted=true
	super(title,p,sz)
	tilted=false

func title_screen():
	tilted=true
	super()
	tilted=false

func label(s,p,sz=22,tint=PAPER,anchor=.5,outline=3,opacity=1.):
	super(s,p,sz,tint,anchor,outline,opacity)
	if opacity<.2 or str(s).strip_edges()=="":return
	if tilted:return
	var font=HEAVY if sz>25 else BOLD
	var real=text_size(sz)
	var text=Locale.vi(s) if s is String and game.language==1 else str(s)
	var w=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,real).x
	trace.append([Rect2(p.x-w*anchor,p.y-real*.37,w,real*.74),text,real,in_button])
	if s is String and game.language==1:raw[s]=text

func small(p,w,text,action,hot=false):
	in_button=boxes.size()+1
	boxes.append([Rect2(p,Vector2(w,54)),action])
	super(p,w,text,action,hot)
	in_button=0

func button(p,w,text,action,primary=false):
	in_button=boxes.size()+1
	boxes.append([Rect2(p,Vector2(w,65)),action])
	super(p,w,text,action,primary)
	in_button=0

func card(p,w,high,title,note,action,lit=false,dim=false):
	in_button=boxes.size()+1
	boxes.append([Rect2(p,Vector2(w,high)),action])
	super(p,w,high,title,note,action,lit,dim)
	in_button=0

func _draw():
	trace.clear()
	boxes.clear()
	super()

# Problems in what was drawn last.
func faults():
	var list=[]
	for i in trace.size():
		var a=trace[i]
		var r=a[0]
		if r.position.x<left or r.end.x>right or r.position.y<top or r.end.y>bottom:list.append("off screen: "+a[1])
		if a[3]:
			var b=boxes[a[3]-1][0]
			if r.position.x<b.position.x+7 or r.end.x>b.end.x-7:list.append("wider than button %s by %d: %s"%[boxes[a[3]-1][1],ceili(maxf(b.position.x-r.position.x,r.end.x-b.end.x)),a[1]])
		else:
			for b in boxes:
				if b[0].encloses(r):continue
				if b[0].grow(-3).intersects(r):
					list.append("over button %s: %s"%[b[1],a[1]])
		for j in i:
			var d=trace[j]
			if d[0].grow(-1.5).intersects(r) and d[1]!=a[1]:list.append("overlap: %s | %s"%[d[1],a[1]])
	return list

# Words on leaning tape, stamps and photographs use turned coordinates.
func tape(p,w,text,tint="d9cba6",anchor=.5):
	tilted=true
	super(p,w,text,tint,anchor)
	tilted=false

func stamp(p,text,tint="a8321f",sz=30,turn=-.14):
	tilted=true
	super(p,text,tint,sz,turn)
	tilted=false

# Plates of the menus. Buttons made by the functions above are already listed.
func plate(p,w,h,hot,quiet=false):
	if not in_button:boxes.append([Rect2(p,Vector2(w,h)),"plate"])
	super(p,w,h,hot,quiet)
