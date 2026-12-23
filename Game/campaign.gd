extends "res://meadow.gd"

const VALLEY = preload("res://valley.gd")
const DOOR = VALLEY.DOOR
const FEET = Vector2(0,13)
const CRYPT = preload("res://crypt.gd")
const WATCH = preload("res://watchman.gd")
const MOUNTAIN = Rect2(CRYPT.GATE-Vector2(94,119),Vector2(188,122))
var generated_pines := {}
const ARCHER = preload("res://archer.gd")
const VAULT = preload("res://vault.gd")
var vault := VAULT.new()
var sites := preload("res://landmarks.gd").new()
var parish := preload("res://parish.gd").new()
var wilds := preload("res://wilds.gd").new()
var trails := preload("res://wayfarers.gd").new()
var second_gate := preload("res://skull_gate.gd").new()
var ruin_chest := ["Steel-toed boots","Coin","Coin","Chalice","","","","","",""]
var arrows := []
var relics := preload("res://reliquaries.gd").new()
var crypt := CRYPT.new()
var gate := preload("res://skull_gate.gd").new()
var terrain := VALLEY.new()
var home := preload("res://cottage.gd").new()
var inside := false
var other_room := {}
var room_id := 0
var rooms := {}
var chest := ["Coin","Coin","Coin","","","","","","",""]
var upgrades := []
var bed_level := 0
var brood := preload("res://brood.gd").new()
var hollow := preload("res://hollow.gd").new()

func capacity() -> float:
	return super.capacity() + (15 if brood.slain else 0) + (10 if wilds.state[0]==3 else 0)

func bed_bonus() -> int:
	return bed_level*15

func reset_crypt():
	if rooms.has(VAULT.ID):
		rooms[VAULT.ID].dogs = vault_guards()
	if rooms.has(CRYPT.ID):
		rooms[CRYPT.ID].dogs = fresh_guards()

func add_crypt_coins(state):
	if state.get("bed_coins",false):
		return
	for i in 3:
		state.loot["Coin|crypt"+str(i)] = [Vector2(-166,-216),Vector2(166,-216),Vector2(0,-475)][i]
	state.bed_coins = true

var panel := preload("res://house_panel.gd").new()
var decor := preload("res://furnishings.gd").new()
var night := preload("res://night.gd").new()
var collapse := 0.0
const BED = Rect2(-104,-45,34,51)
const WAKE = Vector2(-53,-19)

func respawn():
	gear.lantern = 0
	var retry = room_id==brood.ID and not brood.slain
	if inside and room_id!=0:
		change_room(false)
	if not inside:
		change_room(true)
	reset_crypt()
	home.opened = true
	health = 2
	collapse = 0
	hurt = 1.5
	hit_flash = 0
	hero.position = WAKE
	if retry:
		change_room(false)
		hero.position = VALLEY.CAVE
	hero.injured = false
	hero.rotation = 0
	hero.modulate = Color.WHITE
	hero.moving = false
	hero.dash = 0
	hero.punch = 0
	requested = false
	gear.swing = 0
	gear.casting = false
	gear.shots.clear()
	gear.puffs.clear()
	lab.refill()
	hero.queue_redraw()

func _physics_process(dt):
	if trails.book or not activities.choices.is_empty():
		return
	if panel.visible:
		panel.tick(dt)
		return
	if health>0:
		super._physics_process(dt)
		if not gear.opened and not lab.free_cam and health>0:
			if room_id==VAULT.ID:
				vault.tick(self,dt)
			if room_id==brood.ID:
				brood.tick(self,dt)
			ambush.check(self)
			tick_arrows(dt)
		return
	collapse += dt
	hero.moving = false
	hero.rotation = smoothstep(0,0.38,collapse)*PI/2
	hero.modulate = Color(1,0.65,0.65,1-smoothstep(0.4,0.85,collapse))
	if collapse>=0.88:
		respawn()
var initial_trees := 0

func tick_arrows(dt):
	for arrow in arrows.duplicate():
		arrow[0] += arrow[1]*dt*155
		arrow[2] -= dt
		if arrow[2]<=0 or not valid(arrow[0]) or not get_viewport_rect().has_point(get_canvas_transform()*arrow[0]):
			arrows.erase(arrow)
		elif arrow[0].distance_to(hero.position)<9:
			spear_hit(arrow[1])
			arrows.erase(arrow)
	projectiles.queue_redraw()

var projectiles := Node2D.new()
func draw_arrows():
	for arrow in arrows:
		var p = arrow[0]
		var axis = arrow[1]
		TAR.arrow_art(projectiles,p,axis)

func _draw():
	pass

var market := preload("res://market.gd").new()
var village := []
const FEN = preload("res://fen.gd")
var fen := FEN.new()
var activities := preload("res://activities.gd").new()
var hut := preload("res://cottage.gd").new()

func can_place_projectile(p: Vector2) -> bool:
	return valid(p)

# Keep collision and save records in spatial cells. Only nearby props own CanvasItems.
class Prop:
	var position: Vector2
	var kind: String
	var variant: int

var live_props := {}

func plant(p,kind="Pine"):
	var prop = Prop.new()
	prop.position = p
	prop.kind = kind
	prop.variant = trees.size()
	trees.append(prop)
	index_tree(prop)

