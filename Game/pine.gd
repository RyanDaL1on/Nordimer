extends Node2D

var height := 74
var variant := 0
var world
var kind := "Pine"

func _process(dt):
	var feet: Vector2 = world.hero.position+Vector2(0,13)
	var distance: Vector2 = (world.camera.position-position).abs()*world.camera.zoom
	visible = distance.x<360 and distance.y<345
	if not visible:
		return
	if world.mortal and kind in ["Oak","Pine"]:
		skew = 0.016*sin(Time.get_ticks_msec()*0.0016+position.x*0.026+variant*0.21)
	var behind := feet.y<position.y
	z_index = 2500+roundi(position.y*0.44)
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
	if kind in ["Crag","Stones"]:
		for i in 5:
			var x := [-10,5,13,-3,-16][i] as int
			var h := rng.randi_range(10,24) if kind=="Crag" else rng.randi_range(4,9)
			for j in h:
				var w := mini(9,3+j)
				block(x-w,j-h,2*w,1,"192438")
				block(x-w+1,j-h,w,1,"8898a2" if j<3 else "51617a")
				block(x,j-h,w-1,1,"364558")
			block(x-4,-h,6,2,"8ca267")
			for j in range(2,h,3):
				block(x-3+j%4,j-h,2,1,"323b50")
				block(x+2,j-h,3,1,"526072")
		return
	if kind in ["Log","Stump"]:
		var w := 39 if kind=="Log" else 14
		for i in 13:
			var shift := absi(i-6)/3
			block(-w/2+shift,i-12,w-2*shift,1,["231926","603030","a15a34","774231","573134"][mini(i,4)] if i<12 else "231926")
			if i in [5,8,10]:
				block(-w/2+3,i-12,w-6,1,"382230")
		var end := Vector2(w/2-3,-6) if kind=="Log" else Vector2(0,-11)
		for r in [6,5,3,2]:
			draw_circle(end,r,Color({6:"281d27",5:"db9653",3:"935032",2:"efb56c"}[r]))
		block(-w/2+3,-13,8,3,"557c42")
		return
	block(-6,-25,12,26,"171a2a")
	block(-4,-22,6,22,"513638")
	block(-3,-18,2,16,"86504a")
	if kind=="Oak":
		for side in [-1,1]:
			draw_line(Vector2(0,-12),Vector2(side*16,-32),Color("513638"),5)
		for pos in [Vector2(-16,-32),Vector2(13,-32),Vector2(0,-44),Vector2(0,-28)]:
			for i in 25:
				var p: Vector2 = pos+Vector2(rng.randi_range(-11,11),rng.randi_range(-8,8))
				draw_circle(p,8,Color("102e31"))
				draw_circle(p-Vector2(1,3),7,Color("265842"))
				block(p.x-5,p.y-9,7,3,"44805b")
				block(p.x-3,p.y-10,3,2,"8ca65c")
				for k in 6:
					var u = p.x+rng.randi_range(-7,6)
					var v = p.y+rng.randi_range(-8,3)
					block(u,v,3,2,"173a35")
					block(u-1,v-1,2,1,"649453" if k%2 else "3f7351")
		return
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
