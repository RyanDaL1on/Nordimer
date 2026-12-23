extends Node2D

const SITES = [Vector2(-2490,-4480),Vector2(-1350,-1790),Vector2(-790,931),Vector2(900,1180)]
const LAMPS = [Vector2(69,20),Vector2(-69,20),Vector2(0,-21)]
const REWARDS = ["","Chalice","Ruby",""]
const WORDS = ["Father's seal. The vigil endures. +10 stamina capacity.",
	"A silver cup rests between the dead man’s ribs.",
	"The sunken altar opens. A ruby gleams in the mud.",
	"Black amber pulses. Seek Morwen to the west."]
var state := [0,0,0,0]
var tiles := {}
var shrines := []
var seal_visible := false
var last_cell := Vector2i.MAX

func _ready():
	for i in SITES.size():
		var m = Node2D.new()
		m.position = SITES[i]
		m.draw.connect(build.bind(m,i))
		add_child(m)
		shrines.append(m)

func clear_site(p):
	for q in SITES:
		if p.distance_squared_to(q)<150*150:
			return true
	return false

func blocked(p):
	var pool = p-SITES[2]
	if absf(pool.x)<118 and absf(pool.y-5)<70 and (absf(pool.x)>16 or pool.y< -3) and (pool/Vector2(118,70)-Vector2(0,5.0/70)).length_squared()<1:
		return true
	var giant = p-SITES[1]
	if Rect2(-65,-61,130,55).has_point(giant):
		return true
	var d = p-SITES[0]
	if absf(d.x)<106 and d.y>=-44 and d.y< -30:
		return true
	if absf(d.x)>89 and absf(d.x)<105 and d.y>=-32 and d.y<53:
		return true
	for q in LAMPS:
		if (d-q).length_squared()<64:
			return true
	return false

func use(f):
	var feet = f.hero.position+f.FEET
	for i in SITES.size():
		var d = feet-SITES[i]
		if i==0:
			if d.length()>115:
				continue
			if state[0]==3:
				if f.gear.lantern>0 and state.size()==4:
					state.append(1)
					seal_visible = false
					shrines[0].queue_redraw()
					f.gear.loot["Ruby|seal"] = feet+Vector2(0,7)
					f.parish.say(f,"In lantern light a hidden seal breaks.")
					return true
				f.parish.say(f,WORDS[0])
				return true
			for j in LAMPS.size():
				if d.distance_to(LAMPS[j])<33:
					state[0] = state[0]+1 if state[0]==j else 0
					if state[0]==3:
						f.gear.loot["Crown|vigil"] = feet+Vector2(0,8)
					shrines[0].queue_redraw()
					f.parish.say(f,[ "Ash falls. Begin again in the east.", "Now the dying sun.", "Last, the northern star.", WORDS[0]][state[0]])
					return true
			f.parish.say(f,"Vigil of the Order • East, west, then north.")
			return true
		if d.length()>34:
			continue
		if not state[i]:
			state[i] = 1
			if i==2:
				f.gear.record_scroll("Lantern scroll")
			if REWARDS[i]!="":
				f.gear.loot[REWARDS[i]+"|wild"+str(i)] = feet+Vector2(0,6)
			f.gear.queue_redraw()
			shrines[i].queue_redraw()
			f.parish.say(f,WORDS[i])
		else:
			f.parish.say(f,"Only weathered stone remains.")
		return true
	return false

func stream(f):
	visible = not f.inside
	if not visible:
		return
	var lit = f.gear.lantern>0 and state[0]==3 and state.size()==4
	if lit!=seal_visible:
		seal_visible = lit
		shrines[0].queue_redraw()
	for m in shrines:
		m.visible = f.active_at(m.position)
	var cell = Vector2i((f.hero.position/256).floor())
	if cell==last_cell:
		return
	last_cell = cell
	for key in tiles.keys():
		if abs(key.x-cell.x)>1 or abs(key.y-cell.y)>1:
			tiles[key].free()
			tiles.erase(key)
	for x in range(cell.x-1,cell.x+2):
		for y in range(cell.y-1,cell.y+2):
			var key = Vector2i(x,y)
			if tiles.has(key):
				continue
			var tile = Node2D.new()
			tile.position = Vector2(key)*256
			tile.draw.connect(understory.bind(tile,f))
			tiles[key] = tile
			add_child(tile)
			move_child(tile,0)

