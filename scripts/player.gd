extends Area2D
## Jugador (caballero): se mueve con flechas/WASD, se anima en 4 direcciones
## y emite la señal "hit" cuando un enemigo (RigidBody2D) lo toca.

signal hit

@export var speed := 400  ## Velocidad de movimiento (pixeles/segundo).

var screen_size: Vector2  ## Tamaño de la ventana, para no salir de la pantalla.
var facing := "down"      ## Última dirección: "down", "up", "left" o "right".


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
		# Recordar hacia dónde mira para usar la animación correcta.
		if velocity.x != 0:
			facing = "right" if velocity.x > 0 else "left"
		else:
			facing = "down" if velocity.y > 0 else "up"
		$AnimatedSprite2D.play("walk_" + facing)
	else:
		$AnimatedSprite2D.play("idle_" + facing)

	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)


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
