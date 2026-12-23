extends Node2D

const ID = 10
const HALLS = [Rect2(-29,-101,58,181),Rect2(-120,-189,240,132),Rect2(100,-127,90,25),Rect2(-32,-271,64,109),Rect2(-168,-484,336,248)]
const VEIL = Vector2(0,-214)
var slain := false
var open := false
var spiders := []
var pools := []
var clock := 0.0

func snapshot():
	return {"slain":slain,"open":open,"spiders":spiders.duplicate(true),"pools":pools.duplicate(true)}

func restore(data):
	slain = data.get("slain",false)
	open = data.get("open",false)
	spiders = data.get("spiders",[])
	pools = data.get("pools",[])

func restart():
	pools.clear()
	spiders.clear()
	if not slain:
		for p in [Vector2(-55,-128),Vector2(68,-165),Vector2(0,-359)]:
			var boss = p.y < -300
			spiders.append({"p":p,"boss":boss,"hp":18 if boss else 3,"mode":"rest","time":0.8,"flash":0.0,"aim":p,"turn":0,"frozen":0.0})

func valid(feet):
	if not open and feet.y < -195:
		return false
	for hall in HALLS:
		if hall.has_point(feet):
			return true
	return false

func arriving(s):
	return s.boss and s.turn==0 and s.mode=="rest" and s.time>0

func strike(gear):
	var origin = gear.hero.position
	var web = VEIL-origin
	if web.length()<=gear.reach+6 and absf(gear.heading.angle_to(web))<=gear.spread:
		open = true
	for s in spiders:
		var d = s.p-origin
		if s.mode!="ascend" and not arriving(s) and d.length()<=gear.reach+(12 if s.boss else 3) and (d.is_zero_approx() or absf(gear.heading.angle_to(d))<=gear.spread):
			if gear.weapon=="Frostbrand":
				s.chill = s.get("chill",0)+1
				if s.chill%2==0:
					s.frozen = 0.55 if s.boss else 1.8
			damage(s,gear.damage+int(gear.weapon=="Foil" and d.length()>=38))

func spell(shot):
	if shot[2]=="fireball" and shot[0].distance_to(VEIL)<22 and not open:
		open = true
		return true
	for s in spiders:
		if s.boss and get_parent().hero.position.y > -248:
			continue
		if s.mode!="ascend" and not arriving(s) and s.hp>0 and s.p.distance_to(shot[0])<(21 if s.boss else 12):
			if shot[2]=="ice":
				s.frozen = 1.35
				s.mode = "rest"
				s.time = 0.4
				damage(s,1)
			else:
				for target in spiders:
					if not arriving(target) and target.mode!="ascend" and target.p.distance_to(s.p)<54:
						damage(target,3)
			return true
	return false

func damage(s,amount):
	if s.hp<=0:
		return
	s.hp -= amount
	s.flash = 0.13
	if s.hp<=0:
		s.mode = "death"
		s.time = 0.85
		s.frozen = 0
		if s.boss:
			slain = true
			var gear = get_parent().gear
			gear.loot["Widow mail|veyra"] = Vector2(0,-324)
			gear.queue_redraw()
			pools.clear()

