extends Area2D
## MECÁNICA NUEVA (Paso 7): gema coleccionable.
## Aparece en un punto al azar, parpadea antes de desaparecer
## y emite "collected" cuando el jugador la toca (+puntos extra).

signal collected(points: int)

@export var points := 5         ## Puntos que otorga al recogerla.
@export var lifetime := 4.0     ## Segundos que permanece en pantalla.


func _ready() -> void:
	$AnimatedSprite2D.play()
	$LifeTimer.start(lifetime)
	# Pequeña animación de "latido" para llamar la atención.
	var pulse := create_tween().set_loops()
	pulse.tween_property($AnimatedSprite2D, "scale", Vector2(3.5, 3.5), 0.4)
	pulse.tween_property($AnimatedSprite2D, "scale", Vector2(3.0, 3.0), 0.4)


func _process(_delta: float) -> void:
	# En el último segundo parpadea para avisar que va a desaparecer.
	if $LifeTimer.time_left < 1.0:
		visible = int($LifeTimer.time_left * 10) % 2 == 0


## Conectada en gem.tscn a la señal area_entered (el jugador es un Area2D).
func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		collected.emit(points)
		queue_free()


## Conectada en gem.tscn a la señal timeout del LifeTimer.
func _on_life_timer_timeout() -> void:
	queue_free()
