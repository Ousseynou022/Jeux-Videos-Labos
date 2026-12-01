extends Node

signal xp_changed                 
signal leveled_up(new_level: int) 

const HUB_SCENE := "res://scenes/world/world.tscn"
const ARENA_SCENE := "res://scenes/arena/arena.tscn"
const MAIN_MENU_SCENE := "res://scenes/menus/main_menu.tscn"
const END_SCENE := "res://scenes/menus/end_screen.tscn"
const SCORES_FILE := "user://scores.cfg"
const MAX_SCORES := 5            
const VICTORY_BONUS := 1000       
const LIFE_BONUS := 250           


const DIFFICULTIES := [
	{"name": "Classe D", "label": "Classe D  (facile)",    "enemy_health": 0.6, "enemy_damage": 0.5, "enemy_cooldown": 1.4, "score": 0.5},
	{"name": "Classe A", "label": "Classe A  (normal)",    "enemy_health": 1.0, "enemy_damage": 1.0, "enemy_cooldown": 1.0, "score": 1.0},
	{"name": "Classe S", "label": "Classe S  (difficile)", "enemy_health": 1.5, "enemy_damage": 1.6, "enemy_cooldown": 0.7, "score": 2.0},
]
const MAX_LIVES := 3
const BASE_MAX_HEALTH := 100
const HEALTH_PER_LEVEL := 10     
const ARENA_CLEAR_XP := 50       

var arena_id := 0              
var hub_spawn := Vector2.ZERO
var has_hub_spawn := false

var player_max_health := BASE_MAX_HEALTH
var player_health := BASE_MAX_HEALTH
var lives := MAX_LIVES

var level := 1
var xp := 0

var score := 0
var enemies_killed := 0
var play_time := 0.0         
var timer_running := false
var victory := false          
var difficulty := 1           
var last_rank := -1          
var high_scores: Array = []   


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
	difficulty = Settings.difficulty  


func difficulty_data() -> Dictionary:
	return DIFFICULTIES[difficulty]


func xp_needed() -> int:
	return 100 * level


func add_xp(amount: int) -> void:
	xp += amount
	score += amount   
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


func player_defeated() -> void:
	lives -= 1
	if lives <= 0:
		finish_game(false)   
	else:
		player_health = int(player_max_health * 0.5)
		return_to_hub()


func finish_game(won: bool) -> void:
	victory = won
	timer_running = false
	if won:
		score += VICTORY_BONUS + lives * LIFE_BONUS
	score = roundi(score * difficulty_data()["score"])   # Classe S rapporte plus
	last_rank = _record_score()
	get_tree().change_scene_to_file(END_SCENE)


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
func format_time(seconds: float) -> String:
	var total := int(seconds)
	return "%02d:%02d" % [total / 60.0, total % 60]