func box(m,x,y,w,h,c):
	m.draw_rect(Rect2(x,y,w,h),Color(c))

func branch(m,a,b,w,c):
	m.draw_line(a,b,Color(c),w)

func understory(m,f):
	var r = RandomNumberGenerator.new()
	r.seed = hash(m.position)
	for i in 24:
		var p = Vector2(r.randi_range(0,255),r.randi_range(0,255))
		var q = p+m.position
		if f.sites.posts.clear_site(q) or f.terrain.cliff_canopy(q) or not f.terrain.ground(q) or f.terrain.blocked(q) or clear_site(q) or q.distance_to(Vector2.ZERO)<200 or q.distance_to(f.fen.DOOR)<143:
			continue
		if f.terrain.road.get_closest_point(q).distance_squared_to(q)<2200 or q.distance_to(f.terrain.TOWN)<710:
			continue
		var wet = f.fen.within(q)
		m.draw_set_transform(p)
		if wet and i%7==0:
			for y in range(-9,10,2):
				var w = int(31*sin((y+11)*0.15))+r.randi_range(1,6)
				box(m,-w,y,w*2,3,"163836")
				box(m,1-w,y,w+6,1,"28514b")
			for j in 8:
				box(m,r.randi_range(-17,14),r.randi_range(-6,6),5,2,"547144")
		if i%13==0:
			var lean = r.randi_range(-13,13)
			for j in 6:
				var a = Vector2(lean*j/6,-j*6)
				var b = a+Vector2((-1 if j%2 else 1)*r.randi_range(7,16),-9)
				branch(m,a,b,3,"1a2127")
				branch(m,b,b+Vector2(2,-9),2,"352d2a")
				branch(m,a,a+Vector2(lean/6,-8),8-j,"221f24")
				branch(m,a+Vector2(-2,0),a+Vector2(lean/6-2,-8),2,"655144")
				if wet:
					box(m,b.x,b.y,2,r.randi_range(6,14),"56633f")
		for j in 8:
			var x = r.randi_range(-11,11)
			var y = r.randi_range(-4,4)
			var h = r.randi_range(3,14 if wet else 6)
			branch(m,Vector2(x,y),Vector2(x+x/3,y-h),2,"475f35" if wet else "315941")
			if j%3==0:
				box(m,x+x/3,y-h-2,2,4,"a17c42" if wet else "769260")
			if not wet and j%4==0:
				box(m,x,y-3,1,4,"d6bc93")
				box(m,x-2,y-4,5,2,"a45238")
				box(m,x-1,y-5,3,1,"d38a52")

