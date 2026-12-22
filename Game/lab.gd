extends Node2D

# Setting name, minimum, maximum, step, default
const PAGES = [
	[["Walk speed",10,250,1,67],["Sprint speed",20,400,1,110],
	["Tired speed",5,150,1,25],["Dash speed",50,600,5,200],
	["Dash time (s)",0.04,0.8,0.01,0.25],["Cooldown (s)",0,2,0.01,0.35]],
	[["Capacity",10,300,5,75],["Sprint cost / s",0,80,1,25],
	["Dash cost",0,100,1,25],["Recovery / s",1,100,1,15],
	["Regen delay (s)",0,3,0.05,1.0],["Recover at %",5,100,1,40]],
	[["Pickup radius",10,100,1,29],["Fireball speed",40,600,5,235],
	["Sword time (s)",0.1,1,0.01,0.32],["Follow speed",1,30,1,9],
	["Dead zone X",0,80,1,27],["Dead zone Y",0,70,1,17]],
	[["Zoom",0.1,2,0.05,1.15]]]
const TABS = ["Move","Energy","World","View"]
const SCENERY = ["Pine","Oak","Log","Crag","Stones","Stump"]
var free_cam := false
var shelf := 0
var moving_prop
var moving_loot := ""
const GOLD = Color("efc681")
const MINT = Color("79e3c3")
const INK = Color("101521")
const SLATE = Color("303b50")
const WHITE = Color("e6edf1")
const LEFT = 322
var world
var gear
var values := {}
var page := 0
var drag := -1
var item := ""
var cursor := Vector2.ZERO
var catalog := []
var serial := 0

func setup(field):
	world = field
	gear = field.gear
	catalog = [gear.SWORD,gear.SCROLL,gear.HELMET,"Tar","Pine","Axe","Saber","Frostbrand","Ice scroll","Oak","Log","Crag","Stones","Stump","Rapier"]+gear.TREASURES.keys()+[gear.BREAD,"Deer",gear.MEAT,gear.BRONZE[0],gear.STEEL[0],"Bone"]+preload("res://activities.gd").GOODS.keys()+[gear.LEGS[0],gear.SILK[0],"Ward scroll","Lantern scroll"]+preload("res://beast.gd").NAMES
	visibility_changed.connect(follow)
	restore()
	hide()

func follow():
	free_cam = false
	world.center = world.hero.position
	world.camera.position = world.center
	world.camera.force_update_scroll()

func restore():
	for group in PAGES:
		for spec in group:
			values[spec[0]] = float(spec[4])
	refill()

func refill():
	world.stamina = world.capacity()
	world.hero.tired = false
	world.recovery = 0
	world.cooldown = 0

func set_value(spec,amount):
	var v := clampf(snappedf(amount,spec[3]),spec[1],spec[2])
	if spec[0] == "Capacity":
		world.stamina *= (v+world.bed_bonus())/world.capacity()
	values[spec[0]] = v

func cancel():
	moving_prop = null
	moving_loot = ""
	drag = -1
	item = ""

func busy():
	return visible and (cursor.x>=LEFT or drag>=0 or item!="")

func slide():
	var spec = PAGES[page][drag]
	set_value(spec,lerpf(spec[1],spec[2],clampf((cursor.x-334)/134,0,1)))

func drop():
	var p: Vector2 = world.get_canvas_transform().affine_inverse()*cursor
	if cursor.x<0 or cursor.x>=LEFT or cursor.y<0 or cursor.y>=270 or p.abs().x>world.bounds.x or p.abs().y>world.bounds.y:
		return
	if not world.can_place(p,item):
		return
	if item in SCENERY:
		if p.distance_to(world.hero.position+Vector2(0,13))<26:
			return
		for dog in world.dogs:
			if p.distance_to(dog.position+Vector2(0,13))<26:
				return
		for tree in world.trees:
			if tree!=moving_prop and p.distance_to(tree.position)<26:
				return
		if moving_prop:
			moving_prop.position = p.round()
			world.reindex()
		else:
			world.plant(p.round(),item)
		return
	if item in preload("res://beast.gd").NAMES:
		preload("res://beast.gd").spawn(world,p.round(),preload("res://beast.gd").NAMES.find(item))
		return
	if item in ["Tar","Deer"]:
		world.spawn_tar(p.round(),item=="Deer")
		return
	if moving_loot!="":
		gear.loot[moving_loot] = p.round()
		return
	serial += 1
	gear.loot[item+"|"+str(serial)] = p.round()
	gear.closest()

