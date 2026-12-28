extends Node2D

@export var sphere_of_influence: float = -1

@onready var grav_bodies := get_tree().get_nodes_in_group("GravitationalBody")
@onready var player = $Ship
@onready var MiniCam: Camera2D = $MiniMapPort/MiniCam

@export_file("*.tscn") var next_scene

var center_of_mass: Vector2 
var M_tot: float

func _ready() -> void:
	var sum_weighted_positions: Vector2 = Vector2.ZERO
	M_tot = 0
	for body in grav_bodies:
		M_tot += body.mass
		sum_weighted_positions += body.global_position
	
	center_of_mass = sum_weighted_positions / grav_bodies.size()
	var tick: Sprite2D = $tick
	tick.global_position = center_of_mass
	
	$MiniMapPort.world_2d = get_viewport().world_2d
	
	MiniCam.position = center_of_mass
	
	print(center_of_mass)
	print(M_tot)
	
	var bar: Sprite2D = $bar
	var bar_const: float = 60000.0
	bar.global_position = center_of_mass
	bar.scale = Vector2.ONE * M_tot/bar_const
	

func _physics_process(_delta: float) -> void:
	var Fnet: Vector2 = Vector2.ZERO
	for body in grav_bodies:
		var Fg: Vector2 = (body.global_position - player.global_position)
		var F = body.mass * (Fg.normalized()/Fg.length())
		Fnet += F
		
	player.apply_grav_forces(Fnet)
	
	#if player.position.length() >= 1000:
		#print("trig")
		#get_tree().change_scene_to_file(next_scene)
