extends SceneTree

var field
var gear

func _initialize():
	run.call_deferred()

func press(key):
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = key
	e.physical_keycode = key
	field._input(e)

func click_slot(index,down):
	var e := InputEventMouseButton.new()
	e.position = gear.hud.POINTS[index]
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	field._input(e)

func capture(file):
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path(file))

func run():
	field = load("res://meadow.tscn").instantiate()
	root.add_child(field)
	field.set_physics_process(false)
	gear = field.gear
	press(KEY_E)
	press(KEY_F)
	assert(not gear.casting and gear.loot.size()==3 and gear.cast_help>0)
	field.hero.position = gear.loot[gear.SWORD]+Vector2.RIGHT*24
	field.hero.aim = Vector2.RIGHT
	gear.closest()
	assert(gear.near==gear.SWORD)
	press(KEY_E)
	assert(gear.slots[6]==gear.SWORD)
	field.hero.aim = Vector2.LEFT
	field.hero.position = gear.loot[gear.SCROLL]+Vector2(21,0)
	press(KEY_E)
	assert(gear.slots[7]=="" and gear.tome.Fireball==1 and gear.memory[0]=="Fireball")
	field.practice_book.start("House book")
	for r in [field.practice_book.page_row(0),field.practice_book.page_row(0,true)]:
		field.practice_book.cursor = r.get_center()
		field.practice_book.read_book()
		assert(gear.memory[0]=="Fireball")
	field.practice_book.hide()
	assert(gear.memory[0]=="Fireball")
	press(KEY_I)
	assert(gear.opened)
	click_slot(6,true)
	click_slot(4,false)
	assert(gear.slots[4]==gear.SWORD and gear.slots[6]=="")
	click_slot(4,true)
	click_slot(4,false)
	click_slot(5,true)
	click_slot(5,false)
	assert(gear.slots[5]==gear.SWORD)
	assert(not gear.transfer(5,0))
	assert(gear.slots[7]=="")
	for i in 4:
		gear.slots[8] = gear.EQUIPMENT[i]
		assert(gear.transfer(8,i))
		assert(gear.transfer(i,8))
	gear.slots[8] = ""
	press(KEY_I)
	field.hero.position = gear.loot[gear.HELMET]+Vector2(21,0)
	press(KEY_E)
	assert(gear.slots[6]==gear.HELMET)
	press(KEY_I)
	click_slot(6,true)
	click_slot(0,false)
	assert(field.hero.helmet)
	assert(gear.transfer(0,6) and not field.hero.helmet)
	assert(gear.transfer(6,0) and field.hero.helmet)
	gear.hud.reset()
	await capture("Inventory")
	press(KEY_I)
	for slot in [4,5]:
		for direction in 16:
			field.hero.aim = Vector2.RIGHT.rotated(direction*TAU/16)
			field.hero.moving = true
			for frame in 8:
				field.hero.phase = frame*TAU/8
				field.hero.travel = Vector2.RIGHT.rotated(frame*TAU/8)
				var pose: Transform2D = gear.held_pose(slot)
				assert((-pose.y).is_equal_approx(field.hero.aim))
				assert(pose.origin.is_equal_approx(field.hero.position+field.hero.hand_position(slot)))
	field.hero.moving = false
	field.hero.aim = Vector2.LEFT
	field.hero.position = Vector2.ZERO
	field.hero.queue_redraw()
	await capture("Sword")
	var attack := InputEventMouseButton.new()
	attack.button_index = MOUSE_BUTTON_RIGHT
	attack.pressed = true
	field._input(attack)
	assert(gear.swing>0)
	press(KEY_F)
	press(KEY_Q)
	assert(not gear.casting and gear.smoke==1.45 and gear.shots.is_empty())
	field.advance(0.05,Vector2.RIGHT,false,false)
	assert(field.hero.position.x>gear.smoke_origin.x)
	gear._process(1.0)
	assert(gear.smoke>0)
	press(KEY_F)
	assert(gear.casting)
	field.hero.aim = Vector2.LEFT
	for letter in "FIREBALL":
		press(letter.unicode_at(0))
	assert(not gear.casting and gear.shots.size()==1 and not gear.opened)
	var x = gear.shots[0][0].x
	gear._process(0.2)
	assert(gear.shots[0][0].x<x)
	gear._process(3)
	assert(gear.shots.is_empty())
	gear.slots[6] = ""
	gear.loot["Ice scroll"] = field.hero.aim_point()
	gear.pickup()
	assert(gear.tome.Ice==1)
	gear.memory[1] = "Ice"
	gear.tome.Ice = 1
	press(KEY_F)
	for letter in "ICE":
		press(letter.unicode_at(0))
	var dog = field.spawn_tar(field.hero.position+Vector2.LEFT*26)
	gear._process(0.05)
	assert(dog.frozen>0 and dog.hp==3)
	for weapon in gear.WEAPONS:
		assert(gear.fits(weapon,4) and gear.fits(weapon,5))
		field.stamina = 75
		gear.slots[4] = weapon
		gear.swing = 0
		gear.attack()
		assert(gear.armed and gear.weapon==weapon)
	for i in 8:
		var angle := i*PI/4+PI/2
		var edge: Vector2 = gear.axe_pixel(8,7,angle)
		var socket: Vector2 = gear.axe_pixel(4,4,angle)
		assert((edge-socket).rotated(angle).y>0)
	print("Pickup, slot restrictions, both hands, sword, fizzle Fireball, Ice and weapons passed")
	quit()
