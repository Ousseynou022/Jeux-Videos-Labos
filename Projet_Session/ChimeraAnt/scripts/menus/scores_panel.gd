class_name ScoresPanel
extends Control
## MEILLEURS SCORES : affiche le top 5 sauvegardé par GameState (user://scores.cfg).

signal closed

const HEADERS := ["#", "Score", "Classe", "Niveau", "Temps", "Résultat"]
const GOLD := Color(1.0, 0.82, 0.3)
const LIGHT := Color(0.92, 0.92, 0.92)

@onready var scores_grid: GridContainer = %ScoresGrid
@onready var empty_label: Label = %EmptyLabel
@onready var back_button: Button = %BackButton


func _ready() -> void:
	back_button.pressed.connect(close)


func open() -> void:
	_refresh()
	visible = true
	back_button.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


## Reconstruit le tableau (les scores ont pu changer depuis la dernière fois)
func _refresh() -> void:
	for child in scores_grid.get_children():
		child.queue_free()

	var scores: Array = GameState.high_scores
	empty_label.visible = scores.is_empty()
	scores_grid.visible = not scores.is_empty()
	if scores.is_empty():
		return

	for header in HEADERS:
		_add_cell(header, Color(0.88, 0.63, 1.0))
	for i in scores.size():
		var entry: Dictionary = scores[i]
		var color := GOLD if i == 0 else LIGHT
		_add_cell(str(i + 1), color)
		_add_cell(str(entry["score"]), color)
		_add_cell(entry.get("difficulty", "Classe A"), color)   # .get : vieux scores sans classe
		_add_cell(str(entry["level"]), color)
		_add_cell(GameState.format_time(entry["time"]), color)
		_add_cell("Victoire" if entry["victory"] else "Défaite", color)


func _add_cell(text: String, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.custom_minimum_size.x = 140
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", color)
	scores_grid.add_child(label)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
