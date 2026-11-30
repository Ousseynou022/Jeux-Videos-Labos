class_name InstructionsPanel
extends Control
## AIDE INTÉGRÉE : contrôles du jeu + but du jeu.
## Pour changer une touche affichée, modifie seulement le tableau CONTROLS.

signal closed

## [clavier, arcade, action]   ("—" = pas disponible)
const CONTROLS := [
	["A / ←   D / →", "Joystick", "Se déplacer"],
	["Espace / W", "A", "Sauter"],
	["J", "X", "Attaquer à l'épée"],
	["E / Entrée", "B", "Portail · Fontaine"],
	["Échap / P", "Start", "Pause"],
	["—", "Start + Select", "Quitter le jeu"],
	["Flèches + Entrée", "Joystick + A / B", "Naviguer dans les menus"],
	["Ctrl + M", "—", "Couper / remettre le son"],
	["F11", "—", "Plein écran / fenêtré"],
	["F12", "—", "Mode débogage"],
	["Ctrl + K", "—", "Triche : éliminer toutes les fourmis"],
	["Ctrl + L", "—", "Triche : monter d'un niveau"],
]

@onready var controls_grid: GridContainer = %ControlsGrid
@onready var back_button: Button = %BackButton


func _ready() -> void:
	# Le panneau couvre toujours tout l'écran, peu importe la taille de son parent
	# (le menu Options est un petit Control, le menu principal un plein écran)
	top_level = true
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2.ZERO
	size = get_viewport_rect().size
	var header_color := Color(0.88, 0.63, 1.0)
	for header in ["Clavier", "Arcade", "Action"]:
		controls_grid.add_child(_make_label(header, header_color))
	for control in CONTROLS:
		controls_grid.add_child(_make_label(control[0], Color(1.0, 0.82, 0.3)))
		controls_grid.add_child(_make_label(control[1], Color(0.5, 0.85, 1.0)))
		controls_grid.add_child(_make_label(control[2], Color(0.92, 0.92, 0.92)))
	back_button.pressed.connect(close)


func _make_label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", color)
	return label


func open() -> void:
	visible = true
	back_button.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


## Échap ferme aussi le panneau
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
