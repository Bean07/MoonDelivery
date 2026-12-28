extends RigidBody2D
@export var parent_body: RigidBody2D
@export var pivot_point: PinJoint2D
@export var target_angle_extended_deg: float = 0
@export var target_angle_retracted_deg: float = 150
@export var spring_strength_Kp: float = 1000000.0
@export var spring_strength_Ki: float = 80000.0
@export var damping: float = 10.0
@export var max_torque:float = 200.0
@export var joint_softness = 2

@export var action_gear: String = "gear"
@export var extended: bool = true


var error: float
var error_accumulation: float = 0
var torque: float
var retracted_lock: bool = false


func _ready() -> void:
	center_of_mass_mode = RigidBody2D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = pivot_point.position
	pivot_point.softness = joint_softness
	
func _physics_process(_delta: float) -> void:
	if parent_body == null:
		return
	
	if Input.is_action_just_pressed(action_gear):
		extended = !extended
		retracted_lock = false
		pivot_point.softness = joint_softness
	
	if retracted_lock:
		rotation_degrees = target_angle_retracted_deg
		angular_velocity = 0
		return
	
	if extended:
		error = rotation - deg_to_rad(target_angle_extended_deg)
	else:
		error = rotation - deg_to_rad(target_angle_retracted_deg)
	 
	print(error)
	
	if !extended && abs(error) < 0.01:
		rotation_degrees = target_angle_retracted_deg
		retracted_lock = true
		pivot_point.softness = 0
		return
	
	#print(error_accumulation)
	
	if error_accumulation > 0.5:
		error_accumulation = 0.5;
	
	#print(error_accumulation)
	
	torque = -spring_strength_Kp * error - spring_strength_Ki * angular_velocity
	
	#print(torque)
	
	apply_torque(torque)