func stream_props():
	var extent = Vector2(480,270)/1.15
	for prop in live_props.keys():
		if not active_at(prop.position):
			live_props[prop].free()
			live_props.erase(prop)
	for prop in nearby(hero.position-extent,hero.position+extent):
		if not active_at(prop.position):
			continue
		if live_props.has(prop):
			live_props[prop].position = prop.position
			continue
		var tree = PINE.new()
		tree.world = self
		tree.position = prop.position
		tree.kind = prop.kind
		tree.variant = prop.variant
		tree.height = 65+(prop.variant*17)%26
		live_props[prop] = tree
		add_child(tree)

var ambush := preload("res://frost_ambush.gd").new()

func grove():
	mortal = true
	other_room = {"loot":{gear.BREAD:Vector2(-42,18)}}
	bounds = Vector2(4500,5600)

	gear.loot.clear()
	add_child(terrain)
	fen.world = self
	add_child(fen)
	add_child(activities)
	hut.position = FEN.DOOR
	hut.scale = Vector2.ONE*0.76
	hut.style = 2
	hut.shop = 5
	add_child(hut)
	add_child(projectiles)
	projectiles.z_index = 3800
	projectiles.draw.connect(draw_arrows)
	sites.setup(self)
	add_child(sites)
	add_child(vault)
	vault.hide()
	second_gate.variant = true
	second_gate.position = VAULT.GATE
	second_gate.z_index = 2500+roundi(VAULT.GATE.y*0.44)
	add_child(second_gate)
	add_child(crypt)
	crypt.hide()
	gate.position = CRYPT.GATE
	gate.z_index = 2500+roundi(CRYPT.GATE.y*0.44)
	add_child(gate)
	add_child(home)
	home.position = DOOR
	home.z_index = 2515+roundi(DOOR.y*0.44)
	for i in 6:
		var house := preload("res://cottage.gd").new()
		house.position = terrain.buildings[i+1]
		house.plot = i+1
		if i==1:
			house.scale.x = -1
		house.z_index = 2515+roundi(house.position.y*0.44)
		house.style = [2,1,3,0,1,2][i]
		house.shop = [3,1,2,0,0,4][i]
		village.append(house)
		add_child(house)
	market.setup(VALLEY.TOWN)
	terrain.add_child(market)
	add_child(preload("res://interaction_light.gd").new())
	add_child(relics)
	relics.hide()
	var rng := RandomNumberGenerator.new()
	rng.seed = 748
	add_child(brood)
	brood.hide()
	hollow.position = VALLEY.CAVE
	terrain.add_child(hollow)
	for row in 116:
		for col in 113:
			var p := Vector2(-3200+col*64,-5190+row*64)+Vector2(rng.randi_range(-10,10),rng.randi_range(-9,9))
			if terrain.cliff_canopy(p) or not terrain.ground(p) or Rect2(-224,-115,312,242).has_point(p):
				continue
			if Rect2(1080,-2530,1780,1770).has_point(p) or p.distance_to(VALLEY.CAVE)<280:
				continue
			var dense := p.x<1100 or p.y< -2600 or p.distance_to(DOOR)<360
			if rng.randf()>(0.69 if dense else 0.31):
				continue
			if terrain.road.get_closest_point(p).distance_to(p)<47:
				continue
			if terrain.road.get_closest_point(p-Vector2(0,42)).distance_to(p-Vector2(0,42))<34:
				continue
			generated_pines[p] = true
			if not clearing(p) and not preload("res://pilgrim.gd").crosses(p):
				plant(p,woodland(p))
	for pair in [[Vector2(74,-42),"Oak"],[Vector2(-55,86),"Log"],[Vector2(86,62),"Crag"],[Vector2(-186,64),"Oak"],[Vector2(-209,-77),"Stump"],[Vector2(25,-94),"Stones"]]:
		plant(pair[0],pair[1])
	ambush.plant_cover(self)
	decor.world = self
	add_child(decor)
	decor.hide()
	var ui := CanvasLayer.new()
	ui.layer = 3
	add_child(ui)
	panel.world = self
	panel.gear = gear
	ui.add_child(panel)
	add_child(wilds)
	add_child(trails)
	trails.setup(self,ui)
	panel.hide()
	night.world = self
	add_child(night)
	add_child(night.tint)
	night.lamp(FEN.DOOR+Vector2(-52,5),86).color = Color("8affba")
	for room in [crypt,vault]:
		var stone = preload("res://stonework.gd").new()
		room.add_child(stone)
		stone.setup(self,room)
	for camp in sites.CAMPS+sites.posts.BASES+sites.posts.FIRES:
		night.lamp(camp,84)
	initial_trees = trees.size()
	gear.stacks.normalize(chest,1)
	gear.stacks.normalize(ruin_chest,2)
	for i in 2:
		gear.stacks.normalize(sites.posts.caches[i],3+i)
	populate()

func new_site(p):
	return sites.clear_site(p) or Rect2(-117,-148,234,210).has_point(p-VAULT.GATE)

func clearing(p):
	return new_site(p) or crypt_site(p) or fen.clearing(p) or trails.clear_site(p) or wilds.clear_site(p)

func crypt_site(p):
	return Rect2(-124,-165,248,340).has_point(p-CRYPT.GATE)

func woodland(p):
	var n = posmod(roundi(p.x)*31+roundi(p.y)*17,19)
	return "Log" if n==0 else ("Stones" if n<=2 else "Pine")

const BEAST = preload("res://beast.gd")

func add_beasts():
	for kind in 2:
		for p in (BEAST.PACK if kind==0 else BEAST.BOG):
			BEAST.spawn(self,p,kind)

