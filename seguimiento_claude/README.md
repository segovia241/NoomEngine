# Seguimiento para Claude Code

Carpeta para las próximas sesiones de Claude Code: qué se ha pedido y cuánto está integrado.
Léela al empezar una sesión y mantenla al día.

| Archivo | Qué tiene |
|---|---|
| `HISTORIAL_PROMPTS.md` | Cada prompt del usuario, con su fecha y hora y su estado. Sin respuestas. |
| `INTEGRACIONES.md` | Árbol de todo lo integrado: cada integración con sus detalles y el porcentaje de cada uno. |
| `recalcular.py` | Recalcula los porcentajes del árbol desde los detalles. |

## Historial de prompts
1. **Al recibir un prompt**, añádelo al final con el número siguiente, la fecha y hora (Lima, UTC−5;
   `TZ=America/Lima date '+%Y-%m-%d %H:%M'`) y el estado `pendiente`:

   ```
   ## 127 · 2026-11-22 10:15 · pendiente

   > el prompt tal cual lo escribió el usuario
   ```
2. **Al terminar lo que pide**, cambia el estado:
   - `resuelto`: está hecho y verificado.
   - `fallido`: no se pudo, o el usuario dijo que no estaba bien.
   - Si queda a medias, sigue `pendiente`.
3. No se guardan respuestas ni notas, solo el prompt y su estado. Los comandos `!` del usuario
   (bash-input) no son prompts y no se apuntan.
4. Al empezar una sesión, revisa los `pendiente`: son lo que quedó por hacer.

## Árbol de integraciones
- Cada integración es un punto (`- **Nombre** — N %`) y sus detalles van debajo, sangrados dos
  espacios. Los detalles pueden tener sus propios detalles.
- **Solo se editan los porcentajes de las hojas**: los detalles que no tienen hijos. Después ejecuta
  `python3 seguimiento_claude/recalcular.py`, que calcula cada integración, cada área y el total como
  media de sus hijos.
- Cuando integres algo nuevo, añade su punto en el área que le toca, con sus detalles. Cuando
  avances algo, sube el porcentaje de sus detalles.
- 100 % solo si está hecho y tiene su prueba en `tests/`.
- Que coincida con `docs/MVP.md` y `docs/PENDIENTES.md`: si cierras algo allí, súbelo aquí.

## Fin de sesión
Cuando se acaba el uso de la sesión, `/relevo` (`.claude/skills/relevo/SKILL.md`) guarda el trabajo
de los agentes, actualiza `RELEVO.md`, el historial y el árbol, y lo sube.
