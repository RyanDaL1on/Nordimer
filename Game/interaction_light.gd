extends Node2D

# A feathered, unlit highlight remains white under blue and amber lights.
var field
var glow := GradientTexture2D.new()

func _ready():
	field = get_parent()
	z_index = 4030
	material = CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	glow.width = 96
	glow.height = 96
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5,0.5)
	glow.fill_to = Vector2(1,0.5)
	glow.gradient = Gradient.new()
	glow.gradient.offsets = PackedFloat32Array([0,0.46,0.67,1])
	glow.gradient.colors = PackedColorArray([Color(1,1,1,0.03),Color(1,1,1,0.15),Color(1,1,1,0.26),Color(1,1,1,0)])

func _process(_dt):
	queue_redraw()

func halo(p,w=20,h=20):
	draw_texture_rect(glow,Rect2(p-Vector2(w,h),Vector2(w,h)*2),false)

func _draw():
	var f = field
	if f.health<=0 or f.panel.visible or f.gear.opened or f.lab.visible or f.trails.book or f.gear.casting:
		return
	var p = f.hero.position
	var feet = p+f.FEET
	if f.relics.visible and not f.relics.claimed:
		var spot = f.relics.SPOTS[f.room_id][f.relics.selected[f.room_id]]
		if p.distance_to(spot)<=32:
			halo(spot+Vector2(0,-6),24,19)
	if f.room_id==f.VAULT.ID:
		var i = f.vault.aim(f.hero.aim_point(),p,f.tuning["Pickup radius"])
		if i>=0:
			halo(f.vault.switch_pos(i))
	if f.inside:
		if not f.decor.visible:
			return
		var id = f.room_id
		var target = f.decor.target()
		if id==0 and target!="":
			var r = f.decor.HOME[target]
			halo(r.get_center(),r.size.x*0.8,r.size.y*0.9)
		elif id==1 and target!="":
			halo(Vector2(0,-25),46,33)
		elif id==f.fen.ID and (target!="" or not f.activities.rod or not f.activities.recipes().is_empty()):
			halo(Vector2(0,-31),22,30)
		elif id in [2,3,4,5,6]:
			halo(f.decor.resident_position(id)-Vector2(0,13),18,24)
		return
	for i in f.trails.POINTS.size():
		var q = f.trails.POINTS[i]
		if q.distance_to(feet)<=43:
			halo(q-Vector2(0,15),20 if i in [0,6,11] else 40,28)
	if f.activities.rod and f.activities.line<0:
		var water = f.activities.water(feet)
		if water==1:
			for pool in f.activities.POOLS:
				if pool.distance_to(feet)<46:
					halo(pool,35,18)
		elif water==2:
			if feet.y<850:
				halo(Vector2(f.terrain.east(feet.y)+6,feet.y),15,25)
			else:
				halo(Vector2(feet.x,f.terrain.southern_bank(feet.x)+6),25,15)
	var herb = f.activities.herb(feet)
	if herb>=0:
		halo(f.activities.BEDS[herb],14,14)
	var focus = f.fen.target()
	if focus>=0:
		halo(f.fen.TASKS[f.fen.stage>>1][focus])
	for i in f.wilds.SITES.size():
		var q = f.wilds.SITES[i]
		if i==0 and feet.distance_to(q)<=115:
			halo(q-Vector2(0,31),23,10)
			for offset in f.wilds.LAMPS:
				if feet.distance_to(q+offset)<33:
					halo(q+offset-Vector2(0,9))
		elif feet.distance_to(q)<=34:
			halo(q-Vector2(0,10),30,26)
	var post = f.sites.posts.target(f)
	if post>=0:
		halo(f.sites.posts.BASES[post]+f.sites.posts.CACHE,26,19)
	var site = f.sites.target(f.hero.aim_point())
	if site=="Ruins":
		halo(f.sites.BOX,26,19)
	elif site=="Bridge":
		halo(f.terrain.bridge+Vector2(f.terrain.span/2-31,0),27,41)
	for house in f.village+[f.home,f.hut]:
		if not house.opened and f.aimed_door(house):
			halo(house.position-Vector2(0,13),22,32)
