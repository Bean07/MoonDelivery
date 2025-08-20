@tool
extends CollisionPolygon2D

@export var radius: float = 200.0 : set = _set_radius
@export var segments: int = 64 : set = _set_segments
@export var roughness: float = 0.04 : set = _set_roughness  # 4% radial jitter
@export var seed: int = 12345 : set = _set_seed
@export var max_concavity_warn: float = 0.25  # keep jitter modest to stay convex

func _set_radius(v): radius = max(1.0, v); _rebuild()
func _set_segments(v): segments = clampi(v, 8, 512); _rebuild()
func _set_roughness(v): roughness = clampf(v, 0.0, 0.5); _rebuild()
func _set_seed(v): seed = v; _rebuild()

func _ready() -> void:
	if Engine.is_editor_hint():
		_rebuild()

func _rebuild() -> void:
	if segments < 3: return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed

	var pts := PackedVector2Array()
	for i in range(segments):
		var theta := TAU * float(i) / float(segments)
		# small jitter; keep it modest so shape stays (mostly) convex
		var jitter := 1.0 + roughness * (rng.randf() * 2.0 - 1.0)
		var r := radius * jitter
		pts.append(Vector2(cos(theta), sin(theta)) * r)
	polygon = pts
