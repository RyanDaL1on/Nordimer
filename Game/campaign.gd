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

func grove():
	gear.loot.clear()
	add_child(terrain)
	add_child(home)
	home.position = DOOR
	home.z_index = 200+int(DOOR.y)
	var rng := RandomNumberGenerator.new()
	rng.seed = 748
	for row in 8:
		for col in 15:
			var p := Vector2(-281+col*36,-143+row*38)+Vector2(rng.randi_range(-10,10),rng.randi_range(-9,9))
			if not terrain.ground(p) or VALLEY.CABIN.grow(22).has_point(p):
				continue
			if p.distance_to(Vector2.ZERO)<68 or (absf(p.x+39)<65 and p.y> -55 and p.y<87):
				continue
			if rng.randf()>0.72:
				continue
			var clear := true
			for q in terrain.trail:
				if p.distance_to(q)<28:
					clear = false
					break
			if clear:
				plant(p)
	initial_trees = trees.size()

func _process(dt):
	super._process(dt)
	if inside:
		return
	var near := at_door() and not home.opened
	if home.glow!=near:
		home.glow = near
		home.queue_redraw()
	var behind := hero.position.y+13<DOOR.y and absf(hero.position.x-DOOR.x)<85 and hero.position.y>DOOR.y-125
	home.modulate.a = move_toward(home.modulate.a,0.48 if behind else 1.0,dt*8)

func at_door() -> bool:
	return not inside and (hero.position+FEET).distance_to(DOOR)<26

func _input(event):
	if not gear.opened and not gear.casting and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_E and at_door() and not home.opened:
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
	return terrain.ground(feet) and not VALLEY.CABIN.grow(5).has_point(feet)

func can_place(p,item):
	if not valid(p) or (inside and item=="Pine"):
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
	elif home.opened and direction.y<0 and absf(feet.x-DOOR.x)<10 and feet.y<=DOOR.y+9 and feet.y>=DOOR.y:
		change_room(true)

func room_state() -> Dictionary:
	var enemies := []
	for dog in dogs:
		if dog.hp>0:
			enemies.append([dog.position,dog.hp,dog.facing])
	var pines := []
	for pine in trees:
		pines.append(pine.position)
	return {"trees":pines,"dogs":enemies,"loot":gear.loot.duplicate()}

func load_room(state: Dictionary):
	for pine in trees:
		pine.free()
	trees.clear()
	for dog in dogs:
		dog.free()
	dogs.clear()
	for p in state.get("trees",[]):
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
	home.inside = inside
	home.position = Vector2.ZERO if inside else DOOR
	home.z_index = 0 if inside else 200+int(DOOR.y)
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
	hero.position = Vector2(0,44) if inside else DOOR+Vector2(0,7)
	load_room(other_room)
	other_room = previous

func snapshot() -> Dictionary:
	var data := room_state()
	data.merge({
		"version":1,"valley":true,"inside":inside,"opened":home.opened,"other_room":other_room,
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
	if not data.has("valley"):
		# Replace the original eight placeholder trees, retaining valid lab additions.
		var old = data.trees.slice(8)
		data.trees = room_state().trees
		for p in old:
			if can_place(p,"Pine"):
				data.trees.append(p)
		for id in data.loot:
			if not valid(data.loot[id]):
				data.loot[id] = Vector2(22,14)
		for dog in data.dogs:
			if not valid(dog[0]):
				dog[0] = Vector2(74,22)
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
