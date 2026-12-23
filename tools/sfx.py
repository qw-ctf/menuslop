"""The menu's sound cues, synthesized: 22050 Hz mono 16-bit WAV.

python sfx.py <game dir>
"""
import math
import os
import sys
import wave

import numpy as np

GAME = sys.argv[1]
OUT = os.path.join(GAME, "sound", "neo")
os.makedirs(OUT, exist_ok=True)
SR = 22050
rng = np.random.default_rng(7)


def env(n, attack, decay):
    t = np.arange(n) / SR
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    return a * np.exp(-np.maximum(t - attack, 0) / decay)


def tone(f0, f1, dur, decay, level):
    n = int(SR * dur)
    t = np.arange(n) / SR
    f = f0 + (f1 - f0) * t / dur
    ph = 2 * math.pi * np.cumsum(f) / SR
    s = np.sin(ph) + 0.25 * np.sin(2 * ph)
    return s * env(n, 0.003, decay) * level


def write(name, s):
    s = np.concatenate([s, np.zeros(int(SR * 0.02))])
    pcm = np.clip(s * 32767, -32767, 32767).astype(np.int16)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())


def noise(dur, decay, level, lp):
    n = int(SR * dur)
    x = rng.normal(0, 1, n)
    y = np.zeros(n)
    a = math.exp(-2 * math.pi * lp / SR)
    for i in range(1, n):
        y[i] = (1 - a) * x[i] + a * y[i - 1]
    return y / (np.abs(y).max() + 1e-9) * env(n, 0.002, decay) * level


write("tick.wav", tone(2400, 2200, 0.03, 0.006, 0.18) + noise(0.03, 0.004, 0.05, 6000))
write("select.wav", np.concatenate([tone(660, 700, 0.06, 0.04, 0.25), tone(990, 1040, 0.09, 0.06, 0.22)]))
write("back.wav", np.concatenate([tone(880, 840, 0.05, 0.035, 0.22), tone(590, 560, 0.08, 0.05, 0.2)]))
write("toggle.wav", np.concatenate([tone(1500, 1500, 0.02, 0.005, 0.18), np.zeros(int(SR * 0.03)),
                                    tone(1900, 1900, 0.02, 0.005, 0.15)]))
write("error.wav", np.concatenate([tone(220, 200, 0.07, 0.04, 0.3), tone(196, 180, 0.09, 0.05, 0.3)]))
sw = noise(0.32, 0.12, 0.2, 1200)
n = len(sw)
sw *= np.sin(np.linspace(0, math.pi, n)) ** 2
write("whoosh.wav", sw)
print("sounds in", OUT)
