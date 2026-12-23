extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	for kind in 2:
		var b = f.dogs[14+kind*3]
		assert(b.kind==kind)
		b.position = Vector2(0,45)
		b.home = b.position
		f.hero.position = Vector2(35,45)
		b.tick(0.5)
		assert(b.attacking)
		f.hero.position.y += 45
		for j in 18:
			b.tick(0.06)
		assert(not b.attacking and f.health==2)
		b.hit(3)
		assert(b.hp==0)
	var data = f.snapshot()
	f.resume_game(data)
	assert(f.dogs.size()==44 and f.dogs[17].kind==1)
	assert(f.gear.loot.keys().filter(func(k): return k.begins_with("Fang|wild")).is_empty())
	f.hero.position = Vector2(0,65)
	f.dogs[17].position = Vector2(50,65)
	f.dogs[15].position = Vector2(-50,65)
	f.camera.position = f.hero.position
	f.camera.force_update_scroll()
	f._process(0.01)
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../Images/World/Beasts.png")
	print("PASS two ambush types, dodge, no junk drops and persistence")
	quit()
