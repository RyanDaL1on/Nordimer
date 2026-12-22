extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var world = preload("res://campaign.gd").new()
	root.add_child(world)
	world.set_physics_process(false)
	var gear = world.gear
	gear.set_process(false)
	assert(world.dogs.size()==44)
	for animal in world.dogs.slice(0,11):
		if animal.get_script()==world.DEER:
			assert(animal.hp==2)
			continue
		assert(animal.patrol.size()==2)
		var start = animal.position
		animal.tick(0.1)
		assert(start!=animal.position and not animal.attacking)
		world.hero.position = start+Vector2(48,0)
		animal.tick(0.05)
		assert(animal.pursuit>0)
		world.hero.position = Vector2.ZERO
	var deer = world.dogs[5]
	deer.position = Vector2(39,0)
	deer.stepping = false
	deer.facing = Vector2.RIGHT
	world.hero.aim = Vector2.RIGHT
	world.hero.queue_redraw()
	world.sort_actors()
	world.camera.zoom = Vector2(2,2)
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path("Deer"))
	gear.slots[4] = "Saber"
	gear.slots[5] = "Axe"
	var click := InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_RIGHT
	gear.handle(click)
	assert(gear.weapon=="Axe" and gear.damage==3)
	gear.swing = 0
	gear.slots[5] = ""
	gear.handle(click)
	assert(not gear.armed and gear.damage==1)
	gear.swing = 0
	click.button_index = MOUSE_BUTTON_LEFT
	gear.handle(click)
	assert(gear.weapon=="Saber")
	gear._process(0.16)
	assert(deer.hp==0 and gear.loot.size()==1)
	deer.hit(1)
	assert(gear.loot.size()==1)
	var data = world.snapshot()
	world.free()
	world = preload("res://campaign.gd").new()
	root.add_child(world)
	world.resume_game(data)
	assert(world.dogs.size()==43 and world.dogs[0].patrol==data.dogs[0][4])
	world.hero.position = Vector2(18,0)
	world.hero.aim = Vector2.RIGHT
	world.gear.pickup()
	assert(world.gear.slots[6]==world.gear.MEAT)
	print("PASS patrol, aggro, hand input, venison, save and reload")
	quit()
