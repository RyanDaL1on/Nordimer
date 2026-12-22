extends SceneTree
const MAP = preload("res://campaign.gd")
var field

func _initialize():
	run.call_deferred()

func capture(title,p):
	if "--preview" in OS.get_cmdline_user_args():
		field.camera.position = p
		field.camera.force_update_scroll()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path(title))

func walk(dest):
	for i in 300:
		var offset = dest-field.hero.position
		if offset.length()<1:
			return
		field.advance(minf(offset.length()/field.tuning["Walk speed"],0.05),offset.normalized(),false,false)
	assert(false,"Blocked on route to "+str(dest))

func run():
	field = MAP.new()
	root.add_child(field)
	field.set_physics_process(false)
	var legacy = field.snapshot()
	legacy.erase("crypt_valley")
	legacy.position = MAP.CRYPT.GATE-Vector2(0,43)
	legacy.trees.append(Vector2(113,136))
	legacy.loot["Ruby"] = MAP.CRYPT.GATE-Vector2(0,18)
	field.resume_game(legacy)
	assert(field.valid(field.hero.position) and field.valid(field.gear.loot.Ruby))
	assert(field.trees[-1].position==Vector2(113,136))
	field.gear.loot.erase("Ruby")
	field.hero.position = Vector2.ZERO
	var g = field.gear
	var cursor = InputEventMouseMotion.new()
	g.opened = true
	g.memory[1] = "Ice"
	g.slots[0] = g.DENTED
	g.slots[6] = "Coin"
	for pair in [[Vector2(240,61),g.DENTED+"   Lv. 1"],[Vector2(403,88),"Coin"],[Vector2(77,135),"Ice"],[Vector2(77,96),""]]:
		cursor.position = pair[0]
		g.hud.pointer(cursor)
		assert(g.hud.hover_name()==pair[1])
	cursor.position = Vector2(240,61)
	g.hud.pointer(cursor)
	await capture("InventoryNames",Vector2.ZERO)
	g.opened = false
	g.slots[6] = ""
	field.hero.position = MAP.CRYPT.GATE+Vector2(0,32)
	await capture("SkullGate",Vector2(0,-385))
	field.advance(0.65,Vector2.UP,false,false)
	assert(field.room_id==7 and field.dogs.size()==8)
	for guard in field.dogs:
		assert(guard.get_script()==MAP.WATCH and field.valid(guard.position))
	await capture("CryptHall",Vector2(0,-20))
	var first = field.dogs[0]
	field.hero.position = first.position+Vector2(25,0)
	first.tick(0.5)
	assert(first.attacking)
	assert(first.blocks(field.hero.position))
	assert(not first.blocks(first.position+Vector2.UP*25))
	g.heading = Vector2.LEFT
	g.reach = 42
	g.damage = 2
	g.strike()
	assert(first.hp==4)
	first.tick(0.7)
	assert(not first.blocks(field.hero.position) and field.health==1)
	assert(g.slots[0]==g.BROKEN)
	g.slots[4] = g.SWORD
	field.hero.aim = Vector2.LEFT
	for i in 2:
		if i==1:
			field.hero.position = first.position+Vector2.LEFT*25
			field.hero.aim = Vector2.RIGHT
		g.swing = 0
		g.attack(4)
		g._process(0.16)
	assert(first.hp==0)
	g._process(0.4)
	g.slots[4] = ""
	field.hero.position = Vector2(0,73)
	for side in [-1,1]:
		walk(Vector2(0,-60))
		walk(Vector2(side*209,-60))
		walk(Vector2(side*209,-409))
		walk(Vector2(0,-409))
		walk(Vector2(0,-682))
		if side==-1:
			await capture("FrostAltar",Vector2(0,-670))
			field.hero.aim = Vector2.UP
			g.pickup()
			assert(g.slots[6]=="Frostbrand")
		walk(Vector2(0,-409))
		walk(Vector2(side*209,-409))
		walk(Vector2(side*209,-60))
		walk(Vector2(0,-60))
		walk(Vector2(0,73))
	var data = field.snapshot()
	field.free()
	field = MAP.new()
	root.add_child(field)
	field.set_physics_process(false)
	field.resume_game(data)
	assert(field.room_id==7 and field.dogs.size()==7 and field.gear.loot.size()==3 and not field.gear.loot.has("Frostbrand|altar"))
	field.advance(0.65,Vector2.DOWN,false,false)
	assert(not field.inside and field.valid(field.hero.position))
	field.change_room(true)
	field.sleep_home()
	field.change_room(false)
	field.change_room(true,7)
	assert(field.dogs.size()==8 and field.gear.loot.size()==3 and not field.gear.loot.has("Frostbrand|altar") and field.gear.slots[6]=="Frostbrand")
	field.hero.position = Vector2(75,-719)
	walk(Vector2(75,-756))
	field.advance(0.27,Vector2.UP,false,false)
	field.advance(0.4,Vector2.UP,false,false)
	assert(not field.inside)
	field.advance(0.36,Vector2.LEFT,false,false)
	field.advance(0.4,Vector2.UP,false,false)
	assert(field.room_id==7 and field.hero.position==Vector2(0,73))
	field.dogs[0].hit(4)
	field.health = 0
	field.respawn()
	assert(field.inside and field.room_id==0 and field.hero.position==field.WAKE)
	assert(field.gear.loot.has(field.gear.BREAD))
	assert(field.rooms[7].dogs.size()==8 and not field.rooms[7].loot.has("Frostbrand|altar"))
	print("PASS inventory names, skull entrance, both routes, sword, Watchmen, sleep and saves")
	quit()