func populate():
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	# Woodland margins, well beyond the cottage and town clearings.
	for anchor in [Vector2(526,-1150),Vector2(1230,340)]:
		var dog = spawn_tar(anchor)
		for attempt in 100:
			var a: Vector2 = anchor+Vector2(rng.randf_range(-54,54),rng.randf_range(-52,52))
			var b := a+Vector2.RIGHT.rotated(rng.randf_range(0,TAU))*rng.randf_range(70,150)
			if not valid(a) or not valid(b) or not dog.clear_line(a,b):
				continue
			if b.distance_to(terrain.TOWN)<365 or b.distance_to(DOOR)<430:
				continue
			if Rect2(550,-1460,780,800).has_point(b):
				continue
			dog.position = a
			dog.patrol = PackedVector2Array([a,b])
			break
		if dog.patrol.is_empty():
			dog.patrol = PackedVector2Array([dog.position,travel(dog.position,Vector2.LEFT*65)])
	for p in [Vector2(167,-63),Vector2(238,100),Vector2(-310,70),Vector2(576,-290),Vector2(804,-370),Vector2(1100,-120)]:
		spawn_tar(p,true)
	for entry in patrols():
		load_enemy(entry)
	add_beasts()
	for entry in sites.posts.guards()+trails.guards():
		load_enemy(entry)

func patrols():
	var result = []
	for camp in sites.CAMPS:
		for side in [-1,1]:
			var path = PackedVector2Array()
			for i in 4:
				path.append(camp+Vector2(52*side,0).rotated(i*PI/2))
			result.append([path[0],4,Vector2.DOWN,false,path,1,false,side==1])
	return result

func vault_guards():
	var result = []
	for i in VAULT.GUARDS.size():
		result.append([VAULT.GUARDS[i],4,Vector2.DOWN,false,PackedVector2Array(),0,i%2==0,i in [3,7,11]])
	return result + relics.guards(VAULT.ID)

func aimed_door(house):
	if house.plot>=3:
		return not inside and hero.position.distance_to(house.position-FEET)<=tuning["Pickup radius"]
	var p = (hero.aim_point()-house.position)/house.scale
	return not inside and (absf(p.x)<=14 and p.y+0.86*p.x>=-36 and p.y+0.86*p.x<=3 and (hero.position+FEET).distance_to(house.position)<39 or hero.position.distance_to(house.position-Vector2(0,13))<=tuning["Pickup radius"])

func _process(dt):
	super._process(dt)
	trails.tick(dt)
	wilds.stream(self)
	if inside:
		return
	stream_props()
	gate.visible = active_at(gate.position)
	second_gate.visible = active_at(second_gate.position)
	var near = aimed_door(home) and not home.opened
	if home.glow!=near:
		home.glow = near
		home.queue_redraw()
	for house in village+[home,hut]:
		house.visible = active_at(house.position)
		house.set_process(house.visible)
		if not house.visible:
			continue
		if house!=home:
			var highlight: bool = not house.opened and aimed_door(house)
			if house.glow!=highlight:
				house.glow = highlight
				house.queue_redraw()
		var local: Vector2 = (hero.position-house.position)/house.scale
		var behind := local.y<21 and local.y> -134 and local.x> -125 and local.x<42 and local.y+local.x*0.86< -70
		if house.plot>=3:
			behind = local.y< -60 and local.y> -180 and absf(local.x)<terrain.WIDTH[house.plot]+8
		house.z_index = 2515+roundi(house.position.y*0.44) if behind else 2478+roundi(house.position.y*0.44)
		house.modulate.a = move_toward(house.modulate.a,0.4 if behind else 1.0,dt*8)

func at_door() -> bool:
	return not inside and (hero.position+FEET).distance_to(DOOR)<26

func _input(event):
	var pressed = event is InputEventKey and event.pressed and not event.echo
	if not activities.choices.is_empty():
		if pressed:
			activities.choose(event.keycode)
		get_viewport().set_input_as_handled()
		return
	if trails.book:
		if pressed and event.keycode in [KEY_ESCAPE,KEY_J]:
			trails.toggle()
		get_viewport().set_input_as_handled()
		return
	if pressed and event.keycode==KEY_J and health>0 and not (panel.visible or gear.opened or gear.casting or lab.visible):
		trails.toggle()
		get_viewport().set_input_as_handled()
		return
	if health<=0:
		return
	if panel.visible:
		panel.handle_input(event)
		get_viewport().set_input_as_handled()
		return
	if pressed and decor.visible and not (gear.opened or gear.casting or lab.visible) and parish.buy(self,event.keycode):
		get_viewport().set_input_as_handled()
		return
	var use = event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode==KEY_E or event.keycode==KEY_E)
	if event is InputEventKey and event.pressed and not event.echo and KEY_B in [event.keycode,event.physical_keycode] and not lab.visible and not gear.opened and not gear.casting:
		activities.use()
		get_viewport().set_input_as_handled()
		return
	if use and not lab.visible and not gear.opened and not gear.casting:
		if relics.interact(self):
			get_viewport().set_input_as_handled()
			return
		gear.closest()
		if gear.near!="":
			gear.pickup()
		elif room_id==VAULT.ID:
			vault.press(vault.aim(hero.aim_point(),hero.position,tuning["Pickup radius"]))
		elif decor.visible:
			var target = decor.target()
			if target!="":
				panel.start(target)
			else:
				parish.speak(self)
		elif not inside:
			if wilds.use(self) or trails.interact():
				get_viewport().set_input_as_handled()
				return
			var post = sites.posts.target(self)
			if post>=0:
				panel.start(sites.posts.NAMES[post])
				get_viewport().set_input_as_handled()
				return
			var target = sites.target(hero.aim_point())
			if target=="Bridge":
				if brood.slain and not terrain.restored:
					sites.reforming = 2.4
				terrain.restored = brood.slain
				sites.bubble = 2.4
			elif target=="Ruins":
				panel.start(target)
			else:
				for house in village+[home,hut]:
					if not house.opened and aimed_door(house):
						house.opened = true
						house.glow = false
						house.queue_redraw()
						break
		requested = false
		get_viewport().set_input_as_handled()
		return
	super._input(event)

