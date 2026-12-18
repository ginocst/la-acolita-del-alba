# La Acólita del Alba



Demo jugable del **Bosque Plata Umbría**, la región tutorial del juego, con dos niveles: **1-1 Claro del bosque** y **1-2 Ruinas élficas**. Incluye movimiento, animaciones, combate con bastón y destello de luz, enemigos comunes, faroles como puntos de control, plataformas que se rompen y se mueven, coleccionables y menús. Es la base sobre la que se construirá el resto del juego. El nivel 1-3, el jefe de la región y las demás regiones quedan para la etapa posterior.

![alt text](image-1.png)

## Controles principales

| Acción | Teclado | Mando |
|---|---|---|
| Moverse | ← / → | Stick izquierdo |
| Saltar (mantener para saltar más alto) | Espacio | Botón A |
| Golpe de bastón | S | Botón X |
| Destello de luz (gasta aceite) | D | Botón B |
| Pausa (incluye la lista de controles) | Esc | Start |

Las flechas ↑ / ↓ quedan reservadas para trepar (enredaderas, planificadas para el nivel 1-3).

## Mecánicas

- **Vida:** Slania tiene 5 corazones y 3 vidas. Al recibir un golpe retrocede y queda invulnerable un momento (parpadea).
- **Muerte:** al perder todos los corazones, pierde una vida y reaparece en el **último farol encendido**, con los corazones y el aceite llenos. Sin vidas, aparece la pantalla *Sin vidas*, donde se puede reintentar el nivel desde el principio.
- **Fosos:** caer quita un corazón y devuelve a Slania al último farol.
- **Faroles (puntos de control):** se encienden al pasar junto a ellos, guardan el punto de reaparición y recargan la mitad del aceite.
- **Golpe de bastón:** alcanza hasta unos 35 px por delante de Slania. Quita 1 de vida a goblins y acólitos y destruye los orbes oscuros. El enemigo golpeado sale empujado y no hace daño mientras retrocede. A los espectros solo los empuja.
- **Destello de luz:** gasta 1/4 de la barra de aceite. Aturde a los enemigos cercanos, destruye a los espectros, daña a los acólitos (criaturas de la Sombra) y revela plataformas ocultas.
- **Coleccionables:** chispas repartidas por cada nivel (algunas en zonas secretas) y frascos que recargan aceite. Lo recogido después del último farol se pierde si Slania muere.
- **Rama quebradiza** (nivel 1-2): rama seca y agrietada. Al pisarla cruje, tiembla medio segundo y se rompe; reaparece a los 3 segundos.
- **Raíz móvil** (nivel 1-2): raíz viva que va y vuelve, de lado o hacia arriba, y lleva a Slania encima.
- **Meta:** el santuario, al final de cada nivel. Al tocarlo aparece la pantalla **Nivel completado**, con las chispas reunidas y las vidas perdidas, y la opción de pasar al nivel siguiente.
- **Vidas entre niveles:** las vidas se conservan al pasar de nivel; las chispas y los faroles se reinician.

### Enemigos comunes

| Enemigo | Comportamiento | Cómo vencerlo |
|---|---|---|
| Goblin de niebla | Patrulla y embiste al ver a Slania; no se lanza a los fosos | 2 golpes de bastón |
| Espectro | Flota, atraviesa paredes y persigue a Slania cerca de su zona | Solo con el destello de luz |
| Acólito de la Sombra | Lanza orbes oscuros a distancia | 3 golpes, o destello + 2 golpes |

En las siguientes etapas se planea agregar el resto de enemigos.

## Niveles

Desde el título, **Jugar** empieza en el 1-1 y **Elegir nivel** permite empezar directamente en cualquiera de los dos. Al empezar un nivel aparece su nombre en pantalla.

| Nivel | Contenido |
|---|---|
| **1-1 Claro del bosque** | Tutorial con carteles: presenta cada mecánica de a una. 212 tiles de largo, 41 chispas, 13 enemigos, 3 faroles, una zona secreta y dos rutas |
| **1-2 Ruinas élficas** | Sin carteles: pone a prueba lo aprendido. Ruinas de piedra con arcos y columnas, ramas quebradizas, raíces móviles y enemigos combinados (goblins con acólitos, espectros sobre el puente). 176 tiles, 29 chispas, 12 enemigos, 3 faroles |

## Estructura del proyecto

```
la-acolita-del-alba/
├── project.godot          Resolución 256×224, controles, capas de colisión, autoloads, tema
├── assets/                Archivos fuente (PNG, WAV, OGG, fuente)
│   ├── sprites/           personajes/, enemigos/, objetos/, efectos/, escenario/, interfaz/
│   ├── fondos/            bosque_plata_umbria/ (cielo, 3 capas de pinos, suelo de menús)
│   ├── tilesets/          tileset_bosque.png (16×16: tierra del bosque y piedra de las ruinas)
│   ├── fuentes/           alba.fnt: fuente pixel propia (mayúsculas, números, tildes)
│   ├── sonidos/           22 efectos de sonido
│   └── musica/            bosque.ogg: tema del bosque (Forest Whisper Theme, CC0)
├── recursos/              Recursos de Godot reutilizables
│   ├── animaciones/       SpriteFrames de cada personaje, enemigo, objeto y efecto
│   ├── tilesets/          tileset_bosque.tres (colisiones; ramas de un solo sentido)
│   ├── shaders/           parpadeo_blanco.gdshader (destello al recibir golpes)
│   └── tema_juego.tres    Fuente y estilos de la interfaz
├── escenas/               Una escena por elemento del juego
│   ├── niveles/           bosque_plata_umbria.tscn (1-1), ruinas_elficas.tscn (1-2)
│   ├── personajes/        slania.tscn, fulgor.tscn
│   ├── enemigos/          goblin_niebla, espectro, acolito_sombra, orbe_oscuro
│   ├── objetos/           chispa, frasco_aceite, farol, santuario, plataforma_oculta,
│   │                      rama_quebradiza, raiz_movil
│   ├── efectos/           humo, impacto, destello, texto_flotante
│   ├── interfaz/          hud, pantalla_titulo (escena principal), menu_pausa, game_over, fin_demo
│   └── autoload/          transicion.tscn (fundido a negro)
└── scripts/               Mismas subcarpetas que escenas/
    ├── autoload/          estado_juego.gd, sonido.gd, musica.gd, transicion.gd
    └── enemigos/enemigo.gd  Clase base: cada enemigo solo programa su comportamiento
```

## Pendiente para próxima etapa

- Nivel 1-3 (Copas de los árboles) y jefe de la región: Ancestro Corteza Negra (doble salto como recompensa).
- Aldea, Abuela Dana (tienda y guardado) y mapa de selección de regiones.
- Runa de Memoria y fragmentos de luz.
- Música para las demás zonas (mapa, jefe y otras regiones).

## Assets

- Música del bosque: "Forest Whisper Theme", de CleytonKauffman, [OpenGameArt.org](https://opengameart.org/content/forest-whisper-theme).
- Los sprites, tiles y efectos de sonido se generaron inicialmente con scripts de Python (Pillow) desarrollados con apoyo IA, siguiendo la paleta y el estilo definidos anteriormente. Luego se revisó y se mejoraron: los sonidos en Audacity y los sprites en Pixelorama.