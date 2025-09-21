extends Node
class_name FxUtils

static func get_process_material(pm_parent: GPUParticles2D) -> ParticleProcessMaterial:
	var pm := pm_parent.process_material
	if pm == null or not (pm is ParticleProcessMaterial):
		pm = ParticleProcessMaterial.new()
		pm_parent.process_material = pm
	else:
		pm_parent.process_material = (pm as ParticleProcessMaterial).duplicate(true)
	return pm_parent.process_material as ParticleProcessMaterial
	
static func configure_fx(particles: GPUParticles2D, amount := 600, lifetime := 0.4, interpolate := false, fract_delta := false, fixed_fps := Engine.physics_ticks_per_second, local_coords := false) -> void:
	particles.amount = amount
	particles.lifetime = lifetime
	particles.interpolate = interpolate
	particles.fract_delta = fract_delta
	particles.fixed_fps = fixed_fps
	particles.local_coords = true # set to local_coords
	
static func configure_exhaust(pm: ParticleProcessMaterial, dir: Vector3, v_min := 400.0, v_max := 600.0, spread := 6.0, inherit_v := 1.0) -> void:
	pm.direction = dir
	pm.initial_velocity_min = v_min
	pm.initial_velocity_max = v_max
	pm.spread = spread
	pm.inherit_velocity_ratio = 0 # set to  inherit_v
	pm.gravity = Vector3.ZERO