func handle(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode==KEY_Q and not gear.casting and not gear.opened:
			visible = not visible
			cursor = get_viewport().get_mouse_position()
			cancel()
			return true
		if visible and (event.physical_keycode==KEY_ESCAPE or event.keycode==KEY_ESCAPE):
			hide()
			cancel()
			return true
		if not free_cam and event.physical_keycode==KEY_I:
			hide()
			cancel()
	if not visible or not event is InputEventMouse:
		return false
	cursor = event.position
	if event is InputEventMouseMotion:
		if drag>=0:
			slide()
		return busy()
	if not event is InputEventMouseButton:
		return false
	if not event.pressed and event.button_index==MOUSE_BUTTON_LEFT and (drag>=0 or item!=""):
		if item!="":
			drop()
		else:
			slide()
		cancel()
		return true
	if free_cam and cursor.x<LEFT and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var target: Vector2 = world.get_canvas_transform().affine_inverse()*cursor
		for id in gear.loot:
			if target.distance_to(gear.loot[id])<12:
				moving_loot = id
				item = id.get_slice("|",0)
				return true
		for tree in world.trees:
			if target.distance_to(tree.position)<14:
				moving_prop = tree
				item = tree.kind
				return true
	if not busy():
		return false
	if not event.pressed:
		return true
	var row := floori((cursor.y-51)/23)
	if event.button_index==MOUSE_BUTTON_RIGHT:
		cancel()
	elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and row>=0 and row<PAGES[page].size():
		var spec = PAGES[page][row]
		set_value(spec,values[spec[0]]+spec[3]*(1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1))
	elif event.button_index==MOUSE_BUTTON_LEFT:
		if cursor.y<25 and cursor.x>449:
			hide()
		elif cursor.y>=28 and cursor.y<49:
			page = clampi(floori((cursor.x-329)/36),0,3)
		elif row>=0 and row<PAGES[page].size():
			drag = row
			slide()
		elif page==3 and cursor.y>=85 and cursor.y<106:
			if free_cam:
				follow()
			else:
				world.hero.moving = false
				world.requested = false
				free_cam = true
		elif cursor.y>=185 and cursor.y<203:
			shelf = (shelf+1)%ceili(catalog.size()/5.0)
		elif cursor.y>=203 and cursor.y<236:
			var slot := shelf*5+clampi(floori((cursor.x-329)/29),0,4)
			if slot<catalog.size():
				item = catalog[slot]
		elif cursor.y>=241 and cursor.y<=264:
			if cursor.x<401:
				refill()
			else:
				restore()
	return true

func _process(_dt):
	if visible:
		queue_redraw()

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func text_at(s,x,y,size,color,align=HORIZONTAL_ALIGNMENT_LEFT,width=-1):
	draw_string(preload("res://script_font.gd").get_face(),Vector2(x,y),s,align,width,size+3,color)

func button(x,y,w,s,active=false):
	rect(x,y,w,18,MINT if active else SLATE)
	text_at(s,x,y+13,10,INK if active else WHITE,HORIZONTAL_ALIGNMENT_CENTER,w)

func preview(kind,p):
	if kind=="Pine":
		rect(p.x-1,p.y,3,9,Color("a06b47"))
		for i in 3:
			var top: Vector2 = p+Vector2(0,-9+i*4)
			var w := 5+i
			draw_colored_polygon(PackedVector2Array([top,top+Vector2(w,8),top+Vector2(-w,8)]),Color("51ab8e"))
	elif kind in SCENERY:
		draw_set_transform(p,0,Vector2.ONE*0.28 if kind=="Oak" else Vector2.ONE*0.48)
		# Use a compact silhouette for the palette.
		rect(-15,-10,30,12,Color("60758a" if kind in ["Stones","Crag"] else "905633"))
		if kind=="Oak":
			draw_circle(Vector2(0,-20),20,Color("639653"))
		draw_set_transform(Vector2.ZERO)
	elif kind=="Deer":
		world.DEER.head(self,p,1)
	elif kind in preload("res://beast.gd").NAMES:
		var species = preload("res://beast.gd")
		world.TAR.pixels(self,species.WOLF if kind=="Grey wolf" else species.LEECH,p-Vector2(13,6))
	elif kind=="Tar":
		world.TAR.pixels(self,world.TAR.HEAD,p-Vector2(7,6))
	else:
		gear.icon(self,kind,p,0.72 if kind in gear.WEAPONS else 0.0)

func _draw():
	rect(LEFT,0,158,270,INK)
	rect(LEFT,0,1,270,GOLD)
	text_at("LAB",330,18,13,GOLD)
	text_at("%d / %d" % [roundi(world.stamina),world.capacity()],363,14,10,MINT)
	rect(363,19,79,3,SLATE)
	rect(363,19,round(79*world.stamina/world.capacity()),3,MINT)
	for i in 4:
		button(329+i*36,29,34,TABS[i],page==i)
	for i in PAGES[page].size():
		var spec = PAGES[page][i]
		var v: float = values[spec[0]]
		var y: int = 62+23*i
		text_at(spec[0],332,y,10,WHITE)
		text_at(str(snappedf(v,0.01)),427,y,10,GOLD,HORIZONTAL_ALIGNMENT_RIGHT,44)
		var length := roundi(134*inverse_lerp(spec[1],spec[2],v))
		rect(334,y+5,134,3,SLATE)
		rect(334,y+5,length,3,MINT)
		rect(331+length,y+3,6,7,GOLD if drag==i else WHITE)
	if page==3:
		button(329,86,142,"Follow Nordimer" if free_cam else "Detach camera",free_cam)
		text_at("WASD to pan" if free_cam else "Following Nordimer",332,121,10,MINT)
	button(329,185,142,"Items   %d / %d    >" % [shelf+1,ceili(catalog.size()/5.0)])
	for i in mini(5,catalog.size()-shelf*5):
		var x: int = 329+29*i
		rect(x,204,27,31,SLATE if item!=catalog[shelf*5+i] else Color("466a71"))
		preview(catalog[shelf*5+i],Vector2(x+13,214))
		text_at(["Sword","Scroll","Helm","Tar","Pine","Axe","Saber","Frost","Ice","Oak","Log","Crag","Rock","Cut","Foil","Ruby","Key","Coin","Vial","Fang","Bread","Deer","Meat","Plate","Boots","Bone","Dace","Eel","Gold","Herb","Iris","Salve","Fish","Stew","Broth","Tonic","Legs","Mail","Ward","Light","Wolf","Leech"][shelf*5+i],x,233,8,WHITE,HORIZONTAL_ALIGNMENT_CENTER,27)
	button(329,242,70,"Refill")
	button(401,242,70,"Defaults")
	if item!="":
		preview(item,cursor)
