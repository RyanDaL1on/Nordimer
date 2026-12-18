extends Node

const CAMPAIGN = preload("res://campaign.gd")
const FLAT = preload("res://meadow.tscn")
const TITLE = preload("res://title.gd")
var path := "user://campaign.save"
var field
var menu
var elapsed := 0.0
var failed := false

func _ready():
	show_menu()

func show_menu():
	if field:
		if not save_game():
			return
		field.free()
		field = null
	var layer := CanvasLayer.new()
	add_child(layer)
	menu = TITLE.new()
	menu.host = self
	menu.saved = FileAccess.file_exists(path)
	menu.available = not read_save().is_empty()
	layer.add_child(menu)

func read_save(file_path := "") -> Dictionary:
	var file := FileAccess.open(path if file_path=="" else file_path,FileAccess.READ)
	if not file:
		return {}
	var data = file.get_var(false)
	if not data is Dictionary or data.get("version")!=1:
		return {}
	if not data.has_all(["position","aim","tired","stamina","recovery","cooldown","slots","memory","loot","serial","tuning","trees","dogs"]):
		return {}
	if not data.slots is Array or data.slots.size()!=9 or not data.memory is Array or data.memory.size()!=3:
		return {}
	return data

func write_save(data: Dictionary,backup: bool) -> bool:
	var temp := path+".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if not file:
		return false
	file.store_var(data)
	file.flush()
	var error := file.get_error()
	file.close()
	if error!=OK or read_save(temp).is_empty():
		return false
	if backup and FileAccess.file_exists(path):
		if DirAccess.copy_absolute(path,path+".bak")!=OK:
			return false
	return DirAccess.rename_absolute(temp,path)==OK

func save_game() -> bool:
	if not field is CAMPAIGN:
		return true
	var ok := write_save(field.snapshot(),false)
	if not ok and not failed:
		OS.alert("Could not save your game. Check available disk space and permissions.","Nordimer")
	failed = not ok
	return ok

func start(mode: int,confirmed := false):
	if field:
		return
	if mode==0 and FileAccess.file_exists(path) and not confirmed:
		menu.confirming = true
		menu.selected = 1
		menu.queue_redraw()
		return
	var data := {}
	if mode==1:
		data = read_save()
		if data.is_empty():
			menu.error = "Save unavailable"
			menu.queue_redraw()
			return
	field = FLAT.instantiate() if mode==2 else CAMPAIGN.new()
	add_child(field)
	if mode==1:
		field.resume_game(data)
	if mode==0 and not write_save(field.snapshot(),confirmed):
		field.free()
		field = null
		menu.error = "Unable to save"
		menu.queue_redraw()
		return
	menu.get_parent().queue_free()
	menu = null
	elapsed = 0
	failed = false

func _process(dt):
	if field is CAMPAIGN:
		elapsed += dt
		if elapsed>=2:
			elapsed = 0
			save_game()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST or what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		save_game()

func _unhandled_input(event):
	if not field or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode==KEY_ESCAPE:
		show_menu.call_deferred()
	elif event.physical_keycode==KEY_R and not field is CAMPAIGN:
		reset_flat.call_deferred()

func reset_flat():
	if field and not field is CAMPAIGN:
		field.free()
		field = FLAT.instantiate()
		add_child(field)
