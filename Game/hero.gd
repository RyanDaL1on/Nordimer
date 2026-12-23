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
var equipment
var helmet := false
var wear := 0
var injured := false
const DENT = ["....#####....","...#WMM#M#...","..#WWM#MMM#..",".#WMJM#MMMM#.",".#MMMMMJMMJ#.","#JJJJJJJJJJJ#","#MyMMMMMMMyJ#",".###########."]
const CRACKED = ["...###..#....","..#MM#.#M##..","..#WMJ#MMMJ#.",".#WMJ#M#MJJ#.",".#MJ#MMJ#MJ#.","#JJ#JJJJJ#JJ#","#My#MMDMM#yJ#",".##.#####.##."]

const STRIDE = [0,1,2,1,0,-1,-2,-1]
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

func hand_position(slot: int) -> Vector2:
	var pose := animation_pose()
	var mirrored := pose.w in [3,4,5]
	var near_arm := slot == (5 if pose.w in [3,6,7] else 4)
	var arm = -1 if near_arm else 1
	var side = arm*(-1 if mirrored else 1)
	return wrist(side,pose.z*0.65)

func wrist(side,bob):
	var stride = sin(phase)*side if moving else 0.0
	return Vector2(side*6.25,3.8+bob-absf(stride)*0.65)-travel*stride*1.65

func sleeve(side,bob,mirror):
	var shoulder = Vector2(side*5.0,-5.4+bob)
	var hand = wrist(side*mirror,bob)*Vector2(mirror,1)
	var elbow = shoulder.lerp(hand,0.55)+Vector2(side*0.75,0)
	var cuff = elbow.lerp(hand,0.61)
	segment(shoulder,elbow,4.1,"15121b")
	segment(elbow,cuff,4.5,"15121b")
	segment(cuff,hand,3.4,"15121b")
	segment(shoulder,elbow,3.1,"c7bdae")
	segment(elbow,cuff,3.4,"a69c95")
	segment(elbow-Vector2(0.5,0),cuff-Vector2(0.5,0.5),1.7,"ded3bb")
	segment(hand,hand,2.2,"ce906d")

var punch := 0.0
var punch_dir := Vector2.RIGHT

func punch_arm(x: int,y: int,mirror: int):
	var reach := smoothstep(0,0.36,punch)*(1.0-smoothstep(0.43,1,punch))
	var shoulder := Vector2(x+2,y+2)
	var axis := Vector2(punch_dir.x*mirror,punch_dir.y)
	var target := shoulder*0.4+axis*14.5
	var fist := (shoulder+Vector2(0,9)).lerp(target,reach)
	var elbow := shoulder.lerp(fist,0.48)+Vector2(signf(shoulder.x)*2,2)*(1.0-reach)
	var cuff = elbow.lerp(fist,0.57)
	segment(shoulder,elbow,4.3,"17131d")
	segment(elbow,cuff,4.6,"17131d")
	segment(cuff,fist,3.8,"17131d")
	segment(shoulder,elbow,3.2,"d4c9b9")
	segment(elbow,cuff,3.4,"afa59a")
	segment(cuff,fist,2.4,"84523e")
	segment(fist,fist,2.9,"e0a47d")

const ART = preload("res://gothic.gd")

func helm(face,mirror,bob):
	var side = face in [0,4]
	var rear = face in [5,6,7]
	var shape = [
		".......####.......",
		".....##WMJD##.....",
		"...##WMMJDJJJ##...",
		"..#WMMJJJDJJJDD#..",
		".#WMJJJJMDJJJDDD#.",
		".#MJJJJJMDJJJDDD#.",
		"#MJJJJJJMDJJDDDDD#",
		"#JDDDDDDDDDDDDDDD#",
		"#yBBByBBBBBByBBBb#",
		".################."]
	if rear:
		shape += ["#JJJDJJJDJJJDJJJD#","#DJJDJJJDJJJDJJDD#",".#DDDDDDDDDDDDDD#.","..##############.."]
	elif side:
		shape += [".#JJJJDD#......#..",".#JJJDD#.......#..",".#JJJDD#..........","..#JDDD#..........","...####..........."]
	else:
		shape += [".#JD#...JD...#DD#.",".#JD#...JD...#DD#.",".#JD#...JD...#DD#.","..#D#........#D#..","...##........##..."]
	draw_set_transform(position_offset+Vector2(mirror if side else 0,-17+bob),0,Vector2(0.5*mirror,0.5))
	stamp(shape,-9,0)
	if wear>0:
		stamp(["#D.",".#D","#D."],-4,3)
	if wear==2:
		stamp(["..#",".#.","#..",".#.","#..","##."],2,4)
	draw_set_transform(Vector2.ZERO,0,Vector2(mirror,1))

