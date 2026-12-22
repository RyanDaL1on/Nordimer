extends Node2D

const ROUTES = [
	[Vector2(1008,-684),Vector2(804,-707),Vector2(258,-650),Vector2(-175,-570),Vector2(-610,-890),Vector2(-518,-1520),Vector2(-835,-2020),Vector2(-617,-2530),Vector2(-617,-2726)],
	[Vector2(703,-172),Vector2(830,46),Vector2(1190,212),Vector2(1590,420),Vector2(1890,398),Vector2(1890,314)]
]

static func crosses(p):
	for points in ROUTES:
		for i in range(1,points.size()):
			if Geometry2D.get_closest_point_to_segment(p,points[i-1],points[i]).distance_squared_to(p)<38*38:
				return true
	return false

static func markers():
	var result = []
	for n in 2:
		var points = ROUTES[n]
		var distance = 0
		for i in range(1,points.size()):
			var a = points[i-1]
			var b = points[i]
			var side = a.direction_to(b).orthogonal()
			for j in range(0,int(a.distance_to(b)),6):
				if (n==1 or distance>=32) and (j%60==0 if i==points.size()-1 else distance%26==3):
					result.append([(a.move_toward(b,j)+side*23).round(),n])
				distance += 1
	return result

func block(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func _draw():
	var rng = RandomNumberGenerator.new()
	rng.seed = 782
	for n in 2:
		var points = ROUTES[n]
		for i in range(1,points.size()):
			var a = points[i-1]
			var b = points[i]
			for j in range(0,int(a.distance_to(b)),6):
				if n==0 and i==1 and (j<30 or j%24!=0):
					continue
				var p = a.move_toward(b,j)
				draw_set_transform(p.round())
				for k in (1 if n==0 and i==1 else 3):
					var x = rng.randi_range(-10,7)
					var y = rng.randi_range(-7,7)
					block(x,y,7,4,"172c32")
					block(x,y,6,3,"645047" if n else "46555d")
					block(x,y,4,1,"987555" if n else "73858a")
	for marker in markers():
		var n = marker[1]
		var tint = "eeb063" if n else "96e6ef"
		draw_set_transform(marker[0])
		block(-7,-3,15,5,"11252c")
		block(-5,-19,10,19,"192334")
		block(-4,-18,6,16,"515466")
		block(-4,-18,2,16,"929192")
		block(-6,-21,12,4,"353647")
		block(-5,-22,10,2,"a39a8c")
		block(-3,-16,7,5,"d2bc98")
		block(-2,-11,5,2,"aa9679")
		for s in [-1,1]:
			block(s*2,-14,2,2,"231e2b")
			if n:
				block(s*5,-18,2,5,"dab577")
		block(-2,-26,4,5,tint)
		block(0,-29,1,6,"ffefce")
	draw_set_transform(Vector2.ZERO)
