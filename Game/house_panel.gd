extends "res://inventory.gd"

const GOODS = ["Mending bench","Kitchenette","Chest"]
const WORK = Rect2(213,73,54,48)
const REST = Rect2(173,142,134,28)
var world
var spell := ""
var storage := []
var storage_id := 1
var mode := ""
var source := -1
var elapsed := 0.0
var duration := 5.0

func start(kind):
	reset()
	gear.notice_time = 0
	mode = kind
	spell = ""
	if kind!="House book":
		storage_id = 2 if kind=="Ruins" else 1
		storage = world.ruin_chest if kind=="Ruins" else world.chest
		if kind in world.sites.posts.NAMES:
			var post = world.sites.posts.NAMES.find(kind)
			storage_id = 3+post
			storage = world.sites.posts.caches[post]
			mode = "Chest"
	source = -1
	elapsed = 0
	duration = 3.0 if mode=="Kitchenette" and mode in world.upgrades else 5.0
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
		var bag = storage_id
		gear.stacks.move(gear.slots if a<9 else storage,a if a<9 else a-9,0 if a<9 else bag,
			gear.slots if b<9 else storage,b if b<9 else b-9,0 if b<9 else bag)
		gear.sync_helmet()
	elif b==-2 and ((mode==GOODS[0] and gear.repaired(item(a))!=item(a) and gear.tier(item(a))<=bench_level()) or (mode==GOODS[1] and item(a)==gear.MEAT)):
		source = a

func tick(dt):
	if source<0:
		return
	elapsed += dt
	if elapsed>=duration:
		if mode==GOODS[0]:
			put(source,gear.repaired(item(source)))
		elif not gear.stacks.exchange(gear.slots,[source],gear.COOKED):
			world.activities.tell("Pockets full")
		gear.sync_helmet()
		source = -1
		elapsed = 0
	queue_redraw()

func offer(i):
	return Rect2(102,54+i*38,276,32)

func bench_level():
	return 1+world.upgrades.count(GOODS[0])

func buy(i):
	var coin = gear.slots.find("Coin",6)
	if coin<0:
		return
	if i==3:
		if world.bed_level<3:
			gear.stacks.take(gear.slots,coin)
			world.bed_level += 1
		return
	if (i==0 and bench_level()>=3) or (i!=0 and GOODS[i] in world.upgrades):
		return
	gear.stacks.take(gear.slots,coin)
	world.upgrades.append(GOODS[i])
	if i==2:
		storage.append_array(["","","","",""])

func page_row(i,right=false):
	return Rect2(252 if right else 83,90+i*32,145,28)

func read_book():
	for i in gear.tome.size():
		if page_row(i).has_point(cursor):
			spell = gear.tome.keys()[i]
			if gear.tome[spell]==0:
				gear.tome[spell] = 1
				var free = gear.memory.find("")
				if free>=0 and not gear.memory.has(spell):
					gear.memory[free] = spell
			return
	for i in 3:
		if page_row(i,true).has_point(cursor):
			if spell!="":
				var old = gear.memory.find(spell)
				if old>=0:
					gear.memory[old] = gear.memory[i]
			gear.memory[i] = spell
			spell = ""

func draw_book():
	label("SPELL TOME",240,42,15,GOLD)
	for side in [0,1]:
		var page = Rect2(70+170*side,57,169,164)
		draw_rect(page,Color("a08057"))
		draw_rect(page.grow(-3),Color("e0c495"))
		draw_rect(page.grow(-7),Color("83603e"),false)
		for y in range(67,211,4):
			draw_line(Vector2(page.position.x+10,y),Vector2(page.end.x-10,y),Color("8b4f2511"))
		for x in [page.position.x+12,page.end.x-12]:
			for y in [70,208]:
				draw_circle(Vector2(x,y),2,Color("733421"))
		label(["SPELLS","MEMORY"][side],page.get_center().x,83,12,INK)
	if gear.tome.is_empty():
		label("Find a scroll",155,125,11,INK)
	for i in gear.tome.size():
		var name = gear.tome.keys()[i]
		var r = page_row(i)
		box(r,GOLD if spell==name or r.has_point(cursor) else INK)
		gear.icon(self,name+" scroll",r.position+Vector2(13,15))
		label(name,r.position.x+56,r.position.y+18,11)
		label("Learn" if gear.tome[name]==0 else "Lv. 1",r.position.x+116,r.position.y+18,10,GOLD)
	for i in 3:
		var r = page_row(i,true)
		box(r,GOLD if r.has_point(cursor) else INK)
		label(str(i+1),r.position.x+14,r.position.y+18,11,GOLD)
		label(gear.memory[i] if gear.memory[i] else "Empty",r.position.x+78,r.position.y+18,11)
	label("Choose a slot for "+spell if spell else "Select a spell to learn or equip. Click a filled slot to clear it.",240,237,10)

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
		if mode=="Morwen" and world.fen.BUTTON.has_point(cursor):
			world.fen.talk()
			hide()
		elif mode=="House book":
			read_book()
		elif mode=="Bed" and REST.has_point(cursor):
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
	frame(Rect2(39,16,402,238))
	draw_rect(Rect2(43,20,394,230),GOLD,false)
	if mode=="Morwen":
		world.fen.dialogue(self)
		return
	if mode=="House book":
		draw_book()
		return
	label((world.sites.posts.NAMES[storage_id-3] if mode=="Chest" and storage_id>=3 else mode).to_upper()+("   Lv. "+str(bench_level()) if mode==GOODS[0] else ""),240,42,15,GOLD)
	if mode=="Bed":
		label("Sleep restores health and stamina.",240,93,12)
		label("All guards and deer return.",240,113)
		label("Maximum stamina   "+str(int(world.capacity())),240,131,10,GOLD)
		box(REST,GOLD)
		label("Sleep",240,160,12)
		return
	if mode=="Furnisher":
		for i in 4:
			var r = offer(i)
			box(r,GOLD if r.has_point(cursor) else Color("866144"))
			label(("Bed "+str(world.bed_level)+"/3") if i==3 else GOODS[i],161,r.position.y+21)
			label(["Lv. "+str(mini(3,bench_level()+1)),"3 s cooking","15 slots","+15 stamina"][i],269,r.position.y+21)
			var owned = world.bed_level==3 if i==3 else (bench_level()>=3 if i==0 else GOODS[i] in world.upgrades)
			label("Owned" if owned else "1 coin",346,r.position.y+21,10,GOLD)
		label("Pocket coins   "+str(gear.slots.count("Coin")+gear.stacks.extra[0].get("Coin",0)),240,221,12)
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
			badge(r.get_center(),gear.stacks.count(gear.slots,i) if i<9 else gear.stacks.count(storage,i-9,storage_id))
		if i<9:
			label(["Helm","Chest","Legs","Boots","Left","Right","Bag 1","Bag 2","Bag 3"][i],r.get_center().x,234,9)
	if selected>=0:
		gear.icon(self,item(selected),cursor)
	elif hover>=0:
		label(item(hover)+("   Lv. "+str(gear.tier(item(hover))) if mode==GOODS[0] and item(hover)!="" else ""),240,177,10,GOLD)

func label(s,x,y,size=10,color=TEXT):
	if mode!="Morwen":
		super.label(s,x,y,size,color)
		return
	var font = preload("res://script_font.gd").get_face()
	var pt = size+5
	while font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x>372:
		pt -= 1
	draw_string(font,Vector2(50,y),s,HORIZONTAL_ALIGNMENT_CENTER,380,pt,color)
