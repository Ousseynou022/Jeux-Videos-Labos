extends Node

const SAVE_PATH := "user://settings.cfg"


var volumes := {"Master": 1.0, "Music": 0.8, "SFX": 0.8}
var fullscreen := true  
var difficulty := 1     

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   #pause
	load_settings()
	for bus_name in volumes:
		_apply_volume(bus_name)
	_apply_fullscreen()


func get_volume(bus_name: String) -> float:
	return volumes[bus_name]


func set_volume(bus_name: String, value: float) -> void:
	volumes[bus_name] = clampf(value, 0.0, 1.0) 
	_apply_volume(bus_name)


func _apply_volume(bus_name: String) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index == -1:
		push_warning("Bus audio introuvable : " + bus_name)
		return
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(volumes[bus_name]))
	AudioServer.set_bus_mute(bus_index, volumes[bus_name] <= 0.0)


func save_settings() -> void:
	var config := ConfigFile.new()
	for bus_name in volumes:
		config.set_value("audio", bus_name, volumes[bus_name])
		
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("game", "difficulty", difficulty)
	config.save(SAVE_PATH)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return  
	for bus_name in volumes:
		var value: float = config.get_value("audio", bus_name, volumes[bus_name])
		volumes[bus_name] = clampf(value, 0.0, 1.0) 
		
	fullscreen = config.get_value("display", "fullscreen", fullscreen)
	difficulty = clampi(config.get_value("game", "difficulty", difficulty), 0, 2)
		
		
## F11
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		set_fullscreen(not fullscreen)
		save_settings()
		get_viewport().set_input_as_handled()


func set_fullscreen(value: bool) -> void:
	fullscreen = value
	_apply_fullscreen()


func _apply_fullscreen() -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
