extends RigidBody2D
@export var camera: Camera2D
@onready var thrusters := get_tree().get_nodes_in_group("thrusters")
@onready var grav_forces: Vector2 = Vector2.ZERO

@export_group("Input")
@export var action_zoom_out: String = "zoomOut"
@export var action_zoom_in: String  = "zoomIn"
@export var zoom_sensitivity: float = 0.05

var apply_linear_force = true
var apply_angular_force = true

func _physics_process(_delta: float) -> void:
	for thruster in thrusters:
		thruster.phy_tick(self, apply_linear_force, apply_angular_force)
		
	if Input.is_action_just_pressed("zoomIn"):
		camera.zoom += Vector2(zoom_sensitivity, zoom_sensitivity)
		
	if Input.is_action_just_pressed("zoomOut"):
		if camera.zoom.x - zoom_sensitivity < 0.001:
			camera.zoom = Vector2(0.01,0.01)
		else:
			camera.zoom -= Vector2(zoom_sensitivity, zoom_sensitivity)
	
	apply_force(grav_forces)
	

func apply_grav_forces(force: Vector2) -> void:
	grav_forces = force
	camera.rotation = force.angle() - rotation - PI/2
	
func freeze_ship(freeze_linear: bool) -> void:
	apply_linear_force = !freeze_linear
