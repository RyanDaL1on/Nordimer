extends Node2D

const REACH := 39.0
const WIDTH := 5.0
const WINDUP := 0.55
const IMPACT := 0.68
const COLORS := {"#":"100f19","f":"29202d","h":"493643","l":"70515a","r":"ff2820","t":"efd5a1","i":"948780","s":"d6c6ab","b":"874833","d":"50312c"}
const HEAD := [
	"....#######....",
	"...#ssibiii##..",
	"..#siibiiibi###",
	".#iiiiisssii#hf",
	".###########ff#",
	"..#f#rr#fhdbffh",
	".#hh##ffhfdff#.",
	"##hfff##ffdffh#",
	"#ff##ttt#fdfff#",
	"###t#t#t#hdff#.",
	"..##ttt##fdb#..",
	"...####..###..."]
const BODY := [
	"....##h#h##.....",
	"..##hfhfhfh##h#.",
	".#fdbfffbffhh#..",
	".#hb#fffdffhff##",
	"#fsii###bdfff#..",
	"#siibiiisdffhh#.",
	"#bibiiibibff#f#.",
	".#ibiiiibdffh#..",
	".#bbssdddbff#...",
	"..#ddbiibffh#...",
	"...#ibb#ffhf##..",
	"....###fffffhh#.",
	".....#fhffh#f#..",
	".....###ff###..."]
const FOOT := ["..#hf#","..#ff#","...#f#","..#hf#",".#hf#.","#llff#","######"]
var hp := 4
var flash := 0.0
var phase := 0.0
var facing := Vector2.LEFT
var clock := -0.45
var attacking := false
var stepping := false
var world
var origin := Vector2.ZERO

static func pixels(canvas,rows,p,red=false):
	for j in rows.size():
		for i in rows[j].length():
			var key = rows[j][i]
			if key!=".":
				var color := Color(COLORS[key])
				if red and key!="#":
					color = color.lerp(Color("ff251e"),0.8)
				canvas.draw_rect(Rect2(p+Vector2(i,j),Vector2.ONE),color)

var breath := 0.0

func hit(amount):
	if hp<=0:
		return
	hp = maxi(0,hp-amount)
	pursuit = 6.0
	flash = 0.2
	attacking = false
	clock = -0.32
	queue_redraw()

var patrol := PackedVector2Array()
var waypoint := 0
var pursuit := 0.0
var repath := 0.0
var route := PackedVector2Array()

func clear_line(a:Vector2,b:Vector2) -> bool:
	var start := a+Vector2(0,13)
	var end := b+Vector2(0,13)
	for prop in world.nearby(start,end):
		var p: Vector2 = prop.position
		if absf(p.x-start.x)>absf(b.x-a.x)+28 or absf(p.y-start.y)>absf(b.y-a.y)+14:
			continue
		var near := Geometry2D.get_closest_point_to_segment(p,start,end)
		if prop.kind in ["Log","Stones","Crag"]:
			p.x += clampf(near.x-p.x,-13,13)
			near = Geometry2D.get_closest_point_to_segment(p,start,end)
		if p.distance_squared_to(near)<120:
			return false
	var count := ceili(a.distance_to(b)/5)
	for i in range(1,count):
		if not world.valid(a.lerp(b,float(i)/count)):
			return false
	return true

func detour(target:Vector2):
	# A local eight-way search avoids rebuilding the entire forest.
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(-25,-25,51,51)
	grid.cell_size = Vector2(10,10)
	grid.offset = position
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for prop in world.nearby(position-Vector2(285,285),position+Vector2(285,285)):
		var local: Vector2 = prop.position-position-Vector2(0,13)
		if local.abs().x>280 or local.abs().y>270:
			continue
		var half := 13 if prop.kind in ["Log","Stones","Crag"] else 0
		for x in range(-2-half/10,3+half/10):
			for y in range(-2,3):
				var cell := Vector2i((local/10).round())+Vector2i(x,y)
				var diff := (Vector2(cell)*10-local).abs()
				diff.x = maxf(0,diff.x-half)
				if grid.is_in_boundsv(cell) and diff.length()<13:
					grid.set_point_solid(cell)
	for x in range(-25,26):
		for y in range(-25,26):
			if not world.valid(position+Vector2(x,y)*10):
				grid.set_point_solid(Vector2i(x,y))
	grid.set_point_solid(Vector2i.ZERO,false)
	var goal := Vector2i(((target-position)/10).round()).clamp(Vector2i(-25,-25),Vector2i(25,25))
	route = grid.get_point_path(Vector2i.ZERO,goal,true)

