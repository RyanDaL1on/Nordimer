extends Node2D

const DOOR := Vector2(-52,13)
const TOWN := Vector2(1820,-1780)
const WEST := -3200
const NORTH := -5340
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

const CAVE = Vector2(2370,-3470)
const BRIDGE_Y = -1060
var restored := false
var span := 0.0
var bridge: Vector2
var south_origin: float

func north(x):
	return NORTH+210*sin(x*0.002)+90*sin(x*0.0043)+480

func west(y):
	return WEST+220*sin(y*0.003)+1020*exp(-pow((y+3230)/540.0,2))+290

func east(y):
	return 3520+138*sin(y*0.004)-510*exp(-pow((y+1900)/460.0,2))+305*exp(-pow((y-390)/510.0,2))

# Index the actual painted rock silhouette once, including the toes of
# overlapping peaks. Separate axes avoid filling the whole valley corner.
var north_edge := PackedInt32Array()
var west_edge := PackedInt32Array()
const OFFSET = 6400

func mark_edge(edge,start,stop,limit):
	for i in range(start+OFFSET,stop+OFFSET):
		edge[i] = maxi(edge[i],limit)

func on_rock(p:Vector2,pad:int=0) -> bool:
	if p.x< -3700 or p.y< -5500 or p.x>5000 or p.y>3000:
		return true
	return p.x<west_edge[floori(p.y)+OFFSET]+pad or p.y<north_edge[floori(p.x)+OFFSET]+pad

func cliff_canopy(p:Vector2) -> bool:
	if p.x> -1500 and p.y> -4100:
		return false
	if on_rock(p,46):
		return true
	for j in range(0,101):
		if west_edge[floori(p.y)+OFFSET-j]+38>p.x:
			return true
	for j in range(-36,37):
		if north_edge[floori(p.x)+OFFSET+j]+101>p.y:
			return true
	return false

func foothold(p:Vector2) -> Vector2:
	for i in 160:
		if not on_rock(p,16):
			return p
		p = p.move_toward(Vector2.ZERO,12)
	return Vector2.ZERO

func _init():
	for edge in [north_edge,west_edge]:
		edge.resize(12000)
		edge.fill(-6400)
	for horizontal in [true,false]:
		var stride = 36 if horizontal else 25
		var end = 4050 if horizontal else 2360
		for start in range(-3650 if horizontal else -5440,end,stride*8):
			draw_strip(null,horizontal,start,mini(end,start+stride*8),stride)
	for y in range(-5860,861,16):
		section(Vector2(east(y),y),Vector2.RIGHT,244+100*cos(y*0.006))
	bridge = Vector2(east(BRIDGE_Y),BRIDGE_Y)
	span = roundf(244+100*cos(BRIDGE_Y*0.006))
	var pivot = river[-1]-Vector2(1150,0)
	for j in range(1,101):
		var radial = Vector2.RIGHT.rotated(j*PI/200)
		section(pivot+radial*1150,radial,285)
	south_origin = pivot.x
	for j in range(1,410):
		var p = Vector2(pivot.x-16*j,2010+160*sin(j*0.045)+70*sin(j*0.093))
		section(p,Vector2.DOWN,265+84*cos(j*0.057))
	land = river.duplicate()
	land.append(Vector2(-4500,-5860))
	var route = [DOOR,Vector2(245,31),Vector2(750,-198),Vector2(1030,-750),Vector2(1570,-1170),Vector2(1820,-1440),Vector2(1820,-2220),Vector2(2200,-2310),Vector2(2460,-1880),Vector2(2720,-1030),Vector2(3030,-925),bridge-Vector2(45,0)]
	for i in route.size():
		var tangent = (route[mini(i+1,route.size()-1)]-route[maxi(i-1,0)]).normalized()
		var length = 90 if i in [0,1,5,6,7,10,11] else 145
		if i in [5,6]:
			tangent = Vector2.UP
		road.add_point(route[i],-tangent*length,tangent*length)
	trail = road.get_baked_points()
	buildings.append_array([Vector2(1670,-1550),Vector2(2005,-1588),Vector2(1490,-1710),Vector2(2140,-1750),Vector2(1650,-1940),Vector2(1990,-1978)])

# Door normals point out toward the road.
const OUT = [Vector2.RIGHT,Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,Vector2.DOWN,Vector2.DOWN,Vector2.DOWN]
const WIDTH = [0,0,0,67,47,57,87]

func southern_bank(x):
	if x>south_origin:
		return 860+sqrt(maxf(0,1150*1150-pow(x-south_origin,2)))
	var j = (south_origin-x)/16
	return 2010+160*sin(j*0.045)+70*sin(j*0.093)

