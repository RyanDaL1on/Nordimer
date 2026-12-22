extends SceneTree

const MAP = preload("res://campaign.gd")
var field

func _initialize():
	run.call_deferred()

func capture(title):
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image()
		if title=="Overview":
			var side = frame.get_height()
			frame = frame.get_region(Rect2i((frame.get_width()-side)/2,0,side,side))
		frame.save_png(preload("res://preview_path.gd").path(title))

func run():
	field = MAP.new()
	root.add_child(field)
	field.set_physics_process(false)
	await capture("Homestead")
	field.gear.slots[4] = field.gear.SWORD
	field.gear.slots[5] = field.gear.SWORD
	field.hero.aim = Vector2(1,-1).normalized()
	field.hero.queue_redraw()
	field.camera.position = Vector2(-565,field.terrain.north(-565)+45)
	await capture("Mountains")
	field.camera.position = Vector2.ZERO
	await capture("Dual")
	field.gear.slots[4] = ""
	field.gear.slots[5] = ""
	assert(field.village.size()==6)
	for p in field.terrain.trail:
		if p.distance_to(field.DOOR)>10:
			assert(field.valid(p-field.FEET))
		for tree in field.trees:
			assert(tree.position.distance_to(p)>23)
	assert(not field.valid(Vector2(4200,0)))
	assert(not field.valid(Vector2(0,2650)))
	assert(not field.valid(Vector2(-3600,0)))
	assert(not field.valid(Vector2(0,-5500)))
	assert(field.terrain.trail[-1].distance_to(field.sites.bridge)<50)
	assert(field.terrain.road.get_baked_length()>5100)
	var cave = field.VALLEY.CAVE
	assert(field.valid(cave) and not field.valid(cave-Vector2(0,80)))
	for side in [-1,1]:
		assert(not field.valid(cave+Vector2(side*205,0)))
	for j in 32:
		var edge = Vector2.RIGHT.rotated(TAU*j/32)*Vector2(206,161)
		if edge.y<0 or absf(edge.x)>36:
			assert(not field.valid(cave+edge-field.FEET))
	assert(field.travel(cave+Vector2(0,225),Vector2(0,-222)).distance_to(cave)<5)
	field.hero.position = cave+Vector2(0,68)
	field.camera.position = cave
	await capture("Hollow")
	field.hero.position = field.DOOR+Vector2(18,-13)
	field.advance(0.2,Vector2.LEFT,false,false)
	assert(not field.inside and field.at_door())
	field.hero.aim = Vector2.LEFT
	field._process(0.2)
	assert(field.home.glow)
	var e := InputEventKey.new()
	e.pressed = true
	e.physical_keycode = KEY_E
	field._input(e)
	assert(field.home.opened and not field.inside)
	field.advance(0.12,Vector2.LEFT,false,false)
	assert(field.inside and field.trees.is_empty())
	await capture("Interior")
	var saved = field.snapshot()
	saved.erase("large_valley")
	saved.other_room.trees.append([Vector2(154,-29),"Stump"])
	saved.other_room.loot["Coin|legacy"] = Vector2(53,27)
	field.free()
	field = MAP.new()
	root.add_child(field)
	field.set_physics_process(false)
	field.resume_game(saved)
	assert(field.inside and field.home.opened)
	field.advance(0.32,Vector2.DOWN,false,false)
	assert(not field.inside and field.trees.size()>25)
	assert(field.trees[-1].kind=="Stump" and field.gear.loot.has("Coin|legacy"))
	for view in [["River",Vector2(3650,0)],["Narrows",Vector2(3090,-1920)],["Candleville",field.terrain.TOWN],["Trail",Vector2(440,-260)]]:
		field.hero.position = view[1]
		field.camera.position = view[1]
		field.hero.queue_redraw()
		await capture(view[0])
	field.hero.position = field.village[0].position+Vector2(19,18)
	field.camera.position = field.hero.position
	field._process(0.1)
	assert(field.hero.z_index>field.village[0].z_index)
	await capture("Perspective")
	field.hero.position = Vector2.ZERO
	field.camera.position = Vector2.ZERO
	field.lab.show()
	field.lab.page = 3
	field.lab.shelf = 1
	for i in 5:
		field.gear.loot[field.gear.WEAPONS[i]] = Vector2(-32+i*31,26)
	field.gear.queue_redraw()
	await capture("LabView")
	field.lab.hide()
	field.hero.position = Vector2(300,-1530)
	field.camera.position = field.hero.position
	field.tuning["Zoom"] = 0.032
	field._physics_process(0.01)
	field.camera.force_update_scroll()
	await capture("Overview")
	print(field.trees.size()," scenery objects, ",roundi(field.terrain.road.get_baked_length())," trail pixels")
	print("PASS valley boundaries, door glow, entry, saved interior and exit")
	quit()