var frozen := 0.0

func impact():
	var tip := origin+facing*REACH
	var closest := Geometry2D.get_closest_point_to_segment(world.hero.position,origin,tip)
	if closest.distance_to(world.hero.position)<=WIDTH and clear_line(origin,world.hero.position):
		world.spear_hit(facing)

var sortie := Vector2.ZERO
var sortie_time := 0.0

func leaving_cover(dt):
	if sortie_time<=0 or hp<=0 or frozen>0 or flash>0:
		return false
	sortie_time -= dt
	facing = position.direction_to(sortie)
	phase += dt*15
	stepping = true
	position = world.travel(position,facing*minf(89*dt,position.distance_to(sortie)))
	if position.distance_to(sortie)<2:
		sortie_time = 0
	queue_redraw()
	return true

func tick(dt):
	if leaving_cover(dt):
		return
	if frozen>0 and hp>0:
		frozen = maxf(0,frozen-dt)
		modulate = Color("62dafa") if frozen>0 else Color.WHITE
		return
	breath += dt*4
	flash = maxf(0,flash-dt)
	if hp<=0:
		if flash<=0:
			queue_free()
		return
	var delta: Vector2 = world.hero.position-position
	stepping = false
	var previous := clock
	clock += dt
	if attacking:
		if previous<IMPACT and clock>=IMPACT:
			impact()
		if clock>=1.08:
			clock = -0.55
			attacking = false
	elif flash<=0:
		pursuit = maxf(0,pursuit-dt)
		if delta.length()<(124 if not patrol.is_empty() else 182):
			pursuit = 4
		if pursuit<=0 and patrol.is_empty():
			queue_redraw()
			return
		var marching := pursuit<=0
		var target: Vector2 = world.hero.position
		if marching:
			if position.distance_to(patrol[waypoint])<5:
				waypoint = (waypoint+1)%patrol.size()
			target = patrol[waypoint]
			delta = target-position
		repath -= dt
		var clear := clear_line(position,target)
		if not clear and repath<=0:
			detour(target)
			repath = 0.48
		while not route.is_empty() and position.distance_to(route[0])<4:
			route.remove_at(0)
		var steer: Vector2 = delta if clear or route.is_empty() else route[0]-position
		if steer.length()>0.1:
			facing = steer.normalized()
		if marching:
			stepping = true
			phase += dt*9
			position = world.travel(position,facing*minf(32*dt,steer.length()))
		elif delta.length()>32 or not clear:
			stepping = true
			phase += dt*14
			var speed := 68 if delta.length()>74 else 49
			position = world.travel(position,facing*minf(speed*dt,delta.length()-32 if clear else steer.length()))
		elif clock>=0:
			clock = 0
			origin = position
			attacking = true
	queue_redraw()

func carries_bow():
	return false

