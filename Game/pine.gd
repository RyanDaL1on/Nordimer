extends Node2D

var height := 74
var variant := 0
var world

func _process(dt):
	var feet: Vector2 = world.hero.position+Vector2(0,13)
	var distance := (feet-position).abs()
	visible = distance.x<378 and distance.y<341
	if not visible:
		return
	var behind := feet.y<position.y
	z_index = 2000+roundi(position.y)
	var obscure := behind and position.y-feet.y<height+10 and absf(feet.x-position.x)<29
	modulate.a = move_toward(modulate.a,0.3 if obscure else 1.0,dt*10)

func _ready():
	visible = false

func block(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func _draw():
	var rng := RandomNumberGenerator.new()
	rng.seed = variant+49
	for row in 6:
		var width := 19-absi(3-row)*3
		block(-width,row-4,width*2,1,"0d1b2a80")
	block(-6,-25,12,26,"171a2a")
	block(-4,-22,6,22,"513638")
	block(-3,-18,2,16,"86504a")
	for s in [-1,1]:
		for i in 6:
			block(s*(4+i)-1,i-6,3,5,"281e2b")
	var foliage := ["0a1929","102c37","164247","23605a","428575","6caa90"]
	if variant%3==0:
		foliage = ["0b1928","102637","17394a","215264","357179","5f9690"]
	for tier in 6:
		var base := -12-tier*(height-25)/6
		var width := roundi(height*0.31-tier*height*0.044)
		var rise := int(height*0.32)-tier
		for layer in 4:
			for x in range(-width,width,2):
				var t := absf(x)/width
				var top := base-rise+roundi(t*rise*0.88)
				var bottom := base-roundi((1-t)*5)+rng.randi_range(-2,2)-layer*3
				if bottom>top:
					block(x,top,2,bottom-top,foliage[layer])
		for s in [-1,1]:
			for j in 9:
				var x := rng.randi_range(0,width-2)
				var y := base-rise+roundi(float(x)/width*rise*0.88)
				for k in 4:
					block(s*(x+k),y+k,2,2,foliage[4 if s<0 else 3])
				if s<0:
					block(-x,y,2,1,foliage[5])
	block(-1,-height,2,10,"3f8373")
