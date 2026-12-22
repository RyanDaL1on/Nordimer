extends Node2D

const LIMIT := Vector2(324,187)
var bounds := LIMIT
var hero := preload("res://hero.gd").new()
var camera := Camera2D.new()
var center := Vector2.ZERO
var following := false
var stamina := 75.0

func bed_bonus() -> int:
	return 0

func capacity() -> float:
	return lab.values["Capacity"]+bed_bonus()

var recovery := 0.0
var cooldown := 0.0
var dodge := Vector2.ZERO
var requested := false
var cursor_active := false
var practice_book
var gear := preload("res://gear.gd").new()

var lab := preload("res://lab.gd").new()
var tuning := {}

const TAR = preload("res://tar.gd")
var dogs := []
var health := 2
var mortal := false
var hit_flash := 0.0
var hurt := 0.0

var trees := []
var cells := {}

func index_tree(tree):
	var id := Vector2i((tree.position/64).floor())
	if not cells.has(id):
		cells[id] = []
	cells[id].append(tree)

func reindex():
	cells.clear()
	for tree in trees:
		index_tree(tree)

func nearby(a:Vector2,b:Vector2) -> Array:
	var low := Vector2i(((a.min(b)-Vector2(26,14))/64).floor())
	var high := Vector2i(((a.max(b)+Vector2(26,14))/64).floor())
	var found := []
	for x in range(low.x,high.x+1):
		for y in range(low.y,high.y+1):
			var key := Vector2i(x,y)
			if cells.has(key):
				found.append_array(cells[key])
	return found
const PINE = preload("res://pine.gd")

func can_place_projectile(p: Vector2) -> bool:
	return Rect2(-342,-210,684,420).has_point(p)

func valid(p: Vector2) -> bool:
	return p==p.clamp(-bounds,bounds)

func can_place(_p,_item):
	return true

func active_at(p):
	return not mortal or Rect2(hero.position-Vector2(480,270)/1.15,Vector2(960,540)/1.15).has_point(p)

func plant(p,kind="Pine"):
	var tree = PINE.new()
	tree.world = self
	tree.kind = kind
	tree.position = p
	tree.variant = trees.size()
	tree.height = 65+(tree.variant*17)%26
	trees.append(tree)
	index_tree(tree)
	add_child(tree)

func grove():
	practice_book = preload("res://house_panel.gd").new()
	practice_book.world = self
	practice_book.gear = gear
	lab.get_parent().add_child(practice_book)
	practice_book.hide()
	var rng := RandomNumberGenerator.new()
	rng.seed = 523
	for row in 5:
		for col in 6-row/2:
			var p := Vector2(-309+col*45+(row%2)*19,-162+row*39)
			p += Vector2(rng.randi_range(-7,7),rng.randi_range(-7,7))
			plant(p)

func travel(start: Vector2,motion: Vector2) -> Vector2:
	# Resolve at the feet in short steps, including dashes and knockback.
	var feet := Vector2(0,13)
	var steps := maxi(1,ceili(motion.length()/5))
	var pos := start
	for i in steps:
		pos = (pos+motion/steps).clamp(-bounds,bounds)
		for tree in nearby(pos+feet,pos+feet):
			var anchor: Vector2 = tree.position
			if tree.kind in ["Log","Crag","Stones"]:
				anchor.x += clampf(pos.x-anchor.x,-13,13)
			var offset: Vector2 = pos+feet-anchor
			if offset.length_squared()<121:
				var normal := Vector2.DOWN if offset.is_zero_approx() else offset.normalized()
				pos = (anchor+normal*11-feet).clamp(-bounds,bounds)
	return pos

const DEER = preload("res://deer.gd")
func spawn_tar(p,animal=false):
	var dog = DEER.new() if animal else TAR.new()
	dog.world = self
	dog.position = travel(p,Vector2.ZERO)
	add_child(dog)
	dogs.append(dog)
	return dog

