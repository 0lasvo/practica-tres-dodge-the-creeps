# Dodge the Creeps — Práctica 3 (Godot 4)

Primer juego 2D en Godot 4, basado en el tutorial oficial
["Your first 2D game"](https://docs.godotengine.org/en/stable/getting_started/first_2d_game/index.html).
Eres un caballero que debe **esquivar a los monstruos** el mayor tiempo posible. El puntaje sube cada
segundo y puedes **recoger gemas** para sumar puntos extra.

![Gameplay](docs/capturas/03_jugando_mobs.png)

## Cómo jugar
| Acción | Teclas |
|---|---|
| Mover | **Flechas** o **WASD** (también D-pad / stick de control) |
| Iniciar partida | Botón **Jugar**, **Enter** o **Espacio** |

- Cada segundo vivo suma **+1** punto. Cada gema recogida suma **+5**.
- Si un monstruo te toca, aparece **"Fin del juego"**. Tu **récord** se guarda entre partidas.

## Ejecutable y video
- **Ejecutable (Windows):** [`build/DodgeTheCreeps_Windows.zip`](build/DodgeTheCreeps_Windows.zip).
  Descomprímelo y abre `DodgeTheCreeps.exe`. Va comprimido porque el `.exe` pesa 111 MB y GitHub no
  acepta archivos de más de 100 MB.
- **Video de gameplay (26 s):** [`docs/video/gameplay_dodge_the_creeps.mp4`](docs/video/gameplay_dodge_the_creeps.mp4).
  Muestra el inicio, el control del jugador, la aparición de mobs, el conteo de puntaje, las gemas y el fin del juego.
- **Abrir el proyecto:** Godot 4.7 → *Importar* → `project.godot` → **F5**.

## Estructura del proyecto
```
dodge_the_creeps/
├── project.godot          Configuración: escena principal, ventana 480x720, Mapa de Entrada, filtro pixel art
├── export_presets.cfg     Preset de exportación "Windows Desktop"
├── scenes/
│   ├── main.tscn          Escena orquestadora: instancia Player y HUD, crea Mobs y Gems
│   ├── player.tscn        Jugador (caballero)
│   ├── mob.tscn           Enemigo (esqueleto / slime / sporeling)
│   ├── gem.tscn           Gema coleccionable (mecánica nueva)
│   └── hud.tscn           Interfaz: puntaje, récord, mensajes, botón Jugar
├── scripts/               main.gd, player.gd, mob.gd, gem.gd, hud.gd (comentados)
├── assets/
│   ├── art/heroes/        Caballero (Tiny Tileset) + knight_frames.tres
│   ├── art/monsters/      3 monstruos (Tiny Tileset) + monster_frames.tres
│   ├── art/gem.png        Gema en pixel art (creación propia)
│   ├── audio/             Música y sonido de muerte
│   └── fonts/             Xolonium
├── build/                 Ejecutable exportado (.zip)
└── docs/                  Capturas y video
```

## Escenas y jerarquía de nodos
```
Main (Node)  ← main.gd
├── ColorRect                  Fondo
├── Player  (instancia de player.tscn)
├── MobTimer (Timer 0.5 s)     Crea un mob en cada timeout
├── ScoreTimer (Timer 1 s)     +1 punto
├── StartTimer (Timer 2 s)     Pausa de "¡Prepárate!"
├── GemTimer (Timer 3 s)       Crea una gema en cada timeout
├── StartPosition (Marker2D)
├── MobPath (Path2D)           Rectángulo alrededor de la pantalla
│   └── MobSpawnLocation (PathFollow2D)
├── HUD  (instancia de hud.tscn)
├── Music (AudioStreamPlayer)
└── DeathSound (AudioStreamPlayer)

Player (Area2D)  ← player.gd           Mob (RigidBody2D)  ← mob.gd
├── AnimatedSprite2D (walk/idle x4)    ├── AnimatedSprite2D (3 monstruos x 4 direcciones)
├── CollisionShape2D (Capsule)         ├── CollisionShape2D (Circle)
└── Trail (CPUParticles2D)             └── VisibleOnScreenNotifier2D

Gem (Area2D)  ← gem.gd                 HUD (CanvasLayer)  ← hud.gd
├── AnimatedSprite2D                   ├── ScoreLabel / BestLabel / BonusLabel
├── CollisionShape2D (Circle)          ├── MessageLabel
└── LifeTimer (Timer)                  ├── StartButton (atajo: acción start_game)
                                       └── MessageTimer
```

## Señales
| Señal | Emisor → Receptor | Para qué |
|---|---|---|
| `body_entered` | Player → `player.gd::_on_body_entered` | Detectar el choque con un mob |
| `hit` *(propia)* | Player → `main.gd::game_over` | Terminar la partida |
| `start_game` *(propia)* | HUD → `main.gd::new_game` | Iniciar la partida |
| `pressed` | StartButton → `hud.gd::_on_start_button_pressed` | Botón Jugar |
| `timeout` | MobTimer / ScoreTimer / StartTimer / GemTimer → `main.gd` | Flujo del juego |
| `timeout` | MessageTimer → `hud.gd` | Ocultar mensajes |
| `screen_exited` | VisibleOnScreenNotifier2D → `mob.gd` | Borrar mobs fuera de pantalla |
| `area_entered` | Gem → `gem.gd::_on_area_entered` | Detectar al jugador |
| `collected(points)` *(propia, conectada por código)* | Gem → `main.gd::_on_gem_collected` | Sumar puntos extra |

## Desarrollo de la práctica (pasos del tutorial)
1. **Configuración del proyecto:** ventana 480×720, modo de estiramiento `canvas_items` y acciones
   `move_*` y `start_game` en el Mapa de Entrada.
2. **Escena del jugador:** `Area2D` con `AnimatedSprite2D` y `CollisionShape2D`, guardada como
   `player.tscn`.
3. **Programación del jugador:** movimiento normalizado con `Input.is_action_pressed`, límite de pantalla
   con `clamp`, animación según la dirección y señal `hit` al chocar.
4. **Enemigo:** `RigidBody2D` sin gravedad, con animación aleatoria y autodestrucción al salir de la
   pantalla.
5. **Escena principal:** `Path2D` + `PathFollow2D` para generar mobs en el borde con dirección y
   velocidad aleatorias. Los temporizadores controlan el flujo de la partida.
6. **HUD:** `CanvasLayer` con puntaje, mensajes y botón; se comunica con `Main` mediante señales.

### Pasos extra
- **Paso 6, nuevas imágenes de itch.io:** se reemplazó todo el arte original por los packs
  *Top-Down Monsters LITE* y *Top-Down Heroes FREE* de Tiny Tileset.
  - El jugador es un caballero con animación de caminar y reposo en 4 direcciones.
  - Los enemigos son esqueleto, slime y sporeling. Como los sprites son de vista cenital, en lugar de
    rotar el mob se elige la animación de la dirección en que se mueve.
  - Se usa escalado ×3 con filtro *nearest* para que el pixel art se vea nítido.
- **Paso 7, mecánica nueva: gemas coleccionables.**
  - Cada 3 s aparece una gema en un punto al azar.
  - La gema "late" y parpadea antes de desaparecer a los 4 s.
  - Al recogerla suma **+5** y el HUD muestra una animación "+5".
- **Adicional:**
  - **Dificultad progresiva:** cada 10 puntos el `MobTimer` se acelera, hasta un mínimo de 0.25 s.
  - **Récord persistente:** se guarda en `user://record.save`.
  - **Juego traducido al español.**

## Créditos
- **Personaje y monstruos:** [Tiny Tileset](https://tinytileset.itch.io), *Top-Down Heroes FREE* y
  *Top-Down Monsters LITE* (itch.io). Libres para juegos personales y comerciales.
- **Gema e icono:** creación propia.
- **Música:** "House In a Forest Loop" © 2012 [HorrorPen](https://opengameart.org/users/horrorpen),
  [CC-BY 3.0](http://creativecommons.org/licenses/by/3.0/).
- **Fuente:** "Xolonium" © 2011-2016 Severin Meyer, SIL Open Font License 1.1 (`assets/fonts/LICENSE.txt`).
- **Base del código:** tutorial oficial de Godot y el proyecto demo *Dodge the Creeps* (MIT, ver `LICENSE`).
