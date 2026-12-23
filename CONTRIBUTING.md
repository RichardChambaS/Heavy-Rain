# Cómo contribuir

Trabajamos en español sobre Godot 4.5.1 estándar con Compatibility. El juego debe poder arrancar sin servicios externos. Consulta el [README](README.md) para abrirlo y la [arquitectura](docs/ARCHITECTURE.md) para localizar el sistema que quieres cambiar.

## De una tarea a una propuesta de cambio

1. Busca una tarea en [PENDIENTES](docs/PENDIENTES.md) o abre una incidencia en GitHub. Describe qué debería observar el jugador y cómo comprobarlo. Si alguien trabaja en la misma escena, coordina los cambios antes de editarla.
2. Parte de `main` al día y crea una rama corta por cambio. Si trabajas desde una copia propia en GitHub, sincronízala primero con el proyecto original.

```sh
git switch main
git pull --ff-only
git switch -c mejora/sonido-pasillo
```

3. Mantén el alcance pequeño. Añade una prueba del caso nuevo o pasos concretos para reproducirlo. Sigue la [guía de pruebas](docs/PRUEBAS.md).
4. Actualiza las guías afectadas y [CHANGELOG.md](CHANGELOG.md). Añade las tareas nuevas a [PENDIENTES](docs/PENDIENTES.md). Retira una tarea únicamente cuando esté implementada y comprobada. Si queda trabajo parcial, concreta lo que falta. Refleja los hitos en [ROADMAP](docs/ROADMAP.md).
5. Revisa y prepara solo los archivos que forman parte de tu cambio. Por ejemplo, para modificar el sonido del pasillo puedes usar este flujo.

```sh
git status --short
git add -- scripts/weather/soundscape.gd CHANGELOG.md
git diff --cached --check
git diff --cached
git commit -m "Ajusta la atenuación de la lluvia al entrar en la clínica"
git push -u origin mejora/sonido-pasillo
```

6. Abre una solicitud de cambios hacia `main`. Enlaza la incidencia, explica qué cambió y qué falta comprobar. Si cambiaste cámara, iluminación o interfaz, añade una captura revisada. Pide una revisión y resuelve los conflictos en tu rama.

## Convenciones del proyecto

- Usa tabuladores en GDScript y nombres de archivos en minúsculas con guiones bajos. Respeta las mayúsculas de las rutas `res://` para que funcionen también en Linux.
- Conserva el perfil de niebla densa, la resolución interna configurable y los controles con teclado y mando. Documenta cualquier cambio de comportamiento.
- Incluye los archivos `.uid` o `.import` asociados al recurso cuando Godot los genere. Evita reescribir escenas ajenas al cambio.
- Para un recurso nuevo, registra autor, origen, licencia y atribución en [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Usa material original o con permiso de redistribución compatible.
- Si la aportación modifica un acertijo, evita revelar la solución en el título de la incidencia o en el README.

## Privacidad antes de publicar

Guarda borradores, volcados y notas internas en una carpeta local `private/`. El [archivo de exclusiones](.gitignore) admite solo las entradas revisadas en la raíz, en `docs/` y en `.github/`. También excluye las herramientas locales, compilaciones, credenciales habituales, documentos de oficina y archivos comprimidos. Un archivo nuevo puede quedar oculto por esas reglas. Si necesitas compartirlo, revisa su contenido y añade una excepción precisa.

```sh
git status --short --ignored
git check-ignore -v -- docs/borrador.md
git diff --cached --name-status
git diff --cached
```

- Revisa el correo de autor de Git antes del primer commit. Usa una dirección de privacidad de tu cuenta si quieres mantener privado tu correo personal.
- Revisa las imágenes y oculta nombres de usuario, rutas personales y datos del escritorio. Pega solo las líneas de consola necesarias. Las rutas de las capturas pueden contener el nombre de tu cuenta.
- Las reglas de exclusión solo afectan a archivos sin seguimiento. Revisa también el contenido de los archivos ya versionados. Evita forzar la inclusión de archivos ignorados.
- Si detectas una credencial expuesta, comunícalo al responsable por un canal privado y revoca o rota la credencial. No incluyas su valor en incidencias, comentarios, capturas ni commits.
- Para compartir una copia del último commit usa `git archive --format=zip --prefix=TheHollowRain/ -o TheHollowRain-fuente.zip HEAD`. Revisa primero la lista de archivos del commit con `git ls-tree -r --name-only HEAD`.