func spear_hit(direction,amount=1):
	if hurt<=0 and hero.dash<=0:
		hit_flash = 0.17
		hurt = 0.5
		for point in amount:
			if not gear.absorb() and mortal:
				health = maxi(0,health-1)
				hero.injured = true
				hero.queue_redraw()
		hero.position = travel(hero.position,direction*10)

func tick_dogs(dt):
	for i in range(dogs.size()-1,-1,-1):
		if not is_instance_valid(dogs[i]):
			dogs.remove_at(i)
		elif active_at(dogs[i].position):
			dogs[i].tick(dt)
			if dogs[i].is_queued_for_deletion():
				dogs.remove_at(i)
	hurt = maxf(0,hurt-dt)
	hit_flash = maxf(0,hit_flash-dt)
	hero.modulate = Color(1,0.22,0.22) if hit_flash>0 else Color.WHITE

func _ready():
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	layer.add_child(lab)
	lab.setup(self)
	tuning = lab.values
	camera.zoom = Vector2.ONE*tuning["Zoom"]
	grove()
	hero.equipment = gear
	add_child(hero)
	add_child(gear)
	sort_actors()
	add_child(camera)
	camera.position_smoothing_enabled = false

func sort_actors():
	hero.z_index = 2500+roundi((hero.position.y+13)*0.44)
	gear.z_index = hero.z_index+1
	for dog in dogs:
		dog.visible = active_at(dog.position)
		if not dog.visible:
			continue
		dog.z_index = 2500+roundi((dog.position.y+13)*0.44)

func _process(_dt):
	sort_actors()

func _input(event):
	if practice_book:
		if practice_book.visible:
			practice_book.handle_input(event)
			get_viewport().set_input_as_handled()
			return
		if not gear.opened and not gear.casting and not lab.visible and event is InputEventKey and event.pressed and event.physical_keycode==KEY_E and hero.position.distance_to(Vector2(0,45))<=tuning["Pickup radius"]:
			practice_book.start("House book")
			get_viewport().set_input_as_handled()
			return
	if lab.handle(event):
		get_viewport().set_input_as_handled()
		return
	if lab.free_cam:
		return
	if gear.handle(event):
		get_viewport().set_input_as_handled()
		requested = false
		return
	if event is InputEventMouseMotion:
		cursor_active = true
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_SPACE:
			requested = true


func axis(a,b):
	return int(Input.is_physical_key_pressed(a))-int(Input.is_physical_key_pressed(b))

func _physics_process(dt):
	camera.zoom = Vector2.ONE*tuning["Zoom"]
	if lab.free_cam:
		var pan := Vector2(axis(KEY_D,KEY_A),axis(KEY_S,KEY_W)).normalized()
		camera.position = (camera.position+pan*dt*190/camera.zoom.x).clamp(-bounds,bounds)
		return
	if gear.opened or (practice_book and practice_book.visible):
		return
	tick_dogs(dt)
	if health<=0:
		return
	if cursor_active and not lab.busy():
		var offset := get_global_mouse_position()-hero.position
		if offset.length()>2:
			hero.aim = offset.normalized()
	if gear.casting:
		hero.queue_redraw()
		return
	var direction := Vector2(axis(KEY_D,KEY_A),axis(KEY_S,KEY_W)).normalized()
	advance(dt,direction,Input.is_key_pressed(KEY_SHIFT),requested)
	requested = false

