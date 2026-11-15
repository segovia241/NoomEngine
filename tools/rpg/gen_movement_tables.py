#!/usr/bin/env python3
"""Genera addons/nova_rpg/rpg_movement_tables.gd con las tablas de los tipos de movimiento de
pokeemerald (src/event_object_movement.c y src/data/object_events/movement_type_func_tables.h):
dirección inicial por tipo, secuencias de paseo y tipos de "mirar al azar".
   python3 tools/rpg/gen_movement_tables.py [ruta a pokeemerald]"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PE = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, '..', 'pokeemerald')
evm = open(os.path.join(PE, 'src/event_object_movement.c')).read()
tabs = open(os.path.join(PE, 'src/data/object_events/movement_type_func_tables.h')).read()
const = {n: int(v) for n, v in re.findall(r'^const (\w+) := (-?\d+)$', open(os.path.join(ROOT, 'addons/nova_rpg/rpg_const.gd')).read(), re.M)}

dirs = {n: [const[d] for d in re.findall(r'DIR_\w+', b)] for n, b in re.findall(r'const u8 (g\w+Directions)\[\] = \{([^}]*)\}', tabs)}

# gInitialMovementTypeFacingDirections
body = re.search(r'gInitialMovementTypeFacingDirections\[\] = \{(.*?)\};', evm, re.S).group(1)
facing = {const[t]: const[d] for t, d in re.findall(r'\[(MOVEMENT_TYPE_\w+)\]\s*=\s*(DIR_\w+)', body)}
n = max(facing) + 1
initial = [facing.get(i, const['DIR_SOUTH']) for i in range(n)]

# sMovementTypeCallbacks: tipo -> nombre de función
body = re.search(r'sMovementTypeCallbacks\[\]\)\(struct Sprite \*\)\s*=\s*\{(.*?)\};', evm, re.S)
cb = {const[t]: f for t, f in re.findall(r'\[(MOVEMENT_TYPE_\w+)\]\s*=\s*(MovementType_\w+)', body.group(1))}

# movement_type_def(callback, tabla) y entradas de cada tabla gMovementTypeFuncs_*
deftab = dict(re.findall(r'movement_type_def\((MovementType_\w+), (gMovementTypeFuncs_\w+)\)', evm))
functab = {n: re.findall(r'(MovementType_\w+)', b) for n, b in
           re.findall(r'(gMovementTypeFuncs_\w+)\[\]\)\(struct ObjectEvent \*, struct Sprite \*\) = \{(.*?)\};', tabs, re.S)}


def step_body(f, k):
    name = functab[deftab[f]][k]
    return re.search(r'(?:bool8|u8) %s\(.*?\n\{(.*?)\n\}' % name, evm, re.S).group(1)


RUNFOLLOW = ['RUNFOLLOW_ANY', 'RUNFOLLOW_NORTH_SOUTH', 'RUNFOLLOW_EAST_WEST', 'RUNFOLLOW_NORTH_WEST',
             'RUNFOLLOW_NORTH_EAST', 'RUNFOLLOW_SOUTH_WEST', 'RUNFOLLOW_SOUTH_EAST', 'RUNFOLLOW_NORTH_SOUTH_WEST',
             'RUNFOLLOW_NORTH_SOUTH_EAST', 'RUNFOLLOW_NORTH_EAST_WEST', 'RUNFOLLOW_SOUTH_EAST_WEST']
seqs, faces = [], []
for t, f in sorted(cb.items()):
    m = re.match(r'MovementType_WalkSequence(\w+)$', f)
    if m:
        name = m.group(1)
        step1 = step_body(f, 1)
        arr = re.search(r'memcpy\(directions, (g\w+Directions)', step1).group(1)
        idx, axis, new = re.search(r'directionSequenceIndex == (\d) && objectEvent->initialCoords\.(x|y) == objectEvent->currentCoords\.\2\)\s*objectEvent->directionSequenceIndex = (\d)', step1).groups()
        assert int(new) == int(idx) + 1
        seqs.append('\t%d: [%s, %s, "%s"],  # %s' % (t, dirs[arr], idx, axis, name))
        continue
    m = re.match(r'MovementType_(LookAround|Face\w+And\w+)$', f)
    if m:
        step4 = step_body(f, 4)
        arr = re.search(r'memcpy\(directions, (g\w+Directions)', step4).group(1)
        mask = int(re.search(r'Random\(\) & (\d)', step4).group(1))
        rf = re.search(r'(RUNFOLLOW_\w+)', step4).group(1)
        faces.append('\t%d: [%s, %d, %d],  # %s, %s' % (t, dirs[arr], mask, RUNFOLLOW.index(rf), f, rf))

lines = ['class_name RpgMovementTables', 'extends RefCounted',
         '## Tablas de los tipos de movimiento de pokeemerald.',
         '## GENERADO por tools/rpg/gen_movement_tables.py; no editar a mano.', '',
         '## gInitialMovementTypeFacingDirections',
         'const INITIAL_FACING: PackedByteArray = %s' % initial, '',
         '## MovementType_WalkSequence*: tipo -> [direcciones, índice que se salta al volver al eje, eje]',
         'const WALK_SEQUENCES: Dictionary = {'] + seqs + ['}', '',
         '## MovementType_LookAround / Face*And*: tipo -> [direcciones, máscara de Random(), RUNFOLLOW]',
         'const FACE_RANDOM_TYPES: Dictionary = {'] + faces + ['}']
open(os.path.join(ROOT, 'addons/nova_rpg/rpg_movement_tables.gd'), 'w').write('\n'.join(lines) + '\n')
print(len(initial), 'tipos,', len(seqs), 'secuencias,', len(faces), 'tipos de mirar')
