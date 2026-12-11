# La Acólita del Alba



Demo jugable del **Bosque Plata Umbría**, la región tutorial del juego. Slania recorre el bosque de principio a fin con movimiento, animaciones, combate con bastón y destello de luz, enemigos comunes, faroles como puntos de control, coleccionables y menús. Es la base sobre la que se construirá el resto del juego. El jefe de la región y las demás regiones quedan para la etapa posterior.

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
- **Coleccionables:** 41 chispas repartidas por el nivel (algunas en zonas secretas) y frascos que recargan aceite. Lo recogido después del último farol se pierde si Slania muere.
- **Meta:** el santuario, al final del nivel. Al tocarlo aparece la pantalla **Nivel completado**, con las chispas reunidas y las vidas perdidas.

### Enemigos comunes

| Enemigo | Comportamiento | Cómo vencerlo |
|---|---|---|
| Goblin de niebla | Patrulla y embiste al ver a Slania; no se lanza a los fosos | 2 golpes de bastón |
| Espectro | Flota, atraviesa paredes y persigue a Slania cerca de su zona | Solo con el destello de luz |
| Acólito de la Sombra | Lanza orbes oscuros a distancia | 3 golpes, o destello + 2 golpes |

En las siguientes etapas se planea agregar el resto de enemigos.

## Estructura del proyecto

```
la-acolita-del-alba/
├── project.godot          Resolución 256×224, controles, capas de colisión, autoloads, tema
├── assets/                Archivos fuente (PNG, WAV, OGG, fuente)
│   ├── sprites/           personajes/, enemigos/, objetos/, efectos/, escenario/, interfaz/
│   ├── fondos/            bosque_plata_umbria/ (cielo, 3 capas de pinos, suelo de menús)
│   ├── tilesets/          tileset_bosque.png (16×16)
│   ├── fuentes/           alba.fnt: fuente pixel propia (mayúsculas, números, tildes)
│   ├── sonidos/           20 efectos de sonido
│   └── musica/            bosque.ogg: tema del bosque (Forest Whisper Theme, CC0)
├── recursos/              Recursos de Godot reutilizables
│   ├── animaciones/       SpriteFrames de cada personaje, enemigo, objeto y efecto
│   ├── tilesets/          tileset_bosque.tres (colisiones; ramas de un solo sentido)
│   ├── shaders/           parpadeo_blanco.gdshader (destello al recibir golpes)
│   └── tema_juego.tres    Fuente y estilos de la interfaz
├── escenas/               Una escena por elemento del juego
│   ├── niveles/           bosque_plata_umbria.tscn
│   ├── personajes/        slania.tscn, fulgor.tscn
│   ├── enemigos/          goblin_niebla, espectro, acolito_sombra, orbe_oscuro
│   ├── objetos/           chispa, frasco_aceite, farol, santuario, plataforma_oculta
│   ├── efectos/           humo, impacto, destello, texto_flotante
│   ├── interfaz/          hud, pantalla_titulo (escena principal), menu_pausa, game_over, fin_demo
│   └── autoload/          transicion.tscn (fundido a negro)
└── scripts/               Mismas subcarpetas que escenas/
    ├── autoload/          estado_juego.gd, sonido.gd, musica.gd, transicion.gd
    └── enemigos/enemigo.gd  Clase base: cada enemigo solo programa su comportamiento
```

## Pendiente para próxima etapa

- Jefe de la región: Ancestro Corteza Negra (doble salto como recompensa).
- Aldea, Abuela Dana (tienda y guardado) y mapa de selección de regiones.
- Runa de Memoria y fragmentos de luz.
- Música para las demás zonas (mapa, jefe y otras regiones).

## Assets

- Música del bosque: "Forest Whisper Theme", de CleytonKauffman, [OpenGameArt.org](https://opengameart.org/content/forest-whisper-theme).
- Los sprites, tiles y efectos de sonido se generaron inicialmente con scripts de Python (Pillow) desarrollados con apoyo IA, siguiendo la paleta y el estilo definidos anteriormente. Luego se revisó y se mejoraron: los sonidos en Audacity y los sprites en Pixelorama.