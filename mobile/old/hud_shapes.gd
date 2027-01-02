extends Control
const Worn=preload("res://old/skin.gd")

# The GLES canvas batches draw_primitive calls. Avoid uploading new polygon
# buffers for every chamfer, gauge tick and stick on every frame.
var empty_uv=PackedVector2Array()
var directions={}

func quad(a:Vector2,b:Vector2,c:Vector2,d:Vector2,colors:PackedColorArray):
	draw_primitive(PackedVector2Array([a,b,c,d]),colors,empty_uv)

func rect(p,w,h,tint):
	quad(p,p+Vector2(w,0),p+Vector2(w,h),p+Vector2(0,h),PackedColorArray([Color(tint)]))

func poly(points,tint):
	# HUD outlines are convex or arrowheads with the tip as vertex zero.
	var colors=PackedColorArray([Color(tint)])
	var last=points.size()-1
	for i in range(1,last,2):
		quad(points[0],points[i],points[i+1],points[mini(last,i+2)],colors)

func bevel(p,w,h,r,tint):
	r=minf(r,minf(w,h)*.5)
	var colors=PackedColorArray([Color(tint)])
	var a=p+Vector2(0,r)
	var b=a+Vector2(w,0)
	var c=p+Vector2(0,h-r)
	var d=c+Vector2(w,0)
	quad(p+Vector2(r,0),p+Vector2(w-r,0),b,a,colors)
	quad(a,b,d,c,colors)
	quad(c,d,p+Vector2(w-r,h),p+Vector2(r,h),colors)

# The same chamfered shape with a worn surface on it. The grain starts from the
# shape, so it stays still while a panel moves.
func skin(p,w,h,r,tint,kind=0,grain=1.):
	r=minf(r,minf(w,h)*.5)
	var tex=Worn.page(kind)
	var colors=PackedColorArray([Color(tint)])
	var from=Vector2(fposmod(w*.37+h*.71,1.),fposmod(w*.53+h*.29,1.))
	var points=[p+Vector2(r,0),p+Vector2(w-r,0),p+Vector2(w,r),p+Vector2(0,r),p+Vector2(w,h-r),p+Vector2(0,h-r),p+Vector2(w-r,h),p+Vector2(r,h)]
	for face in [[0,1,2,3],[3,2,4,5],[5,4,6,7]]:
		var a=PackedVector2Array()
		var uv=PackedVector2Array()
		for i in face:
			a.append(points[i])
			uv.append(from+(points[i]-p)*grain/Worn.EDGE)
		draw_primitive(a,colors,uv,tex)

func line(a,b,tint,w=2.):
	var normal=(b-a).orthogonal().normalized()
	var color=Color(tint)
	var edge=Color(color,0.)
	var side=normal*w*.5
	var fade=PackedColorArray([color,color,edge,edge])
	quad(a-side,b-side,b+side,a+side,PackedColorArray([color]))
	quad(a+side,b+side,b+side+normal,a+side+normal,fade)
	quad(a-side,b-side,b-side-normal,a-side-normal,fade)

func unit_circle(segments:int):
	if not directions.has(segments):
		var points=PackedVector2Array()
		for i in segments:points.append(Vector2.from_angle(i*TAU/segments))
		points.append(points[0])
		directions[segments]=points
	return directions[segments]

func disk(p:Vector2,r:float,color:Color):
	var n=48 if r>=24 else (24 if r>=7 else 12)
	var points=unit_circle(n)
	var colors=PackedColorArray([color])
	for i in range(0,n,2):
		quad(p,p+points[i]*r,p+points[i+1]*r,p+points[i+2]*r,colors)

func arc_band(p:Vector2,r:float,start:float,end:float,n:int,color:Color,w:float,soft=false):
	var colors=PackedColorArray([color])
	var edge=Color(color,0.)
	var fade=PackedColorArray([color,color,edge,edge])
	var full=start==0. and is_equal_approx(end,TAU)
	var steps=n-1
	var points=unit_circle(steps) if full else null
	var a=Vector2.from_angle(start)
	var inner=maxf(0.,r-w*.5)
	var outer=r+w*.5
	for i in range(1,n):
		var b=points[i] if full else Vector2.from_angle(lerpf(start,end,float(i)/steps))
		quad(p+a*inner,p+b*inner,p+b*outer,p+a*outer,colors)
		if soft:
			quad(p+a*outer,p+b*outer,p+b*(outer+1.),p+a*(outer+1.),fade)
			quad(p+a*inner,p+b*inner,p+b*(inner-1.),p+a*(inner-1.),fade)
		a=b
