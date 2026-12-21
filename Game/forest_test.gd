extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var field = load("res://meadow.tscn").instantiate()
	root.add_child(field)
	field.set_physics_process(false)
	field.gear.set_process(false)
	var tree = field.trees[9]
	var center: Vector2 = tree.position-Vector2(0,13)
	var blocked = field.travel(center+Vector2.DOWN*20,Vector2.UP*70)
	assert(blocked.is_equal_approx(center+Vector2.DOWN*11))
	var behind := center+Vector2.UP*15
	assert(field.travel(behind+Vector2.LEFT*12,Vector2.RIGHT*24).is_equal_approx(behind+Vector2.RIGHT*12))
	field.hero.position = behind
	field.sort_actors()
	tree._process(1)
	assert(tree.z_index>field.hero.z_index and tree.modulate.a<1)
	field.hero.position = blocked
	tree._process(1)
	assert(tree.modulate.a==1)
	field.hero.aim = Vector2.RIGHT
	field.gear.attack()
	field.gear._process(0.095)
	assert(field.hero.punch>0)
	field.camera.position = center
	field.hero.queue_redraw()
	for pine in field.trees:
		pine._process(1)
	print("Trunk block, canopy clearance, fade, and punch passed")
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path("Forest"))
	quit()
