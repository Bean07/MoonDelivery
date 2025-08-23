@tool
extends Polygon2D

@export var collision_poly_2d: CollisionPolygon2D

# Backing dynamic fields
var _build_poly_btn := false
var _rand_seed: int = 12345
var _radius: float = 200.0
var _segments: int = 64
var _roughness: float = 0.04

var _rebuild_col_btn := false

var _bake_btn := false
var _res_path: String = "res://Assets/gen/planets"
var _unbake_btn := false
var _freeze_after_bake := true

# Runtime state
var points_res: PolygonPoints
var _frozen := false
var pts: PackedVector2Array

# ---------- Dynamic property list: groups + read-only when frozen ----------
func _get_property_list() -> Array[Dictionary]:
	if not Engine.is_editor_hint():
		return []
	var props: Array[Dictionary] = []
	var base := PROPERTY_USAGE_DEFAULT
	var ro := base | PROPERTY_USAGE_READ_ONLY
	var u := ro if _frozen else base

	# Group 1
	props.append({ "name": "Generate Polygon", "type": TYPE_NIL, "usage": PROPERTY_USAGE_GROUP })
	props.append({ "name": "build_poly", "type": TYPE_BOOL, "usage": u })
	props.append({ "name": "rand_seed", "type": TYPE_INT, "usage": u })
	props.append({ "name": "radius", "type": TYPE_FLOAT, "usage": u, "hint": PROPERTY_HINT_RANGE, "hint_string": "1.0,4096.0,0.1,or_greater" })
	props.append({ "name": "segments", "type": TYPE_INT, "usage": u, "hint": PROPERTY_HINT_RANGE, "hint_string": "8,512,1,or_greater" })
	props.append({ "name": "roughness", "type": TYPE_FLOAT, "usage": u, "hint": PROPERTY_HINT_RANGE, "hint_string": "0.0,0.5,0.001,or_greater" })

	# Group 2
	props.append({ "name": "Make Collision Polygon", "type": TYPE_NIL, "usage": PROPERTY_USAGE_GROUP })
	props.append({ "name": "rebuild_collision_shape", "type": TYPE_BOOL, "usage": u })

	# Group 3
	props.append({ "name": "Bake Polygon Resource", "type": TYPE_NIL, "usage": PROPERTY_USAGE_GROUP })
	props.append({ "name": "bake_res", "type": TYPE_BOOL, "usage": u })
	props.append({ "name": "res_path", "type": TYPE_STRING, "usage": u, "hint": PROPERTY_HINT_DIR })
	# Keep UNBAKE always editable so you can unlock
	props.append({ "name": "unbake", "type": TYPE_BOOL, "usage": base })
	props.append({ "name": "freeze_after_bake", "type": TYPE_BOOL, "usage": u })

	return props

func _get(p: StringName):
	match String(p):
		"build_poly": return _build_poly_btn
		"rand_seed": return _rand_seed
		"radius": return _radius
		"segments": return _segments
		"roughness": return _roughness

		"rebuild_collision_shape": return _rebuild_col_btn

		"bake_res": return _bake_btn
		"res_path": return _res_path
		"unbake": return _unbake_btn
		"freeze_after_bake": return _freeze_after_bake
		_: return null

func _refresh_inspector() -> void:
	notify_property_list_changed()

func _set(p: StringName, v) -> bool:
	if not Engine.is_editor_hint():
		return false

	# Ignore the transient nulls the Inspector sends during refresh.
	if v == null:
		return true

	match String(p):
		"build_poly":
			_build_poly_btn = false
			_frozen = false
			call_deferred("_refresh_inspector")  # avoid mid-call nulls
			_maybe_rebuild()
			return true

		"rand_seed":
			if typeof(v) == TYPE_INT:
				_rand_seed = v
				_maybe_rebuild()
			return true

		"radius":
			if typeof(v) == TYPE_FLOAT:
				_radius = max(1.0, v)
				_maybe_rebuild()
			return true

		"segments":
			if typeof(v) == TYPE_INT:
				_segments = clampi(v, 8, 512)
				_maybe_rebuild()
			return true

		"roughness":
			if typeof(v) == TYPE_FLOAT:
				_roughness = clampf(v, 0.0, 0.5)
				_maybe_rebuild()
			return true

		"rebuild_collision_shape":
			_rebuild_col_btn = false
			_build_collision_shape()
			return true

		"bake_res":
			if typeof(v) == TYPE_BOOL and v:
				_bake_res_internal()
			_bake_btn = false
			return true

		"res_path":
			if typeof(v) == TYPE_STRING:
				_res_path = v
			return true

		"unbake":
			if typeof(v) == TYPE_BOOL and v:
				_unbake_res_internal()
			_unbake_btn = false
			call_deferred("_refresh_inspector")
			return true

		"freeze_after_bake":
			if typeof(v) == TYPE_BOOL:
				_freeze_after_bake = v
			return true

		_:
			return false

# ---------- Behavior ----------
func _ready() -> void:
	if not Engine.is_editor_hint():
		return

	# If we already have a baked resource, use it and freeze.
	var dir = "res://Assets/gen/planets/%s/baked/%s_poly_points.tres" % [get_parent().planet_name, get_parent().planet_name]
	var try_res: PolygonPoints = load(dir)
	if try_res != null:
		polygon = try_res.points
		_frozen = true
		notify_property_list_changed()
		_build_collision_shape()
		return

	# If the scene already has polygon points saved, keep them.
	if polygon.size() > 0:
		_build_collision_shape()
		return

	# Otherwise, generate a fresh shape.
	_rebuild()


func _maybe_rebuild() -> void:
	if Engine.is_editor_hint() and not _frozen:
		_rebuild()

func _rebuild() -> void:
	if _segments < 3: return
	var rng := RandomNumberGenerator.new()
	rng.seed = _rand_seed

	pts = PackedVector2Array()
	for i in range(_segments):
		var theta := TAU * float(i) / float(_segments)
		var jitter := 1.0 + _roughness * (rng.randf() * 2.0 - 1.0)
		var r := _radius * jitter
		pts.append(Vector2(cos(theta), sin(theta)) * r)
	polygon = pts
	_build_collision_shape()

func _build_collision_shape() -> void:
	if is_instance_valid(collision_poly_2d):
		collision_poly_2d.polygon = polygon

func _bake_res_internal() -> void:
	if not Engine.is_editor_hint(): return

	var res: PolygonPoints = PolygonPoints.new()
	res.points = polygon.duplicate()

	var planet_name := "error"
	var parent := get_parent()
	if is_instance_valid(parent):
		var cand = parent.get("planet_name")
		if typeof(cand) == TYPE_STRING and cand != "": planet_name = cand

	var dir := "%s/%s/baked" % [_res_path, planet_name]
	# Ensure directory exists
	DirAccess.make_dir_recursive_absolute(dir)

	var safe_name := String(planet_name).replace("/", "_")
	var out_path := "%s/%s_poly_points.tres" % [dir, safe_name]

	var err := ResourceSaver.save(res, out_path)
	if err != OK:
		push_error("Bake failed: %s" % err)
		return

	points_res = load(out_path) as PolygonPoints
	polygon = points_res.points.duplicate()

	if _freeze_after_bake:
		_frozen = true
		notify_property_list_changed()

func _unbake_res_internal() -> void:
	_frozen = false
	points_res = null
	notify_property_list_changed()