func valid(p: Vector2) -> bool:
	var feet := p+FEET
	if room_id==brood.ID:
		return brood.valid(feet)
	if room_id==VAULT.ID:
		return vault.valid(feet)
	if room_id==CRYPT.ID:
		return crypt.valid(feet)
	if inside:
		return not decor.blocked(feet) and absf(feet.x)<=110 and feet.y>=-51 and feet.y<=77
	if preload("res://hollow.gd").blocked(feet-VALLEY.CAVE):
		return false
	if preload("res://valley_art.gd").grave_blocked(feet-CRYPT.GATE) or trails.blocked(feet) or wilds.blocked(feet):
		return false
	if MOUNTAIN.has_point(feet) or Rect2(-94,-119,188,122).has_point(feet-VAULT.GATE) or sites.blocked(feet):
		return false
	return terrain.ground(feet) and not terrain.blocked(feet)

func can_place(p,item):
	if room_id==VAULT.ID:
		return valid(p) and item not in lab.SCENERY
	if room_id==CRYPT.ID:
		return valid(p) and item not in lab.SCENERY and p.distance_to(CRYPT.ALTAR)>42 and p.y<35
	if not inside and (terrain.cliff_canopy(p) or clearing(p) or p.distance_to(VALLEY.CAVE)<260):
		return false
	if not valid(p) or (inside and item in lab.SCENERY):
		return false
	if inside:
		return p.distance_to(WAKE)>23 and (p.y<40 or absf(p.x)>24)
	return (p-DOOR).length()>42

func travel(start: Vector2,motion: Vector2) -> Vector2:
	var pos := start
	var n := maxi(1,ceili(motion.length()/4))
	for i in n:
		for axis_step in [Vector2(motion.x/n,0),Vector2(0,motion.y/n)]:
			var candidate := super.travel(pos,axis_step)
			if valid(candidate):
				pos = candidate
	return pos

func advance(dt: float,direction: Vector2,sprint: bool,roll: bool):
	super.advance(dt,direction,sprint,roll)
	var feet := hero.position+FEET
	if room_id==brood.ID:
		if direction.y>0 and feet.y>=74:
			change_room(false)
		return
	if not inside and direction.y<0 and absf(feet.x-VALLEY.CAVE.x)<32 and absf(feet.y-VALLEY.CAVE.y+26)<9:
		change_room(true,brood.ID)
		return
	if room_id==VAULT.ID:
		if (direction.y>0 and feet.y>=95) or (direction.y<0 and VAULT.EXIT.has_point(feet)):
			change_room(false,0,24 if direction.y<0 else 0)
		return
	if not inside and direction.y<0 and absf(feet.x-VAULT.GATE.x)<14 and absf(feet.y-VAULT.GATE.y)<9:
		change_room(true,VAULT.ID)
		return
	if room_id==CRYPT.ID:
		if (direction.y>0 and feet.y>=121) or (direction.y<0 and CRYPT.STAIRS.has_point(feet)):
			change_room(false,0,24 if direction.y<0 else 0)
		return
	if not inside and direction.y<0 and absf(feet.x-CRYPT.GATE.x)<14 and absf(feet.y-CRYPT.GATE.y)<9:
		change_room(true,CRYPT.ID)
		return
	if inside:
		camera.position = Vector2.ZERO
		if direction.y>0 and absf(feet.x)<12 and feet.y>=73:
			change_room(false)
	elif direction.x<0:
		var delta = (feet-FEN.DOOR)/hut.scale
		if hut.opened and absf(delta.y)<13 and delta.x+delta.y/0.86<11 and delta.x> -20:
			change_room(true,FEN.ID)
			return
	if not inside:
		for i in village.size():
			var offset = feet-village[i].position
			var normal = VALLEY.OUT[i+1]
			if village[i].opened and direction.dot(normal)<0 and absf(offset.dot(normal.orthogonal()))<13 and offset.dot(normal)<12 and offset.dot(normal)> -16:
				change_room(true,i+1)
				return
	if not inside and home.opened and direction.x<0 and absf(feet.y-DOOR.y)<13 and (feet.x-DOOR.x)+(feet.y-DOOR.y)/0.86<11 and feet.x>DOOR.x-20:
		change_room(true)

func room_state() -> Dictionary:
	var enemies := []
	for dog in dogs:
		if dog.hp>0:
			enemies.append([dog.position,dog.hp,dog.facing,dog is DEER,dog.patrol,dog.waypoint,dog is WATCH,dog is ARCHER])
			if dog is TAR and dog.sortie_time>0:
				enemies.back().append_array(["sortie",dog.sortie,dog.sortie_time])
			if dog is BEAST:
				enemies.back().append_array([dog.kind,dog.home])
	var pines := []
	for pine in trees:
		pines.append(pine.position if pine.kind=="Pine" else [pine.position,pine.kind])
	return {"bed_coins":room_id==CRYPT.ID,"trees":pines,"dogs":enemies,"loot":gear.loot.duplicate()}

