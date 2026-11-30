extends Control
## ÉCRAN DE FIN : s'affiche après la victoire contre la Reine ou quand on n'a plus de vies.
## Le contenu change selon GameState.victory.

const VICTORY_COLOR := Color(1.0, 0.82, 0.3)   # or
const DEFEAT_COLOR := Color(0.9, 0.15, 0.15)   # rouge sang

@export var music: AudioStream

@onready var title_label: Label = %TitleLabel
@onready var subtitle_label: Label = %SubtitleLabel
@onready var score_label: Label = %ScoreLabel
@onready var stats_label: Label = %StatsLabel
@onready var record_label: Label = %RecordLabel
@onready var replay_button: Button = %ReplayButton
@onready var menu_button: Button = %MenuButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	get_tree().paused = false
	Audio.play_music(music)

	if GameState.victory:
		title_label.text = "VICTOIRE"
		title_label.modulate = VICTORY_COLOR
		subtitle_label.text = "La Reine Chimère est tombée. Le camp est sauvé !"
		Audio.play_sfx("victory", 0.0)
	else:
		title_label.text = "DÉFAITE"
		title_label.modulate = DEFEAT_COLOR
		subtitle_label.text = "Les fourmis chimères ont eu raison de toi…"

	var diff := GameState.difficulty_data()
	stats_label.text = "Difficulté : %s (score ×%s)\nNiveau atteint : %d\nEnnemis vaincus : %d\nTemps de jeu : %s" % [
		diff["name"], str(diff["score"]), GameState.level, GameState.enemies_killed,
		GameState.format_time(GameState.play_time)]

	if GameState.last_rank == 0:
		record_label.text = "★ NOUVEAU RECORD ! ★"
	elif GameState.last_rank > 0:
		record_label.text = "%de meilleur score" % (GameState.last_rank + 1)
	else:
		record_label.text = ""

	replay_button.pressed.connect(_on_replay_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	_play_intro()
	replay_button.grab_focus()


## Petite animation d'entrée : le titre grossit, puis le score défile
func _play_intro() -> void:
	title_label.pivot_offset = title_label.size / 2
	title_label.scale = Vector2(0.3, 0.3)
	score_label.text = "Score : 0"
	var tween := create_tween()
	tween.tween_property(title_label, "scale", Vector2.ONE, 0.6) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_method(_show_score, 0, GameState.score, 1.5)


func _show_score(value: int) -> void:
	score_label.text = "Score : %d" % value


func _on_replay_pressed() -> void:
	GameState.reset()
	get_tree().change_scene_to_file(GameState.HUB_SCENE)


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(GameState.MAIN_MENU_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
