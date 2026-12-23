extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var w = f.wilds
	var before = f.capacity()
	for j in [1,0,1,2]:
		f.hero.position = w.SITES[0]+w.LAMPS[j]+Vector2(0,8)
		assert(f.valid(f.hero.position))
		assert(w.use(f))
	assert(f.capacity()==before+10)
	var approach = w.SITES[2]+Vector2(0,95)
	assert(f.travel(approach,Vector2(0,-95)).distance_to(w.SITES[2])<1)
	for i in range(1,4):
		f.hero.position = w.SITES[i]
		assert(f.valid(f.hero.position))
		assert(w.use(f))
	var save = f.snapshot()
	f.resume_game(save)
	assert(w.state==[3,1,1,1])
	f.hero.position = w.SITES[0]
	f.gear.lantern = 30
	assert(w.use(f) and f.gear.loot.has("Ruby|seal"))
	f.gear.loot.erase("Ruby|seal")
	assert(w.use(f) and not f.gear.loot.has("Ruby|seal"))
	f.trails.page.hide()
	f.camera.position = f.hero.position
	f.camera.force_update_scroll()
	f._process(0.01)
	assert(w.tiles.size()==9)
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		var im = root.get_texture().get_image()
		im.resize(480,270)
		im.save_png("res://../Images/World/Vigil.png")
		f.gear.notice_time = 0
		f.gear.lantern = 0
		var places = {"GiantsRest":w.SITES[1],"Drowned":w.SITES[2],"RedGraves":f.CRYPT.GATE+Vector2(0,68),"Rod":f.trails.POINTS[7]}
		for label in places:
			f.hero.position = places[label]+Vector2(0,46)
			f.camera.position = places[label]-Vector2(0,43 if label=="GiantsRest" else 15)
			f.camera.force_update_scroll()
			f._process(0.01)
			await process_frame
			await RenderingServer.frame_post_draw
			im = root.get_texture().get_image()
			im.resize(480,270,Image.INTERPOLATE_NEAREST)
			im.save_png("res://../Images/World/"+label+".png")
	print("PASS monastery, relics and persistence")
	quit()