var position_offset := Vector2.ZERO

# Place each heel along the travel axis. Only the returning foot lifts.
func leg_pose(side,dir):
	var stride = sin(phase)*side if moving else 0.0
	var lift = maxf(0.0,cos(phase)*side) if moving else 0.0
	var hip = Vector2(side*(2.15-absf(dir.x)*0.85),2)
	var ankle = Vector2(side*(2.8-absf(dir.x)*1.85),10.5)
	ankle += Vector2(dir.x*4.9,dir.y*1.9)*stride-Vector2(0,2.7*lift)
	var knee = hip.lerp(ankle,0.53)+Vector2(dir.x*2.2,dir.y-0.8)*lift
	return [hip,knee,ankle]

func segment(a,b,width,color):
	var count = maxi(1,ceili(a.distance_to(b)*2))
	for i in count+1:
		var p = (a.lerp(b,float(i)/count)*2).round()*0.5
		draw_rect(Rect2(p-Vector2.ONE*width/2,Vector2.ONE*width),Color(color))

func leg(points,dir,side):
	var hip = points[0]
	var knee = points[1]
	var heel = points[2]
	var toe = heel+Vector2(dir.x*2.8+side*(0.35 if moving else 1.25),dir.y*1.65)
	segment(hip,knee,4.6,"110e18")
	segment(knee,heel,3.7,"110e18")
	segment(heel,toe,3.6,"110e18")
	segment(hip,knee,3.4,"463334")
	segment(hip-Vector2(0.5,0),knee-Vector2(0.5,0),1.5,"5c4140")
	segment(knee,heel,2.6,"382524")
	segment(knee.lerp(heel,0.38),knee.lerp(heel,0.48),2.4,"765037")
	if dir.y< -0.1:
		segment(toe,heel,2.5,"3a2522")
		segment(heel-Vector2(1,0),heel+Vector2(1,0),1.2,"80543c")
	else:
		segment(heel,toe,2.3,"58382b")
		segment(heel-Vector2(0,0.6),toe-Vector2(0,0.6),1,"926243")
	if equipment and equipment.slots[3] in equipment.STEEL:
		segment(toe,toe,2.4,"9daeb9" if equipment.slots[3]==equipment.STEEL[0] else "53606b")

func _draw():
	draw_rect(Rect2(-9,11,18,3),Color("080911a0"))
	var pose = animation_pose()
	var face = pose.w
	var mirror = -1 if face in [3,4,5] else 1
	var rear = face in [5,6,7]
	var bob = 0.8*absf(sin(phase)) if moving and not tired and not injured and dash<=0 else pose.z*0.65
	var lean = 0.0
	if equipment and equipment.swing>0:
		var progress = 1.0-equipment.swing/equipment.duration
		lean = smoothstep(0,0.35,progress)*(1-smoothstep(0.42,1,progress))
		position_offset = equipment.heading*lean*2.5
	else:
		position_offset = Vector2.ZERO
	if equipment:
		equipment.draw_held(self,face,true)
	var dir = Vector2.RIGHT.rotated(sector(travel if moving else aim)*PI/4)
	var left = leg_pose(-1,dir)
	var right = leg_pose(1,dir)
	var order = [-1,1] if left[2].y<=right[2].y else [1,-1]
	for side in order:
		leg(left if side<0 else right,dir,side)
	draw_set_transform(position_offset,0,Vector2(mirror,1))
	ART.layer(self,"body",Vector2(0,bob))
	if rear:
		ART.layer(self,"linen_back",Vector2(0,bob))
	var active = -1
	if equipment:
		active = signi(roundi(hand_position(equipment.active_hand).x*mirror))
	for side in [-1,1]:
		if side==active and (punch>0 or (equipment and equipment.swing>0 and equipment.armed)):
			continue
		sleeve(side,bob,mirror)
	if rear and punch>0:
		punch_arm(active*5-2,-7+pose.z,mirror)
	if not rear and equipment and equipment.slots[1] in equipment.BRONZE:
		stamp(PLATE,-4,-6+pose.z)
		if equipment.slots[1]!=equipment.BRONZE[0]:
			stamp(["#.",".#","#."],-3,-5+pose.z)
		if equipment.slots[1]==equipment.BRONZE.back():
			stamp(["..#",".#.","#..",".#."],1,-3+pose.z)
	if injured:
		stamp([".R..","RbR.","bRR.","..R."],-4,-5+pose.z)
	var head = ["side","quarter","front","quarter","side","away","back","away"][face]
	ART.layer(self,head,Vector2(1 if face in [0,4] else 0,bob+int(injured)))
	if helmet:
		helm(face,mirror,bob+int(injured))
	if punch>0 and not rear:
		punch_arm(active*5-2,-7+pose.z,mirror)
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
