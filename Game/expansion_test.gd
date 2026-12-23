extends SceneTree
const MAP = preload("res://campaign.gd")
var f

func _initialize():
	run.call_deferred()

func key(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = true
	f._input(e)

func snap(title,p):
	if "--preview" in OS.get_cmdline_user_args():
		f.camera.position = p
		f.camera.force_update_scroll()
		f.hero.queue_redraw()
		f.gear.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path(title))

func walk(p):
	for i in 400:
		var offset = p-f.hero.position
		if offset.length()<0.3:
			return
		f.advance(minf(0.05,offset.length()/67),offset.normalized(),false,false)
	assert(false,"Stuck at "+str(f.hero.position)+" towards "+str(p))

func run():
	f = MAP.new()
	root.add_child(f)
	f.set_physics_process(false)
	var g = f.gear
	var legacy = f.snapshot()
	legacy.erase("ruin_chest")
	legacy.erase("tar_caches")
	legacy.erase("beasts")
	legacy.erase("adventure")
	legacy.dogs = legacy.dogs.slice(0,8)
	legacy.trees.append([f.VAULT.GATE,"Log"])
	legacy.loot["Ruby"] = f.VAULT.GATE-Vector2(0,50)
	f.resume_game(legacy)
	assert(f.dogs.size()==46 and f.valid(g.loot.Ruby))
	assert(f.trees[-1].kind=="Log" and not f.new_site(f.trees[-1].position))
	g.loot.erase("Ruby")
	f.change_room(true)
	f.hero.position = Vector2(-57,-16)
	f.hero.aim = Vector2.DOWN
	key(KEY_E)
	assert(f.panel.visible and f.panel.mode=="Bed")
	key(KEY_ESCAPE)
	f.hero.aim = Vector2.LEFT
	for b in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		var mouse = InputEventMouseButton.new()
		mouse.pressed = true
		mouse.button_index = b
		f._input(mouse)
		assert(not f.panel.visible)
	key(KEY_E)
	assert(f.panel.visible and f.panel.mode=="Bed")
	key(KEY_ESCAPE)
	assert(not f.panel.visible)
	key(KEY_I)
	assert(g.opened)
	g.slots[6] = "Chalice"
	g.hud.point_at(g.hud.POINTS[6])
	await snap("InventoryNames",Vector2.ZERO)
	g.slots[6] = ""
	key(KEY_ESCAPE)
	assert(not g.opened)
	f.hero.position = Vector2(0,5)
	await snap("Home",Vector2.ZERO)
	f.change_room(false)
	var sites = f.sites
	f.hero.position = sites.bridge-Vector2(54,0)
	assert(f.valid(f.hero.position))
	f.hero.aim = Vector2.RIGHT
	key(KEY_E)
	assert(sites.bubble>0)
	await snap("Bridge",sites.bridge)
	f.hero.position = sites.BOX+Vector2(0,19)
	assert(f.valid(f.hero.position))
	f.hero.aim = Vector2.UP
	await snap("Ruins",sites.FORT)
	key(KEY_E)
	assert(f.panel.visible and f.panel.mode=="Ruins")
	assert(g.stacks.count(f.ruin_chest,f.ruin_chest.find("Coin"),2)==2 and f.ruin_chest.has("Chalice"))
	await snap("Cache",sites.FORT)
	f.panel.drop(9,3)
	assert(g.slots[3]==g.STEEL[0])
	key(KEY_ESCAPE)
	var camp = sites.CAMPS[0]
	f.hero.position = camp+Vector2(0,55)
	var archer = f.dogs[9]
	assert(archer.get_script()==MAP.ARCHER)
	for zoom in [1.15,2.0]:
		f.camera.zoom = Vector2.ONE*zoom
		f.camera.position = camp+Vector2(0,130)
		f.camera.force_update_scroll()
		archer.tick(1.0)
		assert(not archer.attacking and f.arrows.is_empty())
		f.camera.position = camp
		f.camera.force_update_scroll()
		archer.tick(1.4)
		archer.tick(0.7)
		assert(f.arrows.size()==1)
		f.arrows.clear()
	f.camera.zoom = Vector2.ONE*1.15
	await snap("Camp",camp)
	f.hero.position = f.VAULT.GATE+Vector2(0,25)
	await snap("VaultGate",f.VAULT.GATE-Vector2(0,40))
	f.advance(0.55,Vector2.UP,false,false)
	assert(f.room_id==8 and f.dogs.size()==14)
	for dog in f.dogs:
		assert(f.valid(dog.position))
	var v = f.vault
	for y in v.GATES:
		assert(not f.valid(Vector2(0,y-13)))
	for p in [Vector2(0,-98),Vector2(-244,-98),Vector2(-244,-203)]:
		walk(p)
	v.elapsed = 2.2
	v.tick(f,0.01)
	assert(g.slots[3]==g.STEEL[1])
	walk(Vector2(-244,-340))
	walk(Vector2(0,-340))
	walk(Vector2(0,-409))
	f.hero.aim = Vector2.UP
	await snap("Vault",Vector2(0,-435))
	walk(Vector2(-70,-409))
	for i in 3:
		key(KEY_E)
	walk(Vector2(0,-409))
	key(KEY_E)
	key(KEY_E)
	walk(Vector2(70,-409))
	key(KEY_E)
	assert(v.open(0))
	for p in [Vector2(0,-409),Vector2(0,-690),Vector2(297,-690),Vector2(297,-930),Vector2(-70,-930),Vector2(-70,-972)]:
		walk(p)
	for i in [0,1,3,4,5]:
		walk(v.switch_pos(3+i)+Vector2(0,21))
		key(KEY_E)
	assert(v.open(1))
	walk(Vector2(0,-972))
	walk(Vector2(0,-1229))
	await snap("VaultAltar",Vector2(0,-1230))
	f.hero.aim = Vector2.DOWN
	key(KEY_E)
	assert(g.slots[6]==g.BRONZE[0] and g.transfer(6,1))
	f.hero.aim = Vector2.DOWN
	await snap("Armor",f.hero.position)
	for hit in 4:
		assert(g.absorb())
	assert(g.slots[1]==g.BRONZE.back())
	assert(g.absorb() and not g.absorb() and g.slots[3]==g.STEEL[2])
	var data = f.snapshot()
	f.free()
	f = MAP.new()
	root.add_child(f)
	f.set_physics_process(false)
	f.resume_game(data)
	assert(f.room_id==8 and f.vault.open(0) and f.vault.open(1))
	assert(f.ruin_chest[0]=="" and f.gear.slots[1]==f.gear.BRONZE.back() and f.gear.loot.is_empty())
	walk(Vector2(76,-1229))
	f.advance(1.4,Vector2.UP,false,false)
	assert(not f.inside)
	f.change_room(true)
	f.panel.start("Mending bench")
	f.panel.drop(1,-2)
	f.panel.tick(5)
	assert(f.gear.slots[1]==f.gear.BRONZE.back())
	f.gear.slots[6] = "Coin"
	f.panel.buy(0)
	f.panel.drop(1,-2)
	f.panel.tick(5)
	assert(f.gear.slots[1]==f.gear.BRONZE[0])
	print("PASS nearby interactions, bridge, ruins, archers, vault traps, both gates, armor and persistence")
	quit()
