extends Node2D

@onready var grav_bodies := get_tree().get_nodes_in_group("GravitationalBody")
@onready var player = $Ship

func _physics_process(_delta: float) -> void:
	var Fnet: Vector2 = Vector2.ZERO
	for body in grav_bodies:
		var Fg: Vector2 = (body.global_position - player.global_position)
		var F = body.mass * (Fg.normalized()/Fg.length())
		Fnet += F
		
	player.apply_grav_forces(Fnet)
