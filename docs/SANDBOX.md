# Sandbox de la plantilla

Para probar lo que se integra en la plantilla (addons, escenas, gráficos, datos) no hace falta
crear un proyecto nuevo de Nova cada vez. El **sandbox** es un proyecto de pruebas fijo en
`.sandbox/`, dentro de la carpeta de Nova. Godot no lo importa (es una carpeta oculta) y git lo
ignora.

Cada vez que se usa se pone al día con lo último de Nova (`NovaSandbox.sync()`), y lo que se
haya editado en él vuelve a la plantilla (ver «Editar las escenas de la plantilla»):
- **Qué copia:** los mismos archivos que lleva un proyecto nuevo (`NovaTemplateSource`: los
  addons, `_templates/project_base` y el Dex), directamente desde sus carpetas. No hace falta
  regenerar el `.novatpl`.
- **Solo lo cambiado:** escribe únicamente los archivos que han cambiado. Sin cambios tarda menos
  de un segundo.
- **Lo quitado:** borra lo que ya no está en la plantilla, con su `.import`.
- **`project.godot`:** lo regenera con las propiedades nuevas, los plugins y la escena principal.
- **La partida guardada del sandbox se conserva.**

## Editar las escenas de la plantilla (mochila, Pokédex, combate...)
Las escenas de la plantilla están en `_templates/project_base/`, que Godot no importa en Nova:
sus rutas son las de un proyecto (`res://scenes/...`). **Se editan en el sandbox**, que es un
proyecto como los que crea Nova, y la sincronización las devuelve a la plantilla:

1. **Abrir:** pestaña **Escenas** > **«Editar la plantilla en Godot»** (o
   `tools/dev/sandbox.sh --editor`). Pone el sandbox al día y lo abre en el editor de Godot.
2. **Editar y guardar:** allí, como en cualquier proyecto: mover nodos, cambiar estilos o
   scripts, crear escenas…
3. **Sincronizar:** «Sincronizar ahora», Run, `tools/dev/sandbox.sh` o regenerar la plantilla
   (`build_template.gd` sincroniza antes). Lo guardado vuelve a `_templates/project_base` (o al
   addon del que sale) y la descripción lo dice: «N vuelven a la plantilla: ...».
4. **Plantilla:** regenera el `.novatpl` para que los proyectos nuevos lo lleven, y haz commit en
   git como siempre.

**Cómo decide la sincronización:** recuerda cómo dejó cada archivo la última vez (su md5, en
`.sandbox/.nova_sandbox_files.json`).

| Qué ha cambiado desde la última vez | Qué hace |
|---|---|
| Solo el sandbox | Vuelve a la plantilla |
| Solo la plantilla (herramientas, git) | Se copia al sandbox |
| Los dos | Gana la plantilla; lo del sandbox se guarda junto al archivo como `<archivo>.conflicto` (y la descripción lo avisa) |
| Archivo nuevo en el sandbox | Vuelve a la plantilla si es una escena, recurso, script, shader o `.pks` bajo `scenes/`, `scripts/` o `data/` (`NovaTemplateSource.is_pullable_new_file`) |

**Detalles:**
- **Los uid de importación se quitan.** Al guardar, el editor apunta en las escenas los
  `uid="uid://..."` de las texturas y sonidos, que cambian en cada proyecto. Al volver a la
  plantilla se quitan (`NovaSandbox.normalize`) y se queda la ruta; los de scripts y shaders se
  conservan.
- **No vuelven:**
  - lo que genera Godot (`.import`, `.godot/`, `.translation`, los `.uid` de los scripts de la
    plantilla);
  - el Dex (`data/dex`, generado por las herramientas);
  - los gráficos y sonidos nuevos: entran por las herramientas de `tools/`.
- **Borrar un archivo de la plantilla en el sandbox no lo borra de la plantilla:** se vuelve a
  copiar. Para quitarlo, bórralo de `_templates/project_base`.
- **Lo que generan las herramientas** (`tools/`: gráficos, datos, sonidos) se cambia en su
  herramienta, no a mano: si se edita en el sandbox, la herramienta lo pisará la próxima vez.

## Desde la pantalla de inicio
El botón **«Probar plantilla»**, junto a «Open a project» y «New project», pone al día el sandbox y
lo abre en las herramientas como proyecto actual. Allí funciona como cualquier proyecto. Run de la
barra superior y la pestaña Escenas lo vuelven a sincronizar antes de cada ejecución, así que
siempre se juega con lo último. No se añade a los proyectos recientes.

## Desde Nova
Pestaña **Escenas** > interruptor **«Sandbox de la plantilla»**. Mientras está activado:
- **Lista y botones:** la lista de escenas, los botones de la plantilla y «Ejecutar el juego» usan
  el sandbox.
- **Al ejecutar:** sincroniza justo antes.
- **«Sincronizar ahora»:** lo pone al día sin ejecutar.
- **El interruptor se recuerda** entre sesiones, y es el mismo que el de la pestaña **Jugar**
  (`docs/JUGAR_EN_NOVA.md`): con él activado, se juega en el sandbox dentro de Nova.

## Desde la terminal
```
tools/dev/sandbox.sh                                        # solo sincroniza (en los dos sentidos)
tools/dev/sandbox.sh --run                                  # y juega (pantalla de título)
tools/dev/sandbox.sh --run res://scenes/maps/map_test.tscn  # una escena
tools/dev/sandbox.sh --editor                               # y lo abre en el editor de Godot
```
Equivale a `godot --headless --path . --script res://tools/dev/sandbox.gd -- ...`. Con
`GODOT=/ruta/a/godot` se usa otro ejecutable.

**Para empezar de cero:** borra `.sandbox/`.
