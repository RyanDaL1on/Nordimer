extends Node2D

const COLORS = {
	"#":"120f20","h":"242031","H":"40384e","s":"d78961","S":"ffbd89",
	"w":"fff2d5","g":"baabb0","b":"543339","B":"926044","y":"f7bf65"
}
const FRONT = [
	".....####.....",
	"...##HHhh##...",
	"..#hHhhHhhh#..",
	".#HhhhHhhhHh#.",
	".#hhHhhh#hhh#.",
	"#hHhhh##S#hhh#",
	".#hhh#SSSS#h#.",
	".#h##S#SS#S##.",
	".#s#SS#SS#Ss#.",
	"..##sSSSSSs#..",
	"....#sssss#...",
	".....#####...."]
const BACK = [
	".....####.....",
	"...##HHhh##...",
	"..#hHhhHhhh#..",
	".#HhhhHhhhHh#.",
	".#hhHhhhhhhh#.",
	"#hHhhhhHhhhhh#",
	".#hhhHhhhhhh#.",
	".#hhhhhhhhhh#.",
	".#shhhhhhhhs#.",
	"..##hhhhh###..",
	"...##hh#h#....",
	".....####....."]
const SIDE = [
	".....####.....",
	"...##HHhh##...",
	"..#hHhhHhhh#..",
	".#HhhhHhhhHh#.",
	".#hhHhhhhhhh##",
	"#hHhhhhh##hhh#",
	".#hhhhh#SS#h#.",
	".#hhhss#SSS##.",
	".#hhhSs#SS#S#.",
	"..#hh#SSSSSS#.",
	"..#h##sssss#..",
	".....######..."]
const SHIRT = [
	"..##ggssgg##..",
	".#wwgwsswgww#.",
	".#wwwwggwwww#.",
	"..#gwwgwwgg#..",
	"..#gwwwwwgg#..",
	"..#ggwwwggg#..",
	"..#BBbyybbB#..",
	"..#bbb##bbb#.."]
const SLEEVE = [".##.","#ww#","#ww#","#wg#","#gg#","#BB#","#Ss#",".##."]
const LEG = ["#bbb#","#bBb#","#bbb#","#bb##","#BBb#","#bBb#","#####"]

var aim := Vector2.DOWN
var phase := 0.0
var time := 0.0
var tired := false
var moving := false
var dash := 0.0

func stamp(rows: Array, x: int, y: int):
	for j in rows.size():
		for i in rows[j].length():
			var key = rows[j][i]
			if key != ".":
				draw_rect(Rect2(x+i,y+j,1,1),Color(COLORS[key]))

func _draw():
	draw_rect(Rect2(-8,10,16,4),Color("101329a0"))
	draw_rect(Rect2(-6,9,12,6),Color("10132960"))
	var stride := sin(phase) if moving else 0.0
	var step := roundi(stride*2)
	var bob := int(absf(stride)>0.65) if moving else int(sin(time*3)>0.65)
	if tired:
		bob = roundi(1.5+sin(time*12))
	if dash > 0:
		bob = 2
		step = 2
	var away := aim.y < -0.5
	draw_set_transform(Vector2.ZERO,0,Vector2(-1 if aim.x<0 else 1,1))
	stamp(LEG,-5,7+mini(step,0))
	stamp(LEG,1,7-mini(2,maxi(step,0)))
	stamp(SHIRT,-7,-5+bob)
	if away:
		draw_rect(Rect2(-2,-5+bob,4,4),Color("baabb0"))
	stamp(SLEEVE,-9,-4+bob-step)
	stamp(SLEEVE,5,-4+bob+step)
	stamp(BACK if away else (SIDE if aim.y<0.5 else FRONT),-7,-16+bob)
	draw_set_transform(Vector2.ZERO)
	if tired:
		var t := fmod(time*2,1.0)
		draw_rect(Rect2(8+floor(t*4),-9-floor(t*6),3,2),Color(1,1,1,1-t))
	var dot := (aim*21).round()
	draw_circle(dot,2.5,Color("431d33"))
	draw_circle(dot,1.6,Color("ff494b"))
