extends RigidBody2D

@onready var thrusters := get_tree().get_nodes_in_group("thrusters")
@onready var grav_forces: Vector2 = Vector2.ZERO


func _ready() -> void:
	can_sleep = false


func _physics_process(_delta: float) -> void:
	for thruster in thrusters:
		thruster.phy_tick(self)
	
	apply_force(grav_forces)

func apply_grav_forces(force: Vector2) -> void:
	grav_forces = force
