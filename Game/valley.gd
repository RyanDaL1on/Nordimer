extends Node2D

const DOOR := Vector2(-52,13)
const TOWN := Vector2(914,-1040)
const WEST := -580
const NORTH := -1490
var river := PackedVector2Array()
var far_bank := PackedVector2Array()
var land := PackedVector2Array()
var trail := PackedVector2Array()
var road := Curve2D.new()
var rng := RandomNumberGenerator.new()
var grass_tile: ImageTexture
var flow := preload("res://current.gd").new()
var buildings := [DOOR]

func section(p: Vector2,outward: Vector2,width: float):
	river.append(p)
	far_bank.append(p+outward*width)

func _init():
	for y in range(-1760,241,8):
		var x := 1550+95*sin(y*0.006)+32*sin(y*0.014)
		section(Vector2(x,y),Vector2.RIGHT,95+405*pow(0.5+0.5*cos(y*0.007),2))
	var pivot := river[-1]-Vector2(430,0)
	var breadth := river[-1].distance_to(far_bank[-1])
	for j in range(1,81):
		var radial := Vector2.RIGHT.rotated(j*PI/160)
		section(pivot+radial*430,radial,lerpf(breadth,260,j/80.0))
	for j in range(1,280):
		var p := Vector2(pivot.x-8*j,670+66*sin(j*0.051)+23*sin(j*0.112))
		section(p,Vector2.DOWN,170+90*cos(j*0.057))
	land = river.duplicate()
	land.append(Vector2(-1200,-1760))
	road.add_point(DOOR,Vector2.ZERO,Vector2(145,-12))
	road.add_point(Vector2(245,31),Vector2(-100,32),Vector2(171,-55))
	road.add_point(Vector2(435,-245),Vector2(31,111),Vector2(-40,-142))
	road.add_point(Vector2(521,-536),Vector2(-116,39),Vector2(120,-41))
	road.add_point(Vector2(836,-658),Vector2(-98,94),Vector2(115,-109))
	road.add_point(Vector2(914,-925),Vector2(0,140),Vector2(0,-100))
	road.add_point(Vector2(914,-1320),Vector2(0,130))
	trail = road.get_baked_points()
	for y in [-871,-1071,-1271]:
		buildings.append(Vector2(798,y))
		buildings.append(Vector2(1175,y))

func ground(feet: Vector2) -> bool:
	return feet.x>=WEST and feet.y>=NORTH and Geometry2D.is_point_in_polygon(feet,land)

func blocked(feet: Vector2) -> bool:
	for door in buildings:
		if footprint(feet-door):
			return true
	return footprint((feet-preload("res://fen.gd").DOOR)/0.76)

func footprint(p:Vector2) -> bool:
	return absf(p.y)<38 and p.x>=-128 and p.x<=44 and p.x+p.y/0.86<6 and p.x+p.y/0.86> -91

func _ready():
	add_child(flow)
	rng.seed = 352
	for i in range(0,river.size()-12,12):
		var a := river[i]
		var b := river[i+12]
		var bounds := Rect2(a,Vector2.ZERO).expand(b).expand(far_bank[i]).expand(far_bank[i+12])
		var streaks := []
		for j in 53:
			var t := rng.randf_range(0.16,0.84)
			var k := rng.randi_range(i,i+5)
			var start := river[k].lerp(far_bank[k],t)
			var end := river[k+7].lerp(far_bank[k+7],t)
			streaks.append([start,end,rng.randf_range(0.34,0.8),rng.randf()])
		flow.sections.append([bounds.grow(65),streaks])

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func peak(x:int,y:int,h:int):
	var w := roundi(h*0.78)
	for j in range(0,h,2):
		var span := roundi(w*float(j)/h)+rng.randi_range(0,4)
		var ridge := roundi(j*0.18+sin(j*0.14)*3)
		var top := y-h+j
		rect(x-span,top,span*2,3,"121c32")
		rect(x-span+2,top,span+ridge,2,"32435c")
		rect(x-span+3,top,maxi(1,span/3),2,"52627c")
		rect(x+ridge,top,span*0.36,2,"23334e")
		if j<h*0.28:
			rect(x-span+1,top,span+ridge,2,"859ab1")
			rect(x+ridge,top,span*0.55,2,"546781")
		if j>h*0.63:
			rect(x-span,top,span*2,2,Color(0.04,0.09,0.16,(float(j)/h-0.63)*1.8))
	for j in 19:
		var a := x+rng.randi_range(-w,w)
		var b := y+rng.randi_range(-5,3)
		rect(a,b,9,5,"141e32")
		rect(a+1,b-1,6,2,"37465a")

