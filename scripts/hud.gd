extends CanvasLayer
## Interfaz: puntaje, récord, mensajes y botón de inicio.
## Avisa a Main con la señal "start_game" cuando el jugador pulsa Jugar.

signal start_game

const TITLE := "Esquiva a\nlos Creeps"


## Muestra un mensaje temporal (2 s) en el centro de la pantalla.
func show_message(text: String) -> void:
	$MessageLabel.text = text
	$MessageLabel.show()
	$MessageTimer.start()


func show_game_over() -> void:
	show_message("Fin del\njuego")
	await $MessageTimer.timeout
	$MessageLabel.text = TITLE
	$MessageLabel.show()
	await get_tree().create_timer(1.0).timeout
	$StartButton.show()


func update_score(score: int) -> void:
	$ScoreLabel.text = str(score)


func update_best(best: int) -> void:
	$BestLabel.text = "Récord: %d" % best


## Muestra "+N" sobre el puntaje cuando se recoge una gema.
func show_bonus(points: int) -> void:
	$BonusLabel.text = "+%d" % points
	$BonusLabel.modulate.a = 1.0
	$BonusLabel.position.y = 70
	var tween := create_tween().set_parallel()
	tween.tween_property($BonusLabel, "position:y", 40.0, 0.6)
	tween.tween_property($BonusLabel, "modulate:a", 0.0, 0.6)


## Conectada en hud.tscn a la señal pressed del botón.
func _on_start_button_pressed() -> void:
	$StartButton.hide()
	start_game.emit()


## Conectada en hud.tscn a la señal timeout del MessageTimer.
func _on_message_timer_timeout() -> void:
	$MessageLabel.hide()
