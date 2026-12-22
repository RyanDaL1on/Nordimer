extends Node2D

const CAMPS = [Vector2(1460,610),Vector2(2360,-1260),Vector2(-1030,-3140)]
const FORT = Vector2(1260,-73)
const BOX = FORT+Vector2(102,5)
const WALLS = [Rect2(-80,-68,160,15),Rect2(-80,-66,18,85),Rect2(60,-66,20,85),Rect2(-80,8,52,15),Rect2(30,8,50,15)]
var posts := preload("res://tar_posts.gd").new()
var bridge := Vector2.ZERO
var t := 0.0
var reforming := 0.0
var bubble := 0.0
var focus := ""
var world

func setup(field):
	world = field
	bridge = field.terrain.bridge

func clear_site(p):
	if posts.clear_site(p):
		return true
	for camp in CAMPS:
		if p.distance_to(camp)<115:
			return true
	return Rect2(-116,-122,264,203).has_point(p-FORT) or Rect2(-110,-75,195,185).has_point(p-bridge)

func blocked(p):
	if posts.blocked(p):
		return true
	for r in WALLS:
		if r.has_point(p-FORT):
			return true
	return Rect2(-15,-4,31,13).has_point(p-BOX)

func target(dot):
	if Rect2(-62,-55,world.terrain.span*0.5+63,87).has_point(world.hero.position-bridge):
		return "Bridge"
	if world.hero.position.distance_to(BOX)<=world.tuning["Pickup radius"] or Rect2(-16,-17,32,25).has_point(dot-BOX):
		return "Ruins"
	return ""

func _process(dt):
	if not visible:
		return
	t += dt
	reforming = maxf(0,reforming-dt)
	bubble = maxf(0,bubble-dt)
	focus = target(world.hero.aim_point())
	queue_redraw()

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func _draw():
	posts.draw(self)
	for camp in CAMPS+posts.BASES+posts.FIRES:
		if not world.active_at(camp):
			continue
		draw_set_transform(camp)
		for r in range(7,0,-1):
			draw_circle(Vector2.ZERO,r*7,Color("ff8a3210"))
		for j in 12:
			var p = (Vector2.RIGHT.rotated(j*TAU/12)*14).round()
			rect(p.x-3,p.y-3,7,6,"202236")
			rect(p.x-2,p.y-3,5,3,"858094")
		for side in [-1,1]:
			draw_line(Vector2(-12,-6*side),Vector2(12,6*side),Color("763722"),5)
		for j in 6:
			var h = roundi(14+6*sin(t*9+j*2))
			rect(-9+j*3,-h,3,h,"ff7524")
			rect(-9+j*3,-h/2,3,h/2,"ffe576")
		for j in 6:
			rect(roundi(7*sin(j+t*3)),-15-int(t*19+j*7)%33,2,2,"ffbd57")
	if world.active_at(bridge) or world.active_at(bridge+Vector2(world.terrain.span,0)):
		draw_bridge()
	if not world.active_at(FORT):
		return
	draw_fort()

