extends Node2D

const COLORS = {
	"#":"120f20","h":"242031","H":"40384e","s":"d78961","S":"ffbd89",
	"w":"fff2d5","g":"baabb0","b":"663a32","B":"ad633b","L":"e69a56","d":"38212a","y":"f7bf65"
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
const DOWN_RIGHT = [
	".....####.....",
	"...##HHhh##...",
	"..#hHhhHhhh#..",
	".#HhhhHhhhHh#.",
	".#hhHhhhh#hh#.",
	"#hHhhhhh#S#hh#",
	".#hhhh##SSS#h#",
	".#hh#SS#SSS##.",
	".#hs#SS#SSS##.",
	"..#hsSSSSSSs#.",
	"...##sssss##..",
	".....#####...."]
const UP_RIGHT = [
	".....####.....",
	"...##HHhh##...",
	"..#hHhhHhhh#..",
	".#HhhhHhhhHh#.",
	".#hhHhhhhhhh##",
	"#hHhhhhHhhhh#.",
	".#hhhHhhhhhS#.",
	".#hhhhhhss#S#.",
	".#hhhhhhSs#s#.",
	"..#hhhhhh#s#..",
	"...#hh#hh##...",
	"....#####....."]
const SHIRT = [
	"..##ggssgg##..",
	".#wwgwsswgww#.",
	".#wwwwggwwww#.",
	"..#gwwgwwgg#..",
	"..#gwwwwwgg#..",
	"..#ggwwwggg#..",
	"..#BBbyybbB#..",
	"..#dbbyybdd#.."]
const PROFILE = [
	"...##ggssg##..",
	"..#wwgwwsgw#..",
	"..#gwwwwggw#..",
	"..#ggwwwwgw#..",
	"..#ggwwwwwg#..",
	"..#gggwwggg#..",
	"..#dBBbbbyy#..",
	"..#ddbbbbby#.."]
const REAR = [
	"..##gggggg##..",
	".#wwggggggww#.",
	".#gwwwwwwwwg#.",
	"..#gwwwwwwg#..",
	"..#ggwwwwgg#..",
	"..#gggwwggg#..",
	"..#BBbbbbBB#..",
	"..#dddddddd#.."]
const SLEEVE = [".##.","#ww#","#ww#","#wg#","#gg#","#BB#","#Ss#",".##."]
const THIGH = ["#bBbd#","#bBBb#","#bLBb#","#bBbd#","#bbbd#"]
const BOOTS = [
	["#BLBb#","#dbbd#","#bBBb##","#bBLLB#","#######"],
	["#BLBb#","#dbbd#","#bBBb#.","#bBLLB#",".######"],
	["#BLBb#","#dbbd#","#bBBb#","#bLLB#","######"],
	["#BLBb#","#dbbd##","#bBBbB#","#dbbd#.","#####.."],
	["#BLBb#","#dbbd#","#bBBb#","#dbbd#","######"]]
# Clockwise from east in screen coordinates.
const HEADS = [SIDE,DOWN_RIGHT,FRONT,DOWN_RIGHT,SIDE,UP_RIGHT,BACK,UP_RIGHT]
const STRIDE = [0,1,2,1,0,-1,-2,-1]
const LIFT = [2,1,0,0,0,0,0,1]
var travel := Vector2.DOWN
var show_indicator := true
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

func sector(v: Vector2) -> int:
	return posmod(floori(v.angle() * 8.0 / TAU + 0.5),8)

func leg(side: int, heading: int, frame: int, bob: int):
	var beat := (frame + (4 if side < 0 else 0)) % 8
	var reach: int = STRIDE[beat] if moving else 0
	var lift: int = LIFT[beat] if moving else 0
	var dx := roundi(cos(heading * TAU / 8))
	var dy := roundi(sin(heading * TAU / 8))
	var hip := side * (0 if moving and dy == 0 else 3)
	var x := hip + dx * reach * (2 if dy == 0 else 1)
	var y := 9 + dy * reach - lift + (side * dx if dy == 0 else 0)
	# Fill the knee between the fixed hip and swinging boot.
	stamp(THIGH,side*2-3,3+bob)
	stamp(THIGH,roundi(x*0.75)-3,y-4)
	var style: int = [0,1,2,1,0,3,4,3][heading]
	var flip := dx < 0 or (dx == 0 and side < 0)
	draw_set_transform(Vector2(x,y),0,Vector2(-1 if flip else 1,1))
	stamp(BOOTS[style],-3,0)
	draw_set_transform(Vector2.ZERO)

func _draw():
	draw_rect(Rect2(-8,11,16,4),Color("101329a0"))
	draw_rect(Rect2(-6,10,12,6),Color("10132960"))
	var frame := posmod(roundi(phase*8/TAU),8)
	var swing: int = STRIDE[frame] if moving else 0
	var bob := int(abs(swing)==2) if moving else int(sin(time*3)>0.65)
	if tired:
		bob = roundi(1.5+sin(time*12))
	if dash > 0:
		bob = 2
	var face := sector(aim)
	var heading := sector(travel) if moving else face
	var far_leg := -1 if heading in [0,1,7] else 1
	leg(far_leg,heading,frame,bob)
	leg(-far_leg,heading,frame,bob)
	var profile := face in [0,4]
	var rear := face in [5,6,7]
	draw_set_transform(Vector2.ZERO,0,Vector2(-1 if face in [3,4,5] else 1,1))
	stamp(SLEEVE,5,-4+bob+swing)
	stamp(REAR if rear else (SHIRT if face==2 else PROFILE),-7,-5+bob)
	stamp(SLEEVE,(-4-swing if profile else -9),-4+bob-roundi(swing*0.5))
	stamp(HEADS[face],-7,-16+bob)
	draw_set_transform(Vector2.ZERO)
	if tired:
		var t := fmod(time*2,1.0)
		draw_rect(Rect2(8+floor(t*4),-9-floor(t*6),3,2),Color(1,1,1,1-t))
	if not show_indicator:
		return
	var dot := (aim*21).round()
	draw_circle(dot,2.5,Color("431d33"))
	draw_circle(dot,1.6,Color("ff494b"))
