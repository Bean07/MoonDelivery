extends Node2D
class_name MainThruster

@export_group("Fx")
@export var fx_reg: GPUParticles2D
@export var fx_sup: GPUParticles2D
@export var v_reg_min := 200.0
@export var v_reg_max := 300.0
@export var v_sup_min := 600.0
@export var v_sup_max := 800.0
@export var reg_spread:= 27.0
@export var sup_spread:= 3.0
@export var reg_dir   := Vector3(0, 1, 0)
@export var sup_dir   := Vector3(0, 1, 0)

@export_group("Forces")
@export var force_reg: float = 10_000.0
@export var force_sup: float = 50_000.0
@export var local_dir: Vector2 = Vector2(0,1)

@export_group("Input")
@export var action_reg_name: String
@export var action_sup_name: String


func _ready() -> void:
	var pm_reg := FxUtils.get_process_material(fx_reg)
	FxUtils.configure_fx(fx_reg, 1800, 3.0)
	FxUtils.configure_exhaust(pm_reg, reg_dir, v_reg_min, v_reg_max, reg_spread)
	fx_reg.emitting = false
	
	var pm_sup := FxUtils.get_process_material(fx_sup)
	FxUtils.configure_fx(fx_sup, 1800, 3.0)
	FxUtils.configure_exhaust(pm_sup, sup_dir, v_sup_min, v_sup_max, sup_spread)
	fx_reg.emitting = false
	
	add_to_group("thrusters")

func phy_tick(body: RigidBody2D, apply_linear: bool, _apply_angular) -> void:
	var sup_en := Input.is_action_pressed(action_sup_name) && Input.is_action_pressed(action_reg_name)
	var reg_en := (not sup_en) and Input.is_action_pressed(action_reg_name)
	
	if fx_reg.emitting != reg_en:
		fx_reg.emitting = reg_en
	if fx_sup.emitting != sup_en:
		fx_sup.emitting = sup_en
		
	if not (reg_en or sup_en):
		return
	
	
	var force: float = (force_sup if sup_en else force_reg)
	var f_world: Vector2 = -force * local_dir.normalized().rotated(global_rotation)
	if(apply_linear):
		body.apply_force(f_world)
