extends Node2D

const PLATE = ["#y#...#y#","#ByyyyLB#","#yLBBBLy#","#B##y##B#","#LLByBLL#","#BB###BB#",".#LBBBL#.",".#######."]
func aim_point():
	var reach = minf(21,equipment.get_parent().tuning["Pickup radius"]) if equipment else 21
	return position+(aim*reach).round()

const COLORS = {
	"#":"120f20","h":"242031","H":"40384e","s":"d78961","S":"ffbd89",
	"w":"fff2d5","g":"baabb0","R":"ad2833","b":"663a32","B":"ad633b","L":"e69a56","d":"38212a","y":"f7bf65",
	"W":"effaff","M":"a3c0d3","J":"607a99","D":"36455c"
}
const IRON = [".....####.....","...##WMMM##...","..#WWMJMMMJ#..",".#WMMMJMMMJJ#.",
	".#MMJJJMMJJJ#.","#JJJJJJJJJJJD#","#MyMMMMMMMMyJ#",".##JJJJJJJJ##."]
const VISOR = [".#J#......#J#.",".#M#......#M#.",".#D#......#D#.","..#........#.."]
const SIDE_GUARD = [".#JJMJ#.......",".#DJMJ#.......","..#DJJ#.......","...###........"]
const NECK = [".#JJMJJJJJMJ#.",".#DJJJJJJJJD#.","..#DDDDDDDD#..","...########..."]
var equipment
var helmet := false
var wear := 0
var injured := false
const DENT = ["....#####....","...#WMM#M#...","..#WWM#MMM#..",".#WMJM#MMMM#.",".#MMMMMJMMJ#.","#JJJJJJJJJJJ#","#MyMMMMMMMyJ#",".###########."]
const CRACKED = ["...###..#....","..#MM#.#M##..","..#WMJ#MMMJ#.",".#WMJ#M#MJJ#.",".#MJ#MMJ#MJ#.","#JJ#JJJJJ#JJ#","#My#MMDMM#yJ#",".##.#####.##."]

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
const SLEEVE = [".gg.","gwwg","#wwg","#wwg","#wg#","#gg#","#Bb#","#Ss#",".##."]
const THIGH = ["#bBbb#","#bBBb#","#bLBb#","#bBbd#","#bbbd#"]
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
	# Keep the ankle under its hip at rest. Only the stride moves it sideways.
	var hip := side * (1 if dy == 0 else 2)
	var x := hip + dx * reach
	if dy == 0 and moving:
		x = dx * roundi(reach * 1.5)
	elif dy != 0 and dx != 0:
		x = hip + dx * signi(reach)
	var y := 9 + dy * reach - lift + (side * dx if dy == 0 else 0)
	var knee := roundi(lerpf(hip,x,0.65))
	stamp(THIGH,hip-3,3+bob)
	stamp(THIGH,knee-3,y-4)
	var style: int = [0,1,2,1,0,3,4,3][heading]
	var flip := dx < 0 or (dx == 0 and side < 0)
	draw_set_transform(Vector2(x,y),0,Vector2(-1 if flip else 1,1))
	stamp(BOOTS[style],-3,0)
	if equipment and equipment.slots[3] in equipment.STEEL:
		stamp([".WMM","JJJD"],0,2)
		if equipment.slots[3]!=equipment.STEEL[0]:
			stamp(["#D"],1,2)
	draw_set_transform(Vector2.ZERO)

func sleeve(x: int, y: int, swing: int, profile: bool):
	# The shoulder stays sewn into the shirt. Only the forearm swings.
	for i in SLEEVE.size():
		var offset := sleeve_offset(i,swing,profile)
		stamp([SLEEVE[i]],x+offset.x,y+i+offset.y)

func animation_pose() -> Vector4i:
	var frame := posmod(roundi(phase*8/TAU),8)
	var swing: int = STRIDE[frame] if moving else 0
	var bob := int(abs(swing)==2) if moving else int(sin(time*3)>0.65)
	if tired:
		bob = roundi(1.5+sin(time*12))
	if injured:
		bob += 1
	if dash > 0:
		bob = 2
	var face := sector(punch_dir if punch>0 else aim)
	return Vector4i(frame,swing,bob,face)

func sleeve_offset(row: int, swing: int, profile: bool) -> Vector2i:
	if profile:
		return Vector2i(roundi(clampf((row-2)/5.0,0,1)*swing),0)
	return Vector2i(0,-int(row>=6 and swing>0))

