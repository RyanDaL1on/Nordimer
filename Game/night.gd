extends Node2D

const MOON = Color(0.69,0.74,0.89)
var world
var tint := CanvasModulate.new()
var glow := GradientTexture2D.new()
var torches := []
var mist := []
var t := 0.0

func lamp(p,radius):
	var light := PointLight2D.new()
	light.range_z_max = 4096
	light.texture = glow
	light.texture_scale = radius/64.0
	light.color = Color("ffb464")
	light.position = p
	light.energy = 0.75
	add_child(light)
	return light

func _ready():
	tint.color = MOON
	add_child(tint)
	glow.width = 128
	glow.height = 128
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5,0.5)
	glow.fill_to = Vector2(1,0.5)
	glow.gradient = Gradient.new()
	glow.gradient.offsets = PackedFloat32Array([0,0.44,1])
	glow.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.41),Color(1,1,1,0)])
	var road = world.terrain.road
	for i in range(86,int(road.get_baked_length()),135):
		var pose = road.sample_baked_with_rotation(i)
		var base = (pose.origin+pose.y*(22 if torches.size()%2 else -22)).round()
		if base.distance_to(world.DOOR)<112:
			base.y += 52
		torches.append(lamp(base-Vector2(0,24),91))
	for id in world.terrain.buildings.size():
		var door = world.terrain.buildings[id]
		var offsets = [Vector2(-99,22),Vector2(-59,22),Vector2(15,-7)]
		if id==2:
			offsets = [Vector2(99,22),Vector2(59,22),Vector2(-15,-7)]
		elif id>=3:
			var width = world.terrain.WIDTH[id]-18
			offsets = [Vector2(-width,-15),Vector2(width,-15)]
		for offset in offsets:
			lamp(door+offset,76)
			var spill := Sprite2D.new()
			spill.texture = glow
			spill.position = door+offset-Vector2(0,10)
			spill.scale = Vector2(0.55,0.78)
			spill.z_index = 3900
			spill.modulate = Color("ff9e374f")
			spill.material = CanvasItemMaterial.new()
			spill.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			spill.material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			add_child(spill)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in 23:
		var center = Vector2(rng.randf_range(-490,1260),rng.randf_range(-1400,400))
		if i<5:
			center = road.sample_baked(rng.randf()*road.get_baked_length())
		for j in 6:
			var cloud := Sprite2D.new()
			cloud.texture = glow
			cloud.scale = Vector2(rng.randf_range(1,2),rng.randf_range(0.3,0.75))
			cloud.modulate = Color("b4caec15")
			cloud.z_index = 4000
			cloud.position = center+Vector2(rng.randf_range(-100,100),rng.randf_range(-40,40))
			add_child(cloud)
			mist.append([cloud,cloud.position])

func _process(dt):
	if not visible:
		return
	t += dt
	for child in get_children():
		if child is Node2D:
			child.visible = world.active_at(child.position)
	for pair in mist:
		if not pair[0].visible:
			continue
		pair[0].position.x = pair[1].x+45*sin(t*0.14+pair[1].y*0.014)
	for light in torches:
		if not light.visible:
			continue
		light.energy = 1.12+0.09*sin(t*13+light.position.x)+0.05*sin(t*21)
	queue_redraw()

func shadow(p,light,width,length):
	var delta = p-light
	var d = delta.length()
	if d>95:
		return
	var end = p+delta.normalized()*length
	if d<0.1:
		return
	var side = delta.normalized().orthogonal()*width
	draw_colored_polygon(PackedVector2Array([p-side,p+side,end+side*0.6,end-side*0.6]),Color(0.03,0.04,0.1,0.45*(1-d/96)))

func _draw():
	for light in torches:
		if not light.visible:
			continue
		var p = light.position
		var base = p+Vector2(0,24)
		shadow(world.hero.position+world.FEET,base,6,23)
		for tree in world.nearby(base-Vector2(80,80),base+Vector2(80,80)):
			shadow(tree.position,base,7,37)
		draw_rect(Rect2(p+Vector2(-2,2),Vector2(5,23)),Color("281d29"))
		draw_rect(Rect2(p+Vector2(-1,4),Vector2(2,19)),Color("ad6943"))
		draw_rect(Rect2(p+Vector2(-4,1),Vector2(9,5)),Color("534351"))
		draw_rect(Rect2(p+Vector2(-4,2),Vector2(9,1)),Color("ffab42"))
		for j in 3:
			var h = roundi(7+3*sin(t*15+j*2+p.x))
			draw_rect(Rect2(p+Vector2(-3+j*2,2-h),Vector2(3,h)),Color("ff7b24"))
		draw_rect(Rect2(p-Vector2(1,4),Vector2(3,6)),Color("fff5a2"))
