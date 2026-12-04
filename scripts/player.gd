extends Area2D
## Jugador: se mueve con flechas/WASD, se anima según la dirección
## y emite la señal "hit" cuando un enemigo (RigidBody2D) lo toca.

signal hit

@export var speed := 400  ## Velocidad de movimiento (pixeles/segundo).

var screen_size: Vector2  ## Tamaño de la ventana, para no salir de la pantalla.


func _ready() -> void:
	screen_size = get_viewport_rect().size
	hide()  # El jugador aparece hasta que empieza la partida.


func _process(delta: float) -> void:
	# Vector de movimiento a partir de las acciones del Mapa de Entrada.
	var velocity := Vector2.ZERO
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_down"):
		velocity.y += 1
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1

	if velocity.length() > 0:
		# Normalizar evita que en diagonal se mueva más rápido.
		velocity = velocity.normalized() * speed
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()

	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)

	# Elegir animación y voltear el sprite según la dirección.
	if velocity.x != 0:
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.flip_v = false
		$AnimatedSprite2D.flip_h = velocity.x < 0
	elif velocity.y != 0:
		$AnimatedSprite2D.animation = "up"
		$AnimatedSprite2D.flip_v = velocity.y > 0


## Coloca al jugador en la posición inicial y lo activa.
func start(pos: Vector2) -> void:
	position = pos
	show()
	$CollisionShape2D.disabled = false


## Conectada en player.tscn a la señal body_entered del propio Area2D.
func _on_body_entered(_body: Node2D) -> void:
	hide()  # El jugador desaparece al ser golpeado.
	hit.emit()
	# Se difiere porque no se pueden cambiar propiedades físicas dentro de un callback de física.
	$CollisionShape2D.set_deferred("disabled", true)
