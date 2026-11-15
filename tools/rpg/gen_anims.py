#!/usr/bin/env python3
"""Genera addons/nova_rpg/rpg_anims.gd con las animaciones de los objetos del mapa de
pokeemerald (src/data/object_events/object_event_anims.h) y las tablas de dirección -> animación
de src/event_object_movement.c.
   python3 tools/rpg/gen_anims.py [ruta a pokeemerald]"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PE = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, '..', 'pokeemerald')
anims_h = open(os.path.join(PE, 'src/data/object_events/object_event_anims.h')).read()
evm = open(os.path.join(PE, 'src/event_object_movement.c')).read()
const = {}
for n, v in re.findall(r'^const (\w+) := (-?\d+)$', open(os.path.join(ROOT, 'addons/nova_rpg/rpg_const.gd')).read(), re.M):
    const[n] = int(v)

TABLES = ['sAnimTable_Inanimate', 'sAnimTable_Standard', 'sAnimTable_BrendanMayNormal', 'sAnimTable_AcroBike',
          'sAnimTable_Surfing', 'sAnimTable_FieldMove']
DIR_TABLES = ['sMoveDirectionAnimNums', 'sMoveDirectionFastAnimNums', 'sMoveDirectionFasterAnimNums',
              'sMoveDirectionFastestAnimNums', 'sJumpSpecialDirectionAnimNums', 'sAcroWheelieDirectionAnimNums',
              'sAcroUnusedDirectionAnimNums', 'sAcroEndWheelieDirectionAnimNums', 'sAcroUnusedActionDirectionAnimNums',
              'sAcroWheeliePedalDirectionAnimNums', 'sRunningDirectionAnimNums']

cmds = {}
for name, body in re.findall(r'static const union AnimCmd (\w+)\[\]\s*=\s*\{(.*?)\};', anims_h, re.S):
    out = []
    for c in re.findall(r'ANIMCMD_(FRAME|JUMP|END|LOOP)(?:\(([^)]*)\))?', body):
        kind, args = c
        if kind == 'FRAME':
            parts = [p.strip() for p in args.split(',')]
            img, dur = int(parts[0]), int(parts[1])
            hflip = any('hFlip = TRUE' in p for p in parts[2:])
            out.append('[%d, %d, %s]' % (img, dur, 'true' if hflip else 'false'))
        elif kind == 'JUMP':
            out.append('[RpgSprite.ANIM_JUMP, %d]' % int(args))
        elif kind == 'LOOP':
            out.append('[RpgSprite.ANIM_LOOP, %d]' % int(args))
        else:
            out.append('[RpgSprite.ANIM_END]')
    cmds[name] = out

lines = ['class_name RpgAnims', 'extends RefCounted',
         '## Animaciones de los objetos del mapa de pokeemerald y tablas dirección -> animación.',
         '## GENERADO por tools/rpg/gen_anims.py; no editar a mano.', '']
for t in TABLES:
    body = re.search(r'static const union AnimCmd \*const %s\[\]\s*=\s*\{(.*?)\};' % t, anims_h, re.S).group(1)
    entries = re.findall(r'\[(\w+)\]\s*=\s*(\w+)', body)
    idx = {const.get(k, None) if not k.isdigit() else int(k): v for k, v in entries}
    if None in idx:
        raise SystemExit('constante desconocida en %s' % t)
    n = max(idx) + 1
    gd = re.sub(r'(?<!^)([A-Z])', r'_\1', t.replace('sAnimTable_', '')).upper()
    lines.append('## %s' % t)
    lines.append('const %s: Array = [' % gd)
    for i in range(n):
        lines.append('\t[%s],  # %d %s' % (', '.join(cmds[idx[i]]), i, idx[i]))
    lines.append(']')
    lines.append('')

for t in DIR_TABLES:
    body = re.search(r'static const u8 %s\[\]\s*=\s*\{(.*?)\};' % t, evm, re.S).group(1)
    entries = re.findall(r'\[(DIR_\w+)\]\s*=\s*(\w+)', body)
    vals = [0] * 9
    for d, a in entries:
        vals[const[d]] = const[a]
    gd = re.sub(r'^s', '', t)
    gd = re.sub(r'(?<!^)([A-Z])', r'_\1', gd).upper()
    lines.append('const %s: PackedByteArray = [%s]' % (gd, ', '.join(map(str, vals))))

lines += ['', '## sStepAnimTables: posiciones de alternancia de pasos (todas las tablas usadas comparten {1, 3, 0, 2})',
          'const STEP_ANIM_POS: PackedByteArray = [1, 3, 0, 2]',
          'const STEP_ANIM_TABLES: Array = [STANDARD, BRENDAN_MAY_NORMAL, ACRO_BIKE, SURFING]']
open(os.path.join(ROOT, 'addons/nova_rpg/rpg_anims.gd'), 'w').write('\n'.join(lines) + '\n')
print('ok')
