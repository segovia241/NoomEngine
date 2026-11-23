---
name: relevo
description: Dejar el relevo para la siguiente sesión de Claude Code cuando se va a acabar el uso de la sesión. Guarda el trabajo de los agentes, apunta en seguimiento_claude/RELEVO.md dónde quedó cada cosa y lo sube. Úsalo cuando el usuario diga /relevo, «deja el relevo», «se acaban los créditos» o «el uso está casi al 100 %».
---

# Relevo de fin de sesión (NoomEngine)

Queda poco uso de la sesión: hazlo **rápido y en este orden**, sin empezar trabajo nuevo. Lo más importante
es que nada se pierda y que la siguiente sesión sepa por dónde seguir.

## 1. Salvar el trabajo de los agentes (si hay)
- Para cada agente en marcha (en segundo plano), mándale con SendMessage: «Se acaba la sesión: haz ya un
  commit de avance ("WIP <tema>: …" y una línea de qué falta), sin `_templates/nova_template.novatpl`, y
  push de tu rama. Si sigues, haz commits pequeños a menudo».
- Mira el estado real, sin esperar a que contesten:
  - `git worktree list`
  - para cada worktree de `.claude/worktrees/agent-*` con una rama `claude-*`: `git -C <wt> status --short`
    y `git -C <wt> log --oneline -3`
  - `git log --oneline <rama> -3` de cada rama de agente, y si ya está fusionada:
    `git merge-base --is-ancestor <rama> claude-summary-bw2`
- No fusiones nada a medias ni sin pasar sus pruebas: solo apunta el estado.

## 2. Guardar lo tuyo
- Si tienes cambios propios terminados y probados: commit en español (con la línea de Co-Authored-By de
  la sesión) y push.
- Si están a medias: commit «WIP …» en una rama propia (`claude-wip-<tema>`) y push, nunca en la rama
  principal sin probar.
- **No commitees cambios del usuario** que no hayas hecho tú: escenas del sandbox o mapas de prueba (mira
  `git status` y compáralo con lo que tocaste). Tampoco el `.novatpl` si se regeneró con esos cambios.

## 3. Escribir `seguimiento_claude/RELEVO.md`
Reescribe la parte de arriba (deja el relevo anterior debajo, bajo «# Relevo anterior», y recórtalo si
ya está resuelto) con:
1. **Fecha** y **rama principal** (hoy `claude-summary-bw2`) con su último commit.
2. **Tabla de ramas de agentes**: rama · qué hace · estado (fusionada y subida / con commits sin fusionar /
   solo cambios sin commitear en el worktree `<ruta>`) · archivos que toca.
3. **Choques previstos** entre ramas (archivos que tocan dos o más) y en qué orden fusionarlas.
4. **Cómo seguir** cada cosa a medias: qué falta, de dónde portarlo (pokebw2, docs/MVP.md,
   docs/PENDIENTES.md), qué prueba hace falta y que vaya en `tests/run_all.sh`.
5. **Avisos**: cambios del usuario que no se deben tocar, pruebas que ya fallaban antes, problemas de git.
6. **Hecho en esta sesión** (con los prompts) y **lo siguiente** (según `docs/FALTA_FANGAME.md`).

## 4. El resto del seguimiento
- `seguimiento_claude/HISTORIAL_PROMPTS.md`: apunta el prompt actual (`TZ=America/Lima date '+%Y-%m-%d %H:%M'`)
  y deja `pendiente` lo que no esté terminado y verificado.
- `seguimiento_claude/INTEGRACIONES.md`: sube solo las hojas terminadas y con prueba, y luego
  `python3 seguimiento_claude/recalcular.py`.

## 5. Subirlo
`git add seguimiento_claude` (y lo tuyo del paso 2) → commit «Seguimiento: relevo …» → push a la rama
principal. Si `git fetch` o `git push` fallan, apúntalo en el relevo y díselo al usuario.

## 6. Decirle al usuario (en pocas líneas)
Qué quedó subido, qué está a medias y dónde (rama o worktree), y que la siguiente sesión empieza leyendo
`seguimiento_claude/RELEVO.md` (lo pide `CLAUDE.md`).
