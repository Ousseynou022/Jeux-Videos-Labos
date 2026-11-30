extends CanvasLayer
## MODE DÉBOGAGE (F12) — autoload « Debug ».
## Affiche les performances et l'état du jeu en haut à droite,
## et dessine dans le monde : état de chaque ennemi, zones de détection/attaque,
## direction de vol de l'essaim, zone de séparation, hitbox de l'épée.

var enabled := false
var panel: PanelContainer
var info_label: Label
var world_draw: DebugWorldDraw


func _ready() -> void:
	layer = 100                          # au-dessus du HUD et des menus
	process_mode = Node.PROCESS_MODE_ALWAYS  # marche aussi pendant la pause
	_build_panel()
	panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_F12:
		enabled = not enabled
		panel.visible = enabled
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_K and event.ctrl_pressed:
		cheat_kill_all()
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_L and event.ctrl_pressed:
		cheat_level_up()
		get_viewport().set_input_as_handled()


## TRICHE (correction rapide) : Ctrl+K tue toutes les fourmis de l'arène
func cheat_kill_all() -> void:
	if get_tree().paused:
		return
	var count := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy.is_dead():
			enemy.take_damage(enemy.health, enemy.global_position.x)
			count += 1
	_show_toast("TRICHE : %d ennemi(s) éliminé(s)" % count if count > 0 else "TRICHE : aucun ennemi ici")


## TRICHE : Ctrl+L donne assez d'XP pour monter d'un niveau (débloque les portails)
func cheat_level_up() -> void:
	if get_tree().paused:
		return
	GameState.add_xp(GameState.xp_needed() - GameState.xp)
	_show_toast("TRICHE : niveau %d" % GameState.level)


## Petit message au centre-haut de l'écran qui disparaît tout seul
func _show_toast(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.position = Vector2(0, 150)
	label.size = Vector2(1920, 60)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 36)
	label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	add_child(label)
	var tween := create_tween()
	tween.tween_interval(1.2)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label.queue_free)


func _process(_delta: float) -> void:
	if not enabled:
		if world_draw:
			world_draw.queue_free()
			world_draw = null
		return
	# Le dessin dans le monde doit vivre dans la scène courante (elle change à chaque portail)
	var scene := get_tree().current_scene
	if scene and (world_draw == null or not is_instance_valid(world_draw) or world_draw.get_parent() != scene):
		world_draw = DebugWorldDraw.new()
		scene.add_child(world_draw)
	info_label.text = _build_text()


func _build_text() -> String:
	var lines: Array[String] = []
	lines.append("=== DÉBOGAGE (F12) ===")
	lines.append("FPS : %d   (%.1f ms/image)" % [Engine.get_frames_per_second(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0])
	lines.append("Mémoire : %.1f Mo" % (Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0))
	lines.append("Objets : %d   Nœuds : %d" % [Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	lines.append("Appels de dessin : %d" % Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var scene := get_tree().current_scene
	lines.append("Scène : %s" % (scene.name if scene else "?"))
	lines.append("Arène : %d   Pause : %s" % [GameState.arena_id, "oui" if get_tree().paused else "non"])
	lines.append("")
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		lines.append("Joueur : pos (%d, %d)  vit (%d, %d)" % [player.global_position.x, player.global_position.y, player.velocity.x, player.velocity.y])
		lines.append("Au sol : %s" % ("oui" if player.is_on_floor() else "non"))
	lines.append("PV : %d / %d   Vies : %d" % [GameState.player_health, GameState.player_max_health, GameState.lives])
	lines.append("Niveau : %d   XP : %d / %d" % [GameState.level, GameState.xp, GameState.xp_needed()])
	lines.append("Score : %d   Temps : %s" % [GameState.score, GameState.format_time(GameState.play_time)])
	lines.append("Ennemis vivants : %d   vaincus : %d" % [get_tree().get_nodes_in_group("enemies").size(), GameState.enemies_killed])
	return "\n".join(lines)


func _build_panel() -> void:
	panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.7)
	style.set_content_margin_all(14)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	panel.position = Vector2(1920 - 560, 20)   # coin en haut à droite
	panel.custom_minimum_size = Vector2(540, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_label = Label.new()
	info_label.add_theme_font_size_override("font_size", 20)
	info_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.5))
	panel.add_child(info_label)
	add_child(panel)


## Nœud ajouté dans la scène de jeu : dessine en coordonnées du monde
class DebugWorldDraw extends Node2D:
	const STATE_COLOR := Color(1, 1, 1)
	const DETECT_COLOR := Color(0.3, 0.8, 1.0, 0.35)
	const ATTACK_COLOR := Color(1.0, 0.3, 0.3, 0.6)
	const VELOCITY_COLOR := Color(1.0, 0.9, 0.2)
	const SWORD_COLOR := Color(1.0, 0.5, 0.0, 0.8)

	func _ready() -> void:
		z_index = 100
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		for enemy in get_tree().get_nodes_in_group("enemies"):
			var pos: Vector2 = enemy.global_position
			var flying := enemy is FlyingEnemy
			if flying:
				# Essaim : on montre seulement la zone de séparation (sinon c'est illisible)
				draw_arc(pos, enemy.separation_radius / 2.0, 0, TAU, 32, DETECT_COLOR, 2)
			else:
				draw_arc(pos, enemy.detect_range, 0, TAU, 64, DETECT_COLOR, 2)   # zone de détection
				draw_arc(pos, enemy.attack_range, 0, TAU, 48, ATTACK_COLOR, 2)   # zone d'attaque
			_draw_arrow(pos, enemy.velocity)
			# Nom de l'état actif + PV, écrit juste au-dessus de la hitbox de l'ennemi
			var state_name: String = enemy.state_machine.current_state.name
			var text := state_name if flying else "%s  %d PV" % [state_name, enemy.health]
			var font_size := 16 if flying else 22
			var top := _top_of(enemy) + Vector2(-40 if flying else -70, -12)
			draw_string_outline(font, top, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, Color.BLACK)
			draw_string(font, top, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, STATE_COLOR)

		var player := get_tree().get_first_node_in_group("player") as Player
		if player:
			_draw_arrow(player.global_position, player.velocity)
			var sword := player.get_node_or_null("SwordArea/CollisionShape2D") as CollisionShape2D
			if sword and sword.shape is RectangleShape2D:
				var size: Vector2 = sword.shape.size * sword.global_scale.abs()
				draw_rect(Rect2(sword.global_position - size / 2, size), SWORD_COLOR, false, 3)

	## Haut de la hitbox d'un ennemi (pour placer le texte au-dessus de sa tête)
	func _top_of(enemy: Node2D) -> Vector2:
		var shape_node := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape_node and shape_node.shape:
			var rect: Rect2 = shape_node.shape.get_rect()
			return shape_node.global_position + Vector2(0, rect.position.y * shape_node.global_scale.y)
		return enemy.global_position + Vector2(0, -150)

	func _draw_arrow(from: Vector2, velocity: Vector2) -> void:
		if velocity.length() < 5.0:
			return
		var to: Vector2 = from + velocity.normalized() * minf(velocity.length() * 0.4, 160.0)
		var dir: Vector2 = (to - from).normalized()
		draw_line(from, to, VELOCITY_COLOR, 4)
		draw_line(to, to - dir.rotated(0.5) * 18, VELOCITY_COLOR, 4)
		draw_line(to, to - dir.rotated(-0.5) * 18, VELOCITY_COLOR, 4)