func ground(feet: Vector2) -> bool:
	var deck = feet-bridge
	if absf(deck.y)<27 and deck.x>=-42 and deck.x<(span+27 if restored else span*0.5-25):
		return true
	if on_rock(feet,6) or feet.x<west(feet.y) or feet.y<north(feet.x):
		return false
	if feet.y<=860:
		return feet.x<east(feet.y)
	return Geometry2D.is_point_in_polygon(feet,land)

func blocked(feet: Vector2) -> bool:
	for i in buildings.size():
		var p = feet-buildings[i]
		if i>=3:
			if absf(p.x)<WIDTH[i] and p.y<3 and p.y> -68:
				return true
		elif footprint(p*Vector2(OUT[i].x,1)):
			return true
	return footprint((feet-preload("res://fen.gd").DOOR)/0.76)

func footprint(p:Vector2) -> bool:
	return absf(p.y)<38 and p.x>=-128 and p.x<=44 and p.x+p.y/0.86<6 and p.x+p.y/0.86> -91

func _ready():
	paths = [trail]
	for i in range(1,buildings.size()):
		var door = buildings[i]
		var spur = Curve2D.new()
		var dest = road.get_closest_point(door+OUT[i]*95)
		spur.add_point(door,Vector2.ZERO,OUT[i]*88)
		spur.add_point(dest,Vector2(signf(door.x-dest.x)*58,0))
		paths.append(spur.get_baked_points())
	# Small independent canvas bounds keep distant motes and roads out of the draw list.
	var motes = {}
	rng.seed = 803
	for i in 4500:
		var p = Vector2(rng.randi_range(-3050,3500),rng.randi_range(-5000,2100))
		if ground(p):
			var cell = (p/450).floor()
			if not motes.has(cell):
				motes[cell] = []
			motes[cell].append(p)
	for group in motes.values():
		var cloud = Node2D.new()
		cloud.draw.connect(draw_motes.bind(cloud,group))
		add_child(cloud)
	for pair in [[33,"80573d"],[30,"a57651"],[22,"b88960"]]:
		for line in paths:
			for start in range(0,line.size()-1,60):
				var strip = Node2D.new()
				strip.draw.connect(draw_path.bind(strip,line.slice(start,start+61),pair))
				add_child(strip)
	for line in paths:
		for start in range(0,line.size()-1,60):
			var tile = Node2D.new()
			tile.draw.connect(gravel.bind(tile,line.slice(start,start+61)))
			add_child(tile)
	# Each strip has its own canvas bounds so distant faces cost no draw calls.
	for north_side in [true,false]:
		var step = 36 if north_side else 25
		var end = 4050 if north_side else 2360
		for start in range(-3650 if north_side else -5440,end,step*8):
			var strip = Node2D.new()
			strip.draw.connect(draw_strip.bind(strip,north_side,start,mini(end,start+step*8),step))
			add_child(strip)
	add_child(preload("res://pilgrim.gd").new())
	for start in range(0,river.size()-1,24):
		var bank = Node2D.new()
		bank.draw.connect(draw_bank.bind(bank,river.slice(start,start+25),far_bank.slice(start,start+25),start))
		add_child(bank)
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

func draw_strip(strip,north_side,start,end,step):
	var noise = RandomNumberGenerator.new()
	noise.seed = abs(start)*317
	for i in range(start,end,step):
		if north_side:
			var y = roundi(north(i))
			if not strip:
				mark_edge(north_edge,i,i+37,y)
			else:
				strip.draw_rect(Rect2(i,-5900,37,5900+y),Color("0e1729"))
			peak(strip,noise,true,i,y-54,noise.randi_range(155,288))
			peak(strip,noise,true,i,y,noise.randi_range(68,130))
		else:
			var x = roundi(west(i))
			if not strip:
				mark_edge(west_edge,i,i+26,x)
			else:
				strip.draw_rect(Rect2(-3800,i,x+3800,26),Color("0e1729"))
			peak(strip,noise,false,x-118,i,noise.randi_range(148,221))
			peak(strip,noise,false,x-52,i,noise.randi_range(60,94))

func face(strip,x,y,w,h,c):
	strip.draw_rect(Rect2(x,y,w,h),Color(c))

