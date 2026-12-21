extends SceneTree

func _initialize():
	run.call_deferred()

func capture(name):
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path(name))

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var deer = f.dogs[5]
	deer.position = Vector2(35,0)
	deer.tick(0.1)
	assert(is_equal_approx(deer.position.distance_to(Vector2(35,0)),8.8))
	for i in 3:
		deer.tick(0.1)
	var old = deer.position
	deer.tick(0.1)
	assert(deer.rest>2 and is_equal_approx(deer.position.distance_to(old),5.6))
	var g = f.gear
	g.set_process(false)
	assert(f.stamina==75 and is_equal_approx(f.camera.zoom.x,1.15))
	g.loot[g.MEAT] = Vector2(-16,4)
	g.closest()
	await capture("Balance")
	g.loot.clear()
	for pair in [["",2],[g.SWORD,15],["Rapier",15],["Saber",15],["Frostbrand",15],["Foil",15],["Axe",10]]:
		g.slots[4] = pair[0]
		f.stamina = 75
		var before = f.stamina
		g.attack(4)
		g.attack(4)
		assert(f.stamina==before-pair[1] and f.recovery==1)
		g._process(0.6)
	f.stamina = 9
	g.attack(4)
	assert(f.stamina==9 and g.swing==0)
	g.slots[0] = g.BROKEN
	g.sync_helmet()
	g.drop_item(0)
	assert(not f.hero.helmet)
	g.pickup()
	assert(g.slots[6]==g.BROKEN)
	for zoom in [1.15,2.0,0.75]:
		f.camera.zoom = Vector2.ONE*zoom
		f.camera.position = Vector2(21,5)
		f.camera.force_update_scroll()
		var transform = f.get_canvas_transform()
		var edge = transform.affine_inverse()*Vector2(480,135)
		g.shots = [[edge-Vector2(10,0),Vector2.RIGHT,"fireball"]]
		g._process(0.01)
		assert(g.shots.size()==1)
		g._process(0.05)
		assert(g.shots.is_empty() and g.puffs.size()==1)
		g._process(0.3)
		assert(g.puffs.is_empty())
	f.lab.restore()
	g.slots[6] = "Coin"
	g.slots[7] = "Coin"
	g.slots[8] = "Coin"
	f.panel.start("Furnisher")
	await capture("BedShop")
	for i in 3:
		f.panel.buy(3)
		assert(f.capacity()==90+i*15)
	g.slots[6] = "Coin"
	f.panel.buy(3)
	f.lab.restore()
	assert(g.slots[6]=="Coin" and f.stamina==120 and f.tuning["Capacity"]==75)
	f.panel.hide()
	var data = f.snapshot()
	f.resume_game(data)
	assert(f.capacity()==120 and f.stamina==120)
	data.erase("bed_level")
	data.tuning["Capacity"] = 100
	data.stamina = 80
	data.tuning["Walk speed"] = 84
	data.tuning["Sprint speed"] = 130
	f.resume_game(data)
	assert(f.capacity()==75 and f.stamina==60 and f.tuning["Walk speed"]==67 and f.tuning["Sprint speed"]==130)
	f.change_room(true,7)
	f.hero.position = Vector2(43,-689)
	f.camera.position = Vector2(0,-706)
	f.camera.force_update_scroll()
	await capture("Stairs")
	print("PASS deer bursts, melee energy, armor drops, fireball limits, bed tiers and legacy tuning")
	quit()
