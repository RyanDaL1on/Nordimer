extends Node2D

const EXTRA = [Vector2(-245,-210),Vector2(245,-210),Vector2(-18,-547),Vector2(-72,-26),Vector2(72,-26)]
const STONE = preload("res://stonework.gd")
const GATE = Vector2(0,-342)
const ID = 7
const STAIRS = Rect2(48,-768,56,16)
const ALTAR = Vector2(0,-704)
const POSTS = [Vector2(-78,-54),Vector2(200,-239),Vector2(-200,-239),Vector2(-90,-405),Vector2(95,-420),Vector2(0,-608)]
const ROOMS = [
	Rect2i(-4,-3,8,6),Rect2i(-1,3,2,1),
	Rect2i(-8,-2,16,2),Rect2i(-8,-12,2,11),Rect2i(6,-12,2,11),
	Rect2i(-10,-9,6,5),Rect2i(4,-9,6,5),
	Rect2i(-8,-13,16,2),Rect2i(-5,-16,10,6),
	Rect2i(-1,-20,2,5),Rect2i(-4,-24,8,6)]
var floor_tiles := {}
var pillars := []
var rng := RandomNumberGenerator.new()

func _init():
	for r in ROOMS:
		for y in range(r.position.y,r.end.y):
			for x in range(r.position.x,r.end.x):
				floor_tiles[Vector2i(x,y)] = true
	for side in [-1,1]:
		for p in [Vector2(72,-464),Vector2(72,-369),Vector2(86,-673),Vector2(235,-199)]:
			pillars.append(p*Vector2(side,1))

func valid(feet:Vector2):
	if not floor_tiles.has(Vector2i((feet/32).floor())):
		return false
	if Rect2(-31,-719,62,32).has_point(feet):
		return false
	for p in pillars:
		if feet.distance_squared_to(p)<225:
			return false
	return true

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func column(p):
	draw_set_transform(p)
	rect(-16,-4,33,10,"101320")
	for y in [-35,-25,-15,-5]:
		rect(-10,y,20,10,"161b2d")
		rect(-9,y+1,18,8,"434d66")
		rect(-7,y+1,4,8,"697791")
		rect(5,y+1,4,8,"30354a")
	for y in [-40,-5]:
		rect(-14,y,28,8,"17192b")
		rect(-13,y,26,5,"55647e")
		rect(-12,y,24,2,"9eacc0")
	draw_set_transform(Vector2.ZERO)

func _draw():
	rng.seed = 451
	rect(-5000,-5000,10000,10000,"090c19")
	for tile in floor_tiles:
		var x = tile.x*32
		var y = tile.y*32
		rect(x,y,32,32,"252b40")
		for j in 2:
			var cut = rng.randi_range(9,23)
			for part in [[0,cut],[cut,32-cut]]:
				var a = x+part[0]
				var b = y+j*16
				rect(a,b,part[1]-1,15,["394055","363e52","40465b","333b50"][rng.randi()%4])
				rect(a+1,b,part[1]-3,1,"505970")
				for k in 4:
					rect(a+rng.randi_range(1,part[1]-4),b+rng.randi_range(2,13),2,1,"2c3348")
		STONE.age(self,Vector2(x+6,y+8),rng)
		if rng.randf()<0.25:
			var a = x+rng.randi_range(3,17)
			for j in 5:
				rect(a,y+3*j,2,3,"232b40")
				a += 2 if j%3 else -1
		if rng.randf()<0.17:
			for j in 6:
				var a = x+rng.randi_range(4,22)
				var b = y+rng.randi_range(5,26)
				rect(a,b,5,3,"181e33")
				rect(a,b-1,4,2,"636878")
		if not floor_tiles.has(tile+Vector2i.UP):
			rect(x,y-32,32,32,"131729")
			for row in 4:
				for col in 2:
					var px = x+16*col
					var py = y-32+row*8
					rect(px,py,15,7,["505975","424960","373b54","292e47"][row])
					rect(px+1,py,13,1,"72819a")
			rect(x,y-35,32,4,"24283a")
			STONE.age(self,Vector2(x+4,y-30),rng,true)
			rect(x,y,32,9,"10122566")
			if posmod(tile.x,4)==0:
				rect(x+4,y-31,24,2,"b18b56")
				rect(x+7,y-29,18,24,"451f37")
				rect(x+8,y-29,13,22,"863649")
				for i in 6:
					rect(x+8+i,y-8,15-i*2,2+i,"863649")
				rect(x+15,y-24,2,14,"ebc077")
				rect(x+11,y-21,10,2,"ebc077")
				rect(x+13,y-16,6,2,"ebc077")
			if posmod(tile.x,4)==1 and tile!=Vector2i(1,-24):
				for i in range(6,0,-1):
					draw_circle(Vector2(x+14,y-9),i*9,Color("ff9b4010"))
				rect(x+11,y-13,6,10,"251c30")
				rect(x+10,y-20,8,8,"eb6330")
				rect(x+12,y-24,4,12,"ffba4d")
				rect(x+13,y-18,2,6,"fff7ad")
		for side in [-1,1]:
			if not floor_tiles.has(tile+Vector2i(side,0)):
				var edge = x if side<0 else x+28
				rect(edge,y,4,32,"181c30")
				for j in 2:
					rect(edge,y+16*j,3,14,"636f86")
		if not floor_tiles.has(tile+Vector2i.DOWN):
			rect(x,y+28,32,4,"181c30")
	for p in pillars:
		column(p)
	for i in 6:
		rect(-30,96+i*5,60,4,"626f87")
		rect(-30,96+i*5,60,1,"acbccb")
	# Upper flight behind the altar, inset into the north wall.
	rect(45,-796,62,69,"101526")
	for i in 10:
		var w = 17+i
		var y = -790+i*6
		rect(76-w,y,w*2,5,"536079")
		rect(76-w,y,w*2,2,"9fb6c9")
		rect(76-w,y,w*2,1,"d4e6ee")
	for x in [45,101]:
		rect(x,-795,6,69,"2a344f")
		rect(x,-795,2,69,"8ba0b4")
	draw_set_transform(ALTAR)
	for i in range(9,0,-1):
		draw_circle(Vector2.ZERO,i*8,Color("48dbff09"))
	for r in [49,45,37]:
		draw_arc(Vector2.ZERO,r,0,TAU,48,Color("73a1b7"))
	for i in 12:
		var p = (Vector2.RIGHT.rotated(i*PI/6)*41).round()
		rect(p.x-1,p.y-1,3,3,"acffff")
	rect(-32,-10,64,27,"161c31")
	rect(-28,-6,56,20,"405676")
	for x in [-24,-12,0,12,24]:
		rect(x-2,7,4,5,"90ecff")
	rect(-32,-12,64,16,"9daec1")
	rect(-29,-10,58,12,"415474")
	rect(-32,3,64,2,"cdffff")
	draw_set_transform(Vector2.ZERO)