func tick(world,dt):
	clock += dt
	var hero = world.hero.position
	for pool in pools.duplicate():
		pool[1] -= dt
		if pool[1]<=0:
			pools.erase(pool)
		elif pool[0].distance_to(hero)<20:
			world.spear_hit(pool[0].direction_to(hero))
	for s in spiders:
		if absf(s.p.y-hero.y)>180:
			continue
		s.flash = maxf(0,s.flash-dt)
		if s.frozen>0:
			s.frozen -= dt
			continue
		if s.boss and hero.y> -248 and s.mode=="rest" and s.turn==0:
			continue
		s.time -= dt
		if s.mode=="death":
			if s.time<=0:
				s.time = 0
			continue
		if s.boss and hero.y > -248 and s.mode!="ascend":
			continue
		var d = s.p.distance_to(hero)
		var rage = s.boss and s.hp<=9
		match s.mode:
			"rest":
				if s.time<=0:
					s.mode = "hunt"
			"hunt":
				if d<(82 if s.boss else 46) and world.get_viewport_rect().has_point(world.get_canvas_transform()*s.p):
					s.turn += 1
					s.mode = "venom" if rage and s.turn%2==0 else "brace"
					s.time = 0.74 if s.boss else 0.56
					s.aim = hero
					if s.boss and s.turn%4==3 and hero.y< -270:
						s.mode = "ascend"
						s.time = 1.25
				else:
					var q = s.p.move_toward(hero,dt*(58 if rage else 39))
					if valid(q+world.FEET):
						s.p = q
			"ascend":
				if s.time<=0:
					s.p = s.aim
					s.mode = "rest"
					s.time = 1.0
					if hero.distance_to(s.p)<27:
						world.spear_hit(s.p.direction_to(hero))
			"brace","venom":
				if s.time<=0:
					if s.mode=="venom":
						pools.append([s.aim,3.0])
						s.mode = "rest"
						s.time = 0.8
					else:
						s.mode = "bite"
						s.time = 0.33
			"bite":
				var q = s.p.move_toward(s.aim,dt*280)
				if valid(q+world.FEET):
					s.p = q
				if s.p.distance_to(hero)<(23 if s.boss else 13):
					world.spear_hit(s.p.direction_to(hero))
				if s.time<=0 or s.p==s.aim:
					s.mode = "rest"
					s.time = 0.88 if rage else 1.16
	queue_redraw()

