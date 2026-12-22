extends Node2D

const ID = 9
const DOOR = Vector2(-240,1190)
const LILIES = [Vector2(-1510,1150),Vector2(1670,1150),Vector2(552,1630)]
const CAMPS = preload("res://landmarks.gd").CAMPS
const TASKS = [LILIES,CAMPS]
const GIFTS = ["Foil","Axe"]
const WITCH = Rect2(-15,-44,30,47)
const BUTTON = Rect2(124,190,232,30)
var stage := 0
var found := []
var world
var t := 0.0
var ground := Node2D.new()
var feedback := Node2D.new()
var fade := 0.0

func _ready():
	add_child(feedback)
	feedback.z_index = 3900
	feedback.draw.connect(progress)
	add_child(ground)
	ground.draw.connect(paint)
	move_child(ground,0)
	ground.show_behind_parent = true

func within(p):
	if p.y<160 or p.y>2250 or p.x<world.terrain.west(p.y) or p.x>world.terrain.south_origin+1150:
		return false
	var edge = 175+absf(p.x)*0.36+sin(p.x*0.006)*52+sin(p.x*0.012)*21
	return p.y>=minf(edge,1100) and p.distance_to(CAMPS[0])>85 and p.y<world.terrain.southern_bank(p.x)-8

func clearing(p):
	if p.y>=1080 or Rect2(-35,100,110,320).has_point(p):
		return true
	if within(p):
		return true
	if p.distance_to(DOOR)<145:
		return true
	for flower in LILIES:
		if p.distance_to(flower)<80:
			return true
	return false

func migrate(state,generated):
	var kept = []
	for entry in state.get("trees",[]):
		var p = entry[0] if entry is Array else entry
		if clearing(p):
			if generated.has(p):
				continue
			p.y = 144
			p.x = clampf(p.x,-520,1180)
			if absf(p.x)<85:
				p.x = 110
			entry = [p,entry[1]] if entry is Array else p
		kept.append(entry)
	state.trees = kept
	for key in state.loot:
		if world.terrain.blocked(state.loot[key]+world.FEET) and state.loot[key].distance_to(DOOR)<150:
			state.loot[key] = DOOR+Vector2(28,0)
	for dog in state.dogs:
		if dog[0].distance_to(DOOR)<150 and world.terrain.blocked(dog[0]+world.FEET):
			dog[0] = DOOR+Vector2(55,0)

func target():
	if stage not in [1,3]:
		return -1
	var points = TASKS[stage>>1]
	var best = -1
	var radius = world.tuning["Pickup radius"]
	for i in points.size():
		var d = world.hero.position.distance_to(points[i])
		if i not in found and d<=radius:
			best = i
			radius = d
	return best

func collect():
	var i = target()
	if i<0:
		return false
	feedback.position = TASKS[stage>>1][i]-Vector2(0,27)
	fade = 1.6
	found.append(i)
	return true

func progress():
	if fade<=0:
		return
	for i in 3:
		var p = Vector2((i-1)*9,roundi(fade*6)-10)
		feedback.draw_circle(p,4,Color("171521"))
		feedback.draw_circle(p,2.5,Color("ffe699" if i<found.size() else "5b5464"))

func talk():
	if stage>=4:
		return
	if stage%2==0:
		stage += 1
	elif found.size()==3:
		var slot = world.gear.slots.find("",6)
		if slot<0:
			return
		world.gear.slots[slot] = GIFTS[stage>>1]
		found.clear()
		stage += 1

func dialogue(ui):
	ui.label("MORWEN   /   THE FEN WITCH",240,46,14,ui.GOLD)
	if stage>=4:
		ui.label("The fever has broken. Hear the frogs again?",240,112,12)
		ui.label("Keep the blades, hunter. Our bargain is done.",240,139,11)
		return
	var i = stage>>1
	var ready = found.size()==3
	ui.label(["Pale as the moon","Ashes of the hunt"][i],240,74,13)
	var lines = [
		["A fever grips the fen. Bring me three moon lilies.","Far west, far east and southeast by the river.","Press E near each white flower."],
		["I need ash from all three Tar fires. Press E nearby.","Search southeast of home, northwest of the crypt","and southeast of Candleville."]][i]
	if not ready and found.size()>0:
		var locations = [["Far west","Far east","SE riverbank"],["SE of home","SE of Candleville","NW of crypt"]][i]
		var missing = []
		for j in 3:
			if j not in found:
				missing.append(locations[j])
		lines = ["You still need to visit", "   /   ".join(missing), "Press E near the "+("flowers" if i==0 else "campfire")+"."]
	if ready:
		lines = [["Three petals for three nights of fever.","Take my foil. I have one more favor to ask.",""],["Still warm. This will seal the cure.","The axe is yours, as promised.",""]][i]
	for j in 3:
		ui.label(lines[j],240,98+j*17,11)
	ui.label("Reward   "+GIFTS[i]+"     /     "+str(found.size())+" of 3",240,165,11,ui.GOLD)
	var action = "Accept quest" if stage%2==0 else "Continue searching"
	if ready:
		action = "Claim "+GIFTS[i] if world.gear.slots.find("",6)>=0 else "Free a pocket first"
	ui.box(BUTTON,ui.GOLD if BUTTON.has_point(ui.cursor) else Color("987754"))
	ui.label(action,240,209,12)

func _process(dt):
	if fade>0:
		fade = maxf(0,fade-dt)
		feedback.queue_redraw()
	if visible:
		t += dt
		queue_redraw()

