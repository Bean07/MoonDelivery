extends RigidBody2D

@onready var anchor:  Node2D = $ExhaustAnchor
@onready var anchorR: Node2D = $RcsRigAnchor
@onready var anchorL: Node2D = $RcsLefAnchor

@onready var RegPartFx: GPUParticles2D = $ExhaustAnchor/RegularParticles
@onready var SupPartFx: GPUParticles2D = $ExhaustAnchor/SupperParticles
@onready var RigPartFx: GPUParticles2D = $RcsRigAnchor/RigParticles
@onready var LefPartFx: GPUParticles2D = $RcsLefAnchor/LefParticles



@export var reg_thrust: float = -10000.0
@export var sup_thrust: float = -50000.0
@export var rad_thrust: float = -1000000.0

func _ready() -> void:
	setup_fx()

func _physics_process(_dt: float) -> void:
	# Poll key input
	var thrust := Input.is_key_pressed(KEY_UP)
	var superT := Input.is_key_pressed(KEY_SHIFT)
	var lefT   := Input.is_key_pressed(KEY_LEFT)
	var rigT   := Input.is_key_pressed(KEY_RIGHT)
	
	
	# Update particles states
	if RegPartFx.emitting != thrust:
		RegPartFx.emitting = thrust
	if SupPartFx.emitting != superT:
		SupPartFx.emitting = superT
	if RegPartFx.emitting == SupPartFx.emitting:
		RegPartFx.emitting = false
	
	if RigPartFx.emitting != rigT:
		RigPartFx.emitting = rigT
	if LefPartFx.emitting != lefT:
		LefPartFx.emitting = lefT
		
	# Apply forces
	if thrust:
		var a := cos(rotation)
		var o := sin(rotation)
		apply_force(Vector2(-o, a) * (sup_thrust if superT else reg_thrust))

	if lefT:	apply_torque(rad_thrust)
	if rigT:	apply_torque(-rad_thrust)
	
	if Input.is_key_pressed(KEY_SPACE):
		set_linear_velocity(Vector2.ZERO)
		set_angular_velocity(0.0)


func setup_fx() -> void:
	# Ensure material exists after creation
	var RegPartPm := RegPartFx.process_material
	if RegPartPm == null or not (RegPartPm is ParticleProcessMaterial):
		RegPartPm = ParticleProcessMaterial.new()
	RegPartFx.process_material = (RegPartPm as ParticleProcessMaterial).duplicate(true)
	RegPartPm = RegPartFx.process_material as ParticleProcessMaterial
	
	var SupPartPm := SupPartFx.process_material
	if SupPartPm == null or not (SupPartPm is ParticleProcessMaterial):
		SupPartPm = ParticleProcessMaterial.new()
	SupPartFx.process_material = (SupPartPm as ParticleProcessMaterial).duplicate(true)
	SupPartPm = SupPartFx.process_material as ParticleProcessMaterial
	
	var RigPartPm := RigPartFx.process_material
	if RigPartPm == null or not (RigPartPm is ParticleProcessMaterial):
		RigPartPm = ParticleProcessMaterial.new()
	RigPartFx.process_material = (RigPartPm as ParticleProcessMaterial).duplicate(true)
	RigPartPm = RigPartFx.process_material as ParticleProcessMaterial
	
	var LefPartPm := LefPartFx.process_material
	if LefPartPm == null or not (LefPartPm is ParticleProcessMaterial):
		LefPartPm = ParticleProcessMaterial.new()
	LefPartFx.process_material = (LefPartPm as ParticleProcessMaterial).duplicate(true)
	LefPartPm = LefPartFx.process_material as ParticleProcessMaterial
	

	# World-space sim
	RegPartFx.local_coords = false
	RegPartFx.emitting = false
	RegPartFx.amount = 1800
	RegPartFx.lifetime = 3.0
	RegPartFx.fixed_fps = Engine.physics_ticks_per_second
	RegPartFx.interpolate = false    
	RegPartFx.fract_delta = false

	SupPartFx.local_coords = false
	SupPartFx.emitting = false
	SupPartFx.amount = 1800
	SupPartFx.lifetime = 1.0
	SupPartFx.fixed_fps = Engine.physics_ticks_per_second
	SupPartFx.interpolate = false    
	SupPartFx.fract_delta = false
	
	RigPartFx.local_coords = false
	RigPartFx.emitting = false
	RigPartFx.amount = 600
	RigPartFx.lifetime = 0.3
	RigPartFx.fixed_fps = Engine.physics_ticks_per_second
	RigPartFx.interpolate = false    
	RigPartFx.fract_delta = true
	
	LefPartFx.local_coords = false
	LefPartFx.emitting = false
	LefPartFx.amount = 600
	LefPartFx.lifetime = .3
	LefPartFx.fixed_fps = Engine.physics_ticks_per_second
	LefPartFx.interpolate = false    
	LefPartFx.fract_delta = true

	

	# Material tuning
	RegPartPm.gravity = Vector3.ZERO
	RegPartPm.spread = 27.0
	RegPartPm.inherit_velocity_ratio = 1.0 
	RegPartPm.initial_velocity_min = 200.0
	RegPartPm.initial_velocity_max = 300.0
	RegPartPm.direction = Vector3(0, 1, 0)
	
	SupPartPm.gravity = Vector3.ZERO
	SupPartPm.spread = 3.0
	SupPartPm.inherit_velocity_ratio = 1.0 
	SupPartPm.initial_velocity_min = 600.0
	SupPartPm.initial_velocity_max = 800.0
	SupPartPm.direction = Vector3(0, 1, 0)
	
	RigPartPm.gravity = Vector3.ZERO
	RigPartPm.spread = 3.0
	RigPartPm.inherit_velocity_ratio = 1.0 
	RigPartPm.initial_velocity_min = 600.0
	RigPartPm.initial_velocity_max = 700.0
	RigPartPm.direction = Vector3(1, 0, 0)
	
	LefPartPm.gravity = Vector3.ZERO
	LefPartPm.spread = 3.0
	LefPartPm.inherit_velocity_ratio = 1.0 
	LefPartPm.initial_velocity_min = 600.0
	LefPartPm.initial_velocity_max = 700.0
	LefPartPm.direction = Vector3(-1, 0, 0)
