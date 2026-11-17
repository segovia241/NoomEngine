# Sandbox de la plantilla

Para probar lo que se integra en la plantilla (addons, escenas, gráficos, datos) no hace falta
crear un proyecto nuevo de Nova cada vez. El **sandbox** es un proyecto de pruebas fijo en
`.sandbox/`, dentro de la carpeta de Nova. Godot no lo importa (es una carpeta oculta) y git lo
ignora.

Cada vez que se usa se pone al día con lo último de Nova (`NovaSandbox.sync()`):
- **Qué copia:** los mismos archivos que lleva un proyecto nuevo (`NovaTemplateSource`: los
  addons, `_templates/project_base` y el Dex), directamente desde sus carpetas. No hace falta
  regenerar el `.novatpl`.
- **Solo lo cambiado:** escribe únicamente los archivos que han cambiado. Sin cambios tarda menos
  de un segundo.
- **Lo quitado:** borra lo que ya no está en la plantilla, con su `.import`.
- **`project.godot`:** lo regenera con las propiedades nuevas, los plugins y la escena principal.
- **La partida guardada del sandbox se conserva.**

## Desde Nova
Pestaña **Escenas** > interruptor **«Sandbox de la plantilla»**. Mientras está activado:
- **Lista y botones:** la lista de escenas, los botones de la plantilla y «Ejecutar el juego» usan
  el sandbox.
- **Al ejecutar:** sincroniza justo antes.
- **«Sincronizar ahora»:** lo pone al día sin ejecutar.
- **El interruptor se recuerda** entre sesiones.

## Desde la terminal
```
tools/dev/sandbox.sh                                        # solo sincroniza
tools/dev/sandbox.sh --run                                  # y juega (pantalla de título)
tools/dev/sandbox.sh --run res://scenes/maps/map_test.tscn  # una escena
tools/dev/sandbox.sh --editor                               # y lo abre en el editor de Godot
```
Equivale a `godot --headless --path . --script res://tools/dev/sandbox.gd -- ...`. Con
`GODOT=/ruta/a/godot` se usa otro ejecutable.

**Para empezar de cero:** borra `.sandbox/`.
