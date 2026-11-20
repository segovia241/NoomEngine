#!/usr/bin/env python3
"""Toca una música de la DS de pokebw2 (res/sound/sequences/bgm/<nombre>) y la guarda como .ogg con
su punto de bucle.

Lee la secuencia en el formato de texto de pokebw2 (sequence.s) y su banco (banks/<grupo>/wb_*/data.json:
instrumentos «split», con una región por tramo de notas, y «drums», con una región por tecla), y
toca cada nota con su muestra (wave_archives/<grupo>/wb_*/NNN.wav, IMA ADPCM, con su loop_start)
como el reproductor de la DS:
  - pistas abiertas con open_track, cada una con su tiempo; note_wait 0: las notas no esperan
  - call / return / jump (el jump hacia atrás de la pista 0 marca el bucle de la canción)
  - tempo en negras por minuto, 48 pasos por negra
  - volume, expression y fuerza en decibelios al cuadrado (como SNDi_DecibelSquareTable)
  - pan de la pista y de la región; pitch_bend con bend_range; vibrato (mod_depth/speed/range/delay)
  - envolvente ADSR de la DS a 192 Hz, con sus tablas de ataque, caída, sostenido y soltar
Sale la introducción y una vuelta del bucle tocada a continuación de la primera (con las colas de
sus notas), así que el bucle empalma limpio: el .ogg vuelve a `loop_offset` segundos al acabar.

  python3 nds_sseq.py RUTA_DE_POKEBW2 NOMBRE SALIDA.ogg       (imprime loop_offset)
Necesita ffmpeg. Python puro (tarda unos segundos por canción).
"""
import bisect
import json
import math
import os
import re
import struct
import subprocess
import sys
from array import array

OUT_SR = 32000
FRAME = 1.0 / 192.0   # la envolvente y el vibrato de la DS se actualizan a 192 Hz
NOTES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
ATTACK_TABLE = [0x00, 0x01, 0x05, 0x0E, 0x1A, 0x26, 0x33, 0x3F, 0x49, 0x54, 0x5C, 0x64, 0x6D, 0x74, 0x7B, 0x7F,
                0x84, 0x89, 0x8F]
SILENT = -92544   # -72,3 dB en las unidades de la envolvente (1/128 de 0,1 dB)


def key_number(name):
    m = re.fullmatch(r"([A-G])(s|#)?(-?\d)", name)
    return NOTES[m.group(1)] + (1 if m.group(2) else 0) + (int(m.group(3)) + 1) * 12


def db_square(v):
    """SNDi_DecibelSquareTable en 0,1 dB: 20·log10((v/127)²)."""
    if v <= 0:
        return -723
    return max(-723, int(400 * math.log10(v / 127.0)))


def amp(db10):
    return 10 ** (db10 / 200.0)


def attack_rate(a):
    return ATTACK_TABLE[127 - a] if a >= 0x6D else 0xFF - a


def fall_rate(x):
    if x == 127:
        return 0xFFFF
    if x == 126:
        return 0x3C00
    if x < 50:
        return x * 2 + 1
    return 0x1E00 // (126 - x)


# --- Secuencia -------------------------------------------------------------------------------------

def parse_sequence(path):
    cmds, labels = [], {}
    for line in open(path, encoding="utf-8"):
        s = line.split(";")[0].strip()
        if not s:
            continue
        if s.endswith(":"):
            labels[s[:-1]] = len(cmds)
            continue
        parts = s.split(None, 1)
        args = [a.strip() for a in parts[1].split(",")] if len(parts) > 1 else []
        cmds.append((parts[0], args))
    return cmds, labels


class Track:
    def __init__(self, idx, pc, tick):
        self.idx, self.pc, self.tick = idx, pc, tick
        self.stack = []
        self.wait = True
        self.ctl = {"program": [(0, 0)], "volume": [(0, 127)], "expression": [(0, 127)], "pan": [(0, 64)],
                    "pitch_bend": [(0, 0)], "bend_range": [(0, 2)], "mod_depth": [(0, 0)], "mod_speed": [(0, 16)],
                    "mod_range": [(0, 1)], "mod_delay": [(0, 0)], "transpose": [(0, 0)]}
        self.label_ticks = {}


