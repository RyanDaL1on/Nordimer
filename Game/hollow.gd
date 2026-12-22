extends Node2D

var cleared := false

# A continuous horseshoe, open only on the southern approach.
static func blocked(p):
	var distance = (p/Vector2(206,161)).length()
	return (distance>=0.83 and distance<=1.13 and (p.y<0 or absf(p.x)>36)) or Rect2(-99,-137,198,111).has_point(p)

func _draw():
	var rng = RandomNumberGenerator.new()
	rng.seed = 88
	for i in range(16,0,-1):
		draw_colored_polygon(oval(14*i,11*i),Color("21192813"))
	for j in 56:
		var angle = PI/2+0.27+j*(TAU-0.54)/55
		var p = (Vector2.RIGHT.rotated(angle)*Vector2(206,161)).round()
		draw_set_transform(p)
		var h = rng.randi_range(23,39)
		for y in range(h):
			var w = mini(25,10+y)
			draw_rect(Rect2(-w,y-h+7,w*2,1),Color("151525"))
			draw_rect(Rect2(-w+2,y-h+7,w*2-5,1),Color("393849" if y<h*0.7 else "272435"))
			draw_rect(Rect2(-w+3,y-h+7,w-int(y/3),1),Color("605969" if y<10 else "484558"))
		if j%3==1:
			var trunk = PackedVector2Array([Vector2(0,0),Vector2(4,-27),Vector2(-4,-42),Vector2(-2,-63)])
			draw_polyline(trunk,Color("171321"),7)
			draw_polyline(trunk,Color("58403e"),2)
			for side in [-1,1]:
				var a = Vector2(0,-33+j%8*side)
				for k in 5:
					var b = a+Vector2(side*rng.randi_range(2,7),-rng.randi_range(3,9))
					draw_line(a,b,Color("1c1723"),5-k)
					draw_line(b,b+Vector2(-4*side,-11),Color("1c1723"),2)
					a = b
	draw_set_transform(Vector2(0,-28))
	for j in 110:
		var w = mini(103,36+j)
		draw_rect(Rect2(-w,j-110,2*w,1),Color("171522"))
		draw_rect(Rect2(-w+3,j-110,w*2-6,1),Color("363141"))
		draw_rect(Rect2(-w+4,j-110,w-j/2,1),Color("514855"))
	for i in 22:
		var a = PI+i*PI/21
		var p = Vector2(cos(a)*55,sin(a)*65)
		draw_set_transform(Vector2(0,-28)+p,a+PI*0.5)
		var height = rng.randi_range(17,29)
		draw_rect(Rect2(-6,-height,12,height+5),Color("1a1821"))
		draw_rect(Rect2(-5,-height+2,10,height-1),Color("50495a"))
		draw_rect(Rect2(-5,-height+2,9,3),Color("797182"))
		draw_rect(Rect2(-4,-8,8,8),Color("393748"))
	draw_set_transform(Vector2(0,-28))
	for x in range(-48,49):
		var h = 14+int(49*sqrt(1-pow(x/48.0,2)))
		draw_rect(Rect2(x,-h,1,h+1),Color("060611"))
	if cleared:
		for side in [-1,1]:
			draw_rect(Rect2(side*39,-15,3,16),Color("91654c"))
			draw_circle(Vector2(side*39,-17),4,Color("ffcc77"))
		return
	for side in [-1,1]:
		var corner = Vector2(side*42,-50)
		for i in 7:
			var ray = Vector2(-side*46,0).rotated(-side*i*PI/12)
			draw_line(corner,corner+ray,Color("d9deed96"),0.8)
			for j in range(1,5):
				var u = ray*j*0.22
				draw_line(corner+u,corner+u.rotated(-side*PI/12),Color("d9deed90"),0.7)

func oval(rx,ry):
	var points = PackedVector2Array()
	for i in 48:
		points.append(Vector2.RIGHT.rotated(i*TAU/48)*Vector2(rx,ry))
	return points
