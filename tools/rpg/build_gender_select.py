#!/usr/bin/env python3
"""Gráficos, animación y sonidos de la elección de chico o chica de la presentación de B2W2 (pokebw2).

En Black 2 / White 2 la elección no es un menú: es un modelo 3D (src/ov294/intro_g3d.c) con los dos
personajes en dos cuadros planos y, detrás de cada uno, una banda de cuadros con borde. La cámara es
ortográfica (IntroG3d_Create: x de -8 a 8, y de -6 a 6, 16 píxeles por unidad), así que el modelo
se ve como 2D: aquí se hornea cada pieza a un PNG y sus animaciones a una tabla por fotograma, y la
escena de Godot (scripts/system/gender_select/gender_select.gd) las mueve igual que el juego.

Origen (res/graphics/intro, archivo ARCID_INTRO; Black 2 usa 22/12/13/16/17/18, White 2
23/14/15/19/20/21: sResources de intro_g3d.c):
  22|23/model.glb         el modelo (exportado con apicula): huesos bg_boy, bg_girl, swan_boy1,
                          swan_girl1; mallas en espacio de mundo con su piel (inverseBindMatrices)
  22|23/int_swan_m.2.png  el chico iluminado (elegido) y .1 apagado (el otro); igual la chica (_f)
  22|23/int_bg?1?.N.png   la tesela de cuadros de la banda (.1 iluminada, .2 apagada)
  22|23/int_bg?2?.N.png   el color del borde de la banda (.1 / .2)
  12|14.nsbca, 13|15.nsbma  la animación de apertura (IntroG3d_Open: 41 fotogramas, SEQ_SE_OPEN2)
  16|19.nsbca  huesos de la elección (121 fotogramas: 60 los dos, 50 el chico delante, 70 la
               chica delante, 0 el chico solo en el centro, 120 la chica sola; IntroG3d_SetMode)
  17|20.nsbma  transparencia de cada personaje (el que no se elige se desvanece)
  18|21.nsbtp  qué textura (iluminada o apagada) lleva cada material en cada fotograma
  04.nscr + 00.png + 02.pal (Black 2) / 01.pal (White 2)  el fondo de la pantalla de arriba (BG 3,
               IntroCmd_LoadGraphics: BG_PALETTE_FILE 2 en Black 2, 1 en White 2)

Destino (_templates/project_base/):
  graphics/ui/gender_select/boy.png, boy_dim.png, girl.png, girl_dim.png   128×256, centrados
  graphics/ui/gender_select/band_boy_b2.png, band_boy_dim_b2.png, band_girl_b2.png,
                            band_girl_dim_b2.png (y _w2)  las bandas pintadas con sus teselas,
                            el degradado de sus vértices y su transparencia (alpha del material)
  graphics/ui/gender_select/background_b2.png, background_w2.png   el fondo a 320×180
  data/intro/gender_select_b2.json, gender_select_w2.json   las animaciones, por fotograma:
      {"px_per_unit": 16, "bands": {"band_boy": {"origin": [x, y]}, ...},
       "open"|"choose": {"frames": N, "nodes": {"band_boy"|"band_girl"|"boy"|"girl":
           {"x": [...], "y": [...], "sx": [...], "sy": [...], "alpha": [...], "lit": [...]}}}}
      x, y en píxeles desde el centro de la pantalla de la DS (y hacia abajo); alpha de 0 a 1;
      lit = textura iluminada (la que el modelo lleva por defecto) o apagada.
  audio/sfx/ui/intro_open.ogg    SEQ_SE_OPEN2 (se abre la elección, IntroG3d_Open)
  audio/sfx/ui/intro_decide.ogg  SEQ_SE_DECIDE2 (A sobre un personaje, IntroCmd_ChooseGender)
  (mover el cursor es SEQ_SE_SELECT1, que ya es audio/sfx/ui/select.ogg de build_start_menu_assets.py)

Necesita ffmpeg (sonidos). Uso: python3 tools/rpg/build_gender_select.py [ruta de pokebw2]
"""
import json
import math
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "battle"))
from nitro_bca import read_bca, _dict  # noqa: E402
from nitro_screen import render  # noqa: E402
from png_rgba import read_png_rgba, write_png_rgba  # noqa: E402
from nds_sequence import render as render_sequence  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
BW2 = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
SRC = os.path.join(BW2, "res", "graphics", "intro")
SND = os.path.join(BW2, "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")
OUT_GFX = os.path.join(BASE, "graphics", "ui", "gender_select")
OUT_DATA = os.path.join(BASE, "data", "intro")
OUT_SOUND = os.path.join(BASE, "audio", "sfx", "ui")

