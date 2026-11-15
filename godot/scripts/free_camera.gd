extends Camera3D
## A fly-around camera for looking at the scene. A development tool.

var cfg: GameConfig = preload("res://config/game_config.tres")

var _yaw := 0.0
var _pitch := 0.0


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fov = 70.0
	far = 600.0


## Start flying from where another camera is looking.
func take_over_from(other: Camera3D) -> void:
	global_transform = other.global_transform
	_yaw = rotation.y
	_pitch = rotation.x


func _unhandled_input(event: InputEvent) -> void:
	if not current:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		_yaw -= motion.relative.x * cfg.free_mouse_sensitivity
		_pitch -= motion.relative.y * cfg.free_mouse_sensitivity


func _process(delta: float) -> void:
	if not current:
		return
	_yaw -= Input.get_axis(&"look_left", &"look_right") * cfg.free_stick_speed * delta
	_pitch -= Input.get_axis(&"look_up", &"look_down") * cfg.free_stick_speed * delta
	_pitch = clampf(_pitch, -1.5, 1.5)
	rotation = Vector3(_pitch, _yaw, 0.0)

	var move := Vector3(
		Input.get_axis(&"steer_left", &"steer_right"),
		Input.get_axis(&"camera_down", &"camera_up"),
		Input.get_axis(&"accelerate", &"brake")
	)
	var pace := cfg.free_speed
	if Input.is_action_pressed(&"camera_fast"):
		pace *= cfg.free_fast_multiplier
	position += global_transform.basis * move * pace * delta
