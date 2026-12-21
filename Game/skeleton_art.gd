extends Node2D

# One grid square is one game pixel. Anchor at the feet.
var step := 0
var swing := -1.0
var direction := Vector2.LEFT
var design := 0
const PALETTE = {"#":"101123","b":"f5e8c2","s":"baa882","d":"786753","w":"eeffff","m":"a1b9c9","i":"51657d","n":"293348","l":"8d5134","h":"ce8150","g":"f4c163","r":"9c3437","t":"4eaca6"}
const SKULL = [
	"...#######...",
	"..#bbbbbbs#..",
	".#bbbbbsbbs#.",
	".#bbbbbsbbs#.",
	".#ssbbbbbss#.",
	".####sb####..",
	".##e##b#e##..",
	".#s##b#b##s#.",
	"..#bb###bs#..",
	"...#bsbsb#...",
	"...#sdsds#...",
	"....#####...."]
const BODY = [
	"......#s#......",
	"..####bbb####..",
	".#mwi#sss#imm#.",
	"#mmiil###lhimi#",
	"#ii#bbblbbb#in#",
	".#s##ss#ss##b#.",
	".#b#bbblbbb#s#.",
	"#s##.##l##.##b#",
	"#b###bb#bb##sb#",
	".##lhllgglll##.",
	"..##nnn##in##..",
	"...#in###nn#...",
	"...#bs#.#bs#...",
	"...#s#...#s#...",
	"...#b#...#b#...",
	"..#mb#...#bm#..",
	"..#in#...#ni#..",
	".#lll#...#lll#.",
	"######...######"]
const SHIELDS = [
	["...#####...","..#mgmmm#..",".#mlhlllm#.","#ilhllhlhi#","#mlhlggllm#","#mllgwiglm#","#ilhlgglli#","#ilhllhlhi#",".#illllli#.","..#imgmi#..","...#####..."],
	["############","#wmmmmmmmmmi#","#mrrrgggrrri#","#irrrrgrrrri#","#irgggggggri#","#irrrrgrrrri#",".#rrrrgrrrn#.",".#irrrgrri#..","..#irrgrin#..","...#irgrn#...","....#ign#....",".....#i#.....","......#......"],
	["....####....","..##gmmg##..",".#gttttttg#.","#mtnttttntm#","#ittnwwntti#","#itnwggwnti#","#itnwggwnti#","#ittnwwntti#","#itnttttnti#",".#gttttttg#.","..##giig##..","....####...."],
	[".####..####.","#mgmm##mmgm#","#mnnnmmnnni#","#innmbbmnnn#","#inmb##bmni#","#inmb##bmni#","#innmbbmnnn#","#innnggnnni#","#innnggnnni#",".#inmggmni#.","..#imggmi#..","...#mggm#...","....#mm#....",".....##....."]]

func pixels(x,y,rows):
	for j in rows.size():
		for k in rows[j].length():
			var c = rows[j][k]
			if c==".":
				continue
			var color = ["ff964b","ff5649","68fbff","cba2ff"][design] if c=="e" else PALETTE[c]
			var lift = 0
			if rows==BODY and j>=12:
				lift = mini(0,step if k<7 else -step)
			draw_rect(Rect2(x+k,y+j+lift,1,1),Color(color))

func _draw():
	draw_rect(Rect2(-11,-2,23,3),Color("08091899"))
	if design==1:
		pixels(-7,-21,["#rrr##","#rrr#.","#rr#..","#r#...","#rr#..","#r#..."])
	pixels(-7,-19,BODY)
	pixels(-6,-29,SKULL)
	match design:
		0:
			pixels(-6,-19,["..#lllhlhl#..","...#dllld#..."])
		1:
			pixels(-7,-34,["....####.......","...#rrr##......","..#rr#rr#......","..#r##rr#......","..#.#####......","...#mwmgi##....","..#mmimgmii#...",".#mmmiigmiin#..","#wmmmmmgmmmmi#.",".#in###i###in#.",".#in#..i...#n#.",".#in#......#n#."])
			pixels(-5,-17,["#rrrrrrhl#","#rrrlrrr#.",".#rrr###..","..#r#....."])
		2:
			pixels(-8,-31,[".....#######....","...##tttttnn#...","..#tttnnnnttn#..",".#ttn######ttn#.",".#tn#......#tn#.","#tt#........#tn#","#tn#........#tn#","#tn#........#tn#","#nn#........#tn#","#tn#........#nn#","#tt#........#tn#",".#tn#......#tn#.","..#tt######tn#..","...#nttttttn#...","....###gg###...."])
		3:
			pixels(-7,-33,[".#.....#.....#.",".#g#..#g#..#g#.",".#gg##ggg##gg#.",".#nngggggggnn#.",".#mmmnmgmnmmm#.",".#iiingggniii#.","..###nnmnn###..","..#n#..n..#n#..","..#n#.....#n#.."])
			pixels(-5,-17,["#gmm###mmg#",".#imgmgmi#.",".#niigiin#.","..#nmmmn#.."])
	pixels(3,-16-abs(step),SHIELDS[design])
	if swing>=0:
		var ray = direction.rotated(lerpf(-1.12,1.12,swing))
		var palm = Vector2(-6,-13)+ray*7
		var tip = palm+ray*22
		draw_line(Vector2(-6,-14),palm,Color("baa882"),3)
		draw_line(palm,tip,Color("101123"),5)
		draw_line(palm,tip,Color("a1b9c9"),3)
		draw_line(palm+ray.orthogonal(),tip,Color("eeffff"))
		draw_line(palm-ray.orthogonal()*5,palm+ray.orthogonal()*5,Color("f4c163"),2)
		return
	# A forward-pointing blade, guard and wrapped grip.
	for i in range(13):
		var x = -10-int(i/2)
		var y = -13-i
		pixels(x-2,y,["#wmi#"] if i<11 else [".#w#."])
	pixels(-14,-14,[".##.....",".#g#....","..#gggg#","..#bs##.","...#ll#.","....#g#."])
