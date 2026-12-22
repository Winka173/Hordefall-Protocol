extends SceneTree
# Bake once so phones do not need to generate three noise maps at startup.
func _initialize():
	var result=make_field().save_png("res://fire_noise.png")
	quit(result)

func make_field():
	var rgb=Image.create(512,512,false,Image.FORMAT_RGB8)
	for channel in 3:
		var noise=FastNoiseLite.new()
		noise.seed=371+channel*13
		noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.frequency=[.032,.041,.057][channel]
		noise.fractal_octaves=3
		noise.fractal_gain=.481
		var shade=noise.get_seamless_image(512,512,false,false,.16)
		for y in 512:
			for x in 512:
				var v=rgb.get_pixel(x,y)
				v[channel]=clampf((shade.get_pixel(x,y).r-.5)*1.38+.5,0,1)
				rgb.set_pixel(x,y,v)
	return rgb
