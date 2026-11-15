extends CharacterBody3D
## P1-02: the cab. The driving model is ported from the browser proof of
## concept: a simple bicycle model with no skidding. All tuning numbers come
## from the config resource.
##
## The cab's origin is on the road under its centre. Forward is -Z.

var cfg: GameConfig = preload("res://config/game_config.tres")
const Shapes := preload("res://scripts/shapes.gd")

## Metres per second along the cab's nose. Negative in reverse.
var speed := 0.0
## When false the cab ignores the player and rolls to a stop.
var input_enabled := true

var _throttle := 0.0
var _steer := 0.0
var _front_wheels: Array[Node3D] = []


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	_build_body()


func speed_mph() -> float:
	return absf(speed) * 2.237


## Puts the cab down, stopped, facing along `heading` (0 is north, a quarter
## turn clockwise is east).
func place(pos: Vector3, heading: float) -> void:
	position = pos
	rotation = Vector3(0.0, -heading, 0.0)
	speed = 0.0
	_throttle = 0.0
	_steer = 0.0
	velocity = Vector3.ZERO
	if is_inside_tree():
		reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	var pedal := 0.0
	var brake := 0.0
	var stick := 0.0
	if input_enabled:
		pedal = Input.get_action_strength(&"accelerate")
		brake = Input.get_action_strength(&"brake")
		stick = Input.get_axis(&"steer_left", &"steer_right")
	var going := pedal > 0.05
	var braking := brake > 0.05

	_throttle += (pedal - _throttle) * minf(1.0, delta * cfg.throttle_response)

	var accel := 0.0
	var v := speed
	if going:
		if v < 0.0:
			accel += cfg.reverse_recover_accel
		else:
			accel += cfg.engine_accel * _throttle * maxf(0.0, 1.0 - v / cfg.top_speed)
	if braking:
		if v > 0.3:
			accel -= cfg.brake_decel * brake
		elif v > -cfg.reverse_top_speed:
			accel -= cfg.reverse_accel * brake
	if not input_enabled and v > 0.0:
		accel -= cfg.locked_brake_decel
	accel -= signf(v) * cfg.rolling_resistance + v * cfg.drag
	v += accel * delta

	# Come to a clean stop instead of creeping.
	if not going and not braking and absf(v) < 0.2:
		v = 0.0
	if braking and not going and speed > 0.0 and v < 0.0:
		v = 0.0
	if not input_enabled and v < 0.0:
		v = 0.0

	# Steering lock shrinks with speed, so the cab is calm on a fast road.
	_steer += (stick - _steer) * minf(1.0, delta * cfg.steer_response)
	var wheel_angle := _steer * cfg.max_steer / (1.0 + absf(v) * cfg.steer_speed_falloff)
	rotation.y -= v / cfg.wheelbase * tan(wheel_angle) * delta
	for wheel in _front_wheels:
		wheel.rotation.y = -wheel_angle

	velocity = -global_transform.basis.z * v
	move_and_slide()
	position.y = 0.0
	if get_slide_collision_count() > 0:
		v -= v * minf(1.0, delta * cfg.hit_damping)
	speed = v


func _build_body() -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.2, 4.4)
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = Vector3(0.0, 0.9, 0.0)
	add_child(col)

	var paint := Shapes.material(Color(0.03, 0.03, 0.04), 0.35)
	var glass := Shapes.material(Color(0.1, 0.14, 0.2), 0.1)
	var rubber := Shapes.material(Color(0.02, 0.02, 0.02), 0.95)
	var head := Shapes.material(Color(1.0, 0.93, 0.75), 0.4, 3.0)
	var tail := Shapes.material(Color(0.9, 0.05, 0.03), 0.4, 2.0)
	var sign_mat := Shapes.material(Color(1.0, 0.7, 0.15), 0.4, 2.5)

	Shapes.box(self, Vector3(1.8, 0.7, 4.5), Vector3(0.0, 0.65, 0.0), paint)
	Shapes.box(self, Vector3(1.62, 0.7, 2.5), Vector3(0.0, 1.33, 0.35), paint)
	# Windscreen and rear window.
	Shapes.box(self, Vector3(1.45, 0.48, 0.04), Vector3(0.0, 1.36, -0.91), glass)
	Shapes.box(self, Vector3(1.45, 0.42, 0.04), Vector3(0.0, 1.38, 1.61), glass)
	# Roof sign, headlights, tail lights.
	Shapes.box(self, Vector3(0.5, 0.16, 0.2), Vector3(0.0, 1.76, -0.5), sign_mat)
	for side: float in [-1.0, 1.0]:
		Shapes.box(self, Vector3(0.3, 0.16, 0.04), Vector3(side * 0.62, 0.72, -2.26), head)
		Shapes.box(self, Vector3(0.26, 0.14, 0.04), Vector3(side * 0.64, 0.74, 2.26), tail)
		for axle: float in [-1.45, 1.45]:
			var pivot := Node3D.new()
			pivot.position = Vector3(side * 0.85, 0.33, axle)
			add_child(pivot)
			var wheel := Shapes.cylinder(pivot, 0.33, 0.24, Vector3.ZERO, rubber)
			wheel.rotation.z = PI * 0.5
			if axle < 0.0:
				_front_wheels.append(pivot)
