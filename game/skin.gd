extends RefCounted
# Worn surfaces for the interface: scratched steel, chipped paint, creased
# paper. Drawn once at the first use, tiled over panels of any size.
const EDGE=256
enum {STEEL,PAINT,SHEET}
static var pages=[]

static func page(kind):
	if pages.is_empty():
		for i in 3:pages.append(ImageTexture.create_from_image(draw(i)))
	return pages[kind]

static func cloud(freq,octaves,seed_id):
	var n=FastNoiseLite.new()
	n.seed=seed_id
	n.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency=freq
	n.fractal_octaves=octaves
	var img=n.get_seamless_image(EDGE,EDGE)
	img.convert(Image.FORMAT_L8)
	return img.get_data()

static func draw(kind):
	var rng=RandomNumberGenerator.new()
	rng.seed=71+kind
	var soft=cloud(.012,3,3+kind)
	var fine=cloud(.09,2,13+kind)
	var data=PackedByteArray()
	data.resize(EDGE*EDGE*3)
	for i in EDGE*EDGE:
		var a=soft[i]/255.
		var b=fine[i]/255.
		var tone=Vector3.ONE
		match kind:
			STEEL:
				tone=Vector3.ONE*(.74+.2*a+.12*b)
				# Rust gathers in patches.
				var rust=smoothstep(.62,.8,a*.72+b*.36)
				tone=tone.lerp(Vector3(.86,.58,.40),rust*.55)
			PAINT:
				tone=Vector3.ONE*(.88+.1*a+.06*b)
				if a*.6+b*.5>.72:tone=Vector3(.36,.31,.27)
				elif a*.6+b*.5>.695:tone*=.8
			SHEET:
				tone=Vector3.ONE*(.86+.1*a+.07*b)
				tone=tone.lerp(Vector3(.82,.7,.52),smoothstep(.6,.86,a)*.6)
		for j in 3:data[i*3+j]=clampi(int(tone[j]*255.),0,255)
	var img=Image.create_from_data(EDGE,EDGE,false,Image.FORMAT_RGB8,data)
	# Scratches on metal and paint, folds on paper.
	for i in ([46,26,0][kind]):
		var p=Vector2(rng.randi_range(0,EDGE-1),rng.randi_range(0,EDGE-1))
		var way=Vector2.from_angle(rng.randf_range(-.5,.35))
		var light=rng.randf()<.55
		var span=rng.randi_range(8,54)
		for j in span:
			var q=p+way*j
			var at=Vector2i(posmod(int(q.x),EDGE),posmod(int(q.y),EDGE))
			var c=img.get_pixelv(at)
			var k=.5*sin(PI*j/span)
			img.set_pixelv(at,c.lerp(Color(1,.97,.9) if light and kind==STEEL else Color(.2,.17,.15),k))
	if kind==SHEET:
		for i in EDGE:
			for k in 2:
				var line=[86,214][k]
				for at in [Vector2i(i,line),Vector2i(line,i)]:
					img.set_pixelv(at,img.get_pixelv(at).darkened(.13))
					var next=at+(Vector2i(0,1) if at.y==line and at.x==i else Vector2i(1,0))
					img.set_pixelv(next,img.get_pixelv(next).lightened(.12))
	return img
