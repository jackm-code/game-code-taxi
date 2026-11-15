extends Node
## Registers every input action in one place, for keyboard and controller
## (NF-07). Later, key rebinding edits these same actions.

const DEADZONE := 0.2


func _enter_tree() -> void:
	_add(&"accelerate", [_key(KEY_W), _key(KEY_UP), _axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)])
	_add(&"brake", [_key(KEY_S), _key(KEY_DOWN), _axis(JOY_AXIS_TRIGGER_LEFT, 1.0)])
	_add(&"steer_left", [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0)])
	_add(&"steer_right", [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0)])
	_add(&"look_left", [_axis(JOY_AXIS_RIGHT_X, -1.0)])
	_add(&"look_right", [_axis(JOY_AXIS_RIGHT_X, 1.0)])
	_add(&"look_up", [_axis(JOY_AXIS_RIGHT_Y, -1.0)])
	_add(&"look_down", [_axis(JOY_AXIS_RIGHT_Y, 1.0)])
	# Development tools.
	_add(&"toggle_free_camera", [_key(KEY_F), _button(JOY_BUTTON_BACK)])
	_add(&"camera_up", [_key(KEY_E), _button(JOY_BUTTON_RIGHT_SHOULDER)])
	_add(&"camera_down", [_key(KEY_Q), _button(JOY_BUTTON_LEFT_SHOULDER)])
	_add(&"camera_fast", [_key(KEY_SHIFT), _button(JOY_BUTTON_LEFT_STICK)])
	_add(&"reset_cab", [_key(KEY_R)])


func _add(action: StringName, events: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, DEADZONE)
	for event: InputEvent in events:
		InputMap.action_add_event(action, event)


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	return event


func _axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	return event


func _button(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	return event