func draw_bridge():
	draw_set_transform(bridge)
	var span = world.terrain.span
	for side in [-1,1]:
		var start = -53 if side<0 else span+53
		var length = int(span/2+30)
		for y in [-31,25]:
			rect(start if side<0 else start-length,y,length,8,"251727")
		for j in range(0,length-6,7):
			var x = start+j if side<0 else start-j-7
			rect(x,-29,7,58,"42232b")
			rect(x,-28,6,55,"8a5133" if j%3 else "9d6941")
			rect(x,-28,1,54,"ce965a")
			for k in 5:
				rect(x+2+k%3,-24+posmod(k*19+j,40),1,7,"643727")
			for y in [-21,20]:
				rect(x+2,y,2,2,"39262b")
		for y in [-29,27]:
			var x = start if side<0 else start-length+5
			rect(x,y-11,length-5,6,"311e28")
			rect(x,y-11,length-5,2,"d89956")
			for j in range(0,length,27):
				var post = start-side*j
				rect(post-4,y-17,8,23,"351e26")
				rect(post-3,y-16,5,21,"75412d")
				rect(post-4,y-17,8,4,"daa267")
				rect(post-4,y-10,8,3,"444052")
		for j in 7:
			var x = start-side*(length-7)
			draw_line(Vector2(x,-24+8*j),Vector2(x-side*(5+j%3*4),-20+8*j),Color("b87849"),4)
	if world.terrain.restored:
		for j in range(-35,36,7):
			var plank = span/2+j
			if reforming>0:
				var pulse = clampf(1.0-absf((2.4-reforming)*60-(j+35))/32.0,0,1)
				draw_circle(Vector2(plank,0),29,Color(0.52,0.96,0.91,pulse*0.3))
				for k in 5:
					draw_rect(Rect2(plank+k-2,-fmod(k*11+60*t,61)+23,2,3),Color(0.8,1,0.9,pulse))
			rect(plank,-28,7,56,"263849")
			rect(plank,-27,6,54,"507581")
			rect(plank,-26,1,53,"acc9b9")
			for y in [-24,23]:
				rect(plank,y,7,2,"9be9dc")
				draw_circle(Vector2(plank,y),8,Color("65fff21a"))
		for y in range(-32,33,6):
			rect(span+29,y,5,5,"222538")
			rect(span+29,y,2,4,"8fa1ac")
		for y in [-33,27]:
			rect(span+23,y-14,17,23,"222132")
			rect(span+25,y-13,10,21,"515466")
			rect(span+26,y-16,7,4,"efaa59")
	elif focus=="Bridge":
		rect(span/2-35,-24,9,48,"fff6c538")
	if bubble>0 and reforming<=0:
		draw_set_transform(bridge+Vector2(clampf(world.hero.position.x-bridge.x,0,span/2-25),-16))
		rect(-80,-57,119,23,"fff1cd")
		rect(-79,-56,117,21,"201929")
		rect(-29,-34,5,4,"ffeacc")
		draw_string(preload("res://script_font.gd").get_face(),Vector2(-70,-41),"The road is sealed." if world.terrain.restored else "Silk binds the span.",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("fff1cd"))

func draw_fort():
	draw_set_transform(FORT)
	for r in WALLS:
		for j in range(0,int(r.size.y),8):
			for k in range(0,int(r.size.x),16):
				var x = r.position.x+k
				var y = r.position.y+j
				var layers = 3+posmod(x*7+j,3)
				if absf(x)>55 and j==0:
					layers = 7
				for h in layers:
					var a = y-7*h
					rect(x,a,16,8,"1d2132")
					rect(x+1,a,14,6,"545568" if (h+k)%2 else "676878")
					rect(x+1,a,14,1,"9e9e9b")
					var chip = posmod(x+j+7*h,9)
					rect(x+3+chip,a+2,3,1,"434554")
					rect(x+5+chip,a+3,1,2,"363a48")
					if chip<3:
						rect(x+2,a+5,5,2,"485334")
						rect(x+3,a+6,2,4,"53633f")
					if h==layers-1:
						rect(x,a-1,9,3,"687544")
	for x in [-60,52]:
		rect(x,-72,12,25,"722a3d")
		rect(x+5,-68,2,15,"efc969")
		rect(x+2,-64,8,2,"efc969")
	for i in 34:
		var x = (i*53)%143-70
		var y = (i*31)%82-45
		rect(x,y,7,4,"323443")
		rect(x,y,5,2,"7d8190")
	draw_set_transform(BOX)
	rect(-16,-17,32,24,"1d1929")
	rect(-15,-16,30,21,"975135")
	rect(-15,-15,30,3,"da8946")
	rect(-15,-7,30,3,"3c2731")
	for x in [-12,9]:
		rect(x,-16,3,21,"9095a4")
	rect(-3,-8,6,7,"ffbd58")
	rect(-1,-6,2,4,"563034")
	if focus=="Ruins":
		draw_rect(Rect2(-17,-18,34,26),Color("ffe4a9"),false)
