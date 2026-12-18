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
			position += facing*minf(36*dt,delta.length()-32)
		elif clock>=0:
			clock = 0
			origin = position
			attacking = true
	queue_redraw()

func _draw():
	var direction := facing
	var bob := roundi(absf(sin(phase))) if stepping else 0
	var step := roundi(2*sin(phase)) if stepping else 0
	var flip := -1 if direction.x>0 else 1
	var red := flash>0
	var strike := 0.0
	if attacking:
		var end := direction*REACH
		strike = clampf((clock-WINDUP)/(IMPACT-WINDUP),0,1)*clampf((0.94-clock)/0.18,0,1)
		var tint := Color("ff6138") if clock>=IMPACT else Color("ffac56")
		if clock<0.88:
			draw_line(Vector2.ZERO,end,Color(tint,0.23),WIDTH*2)
			draw_circle(end,WIDTH,Color(tint,0.35))
			draw_circle(end,WIDTH,tint,false,1)
			draw_line(direction*12,end,tint,1)
	draw_rect(Rect2(-10,12,20,3),Color("101323aa"))
	draw_set_transform(Vector2.ZERO,0,Vector2(flip,1))
	draw_polyline(PackedVector2Array([Vector2(5,3),Vector2(12,8),Vector2(17,6),Vector2(16,3)]),Color("261c29"),2)
	pixels(self,FOOT,Vector2(-7+step,7+mini(0,-step)),red)
	pixels(self,FOOT,Vector2(1-step,7+mini(0,step)),red)
	pixels(self,BODY,Vector2(-6,-5+bob),red)
	pixels(self,HEAD,Vector2(-12,-15+bob),red)
	draw_set_transform(Vector2.ZERO)
	var shaft := direction.rotated(0.48*flip*(1-strike))
	var tip := shaft*lerpf(19,REACH,strike)
	var grip := tip-shaft*15
	draw_line(Vector2(-flip*6,-1+bob),grip,Color("201827"),4)
	draw_line(tip-shaft*34,tip,Color("20161d"),3)
	draw_line(tip-shaft*34,tip,Color("b17a50"),1)
	draw_colored_polygon(PackedVector2Array([tip,tip-shaft*7+shaft.orthogonal()*2,tip-shaft*6-shaft.orthogonal()*2]),Color("efd5b0"))
	draw_rect(Rect2(grip.round()-Vector2(2,2),Vector2(4,4)),Color("ff4531" if red else "624653"))
	if red and hp>0:
		for i in 4:
			draw_rect(Rect2(-8+i*4,-19,3,2),Color("ff6b53" if i<hp else "281b26"))
