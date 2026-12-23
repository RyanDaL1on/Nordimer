extends SceneTree
var f
func _initialize():
	run.call_deferred()

func snap(title):
	if "--preview" in OS.get_cmdline_user_args():
		f.hero.queue_redraw()
		f.camera.position = f.hero.position
		f.camera.force_update_scroll()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../Images/"+title+".png")

func click_row(i,right=false):
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = f.panel.page_row(i,right).get_center()
	e.pressed = true
	f._input(e)
	e.pressed = false
	f._input(e)

func run():
	f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var g = f.gear
	g.slots[4] = g.SWORD
	await snap("Homes/Moonrise")
	f.hero.position = Vector2(1680,-1750)
	await snap("Homes/Village")
	f.hero.position = Vector2(331,175)
	await snap("World/Watchfire")
	g.slots[6] = "Coin"
	g.slots[7] = "Coin"
	g.slots[8] = "Coin"
	for scroll in ["Fireball scroll","Ice scroll"]:
		var id = 7 if scroll=="Ice scroll" else 8
		f.change_room(true,id)
		f.hero.position = f.relics.SPOTS[id][f.relics.selected[id]]
		assert(f.relics.interact(f))
		f.change_room(false)
		assert(g.tome[g.SCROLLS[scroll]]==1 and g.memory.has(g.SCROLLS[scroll]))
	assert(g.slots.count("Coin")==3)
	await snap("Interface/Discovery")
	g.notice_time = 0
	f.change_room(true)
	var book = f.panel
	f.hero.position = Vector2(81,1)
	f.hero.aim = Vector2.DOWN
	var key = InputEventKey.new()
	key.physical_keycode = KEY_E
	key.pressed = true
	f._input(key)
	assert(book.visible and book.mode=="House book")
	for i in [0,1]:
		click_row(i)
		click_row(2-i,true)
	assert(g.memory==["","Ice","Fireball"])
	await snap("Interface/Tome")
	click_row(1,true)
	assert(g.memory[1]=="" and g.tome.Ice==1)
	book.hide()
	book.start("Furnisher")
	await snap("Interface/MenderRanks")
	book.buy(0)
	book.buy(0)
	book.buy(0)
	assert(book.bench_level()==3 and g.slots.count("Coin")==1)
	book.hide()
	var data = f.snapshot()
	f.resume_game(data)
	assert(g.memory[2]=="Fireball" and g.tome.Ice==1 and book.bench_level()==3)
	data.erase("tome")
	data.erase("gate_revision")
	data.runes = [1,3,2]
	data.lamps = [true,true,true]
	data.slots[6] = "Ice scroll"
	f.resume_game(data)
	assert(g.tome.Ice==1 and g.slots[6]=="" and g.tome.Fireball==1)
	assert(f.vault.open(0) and f.vault.open(1))
	g.notice_time = 0
	f.vault.runes = [1,1,1]
	f.vault.lamps = f.vault.START.duplicate()
	f.change_room(false)
	f.change_room(true,7)
	f.hero.position = Vector2(-38,-46)
	f.hero.aim = Vector2.DOWN
	f.hero.position = Vector2(64,-710)
	await snap("Dungeons/CryptExit")
	f.change_room(false)
	f.change_room(true,8)
	f.hero.position = Vector2(0,-405)
	await snap("Dungeons/Runes")
	f.hero.position = Vector2(-244,-164)
	await snap("Dungeons/SpikeHall")
	f.hero.position = Vector2(0,-970)
	await snap("Dungeons/Lamps")
	f.hero.position = Vector2(64,-1250)
	await snap("Dungeons/VaultExit")
	print("PASS full pockets, tome learning, memory editing, mender cap and legacy saves")
	quit()