func _draw():
	for p in LILIES:
		if not world.active_at(p):
			continue
		if stage>1 or LILIES.find(p) in found:
			continue
		draw_set_transform(p)
		for j in 3:
			draw_circle(Vector2.ZERO,20-j*5,Color("a0ffdc16"))
		draw_rect(Rect2(-10,1,21,6),Color("285242"))
		draw_rect(Rect2(-7,1,16,2),Color("86bc72"))
		for j in 5:
			draw_rect(Rect2(Vector2(-2,-2)+Vector2.RIGHT.rotated(j*TAU/5)*4,Vector2(4,5)),Color("ecfff3"))
		draw_rect(Rect2(-2,-1,4,3),Color("ffc256"))
	draw_set_transform(Vector2.ZERO)
	var focus = target()
	if focus>=0:
		draw_arc(TASKS[stage>>1][focus],12 if stage==1 else 17,0,TAU,24,Color("ffe598b0"),1)
	for j in 420:
		var p = Vector2(-2000+posmod(j*113,4000),260+posmod(j*71,1550))+Vector2(sin(t+j),cos(t*0.7+j))*6
		if not world.active_at(p) or not within(p):
			continue
		draw_circle(p,5,Color("b9ff7914"))
		draw_rect(Rect2(p.round(),Vector2(2,2)),Color(0.8,1,0.5,0.5+0.42*sin(t*2+j)))

func patch(x,y,w,h,c):
	if y>175 and (not within(Vector2(x,y)) or not within(Vector2(x+w,y+h))):
		return
	ground.draw_rect(Rect2(x,y,w,h),Color(c))

func paint():
	var rng = RandomNumberGenerator.new()
	rng.seed = 229
	for y in range(160,2250,14):
		for x in range(-3230,3970,22):
			if not within(Vector2(x,y)):
				continue
			var depth = minf(15,minf(world.terrain.southern_bank(x),world.terrain.southern_bank(x+23))-y-7)
			if depth<=0:
				continue
			var fade = rng.randf_range(0.73,0.95)
			ground.draw_rect(Rect2(x,y,23,depth),Color(0.18,0.26,0.18,fade*0.94))
			if rng.randf()<0.22:
				patch(x,y,5,1,"79844a85")
			if rng.randf()<0.17:
				for k in 4:
					var h = rng.randi_range(3,9)
					patch(x+k*2,y-h,1,h,"7b8544" if k%2 else "344126")
					patch(x+k*2-1,y-h,1,2,"a69247")
	var pools = LILIES+[Vector2(-324,432),Vector2(-46,515),Vector2(146,372),Vector2(340,406),Vector2(545,302),Vector2(717,426),Vector2(845,274),Vector2(945,464),Vector2(927,360),Vector2(651,243),Vector2(-173,485),Vector2(119,267),Vector2(152,489),Vector2(-192,268)]
	for row in range(470,2220,167):
		for col in range(-3000,3770,225):
			if rng.randf()<0.24:
				continue
			var p = Vector2(col+rng.randi_range(-72,72),row+rng.randi_range(-54,54))
			if within(p) and p.y>600 and p.distance_to(DOOR)>220 and not LILIES.any(func(l):return p.distance_to(l)<140):
				pools.append(p)
	for p in pools:
		for y in range(-36,37,2):
			var w = int(sqrt(1-pow(y/37.0,2))*57+sin(y*0.22+p.x)*6)
			for j in 3:
				patch(p.x-w+j*3,p.y+y,2*w-j*6,2,["696936","283329","174545"][j])
			patch(p.x+rng.randi_range(-w+6,w-6),p.y+y,rng.randi_range(4,16),1,"54857099")
		for j in 19:
			var q = p+Vector2(56,0).rotated(j*2.4)*Vector2(1,0.61)
			for k in 3:
				var h = rng.randi_range(4,15)
				patch(q.x+k*3,q.y-h,2,h,"93934e" if k==0 else "536438")
				if h>=13:
					patch(q.x+k*3,q.y-h,3,6,"ac6139")
		for j in 13:
			var q = p+Vector2(rng.randi_range(-38,38),rng.randi_range(-22,22))
			patch(q.x,q.y,9,4,"467342")
			patch(q.x+2,q.y-1,5,2,"88a44e")
	# Broken sleepers trace a winding marsh crossing, with gaps between runs.
	var trail = Curve2D.new()
	for p in [Vector2(40,355),Vector2(-79,505),Vector2(4,673),Vector2(-174,844),Vector2(-117,1002),DOOR+Vector2(25,5)]:
		trail.add_point(p,Vector2(0,-50),Vector2(0,50))
	var d = 0.0
	while d<trail.get_baked_length():
		var pose = trail.sample_baked_with_rotation(d)
		var length = rng.randi_range(12,22)
		ground.draw_set_transform(pose.origin.round()+pose.y*rng.randi_range(-3,3),pose.get_rotation()-PI/2+rng.randf_range(-0.23,0.23))
		ground.draw_rect(Rect2(-length/2,-2,length,6),Color("1d2221"))
		ground.draw_rect(Rect2(-length/2,-2,length,4),Color("695038" if rng.randf()<0.5 else "564332"))
		ground.draw_rect(Rect2(-length/2,-2,length-2,1),Color("927450"))
		ground.draw_rect(Rect2(-4,0,1,1),Color("25242a"))
		ground.draw_rect(Rect2(3,0,1,1),Color("25242a"))
		d += rng.randf_range(9,16) if rng.randf()<0.74 else rng.randf_range(25,44)
	ground.draw_set_transform(Vector2.ZERO)
