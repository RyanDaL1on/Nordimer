extends Node2D

const REACH := 39.0
const WIDTH := 5.0
const WINDUP := 0.55
const IMPACT := 0.68
static var SHEET: Texture2D = sheet_texture()

static func sheet_texture() -> Texture2D:
	# Support the portable launcher before Godot has populated its import cache.
	var path := "res://tar_sheet.png"
	if FileAccess.file_exists(ProjectSettings.globalize_path(path)) and not FileAccess.file_exists("res://.godot/uid_cache.bin"):
		var source := Image.load_from_file(path)
		source.generate_mipmaps()
		return ImageTexture.create_from_image(source)
	return load(path)

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS

var hp := 4
var flash := 0.0
var phase := 0.0
var facing := Vector2.LEFT
var clock := -0.45
var attacking := false
var stepping := false
var world
var origin := Vector2.ZERO

func hit(amount):
	if hp<=0:
		return
	hp = maxi(0,hp-amount)
	flash = 0.2
	attacking = false
	clock = -0.32
	queue_redraw()

func tick(dt):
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
			var tip := origin+facing*REACH
			var closest := Geometry2D.get_closest_point_to_segment(world.hero.position,origin,tip)
			if closest.distance_to(world.hero.position)<=WIDTH:
				world.spear_hit(facing)
		if clock>=1.08:
			clock = -0.55
			attacking = false
	elif flash<=0:
		if delta.length()>0.1:
			facing = delta.normalized()
		if delta.length()>32:
			stepping = true
			phase += dt*12
			position = world.travel(position,facing*minf(36*dt,delta.length()-32))
		elif clock>=0:
			clock = 0
			origin = position
			attacking = true
	queue_redraw()

func _draw():
	var flip := -1 if facing.x>0 else 1
	var frame: int = [0,1,0,2][int(phase*0.75)%4] if stepping else 0
	var thrust := 0.0
	var pull := 0.0
	if attacking:
		pull = smoothstep(0.0,WINDUP,clock)*(1-smoothstep(WINDUP,IMPACT,clock))
		thrust = smoothstep(WINDUP,IMPACT,clock)*(1-smoothstep(0.78,1.04,clock))
		if thrust>0.45:
			frame = 3
	var bob := int(stepping and frame==0)
	var offset := Vector2(0,bob)-facing*pull*3
	var tint := Color(2.8,0.24,0.25) if flash>0 else Color.WHITE
	draw_rect(Rect2(-12,12,24,4),Color("101323aa"))
	draw_set_transform(offset.round(),0,Vector2(flip,1))
	var cell := SHEET.get_size()/2
	var region := Rect2(Vector2(frame%2,floori(frame/2.0))*cell,cell)
	draw_texture_rect_region(SHEET,Rect2(-21,-26,42,42),region,tint)
	draw_set_transform(Vector2.ZERO)
	var palm: Vector2 = [Vector2(-6,-3),Vector2(-11,-4),Vector2(-12,-5),Vector2(-19,-7)][frame]
	palm.x *= flip
	palm += offset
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
	if flash>0 and hp>0:
		for i in 4:
			draw_rect(Rect2(-8+i*4,-29,3,2),Color("ff6b53" if i<hp else "281b26"))
