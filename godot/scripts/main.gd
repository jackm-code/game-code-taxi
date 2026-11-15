extends Node3D
## Builds the playable scene from scripts: the street, the cab, the cameras
## and a small readout. Scenes are generated in code so they stay easy to
## change and review (NF-05).

const GreyboxStreet := preload("res://scripts/greybox_street.gd")
const Cab := preload("res://scripts/cab.gd")
const ChaseCamera := preload("res://scripts/chase_camera.gd")
const FreeCamera := preload("res://scripts/free_camera.gd")

## Left-hand lane of the main road, west of the junction, facing east.
const START_POS := Vector3(-90.0, 0.0, -3.5)
const START_HEADING := PI * 0.5

var _cab: Cab
var _chase: ChaseCamera
var _free: FreeCamera
var _readout: Label


func _ready() -> void:
	_build_sky_and_light()
	add_child(GreyboxStreet.new())

	_cab = Cab.new()
	_cab.place(START_POS, START_HEADING)
	add_child(_cab)

	_chase = ChaseCamera.new()
	_chase.target = _cab
	add_child(_chase)
	_free = FreeCamera.new()
	add_child(_free)
	_chase.make_current()

	_build_readout()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_free_camera"):
		_set_free_camera(not _free.current)
	elif event.is_action_pressed(&"reset_cab"):
		_cab.place(START_POS, START_HEADING)
		_chase.snap()


func _process(_delta: float) -> void:
	var view := "Free camera" if _free.current else "Chase camera"
	_readout.text = "%d mph   |   %s\n%s" % [roundi(_cab.speed_mph()), view, _hints()]


func _set_free_camera(on: bool) -> void:
	_cab.input_enabled = not on
	if on:
		_free.take_over_from(_chase)
		_free.make_current()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		_chase.make_current()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _hints() -> String:
	if _free.current:
		return "W A S D fly   Q / E down / up   Shift faster   Mouse look   F back to the cab"
	return "W / S accelerate / brake, then reverse   A / D steer   F free camera   R reset the cab"


## A flat overcast evening, so the greybox is easy to read. The real night
## lighting replaces this in P1-03.
func _build_sky_and_light() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.22, 0.25, 0.33)
	sky_mat.sky_horizon_color = Color(0.5, 0.48, 0.5)
	sky_mat.ground_horizon_color = Color(0.5, 0.48, 0.5)
	sky_mat.ground_bottom_color = Color(0.12, 0.12, 0.13)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, -30.0, 0.0)
	sun.light_energy = 0.9
	sun.light_color = Color(1.0, 0.93, 0.85)
	sun.shadow_enabled = true
	add_child(sun)


func _build_readout() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_readout = Label.new()
	_readout.position = Vector2(32.0, 24.0)
	_readout.add_theme_font_size_override(&"font_size", 28)
	_readout.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_readout.add_theme_constant_override(&"outline_size", 8)
	layer.add_child(_readout)
