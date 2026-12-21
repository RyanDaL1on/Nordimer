extends SceneTree

const MAP = preload("res://campaign.gd")
var field

func _initialize():
	run.call_deferred()

func capture(title):
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path(title))

func mouse(p,pressed):
	var e = InputEventMouseButton.new()
	e.position = p
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	field._input(e)

func use():
	var e = InputEventKey.new()
	e.pressed = true
	e.physical_keycode = KEY_E
	field._input(e)

func run():
	field = MAP.new()
	root.add_child(field)
	field.set_physics_process(false)
	await capture("Night")
	field.camera.position = Vector2(440,-260)
	await capture("Road")
	var legacy = field.snapshot()
	for key in ["room_id","rooms","chest","upgrades"]:
		legacy.erase(key)
	field.resume_game(legacy)
	assert(field.chest.size()==10 and field.upgrades.is_empty())
	field.change_room(true)
	await capture("Home")
	var panel = field.panel
	var g = field.gear
	g.slots[0] = g.BROKEN
	g.sync_helmet()
	field.hero.position = Vector2(-5,-15)
	field.hero.aim = Vector2.UP
	use()
	assert(panel.visible and panel.mode=="Mending bench")
	mouse(panel.slot(0).get_center(),true)
	mouse(panel.WORK.get_center(),false)
	panel.tick(4.9)
	assert(g.slots[0]==g.BROKEN)
	await capture("Mend")
	panel.tick(0.2)
	assert(g.slots[0]==g.HELMET and field.hero.wear==0)
	panel.hide()
	field.hero.position = Vector2(72,-13)
	g.slots[6] = g.MEAT
	use()
	assert(panel.mode=="Kitchenette")
	panel.drop(0,-2)
	assert(panel.source==-1)
	panel.drop(6,-2)
	panel.tick(2)
	var cancel = InputEventKey.new()
	cancel.keycode = KEY_ESCAPE
	cancel.pressed = true
	field._input(cancel)
	assert(not panel.visible and g.slots[6]==g.MEAT)
	use()
	panel.drop(6,-2)
	panel.tick(5)
	assert(g.slots[6]==g.COOKED)
	field.health = 1
	g.eat(6)
	assert(field.health==2 and g.slots[6]=="")
	panel.hide()
	field.hero.position = Vector2(-84,20)
	field.hero.aim = Vector2.DOWN
	use()
	assert(panel.mode=="Chest" and field.chest.size()==10)
	panel.drop(9,0)
	assert(g.slots[0]==g.HELMET and field.chest[0]=="Coin")
	panel.drop(0,12)
	assert(g.slots[0]=="" and field.chest[3]==g.HELMET)
	for i in 3:
		panel.drop(9+i,6+i)
	await capture("Storage")
	panel.hide()
	field.hero.position = Vector2(81,1)
	use()
	assert(panel.mode=="House book")
	panel.hide()
	field.other_room.dogs.clear()
	field.health = 1
	field.hero.position = field.WAKE
	field.hero.aim = Vector2.LEFT
	use()
	assert(panel.mode=="Bed")
	mouse(panel.REST.get_center(),true)
	assert(field.health==2 and field.other_room.dogs.size()==17)
	field.change_room(false)
	for id in [1,2,3,6]:
		var door = field.terrain.buildings[id]
		field.hero.position = door+Vector2(18,-13)
		field.hero.aim = Vector2.LEFT
		use()
		field.advance(0.12,Vector2.LEFT,false,false)
		assert(field.inside and field.room_id==id)
		await capture("Room"+str(id))
		if id==1:
			field.hero.position = Vector2(0,-4)
			field.hero.aim = Vector2.UP
			use()
			assert(panel.mode=="Furnisher")
			for i in 3:
				mouse(panel.offer(i).get_center(),true)
				mouse(panel.offer(i).get_center(),true)
			assert(field.chest.size()==15 and g.slots.count("Coin")==0)
			panel.hide()
		else:
			assert(field.decor.target()=="")
		var data = field.snapshot()
		field.free()
		field = MAP.new()
		root.add_child(field)
		field.set_physics_process(false)
		field.resume_game(data)
		assert(field.room_id==id and field.chest[3]=="Iron helmet" and field.upgrades.size()==3)
		field.hero.position = Vector2(0,44)
		field.advance(0.32,Vector2.DOWN,false,false)
		assert(not field.inside and field.hero.position==door+Vector2(22,-13))
	field.change_room(true)
	field.panel.start("Kitchenette")
	field.gear.slots[6] = field.gear.MEAT
	field.panel.drop(6,-2)
	field.panel.tick(3)
	assert(field.gear.slots[6]==field.gear.COOKED)
	assert(field.gear.loot.has(field.gear.BREAD))
	print("PASS stations, sleep, shops, upgrades, room persistence")
	quit()