func hand_position(slot: int) -> Vector2:
	var pose := animation_pose()
	var profile := pose.w in [0,4]
	var mirrored := pose.w in [3,4,5]
	var near_arm := slot == (5 if pose.w in [3,6,7] else 4)
	var x := (-4 if profile else -8) if near_arm else (2 if profile else 4)
	var offset := sleeve_offset(7,-pose.y if near_arm else pose.y,profile)
	return Vector2((x+2+offset.x)*(-1 if mirrored else 1),2.5+pose.z+offset.y)

var punch := 0.0
var punch_dir := Vector2.RIGHT

func punch_arm(x: int,y: int,mirror: int):
	var reach := smoothstep(0,0.36,punch)*(1.0-smoothstep(0.43,1,punch))
	var shoulder := Vector2(x+2,y+2)
	var target := Vector2(punch_dir.x*mirror,punch_dir.y)*18
	var fist := (shoulder+Vector2(0,5)).lerp(target,reach)
	var elbow := shoulder.lerp(fist,0.48)+Vector2(-2,2)*(1.0-reach)
	for layer in 2:
		for j in 15:
			var u := j/14.0
			var p := shoulder.lerp(elbow,u*2) if u<0.5 else elbow.lerp(fist,u*2-1)
			var c := "w" if j<7 else ("g" if j<10 else ("B" if j<12 else "S"))
			var size := 5-layer*2
			draw_rect(Rect2(p.round()-Vector2.ONE*floorf(size/2.0),Vector2.ONE*size),Color(COLORS["#" if layer==0 else c]))

func _draw():
	draw_rect(Rect2(-8,11,16,4),Color("101329a0"))
	draw_rect(Rect2(-6,10,12,6),Color("10132960"))
	var pose := animation_pose()
	var frame := pose.x
	var swing := pose.y
	var bob := pose.z
	var face := pose.w
	var heading := sector(travel) if moving else face
	var far_leg := -1 if heading in [0,1,7] else 1
	if equipment:
		equipment.draw_held(self,face,true)
	leg(far_leg,heading,frame,bob)
	leg(-far_leg,heading,frame,bob)
	var profile := face in [0,4]
	var rear := face in [5,6,7]
	draw_set_transform(Vector2.ZERO,0,Vector2(-1 if face in [3,4,5] else 1,1))
	var shoulder_y := -5+bob
	var near_slot := 5 if face in [3,6,7] else 4
	var punch_near: bool = not equipment or equipment.active_hand==near_slot
	if punch<=0 or punch_near:
		sleeve(2 if profile else 4,shoulder_y,swing,profile)
	stamp(REAR if rear else (SHIRT if face==2 else PROFILE),-7,shoulder_y)
	if equipment and equipment.slots[1] in equipment.BRONZE:
		stamp(PLATE if not rear else ["#B#####B#","#LyBBByL#","#BBBBBBB#","#byyyybb#","#BBBBBBB#","#byyyybb#",".#BBBBB#."],-4,shoulder_y)
		var damage = equipment.BRONZE.find(equipment.slots[1])
		if damage>0:
			stamp(["#.",".#","#."],-3,shoulder_y+1)
		if damage==2:
			stamp(["..#",".#.","#..",".#."],1,shoulder_y+3)
	var arm_x := -4 if profile else -8
	if punch<=0 or not punch_near:
		sleeve(arm_x,shoulder_y,-swing,profile)
	if not punch_near:
		arm_x = 2 if profile else 4
	if punch>0 and rear:
		punch_arm(arm_x,shoulder_y,-1 if face==5 else 1)
	if injured:
		stamp([".R..","RbR.","bRR.","..R."],-2,shoulder_y+3)
		var drop := fmod(time*1.6,1.0)
		draw_rect(Rect2(4,shoulder_y+6+floor(drop*9),1,2),Color("b12f31"))
	var slump := 2 if injured else 0
	stamp(HEADS[face],-7,-16+bob+slump)
	if helmet:
		stamp(CRACKED if wear==2 else (DENT if wear==1 else IRON),-7,-17+bob+slump)
		stamp(NECK if rear else (VISOR if face==2 else SIDE_GUARD),-7,-9+bob+slump)
	if punch>0 and not rear:
		punch_arm(arm_x,shoulder_y,-1 if face in [3,4] else 1)
	draw_set_transform(Vector2.ZERO)
	if tired:
		var t := fmod(time*2,1.0)
		draw_rect(Rect2(8+floor(t*4),-9-floor(t*6),3,2),Color(1,1,1,1-t))
	if equipment:
		equipment.draw_held(self,face,false)
	if not show_indicator:
		return
	var dot = aim_point()-position
	draw_circle(dot,2.5,Color("431d33"))
	draw_circle(dot,1.6,Color("ff494b"))
