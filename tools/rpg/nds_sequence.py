#!/usr/bin/env python3
"""Toca un efecto de sonido de la DS de pokebw2 (res/sound) y lo guarda como .ogg.

Un efecto es una secuencia (sequences/se/<nombre>/sequence.s, en el formato de pokebw2) que toca
la muestra de su banco (banks/se/wb_<...>/data.json -> wave_archives/se/wb_<...>/000.wav, grabada
en su base_key) a la nota, fuerza y duración de cada nota. Se leen todas las pistas (track_NN:),
cada una con su tiempo; con note_wait 0 las notas no esperan y solo `rest` avanza. Tempo en
negras por minuto, 48 pasos por negra. Si la secuencia es un alias (su data.json dice otro
"file", p. ej. SEQ_SE_DECIDE6 -> SEQ_SE_DECIDE2), se lee la del otro con su propio banco.

  python3 nds_sequence.py RUTA_DE_POKEBW2 NOMBRE SALIDA.ogg     (p. ej. pokebw2 shooter shooter.ogg)
Necesita ffmpeg.
"""
import json
import os
import re
import subprocess
import sys

NOTES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
RELEASE = 0.04   # cola tras soltar la nota


def semitones(note, base="C4"):
    def n(s):
        m = re.fullmatch(r"([A-G])(s|#)?(-?\d)", s)
        return NOTES[m.group(1)] + (1 if m.group(2) else 0) + int(m.group(3)) * 12
    return n(note) - n(base)


def _data(snd, name):
    return json.load(open(os.path.join(snd, "sequences", "se", name, "data.json"), encoding="utf-8"))


def read_sequence(snd, name):
    """(notas, volumen 0..1, carpeta de la muestra, base_key). Cada nota: (segundo, nota, fuerza 0..1, duración)."""
    data = _data(snd, name)
    seq_name = name
    alias = data.get("file", "")
    if alias.startswith("SEQ_SE_") and alias != "SEQ_SE_DUMMY" and alias[7:].lower() != name:
        seq_name = alias[7:].lower()
    bank = data["bank"][len("BANK_SE_"):].lower()   # BANK_SE_WB_DECIDE2 -> wb_decide2
    bank_data = json.load(open(os.path.join(snd, "banks", "se", bank, "data.json"), encoding="utf-8"))
    inst = bank_data["instruments"][0]
    wave_dir = inst["wave_archive"][len("WAVE_SE_"):].lower()
    notes, t, tempo = [], 0.0, 120
    for line in open(os.path.join(snd, "sequences", "se", seq_name, "sequence.s"), encoding="utf-8"):
        s = line.strip()
        if re.fullmatch(r"track_\d+:", s):
            t = 0.0
            continue
        parts = s.replace(",", " ").split()
        if not parts:
            continue
        tick = 60.0 / (tempo * 48)
        if parts[0] == "tempo":
            tempo = int(parts[1])
        elif parts[0] == "note":
            notes.append((t, parts[1], int(parts[2]) / 127.0, int(parts[3]) * tick))
        elif parts[0] == "rest":
            t += int(parts[1]) * tick
    return notes, data.get("volume", 127) / 127.0, wave_dir, inst.get("base_key", "C4")


def sample_rate(src):
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a:0", "-show_entries", "stream=sample_rate",
                          "-of", "csv=p=0", src], capture_output=True, text=True, check=True).stdout
    return int(out.strip())


def render(snd, name, out, quality=6):
    notes, volume, wave_dir, base = read_sequence(snd, name)
    src = os.path.join(snd, "wave_archives", "se", wave_dir, "000.wav")
    sr = sample_rate(src)
    parts, labels = [], []
    for i, (start, note, vel, dur) in enumerate(notes):
        gain = volume * vel * vel   # la fuerza de la DS va en decibelios: más o menos al cuadrado
        ms = int(start * 1000)
        rate = int(sr * 2 ** (semitones(note, base) / 12.0))
        parts.append("[0:a]asetrate=%d,aresample=44100,atrim=0:%.4f,afade=t=out:st=%.4f:d=%.4f,volume=%.3f,"
                     "adelay=%d|%d[n%d]" % (rate, dur + RELEASE, dur, RELEASE, gain, ms, ms, i))
        labels.append("[n%d]" % i)
    filt = ";".join(parts) + ";%samix=inputs=%d:normalize=0[o]" % ("".join(labels), len(labels))
    os.makedirs(os.path.dirname(out), exist_ok=True)
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", src, "-filter_complex", filt, "-map", "[o]",
                    "-c:a", "libvorbis", "-q:a", str(quality), out], check=True)
    print("%-18s <- SEQ_SE_%s (%d notas, %s)" % (os.path.basename(out), name.upper(), len(notes), wave_dir))


if __name__ == "__main__":
    render(os.path.join(sys.argv[1], "res", "sound"), sys.argv[2], sys.argv[3])
