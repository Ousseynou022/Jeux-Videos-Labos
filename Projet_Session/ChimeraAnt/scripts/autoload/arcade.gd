extends Node
## ARCADE

const JOY_A := 3
const JOY_B := 1
const JOY_X := 0
const JOY_Y := 2
const JOY_SELECT := 4
const JOY_START := 6


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # doit marcher même en pause

	# Déplacement : axe X du joystick (les deux joysticks fonctionnent)
	_add_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_add_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	# Actions du jeu
	_add_button("jump", JOY_A)
	_add_button("attack", JOY_X)
	_add_button("interact", JOY_B)
	_add_button("pause", JOY_START)
	# Menus : joystick pour naviguer, A pour valider, B pour revenir
	_add_axis("ui_left", JOY_AXIS_LEFT_X, -1.0)
	_add_axis("ui_right", JOY_AXIS_LEFT_X, 1.0)
	_add_axis("ui_up", JOY_AXIS_LEFT_Y, -1.0)
	_add_axis("ui_down", JOY_AXIS_LEFT_Y, 1.0)
	_add_button("ui_accept", JOY_A)
	_add_button("ui_cancel", JOY_B)
	# Quitter le jeu (demandé par le prof)
	_add_button("hotkey", JOY_START)
	_add_button("quit", JOY_SELECT)


func _process(_delta: float) -> void:
	manage_end_game()


## Code du prof : sur la borne, il faut Start + Select ; ailleurs, Select suffit.
func is_on_arcade() -> bool:
	return OS.get_executable_path().to_lower().contains("/home/prof/")


func manage_end_game() -> void:
	if is_on_arcade():
		if Input.is_action_pressed("hotkey") and Input.is_action_pressed("quit"):
			get_tree().quit()
	else:
		if Input.is_action_just_pressed("quit"):
			get_tree().quit()


func _add_button(action: String, button: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventJoypadButton.new()
	event.device = -1            # n'importe quelle manette
	event.button_index = button
	InputMap.action_add_event(action, event)


func _add_axis(action: String, axis: int, direction: float) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventJoypadMotion.new()
	event.device = -1
	event.axis = axis
	event.axis_value = direction
	InputMap.action_add_event(action, event)
