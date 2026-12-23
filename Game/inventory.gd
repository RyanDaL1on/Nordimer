extends Node2D

const GOLD = Color("e8c382")
const INK = Color("090c14")
const TEXT = Color("f7eed7")
const POINTS = [Vector2(240,61),Vector2(240,104),Vector2(204,173),Vector2(191,211),Vector2(157,74),Vector2(323,74),Vector2(403,88),Vector2(403,141),Vector2(403,194)]
const NAMES = ["Helmet","Chest plate","Leggings","Boots","Left","Right","Pocket 1","Pocket 2","Pocket 3"]
var gear
var selected := -1
var hover := -1
var held := false
var cursor := Vector2.ZERO

func reset():
	selected = -1
	hover = -1
	held = false

func point_at(p):
	cursor = p
	hover = -1
	for i in POINTS.size():
		if Rect2(POINTS[i]-Vector2(17,17),Vector2(34,34)).has_point(cursor):
			hover = i

func pointer(event):
	point_at(event.position)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				gear.drop_item(hover)
			reset()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				held = true
				if hover < 0:
					selected = -1
				elif selected < 0 and gear.slots[hover] != "":
					selected = hover
			elif held:
				held = false
				if selected >= 0 and hover >= 0 and selected != hover:
					if gear.transfer(selected,hover):
						selected = -1
				elif hover < 0:
					selected = -1

func label(s,x,y,size=10,color=TEXT):
	var font = preload("res://script_font.gd").get_face()
	size += 4
	var width = font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(font,Vector2(round(x-width/2),y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func badge(p,n):
	if n>1:
		var width = 6+str(n).length()*6
		draw_rect(Rect2(p.x+15-width,p.y+3,width,12),Color("0c0914ed"))
		label(str(n),p.x+15-width/2.0,p.y+13,10,GOLD)

func box(rect,border):
	draw_rect(rect,INK)
	draw_rect(rect,border,false,1)

func figure():
	var grey := Color("444351")
	draw_arc(Vector2(240,136),91,0,TAU,96,Color("494852"))
	draw_rect(Rect2(156,52,168,168),Color("393b48"),false)
	for side in [-1,1]:
		var half := PackedVector2Array()
		for point in [Vector2(0,73),Vector2(8,73),Vector2(10,81),Vector2(29,86),Vector2(51,80),Vector2(80,68),Vector2(84,79),Vector2(57,94),Vector2(30,104),Vector2(20,123),Vector2(22,144),Vector2(37,172),Vector2(51,204),Vector2(61,214),Vector2(43,214),Vector2(24,184),Vector2(0,154)]:
			half.append(Vector2(240+point.x*side,point.y))
		draw_colored_polygon(half,grey)
	draw_circle(Vector2(240,65),15,grey)

func hover_name() -> String:
	if hover>=0:
		var item = gear.slots[hover]
		if item in gear.WEAPONS or item in gear.BRONZE or item in gear.STEEL or item in gear.ARMOR[0]:
			return item+"   Lv. "+str(gear.tier(item))
		return item
	for i in 3:
		if Rect2(28,81+i*39,98,29).has_point(cursor):
			return gear.memory[i]
	return ""

func frame(r):
	draw_rect(r,Color("15141e"))
	draw_rect(r,Color("6d543c"),false)
	draw_rect(r.grow(-4),Color("4b3840"),false)
	for p in [r.position,r.end,Vector2(r.position.x,r.end.y),Vector2(r.end.x,r.position.y)]:
		var dir = (r.get_center()-p).sign()
		for i in 4:
			draw_line(p+Vector2(dir.x*i*3,0),p+Vector2(0,dir.y*(9-i*3)),Color("bc9357"),1)
		draw_circle(p+dir*5,2,Color("842e33"))

func _draw():
	if not gear.opened:
		if gear.notice_time>0:
			frame(Rect2(296,7,177,39))
			gear.icon(self,gear.notice+" scroll",Vector2(313,27))
			label(gear.notice,393,23,11,GOLD)
			label("Ready to cast" if gear.notice in gear.memory else "Added to your tome",393,36,10)
		if gear.cast_help>0:
			box(Rect2(58,234,364,22),GOLD)
			label("Find a scroll." if gear.tome.is_empty() else "Equip a spell at the tome.",240,249,11)
		if gear.casting:
			label("Type   "+"   /   ".join(gear.memory.filter(func(word): return word!="")),240,228,11,GOLD)
			box(Rect2(192,234,96,22),GOLD)
			label(gear.typed+"|",240,249,12)
		return
	draw_rect(Rect2(0,0,480,270),Color("050912dc"))
	frame(Rect2(12,8,456,254))
	draw_rect(Rect2(15,11,450,248),Color("89734f"),false)
	label("INVENTORY",240,32,16,GOLD)
	label("Right-click   Drop     /     E   Eat",240,246,10,GOLD)
	label("SPELLS",77,69,12,GOLD)
	label("POCKETS",403,55,12,GOLD)
	figure()
	for i in 3:
		var y := 96+i*39
		box(Rect2(28,y-15,98,29),Color("76664e"))
		label(str(i+1),39,y+4,10,GOLD)
		label(gear.memory[i] if gear.memory[i] else "-",83,y+4,11,Color("ffae68"))
	for i in POINTS.size():
		var p: Vector2 = POINTS[i]
		var active := i==hover or i==selected
		var border := GOLD if active else Color("85818a")
		if selected>=0 and gear.fits(gear.slots[selected],i):
			border = Color("81dfbc")
		box(Rect2(p-Vector2(16,16),Vector2(32,32)),border)
		var item = gear.slots[i]
		if item != "":
			gear.icon(self,item,p,0.68 if item in gear.WEAPONS else 0.0)
			badge(p,gear.stacks.count(gear.slots,i))
		elif i==1:
			label("Chest",p.x,p.y+3,9)
		elif i==2:
			label("Legs",p.x,p.y+3,9)
		elif i==0:
			label("Helm",p.x,p.y+3,9)
		else:
			label(NAMES[i] if i<6 else str(i-5),p.x,p.y+3,9,Color("b6b6c3"))
	if selected>=0 and held:
		gear.icon(self,gear.slots[selected],cursor)
	elif hover_name()!="":
		var title = hover_name()
		var w = ceili(preload("res://script_font.gd").get_face().get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)+16
		var x = clampi(roundi(cursor.x)+10,4,476-w)
		var y = clampi(roundi(cursor.y)-26,4,244)
		box(Rect2(x,y,w,20),GOLD)
		label(title,x+w/2,y+14,11)