PX = 16          # píxeles por unidad (cámara ortográfica de 16×12 unidades en 256×192)
W, H = 320, 180  # pantalla del juego a tamaño nativo

# Versión -> (carpeta del modelo, apertura huesos, apertura material, elección huesos, material,
# patrón de texturas, paleta del fondo). intro_g3d.c (sResources) e intro_cmd.c (BG_PALETTE_FILE).
VERSIONS = {
    "b2": ("22", "12", "13", "16", "17", "18", "02"),
    "w2": ("23", "14", "15", "19", "20", "21", "01"),
}
# Huesos del modelo -> nombre del nodo en Godot.
JOINTS = {"bg_boy": "band_boy", "bg_girl": "band_girl", "swan_boy1": "boy", "swan_girl1": "girl"}


# --- glTF ----------------------------------------------------------------------------------------

def read_glb(path):
    d = open(path, "rb").read()
    n = struct.unpack("<I", d[12:16])[0]
    j = json.loads(d[20:20 + n])
    blob = d[20 + n + 8:]

    def acc(i):
        a = j["accessors"][i]
        bv = j["bufferViews"][a["bufferView"]]
        k = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[a["type"]]
        fmt = {5126: "f", 5123: "H", 5121: "B", 5125: "I"}[a["componentType"]]
        size = struct.calcsize(fmt)
        off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        stride = bv.get("byteStride", k * size)
        return [struct.unpack_from("<" + fmt * k, blob, off + i2 * stride) for i2 in range(a["count"])]
    return j, acc


def mat_apply(m, p):
    """Matriz 4×4 de glTF (por columnas) por un punto."""
    x, y, z = p
    return (m[0] * x + m[4] * y + m[8] * z + m[12],
            m[1] * x + m[5] * y + m[9] * z + m[13])


