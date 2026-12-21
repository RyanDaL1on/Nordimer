extends Node2D

var flames := []
var halo: PointLight2D
var time := 0.0
var hero
var glow

func light(p,radius,color):
	var source = PointLight2D.new()
	source.range_z_max = 4096
	source.texture = glow
	source.texture_scale = radius/64.0
	source.position = p
	source.color = Color(color)
	add_child(source)
	return source

func setup(world,room):
	glow = world.night.glow
	hero = world.hero
	var dark = CanvasModulate.new()
	dark.color = Color("535f77")
	add_child(dark)
	halo = light(Vector2.ZERO,86,"b5d8ff")
	halo.energy = 0.55
	z_index = 2
	if room==world.crypt:
		for cell in room.floor_tiles:
			if not room.floor_tiles.has(cell+Vector2i.UP) and posmod(cell.x,4)==1 and cell!=Vector2i(1,-24):
				flames.append(light(Vector2(cell)*32+Vector2(14,-16),116,"ffac62"))
		light(room.ALTAR,108,"75ceff")
	else:
		for y in [-80,-360,-660,-930,-1200]:
			for side in [-1,1]:
				flames.append(light(Vector2(112*side,y-10),130,"ffab56"))
		light(room.ALTAR,103,"ffca76")
		for y in room.BOARDS:
			light(Vector2(0,y-25),165,"c9e8ff")
	for p in room.EXTRA:
		flames.append(light(p,105,"ffac60"))

func _process(dt):
	if not is_visible_in_tree():
		return
	time += dt
	halo.position = hero.position
	for source in flames:
		var t = time*11+source.position.x
		source.energy = 1.12+0.12*sin(t)+0.09*sin(t*2.21)
	queue_redraw()

func _draw():
	for source in flames:
		var p = source.position
		draw_rect(Rect2(p+Vector2(-3,3),Vector2(6,9)),Color("1a1320"))
		draw_rect(Rect2(p+Vector2(-5,3),Vector2(10,2)),Color("ae7238"))
		for i in 5:
			var h = roundi(7+4*sin(time*14+p.x+i*2.4))
			draw_rect(Rect2(p+Vector2(i*1.5-4,3-h),Vector2(2,h)),Color("f57231"))
		draw_rect(Rect2(p-Vector2(1,4),Vector2(2,7)),Color("ffeb9f"))
		for j in 3:
			var a = fmod(time*12+7*j+absf(p.x),22)
			draw_rect(Rect2(p+Vector2(sin(a+j)*4,-a-6),Vector2.ONE),Color(1,0.68,0.19,1-a/22))

static func age(canvas,p,rng,wall=false):
	if rng.randf()<0.43 or wall:
		var start = p+Vector2(4,0)
		for j in 6:
			var tip = start+Vector2(rng.randi_range(-3,4),rng.randi_range(1,3))
			canvas.draw_line(start+Vector2.RIGHT,tip+Vector2.RIGHT,Color("88839570"),0.5)
			canvas.draw_line(start,tip,Color("141524"),1)
			if j==2:
				canvas.draw_line(start,start+Vector2(5,2),Color("1a1b2a"),1)
			start = tip
	if wall or rng.randf()<0.32:
		for j in 10:
			var q = p+Vector2(rng.randi_range(0,13),rng.randi_range(0,4))
			var length = rng.randi_range(2,13 if wall else 5)
			canvas.draw_rect(Rect2(q,Vector2(2,length)),Color("263d37"))
			canvas.draw_rect(Rect2(q,Vector2(1,length*0.6)),Color("66764a"))
			canvas.draw_rect(Rect2(q-Vector2.UP,Vector2(2,1)),Color("899455"))

static func wall_row(canvas,x,y,rng):
	for j in 4:
		for i in 2:
			var p = Vector2(x+12*i,y-28+j*7)
			canvas.draw_rect(Rect2(p,Vector2(12,7)),Color("1a1825"))
			canvas.draw_rect(Rect2(p,Vector2(11,6)),Color(["655e6a","534e60","423c52","343043"][j]))
			canvas.draw_rect(Rect2(p,Vector2(10,1)),Color("878193"))
	if rng.randf()<0.66:
		age(canvas,Vector2(x+2,y-26),rng,true)

static func doorway(canvas,top):
	canvas.draw_set_transform(top+Vector2(28,0))
	canvas.draw_rect(Rect2(-28,-25,56,65),Color("0b0d1b"))
	for i in 8:
		canvas.draw_rect(Rect2(-26,i*5,52,4),Color("655969"))
		canvas.draw_rect(Rect2(-26,i*5,52,1),Color("deb994"))
	for side in [-1,1]:
		for j in 6:
			var x = -34 if side<0 else 25
			canvas.draw_rect(Rect2(x,-28+j*11,10,11),Color("191627"))
			canvas.draw_rect(Rect2(x+1,-28+j*11,8,10),Color("776b78"))
			canvas.draw_rect(Rect2(x+1,-28+j*11,8,2),Color("ae9285"))
		for i in 26:
			var h = 24+roundi(19*sqrt(1-pow(i/26.0,2)))
			canvas.draw_rect(Rect2(side*i,-h,2,h),Color("0b0d1b"))
			canvas.draw_rect(Rect2(side*i,-h-7,2,8),Color("877685" if i%7 else "403745"))
			canvas.draw_rect(Rect2(side*i,-h,2,2),Color("c6aa8a"))
		for j in 4:
			canvas.draw_rect(Rect2(side*(20-j*3),-23+j*3,2,23-j*3),Color("2c3146"))
	canvas.draw_rect(Rect2(-4,-52,9,13),Color("be9869"))
	canvas.draw_rect(Rect2(-1,-49,3,7),Color("fff4ba"))
	canvas.draw_set_transform(Vector2.ZERO)
