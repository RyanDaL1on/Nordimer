extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var stage := Node2D.new()
	root.add_child(stage)
	var bg := ColorRect.new()
	bg.color = Color("121626")
	bg.size = Vector2(480,270)
	stage.add_child(bg)
	for i in 4:
		var x = 60+120*i
		var title := Label.new()
		title.position = Vector2(x-56,10)
		title.size = Vector2(112,20)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size",12)
		title.modulate = Color("f4d296")
		title.text = ["A   Watchman","B   Red Guard","C   Hollow Watch","D   Oathkeeper"][i]
		stage.add_child(title)
		for size in [3,1]:
			var ground := ColorRect.new()
			ground.position = Vector2(x-58,32 if size==3 else 193)
			ground.size = Vector2(116,151 if size==3 else 54)
			ground.color = Color("394253")
			stage.add_child(ground)
			var actor = preload("res://skeleton_art.gd").new()
			actor.design = i
			actor.position = Vector2(x+size,161 if size==3 else 238)
			actor.scale = Vector2.ONE*size
			stage.add_child(actor)
	await process_frame
	await RenderingServer.frame_post_draw
	var sheet = root.get_texture().get_image()
	sheet.resize(1440,810,Image.INTERPOLATE_NEAREST)
	sheet.save_png(preload("res://preview_path.gd").path("Skeletons"))
	quit()
