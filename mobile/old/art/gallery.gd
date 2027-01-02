extends RefCounted
# Keep at most five atlas pages resident, unless one screen shows more at once:
# a page drawn in this frame must live until the frame is on screen.
static var pages={}
static var seen={}

static func texture(series,index):
	var key=series+str(index/16)
	var now=Engine.get_process_frames()
	seen[key]=now
	if not pages.has(key):
		var path="res://old/art/"+key+".jpg"
		if not ResourceLoader.exists(path):return null
		var tex=load(path)
		if not tex:return null
		if pages.size()>=5:
			for old in pages.keys():
				if pages.size()>=5 and now-seen.get(old,0)>2:pages.erase(old)
		pages[key]=tex
	return pages[key]

static func tile(h,series,index,p,size,crop=.012):
	var tex=texture(series,index)
	if not tex:return false
	var stride=tex.get_size()/4.
	var origin=stride*Vector2(index%4,(index/4)%4)
	h.draw_texture_rect_region(tex,Rect2(p,size),Rect2(origin+stride*crop,stride*(1.-2.*crop)))
	return true

static func portrait(h,series,index,p,edge,trim):
	h.bevel(p-Vector2.ONE*5,edge+10,edge+10,7,"50493e")
	h.rect(p-Vector2.ONE*2,edge+4,edge+4,"171516")
	tile(h,series,index,p,Vector2.ONE*edge)
	for signum in [1,-1]:
		var corner=p if signum>0 else p+Vector2.ONE*edge
		h.line(corner,corner+Vector2(signum*edge*.17,0),trim,4)
		h.line(corner,corner+Vector2(0,signum*edge*.17),trim,4)
