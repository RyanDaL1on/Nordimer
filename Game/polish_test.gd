extends SceneTree

func _initialize():
	run.call_deferred()

func capture(title):
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		var im = root.get_texture().get_image()
		im.resize(720,405,Image.INTERPOLATE_LANCZOS)
		im.save_png("res://../Images/Interface/"+title+".png")

func run():
	var menu = preload("res://title.gd").new()
	root.add_child(menu)
	await capture("ScriptMenu")
	menu.free()
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var g = f.gear
	var panel = f.panel
	assert(g.stacks.count(f.chest,0,1)==3)
	panel.start("Chest")
	panel.drop(9,6)
	assert(g.stacks.count(g.slots,6)==3)
	g.slots[7] = g.SWORD
	g.slots[8] = g.SWORD
	g.loot["Coin|stack"] = f.hero.position
	g.near = "Coin|stack"
	g.pickup()
	assert(g.stacks.count(g.slots,6)==4 and g.slots.count(g.SWORD)==2)
	assert(not g.stacks.exchange(g.slots,[6],g.SWORD))
	panel.drop(6,9)
	panel.drop(9,6)
	assert(g.stacks.count(g.slots,6)==4)
	panel.buy(0)
	assert(g.stacks.count(g.slots,6)==3)
	await capture("StackChest")
	panel.hide()
	panel.start("Ruins")
	panel.drop(6,10)
	assert(g.slots[6]=="" and g.stacks.count(f.ruin_chest,1,2)==5)
	panel.drop(10,6)
	assert(g.stacks.count(g.slots,6)==5)
	g.stacks.take(g.slots,6)
	g.stacks.take(g.slots,6)
	panel.hide()
	var data = f.snapshot().duplicate(true)
	f.resume_game(data)
	assert(g.stacks.count(g.slots,6)==3)
	g.drop_item(6)
	assert(g.stacks.count(g.slots,6)==2)
	g.tome = {"Ice":1,"Fireball":1,"Ward":0,"Lantern":0}
	g.memory = ["Ice","Fireball",""]
	panel.start("House book")
	await capture("ScriptTome")
	panel.start("Mending bench")
	await capture("ScriptBench")
	panel.hide()
	for i in [0,4]:
		f.hero.position = f.trails.POINTS[i]+Vector2(0,12)
		f.camera.position = f.hero.position
		f.camera.force_update_scroll()
		f._process(0.01)
		await capture("EnidGlow" if i==0 else "BellSeal")
	var total = f.dogs.size()
	f.hero.position = f.ambush.BEND
	f.camera.position = f.hero.position
	f.camera.force_update_scroll()
	f.ambush.check(f)
	assert(f.dogs.size()==total+3 and f.dogs[-1].get_script()==f.ARCHER)
	assert(f.dogs[-2].get_script()==f.TAR and f.dogs[-3].get_script()==f.TAR)
	f.resume_game(f.snapshot().duplicate(true))
	f.ambush.check(f)
	assert(f.dogs.size()==total+3)
	for j in 28:
		f.tick_dogs(0.02)
	f._process(0.01)
	for i in [1,2,3]:
		var enemy = f.dogs[-i]
		assert(enemy.position.distance_to(f.ambush.COVER[3-i]+Vector2(0,-34))>15)
	await capture("FrostAmbush")
	for j in 100:
		f.tick_dogs(0.02)
	assert(not f.arrows.is_empty())
	assert(f.dogs[-2].attacking or f.dogs[-2].clock<0)
	var legacy = f.snapshot().duplicate(true)
	legacy.erase("stacks")
	legacy.slots[6] = "Bread slice"
	legacy.slots[7] = "Bread slice"
	legacy.slots[8] = "Bread slice"
	f.resume_game(legacy)
	assert(g.stacks.count(g.slots,6)==3 and g.slots[7]=="")
	f.health = 1
	g.eat(6)
	assert(g.stacks.count(g.slots,6)==2 and f.health==2)
	print("PASS stack economy and persistence, single ambush and attacks")
	quit()
