extends Node2D

@onready var player = $Ship
@onready var body   = $Body

func _physics_process(_delta: float) -> void:
	var Fg: Vector2 = (body.global_position - player.global_position)
	var F = 10000000*(Fg.normalized()/Fg.length())
	player.apply_grav_forces(F)