func _draw():
	draw_rect(Rect2(-600,-800,1200,1300),Color("0b0c16"))
	for hall in HALLS:
		draw_rect(hall.grow(9),Color("494451"))
		draw_rect(hall.grow(6),Color("242430"))
	for hall in HALLS:
		draw_rect(hall,Color("363446"))
	var rng = RandomNumberGenerator.new()
	rng.seed = 702
	# Flagstones of the buried belfry, worn down to their seams.
	for row in 15:
		for col in 10:
			var p = Vector2(-164+col*32+(row%2)*8,-480+row*16)
			var shade = rng.randf_range(0.0,0.11)
			draw_rect(Rect2(p,Vector2(31,15)),Color(0.07,0.06,0.11,shade))
			draw_rect(Rect2(p+Vector2(2,0),Vector2(rng.randi_range(3,26),1)),Color("726e791f"))
	for i in 48:
		var a = TAU*i/48
		var center = Vector2(0,-358)
		for radius in [81,88]:
			draw_arc(center,radius,a,a+0.125,3,Color("242236"),2)
		draw_line(center+Vector2.RIGHT.rotated(a)*81,center+Vector2.RIGHT.rotated(a)*88,Color("635e6b"))
		if i%6==0:
			var p = center+Vector2.RIGHT.rotated(a)*84
			draw_circle(p,5,Color("252332"))
			draw_circle(p,3,Color("d8b875" if slain else "8a5950"))
	for i in 650:
		var p = Vector2(rng.randi_range(-165,165),rng.randi_range(-480,70))
		for hall in HALLS:
			if hall.has_point(p):
				draw_rect(Rect2(p,Vector2(rng.randi_range(2,10),2)),Color("302f40" if i%3 else "403d4e"))
				break
	for p in [Vector2(-112,-165),Vector2(110,-170),Vector2(-150,-427),Vector2(142,-460),Vector2(150,-298)]:
		for j in 9:
			var ray = Vector2(55*signf(-p.x),0).rotated(signf(-p.x)*j*0.18)
			draw_line(p, p+ray,Color("b2adbf70"))
			for k in [0.3,0.6,0.9]:
				draw_line(p+ray*k,p+ray.rotated(signf(-p.x)*0.18)*k,Color("d2cdde60"))
		draw_circle(p,8,Color("847f91"))
		for y in range(-5,17,3):
			draw_line(p+Vector2(-6,y),p+Vector2(6,y-4),Color("c0bcc6"),2)
	if not open:
		for j in 15:
			draw_line(VEIL+Vector2(j*4-30,-8),VEIL+Vector2(30-j*4,16),Color("d5cee1"))
	for pool in pools:
		draw_circle(pool[0],20,Color("87a8529c"))
		draw_arc(pool[0],20,0,TAU,30,Color("bcc765"))
	for s in spiders:
		if s.mode=="death" and s.time<=0:
			continue
		if s.mode=="brace":
			draw_line(s.p,s.aim,Color("db8b65"),2)
			draw_arc(s.aim,22 if s.boss else 13,0,TAU,26,Color("ff9973"))
		if s.mode=="venom":
			draw_arc(s.aim,20,0,TAU,30,Color("cced74"),2)
		if arriving(s):
			var descent = s.duplicate()
			descent.p = s.p-Vector2(0,s.time*135)
			draw_line(descent.p-Vector2(0,190),descent.p,Color("c8d6ce"),2)
			spider(descent)
			continue
		if s.mode=="ascend":
			# The silken target stays fixed for the entire attack.
			draw_circle(s.aim,27,Color("dbdeee28"))
			for i in 8:
				var ray = Vector2.RIGHT.rotated(i*PI/4)
				draw_line(s.aim+ray*10,s.aim+ray*27,Color("b9bfd3"))
			draw_arc(s.aim,27,0,TAU,32,Color("ece6dc"))
			var pose = s.duplicate()
			pose.p = s.p-Vector2(0,(1.25-s.time)*570) if s.time>0.65 else s.aim-Vector2(0,s.time*640)
			draw_line(pose.p-Vector2(0,230),pose.p,Color("ebede5"),2)
			spider(pose)
			continue
		spider(s)
	if slain:
		draw_string(preload("res://script_font.gd").get_face(),Vector2(-151,-376),"Flute recovered   ·   E at the broken bridge",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("ffdda6"))
		draw_string(preload("res://script_font.gd").get_face(),Vector2(-66,-353),"Stamina capacity +15",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffdda6"))


func spider(s):
	var size = 1.65 if s.boss else 0.7
	var collapse = s.time/0.85 if s.mode=="death" else 1.0
	var ink = Color("100f1a")
	var shell = Color("bbdff4" if s.frozen>0 else "f6c8a1" if s.flash>0 else "353144" if s.boss else "705054")
	var glint = Color("938495" if s.boss else "cf9477")
	var walk = s.mode in ["hunt","bite"]
	draw_set_transform(s.p.round(),0,Vector2(size,size*maxf(0.05,collapse)))
	draw_circle(Vector2(0,4),12,Color("0b0b1880"))
	for side in [-1,1]:
		for j in 4:
			var step = roundf(sin(clock*(15 if walk else 3)+j*3+side)*(3 if walk else 1))
			var knee = Vector2(side*(15-abs(j-2)*2),j*6-15+step)
			var foot = Vector2(side*(20-abs(j-2)*2)*collapse,j*8-12+step)
			for width in [4,2]:
				var c = ink if width==4 else shell
				draw_line(Vector2(0,1),knee,c,width)
				draw_line(knee,foot,c,width)
			draw_rect(Rect2(knee-Vector2.ONE,Vector2(3,2)),glint)
			draw_line(knee+Vector2(0,2),foot,Color("5d4a60"))
			draw_line(foot,foot+Vector2(-side*2,4),ink,1.5)
		draw_line(Vector2(side*4,6),Vector2(side*2,14 if s.mode=="bite" else 11),Color("ecd8b6"),2)
	for y in range(-16,9):
		var w = roundi(sqrt(maxf(0,1-pow((y+6)/11.0,2)))*9) if y<1 else 6
		draw_rect(Rect2(-w-1,y,w*2+2,1),ink)
		draw_rect(Rect2(-w,y,w*2,1),shell)
		draw_rect(Rect2(-w,y,2,1),glint)
		if w>3:
			draw_rect(Rect2(w-3,y,3,1),Color("201b2c"))
		if y in [-14,-13,-6,-5,-2,2,3]:
			draw_rect(Rect2(-w+2,y,2,1),Color("675366"))
	for x in [-4,-2,1,3]:
		draw_rect(Rect2(x,5,2,2),Color("ffb357" if s.mode=="brace" else "cf4842"))
	if s.boss:
		for y in 8:
			var line = ["..####..",".######.","########","#..##..#","#..##..#",".######.","..#..#..","..####.."][y]
			for x in 8:
				if line[x]=="#":
					draw_rect(Rect2(x-4,y-12,1,1),Color("cabeac"))
	draw_set_transform(Vector2.ZERO)