func advance(dt: float, direction: Vector2, sprint: bool, roll: bool):
	hero.time += dt
	cooldown -= dt
	recovery -= dt
	if roll and hero.dash<=0 and cooldown <= 0 and not hero.tired and stamina >= tuning["Dash cost"]:
		dodge = direction if direction != Vector2.ZERO else hero.aim
		hero.dash = tuning["Dash time (s)"]
		stamina -= tuning["Dash cost"]
		recovery = tuning["Regen delay (s)"]
		cooldown = tuning["Cooldown (s)"]
	var speed: float = tuning["Tired speed"] if hero.tired else tuning["Walk speed"]
	var motion: Vector2 = direction*speed*dt
	if hero.dash > 0:
		motion = dodge*tuning["Dash speed"]*minf(dt,hero.dash)
		hero.dash = maxf(0,hero.dash-dt)
	elif sprint and direction != Vector2.ZERO and not hero.tired:
		motion = direction*tuning["Sprint speed"]*dt
		stamina = maxf(0,stamina-tuning["Sprint cost / s"]*dt)
		recovery = tuning["Regen delay (s)"]
	elif recovery <= 0:
		stamina = minf(capacity(),stamina+tuning["Recovery / s"]*dt)
	if stamina <= 0:
		hero.tired = true
	elif stamina >= capacity()*tuning["Recover at %"]/100.0:
		hero.tired = false
	var old := hero.position
	hero.position = travel(old,motion)
	hero.moving = hero.position != old
	if hero.moving:
		hero.travel = (hero.position-old).normalized()
	hero.phase += old.distance_to(hero.position)*0.29
	var delta := (hero.position-center).abs()
	if delta.x>tuning["Dead zone X"] or delta.y>tuning["Dead zone Y"]:
		following = true
	if following:
		center = center.lerp(hero.position,1.0-exp(-tuning["Follow speed"]*dt))
		if center.distance_to(hero.position)<0.5:
			center = hero.position
			following = false
	camera.position = center.round() if camera.zoom.x==1 else hero.position.round()
	hero.queue_redraw()

func _draw():
	var rng := RandomNumberGenerator.new()
	rng.seed = 191
	draw_rect(Rect2(-3000,-1800,6000,3600),Color("0c1529"))
	# Layered moss banks and a moonlit clearing.
	for k in 5:
		var w := 372-k*10
		var h := 226-k*7
		var tint := Color(["102138","132d40","173e49","1b5153","22615a"][k])
		draw_rect(Rect2(-w,-h,2*w,2*h),tint)
		for i in range(-w,w,6):
			for side in [-1,1]:
				draw_circle(Vector2(i,h*side),rng.randi_range(3,10),tint)
		for j in range(-h,h,6):
			for side in [-1,1]:
				draw_circle(Vector2(w*side,j),rng.randi_range(3,10),tint)
	for i in 680:
		var p := Vector2(rng.randi_range(-328,328),rng.randi_range(-193,193))
		var tint := Color("30756544") if i%2 else Color("11405b35")
		for j in 4:
			draw_rect(Rect2(p+Vector2(rng.randi_range(-12,12),j*4),Vector2(rng.randi_range(12,42),4)),tint)
	for i in 2700:
		var p := Vector2(rng.randi_range(-356,356),rng.randi_range(-214,214))
		var edge := absf(p.x)>331 or absf(p.y)>196
		var shade := Color("10283c") if edge else Color("174b50")
		draw_rect(Rect2(p,Vector2(5,1)),shade)
		for j in 3:
			var blade := p+Vector2(j*2,-rng.randi_range(1,4))
			draw_rect(Rect2(blade,Vector2(1,p.y-blade.y)),shade)
			draw_rect(Rect2(blade+Vector2(j-1,-1),Vector2(1,2)),Color("35726b") if edge else Color("499576"))
		if i%23==0:
			draw_rect(Rect2(p+Vector2(1,-5),Vector2(3,2)),Color("c5bbff") if i%2 else Color("ffdc88"))
			draw_rect(Rect2(p+Vector2(2,-6),Vector2.ONE),Color.WHITE)
	for i in 36:
		var p := Vector2(rng.randi_range(-332,332),rng.randi_range(-190,190))
		for radius in [14,8,4]:
			draw_circle(p,radius,Color("bdff9410"))
		draw_rect(Rect2(p,Vector2(2,2)),Color("e9ffac"))
	draw_rect(Rect2(-12,38,24,16),Color("492731"))
	for x in [-10,1]:
		draw_rect(Rect2(x,38,9,13),Color("dabb86"))
		for y in [41,44,47]:
			draw_rect(Rect2(x+1,y,6,1),Color("744533"))
