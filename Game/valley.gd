extends Node2D

const DOOR := Vector2(-39,-26)
const CABIN := Rect2(-108,-104,138,78)
var river := PackedVector2Array()
var bank := Curve2D.new()
var land := PackedVector2Array()
var trail := PackedVector2Array()
var rng := RandomNumberGenerator.new()

func _init():
	for y in range(-380,51,3):
		river.append(Vector2(267+17*sin(y*0.042)+8*sin(y*0.021),y))
	var bend := Vector2(river[-1].x-97,50)
	for i in range(1,49):
		river.append(bend+Vector2.RIGHT.rotated(i*PI/96)*97)
	for i in range(1,270):
		river.append(Vector2(bend.x-3*i,147+smoothstep(0,12,i)*(15*sin(i*0.098)+7*sin(i*0.18))))
	for point in river:
		bank.add_point(point)
	land = river.duplicate()
	land.append(Vector2(-650,-380))
	var curve := Curve2D.new()
	curve.add_point(DOOR,Vector2.ZERO,Vector2(0,53))
	curve.add_point(Vector2(48,42),Vector2(-51,0),Vector2(63,0))
	curve.add_point(Vector2(151,-24),Vector2(-48,3),Vector2(40,-4))
	curve.add_point(Vector2(238,4),Vector2(-49,-2))
	trail = curve.get_baked_points()

func ground(feet: Vector2) -> bool:
	if feet.x< -298 or feet.y< -169 or not Geometry2D.is_point_in_polygon(feet,land):
		return false
	if feet.x>210 or feet.y>94:
		if bank.get_closest_point(feet).distance_to(feet)<24:
			return false
	return true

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

func _draw():
	rng.seed = 803
	# The grass on both banks continues beyond the reachable clearing.
	rect(-650,-400,1300,800,"194750")
	draw_colored_polygon(land,Color("255853"))
	for i in 6000:
		var x := rng.randi_range(-540,550)
		var y := rng.randi_range(-305,322)
		rect(x,y,rng.randi_range(3,18),2,"133d4c68")
		rect(x+1,y-2,1,3,"387668")
		rect(x+3,y-3,1,3,"41846c")
		rect(x+5,y-1,2,1,"569473")
		if i%41==0:
			rect(x+1,y-4,2,2,"d4ba87")
	for pair in [[33,"354c42"],[29,"715343"],[25,"a37851"],[18,"b38a60"]]:
		draw_polyline(trail,Color(pair[1]),pair[0])
	for i in 750:
		var p := trail[rng.randi_range(0,trail.size()-1)]+Vector2(rng.randi_range(-14,14),rng.randi_range(-14,14))
		rect(p.x,p.y,rng.randi_range(1,4),1,"77543d90" if i%2 else "edc68883")
	for pair in [[55,"326359"],[49,"263f3e"],[45,"795b4e"],[41,"332f39"],[37,"72bebe"],[34,"38889a"],[27,"236182"],[16,"1a486d"]]:
		draw_polyline(river,Color(pair[1]),pair[0])
	for i in range(1,river.size()):
		var p := river[i]
		var normal := (p-river[i-1]).normalized().orthogonal()
		for side in [-1,1]:
			var q: Vector2 = p+normal*side*rng.randf_range(18,23)
			if rng.randf()<0.42:
				rect(q.x,q.y,5,4,"283842")
				rect(q.x,q.y,4,2,"647574")
			var foam: Vector2 = p+normal*side*rng.randf_range(10,17)
			rect(foam.x,foam.y,rng.randi_range(2,7),1,"9de0deaa")
		var ripple := p+normal*rng.randf_range(-10,10)
		rect(ripple.x,ripple.y,rng.randi_range(1,6),1,"62b8ca99")
	rect(-650,-400,1300,214,"0e1729")
	rect(-650,-190,334,590,"0e1729")
	for x in range(-370,600,68):
		peak(x,-209,rng.randi_range(80,145))
	for x in range(-338,600,52):
		peak(x,-175+rng.randi_range(-4,1),rng.randi_range(61,101))
	for y in range(-162,355,39):
		peak(-364,y,103)
		peak(-333,y,52)
	for i in 47:
		var p := Vector2(rng.randi_range(-295,241),rng.randi_range(-156,125))
		draw_circle(p,7,Color("dbff8015"))
		rect(p.x,p.y,2,2,"e3fa99")
