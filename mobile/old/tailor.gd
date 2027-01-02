extends "res://old/geometry.gd"
# Drawing helpers for clothing. The alpha of a vertex carries what wear.gdshader
# needs: 1 is rigid, down to .5 hangs looser, below .4 glows.

static func glow(tint,power=1.):
	return Color(Color(tint),.4*(1.-power))

static func shade(tint,k):
	return Color(tint).darkened(k) if k>=0. else Color(tint).lightened(-k)

func mark():return vertices.size()

# Everything drawn since `from` hangs loose by the weight `fn` gives each point.
func flex(from,fn):
	for i in range(from,vertices.size()):colors[i].a=1.-.5*clampf(fn.call(vertices[i]),0.,1.)

func stretch(x,y,z):
	var old=frame
	frame=old*Transform3D(Basis.from_scale(Vector3(x,y,z)),Vector3.ZERO)
	return old

# A lofted limb from a to b. Rings are [share of the length, width, depth, forward].
func limb(a,b,rings,tint,sides=8):
	var old=frame
	var n=a.distance_to(b)
	frame=old*Transform3D(Basis(Quaternion(Vector3.UP,(b-a)/n)),a)
	loft(rings.map(func(r):return [r[0]*n,r[1],r[2],r[3] if r.size()>3 else 0.]),tint,sides)
	frame=old

func cord(points,r,tint,end=1.,sides=5):
	for i in points.size()-1:
		var k=lerpf(1.,end,float(i)/(points.size()-1))
		var next=lerpf(1.,end,(i+1.)/(points.size()-1))
		rod(points[i],points[i+1],r*k,tint,next/k,sides)

# Two sided sheet. Rows run from the seam to the free edge.
func cloth(rows,tint,loose=1.,edge=null):
	var last=rows.size()-1
	for r in last:
		var color=Color(edge if edge!=null and r==last-1 else tint)
		for i in rows[r].size()-1:
			var a=frame*rows[r][i]
			var b=frame*rows[r][i+1]
			var c=frame*rows[r+1][i+1]
			var d=frame*rows[r+1][i]
			for t in [[a,b,c],[a,c,d],[c,b,a],[d,c,a]]:
				var from=mark()
				tri(t[0],t[1],t[2],color)
				for j in 3:
					var below=t[j]==c or t[j]==d
					colors[from+j].a=1.-.5*loose*pow((r+float(below))/last,1.3)

# Skirt, coat tail or mantle hung around the body between two angles (0 = front).
func drape(y0,y1,r0,r1,from,to,tint,loose=1.,edge=null,columns=8,ragged=0.,back=0.):
	var rows=[]
	for r in 4:
		var t=r/3.
		var row=[]
		for i in columns+1:
			var a=lerpf(from,to,float(i)/columns)
			var rad=r0.lerp(r1,pow(t,.8))*(1.+.05*t*(1. if i%2 else -1.))
			var y=lerpf(y0,y1,t)
			if r==3:y+=ragged*(.5+.5*sin(i*5.3+y0*9.))*(1. if i%2 else .25)
			row.append(Vector3(sin(a)*rad.x,y,cos(a)*rad.y-back*t))
		rows.append(row)
	cloth(rows,tint,loose,edge)

func cross(p,size,tint,tilt=Vector3.ZERO,deep=.022):
	box(p,Vector3(size,size*.32,deep),tint,tilt)
	box(p,Vector3(size*.32,size,deep),tint,tilt)

func ball(p,size,tint,sides=8):
	solid(p-Vector3(0,size.y*.25,0),Vector3(size.x*.72,size.y*.5,size.z*.72),tint,1.389,Vector3.ZERO,sides)
	solid(p+Vector3(0,size.y*.25,0),Vector3(size.x,size.y*.5,size.z),tint,.6,Vector3.ZERO,sides)

func spike(a,b,r,tint,sides=5):rod(a,b,r,tint,.05,sides)
