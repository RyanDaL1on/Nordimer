extends Node2D

const ID = 9
const DOOR = Vector2(0,405)
const LILIES = [Vector2(-458,356),Vector2(1100,354),Vector2(523,512)]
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
	var d = (p-Vector2(330,380))/Vector2(880,200)
	return d.length_squared()<1 and p.distance_to(CAMPS[0])>80 and world.terrain.ground(p+Vector2(0,28))

func clearing(p):
	if within(p):
		return true
	if Rect2(-38,100,110,420).has_point(p) or Rect2(-154,235,226,226).has_point(p):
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
	for i in points.size():
		if i not in found and world.hero.aim_point().distance_to(points[i])<=(12 if stage==1 else 17):
			return i
	return -1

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
		["A fever grips the fen. Bring me three moon lilies.","Far west, far east and southeast by the river.","Aim at the white flowers and press E."],
		["I need ash from all three Tar fires. Aim and press E.","Search southeast of home, northwest of the crypt","and southeast of Candleville."]][i]
	if not ready and found.size()>0:
		var locations = [["Far west","Far east","SE riverbank"],["SE of home","SE of Candleville","NW of crypt"]][i]
		var missing = []
		for j in 3:
			if j not in found:
				missing.append(locations[j])
		lines = ["You still need to visit", "   /   ".join(missing), "Aim at the "+("flowers" if i==0 else "campfire")+" and press E."]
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
	for j in 96:
		var p = Vector2(-448+posmod(j*113,1550),292+posmod(j*71,172))+Vector2(sin(t+j),cos(t*0.7+j))*6
		if not within(p):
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
	for y in range(180,579,4):
		var width = sqrt(1-pow((y-380.0)/201,2))*880+sin(y*0.08)*18
		for x in range(330-int(width),330+int(width),8):
			if not within(Vector2(x,y)) or not within(Vector2(x+9,y+5)):
				continue
			var fade = clampf((width-absf(x-330))/44,0,1)*minf(1,(y-180)/40.0)
			ground.draw_rect(Rect2(x,y,9,5),Color(0.18,0.26,0.18,fade*0.94))
			if rng.randf()<0.22:
				patch(x,y,5,1,"79844a85")
			if rng.randf()<0.025:
				for k in 4:
					var h = rng.randi_range(3,9)
					patch(x+k*2,y-h,1,h,"7b8544" if k%2 else "344126")
					patch(x+k*2-1,y-h,1,2,"a69247")
	for p in LILIES+[Vector2(-324,432),Vector2(-46,515),Vector2(146,372),Vector2(340,406),Vector2(545,302),Vector2(717,426),Vector2(845,274),Vector2(945,464),Vector2(927,360),Vector2(651,243),Vector2(-173,485),Vector2(119,267),Vector2(152,489),Vector2(-192,268)]:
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
	for y in range(137,442,8):
		var x = int(9*sin(y*0.03))+int(46*smoothstep(268,355,y))-int(27*smoothstep(389,414,y))
		patch(x-13,y,27,8,"211b23")
		patch(x-13,y,27,6,"755337")
		patch(x-12,y,25,1,"b38452")
		patch(x-9,y+2,2,2,"372735")
		patch(x+8,y+2,2,2,"372735")
		patch(x-4,y+4,rng.randi_range(3,11),1,"53392d")
