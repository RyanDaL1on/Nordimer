extends RefCounted

const BASES = [Vector2(-1610,-780),Vector2(710,-3690)]
const FIRES = [Vector2(-1070,-2280),Vector2(2750,405),Vector2(-1660,760)]
const NAMES = ["West watch","North watch"]
const CACHE = Vector2(0,-46)
const TRAILS = [
	[Vector2(-1310,-1250),Vector2(-890,-1240),Vector2(-968,-985),Vector2(-1230,-1050)],
	[Vector2(340,-2540),Vector2(800,-2740),Vector2(1010,-2510),Vector2(560,-2320)],
	[Vector2(2140,610),Vector2(2410,270),Vector2(2590,520),Vector2(2390,735)]]
var caches = [
	["Coin","Coin","Coin","Salve","Iron helmet","Chalice","","","",""],
	["Coin","Coin","Ruby","Night tonic","Axe","Roast venison","","","",""]]

func clear_site(p):
	for base in BASES:
		if p.distance_squared_to(base)<155*155:
			return true
	for fire in FIRES:
		if p.distance_squared_to(fire)<45*45:
			return true
	for route in TRAILS:
		for j in route.size():
			if Geometry2D.get_closest_point_to_segment(p,route[j-1],route[j]).distance_squared_to(p)<64*64:
				return true
	return false

func blocked(p):
	for base in BASES:
		var q = p-base
		if Rect2(-15,-5,30,12).has_point(q-CACHE):
			return true
		if absf(absf(q.x)-59)<25 and q.y>=-59 and q.y< -35:
			return true
	return false

func target(field):
	for i in BASES.size():
		if field.hero.position.distance_to(BASES[i]+CACHE)<=field.tuning["Pickup radius"]:
			return i
	return -1

func guards():
	var result = []
	for base in BASES:
		for i in 6:
			var path = PackedVector2Array()
			for j in 4:
				var angle = TAU*i/6+0.29*sin(j*PI/2)
				path.append(base+Vector2(108*cos(angle),113*sin(angle))-Vector2(0,13))
			result.append([path[0],4,Vector2.DOWN,false,path,1,false,i in [4,5]])
	for route in TRAILS:
		for offset in [Vector2.ZERO,Vector2(-19,21),Vector2(19,21)]:
			var path = PackedVector2Array()
			for p in route:
				path.append(p+offset)
			result.append([path[0],4,Vector2.RIGHT,false,path,1,false,false])
	return result

func draw(m):
	for i in BASES.size():
		var base = BASES[i]
		if not m.world.active_at(base):
			continue
		m.draw_set_transform(base)
		for side in [-1,1]:
			var cx = side*59
			m.rect(cx-29,-47,58,12,"171922bb")
			for j in 27:
				var height = 37-j
				m.rect(cx-j,-44-height,2*j+1,2,"221d2a")
				m.rect(cx-j+1,-44-height,2*j,1,"743935" if i==0 else "374451")
			for j in 14:
				m.rect(cx-26,-54+j,53,1,"4f2d32" if i==0 else "293445")
				m.rect(cx-6-j/3,-54+j,13+2*int(j/3),1,"171622")
			for signum in [-1,1]:
				m.draw_line(Vector2(cx,-82),Vector2(cx+signum*30,-39),Color("ab835a"),1)
				m.rect(cx+signum*29,-46,2,8,"653c2d")
			m.rect(cx-1,-86,3,30,"31202b")
			m.rect(cx-2,-86,5,4,"c7a06d")
			for j in 3:
				m.rect(side*(75+8*j),25-j*3,7,18,"39212b")
				m.rect(side*(75+8*j)+1,26-j*3,4,15,"855034")
			m.rect(side*83-7,26,18,4,"bf9055")
		m.draw_set_transform(base+CACHE)
		m.rect(-16,-17,32,23,"1d1723")
		m.rect(-15,-16,30,20,"87462b")
		m.rect(-15,-15,30,3,"de9350")
		m.rect(-15,-7,30,3,"322431")
		for x in [-12,9]:
			m.rect(x,-16,3,20,"9da4ac")
		m.rect(-3,-8,6,7,"615252" if caches[i].count("")==10 else "ffbe54")
		m.rect(-1,-6,2,4,"301e2c")