func spawn_watch(p,bow=false):
	var guard = ARCHER.new() if bow else WATCH.new()
	guard.world = self
	guard.position = p
	add_child(guard)
	dogs.append(guard)
	return guard

func load_enemy(entry):
	if entry.size()==10 and entry[9] is Vector2:
		var beast = BEAST.spawn(self,entry[0],entry[8])
		beast.home = entry[9]
		beast.hp = entry[1]
		beast.facing = entry[2]
		return
	var bow = entry.size()>7 and entry[7]
	var dog = spawn_watch(entry[0],bow) if bow or (entry.size()>6 and entry[6]) else spawn_tar(entry[0],entry.size()>3 and entry[3])
	if entry.size()>=6:
		dog.patrol = entry[4]
		dog.waypoint = entry[5]
	if entry.size()==11 and entry[8]=="sortie":
		dog.sortie = entry[9]
		dog.sortie_time = entry[10]
		dog.pursuit = 6
	dog.hp = entry[1]
	dog.facing = entry[2]

func load_room(state: Dictionary):
	for pine in live_props.values():
		pine.free()
	live_props.clear()
	trees.clear()
	cells.clear()
	for dog in dogs:
		dog.free()
	dogs.clear()
	for p in state.get("trees",[]):
		var point = p[0] if p is Array else p
		if generated_pines.has(point) and preload("res://pilgrim.gd").crosses(point):
			continue
		if p is Array:
			plant(p[0],p[1])
		else:
			plant(p)
	for entry in state.get("dogs",[]):
		load_enemy(entry)
	arrows.clear()
	gear.loot = state.get("loot",{}).duplicate()
	gear.near = ""
	gear.shots.clear()
	gear.puffs.clear()
	gear.smoke = 0
	gear.swing = 0
	hero.punch = 0
	hero.dash = 0
	relics.enter(room_id,gear)
	crypt.visible = room_id==CRYPT.ID
	vault.visible = room_id==VAULT.ID
	brood.visible = room_id==brood.ID
	hollow.cleared = brood.slain
	hollow.queue_redraw()
	fen.visible = not inside
	hut.visible = not inside
	sites.visible = not inside
	second_gate.visible = not inside
	gate.visible = not inside
	home.set_process(true)
	home.visible = not crypt.visible and not vault.visible and not brood.visible
	decor.visible = inside and home.visible
	night.indoors(inside)
	if room_id==FEN.ID:
		hut.opened = true
	elif inside and room_id>0 and home.visible:
		village[room_id-1].opened = true
	home.room = room_id
	terrain.visible = not inside
	for house in village:
		house.visible = not inside
	home.inside = inside
	home.position = Vector2.ZERO if inside else DOOR
	home.z_index = 0 if inside else 2515+roundi(DOOR.y*0.44)
	home.modulate = Color.WHITE
	home.queue_redraw()
	center = Vector2.ZERO if decor.visible else hero.position
	camera.position = center.round()
	following = false
	sort_actors()
	hero.queue_redraw()

func change_room(enter: bool,id := 0,exit_offset := 0):
	parish.offer = 0
	var previous := room_state()
	inside = enter
	if enter:
		room_id = id
		if id==brood.ID:
			brood.restart()
			if not rooms.has(id):
				rooms[id] = {"loot":{"Elixir|silk":Vector2(160,-126),"Ruby|silk":Vector2(-86,-130)}}
		if id==VAULT.ID and not rooms.has(id):
			rooms[id] = {"loot":{gear.BRONZE[0]+"|vault":VAULT.ALTAR},"dogs":vault_guards()}
		hero.position = Vector2(0,63) if id==VAULT.ID else Vector2(0,73) if id==CRYPT.ID else Vector2(0,44)
		if id==CRYPT.ID and not rooms.has(id):
			rooms[id] = {"loot":{"Frostbrand|altar":CRYPT.ALTAR},"dogs":fresh_guards()}
		if id==CRYPT.ID:
			add_crypt_coins(rooms[id])
		load_room(other_room if id==0 else rooms.get(id,{}))
		if id!=0:
			rooms[0] = other_room
		other_room = previous
	else:
		if room_id==brood.ID:
			hero.position = VALLEY.CAVE
		elif room_id in [CRYPT.ID,VAULT.ID]:
			hero.position = (VAULT.GATE if room_id==VAULT.ID else CRYPT.GATE)+Vector2(exit_offset,13)
		else:
			hero.position = FEN.DOOR+Vector2(22,-13) if room_id==FEN.ID else terrain.buildings[room_id]+VALLEY.OUT[room_id]*22-FEET
		if room_id!=0:
			rooms[room_id] = previous
			previous = rooms[0]
			rooms.erase(0)
		room_id = 0
		load_room(other_room)
		other_room = previous

func fresh_guards():
	var guards = []
	for p in CRYPT.POSTS:
		guards.append([p,4,Vector2.DOWN,false,PackedVector2Array(),0,true])
	return guards + relics.guards(CRYPT.ID)

func sleep_home():
	change_room(false)
	for dog in dogs:
		dog.free()
	dogs.clear()
	populate()
	change_room(true)
	respawn()

