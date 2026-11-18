#!/usr/bin/env python3
"""Sonidos de los climas de Black 2 / White 2 (pokebw2) para la plantilla de Nova.

En pokebw2 (src/ov076/weather_rain.c) solo suenan los climas de lluvia; nieve, arena y niebla no
tienen sonido (pokeemerald tampoco: solo lluvia, chaparrón y truenos). Cada sonido es una secuencia
(res/sound/sequences/se/fld_NN) que toca una muestra (res/sound/wave_archives/se/...) grabada en
C4 a otra nota; aquí se convierte la muestra (IMA ADPCM, que Godot no importa) a .ogg con esa nota:
  rain.ogg        SEQ_SE_FLD_31  lluvia (muestra wb_fld_rain, nota G4, en bucle)
  rain_heavy.ogg  SEQ_SE_FLD_32  lluvia fuerte de la tormenta (wb_fld_rain_small, G4, en bucle)
  thunder.ogg     SEQ_SE_FLD_33  trueno (wb_fld_thunder1, E4)
  thunder_far.ogg                trueno lejano (wb_fld_thunder2, G#3)
  gust.ogg        SEQ_SE_FLD_99  ráfaga de viento de la lluvia con ráfagas (wb_fld_toppu02, A3)
Salida: _templates/project_base/audio/sfx/weather/. Necesita ffmpeg.

Uso: python3 tools/rpg/build_weather_sounds.py [ruta de pokebw2]
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
WAVES = os.path.join(SRC, "res", "sound", "wave_archives", "se")
OUT = os.path.join(ROOT, "_templates", "project_base", "audio", "sfx", "weather")
# Bucles (se repiten para tener ~4 s y que el .ogg empalme limpio): salida -> (muestra, semitonos, veces, volumen)
LOOPS = {
    "rain": ("wb_fld_rain", 7, 14, 0.9),
    "rain_heavy": ("wb_fld_rain_small", 7, 10, 0.9),
}
# Una vez: salida -> (muestra, semitonos, volumen)
ONESHOTS = {
    "thunder_far": ("wb_fld_thunder2", -4, 0.8),
    "gust": ("wb_fld_toppu02", -3, 0.8),
}


def rate(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a:0", "-show_entries", "stream=sample_rate",
                          "-of", "csv=p=0", path], capture_output=True, text=True).stdout.strip()
    return int(out)


def pitch(sr, semis):
    return "asetrate=%d,aresample=44100" % int(sr * 2 ** (semis / 12.0))


def ffmpeg(args):
    subprocess.run(["ffmpeg", "-y", "-v", "error"] + args, check=True)


def main():
    os.makedirs(OUT, exist_ok=True)
    out = lambda n: os.path.join(OUT, n + ".ogg")
    enc = ["-c:a", "libvorbis", "-q:a", "5"]
    for name, (wave, semis, times, vol) in LOOPS.items():
        src = os.path.join(WAVES, wave, "000.wav")
        ffmpeg(["-stream_loop", str(times), "-i", src, "-af", pitch(rate(src), semis) + ",volume=%.2f" % vol] + enc + [out(name)])
        print("%-12s <- %s (%+d semitonos, en bucle)" % (name, wave, semis))
    for name, (wave, semis, vol) in ONESHOTS.items():
        src = os.path.join(WAVES, wave, "000.wav")
        ffmpeg(["-i", src, "-af", pitch(rate(src), semis) + ",volume=%.2f" % vol] + enc + [out(name)])
        print("%-12s <- %s (%+d semitonos)" % (name, wave, semis))
    # Trueno (SEQ_SE_FLD_33): golpe en E4 y retumbo en G#3 que repite la cola de la muestra (desde su
    # loop_start, 7256) ~1,3 s y se apaga.
    src = os.path.join(WAVES, "wb_fld_thunder1", "000.wav")
    sr = rate(src)
    filt = ("[0:a]%s,volume=1.0[a];"
            "[0:a]atrim=start_sample=7256,asetpts=N/SR/TB,aloop=loop=12:size=4000,%s,atrim=0:1.3,"
            "afade=t=out:st=0.5:d=0.8,volume=0.9[b];[a][b]concat=n=2:v=0:a=1[o]") % (pitch(sr, 4), pitch(sr, -4))
    ffmpeg(["-i", src, "-filter_complex", filt, "-map", "[o]"] + enc + [out("thunder")])
    print("thunder      <- wb_fld_thunder1 (E4 + retumbo en G#3)")


if __name__ == "__main__":
    main()