def run_tracks(cmds, labels, max_tick):
    """Ejecuta las pistas hasta max_tick. Devuelve (notas, pistas, tempos, (inicio, fin) del bucle)."""
    tracks = [Track(0, 0, 0)]
    notes, tempos, loop = [], [(0, 120)], None
    i = 0
    label_at = {v: k for k, v in labels.items()}
    while i < len(tracks):
        t = tracks[i]
        i += 1
        guard = 0
        while t.pc < len(cmds) and t.tick < max_tick and guard < 2_000_000:
            guard += 1
            if t.pc in label_at and label_at[t.pc] not in t.label_ticks:
                t.label_ticks[label_at[t.pc]] = t.tick
            op, a = cmds[t.pc]
            t.pc += 1
            if op == "note":
                dur = int(a[2])
                notes.append((t.tick, key_number(a[0]), int(a[1]), dur, t))
                if t.wait:
                    t.tick += dur
            elif op == "rest":
                t.tick += int(a[0])
            elif op == "note_wait":
                t.wait = a[0] not in ("0", "off")
            elif op == "open_track":
                tracks.append(Track(int(a[0]), labels[a[1]], t.tick))
            elif op == "tempo":
                tempos.append((t.tick, int(a[0])))
            elif op in t.ctl:
                t.ctl[op].append((t.tick, int(a[0])))
            elif op == "call":
                t.stack.append(t.pc)
                t.pc = labels[a[0]]
            elif op == "return":
                if not t.stack:
                    break
                t.pc = t.stack.pop()
            elif op == "jump":
                target = labels[a[0]]
                if t.idx == 0 and loop is None and a[0] in t.label_ticks:
                    loop = (t.label_ticks[a[0]], t.tick)
                t.pc = target
            elif op in ("fin", "end"):
                break
    # Por tick y, en el mismo tick, el último que se dio (el tempo de la secuencia sobre el de partida).
    tempos.sort(key=lambda t: t[0])
    return notes, tracks, tempos, loop


def tick_to_sec_fn(tempos):
    tempos = list({t: x for t, x in tempos}.items())   # el último de cada tick
    pts = []   # (tick, segundos, tempo)
    sec, last_tick, last_tempo = 0.0, 0, tempos[0][1]
    for tick, tempo in tempos:
        sec += (tick - last_tick) * 60.0 / (last_tempo * 48)
        pts.append((tick, sec, tempo))
        last_tick, last_tempo = tick, tempo

    def f(tick):
        k = 0
        for j, p in enumerate(pts):
            if p[0] <= tick:
                k = j
            else:
                break
        t0, s0, tp = pts[k]
        return s0 + (tick - t0) * 60.0 / (tp * 48)
    return f


def ctl_at(series, tick):
    """Valor de un control en `tick` (series: lista de (tick, valor) en orden; se indexa la primera vez)."""
    cache = _series_cache.get(id(series))
    if cache is None or cache[0] is not series:
        cache = (series, [t for t, _ in series], [v for _, v in series])
        _series_cache[id(series)] = cache
    i = bisect.bisect_right(cache[1], tick) - 1
    return cache[2][max(i, 0)]


_series_cache = {}


# --- Muestras --------------------------------------------------------------------------------------

_waves = {}


def load_wave(snd, group, archive, idx):
    key = (archive, idx)
    if key in _waves:
        return _waves[key]
    folder = os.path.join(snd, "wave_archives", group, archive)
    path = os.path.join(folder, "%03d.wav" % idx)
    sr = int(subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a:0", "-show_entries", "stream=sample_rate",
                             "-of", "csv=p=0", path], capture_output=True, text=True, check=True).stdout.strip())
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "1", "-"],
                         capture_output=True, check=True).stdout
    data = array("f")
    data.frombytes(raw)
    meta = json.load(open(os.path.join(folder, "data.json"), encoding="utf-8"))["waves"]
    loop_start = meta[idx].get("loop_start") if idx < len(meta) else None
    _waves[key] = (data, sr, loop_start)
    return _waves[key]


def region_for(inst, key):
    if inst is None:
        return None
    if inst["type"] == "split":
        for r in inst["regions"]:
            if key <= key_number(r["up_to"]):
                return r
        return inst["regions"][-1]
    if inst["type"] == "drums":
        k = key - key_number(inst["first_key"])
        keys = inst["keys"]
        return keys[k] if 0 <= k < len(keys) and keys[k] else None
    if inst["type"] in ("wave", "psg"):
        return inst
    return None


PSG_POINTS = 256        # muestras de un periodo de la onda cuadrada del PSG
PSG_DUTY = (0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875)   # SND_PSG_DUTY_*: parte del periodo en alto
PSG_LEVEL = 0.5         # amplitud de la onda (las muestras de WAV van de -1 a 1)
_psg = {}


