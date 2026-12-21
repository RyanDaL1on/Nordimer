extends SceneTree

func _initialize():
	run.call_deferred()

func capture(title):
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path(title))

func hit(field):
	field.hurt = 0
	field.spear_hit(Vector2.RIGHT)
	field.sort_actors()

func run():
	var field = preload("res://campaign.gd").new()
	root.add_child(field)
	field.set_physics_process(false)
	var gear = field.gear
	gear.slots[6] = gear.HELMET
	assert(gear.transfer(6,0))
	hit(field)
	assert(field.health==2 and field.hero.wear==1)
	assert(gear.transfer(0,6))
	assert(gear.transfer(6,0))
	hit(field)
	assert(field.health==2 and field.hero.helmet and field.hero.wear==2)
	hit(field)
	assert(field.health==1 and field.hero.injured)
	var saved = field.snapshot()
	field.free()
	field = preload("res://campaign.gd").new()
	root.add_child(field)
	field.set_physics_process(false)
	field.resume_game(saved)
	gear = field.gear
	assert(field.hero.wear==2 and field.hero.injured and field.health==1)
	field.hero.aim = Vector2.DOWN
	field.hero.queue_redraw()
	await capture("Injured")
	hit(field)
	assert(field.health==0)
	field._physics_process(1)
	assert(field.inside and field.health==2 and field.hero.position==field.WAKE)
	assert(field.hero.wear==2 and not field.hero.injured)
	field.hurt = 0
	field.hero.modulate = Color.WHITE
	await capture("Interior")
	field.hero.position = gear.loot[gear.BREAD]+Vector2(21,0)
	field.hero.aim = Vector2.LEFT
	gear.pickup()
	gear.eat(6)
	assert(gear.slots[6]==gear.BREAD)
	hit(field)
	var click := InputEventMouseButton.new()
	click.position = gear.hud.POINTS[6]
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	gear.opened = true
	gear.handle(click)
	assert(field.health==1 and gear.slots[6]=="" and gear.loot.size()==1)
	gear.pickup()
	assert(gear.slots[6]==gear.BREAD)
	gear.hud.point_at(click.position)
	var eat := InputEventKey.new()
	eat.physical_keycode = KEY_E
	eat.pressed = true
	gear.handle(eat)
	assert(gear.slots[6]=="" and field.health==2 and not field.hero.injured)
	gear.opened = false
	hit(field)
	hit(field)
	field._physics_process(1)
	assert(field.inside and field.health==2 and field.hero.position==field.WAKE)
	field.free()
	field = preload("res://meadow.gd").new()
	root.add_child(field)
	field.set_physics_process(false)
	for i in 6:
		hit(field)
	assert(field.health==2 and not field.hero.injured)
	field.hero.position = Vector2.ZERO
	field.plant(Vector2(52,13),"Log")
	var dog = field.spawn_tar(Vector2(108,0))
	assert(not dog.clear_line(dog.position,field.hero.position))
	for i in 180:
		dog.tick(0.02)
		if dog.attacking:
			break
	assert(dog.attacking and dog.position.distance_to(field.hero.position)<=32.1)
	field.gear.set_process(false)
	for weapon in field.gear.WEAPONS:
		field.gear.slots[4] = weapon
		field.gear.swing = 0
		field.gear.attack()
		field.gear._process(field.gear.duration*0.35)
		field.hero.queue_redraw()
		if "--preview" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
	print("PASS survival, armor persistence, bread, bed respawn, Flat World and pursuit")
	quit()
