extends Camera3D
## Follows the cab from behind and above.

var cfg: GameConfig = preload("res://config/game_config.tres")

var target: Node3D

var _snap := true


func _ready() -> void:
	# The camera moves every drawn frame, so it must not be smoothed twice.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fov = cfg.chase_fov
	far = 600.0


## Jump straight behind the cab on the next frame, with no glide.
func snap() -> void:
	_snap = true


func _process(delta: float) -> void:
	if target == null:
		return
	var t := target.get_global_transform_interpolated()
	var forward := -t.basis.z
	var want := t.origin - forward * cfg.chase_distance + Vector3.UP * cfg.chase_height
	if _snap:
		global_position = want
		_snap = false
	else:
		global_position = global_position.lerp(want, 1.0 - exp(-cfg.chase_smoothing * delta))
	look_at(t.origin + Vector3.UP * cfg.chase_look_height + forward * cfg.chase_look_ahead)
