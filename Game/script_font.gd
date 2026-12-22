extends RefCounted

static var face: SystemFont
static func get_face() -> SystemFont:
	if not face:
		face = SystemFont.new()
		face.font_names = PackedStringArray(["Gabriola","Lucida Calligraphy","Palatino Linotype","Georgia","serif"])
		face.font_italic = true
	return face
