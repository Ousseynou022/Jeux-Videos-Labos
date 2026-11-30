class_name MainMenu
extends Control

@export var music: AudioStream

@onready var start_button: Button = %StartButton
@onready var instructions_button: Button = %InstructionsButton
@onready var options_button: Button = %OptionsButton
@onready var scores_button: Button = %ScoresButton
@onready var quit_button: Button = %QuitButton

@onready var options_menu: OptionsMenu = %OptionsMenu
@onready var instructions_panel: InstructionsPanel = %InstructionsPanel
@onready var scores_panel: ScoresPanel = %ScoresPanel
@onready var buttons_box: VBoxContainer = %ButtonsBox


func _ready() -> void:
	Audio.play_music(music)

	options_menu.closed.connect(_on_panel_closed.bind(options_button))
	instructions_panel.closed.connect(_on_panel_closed.bind(instructions_button))
	scores_panel.closed.connect(_on_panel_closed.bind(scores_button))
	start_button.grab_focus()


func _on_start_button_pressed() -> void:
	GameState.reset()
	get_tree().change_scene_to_file(GameState.HUB_SCENE)


func _on_instructions_button_pressed() -> void:
	buttons_box.visible = false
	instructions_panel.open()


func _on_options_button_pressed() -> void:
	buttons_box.visible = false
	options_menu.open()


func _on_scores_button_pressed() -> void:
	buttons_box.visible = false
	scores_panel.open()


## Un panneau vient de se fermer 
func _on_panel_closed(button: Button) -> void:
	buttons_box.visible = true
	button.grab_focus()


func _on_quit_button_pressed() -> void:
	get_tree().quit()
