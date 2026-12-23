# Pruebas de la demo

Usa Godot 4.5.1 estándar y ejecuta los comandos desde la carpeta que contiene [project.godot](../project.godot). Si el ejecutable tiene otro nombre, sustituye `godot` por su ruta. Para ver la salida en Windows, utiliza el binario que termina en `_console.exe`.

## Ruta automatizada

```sh
godot --headless --path . --fixed-fps 60 --script tests/route.gd
```

La referencia de la demo 0.2.0 es **127 comprobaciones y 0 fallos**. Verifica que la consola incluya el resumen `ROUTE`, que el código de salida sea 0 y que no aparezcan errores de scripts. Si añades pruebas, actualiza el número de referencia. Los fotogramas de movimiento no son una medida de rendimiento.

[route.gd](../tests/route.gd) mueve al personaje con física a 60 pasos por segundo. Comprueba las puertas antes y después de obtener acceso, el estado del hospital, las paredes, el haz de la linterna, el teclado del archivo, la salida y el reinicio. Simula botones de mando y teclas. Comprueba también las muestras de audio generadas.

## Revisión visual y de sonido

```sh
godot --path . --disable-vsync --fixed-fps 30 --script tests/capture.gd
```

[capture.gd](../tests/capture.gd) abre una ventana y guarda 17 PNG en `user://`. La ruta absoluta aparece en la consola. El script reemplaza las capturas anteriores del mismo nombre. Copia primero las que quieras conservar. Los nombres de las imágenes y algunas vistas revelan pistas de los acertijos.

| Zona | Comprobación manual |
|---|---|
| Entrada | La niebla es gradual. Se leen el cartel y los menús. La lluvia y la luz no tapan el camino. |
| Clínica | La lluvia queda fuera, el sonido se atenúa y las luces permiten orientarse. |
| Rayos X | Con la linterna apagada y sin examinar la pista, las cifras permanecen ocultas. Al iluminarlas, Daniel no tapa el texto. |
| Archivo | Un intento incorrecto se puede repetir. La puerta abierta permite ir y volver. |
| Regreso | Se recupera la niebla exterior y se conserva el estado del hospital. |

Los PNG sirven para revisar composición, contraste y encuadre. Prueba el sonido, las transiciones y el mando físico en una partida interactiva. En el informe distingue entre eventos simulados y hardware real. Indica plataforma, versión de Godot, pasos y limitaciones. Recorta la información personal antes de adjuntar registros.

![Pasillo de la clínica con señalización e iluminación de emergencia](PASILLO.png)

## GitHub Actions

El [flujo de recorrido](../.github/workflows/route.yml) está preparado para solicitudes de cambios hacia `main` y ejecución manual. Usa un entorno Windows de GitHub, descarga Godot 4.5.1 estándar de su publicación oficial y comprueba el SHA-512 del ZIP antes de extraerlo. Ejecuta solo la ruta sin ventana y falla si Godot comunica errores, falta el resumen o hay comprobaciones fallidas. El flujo no publica compilaciones ni necesita credenciales del proyecto.

Al cambiar la versión del motor, actualiza juntos la URL, la suma del archivo, el nombre del ejecutable y la referencia de pruebas. La revisión visual y el mando físico siguen requiriendo pruebas aparte.
