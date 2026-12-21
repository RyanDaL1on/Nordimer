extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var field = load("res://meadow.tscn").instantiate()
	root.add_child(field)
	field.set_physics_process(false)
	var gear = field.gear
	gear.set_process(false)
	var hero = field.hero
	hero.aim = Vector2.RIGHT
	var dog = field.spawn_tar(Vector2(32,0))
	var outside = field.spawn_tar(Vector2(43,0))
	var behind = field.spawn_tar(Vector2(-15,0))
	var wide = field.spawn_tar(Vector2(12,18))
	gear.slots[4] = gear.SWORD
	gear.attack()
	gear._process(0.12)
	assert(dog.hp==2 and dog.flash>0)
	assert(outside.hp==4 and behind.hp==4 and wide.hp==4)
	gear._process(0.25)
	assert(dog.hp==2)
	gear.attack()
	gear._process(0.4)
	assert(dog.hp==0)
	field.tick_dogs(0.3)
	assert(field.dogs.size()==3)
	gear.slots[4] = ""
	hero.aim = Vector2.LEFT
	behind.position = Vector2(-16,0)
	for i in 4:
		gear.attack()
		gear._process(0.3)
		assert(behind.hp==3-i)
	outside.position = Vector2(30,0)
	outside.tick(0.6)
	assert(outside.attacking)
	hero.position.y = 12
	outside.tick(0.7)
	assert(field.hurt==0)
	hero.position = Vector2.ZERO
	outside.tick(0.5)
	outside.tick(0.6)
	outside.tick(0.7)
	assert(field.hurt>0 and hero.position.x<0)
	print("Combat passed: cone limits, single hits, 2 swings, 4 punches, dodge and thrust")
	if "--preview" in OS.get_cmdline_user_args():
		for enemy in field.dogs:
			enemy.hide()
		hero.position = Vector2.ZERO
		hero.aim = Vector2.RIGHT
		hero.queue_redraw()
		gear.slots[5] = gear.SWORD
		gear.attack()
		gear._process(0.09)
		var target = field.spawn_tar(Vector2(27,15))
		target.tick(0.1)
		var attacker = field.spawn_tar(Vector2(-18,30))
		attacker.facing = Vector2.RIGHT
		attacker.attacking = true
		attacker.clock = 0.755
		field.sort_actors()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path("Combat"))
	quit()
