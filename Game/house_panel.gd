extends "res://inventory.gd"

const GOODS = ["Mending bench","Kitchenette","Chest"]
const WORK = Rect2(213,73,54,48)
const REST = Rect2(173,142,134,28)
var world
var storage := []
var mode := ""
var source := -1
var elapsed := 0.0
var duration := 5.0

func start(kind):
	reset()
	mode = kind
	storage = world.ruin_chest if kind=="Ruins" else world.chest
	source = -1
	elapsed = 0
	duration = 3.0 if mode in world.upgrades else 5.0
	show()
	queue_redraw()

func slot(i):
	if i<9:
		return Rect2(61+i*40,184,36,36)
	var n = i-9
	return Rect2(146+(n%5)*38,54+int(n/5)*36,34,33)

func item(i):
	return gear.slots[i] if i<9 else storage[i-9]

func put(i,value):
	if i<9:
		gear.slots[i] = value
	else:
		storage[i-9] = value

func drop(a,b):
	if a<0 or item(a)=="" or source>=0:
		return
	if mode in ["Chest","Ruins"] and b>=0:
		if (a<9 and not gear.fits(item(b),a)) or (b<9 and not gear.fits(item(a),b)):
			return
		var old = item(a)
		put(a,item(b))
		put(b,old)
		gear.sync_helmet()
	elif b==-2 and ((mode==GOODS[0] and gear.repaired(item(a))!=item(a)) or (mode==GOODS[1] and item(a)==gear.MEAT)):
		source = a

func tick(dt):
	if source<0:
		return
	elapsed += dt
	if elapsed>=duration:
		put(source,gear.repaired(item(source)) if mode==GOODS[0] else gear.COOKED)
		gear.sync_helmet()
		source = -1
		elapsed = 0
	queue_redraw()

func offer(i):
	return Rect2(102,54+i*38,276,32)

func buy(i):
	var coin = gear.slots.find("Coin",6)
	if coin<0:
		return
	if i==3:
		if world.bed_level<3:
			gear.slots[coin] = ""
			world.bed_level += 1
		return
	if GOODS[i] in world.upgrades:
		return
	gear.slots[coin] = ""
	world.upgrades.append(GOODS[i])
	if i==2:
		storage.append_array(["","","","",""])

func handle_input(event):
	if event is InputEventKey and event.pressed and (event.keycode==KEY_ESCAPE or event.physical_keycode==KEY_ESCAPE):
		hide()
	if not event is InputEventMouse:
		return
	cursor = event.position
	hover = -2 if WORK.has_point(cursor) else -1
	for i in range(9+(storage.size() if mode in ["Chest","Ruins"] else 0)):
		if slot(i).has_point(cursor):
			hover = i
	queue_redraw()
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		if mode=="Bed" and REST.has_point(cursor):
			hide()
			world.sleep_home()
		elif mode=="Furnisher":
			for i in 4:
				if offer(i).has_point(cursor):
					buy(i)
		elif (mode in GOODS or mode=="Ruins") and hover>=0 and item(hover)!="" and source<0:
			selected = hover
	else:
		if selected>=0:
			drop(selected,hover)
		selected = -1

func _draw():
	draw_rect(Rect2(0,0,480,270),Color("050913bc"))
	draw_rect(Rect2(39,16,402,238),Color("201d2b"))
	draw_rect(Rect2(43,20,394,230),GOLD,false)
	label(mode.to_upper(),240,42,15,GOLD)
	if mode=="Bed":
		label("Sleep restores health and stamina.",240,93,12)
		label("All guards and deer return.",240,113)
		label("Maximum stamina   "+str(int(world.capacity())),240,131,10,GOLD)
		box(REST,GOLD)
		label("Sleep",240,160,12)
		return
	if mode=="House book":
		for side in [0,1]:
			draw_rect(Rect2(69+side*172,61,169,163),Color("f1d7a2"))
		var lines = ["After the hunt","Drag raw venison to the","kitchenette. Hover over","the roast and press E.","","Mend a damaged helmet","before setting out again.","Candleville","Follow the torchlit trail.","Look for the table sign","on the first western house.","","Bring coins in your pockets","for household upgrades."]
		for i in lines.size():
			label(lines[i],154+int(i/7)*172,85+(i%7)*19,11,Color("543329"))
		return
	if mode=="Furnisher":
		for i in 4:
			var r = offer(i)
			box(r,GOLD if r.has_point(cursor) else Color("866144"))
			label(("Bed "+str(world.bed_level)+"/3") if i==3 else GOODS[i],161,r.position.y+21)
			label(["3 s repairs","3 s cooking","15 slots","+15 stamina"][i],269,r.position.y+21)
			var owned = world.bed_level==3 if i==3 else GOODS[i] in world.upgrades
			label("Owned" if owned else "1 coin",346,r.position.y+21,10,GOLD)
		label("Pocket coins   "+str(gear.slots.count("Coin")),240,221,12)
		return
	if mode not in ["Chest","Ruins"]:
		label("Drag worn armor here" if mode==GOODS[0] else "Drag raw venison here",240,62)
		box(WORK,Color("a8cfdf") if mode==GOODS[0] else Color("f49c58"))
		if source>=0:
			gear.icon(self,item(source),WORK.get_center())
		else:
			gear.icon(self,gear.BROKEN if mode==GOODS[0] else gear.MEAT,WORK.get_center())
		box(Rect2(147,131,186,8),GOLD)
		draw_rect(Rect2(149,133,182*elapsed/duration,4),Color("8cd5af"))
		label(str(int(duration))+" s",240,157)
	for i in range(9+(storage.size() if mode in ["Chest","Ruins"] else 0)):
		var r = slot(i)
		box(r,GOLD if i==hover else Color("817484"))
		if item(i)!="" and i!=source and i!=selected:
			gear.icon(self,item(i),r.get_center())
		if i<9:
			label(["Helm","Chest","Legs","Boots","Left","Right","Bag 1","Bag 2","Bag 3"][i],r.get_center().x,234,9)
	if selected>=0:
		gear.icon(self,item(selected),cursor)
	elif hover>=0:
		label(item(hover),240,177,10,GOLD)
