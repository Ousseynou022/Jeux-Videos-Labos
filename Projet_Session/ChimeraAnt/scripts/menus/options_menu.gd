class_name OptionsMenu
extends Control

signal closed

@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var difficulty_option: OptionButton = %DifficultyOption
@onready var help_button: Button = %HelpButton
@onready var back_button: Button = %BackButton
@onready var instructions_panel: InstructionsPanel = %InstructionsPanel
@onready var options_panel: Control = $CenterContainer   


func _ready() -> void:
	master_slider.value = Settings.get_volume("Master")
	music_slider.value = Settings.get_volume("Music")
	sfx_slider.value = Settings.get_volume("SFX")

	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	for diff in GameState.DIFFICULTIES:
		difficulty_option.add_item(diff["label"])
	difficulty_option.select(Settings.difficulty)
	difficulty_option.item_selected.connect(_on_difficulty_selected)

	help_button.pressed.connect(_on_help_pressed)
	instructions_panel.closed.connect(_on_help_closed)

	back_button.pressed.connect(close)


func open() -> void:
	visible = true
	master_slider.grab_focus()


func close() -> void:
	instructions_panel.visible = false  
	options_panel.visible = true
	Settings.save_settings()
	visible = false
	closed.emit()


func _on_master_changed(value: float) -> void:
	Settings.set_volume("Master", value)


func _on_music_changed(value: float) -> void:
	Settings.set_volume("Music", value)


func _on_sfx_changed(value: float) -> void:
	Settings.set_volume("SFX", value)


func _on_difficulty_selected(index: int) -> void:
	Settings.difficulty = index


func _on_help_pressed() -> void:
	options_panel.visible = false
	instructions_panel.open()


func _on_help_closed() -> void:
	options_panel.visible = true
	help_button.grab_focus()