func peak(strip,noise: RandomNumberGenerator,horizontal:bool,x:int,y:int,h:int):
	var w := roundi(h*0.78)
	for j in range(0,h,2):
		var span := roundi(w*float(j)/h)+noise.randi_range(0,4)
		var ridge := roundi(j*0.18+sin(j*0.14)*3)
		x += roundi(sin(j*0.09+h)*0.65)
		var top := y-h+j
		if not strip:
			if horizontal:
				if j>=h-3:
					mark_edge(north_edge,x-w-16,x+w+16,y+9)
			else:
				mark_edge(west_edge,top,top+3,x+span+3)
			continue
		face(strip,x-span,top,span*2,3,"121c32")
		face(strip,x-span+2,top,span+ridge,2,"32435c")
		face(strip,x-span+3,top,maxi(1,span/3),2,"52627c")
		face(strip,x+ridge,top,span*0.36,2,"23334e")
		if j<h*0.28:
			face(strip,x-span+1,top,span+ridge,2,"859ab1")
			face(strip,x+ridge,top,span*0.55,2,"546781")
		if j>h*0.63:
			face(strip,x-span,top,span*2,2,Color(0.04,0.09,0.16,(float(j)/h-0.63)*1.8))
	for j in 19:
		var a := x+noise.randi_range(-w,w)
		var b := y+noise.randi_range(-5,3)
		if not strip:
			if not horizontal:
				mark_edge(west_edge,b,b+5,a+9)
			continue
		face(strip,a,b,9,5,"141e32")
		face(strip,a+1,b-1,6,2,"37465a")

func draw_bank(strip,bank_a:PackedVector2Array,bank_b:PackedVector2Array,seed_value):
	rng.seed = 803+seed_value

	for i in range(1,bank_a.size()):
		var a := bank_a[i-1]
		var b := bank_a[i]
		var c := bank_b[i]
		var d := bank_b[i-1]
		strip.draw_colored_polygon(PackedVector2Array([a,b,c,d]),Color("164267"))
	for bank in [bank_a,bank_b]:
		for pair in [[24,"59392e"],[21,"805438"],[14,"916343"],[7,"69412f"]]:
			strip.draw_polyline(bank,Color(pair[1]),pair[0])
		for p in bank:
			for j in 8:
				var q = p+Vector2(rng.randi_range(-7,7),rng.randi_range(-6,6))
				face(strip,q.x,q.y,rng.randi_range(1,4),2,"54332e" if j%2 else "ae7850")
	for i in range(1,bank_a.size()):
		var a := bank_a[i]
		var b := bank_b[i]
		for j in maxi(6,int(a.distance_to(b)/10)):
			var p := a.lerp(b,rng.randf_range(0.14,0.86))
			face(strip,p.x,p.y,rng.randi_range(4,12),rng.randi_range(1,3),"2977a078" if j%3 else "0b345683")
		for side in [0,1]:
			var n := (b-a).normalized()*(1 if side==0 else -1)
			var point := (a if side==0 else b)+n*14
			for j in 5:
				var q := point+n*rng.randf_range(0,13)
				face(strip,q.x,q.y,rng.randi_range(3,10),1,"72d6cd8a")

func gravel(strip,points: PackedVector2Array):
	rng.seed = hash(points[0])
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
				face(strip,edge.x-2,edge.y-1,rng.randi_range(2,6),rng.randi_range(1,4),"88593dc0" if k%3 else "b08053aa")
				if rng.randf()<0.42:
					var track: Vector2 = p+side*(rut+signum*rng.randf_range(4,7))
					face(strip,track.x-2,track.y,4,2,"74493161")
			if distance%9==0:
				var heel := p+side*(rut+(-2 if distance%18==0 else 2))
				face(strip,heel.x-1,heel.y,3,2,"76472f88")
				face(strip,heel.x,heel.y-2,2,1,"69453280")
			var q := p+side*rng.randf_range(-15,15)
			face(strip,q.x,q.y,rng.randi_range(1,5),1,"76503d99" if k%2 else "efd09592")

var paths := []

func _draw():
	rng.seed = 803
	rect(-5000,-6400,10000,10000,"0e1729")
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
	draw_texture_rect(grass_tile,Rect2(-3700,-5800,8400,8550),true)
	rect(-4900,-6100,600,9100,"0e1729")

func draw_motes(cloud,points):
	for point in points:
		cloud.draw_circle(point,7,Color("dbff8015"))
		cloud.draw_rect(Rect2(point,Vector2(2,2)),Color("e3fa99"))

func draw_path(strip,line,pair):
	strip.draw_polyline(line,Color(pair[1]),pair[0])
	for end in [line[0],line[-1]]:
		strip.draw_circle(end,pair[0]*0.5,Color(pair[1]))