func _draw():
	var flip := -1 if facing.x>0 else 1
	var thrust := 0.0
	var pull := 0.0
	if attacking:
		pull = smoothstep(0.0,WINDUP,clock)*(1-smoothstep(WINDUP,IMPACT,clock))
		thrust = smoothstep(WINDUP,IMPACT,clock)*(1-smoothstep(0.78,1.04,clock))
	var step := roundi(sin(phase)*3) if stepping else 0
	var bob := roundi(absf(sin(phase))*2) if stepping else roundi(sin(breath))
	var red := flash>0
	var lean := (facing*(thrust*6-pull*3-flash*15)).round()
	var offset := Vector2(lean.x*flip,bob+lean.y)
	var tint := Color("ff4531") if red else Color.WHITE
	draw_rect(Rect2(-10,12,20,3),Color("101323aa"))
	draw_set_transform(Vector2.ZERO,0,Vector2(flip,1))
	var art = preload("res://gothic.gd")
	art.stride(self,"hound",step*0.75,bob*0.5,tint)
	if not carries_bow() and not attacking:
		art.layer(self,"spear",Vector2(0,bob*0.5),tint)
		return
	draw_set_transform(Vector2.ZERO)
	var palm := Vector2(-flip*5,3+bob)+lean+facing*(thrust*8-pull*3)
	var elbow := Vector2(-flip*9,2)+lean*0.5
	draw_polyline(PackedVector2Array([Vector2(-flip*4,-3)+lean*0.5,elbow,palm]),Color("241b27"),4)
	if carries_bow():
		var bow = facing*13+Vector2(0,bob)
		var limb = facing.orthogonal()
		var tension = smoothstep(0,0.65,clock) if attacking else 0.0
		var nock = bow-facing*(5+11*tension)
		for side in [-1,1]:
			var curve = PackedVector2Array()
			for point in [Vector2(0,0),Vector2(1,4),Vector2(0,8),Vector2(-4,12),Vector2(-5,15),Vector2(-3,17)]:
				curve.append(bow+facing*point.x+limb*side*point.y*(1-tension*0.14))
			draw_polyline(curve,Color("170f1f"),4)
			draw_polyline(curve,Color("98502f"),2.5)
			draw_polyline(curve,Color("e9ad61"),1)
			draw_line(curve[4],curve[5],Color("e4cf9e"),2)
			draw_line(curve[5],nock,Color("d4c6af"),0.7)
			draw_line(bow+limb*side,bow+limb*4*side,Color("3a2531"),3)
		draw_line(bow-facing*10,bow,Color("382737"),4)
		draw_circle(bow,2,Color("b28750"))
		arrow_art(self,nock+facing*23,facing)
		return
	var tip := palm+facing.rotated(-flip*0.37)*18
	tip = tip.lerp(facing*REACH,thrust)
	var axis := (tip-palm).normalized()
	var base := palm-axis*17
	draw_line(base,tip,Color("19131d"),3)
	draw_line(base,tip,Color("bc8258"),1)
	var side := axis.orthogonal()
	draw_colored_polygon(PackedVector2Array([tip,tip-axis*7+side*2,tip-axis*9,tip-axis*7-side*2]),Color("ba907a"))
	draw_line(tip,tip-axis*7+side*2,Color("ffe5c4"))
	for i in 3:
		draw_line(tip-axis*(9+i*2)-side,tip-axis*(9+i*2)+side,Color("e5ba82"))
	draw_rect(Rect2(palm.round()-Vector2(2,2),Vector2(4,4)),Color("59404c")*tint)
	if attacking and clock>WINDUP:
		var age := clampf((clock-IMPACT)/0.31,0,1)
		for i in 12:
			var dir := 1 if i%2 else -1
			var end := facing*REACH if clock>=IMPACT else tip
			var p := end-facing*(i*1.3+age*3)+side*dir*(1+age*(i%5+3))
			draw_circle(p.round(),1+age,Color(0.94,0.89,0.79,0.58*(1-age)*thrust))

static func arrow_art(canvas,tip,axis):
	var side = axis.orthogonal()
	var tail = tip-axis*23
	canvas.draw_line(tail,tip,Color("1d1522"),2.6)
	canvas.draw_line(tail,tip,Color("ce8956"),1)
	for signum in [-1,1]:
		canvas.draw_colored_polygon(PackedVector2Array([tip,tip-axis*7+side*signum*2.8,tip-axis*5]),Color("dae7db" if signum==1 else "748299"))
		for j in 3:
			var p = tail+axis*(2+j*1.5)
			canvas.draw_line(p,p-axis*2+side*signum*2,Color("b24942" if j else "efc387"),1.4)
