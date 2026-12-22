extends SceneTree
func points(list):
	var result = []
	for p in list:
		result.append([roundi(p.x),roundi(p.y)])
	return result
func _initialize():
	var v = preload("res://valley.gd").new()
	var north = []
	var west = []
	for i in range(-5500,4700,20):
		north.append(Vector2(i,v.north(i)))
		west.append(Vector2(v.west(i),i))
	var data = {"north":points(north),"west":points(west),"river":points(v.river),"far":points(v.far_bank),"road":points(v.trail),"homes":points(v.buildings),"bridge":points([v.bridge,v.bridge+Vector2.RIGHT*v.span]),"stops":points(preload("res://wayfarers.gd").POINTS)}
	data.hut = points([preload("res://fen.gd").DOOR])[0]
	data.camps = points(preload("res://landmarks.gd").CAMPS)
	data.posts = points(preload("res://tar_posts.gd").BASES)
	data.routes = []
	for route in preload("res://pilgrim.gd").ROUTES:
		data.routes.append(points(route))
	var file = FileAccess.open("res://../Tools/atlas.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	v.flow.free()
	v.free()
	quit()
