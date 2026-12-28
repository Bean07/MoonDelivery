extends StaticBody2D

@export var mass: float
@export var radius: float
@export var planet_name: String

func _ready() -> void:
	var dir = "res://Assets/gen/planets/%s/baked/%s_poly_points.tres" % [planet_name, planet_name]
	var res: PolygonPoints = load(dir)
	$Texture.polygon = res.points
	$CollisionBox.polygon = res.points
	#pass
