extends Node

signal xp_changed                 # l'XP a changé (pour le HUD)
signal leveled_up(new_level: int) # le joueur vient de monter de niveau

const HUB_SCENE := "res://scenes/world/world.tscn"
const ARENA_SCENE := "res://scenes/arena/arena.tscn"
const MAIN_MENU_SCENE := "res://scenes/menus/main_menu.tscn"
const END_SCENE := "res://scenes/menus/end_screen.tscn"
const SCORES_FILE := "user://scores.cfg"
const MAX_SCORES := 5             # on garde le top 5
const VICTORY_BONUS := 1000       # points pour avoir vaincu la Reine
const LIFE_BONUS := 250           # points par vie restante à la victoire


const DIFFICULTIES := [
	{"name": "Classe D", "label": "Classe D  (facile)",    "enemy_health": 0.6, "enemy_damage": 0.5, "enemy_cooldown": 1.4, "score": 0.5},
	{"name": "Classe A", "label": "Classe A  (normal)",    "enemy_health": 1.0, "enemy_damage": 1.0, "enemy_cooldown": 1.0, "score": 1.0},
	{"name": "Classe S", "label": "Classe S  (difficile)", "enemy_health": 1.5, "enemy_damage": 1.6, "enemy_cooldown": 0.7, "score": 2.0},
]
const MAX_LIVES := 3
const BASE_MAX_HEALTH := 100
const HEALTH_PER_LEVEL := 10      # PV max gagnés à chaque niveau
const ARENA_CLEAR_XP := 50        # bonus d'XP quand une arène est vidée

var arena_id := 0              # arène choisie : 1, 2 ou 3
var hub_spawn := Vector2.ZERO  # où réapparaître dans le hub au retour
var has_hub_spawn := false

var player_max_health := BASE_MAX_HEALTH
var player_health := BASE_MAX_HEALTH
var lives := MAX_LIVES

var level := 1
var xp := 0

# --- Pointage et statistiques de la partie
var score := 0
var enemies_killed := 0
var play_time := 0.0          # en secondes (n'avance pas pendant la pause)
var timer_running := false
var victory := false          # la partie s'est-elle finie par une victoire ?
var difficulty := 1           # difficulté de la partie en cours (fixée au lancement)
var last_rank := -1           # place de la dernière partie dans le top 5 (-1 = pas classée)
var high_scores: Array = []   # liste de { "score", "level", "time", "victory" }


func _ready() -> void:
	load_scores()


func _process(delta: float) -> void:
	if timer_running and not get_tree().paused:
		play_time += delta


func reset() -> void:
	arena_id = 0
	has_hub_spawn = false
	player_max_health = BASE_MAX_HEALTH
	player_health = BASE_MAX_HEALTH
	lives = MAX_LIVES
	level = 1
	xp = 0
	score = 0
	enemies_killed = 0
	play_time = 0.0
	timer_running = true
	victory = false
	last_rank = -1
	difficulty = Settings.difficulty   # le choix des options s'applique à la nouvelle partie


## XP nécessaire pour passer au niveau suivant (100, puis 200, puis 300…)
func difficulty_data() -> Dictionary:
	return DIFFICULTIES[difficulty]


func xp_needed() -> int:
	return 100 * level


## Ajoute de l'XP. Si la barre est pleine, on monte de niveau (plusieurs fois si besoin).
func add_xp(amount: int) -> void:
	xp += amount
	score += amount   # chaque point d'XP gagné compte aussi dans le pointage
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		player_max_health += HEALTH_PER_LEVEL
		player_health = player_max_health  # monter de niveau soigne complètement
		leveled_up.emit(level)
	xp_changed.emit()


func enter_arena(id: int, return_position: Vector2) -> void:
	arena_id = id
	hub_spawn = return_position
	has_hub_spawn = true
	get_tree().change_scene_to_file(ARENA_SCENE)


func return_to_hub() -> void:
	get_tree().change_scene_to_file(HUB_SCENE)


## Appelée quand les PV du joueur tombent à 0
func player_defeated() -> void:
	lives -= 1
	if lives <= 0:
		finish_game(false)   # plus de vies : fin perdante
	else:
		# Éjecté du portail avec la moitié de sa vie
		player_health = int(player_max_health * 0.5)
		return_to_hub()


## Termine la partie (victoire ou défaite) et affiche l'écran de fin
func finish_game(won: bool) -> void:
	victory = won
	timer_running = false
	if won:
		score += VICTORY_BONUS + lives * LIFE_BONUS
	score = roundi(score * difficulty_data()["score"])   # Classe S rapporte plus
	last_rank = _record_score()
	get_tree().change_scene_to_file(END_SCENE)


## Ajoute la partie au tableau des meilleurs scores. Renvoie sa place (0 = 1re) ou -1.
func _record_score() -> int:
	var entry := {"score": score, "level": level, "time": play_time, "victory": victory,
		"difficulty": difficulty_data()["name"]}
	high_scores.append(entry)
	high_scores.sort_custom(func(a, b): return a["score"] > b["score"])
	high_scores = high_scores.slice(0, MAX_SCORES)
	save_scores()
	return high_scores.find(entry)


func save_scores() -> void:
	var config := ConfigFile.new()
	config.set_value("scores", "list", high_scores)
	config.save(SCORES_FILE)


func load_scores() -> void:
	var config := ConfigFile.new()
	if config.load(SCORES_FILE) == OK:
		high_scores = config.get_value("scores", "list", [])


## Transforme des secondes en texte « mm:ss »
static func format_time(seconds: float) -> String:
	var total := int(seconds)
	return "%02d:%02d" % [total / 60, total % 60]
