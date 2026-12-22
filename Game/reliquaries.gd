extends Node2D

# A dogleg off the first trap corridor and a frost gallery off the west hall.
const POSTS = {7:[Vector2(-406,-240),Vector2(-528,-294)],8:[Vector2(-423,-100),Vector2(-502,15)]}
const SPOTS = {7:[Vector2(-594,-321),Vector2(-500,-335),Vector2(-599,-199)],8:[Vector2(-580,8),Vector2(-577,86),Vector2(-460,94)]}
const SCROLL = {7:"Ice scroll",8:"Fireball scroll"}
var selected = {7:randi_range(0,2),8:randi_range(0,2)}
var claimed = false
var id = 0

func guards(room):
	var result = []
	for p in POSTS[room]:
		result.append([p,4,Vector2.RIGHT,false,PackedVector2Array(),0,true])
	return result

func migrate(world,data):
	var wild = world.other_room if world.inside else data
	for scroll in SCROLL.values():
		wild.loot.erase(scroll+"|trail")
	if data.has("reliquaries"):
		selected = data.reliquaries.duplicate()
		return
	for room in POSTS:
		if room==world.room_id or world.rooms.has(room):
			var state = data if room==world.room_id else world.rooms[room]
			state.dogs.append_array(guards(room))

func enter(room,gear):
	id = room
	visible = POSTS.has(id)
	if visible:
		claimed = gear.tome.has(gear.SCROLLS[SCROLL[id]])
		queue_redraw()

func interact(world):
	if not visible or claimed:
		return false
	var p = SPOTS[id][selected[id]]
	if world.hero.position.distance_to(p)>32:
		return false
	world.gear.record_scroll(SCROLL[id])
	claimed = true
	queue_redraw()
	return true

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func _draw():
	if not visible:
		return
	var cold = id==7
	var glow = Color("81deff" if cold else "ff8b32")
	var lights = [Vector2(-327,-251),Vector2(-462,-266),Vector2(-624,-344),Vector2(-466,-344)] if cold else [Vector2(-316,-120),Vector2(-455,-121),Vector2(-590,-23),Vector2(-410,104)]
	for p in lights:
		draw_set_transform(p)
		for i in range(14,0,-1):
			draw_circle(Vector2.ZERO,i*4,Color(glow,0.018))
		box(-7,-2,14,5,"131527")
		box(-4,-13,8,12,"423445")
		box(-6,-12,12,3,"877357")
		box(-4,-17,8,5,glow)
		box(-2,-21,4,9,"fff3ba")
		box(1,-24,1,5,glow)
	var rng = RandomNumberGenerator.new()
	rng.seed = 718
	for i in 52:
		var p = Vector2(rng.randi_range(-633,-456),rng.randi_range(-347,-169)) if cold else Vector2(rng.randi_range(-590,-423),rng.randi_range(-24,105))
		draw_set_transform(p)
		if cold:
			for j in 3:
				box(j*2,-j,4,1,"9ac6db88")
		else:
			box(0,0,rng.randi_range(3,15),3,"1d12197a")
			box(0,0,1,1,"f29b53")
	draw_set_transform(POSTS[id][1]+Vector2(-19,18))
	for i in 5:
		box(-5+i,2*i,10-i,1,"c8b99b")
	box(-2,-7,8,6,"d2c7b3")
	box(-1,-4,2,2,"392b30")
	box(3,-4,2,2,"392b30")
	box(0,0,2,12,"b2a07d")
	draw_set_transform(SPOTS[id][selected[id]])
	box(-16,0,32,5,"151527")
	box(-14,-14,28,17,"191724")
	for j in 3:
		box(-12,-11+j*4,24,3,"805337")
	for x in [-10,7]:
		box(x,-13,3,15,"9d9079")
	box(-13,-8,26,2,"302636")
	if claimed:
		box(-14,-19,28,13,"261e25")
		box(-12,-17,24,9,"483138")
		box(-12,-7,24,5,"0f1220")
	else:
		box(-3,-9,6,6,"d2aa63")
		box(-1,-8,2,3,glow)
		box(-12,-13,24,1,glow)
