class_name BossBar
extends CanvasLayer
## BARRE DE VIE DU BOSS : grande barre en bas de l'écran, créée entièrement en code.
## Utilisation (dans arena.gd) :  var bar := BossBar.new(); add_child(bar); bar.setup(reine, "REINE CHIMÈRE")

const WIDTH := 1100.0
const HEIGHT := 34.0

var boss: Enemy
var health_bar: ProgressBar   # vie actuelle (rouge)
var trail_bar: ProgressBar    # « traînée » blanche qui rattrape la vraie vie (effet de dégâts)
var root: Control


func setup(target: Enemy, title: String) -> void:
	boss = target
	layer = 5
	_build(title)
	health_bar.max_value = boss.max_health
	trail_bar.max_value = boss.max_health
	health_bar.value = boss.max_health
	trail_bar.value = boss.max_health
	boss.health_changed.connect(_on_boss_health_changed)
	boss.died.connect(_on_boss_died)
	# Apparition en fondu
	root.modulate.a = 0.0
	create_tween().tween_property(root, "modulate:a", 1.0, 0.8)


func _on_boss_health_changed(current: int, _maximum: int) -> void:
	health_bar.value = current
	# La barre blanche descend avec un léger retard : on voit combien on vient d'enlever
	var tween := create_tween()
	tween.tween_interval(0.35)
	tween.tween_property(trail_bar, "value", float(current), 0.5).set_ease(Tween.EASE_OUT)
	# Petit tremblement de la barre
	var shake := create_tween()
	shake.tween_property(root, "position:x", root.position.x + 8, 0.04)
	shake.tween_property(root, "position:x", root.position.x - 8, 0.04)
	shake.tween_property(root, "position:x", root.position.x, 0.04)


func _on_boss_died() -> void:
	create_tween().tween_property(root, "modulate:a", 0.0, 1.5).set_delay(0.5)


func _build(title: String) -> void:
	root = Control.new()
	root.position = Vector2((1920 - WIDTH) / 2.0, 960)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var name_label := Label.new()
	name_label.text = title
	name_label.position = Vector2(0, -48)
	name_label.size = Vector2(WIDTH, 40)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 32)
	name_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.3))
	name_label.add_theme_color_override("font_outline_color", Color.BLACK)
	name_label.add_theme_constant_override("outline_size", 8)
	root.add_child(name_label)

	trail_bar = _make_bar(Color(1, 1, 1, 0.85), Color(0.08, 0.0, 0.05, 0.85), true)
	health_bar = _make_bar(Color(0.85, 0.05, 0.12), Color(0, 0, 0, 0), false)
	root.add_child(trail_bar)
	root.add_child(health_bar)


func _make_bar(fill_color: Color, bg_color: Color, with_border: bool) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.size = Vector2(WIDTH, HEIGHT)
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(6)
	var bg := StyleBoxFlat.new()
	bg.bg_color = bg_color
	bg.set_corner_radius_all(6)
	if with_border:
		bg.set_border_width_all(3)
		bg.border_color = Color(0.88, 0.63, 1.0)
		bg.set_expand_margin_all(3)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", bg)
	return bar
