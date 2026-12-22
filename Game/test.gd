extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var field = load("res://meadow.tscn").instantiate()
	root.add_child(field)
	field.set_physics_process(false)
	var dt := 1.0/60
	for i in 10:
		field.advance(dt,Vector2.RIGHT,false,false)
	assert(is_equal_approx(field.hero.position.x,67.0/6))
	assert(field.camera.position == field.hero.position.round())
	for i in 10:
		field.advance(dt,Vector2.DOWN,false,i==0)
	assert(is_equal_approx(field.hero.position.y,200.0/6))
	assert(field.camera.position.y>0 and field.stamina==50)
	for i in 160:
		field.advance(dt,Vector2.RIGHT,true,false)
	assert(field.hero.tired and field.hero.position.x<324)
	for i in 240:
		field.advance(dt,Vector2.RIGHT,false,false)
	assert(field.hero.position.x==324)
	for i in 390:
		field.advance(dt,Vector2.ZERO,false,false)
	assert(not field.hero.tired and field.stamina==75)
	assert(field.center==field.hero.position)
	print("Movement tests passed")
	for facing in 8:
		for offset in [-22.49,0,22.49]:
			var aim := Vector2.RIGHT.rotated(deg_to_rad(facing*45.0+offset))
			assert(field.hero.sector(aim)==facing)
		for walking in 8:
			field.hero.position = Vector2.ZERO
			field.hero.aim = Vector2.RIGHT.rotated(facing*TAU/8)
			field.advance(dt,Vector2.RIGHT.rotated(walking*TAU/8),false,false)
			assert(field.hero.sector(field.hero.aim)==facing)
			assert(field.hero.sector(field.hero.travel)==walking)
			field.hero.phase = PI/2
			var lead = field.hero.leg_pose(1,field.hero.travel)[2]
			field.hero.phase = PI*1.5
			var trail = field.hero.leg_pose(1,field.hero.travel)[2]
			assert((lead-trail).dot(field.hero.travel)>3.5)
	field.hero.aim = Vector2.DOWN
	field.hero.moving = false
	print("All 64 aim and movement pairs passed")
	if "--preview" in OS.get_cmdline_user_args():
		field.hero.position = Vector2.ZERO
		field.camera.position = Vector2.ZERO
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path("Preview"))
	quit()