func gravel(points: PackedVector2Array):
	var distance := 0
	for i in range(1,points.size()):
		var step := points[i]-points[i-1]
		var side := step.normalized().orthogonal()
		var n := maxi(1,roundi(step.length()))
		for k in n:
			var p := points[i-1]+step*(float(k)/n)
			distance += 1
			var rut := sin(distance*0.067)*2.5
			for signum in [-1,1]:
				var edge: Vector2 = p+side*signum*(16+sin(distance*0.18)*2+rng.randf_range(-2,3))
				rect(edge.x-2,edge.y-1,rng.randi_range(2,6),rng.randi_range(1,4),"88593dc0" if k%3 else "b08053aa")
				if rng.randf()<0.42:
					var track: Vector2 = p+side*(rut+signum*rng.randf_range(4,7))
					rect(track.x-2,track.y,4,2,"74493161")
			if distance%9==0:
				var heel := p+side*(rut+(-2 if distance%18==0 else 2))
				rect(heel.x-1,heel.y,3,2,"76472f88")
				rect(heel.x,heel.y-2,2,1,"69453280")
			var q := p+side*rng.randf_range(-15,15)
			rect(q.x,q.y,rng.randi_range(1,5),1,"76503d99" if k%2 else "efd09592")

func _draw():
	rng.seed = 803
	rect(-5000,-4000,10000,8000,"0e1729")
	var grass := Image.create(512,512,false,Image.FORMAT_RGB8)
	grass.fill(Color("234c49"))
	var patina := RandomNumberGenerator.new()
	patina.seed = 481
	for i in 2100:
		var p = Vector2i(patina.randi_range(0,510),patina.randi_range(0,510))
		var c = Color(["203f40","294e45","1e4344","2b5349"][i%4])
		for j in 5:
			grass.fill_rect(Rect2i(p+Vector2i(patina.randi_range(-6,6),j*2),Vector2i(patina.randi_range(7,29),2)),c)
		if i%10==0:
			for j in 5:
				var q = p+Vector2i(patina.randi_range(-9,9),patina.randi_range(-6,6))
				grass.fill_rect(Rect2i(q,Vector2i(4,2)),Color("142f36"))
				grass.fill_rect(Rect2i(q,Vector2i(2,1)),Color("99613e" if j%2 else "66754b"))
	for i in 1350:
		var x := rng.randi_range(0,505)
		var y := rng.randi_range(4,510)
		grass.fill_rect(Rect2i(x,y,rng.randi_range(3,18),2),Color("1b4c4e"))
		grass.fill_rect(Rect2i(x+1,y-2,1,3),Color("387668"))
		grass.fill_rect(Rect2i(x+3,y-3,1,3),Color("41846c"))
		grass.fill_rect(Rect2i(x+5,y-1,2,1),Color("569473"))
		if i%41==0:
			grass.fill_rect(Rect2i(x+1,y-4,2,2),Color("d4ba87"))
	grass_tile = ImageTexture.create_from_image(grass)
	texture_repeat = TEXTURE_REPEAT_ENABLED
	draw_texture_rect(grass_tile,Rect2(-1000,-1800,3400,3100),true)
	var paths := [trail]
	for door in buildings.slice(1):
		var end := Vector2(TOWN.x,door.y+72)
		if door.x<TOWN.x:
			paths.append(PackedVector2Array([Vector2(729,door.y+72),end]))
		paths.append(PackedVector2Array([door,door+Vector2(65,0),door+Vector2(65,72),end]))
	for pair in [[33,"80573d"],[30,"a57651"],[22,"b88960"]]:
		for line in paths:
			draw_polyline(line,Color(pair[1]),pair[0])
			for point in line:
				draw_circle(point,pair[0]*0.5,Color(pair[1]))
	for line in paths:
		gravel(line)
	for i in range(1,river.size()):
		var a := river[i-1]
		var b := river[i]
		var c := far_bank[i]
		var d := far_bank[i-1]
		draw_colored_polygon(PackedVector2Array([a,b,c,d]),Color("164267"))
	for bank in [river,far_bank]:
		for pair in [[24,"59392e"],[21,"805438"],[14,"916343"],[7,"69412f"]]:
			draw_polyline(bank,Color(pair[1]),pair[0])
		for p in bank:
			for j in 8:
				var q = p+Vector2(rng.randi_range(-7,7),rng.randi_range(-6,6))
				rect(q.x,q.y,rng.randi_range(1,4),2,"54332e" if j%2 else "ae7850")
	for i in range(1,river.size()):
		var a := river[i]
		var b := far_bank[i]
		for j in maxi(6,int(a.distance_to(b)/10)):
			var p := a.lerp(b,rng.randf_range(0.14,0.86))
			rect(p.x,p.y,rng.randi_range(4,12),rng.randi_range(1,3),"2977a078" if j%3 else "0b345683")
		for side in [0,1]:
			var n := (b-a).normalized()*(1 if side==0 else -1)
			var point := (a if side==0 else b)+n*14
			for j in 5:
				var q := point+n*rng.randf_range(0,13)
				rect(q.x,q.y,rng.randi_range(3,10),1,"72d6cd8a")
	rect(-1400,-1800,3800,305,"0e1729")
	rect(-1400,-1500,810,2650,"0e1729")
	for x in range(-640,2100,57):
		peak(x,-1530,rng.randi_range(88,152))
		peak(x,-1494,rng.randi_range(59,94))
	for y in range(-1480,1030,43):
		peak(-660,y,102)
		peak(-619,y,56)
	for i in 690:
		var p := Vector2(rng.randi_range(-567,1600),rng.randi_range(-1460,710))
		if ground(p):
			draw_circle(p,7,Color("dbff8015"))
			rect(p.x,p.y,2,2,"e3fa99")
