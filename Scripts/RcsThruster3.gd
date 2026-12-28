extends Node2D
class_name RcsThruster3

@export var ports: Array[RcsPort] = []

func _ready() -> void:
	for port in ports:
		var pm := FxUtils.get_process_material(port.fx)
		FxUtils.configure_fx(port.fx, 600, 0.3, true, true)
		FxUtils.configure_exhaust(pm, port.local_dir, port.v_min, port.v_max, port.spread)
		port.fx.emitting = false
		
	add_to_group("thrusters")

func phy_tick(body: RigidBody2D, apply_linear: bool, apply_angular) -> void:
	for port in ports:
		var fire := false
		
		for option in port.action_names:
			if Input.is_action_pressed(option):
				fire = true
		
		if port.fx.emitting != fire:
			port.fx.emitting = fire
		
		if not fire:
			continue
			
		var f_world: Vector2 = -port.force * Vector2(port.local_dir.x, port.local_dir.y).normalized().rotated(global_rotation)
		var r := port.global_position - body.global_position
		
		if apply_angular:
			body.apply_torque(r.cross(f_world))
		if apply_linear:
			body.apply_force(f_world)
