extends RigidBody2D
## Enemigo: elige al azar uno de los 3 monstruos (esqueleto, slime, sporeling)
## y usa la animación de la dirección hacia donde se mueve.
## Se elimina al salir de la pantalla.

const MONSTERS := ["skeleton", "slime", "sporeling"]


func _ready() -> void:
	# Main asigna linear_velocity antes de agregar el mob al árbol,
	# así que aquí ya sabemos hacia dónde va.
	var monster: String = MONSTERS.pick_random()
	$AnimatedSprite2D.animation = "%s_%s" % [monster, _direction_name(linear_velocity)]
	$AnimatedSprite2D.play()


## Convierte un vector de velocidad en "right", "left", "down" o "up".
func _direction_name(v: Vector2) -> String:
	if absf(v.x) > absf(v.y):
		return "right" if v.x > 0 else "left"
	return "down" if v.y > 0 else "up"


## Conectada en mob.tscn a la señal screen_exited del VisibleOnScreenNotifier2D.
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