func build(m,i):
	var rng = RandomNumberGenerator.new()
	rng.seed = 357+i
	var span_width = 103 if i==0 else 35
	for y in range(-36,59,7):
		for x in range(-span_width,span_width-12,13):
			if rng.randf()>0.17:
				box(m,x,y,13,7,"1f2c37")
				box(m,x,y,12,6,"45505a" if rng.randf()>0.5 else "3c4751")
				box(m,x,y,10,1,"637074")
	if i==0:
		if seal_visible:
			for k in 8:
				var v = Vector2.RIGHT.rotated(k*PI/4)
				branch(m,v*8,v*17,1,"eae7a8")
			m.draw_arc(Vector2.ZERO,13,0,TAU,24,Color("c7ffce"))
		for center in [-68,-23,23,68]:
			for y in range(0,54,3):
				var span = mini(16,1+int(sqrt(y)*2.6))
				for side in [-1,1]:
					var edge = center+side*span
					var x = edge if side>0 else center-23
					box(m,x,y-88,24-span,3,"1b2331")
					box(m,x,y-88,23-span,2,"3b4859")
					box(m,edge,y-88,2,3,"869197")
				if y<7:
					box(m,center-22,y-89,43,2,"a8adb3")
			box(m,center-19,-35,38,4,"59616c")
		for x in [-90,-45,0,45,90]:
			var h = 84 if x==0 else 47
			for y in range(0,h,5):
				var width = mini(13,1+(h-y)/2)
				box(m,x-width,-40-y,width*2,6,"17202d")
				box(m,x-width+1,-40-y,width,4,"485368")
				box(m,x-width+1,-40-y,2,4,"879198")
			for y in range(-28,13):
				var width = mini(6,(y+29)/2)
				box(m,x-width,-66+y,width*2,1,"121a2a")
				if x==0 and state[0]==3:
					box(m,x-width+1,-66+y,width,1,"e8bb73")
			box(m,x-1,-83,2,30,"646376")
			box(m,x-6,-71,12,2,"646376")
		for side in [-1,1]:
			for y in range(-36,53,6):
				var x = side*97
				box(m,x-8,y-12,16,7,"182335")
				box(m,x-7,y-12,13,5,"58626d")
				box(m,x-5,y-11,6,2,"737d73")
		for side in [-1,1]:
			for j in 28:
				var x = side*rng.randi_range(32,98)
				var y = -83+int(abs(x)%45*0.16)
				box(m,x,y,3,rng.randi_range(5,29),"355044")
				box(m,x-1,y,2,rng.randi_range(3,12),"577051")
		for j in 3:
			var p = LAMPS[j]
			box(m,p.x-5,p.y-13,10,15,"232335")
			box(m,p.x-4,p.y-12,4,12,"7b7773")
			box(m,p.x-9,p.y-17,18,5,"aa8354")
			if j<state[0]:
				m.draw_circle(p+Vector2(0,-22),19,Color("ffbb4433"))
				box(m,p.x-3,p.y-25,7,8,"ea883d")
				box(m,p.x-1,p.y-28,3,11,"fff1ac")
		return
	if i==1:
		preload("res://valley_art.gd").giant(m,rng)
	elif i==2:
		for y in range(-65,76,3):
			var w = roundi(sqrt(maxf(0,1-pow((y-5)/70.0,2)))*118)
			box(m,-w,y,2*w,3,"142831" if y%2 else "162c34")
			for n in 4:
				box(m,rng.randi_range(-w,w),y,7,1,"35575a")
		for x in [-91,-62,62,91]:
			var base = 28 if abs(x)>70 else -28
			for k in (7 if x<0 else 5):
				box(m,x-8,base-10*k,16,9,"494f50")
				box(m,x-7,base-10*k,4,9,"788073")
				box(m,x-2,base-10*k,1,6,"2c363d")
			box(m,x-16,base+10,33,1,"749796")
		for k in range(0,86,8):
			box(m,-16,k,32,7,"484b49")
			box(m,-15,k,30,1,"777565")
		m.draw_circle(Vector2(0,-68),27,Color("88d7bd31"))
		m.draw_circle(Vector2(0,-68),22,Color("9bbfaa"),false,1)
		for k in 49:
			var w = mini(19,4+int(k*0.62))
			box(m,-w,-88+k,w*2,1,"556761")
			box(m,-w,-88+k,3,1,"91a896")
			if k in range(10,32):
				box(m,-9,-88+k,18,1,"172632")
		for x in [-5,4]:
			box(m,x,-72,2,2,"ddffb0")
		for x in [-22,22]:
			for y in range(-43,4,5):
				box(m,x-6,y,12,6,"202c35")
				box(m,x-5,y,8,4,"777d6c")
		box(m,-30,-48,60,8,"616963")
		box(m,-24,-47,47,2,"99957b")
		box(m,-15,-10,30,12,"182035")
		box(m,-13,-9,27,4,"89704d")
	else:
		for x in range(-23,27,8):
			for y in [-22,15,32]:
				box(m,x,y,6,10,"53392b")
				box(m,x+2,y-10,1,12,"83904d")
				box(m,x,y-10,5,4,"957ea3")
				box(m,x+1,y-12,2,4,"bda4d3")
	if state[i]==0:
		m.draw_circle(Vector2(0,-12),10,Color("ffd59121"))
		box(m,-1,-15,2,6,"ffdc8c")
		box(m,-3,-13,6,2,"ffdc8c")
