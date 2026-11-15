#!/usr/bin/env python3
"""Porta pokeemerald/src/metatile_behavior.c a addons/nova_rpg/rpg_metatile_behavior.gd.
Las funciones de ese archivo solo usan if/else, return, variables locales y #ifdef BUGFIX, así que
se traducen mecánicamente (se conservan los nombres de C para poder seguir el código original).
   python3 tools/rpg/gen_metatile_behavior.py [ruta a pokeemerald]"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PE = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, '..', 'pokeemerald')
src = open(os.path.join(PE, 'src/metatile_behavior.c')).read()

# #ifdef BUGFIX: se conserva el comportamiento original (rama #else o nada)
src = re.sub(r'#ifdef BUGFIX.*?#else(.*?)#endif', r'\1', src, flags=re.S)
src = re.sub(r'#ifdef BUGFIX.*?#endif', '', src, flags=re.S)
src = re.sub(r'//[^\n]*', '', src)
src = re.sub(r'/\*.*?\*/', '', src, flags=re.S)

# Tabla sTileBitAttributes
tab = re.search(r'sTileBitAttributes\[NUM_METATILE_BEHAVIORS\]\s*=\s*\{(.*?)\};', src, re.S).group(1)
flags = {'TILE_FLAG_HAS_ENCOUNTERS': 1, 'TILE_FLAG_SURFABLE': 2, 'TILE_FLAG_UNUSED': 4}
attrs = []
for name, val in re.findall(r'\[(MB_[A-Z0-9_]+)\]\s*=\s*([^,\n]+)', tab):
    v = 0
    for f in val.split('|'):
        v |= flags[f.strip()]
    attrs.append((name, v))


def expr(e):
    e = e.strip()
    e = re.sub(r'\bTRUE\b', 'true', e)
    e = re.sub(r'\bFALSE\b', 'false', e)
    e = e.replace('||', ' or ').replace('&&', ' and ')
    e = re.sub(r'!(?!=)', ' not ', e)
    e = re.sub(r'\b(MB_[A-Z0-9_]+|TILE_FLAG_[A-Z_]+|BRIDGE_TYPE_[A-Z_]+)\b', r'RpgConst.\1', e)
    e = e.replace('RpgConst.TILE_FLAG_', 'TILE_FLAG_')
    e = re.sub(r'\bMetatileBehavior_', 'MetatileBehavior_', e)
    e = re.sub(r'\s+', ' ', e)
    return e.strip()


def split_stmt(body, i):
    """Devuelve (sentencia, siguiente índice). Una sentencia es un bloque {...}, un if/else
    completo o una línea terminada en ';'."""
    while body[i].isspace():
        i += 1
    if body[i] == '{':
        depth, j = 0, i
        while True:
            if body[j] == '{': depth += 1
            elif body[j] == '}':
                depth -= 1
                if depth == 0: break
            j += 1
        return ('block', body[i + 1:j]), j + 1
    if re.match(r'if\s*\(', body[i:]):
        j = body.index('(', i)
        depth, k = 0, j
        while True:
            if body[k] == '(': depth += 1
            elif body[k] == ')':
                depth -= 1
                if depth == 0: break
            k += 1
        cond = body[j + 1:k]
        then, n = split_stmt(body, k + 1)
        m = re.match(r'\s*else\b', body[n:])
        if m:
            els, n2 = split_stmt(body, n + m.end())
            return ('if', cond, then, els), n2
        return ('if', cond, then, None), n
    j = body.index(';', i)
    return ('line', body[i:j]), j + 1


def stmts(body):
    out, i = [], 0
    while body[i:].strip():
        s, i = split_stmt(body, i)
        out.append(s)
    return out


def emit(s, ind, lines):
    pad = '\t' * ind
    if s[0] == 'block':
        inner = stmts(s[1])
        if not inner:
            lines.append(pad + 'pass')
        for x in inner:
            emit(x, ind, lines)
    elif s[0] == 'if':
        lines.append(pad + 'if %s:' % expr(s[1]))
        emit(s[2], ind + 1, lines)
        els = s[3]
        while els is not None and els[0] == 'if':
            lines.append(pad + 'elif %s:' % expr(els[1]))
            emit(els[2], ind + 1, lines)
            els = els[3]
        if els is not None:
            lines.append(pad + 'else:')
            emit(els, ind + 1, lines)
    else:
        line = s[1].strip()
        m = re.match(r'return\s*(.*)', line)
        d = re.match(r'(?:u8|u16|bool8|s16)\s+(\w+)\s*=\s*(.*)', line)
        if m:
            lines.append(pad + 'return %s' % expr(m.group(1)) if m.group(1) else pad + 'return')
        elif d:
            lines.append(pad + 'var %s = %s' % (d.group(1), expr(d.group(2))))
        else:
            lines.append(pad + expr(line))


out = ['class_name RpgMetatileBehavior', 'extends RefCounted',
       '## Port de pokeemerald/src/metatile_behavior.c (MetatileBehavior_*): qué hace cada',
       '## comportamiento de metatile (agua surfeable, salientes, bloqueos por dirección, carriles...).',
       '## GENERADO por tools/rpg/gen_metatile_behavior.py; no editar a mano.', '',
       'const TILE_FLAG_HAS_ENCOUNTERS := 1', 'const TILE_FLAG_SURFABLE := 2', 'const TILE_FLAG_UNUSED := 4', '',
       'static var sTileBitAttributes: PackedByteArray = _tile_bit_attributes()', '',
       'static func _tile_bit_attributes() -> PackedByteArray:',
       '\tvar a := PackedByteArray()', '\ta.resize(256)']
for name, v in attrs:
    out.append('\ta[RpgConst.%s] = %d' % (name, v))
out += ['\treturn a', '']

count = 0
for m in re.finditer(r'^(?:bool8|u8)\s+(?:UNUSED\s+)?(\w+)\((u8|u16) (\w+)\)\s*\{', src, re.M):
    name, arg = m.group(1), m.group(3)
    start = m.end() - 1
    depth, j = 0, start
    while True:
        if src[j] == '{': depth += 1
        elif src[j] == '}':
            depth -= 1
            if depth == 0: break
        j += 1
    ret = 'bool' if src[m.start():].startswith('bool8') else 'int'
    out.append('static func %s(%s: int) -> %s:' % (name, arg, ret))
    lines = []
    emit(('block', src[start + 1:j]), 1, lines)
    if ret == 'bool':
        lines = [l.replace('return 0', 'return false') for l in lines]
    out += lines + ['', '']
    count += 1

dst = os.path.join(ROOT, 'addons/nova_rpg/rpg_metatile_behavior.gd')
open(dst, 'w').write('\n'.join(out).rstrip() + '\n')
print(dst, count, 'funciones')
