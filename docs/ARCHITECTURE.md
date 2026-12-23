# Arquitectura · 0.2

## Arranque

La escena [greywater.tscn](../scenes/levels/greywater.tscn) contiene un SubViewportContainer, el mundo 3D, Santa Bruma, la escena de Daniel y la interfaz. [game.gd](../scripts/core/game.gd) construye el pueblo, el hospital, el personaje, el clima y el sonido en ese orden. No hay autoloads ni dependencias de importación de mallas. El editor muestra los nodos base. La calle completa aparece al ejecutar la escena.

## Responsabilidades

| Archivo | Responsabilidad |
|---|---|
| [geometry.gd](../scripts/core/geometry.gd) | Comparte materiales y primitivas, crea texturas de 64 × 64 y agrupa las cajas estáticas |
| [town.gd](../scripts/levels/town.gd) | Edificios, carreteras, farolas, vegetación, colisiones, puntos examinables y figura |
| [hospital.gd](../scripts/levels/hospital.gd) | Planta, luces, colisiones, goteos, alcance de las interacciones y comprobación del haz |
| [clinic_props.gd](../scripts/levels/clinic_props.gd) | Mobiliario, carteles, cortinas, placas y objetos móviles |
| [clinic_story.gd](../scripts/levels/clinic_story.gd) | Progresión, comprobación del código, apuntes, apariciones y final de capítulo |
| [daniel.gd](../scripts/player/daniel.gd) | CharacterBody3D, cápsula, cámara con rayo, animación procedural, señal de pasos y foco |
| [storm.gd](../scripts/weather/storm.gd) | Environment, emisor de lluvia local, luz direccional, profundidad de niebla y límite lejano de cámara |
| [soundscape.gd](../scripts/weather/soundscape.gd) | Genera WAV mono de 16 bits a 16 kHz en memoria. El timbre usa AudioStreamPlayer3D |
| [hud.gd](../scripts/ui/hud.gd) | Menús, notas, avisos y presentación del efecto de pantalla |
| [game.gd](../scripts/core/game.gd) | Entrada, estados, progresión y coordinación de pistas y efectos |

## Renderizado

El mundo usa 640 × 360 en la ventana inicial de 1280 × 720. La opción de resolución cambia el divisor del SubViewport entre 1, 2 y 3. La interfaz conserva su tamaño lógico. El filtro Nearest y [surface.gdshader](../assets/shaders/surface.gdshader) aportan textura y ajuste parcial de vértices a la cuadrícula. [grain.gdshader](../assets/shaders/grain.gdshader) añade grano, viñeta y cuantización. El agua y los haces tienen shaders independientes.

La niebla de profundidad empieza a 0,5 m y alcanza su máxima opacidad en torno a 36 m en la calle y 23 m al este y al norte, antes de la variación temporal y el ajuste manual. El plano lejano sigue esa distancia con 5 m de margen. Las cajas estáticas idénticas se agrupan por material y celda de 12 m mediante MultiMesh. Los cuerpos de colisión permanecen separados. Excluir los elementos móviles del agrupamiento, como se hace con la verja. La lluvia usa 1.900 partículas de CPU alrededor de la cámara. Su dirección cambia en el desenlace.

## Flujo e interacción

La interfaz expone los estados `title`, `settings`, `read`, `keypad`, `play` y `pause`. Solo `play` acepta movimiento. La lectura detiene al personaje y deja avanzar el clima. El modo de pausa detiene la lógica de recorrido y atenúa el sonido ambiental.

El suelo y las barreras ocupan la capa 1. Daniel ocupa la 2 y colisiona con la 1. En el exterior se busca el punto más cercano a menos de 2,65 m de la altura del torso. Para añadir una pista, declarar su posición en `Town.points`, añadir su texto breve a `LABELS` y su acción en `interact()`. Añadir un caso en [route.gd](../tests/route.gd). La calle usa solo proximidad. El interior comprueba también la línea de visión.

`has_key`, `opened`, `finished`, `rang` y `vanished` viven en memoria. Al abrir la verja se desplaza todo su nodo, incluido el cuerpo estático. Una nueva partida devuelve la verja, la lluvia y el personaje a su estado inicial. En fase 2 conviene trasladar estas banderas a un recurso de estado serializable, con identificadores persistentes para los objetos.

## Santa Bruma y transición

La escena [santa_bruma.tscn](../scenes/levels/santa_bruma.tscn) comparte el SubViewport y el personaje con el pueblo. Su origen está en (0, 0, −100). Las coordenadas de las salas son locales. Los dos conjuntos de colisiones están físicamente separados. environment() alterna la visibilidad y el clima. go_inside() recoloca a Daniel y orienta la cámara. chapter() inicializa una partida con la verja abierta. Al caminar hacia la salida se recuperan el sol, la lluvia y la curva de niebla exterior original.

Dentro se usa una bruma de 25,5 m con leve oscilación, luz ambiental de 0,21 y partículas de goteo independientes. El sonido de la tormenta se atenúa al 11 % y se añade un zumbido. El sonido de baldosas sustituye a los pasos sobre asfalto. Los goteos y el teléfono del archivo usan fuentes 3D.

Hospital.POINTS y LABELS determinan los objetos. nearest() consulta un radio de 2,18 m y un rayo de la capa 1 para impedir lecturas a través de muros. lit_plate() usa orientación, ángulo, alcance y visibilidad de la linterna. Los objetos que cambian de estado cuelgan de moving, fuera del MultiMesh estático.

ClinicStory mantiene en memoria el fusible, la placa, la red, el visor, la pista, el cierre y el teléfono. El HUD gestiona el teclado de cuatro cifras. Al acertar, se aparta todo el nodo de la puerta con su colisión. El estado se conserva al cambiar de escena y se reinicia al comenzar otra partida. Para el futuro guardado deben restaurarse también dirección del goteo y lluvia, figura, panel y colisiones.
