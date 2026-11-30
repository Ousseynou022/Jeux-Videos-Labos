extends Node2D

const FOURMI_SOLDAT := preload("res://scenes/enemies/fourmi_soldat.tscn")
const FOURMI_AILEE := preload("res://scenes/enemies/fourmi_ailee.tscn")
const REINE := preload("res://scenes/enemies/reine.tscn")

const ARENAS := {
	1: {
		"name": "Forêt mystérieuse",
		"background": preload("res://assets/backgrounds/arenas/arene_foret.png"),
		"floor_y": 810.0,
		"enemy_scene": FOURMI_SOLDAT,
		"enemy_count": 4,
		"spawn_spacing": 280.0,
		"spawn_height": 0.0,     # au sol
	},
	2: {
		"name": "Désert volcanique",
		"background": preload("res://assets/backgrounds/arenas/arene_volcan.png"),
		"floor_y": 930.0,
		"enemy_scene": FOURMI_AILEE,  
		"enemy_count": 4,
		"spawn_spacing": 110.0,
		"spawn_height": 300.0,   # en vol
	},
		3: {
		"name": "Arène de la lune rouge",
		"background": preload("res://assets/backgrounds/arenas/arene_reine.png"),
		"floor_y": 745.0,
		"enemy_scene": REINE,
		"enemy_count": 1,
		"boss_name": "REINE CHIMÈRE", 
		"spawn_spacing": 0.0,
		"spawn_height": 0.0,
	},
}

@export var music_foret: AudioStream
@export var music_volcan: AudioStream
@export var music_reine: AudioStream

@onready var background: Sprite2D = $Background
@onready var floor_shape: CollisionShape2D = $Floor/CollisionShape2D
@onready var player: Player = $Player
@onready var exit_portal: Portal = $ExitPortal
@onready var enemies: Node2D = $Enemies
@onready var title_label: Label = %TitleLabel


func _ready() -> void:
	var data: Dictionary = ARENAS.get(GameState.arena_id, ARENAS[1])
	var floor_y: float = data["floor_y"]

	background.texture = data["background"]
	floor_shape.position.y = floor_y
	exit_portal.position = Vector2(180, floor_y)
	player.position = Vector2(450, floor_y)
	title_label.text = data["name"]
	var musics := {1: music_foret, 2: music_volcan, 3: music_reine}
	Audio.play_music(musics.get(GameState.arena_id))
	_spawn_enemies(data, floor_y)
	_show_title()

func _spawn_enemies(data: Dictionary, floor_y: float) -> void:
	var scene: PackedScene = data["enemy_scene"]
	if scene == null:
		return
	var spacing: float = data["spawn_spacing"]
	var height: float = data["spawn_height"]
	for i in data["enemy_count"]:
		var enemy := scene.instantiate()
		enemy.position = Vector2(900 + i * spacing, floor_y - height)
		enemy.died.connect(_on_enemy_died)
		enemies.add_child(enemy)
		if data.has("boss_name"):
			_show_boss_bar(enemy, data["boss_name"])

## Barre de vie du boss (seulement pour les arènes qui ont un "boss_name")
func _show_boss_bar(boss: Enemy, boss_name: String) -> void:
	var bar := BossBar.new()
	add_child(bar)
	bar.setup(boss, "%s  ·  %s" % [boss_name, GameState.difficulty_data()["name"]])

func _show_title() -> void:
	title_label.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(title_label, "modulate:a", 1.0, 0.6)
	tween.tween_interval(1.5)
	tween.tween_property(title_label, "modulate:a", 0.0, 0.8)
	
func _on_enemy_died() -> void:
	if get_tree().get_nodes_in_group("enemies").is_empty():
		_on_arena_cleared()


func _on_arena_cleared() -> void:
	title_label.text = "Victoire !"
	_show_title()
	Audio.play_sfx("victory", 0.0)
	GameState.add_xp(GameState.ARENA_CLEAR_XP) 
	if GameState.arena_id == 3:
		exit_portal.queue_free()   # pas de retour au camp 
		await get_tree().create_timer(3.0).timeout
		GameState.finish_game(true) 
