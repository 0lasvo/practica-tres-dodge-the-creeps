extends RigidBody2D
## Enemigo: elige una animación al azar y se elimina al salir de la pantalla.


func _ready() -> void:
	var mob_types := Array($AnimatedSprite2D.sprite_frames.get_animation_names())
	$AnimatedSprite2D.animation = mob_types.pick_random()
	$AnimatedSprite2D.play()


## Conectada en mob.tscn a la señal screen_exited del VisibleOnScreenNotifier2D.
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