def psg_wave(duty):
    """Onda cuadrada del PSG con su ciclo de trabajo (duty 0..6): (muestras, frecuencia de muestreo,
    inicio del bucle). La frecuencia de muestreo hace que la nota base (C4) suene a su tono."""
    if duty not in _psg:
        high = int(round(PSG_POINTS * PSG_DUTY[min(max(duty, 0), len(PSG_DUTY) - 1)]))
        data = [PSG_LEVEL if i < high else -PSG_LEVEL for i in range(PSG_POINTS)]
        data.append(data[0])   # el interpolador mira una muestra más allá del final
        _psg[duty] = (data, 261.6256 * PSG_POINTS, 0)
    return _psg[duty]


# --- Mezcla ----------------------------------------------------------------------------------------

def _split_id(ident):
    """BANK_MUS_WB_T_01 / WAVE_SE_WB_EXP -> ("mus", "wb_t_01") / ("se", "wb_exp")."""
    parts = ident.split("_", 2)
    return parts[1].lower(), parts[2].lower()


def render(snd, name, out, group="bgm", one_shot=False):
    """Toca la secuencia `group/name` a `out` (.ogg). Música: introducción + una vuelta del bucle,
    devuelve dónde empieza el bucle (s). `one_shot` (efectos SE y fanfarrias ME, sin bucle): entera,
    hasta que se apaga la última nota; devuelve None."""
    seq_dir = os.path.join(snd, "sequences", group, name)
    data = json.load(open(os.path.join(seq_dir, "data.json"), encoding="utf-8"))
    bank_group, bank_name = _split_id(data["bank"])   # BANK_MUS_WB_T_01 -> mus, wb_t_01
    bank = json.load(open(os.path.join(snd, "banks", bank_group, bank_name, "data.json"), encoding="utf-8"))
    # Un instrumento puede servir a varios programas ("program": [61, 63, ...]); las entradas sin
    # programa son restos sin uso ("unused").
    insts = {}
    for i in bank["instruments"]:
        if "program" not in i:
            continue
        for program in (i["program"] if isinstance(i["program"], list) else [i["program"]]):
            insts[program] = i
    seq_file = os.path.join(seq_dir, "sequence.s")
    if not os.path.exists(seq_file) and data.get("file"):
        # Alias: la secuencia es la de otra (SEQ_BGM_VS_ELITE_PLASMA toca SEQ_BGM_VS_NEO_PLASMA).
        seq_file = os.path.join(snd, "sequences", group, _split_id(data["file"])[1], "sequence.s")
    cmds, labels = parse_sequence(seq_file)
    notes, tracks, tempos, loop = run_tracks(cmds, labels, 48 * 4 * 400)
    if loop is None and not one_shot:
        raise SystemExit("%s: sin bucle" % name)
    if not one_shot:
        loop_len = loop[1] - loop[0]
        notes, tracks, tempos, _ = run_tracks(cmds, labels, loop[1] + loop_len + 1)
    to_sec = tick_to_sec_fn(tempos)
    seq_amp = amp(db_square(data.get("volume", 127)))
    if one_shot:
        end_sec = max([to_sec(t + d) for (t, _k, _v, d, _tr) in notes] or [0.0]) + 3.0
    else:
        end_sec = to_sec(loop[1] + loop_len) + 3.0
    n_out = int(end_sec * OUT_SR) + 1
    left = array("f", bytes(4 * n_out))
    right = array("f", bytes(4 * n_out))
    frame_len = OUT_SR * FRAME
    for (tick, key, vel, dur, tr) in notes:
        prog = ctl_at(tr.ctl["program"], tick)
        reg = region_for(insts.get(prog), key + ctl_at(tr.ctl["transpose"], tick))
        if reg is None or reg.get("type") not in ("wave", "psg"):
            continue
        if reg["type"] == "psg":
            wave, sr, loop_start = psg_wave(int(reg.get("duty", 3)))
        else:
            wave_group, wave_archive = _split_id(reg["wave_archive"])
            wave, sr, loop_start = load_wave(snd, wave_group, wave_archive, reg["wave"])
        start = to_sec(tick)
        off_sec = to_sec(tick + dur) - start
        base = key + ctl_at(tr.ctl["transpose"], tick) - key_number(reg["base_key"])
        att, dec, rel = attack_rate(reg["attack"]), fall_rate(reg["decay"]), fall_rate(reg["release"])
        sus = db_square(reg["sustain"]) * 128
        vel_amp = amp(db_square(vel)) * seq_amp
        level = SILENT if att else 0
        phase = 0 if att else 1   # 0 ataque, 1 caída, 2 sostenido, 3 soltar
        pos = 0.0
        n = len(wave)
        lfo = 0.0
        frame_i = 0
        out_pos = int(start * OUT_SR)
        acc = 0.0
        while True:
            t_note = frame_i * FRAME
            if phase < 3 and t_note >= off_sec:
                phase = 3
            # Envolvente (un paso por fotograma de 192 Hz)
            if phase == 0:
                level = (att * level) >> 8
                if level >= -1:
                    level, phase = 0, 1
            elif phase == 1:
                level -= dec
                if level <= sus:
                    level, phase = sus, 2
            elif phase == 3:
                level -= rel
                if level <= SILENT:
                    break
            tk = tick + t_note * 48 * ctl_at(tempos, tick) / 60.0
            g = vel_amp * amp(level / 128.0) * amp(db_square(ctl_at(tr.ctl["volume"], tk))) * \
                amp(db_square(ctl_at(tr.ctl["expression"], tk)))
            pan = max(-1.0, min(1.0, (ctl_at(tr.ctl["pan"], tk) - 64 + reg.get("pan", 64) - 64) / 64.0))
            gl, gr = g * math.cos((pan + 1) * math.pi / 4), g * math.sin((pan + 1) * math.pi / 4)
            semis = base + ctl_at(tr.ctl["pitch_bend"], tk) * ctl_at(tr.ctl["bend_range"], tk) / 128.0
            depth = ctl_at(tr.ctl["mod_depth"], tk)
            if depth and frame_i >= ctl_at(tr.ctl["mod_delay"], tick):
                lfo += ctl_at(tr.ctl["mod_speed"], tk) * 0.375 * FRAME * 2 * math.pi
                semis += math.sin(lfo) * depth / 127.0 * ctl_at(tr.ctl["mod_range"], tk) * 0.5
            step = 2 ** (semis / 12.0) * sr / OUT_SR
            acc += frame_len
            count = int(acc)
            acc -= count
            if out_pos + count >= n_out:
                break
            if g > 1e-5:
                for k in range(count):
                    ip = int(pos)
                    if ip >= n - 1:
                        if loop_start is None or loop_start >= n - 1:
                            phase = 4
                            break
                        pos = loop_start + (pos - loop_start) % (n - 1 - loop_start)
                        ip = int(pos)
                    fr = pos - ip
                    s = wave[ip] + (wave[ip + 1] - wave[ip]) * fr
                    left[out_pos + k] += s * gl
                    right[out_pos + k] += s * gr
                    pos += step
            else:
                pos += step * count
                if pos >= n - 1 and (loop_start is None or loop_start >= n - 1):
                    phase = 4
            if phase == 4:
                break
            out_pos += count
            frame_i += 1
            if t_note > off_sec + 8.0:
                break
    if one_shot:
        # Entera, sin el silencio del final.
        last = n_out - 1
        while last > 0 and abs(left[last]) < 1e-4 and abs(right[last]) < 1e-4:
            last -= 1
        idx = list(range(0, last + 1))
    else:
        # Introducción + la segunda vuelta del bucle (que ya lleva las colas de la primera)
        intro_end = int(to_sec(loop[0]) * OUT_SR)
        body_start = int(to_sec(loop[1]) * OUT_SR)
        body_end = int(to_sec(loop[1] + loop_len) * OUT_SR)
        idx = list(range(0, intro_end)) + list(range(body_start, min(body_end, n_out)))
    peak = max(max(abs(left[i]) for i in idx), max(abs(right[i]) for i in idx), 1e-6)
    gain = 0.89 / peak
    pcm = bytearray()
    for i in idx:
        pcm += struct.pack("<hh", int(max(-1.0, min(1.0, left[i] * gain)) * 32767),
                           int(max(-1.0, min(1.0, right[i] * gain)) * 32767))
    os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-f", "s16le", "-ar", str(OUT_SR), "-ac", "2", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "5", out], input=bytes(pcm), check=True)
    if one_shot:
        print("%-14s <- SEQ_%s_%s: %.2f s (%d notas)" % (os.path.basename(out), group.upper(), name.upper(),
                                                       len(idx) / OUT_SR, len(notes)))
        return None
    loop_offset = intro_end / OUT_SR
    print("%-14s <- SEQ_%s: %.1f s (bucle desde %.2f s, %d notas)" % (os.path.basename(out), name.upper(),
                                                                         len(idx) / OUT_SR, loop_offset, len(notes)))
    return loop_offset


if __name__ == "__main__":
    print(render(os.path.join(sys.argv[1], "res", "sound"), sys.argv[2], sys.argv[3]))