func snapshot() -> Dictionary:
	var data := room_state()
	data["wilds"] = wilds.state.duplicate()
	data["wayfarers"] = [trails.steps.duplicate(),trails.turns.duplicate()]
	data.adventure = true
	data.amber = [fen.awakened,gear.reprieve]
	data.reliquaries = relics.selected.duplicate()
	data.deep_fen = true
	data.ambush = ambush.sprung
	data.tar_caches = sites.posts.caches.duplicate(true)
	data.stacks = gear.stacks.extra.duplicate(true)
	data.beasts = true
	data.silk_reward = true
	data.mayor = parish.asked
	data.restored = terrain.restored
	data.brood = brood.snapshot()
	data.merge({
		"coastal_village":true,"large_valley":true,"fen_boundary":true,"fen":[0,[],hut.opened],"ruin_chest":ruin_chest.duplicate(),"runes":vault.runes.duplicate(),"lamps":vault.lamps.duplicate(),"bed_level":bed_level,"crypt_valley":true,"room_id":room_id,"rooms":rooms,"chest":chest.duplicate(),"upgrades":upgrades.duplicate(),
		"health":health,"version":1,"region":5,"valley":true,"inside":inside,"opened":home.opened,"other_room":other_room,
		"position":hero.position,"aim":hero.aim,"tired":hero.tired,
		"stamina":stamina,"recovery":recovery,"cooldown":cooldown,
		"tome":gear.tome.duplicate(),"gate_revision":2,"slots":gear.slots.duplicate(),"memory":gear.memory.duplicate(),
		"serial":lab.serial,"tuning":tuning.duplicate()
	})
	return data

func safe_site_position(p):
	if new_site(p) and (sites.blocked(p+FEET) or Rect2(-94,-119,188,122).has_point(p+FEET-VAULT.GATE)):
		return (sites.FORT if p.x>1050 else VAULT.GATE)+Vector2(0,40)
	return p

func migrate_landmarks(outside):
	var retained = []
	var moved = 0
	for tree in outside.trees:
		var p = tree[0] if tree is Array else tree
		if not new_site(p):
			retained.append(tree)
		elif not generated_pines.has(p):
			# Preserve custom lab props along the southern edge of the clearing.
			while new_site(p) and p.y<430:
				p.y += 24
			p.x += (moved%3-1)*12
			moved += 1
			retained.append([p,tree[1]] if tree is Array else p)
	outside.trees = retained
	for id in outside.loot:
		outside.loot[id] = safe_site_position(outside.loot[id])
	for dog in outside.dogs:
		dog[0] = safe_site_position(dog[0])

