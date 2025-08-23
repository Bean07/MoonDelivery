extends Node2D
class_name RcsPort

@export var action_names: Array[StringName]
@export var fx: GPUParticles2D
@export var local_dir: Vector3 = Vector3(0, 1, 0)
@export var force := 10_000.0
@export var v_min := 600.0
@export var v_max := 700.0
@export var spread:= 3.0
