extends "res://meadow.gd"

const VALLEY = preload("res://valley.gd")
const DOOR = VALLEY.DOOR
const FEET = Vector2(0,13)
var terrain := VALLEY.new()
var home := preload("res://cottage.gd").new()
var inside := false
var other_room := {}
var initial_trees := 0

func _draw():
	pass

var village := []

func can_place_projectile(p: Vector2) -> bool:
	return valid(p)

func grove():
	bounds = Vector2(1800,1600)

	gear.loot.clear()
	add_child(terrain)
	add_child(home)
	home.position = DOOR
	home.z_index = 2034+int(DOOR.y)
	for i in 6:
		var house := preload("res://cottage.gd").new()
		house.position = terrain.buildings[i+1]
		house.z_index = 2034+roundi(house.position.y)
		house.style = [2,1,3,0,1,2][i]
		house.shop = [0,1,2,0,0,0][i]
		village.append(house)
		add_child(house)
	var rng := RandomNumberGenerator.new()
	rng.seed = 748
	for row in 50:
		for col in 49:
			var p := Vector2(-548+col*44,-1450+row*42)+Vector2(rng.randi_range(-10,10),rng.randi_range(-9,9))
			if not terrain.ground(p) or Rect2(-224,-115,312,242).has_point(p):
				continue
			if Rect2(591,-1420,714,688).has_point(p):
				continue
			var dense := p.x<450 or p.y>150 or p.distance_to(DOOR)<360
			if rng.randf()>(0.78 if dense else 0.15):
				continue
			if terrain.road.get_closest_point(p).distance_to(p)<47:
				continue
			if terrain.road.get_closest_point(p-Vector2(0,42)).distance_to(p-Vector2(0,42))<34:
				continue
			plant(p)
	for pair in [[Vector2(74,-42),"Oak"],[Vector2(-55,86),"Log"],[Vector2(86,62),"Crag"],[Vector2(-186,64),"Oak"],[Vector2(-209,-77),"Stump"],[Vector2(25,-94),"Stones"]]:
		plant(pair[0],pair[1])
	initial_trees = trees.size()

func _process(dt):
	super._process(dt)
	if inside:
		return
	var near := at_door() and not home.opened
	if home.glow!=near:
		home.glow = near
		home.queue_redraw()
	for house in village+[home]:
		var local: Vector2 = hero.position-house.position
		var behind := local.y<21 and local.y> -134 and local.x> -125 and local.x<42 and local.y+local.x*0.86< -70
		house.z_index = 2034+roundi(house.position.y) if behind else 1950+roundi(house.position.y)
		house.modulate.a = move_toward(house.modulate.a,0.4 if behind else 1.0,dt*8)

func at_door() -> bool:
	return not inside and (hero.position+FEET).distance_to(DOOR)<26

func _input(event):
	if not lab.free_cam and not gear.opened and not gear.casting and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_E and at_door() and not home.opened:
		home.opened = true
		home.glow = false
		home.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	super._input(event)

func valid(p: Vector2) -> bool:
	var feet := p+FEET
	if inside:
		return absf(feet.x)<=110 and feet.y>=-51 and feet.y<=77
	return terrain.ground(feet) and not terrain.blocked(feet)

func can_place(p,item):
	if not valid(p) or (inside and item in lab.SCENERY):
		return false
	if inside:
		return p.y<40 or absf(p.x)>24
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
	if inside:
		camera.position = Vector2.ZERO
		if direction.y>0 and absf(feet.x)<12 and feet.y>=73:
			change_room(false)
	elif home.opened and direction.x<0 and absf(feet.y-DOOR.y)<13 and (feet.x-DOOR.x)+(feet.y-DOOR.y)/0.86<11 and feet.x>DOOR.x-20:
		change_room(true)

func room_state() -> Dictionary:
	var enemies := []
	for dog in dogs:
		if dog.hp>0:
			enemies.append([dog.position,dog.hp,dog.facing])
	var pines := []
	for pine in trees:
		pines.append(pine.position if pine.kind=="Pine" else [pine.position,pine.kind])
	return {"trees":pines,"dogs":enemies,"loot":gear.loot.duplicate()}

func load_room(state: Dictionary):
	for pine in trees:
		pine.free()
	trees.clear()
	for dog in dogs:
		dog.free()
	dogs.clear()
	for p in state.get("trees",[]):
		if p is Array:
			plant(p[0],p[1])
		else:
			plant(p)
	for entry in state.get("dogs",[]):
		var dog = spawn_tar(entry[0])
		dog.hp = entry[1]
		dog.facing = entry[2]
	gear.loot = state.get("loot",{}).duplicate()
	gear.near = ""
	gear.shots.clear()
	gear.smoke = 0
	gear.swing = 0
	hero.punch = 0
	hero.dash = 0
	terrain.visible = not inside
	for house in village:
		house.visible = not inside
	home.inside = inside
	home.position = Vector2.ZERO if inside else DOOR
	home.z_index = 0 if inside else 2034+int(DOOR.y)
	home.modulate = Color.WHITE
	home.queue_redraw()
	center = Vector2.ZERO if inside else hero.position
	camera.position = center.round()
	following = false
	sort_actors()
	hero.queue_redraw()

func change_room(enter: bool):
	var previous := room_state()
	inside = enter
	hero.position = Vector2(0,44) if inside else DOOR+Vector2(22,-13)
	load_room(other_room)
	other_room = previous

func snapshot() -> Dictionary:
	var data := room_state()
	data.merge({
		"version":1,"region":3,"valley":true,"inside":inside,"opened":home.opened,"other_room":other_room,
		"position":hero.position,"aim":hero.aim,"tired":hero.tired,
		"stamina":stamina,"recovery":recovery,"cooldown":cooldown,
		"slots":gear.slots.duplicate(),"memory":gear.memory.duplicate(),
		"serial":lab.serial,"tuning":tuning.duplicate()
	})
	return data

func resume_game(data: Dictionary):
	inside = data.get("inside",false)
	home.opened = data.get("opened",false)
	other_room = data.get("other_room",{})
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
	hero.position = data.position if valid(data.position) else Vector2.ZERO
	hero.aim = data.aim
	hero.tired = data.tired
	stamina = data.stamina
	recovery = data.recovery
	cooldown = data.cooldown
	tuning.merge(data.tuning,true)
	lab.serial = data.serial
	gear.slots = data.slots
	gear.memory = data.memory
	hero.helmet = gear.slots[0]==gear.HELMET
	load_room(data)
	hero.position = travel(hero.position,Vector2.ZERO)
