extends Node
## Escena principal (orquestadora): une Player, Mob, Gem y HUD,
## controla los temporizadores, el puntaje y el flujo de la partida.

@export var mob_scene: PackedScene
@export var gem_scene: PackedScene

const SAVE_PATH := "user://record.save"
const MOB_WAIT_START := 0.5   ## Segundos entre enemigos al iniciar.
const MOB_WAIT_MIN := 0.25    ## Límite de la dificultad progresiva.
const GEM_MARGIN := 40.0      ## Distancia mínima de la gema al borde.

var score := 0
var best := 0


func _ready() -> void:
	best = _load_best()
	$HUD.update_best(best)


func game_over() -> void:
	$ScoreTimer.stop()
	$MobTimer.stop()
	$GemTimer.stop()
	if score > best:
		best = score
		_save_best(best)
		$HUD.update_best(best)
	$HUD.show_game_over()
	$Music.stop()
	$DeathSound.play()


func new_game() -> void:
	# Limpia enemigos y gemas de la partida anterior.
	get_tree().call_group("mobs", "queue_free")
	get_tree().call_group("gems", "queue_free")
	score = 0
	$MobTimer.wait_time = MOB_WAIT_START
	$Player.start($StartPosition.position)
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.show_message("¡Prepárate!")
	$Music.play()


func _on_mob_timer_timeout() -> void:
	# Crear una nueva instancia de la escena Mob.
	var mob: RigidBody2D = mob_scene.instantiate()

	# Elegir un punto al azar sobre el Path2D que rodea la pantalla.
	var mob_spawn_location: PathFollow2D = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()
	mob.position = mob_spawn_location.position

	# Dirección perpendicular al camino (hacia adentro) con algo de azar.
	var direction := mob_spawn_location.rotation + PI / 2
	direction += randf_range(-PI / 4, PI / 4)
	# Nota: a diferencia del tutorial no se rota el mob, porque los sprites son
	# de vista cenital; mob.gd elige la animación según la dirección.

	# Velocidad aleatoria en esa dirección.
	var velocity := Vector2(randf_range(150.0, 250.0), 0.0)
	mob.linear_velocity = velocity.rotated(direction)

	add_child(mob)


func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)
	# Dificultad progresiva: cada 10 puntos aparecen enemigos más seguido.
	if score % 10 == 0:
		$MobTimer.wait_time = maxf(MOB_WAIT_MIN, $MobTimer.wait_time - 0.05)


func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()
	$GemTimer.start()


## MECÁNICA NUEVA: cada vez que termina GemTimer aparece una gema al azar.
func _on_gem_timer_timeout() -> void:
	var gem: Area2D = gem_scene.instantiate()
	var size := get_viewport().get_visible_rect().size
	gem.position = Vector2(
		randf_range(GEM_MARGIN, size.x - GEM_MARGIN),
		randf_range(GEM_MARGIN + 80, size.y - GEM_MARGIN))
	# Señal de la gema (instanciada por código) -> método de Main.
	gem.collected.connect(_on_gem_collected)
	add_child(gem)


func _on_gem_collected(points: int) -> void:
	score += points
	$HUD.update_score(score)
	$HUD.show_bonus(points)


func _load_best() -> int:
	if not FileAccess.file_exists(SAVE_PATH):
		return 0
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	return file.get_32()


func _save_best(value: int) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_32(value)