func resume_game(data: Dictionary):
	wilds.state = data.get("wilds",[0,0,0,0]).duplicate()
	for shrine in wilds.shrines:
		shrine.queue_redraw()
	if data.has("wayfarers"):
		trails.steps = data.wayfarers[0].duplicate()
		trails.turns = data.wayfarers[1].duplicate()
		for model in trails.models:
			model.queue_redraw()
	var amber = data.get("amber",[false,false])
	fen.awakened = amber[0]
	gear.reprieve = amber[1]
	if not data.has("adventure"):
		for b in 2:
			if trails.steps[b] in [1,2,3,4,5]:
				trails.steps[b] = 1
	parish.asked = data.get("mayor",false)
	terrain.restored = data.get("restored",false)
	brood.restore(data.get("brood",{}))
	room_id = data.get("room_id",0)
	rooms = data.get("rooms",{})
	ruin_chest = data.get("ruin_chest",ruin_chest)
	vault.runes = data.get("runes",vault.runes)
	vault.lamps = data.get("lamps",vault.lamps)
	if data.get("gate_revision",1)<2:
		vault.runes = vault.TARGET.duplicate() if vault.runes==[1,3,2] else [1,1,1]
		vault.lamps = [true,true,true,true,true,true] if not vault.lamps.has(false) else vault.START.duplicate()
	bed_level = data.get("bed_level",0)
	if room_id==CRYPT.ID:
		add_crypt_coins(data)
	chest = data.get("chest",chest)
	upgrades = data.get("upgrades",[])
	inside = data.get("inside",false)
	home.opened = data.get("opened",false)
	other_room = data.get("other_room",{})
	health = data.get("health",2)
	hero.injured = health<2
	if data.get("region",0)<5:
		var wild: Dictionary = other_room if inside else data
		wild.dogs.append_array(room_state().dogs)
	if data.get("region",0)<4:
		var room: Dictionary = data if inside else other_room
		if not room.has("loot"):
			room.loot = {}
		room.loot[gear.BREAD] = Vector2(-42,18)
	if data.get("region",0)==2:
		var yard: Dictionary = other_room if inside else data
		yard.trees.append_array(room_state().trees.slice(initial_trees-6))
	if data.get("region",0)<2:
		var outside: Dictionary = other_room if inside else data
		# The original valley generated 59 pines before lab additions.
		var additions: Array = outside.get("trees",[]).slice(59)
		outside.trees = room_state().trees
		for tree in additions:
			if not terrain.blocked(tree) and tree.distance_to(DOOR)>42:
				outside.trees.append(tree)
		for id in outside.loot:
			if terrain.blocked(outside.loot[id]+FEET):
				outside.loot[id] = Vector2(25,0)
		for dog in outside.dogs:
			if terrain.blocked(dog[0]+FEET):
				dog[0] = Vector2(40,20)
	if not data.get("crypt_valley",false):
		var exterior = other_room if inside else data
		var updated = []
		for tree in exterior.get("trees",[]):
			var p = tree[0] if tree is Array else tree
			if crypt_site(p):
				if tree is Array or not generated_pines.has(p):
					var shifted = Vector2(90 if p.x>0 else -90,-478+posmod(int(p.y),15))
					updated.append([shifted,tree[1]] if tree is Array else shifted)
				continue
			var kind = woodland(p) if generated_pines.has(p) else "Pine"
			updated.append([p,kind] if tree is Vector2 and kind!="Pine" else tree)
		exterior.trees = updated
		for key in exterior.loot:
			if MOUNTAIN.has_point(exterior.loot[key]+FEET):
				exterior.loot[key] = CRYPT.GATE+Vector2(0,30)
		for dog in exterior.dogs:
			if MOUNTAIN.has_point(dog[0]+FEET):
				dog[0] = CRYPT.GATE+Vector2(60,40)
	if not data.has("ruin_chest"):
		var outside = other_room if inside else data
		migrate_landmarks(outside)
		if not inside:
			data.position = safe_site_position(data.position)
		if data.get("region",0)>=5:
			outside.dogs.append_array(patrols())
	if data.has("fen"):
		hut.opened = data.fen[2]
	if not data.has("fen_boundary"):
		fen.migrate(other_room if inside else data,generated_pines)
		if not inside and fen.clearing(data.position) and not valid(data.position):
			data.position = FEN.DOOR+Vector2(24,-13)
	if data.has("large_valley") and not data.has("coastal_village"):
		var wild = other_room if inside else data
		var kept = []
		var custom = false
		for tree in wild.trees:
			var point = tree[0] if tree is Array else tree
			if point==Vector2(25,-94):
				custom = true
			if point.y>=1080 or fen.within(point) or Rect2(-110,-75,195,185).has_point(point-sites.bridge):
				if not custom:
					continue
				point = Vector2(clampf(point.x,-2400,3020),130)
				if absf(point.x)<100:
					point.x = 115
				tree = [point,tree[1]] if tree is Array else point
			kept.append(tree)
		wild.trees = kept
		for entry in wild.dogs:
			if terrain.blocked(entry[0]+FEET):
				entry[0] += Vector2(0,95)
		for key in wild.loot:
			if terrain.blocked(wild.loot[key]+FEET):
				wild.loot[key] += Vector2(0,95)
		if not inside and terrain.blocked(data.position+FEET):
			data.position += Vector2(0,95)
	if not data.has("large_valley"):
		var wild = other_room if inside else data
		var marker = wild.trees.find([Vector2(25,-94),"Stones"])
		var additions = wild.trees.slice(marker+1) if marker>=0 else []
		wild.trees = room_state().trees
		for tree in additions:
			var p = tree[0] if tree is Array else tree
			if terrain.ground(p) and not terrain.blocked(p) and not clearing(p):
				wild.trees.append(tree)
		for entry in wild.dogs:
			for pair in [[Vector2(1030,-440),sites.CAMPS[1]],[Vector2(-315,-643),sites.CAMPS[2]]]:
				if entry.size()>=6 and entry[4].size()==4 and entry[4][0].distance_to(pair[0])<60:
					var delta = pair[1]-pair[0]
					entry[0] += delta
					for j in entry[4].size():
						entry[4][j] += delta
		for key in wild.loot:
			wild.loot[key] = safe_site_position(wild.loot[key])
		if not inside and not valid(data.position):
			data.position = Vector2.ZERO
	if not inside:
		if terrain.on_rock(data.position+FEET,6):
			data.position = terrain.foothold(data.position+FEET)-FEET
		while sites.posts.blocked(data.position+FEET):
			data.position.y += 8
	if not data.has("deep_fen"):
		var exterior = other_room if inside else data
		var old_camp = Vector2(331,225)
		for entry in exterior.dogs:
			if entry.size()>=6 and entry[4].size()==4 and entry[4][0].distance_to(old_camp)<55:
				var delta = sites.CAMPS[0]-old_camp
				entry[0] = entry[4][entry[5]]+delta
				for j in 4:
					entry[4][j] += delta
			if terrain.blocked(entry[0]+FEET) and entry[0].distance_to(FEN.DOOR)<150:
				entry[0] = FEN.DOOR+Vector2(55,-13)
		for key in exterior.loot:
			if terrain.blocked(exterior.loot[key]+FEET) and exterior.loot[key].distance_to(FEN.DOOR)<150:
				exterior.loot[key] = FEN.DOOR+Vector2(29,-13)
		if not inside and terrain.blocked(data.position+FEET) and data.position.distance_to(FEN.DOOR)<150:
			data.position = FEN.DOOR+Vector2(25,-13)
	if not inside and not valid(data.position):
		if data.position.distance_to(wilds.SITES[2])<125:
			data.position = wilds.SITES[2]+Vector2(0,36)
		elif data.position.distance_to(wilds.SITES[1])<112:
			data.position = wilds.SITES[1]+Vector2(0,22)
	if not inside and clearing(data.position) and not valid(data.position):
		data.position = CRYPT.GATE+Vector2(0,13)
	hero.position = data.position if valid(data.position) else Vector2.ZERO
	hero.aim = data.aim
	hero.tired = data.tired
	stamina = data.stamina
	recovery = data.recovery
	cooldown = data.cooldown
	# Only migrate untouched pre-bed defaults. Keep individual lab edits.
	var saved_tuning = data.tuning.duplicate()
	if not data.has("bed_level"):
		var old = {"Walk speed":84,"Sprint speed":150,"Tired speed":48,"Dash speed":300,"Dash time (s)":0.16,"Cooldown (s)":0.48,"Capacity":100,"Sprint cost / s":24,"Recovery / s":32,"Regen delay (s)":0.55,"Zoom":1}
		for key in old:
			if saved_tuning.get(key)==old[key]:
				saved_tuning.erase(key)
		if not saved_tuning.has("Capacity"):
			stamina *= 0.75
	tuning.merge(saved_tuning,true)
	stamina = minf(stamina,capacity())
	camera.zoom = Vector2.ONE*tuning["Zoom"]
	lab.serial = data.serial
	ambush.sprung = data.get("ambush",false)
	gear.slots = data.slots
	gear.stacks.extra = data.get("stacks",[{},{},{}]).duplicate(true)
	if data.has("tar_caches"):
		sites.posts.caches = data.tar_caches.duplicate(true)
	else:
		# Resource defaults contain the original unmerged quantities.
		sites.posts.caches = preload("res://tar_posts.gd").new().caches
		gear.stacks.extra.resize(3)
	while gear.stacks.extra.size()<5:
		gear.stacks.extra.append({})
	if not data.has("adventure"):
		retire_supplies(data)
	for i in 2:
		gear.stacks.normalize(sites.posts.caches[i],3+i)
	gear.stacks.normalize(gear.slots,0)
	gear.stacks.normalize(chest,1)
	gear.stacks.normalize(ruin_chest,2)
	gear.memory = data.memory.duplicate()
	for j in 3:
		if gear.memory[j]=="Ward":
			gear.memory[j] = ""
	relics.migrate(self,data)
	gear.tome = data.get("tome",{}).duplicate()
	gear.tome.erase("Ward")
	for spell in gear.memory:
		if spell!="":
			gear.tome[spell] = 1
	for name in gear.tome:
		if gear.tome[name]==0:
			gear.tome[name] = 1
			var free = gear.memory.find("")
			if free>=0:
				gear.memory[free] = name
	for items in [gear.slots,chest,ruin_chest]:
		gear.migrate_scrolls(items)
	if wilds.state[2] and not gear.tome.has("Lantern"):
		gear.record_scroll("Lantern scroll")
	if brood.slain and not data.has("silk_reward"):
		var den = data if room_id==brood.ID else rooms.get_or_add(brood.ID,{"loot":{}})
		den.loot["Widow mail|veyra"] = Vector2(0,-324)
	gear.sync_helmet()
	var woodland_state = other_room if inside else data
	var kept = []
	for entry in woodland_state.get("trees",[]):
		var place = entry[0] if entry is Array else entry
		if terrain.cliff_canopy(place) or sites.posts.clear_site(place) and generated_pines.has(place):
			continue
		if generated_pines.has(place) and (place.distance_to(sites.CAMPS[0])<115 or trails.clear_site(place) or wilds.clear_site(place)):
			continue
		kept.append(entry)
	if not data.has("ambush"):
		kept.append_array(ambush.COVER)
	woodland_state.trees = kept
	if not data.has("beasts") and not woodland_state.dogs.any(func(e): return e.size()==10):
		for kind in 2:
			for p in (BEAST.PACK if kind==0 else BEAST.BOG):
				woodland_state.dogs.append([p,3-kind,Vector2.LEFT,false,PackedVector2Array(),0,false,false,kind,p])
	if not data.has("tar_caches") and not woodland_state.dogs.any(func(e): return e.size()>4 and e[4].size()>0 and e[4][0]==sites.posts.TRAILS[0][0]):
		woodland_state.dogs.append_array(sites.posts.guards())
	if not data.has("adventure"):
		woodland_state.dogs.append_array(trails.guards())
		for actor in woodland_state.dogs:
			var p = actor[0]
			if wilds.blocked(p+FEET) and p.distance_to(wilds.SITES[2])<130:
				actor[0] = wilds.SITES[2]+Vector2(0,90)
		for key in woodland_state.loot:
			var point = woodland_state.loot[key]
			if wilds.blocked(point+FEET) and point.distance_to(wilds.SITES[2])<130:
				woodland_state.loot[key] = wilds.SITES[2]+Vector2(0,26)
	for entry in woodland_state.dogs:
		if terrain.on_rock(entry[0]+FEET,6):
			entry[0] = terrain.foothold(entry[0]+FEET)-FEET
	for key in woodland_state.loot:
		if terrain.on_rock(woodland_state.loot[key]+FEET,6):
			woodland_state.loot[key] = terrain.foothold(woodland_state.loot[key]+FEET)-FEET
	load_room(data)
	hero.position = travel(hero.position,Vector2.ZERO)
	if health<=0:
		respawn()

# Convert old stacks only once. Keep equipped consumables in their hand.
const RETIRED = {"Ward scroll":"Coin","Fang":"Coin","Bone":"Coin","Yarrow":"Coin","Bog iris":"Coin","Silver dace":"Coin","Fen eel":"Coin","Goldfin":"Coin","Hunter stew":"Night tonic","Seared fish":"Elixir","Bone broth":"Elixir"}

func retire_supplies(data):
	var bags = [gear.slots,chest,ruin_chest]+sites.posts.caches
	for i in bags.size():
		var extra = gear.stacks.extra[i]
		for j in bags[i].size():
			var old = bags[i][j]
			if old in RETIRED:
				var item = RETIRED[old]
				bags[i][j] = item
				extra[item] = extra.get(item,0)+extra.get(old,0)
				extra.erase(old)
	for state in [data,other_room]+rooms.values():
		var items = state.get("loot",{})
		for key in items.keys():
			var old = key.get_slice("|",0)
			if old in RETIRED:
				items[RETIRED[old]+"|legacy_"+key] = items[key]
				items.erase(key)
