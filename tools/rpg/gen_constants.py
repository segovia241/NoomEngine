#!/usr/bin/env python3
"""Genera addons/nova_rpg/rpg_const.gd a partir de las cabeceras de pokeemerald.
   python3 tools/rpg/gen_constants.py [ruta a pokeemerald]  (por defecto ../pokeemerald)"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PE = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, '..', 'pokeemerald')


def enum_values(text, first, stop_prefix='NUM_'):
    """Valores de un enum de C que contiene `first` (comentarios fuera)."""
    i = text.index(first)
    start = text.rindex('{', 0, i) + 1
    body = re.sub(r'//.*', '', text[start:text.index('}', i)])
    body = re.sub(r'/\*.*?\*/', '', body, flags=re.S)
    out, n = [], 0
    for item in body.split(','):
        item = item.strip()
        if not item:
            continue
        if '=' in item:
            name, val = [s.strip() for s in item.split('=', 1)]
            n = int(val, 0)
        else:
            name = item
        if name.startswith(stop_prefix):
            break
        out.append((name, n))
        n += 1
    return out


def defines(text, prefix):
    return [(n, int(v, 0)) for n, v in re.findall(r'#define (%s[A-Z0-9_]+)\s+(0x[0-9A-Fa-f]+|\d+)\b' % prefix, text)]


def shifted(text, prefix):
    return [(n, 1 << int(b)) for n, b in re.findall(r'#define (%s[A-Z0-9_]+)\s+\(1 << (\d+)\)' % prefix, text)]


def read(rel):
    return open(os.path.join(PE, rel)).read()


fieldmap = read('include/global.fieldmap.h')
evmov = read('include/constants/event_object_movement.h')
bike = read('include/bike.h')
mb = read('include/constants/metatile_behaviors.h')

sections = [
    ('Direcciones (include/constants/global.h)', defines(read('include/constants/global.h'), 'DIR_')),
    ('Colisiones (include/global.fieldmap.h)', enum_values(fieldmap, 'COLLISION_NONE')),
    ('Elevaciones', [('ELEVATION_TRANSITION', 0), ('ELEVATION_SURF', 1), ('ELEVATION_DEFAULT', 3), ('ELEVATION_MULTI_LEVEL', 15)]),
    ('Estado del jugador (gPlayerAvatar)', shifted(fieldmap, 'PLAYER_AVATAR_FLAG_')
        + enum_values(fieldmap, 'TURN_DIRECTION') + enum_values(fieldmap, 'T_TILE_TRANSITION')
        + enum_values(fieldmap, 'ACRO_BIKE_STATE6')),
    ('Bicis (include/bike.h)', enum_values(bike, 'PLAYER_SPEED_STANDING') + enum_values(bike, 'MACH_TRANS_TURN_DIRECTION')
        + enum_values(bike, 'ACRO_STATE_NORMAL') + enum_values(bike, 'ACRO_TRANS_TURN_DIRECTION')),
    ('Velocidades de paso', [('MOVE_SPEED_NORMAL', 0), ('MOVE_SPEED_FAST_1', 1), ('MOVE_SPEED_FAST_2', 2),
        ('MOVE_SPEED_FASTER', 3), ('MOVE_SPEED_FASTEST', 4)]),
    ('Saltos', [('JUMP_DISTANCE_IN_PLACE', 0), ('JUMP_DISTANCE_NORMAL', 1), ('JUMP_DISTANCE_FAR', 2),
        ('JUMP_TYPE_HIGH', 0), ('JUMP_TYPE_LOW', 1), ('JUMP_TYPE_NORMAL', 2)]),
    ('Puentes (include/metatile_behavior.h)', enum_values(read('include/metatile_behavior.h'), 'BRIDGE_TYPE_OCEAN')),
    ('Movimiento copiable', defines(evmov, 'COPY_MOVE_')),
    ('Animaciones', defines(evmov, 'ANIM_') + [(n, 20 + int(o)) for n, o in
        re.findall(r'#define (ANIM_[A-Z_]+)\s+\(ANIM_STD_COUNT \+ (\d+)\)', evmov)]),
    ('Comportamientos de metatile (include/constants/metatile_behaviors.h)', enum_values(mb, 'MB_NORMAL')),
    ('Tipos de movimiento', defines(evmov, 'MOVEMENT_TYPE_')),
    ('Acciones de movimiento', defines(evmov, 'MOVEMENT_ACTION_')),
]

lines = ['class_name RpgConst', 'extends RefCounted',
         '## Constantes de pokeemerald: direcciones, colisiones, elevaciones, estado del jugador,',
         '## bicis, comportamientos de metatile (MB_*), tipos y acciones de movimiento.',
         '## GENERADO por tools/rpg/gen_constants.py desde ../pokeemerald; no editar a mano.']
seen = set()
for title, items in sections:
    lines += ['', '# --- ' + title]
    for name, val in items:
        if name in seen:
            continue
        seen.add(name)
        lines.append('const %s := %d' % (name, val))
out = os.path.join(ROOT, 'addons/nova_rpg/rpg_const.gd')
open(out, 'w').write('\n'.join(lines) + '\n')
print(out, len(seen), 'constantes')
