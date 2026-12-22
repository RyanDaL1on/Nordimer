extends RefCounted

const BEND = Vector2(-552,-1290)
const COVER = [Vector2(-627,-1298),Vector2(-476,-1300),Vector2(-611,-1367)]
var sprung := false

func plant_cover(field):
	for p in COVER:
		if not field.nearby(p,p).any(func(tree): return tree.position.distance_to(p)<12 and tree.kind=="Pine"):
			field.plant(p)

func check(field):
	if sprung or field.inside or field.hero.position.distance_to(BEND)>46:
		return
	sprung = true
	for i in COVER.size():
		var tree = COVER[i]
		var side = -1 if i==1 else 1
		var start = field.travel(tree+Vector2(0,-34),Vector2.ZERO)
		var tar = field.spawn_watch(start,true) if i==2 else field.spawn_tar(start)
		tar.pursuit = 6
		tar.sortie = tree+Vector2(29*side,-19)
		tar.sortie_time = 0.55
		tar.clock = -0.5
