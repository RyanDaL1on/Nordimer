extends SceneTree

var game
var path := "user://menu-test-"+str(Time.get_ticks_usec())+".save"

func _initialize():
	run.call_deferred()

func launch():
	game = load("res://main.tscn").instantiate()
	game.path = path
	root.add_child(game)

func click(p):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = p
	root.push_input(event,true)

func escape_menu():
	if game.field.lab.visible:
		var q := InputEventKey.new()
		q.keycode = KEY_Q
		q.physical_keycode = KEY_Q
		q.pressed = true
		root.push_input(q,true)
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	root.push_input(esc,true)
	await process_frame
	assert(game.field==null)

func capture(name):
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path(name))

func run():
	launch()
	assert(not game.menu.available)
	click(Vector2(240,165))
	assert(game.field==null)
	click(Vector2(240,130))
	var field = game.field
	assert(field.get_script()==game.CAMPAIGN and field.gear.loot.has_all(["Fireball scroll|trail","Ice scroll|trail"]))
	assert(FileAccess.file_exists(path))
	field.hero.position = Vector2(32,59)
	field.gear.slots[0] = field.gear.HELMET
	field.gear.memory[0] = "Fireball"
	field.gear.loot["Iron sword|1"] = Vector2(27,61)
	field.lab.serial = 1
	field.tuning["Walk speed"] = 110.0
	field.plant(Vector2(50,80))
	field.spawn_tar(Vector2(-32,82)).hp = 2
	game._process(2.1)
	assert(game.read_save().position==field.hero.position)
	game.free()
	launch()
	assert(game.menu.available)
	await capture("Menu")
	click(Vector2(240,165))
	field = game.field
	assert(field.hero.position==Vector2(32,59) and field.hero.helmet)
	assert(field.gear.memory[0]=="Fireball" and field.gear.loot.size()==3)
	assert(field.trees.size()==field.initial_trees+1 and field.dogs[-1].hp==2 and field.dogs[-1].patrol.is_empty())
	assert(field.tuning["Walk speed"]==110 and field.lab.serial==1)
	# Exercise real viewport routing, including I, R and E inside the spell.
	for c in "ffireball":
		var letter = InputEventKey.new()
		letter.pressed = true
		letter.keycode = c.to_upper().unicode_at(0)
		letter.physical_keycode = letter.keycode
		letter.unicode = c.unicode_at(0)
		root.push_input(letter,true)
	assert(field.gear.shots.size()==1 and not field.gear.casting)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_Q
	key.pressed = true
	field._input(key)
	assert(field.lab.visible)
	await escape_menu()
	var before := FileAccess.get_sha256(path)
	click(Vector2(240,205))
	assert(game.field.gear.loot.size()==3)
	game.field._input(key)
	assert(game.field.lab.visible)
	game.field.hero.position = Vector2(-150,0)
	game._process(3)
	await escape_menu()
	assert(FileAccess.get_sha256(path)==before)
	click(Vector2(240,130))
	assert(game.menu.confirming and game.menu.selected==1)
	await capture("Overwrite")
	click(Vector2(290,195))
	assert(game.field==null and FileAccess.get_sha256(path)==before)
	click(Vector2(240,130))
	click(Vector2(176,195))
	assert(game.field.hero.position==Vector2.ZERO and game.read_save().loot.size()==2)
	assert(FileAccess.get_sha256(path+".bak")==before)
	game.free()
	for suffix in ["",".bak"]:
		DirAccess.remove_absolute(path+suffix)
	print("PASS menu, resume, lab, isolated Flat World, overwrite cancellation and backup")
	quit()
