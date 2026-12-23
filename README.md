# The Hollow Rain

**Demo 0.2.0 · Terror psicológico en tercera persona · Godot 4.5.1 · GDScript · MIT**

Hace tres años que Daniel Voss no sabe nada de su hermana. Hoy le ha llegado una carta de Elena con una dirección en Greywater y una sola frase.

> No dejes que vuelva a llover.

![Daniel llega a Greywater bajo la lluvia. Una cabina iluminada se distingue entre la niebla.](docs/GREYWATER.png)

Explora las calles de Greywater y una planta de la clínica Santa Bruma. Escucha el teléfono, busca documentos y usa la linterna para descubrir pistas. Las apariciones son ambientales. La demo se puede recorrer sin combate.

[Cómo contribuir](CONTRIBUTING.md) · [Tareas abiertas](docs/PENDIENTES.md) · [Arquitectura](docs/ARCHITECTURE.md) · [Pruebas](docs/PRUEBAS.md) · [Cambios](CHANGELOG.md)

## Jugar desde el código fuente

1. Descarga [Godot 4.5.1 estándar](https://github.com/godotengine/godot-builds/releases/tag/4.5.1-stable) para tu sistema. El motor se instala por separado. No hace falta la edición .NET.
2. Clona el repositorio desde **Code** en GitHub o descarga y descomprime el ZIP completo.
3. En el gestor de proyectos de Godot, elige **Importar**, selecciona [project.godot](project.godot) y abre el proyecto.
4. Pulsa **F5**. El pueblo y el hospital se construyen al ejecutar la escena. Es normal que el editor muestre solo los nodos base.

Si el ejecutable se llama `godot` y está en el PATH, también puedes ejecutar este comando desde la raíz.

```sh
godot --path .
```

En Windows, [Jugar.cmd](Jugar.cmd) busca primero el ejecutable portátil de Godot 4.5.1 en `.tools/` y después `godot.exe` en el PATH. El juego funciona localmente, sin cuentas ni servicios externos.

| Inicio | Dónde comienza la partida |
|---|---|
| **Nueva partida** | Entrada de Greywater. La cabina iluminada ofrece la primera pista. |
| **Empezar en Santa Bruma** | Recepción, con la verja abierta. Consulta el libro de guardia. |

**El progreso se conserva solo durante la partida.** Puedes salir del hospital y volver. Cerrar el juego o iniciar otra partida reinicia el recorrido.

![Recepción de Santa Bruma con el pasillo al fondo](docs/SANTA_BRUMA.png)

## Controles

| Acción | Teclado y ratón | Mando Xbox |
|---|---|---|
| Caminar | WASD | Palanca izquierda |
| Mirar | Ratón o flechas | Palanca derecha |
| Correr | Mayús | LB |
| Examinar o cerrar texto | E | A |
| Encender o apagar la linterna | F | Y |
| Carta y apuntes de Daniel | Tab | X |
| Pausa o volver | Esc | Start o B |
| Navegar por menús | Flechas y Enter o clic | Cruceta y A |
| Cambiar las cifras del cierre | Flechas o números | Cruceta |
| Confirmar o cancelar | E o Esc | A o B |

En el cierre, izquierda y derecha seleccionan la cifra. Arriba y abajo cambian su valor. También puedes hacer clic en cada mitad de una cifra para modificarla.

En **Configuración** puedes cambiar la resolución interna, la lluvia, la densidad de la niebla, el sonido y el movimiento. En modo tanque, A y D giran a Daniel. Los ajustes duran una sesión.

**Aviso de destellos.** La opción **Sin lluvia** evita los relámpagos. Aún puede haber parpadeos de luces y de la linterna.

## Estado de la demo

- Probada en Windows con el renderizador Compatibility y OpenGL 3.3. La ejecución en Linux está pendiente de validación.
- La ruta automática cubre el pueblo, el hospital, los acertijos y el reinicio. Los botones de mando de la prueba son simulados.
- El guardado, el inventario completo y la estación de bombeo siguen pendientes. Consulta la [hoja de ruta](docs/ROADMAP.md).

## Colaborar

Elige una [tarea abierta](docs/PENDIENTES.md) y consulta la [guía de contribución](CONTRIBUTING.md) antes de abrir una rama. Para verificar la ruta sin abrir una ventana, ejecuta desde la raíz del proyecto

```sh
godot --headless --path . --fixed-fps 60 --script tests/route.gd
```

La [guía de pruebas](docs/PRUEBAS.md) explica cómo interpretar el resultado y revisar las capturas. Los scripts de pruebas y la lógica de los acertijos contienen soluciones.

| Carpeta | Contenido |
|---|---|
| [scenes](scenes/) | Escenas de niveles, personaje e interfaz |
| [scripts](scripts/) | Movimiento, entorno, historia, clima e interfaz |
| [assets/shaders](assets/shaders/) | Agua, iluminación y acabado retro |
| [tests](tests/) | Ruta automatizada y capturas gráficas |
| [docs](docs/) | Documentación revisada para el equipo |

## Licencia

El código original se distribuye bajo la [licencia MIT](LICENSE). La geometría, el sonido y las texturas de la demo se generan en el proyecto. Consulta los [avisos de terceros](THIRD_PARTY_NOTICES.md) antes de distribuir una versión del juego.