def model_parts(folder):
    """Por hueso: triángulos en su espacio local [(pos, uv, color)×3] con su material."""
    j, acc = read_glb(os.path.join(SRC, folder, "model.glb"))
    skin = j["skins"][0]
    ibm = acc(skin["inverseBindMatrices"])
    joint_names = [j["nodes"][n]["name"] for n in skin["joints"]]
    prim0 = j["meshes"][0]["primitives"][0]["attributes"]
    pos, uv, col, jn = acc(prim0["POSITION"]), acc(prim0["TEXCOORD_0"]), acc(prim0["COLOR_0"]), acc(prim0["JOINTS_0"])
    parts = {}
    for prim in j["meshes"][0]["primitives"]:
        mat = j["materials"][prim["material"]]
        idx = [i[0] for i in acc(prim["indices"])]
        tris = []
        for t in range(0, len(idx), 3):
            tri = []
            for v in idx[t:t + 3]:
                joint = jn[v][0]
                local = mat_apply(ibm[joint], pos[v])
                c = col[v]
                scale = 65535.0 if max(c[:3]) > 255 else 255.0
                tri.append(((local[0], local[1]), uv[v], tuple(x / scale for x in c[:3])))
            tris.append(tri)
        image = j["images"][j["textures"][mat["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"]]["uri"]
        alpha = mat["pbrMetallicRoughness"].get("baseColorFactor", [1, 1, 1, 1])[3]
        parts[mat["name"]] = {"joint": joint_names[jn[idx[0]][0]], "tris": tris, "image": image,
                              "alpha": alpha if mat.get("alphaMode") == "BLEND" else 1.0}
    return parts


# --- Animaciones de material (BMA0: transparencia) y de patrón de texturas (BTP0) ------------------

def read_bma_alpha(path):
    """{material: [alfa 0..31 por fotograma]} de la primera animación de un .nsbma."""
    b = open(path, "rb").read()
    assert b[:4] == b"BMA0"
    blk = struct.unpack_from("<I", b, 0x10)[0]
    _, rel = _dict(b, blk + 8)[0]
    a = blk + rel
    frames = struct.unpack_from("<H", b, a + 4)[0]
    out = {}
    # Cada material: 5 pistas de 32 bits (difuso, ambiente, especular, emisión, alfa). Con el bit
    # 29 la pista es constante (valor en los bits bajos); si no, los 16 bits bajos son el
    # desplazamiento (desde el principio de la animación) de un byte por fotograma.
    off = a + 8
    count = b[off + 1]
    entry_off = struct.unpack_from("<H", b, off + 6)[0]
    unit, size = struct.unpack_from("<HH", b, off + entry_off)
    names = [n for n, _ in _dict(b, off)]
    for i in range(count):
        e = off + entry_off + 4 + i * unit
        info = struct.unpack_from("<I", b, e + 16)[0]
        if info & (1 << 29):
            out[names[i]] = [info & 0x1F] * frames
        else:
            start = a + (info & 0xFFFF)
            out[names[i]] = list(b[start:start + frames])
    return frames, out


def read_btp(path):
    """(fotogramas, {material: [(fotograma, textura)]}) de la primera animación de un .nsbtp."""
    b = open(path, "rb").read()
    assert b[:4] == b"BTP0"
    blk = struct.unpack_from("<I", b, 0x10)[0]
    _, rel = _dict(b, blk + 8)[0]
    a = blk + rel
    frames, ntex, _npal, tex_names = struct.unpack_from("<HBBH", b, a + 4)
    textures = [b[a + tex_names + i * 16: a + tex_names + i * 16 + 16].split(b"\0")[0].decode() for i in range(ntex)]
    off = a + 12
    count = b[off + 1]
    entry_off = struct.unpack_from("<H", b, off + 6)[0]
    unit, _size = struct.unpack_from("<HH", b, off + entry_off)
    names = [n for n, _ in _dict(b, off)]
    out = {}
    for i in range(count):
        e = off + entry_off + 4 + i * unit
        nkeys = struct.unpack_from("<H", b, e)[0]
        keys_off = struct.unpack_from("<H", b, e + 6)[0]
        keys = []
        for k in range(nkeys):
            f, tex, _pal = struct.unpack_from("<HBB", b, a + keys_off + k * 4)
            keys.append((f, textures[tex]))
        out[names[i]] = keys
    return frames, out


def texture_at(keys, frame):
    tex = keys[0][1]
    for f, t in keys:
        if frame >= f:
            tex = t
    return tex


# --- Pintar las bandas ----------------------------------------------------------------------------

def rasterize(parts, names, swap, folder):
    """Pinta los triángulos de los materiales `names` (en espacio del hueso) a un PNG RGBA. `swap`
    cambia la textura .1 por la .2 (apagada). Devuelve (filas, origen en píxeles del (0, 0) local)."""
    tris = []
    for n in names:
        p = parts[n]
        img_name = p["image"]
        if swap:
            img_name = img_name.replace(".1.png", ".TMP").replace(".2.png", ".1.png").replace(".TMP", ".2.png")
        w, h, tex = read_png_rgba(os.path.join(SRC, folder, img_name))
        for t in p["tris"]:
            tris.append((t, tex, w, h, p["alpha"]))
    xs = [v[0][0] * PX for t in tris for v in t[0]]
    ys = [-v[0][1] * PX for t in tris for v in t[0]]
    x0, y0 = math.floor(min(xs)), math.floor(min(ys))
    x1, y1 = math.ceil(max(xs)), math.ceil(max(ys))
    rows = [[(0, 0, 0, 0)] * (x1 - x0) for _ in range(y1 - y0)]
    for (tri, tex, tw, th, alpha) in tris:
        (pa, ua, ca), (pb, ub, cb), (pc, uc, cc) = tri
        ax, ay = pa[0] * PX - x0, -pa[1] * PX - y0
        bx, by = pb[0] * PX - x0, -pb[1] * PX - y0
        cx, cy = pc[0] * PX - x0, -pc[1] * PX - y0
        den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(den) < 1e-9:
            continue
        for py in range(max(0, math.floor(min(ay, by, cy))), min(y1 - y0, math.ceil(max(ay, by, cy)))):
            for px in range(max(0, math.floor(min(ax, bx, cx))), min(x1 - x0, math.ceil(max(ax, bx, cx)))):
                sx, sy = px + 0.5, py + 0.5
                l1 = ((by - cy) * (sx - cx) + (cx - bx) * (sy - cy)) / den
                l2 = ((cy - ay) * (sx - cx) + (ax - cx) * (sy - cy)) / den
                l3 = 1 - l1 - l2
                if l1 < -1e-6 or l2 < -1e-6 or l3 < -1e-6:
                    continue
                u = l1 * ua[0] + l2 * ub[0] + l3 * uc[0]
                v = l1 * ua[1] + l2 * ub[1] + l3 * uc[1]
                c = [l1 * ca[k] + l2 * cb[k] + l3 * cc[k] for k in range(3)]
                t = tex[int(math.floor(v * th)) % th][int(math.floor(u * tw)) % tw]
                rows[py][px] = (round(t[0] * c[0]), round(t[1] * c[1]), round(t[2] * c[2]), round(255 * alpha))
    return rows, [-x0, -y0]


def save(path, rows):
    write_png_rgba(path, len(rows[0]), len(rows), rows)


def copy_png(src, dst):
    w, h, rows = read_png_rgba(src)
    write_png_rgba(dst, w, h, rows)


# --- Tablas de animación --------------------------------------------------------------------------

def joint_tracks(bca_path, joint_names, bind):
    """{nodo: {x, y, sx, sy}} por fotograma, en píxeles (y hacia abajo)."""
    anim = read_bca(bca_path)[0]
    out = {}
    for i, jname in enumerate(joint_names):
        if jname not in JOINTS:
            continue
        jt = anim["joints"][i]
        n = anim["frames"]
        t = jt["t"] or [bind[jname]] * n
        s = jt["s"] or [[1.0, 1.0, 1.0]] * n
        out[JOINTS[jname]] = {
            "x": [round(v[0] * PX, 3) for v in t], "y": [round(-v[1] * PX, 3) for v in t],
            "sx": [round(v[0], 4) for v in s], "sy": [round(v[1], 4) for v in s],
        }
    return anim["frames"], out


def build_version(ver):
    folder, open_bca, open_bma, ch_bca, ch_bma, ch_btp, bg_pal = VERSIONS[ver]
    j, _acc = read_glb(os.path.join(SRC, folder, "model.glb"))
    joint_names = [j["nodes"][n]["name"] for n in j["skins"][0]["joints"]]
    bind = {n["name"]: n.get("translation", [0, 0, 0]) for n in j["nodes"]}
    parts = model_parts(folder)
    # Materiales por papel (los nombres cambian de versión: int_bgb1m_1 / int_bgw1m_1).
    role = {}
    for name in parts:
        key = name.replace("int_", "")
        if key.startswith("swan_m"):
            role["boy"] = name
        elif key.startswith("swan_f"):
            role["girl"] = name
        elif key[3] == "1":
            role["band_%s_fill" % ("boy" if key[4] == "m" else "girl")] = name
        else:
            role["band_%s_edge" % ("boy" if key[4] == "m" else "girl")] = name

    # Bandas: iluminada (texturas por defecto del modelo) y apagada (.2).
    bands = {}
    for who in ("boy", "girl"):
        names = [role["band_%s_fill" % who], role["band_%s_edge" % who]]
        for dim in (False, True):
            rows, origin = rasterize(parts, names, dim, folder)
            save(os.path.join(OUT_GFX, "band_%s%s_%s.png" % (who, "_dim" if dim else "", ver)), rows)
        bands["band_" + who] = {"origin": origin}

    # Personajes: el cuadro local mide 8×16 unidades = la textura de 128×256, centrada en el hueso.
    for who in ("boy", "girl"):
        pts = [v[0] for t in parts[role[who]]["tris"] for v in t]
        wdt = (max(p[0] for p in pts) - min(p[0] for p in pts)) * PX
        hgt = (max(p[1] for p in pts) - min(p[1] for p in pts)) * PX
        assert abs(wdt - 128) < 1 and abs(hgt - 256) < 1, (who, wdt, hgt)
        assert abs(sum(p[0] for p in pts) / len(pts)) < 0.01 and abs(sum(p[1] for p in pts) / len(pts)) < 0.01

    data = {"version": ver, "px_per_unit": PX, "screen": [256, 192], "bands": bands}
    for key, bca, bma, btp in (("open", open_bca, open_bma, None), ("choose", ch_bca, ch_bma, ch_btp)):
        frames, nodes = joint_tracks(os.path.join(SRC, bca + ".nsbca"), joint_names, bind)
        _f, alpha = read_bma_alpha(os.path.join(SRC, bma + ".nsbma"))
        pattern = read_btp(os.path.join(SRC, btp + ".nsbtp"))[1] if btp else {}
        for node, tr in nodes.items():
            mat = role[node] if node in ("boy", "girl") else role[node + "_fill"]
            a = alpha.get(mat)
            tr["alpha"] = [round(v / 31.0, 4) for v in a] if a else [round(parts[mat]["alpha"] and 1.0, 4)] * frames
            default_tex = parts[mat]["image"].replace(".png", "")
            if mat in pattern:
                tr["lit"] = [texture_at(pattern[mat], f) == default_tex for f in range(frames)]
            else:
                tr["lit"] = [True] * frames
        data[key] = {"frames": frames, "nodes": nodes}
    with open(os.path.join(OUT_DATA, "gender_select_%s.json" % ver), "w") as f:
        json.dump(data, f, separators=(",", ":"))

    # Fondo de la pantalla de arriba (BG 3): 256×192 -> 320×180 (se alarga a la derecha con su
    # última columna y se recorta abajo: la escena alinea el borde de arriba de la DS).
    _, _, bg = render(os.path.join(SRC, "04.nscr"), os.path.join(SRC, "00.png"), os.path.join(SRC, bg_pal + ".pal"),
                      opaque_index0=True)
    bg = [row[:256] for row in bg[:H]]
    bg = [row + [row[255 - 7 + (x % 8)] for x in range(W - 256)] for row in bg]
    save(os.path.join(OUT_GFX, "background_%s.png" % ver), bg)
    return data


def main():
    os.makedirs(OUT_GFX, exist_ok=True)
    os.makedirs(OUT_DATA, exist_ok=True)
    os.makedirs(OUT_SOUND, exist_ok=True)
    # Los personajes son iguales en las dos versiones (22 y 23).
    for who, letter in (("boy", "m"), ("girl", "f")):
        copy_png(os.path.join(SRC, "22", "int_swan_%s.2.png" % letter), os.path.join(OUT_GFX, who + ".png"))
        copy_png(os.path.join(SRC, "22", "int_swan_%s.1.png" % letter), os.path.join(OUT_GFX, who + "_dim.png"))
    for ver in VERSIONS:
        d = build_version(ver)
        print(ver, "apertura", d["open"]["frames"], "fotogramas; elección", d["choose"]["frames"])
    render_sequence(SND, "open2", os.path.join(OUT_SOUND, "intro_open.ogg"))
    render_sequence(SND, "decide2", os.path.join(OUT_SOUND, "intro_decide.ogg"))
    print("Elección de chico o chica:", sorted(os.listdir(OUT_GFX)))


if __name__ == "__main__":
    main()
