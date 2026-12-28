extends Node2D

@onready var player = $Ship

func _ready() -> void:
	player.call_deferred("freeze_ship", true);
	print("ran")
