extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	assert(f.night.candles.size()>20)
	for pair in [["Enid",f.trails.POINTS[0]],["Venn",f.trails.POINTS[6]],["Blue",Vector2(-617,-2640)],["Amber",Vector2(1850,380)],["Road",Vector2(760,-695)]]:
		f.hero.position = pair[1]+Vector2(45,10)
		f.camera.position = pair[1]
		f.camera.force_update_scroll()
		f._process(0.01)
		f.night._process(0.01)
		assert(f.night.candles.any(func(c): return c.visible))
		if "--preview" in OS.get_cmdline_user_args():
			await process_frame
			await RenderingServer.frame_post_draw
			var im = root.get_texture().get_image()
			im.resize(480,270,Image.INTERPOLATE_NEAREST)
			im.save_png("res://../Images/World/Night"+pair[0]+".png")
	print("PASS route lights and camp visibility")
	quit()
