extends Node2D

const GOLD = Color("e8c382")
const INK = Color("090c14")
const TEXT = Color("f7eed7")
const POINTS = [Vector2(240,61),Vector2(240,104),Vector2(240,155),Vector2(191,211),Vector2(157,74),Vector2(323,74),Vector2(403,88),Vector2(403,141),Vector2(403,194)]
const NAMES = ["Helmet","Chest plate","Leggings","Boots","Hand","Hand","Pocket 1","Pocket 2","Pocket 3"]
var gear
var selected := -1
var hover := -1
var held := false
var cursor := Vector2.ZERO
var hint := ""

func reset():
	selected = -1
	hover = -1
	held = false
	hint = ""

func pointer(event):
	cursor = event.position
	hover = -1
	for i in POINTS.size():
		if Rect2(POINTS[i]-Vector2(17,17),Vector2(34,34)).has_point(cursor):
			hover = i
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			reset()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				hint = ""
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
					else:
						hint = "That item does not fit here"
				elif hover < 0:
					selected = -1

func label(s,x,y,size=10,color=TEXT):
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(font,Vector2(round(x-width/2),y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func box(rect,border):
	draw_rect(rect,INK)
	draw_rect(rect,border,false,1)

func figure():
	var grey := Color("656975")
	draw_arc(Vector2(240,136),91,0,TAU,96,Color("494852"))
	draw_rect(Rect2(156,52,168,168),Color("393b48"),false)
	for side in [-1,1]:
		var half := PackedVector2Array()
		for point in [Vector2(0,73),Vector2(8,73),Vector2(10,81),Vector2(29,86),Vector2(51,80),Vector2(80,68),Vector2(84,79),Vector2(57,94),Vector2(30,104),Vector2(20,123),Vector2(22,144),Vector2(37,172),Vector2(51,204),Vector2(61,214),Vector2(43,214),Vector2(24,184),Vector2(0,154)]:
			half.append(Vector2(240+point.x*side,point.y))
		draw_colored_polygon(half,grey)
	draw_circle(Vector2(240,65),15,grey)

func _draw():
	if not gear.opened:
		var line := ""
		if gear.casting:
			line = "Fizzle!   Try again" if gear.smoke>0 else "Cast   /   "+gear.typed+"|       Esc   Cancel"
		elif gear.near != "":
			line = "[E]   Pick up "+gear.near
		elif gear.timer>0:
			line = gear.message
		if line != "":
			box(Rect2(119,231,242,27),GOLD)
			label(line,240,249,12)
		return
	draw_rect(Rect2(0,0,480,270),Color("050912dc"))
	draw_rect(Rect2(12,8,456,254),Color("191d2a"))
	draw_rect(Rect2(15,11,450,248),Color("89734f"),false)
	label("INVENTORY",240,32,16,GOLD)
	label("I   /   Close",420,30,10)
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
			gear.icon(self,item,p,0.68 if item==gear.SWORD else 0.0)
		elif i==1:
			label("Chest",p.x,p.y+3,9)
		elif i==2:
			label("Legs",p.x,p.y+3,9)
		elif i==0:
			label("Helm",p.x,p.y+3,9)
		else:
			label(NAMES[i] if i<6 else str(i-5),p.x,p.y+3,9,Color("b6b6c3"))
	var note := "Drag an item or click it and choose a slot"
	if hover>=0:
		note = NAMES[hover] if gear.slots[hover]=="" else gear.slots[hover]
	if selected>=0:
		note = gear.slots[selected]+"   /   Choose a highlighted slot"
		if held:
			gear.icon(self,gear.slots[selected],cursor)
	label(hint if hint else note,240,249,11,GOLD)
