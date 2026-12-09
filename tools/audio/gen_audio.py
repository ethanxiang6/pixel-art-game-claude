#!/usr/bin/env python3
"""Generates every sound and piece of music in the game: python tools/audio/gen_audio.py

Like the art, the audio is made by code and nothing is sampled. Sounds are short synthesised
gestures (noise bursts, sweeps, struck tones). Music is nine looping pieces built from three
voices (a plucked lead, a soft pad, a bass) and, for fights, drums, each piece on its own scale,
tempo and chord round, written by a seeded walk so that it comes out the same every time.

Output: assets/audio/sfx/*.wav and assets/audio/music/*.wav (22.05 kHz, mono, 16 bit)."""
import math
import os
import random
import wave

import numpy as np

SR = 22050
ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets", "audio")


def save(rel, x, peak=0.9):
    x = np.asarray(x, dtype=np.float64)
    m = np.max(np.abs(x)) or 1.0
    x = x / m * peak
    path = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767.0).astype("<i2").tobytes())


def t(dur):
    return np.arange(int(SR * dur)) / SR


def env(dur, attack=0.005, release=0.05, curve=1.0):
    n = int(SR * dur)
    e = np.ones(n)
    a = max(1, int(SR * attack)); r = max(1, int(SR * release))
    e[:a] = np.linspace(0, 1, a)
    e[-r:] *= np.linspace(1, 0, r) ** curve
    return e


def noise(dur, seed=1):
    return np.random.default_rng(seed).uniform(-1, 1, int(SR * dur))


def lowpass(x, k):
    """A cheap low-pass: a running mean k samples wide."""
    k = max(1, int(k))
    return np.convolve(x, np.ones(k) / k, mode="same")


def highpass(x, k):
    return x - lowpass(x, k)


def sweep(f0, f1, dur, shape="sine"):
    tt = t(dur)
    f = f0 * (f1 / f0) ** (tt / dur)
    ph = 2 * np.pi * np.cumsum(f) / SR
    if shape == "tri":
        return 2 / np.pi * np.arcsin(np.sin(ph))
    if shape == "square":
        return np.sign(np.sin(ph)) * 0.6
    return np.sin(ph)


def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[:len(p)] += p
    return out


def pad_to(x, dur):
    out = np.zeros(int(SR * dur)); out[:len(x)] = x[:len(out)]
    return out


# ------------------------------------------------------------------ sounds

def sfx():
    s = {}
    s["swing"] = highpass(lowpass(noise(0.16, 2), 9), 60) * env(0.16, 0.04, 0.09) * np.linspace(0.5, 1.0, int(SR * 0.16))
    s["swing_heavy"] = lowpass(noise(0.24, 3), 16) * env(0.24, 0.07, 0.12) * 1.2
    s["hit"] = mix(lowpass(noise(0.09, 4), 4) * env(0.09, 0.001, 0.07, 2), sweep(190, 70, 0.1) * env(0.1, 0.001, 0.08) * 0.9)
    s["hit_heavy"] = mix(lowpass(noise(0.16, 5), 5) * env(0.16, 0.001, 0.13, 2), sweep(150, 45, 0.2) * env(0.2, 0.001, 0.17) * 1.2)
    s["guard"] = mix(*[np.sin(2 * np.pi * f * t(0.22)) * np.exp(-t(0.22) * d) * a for f, d, a in ((1870, 18, 1), (2790, 26, 0.6), (4130, 34, 0.4))], highpass(noise(0.03, 6), 3) * 0.5)
    s["hurt"] = mix(sweep(220, 90, 0.2, "tri") * env(0.2, 0.002, 0.15), lowpass(noise(0.1, 7), 6) * env(0.1, 0.001, 0.08) * 0.8)
    s["roll"] = lowpass(noise(0.22, 8), 22) * env(0.22, 0.05, 0.14) * np.sin(np.linspace(0, np.pi, int(SR * 0.22)))
    s["jump"] = sweep(260, 420, 0.09, "tri") * env(0.09, 0.004, 0.06) * 0.6
    s["land"] = mix(sweep(120, 55, 0.09) * env(0.09, 0.001, 0.07), lowpass(noise(0.06, 9), 10) * env(0.06, 0.001, 0.05) * 0.5)
    s["coin"] = mix(np.sin(2 * np.pi * 1320 * t(0.07)) * env(0.07, 0.002, 0.05), np.concatenate([np.zeros(int(SR * 0.06)), np.sin(2 * np.pi * 1760 * t(0.16)) * np.exp(-t(0.16) * 14)]))
    s["pickup"] = sweep(520, 880, 0.1, "tri") * env(0.1, 0.004, 0.07)
    s["ui_move"] = np.sin(2 * np.pi * 660 * t(0.035)) * env(0.035, 0.002, 0.025) * 0.7
    s["ui_pick"] = mix(np.sin(2 * np.pi * 660 * t(0.05)) * env(0.05, 0.002, 0.03), np.concatenate([np.zeros(int(SR * 0.045)), np.sin(2 * np.pi * 990 * t(0.09)) * np.exp(-t(0.09) * 22)]))
    s["ui_back"] = sweep(520, 330, 0.08, "tri") * env(0.08, 0.003, 0.05) * 0.7
    s["ui_open"] = sweep(300, 520, 0.09, "tri") * env(0.09, 0.004, 0.06) * 0.6
    s["talk"] = np.sin(2 * np.pi * 440 * t(0.03)) * env(0.03, 0.002, 0.02) * 0.6
    s["page"] = highpass(lowpass(noise(0.12, 10), 5), 40) * env(0.12, 0.03, 0.07) * 0.8
    arp = [523.25, 659.25, 783.99, 1046.5]
    s["quest"] = mix(*[np.concatenate([np.zeros(int(SR * 0.07 * k)), np.sin(2 * np.pi * f * t(0.4)) * np.exp(-t(0.4) * 7)]) for k, f in enumerate(arp)])
    s["quest_new"] = mix(*[np.concatenate([np.zeros(int(SR * 0.09 * k)), np.sin(2 * np.pi * f * t(0.3)) * np.exp(-t(0.3) * 9)]) for k, f in enumerate((392.0, 523.25))])
    s["bow"] = mix(sweep(520, 180, 0.12, "tri") * env(0.12, 0.001, 0.1), highpass(noise(0.05, 11), 4) * env(0.05, 0.001, 0.04) * 0.5)
    s["spell"] = mix(sweep(700, 1500, 0.22) * env(0.22, 0.02, 0.15), sweep(350, 760, 0.22, "tri") * env(0.22, 0.02, 0.15) * 0.6) * (0.7 + 0.3 * np.sin(2 * np.pi * 30 * t(0.22)))
    s["enemy_die"] = mix(lowpass(noise(0.3, 12), 8) * env(0.3, 0.002, 0.26, 2), sweep(300, 80, 0.3, "tri") * env(0.3, 0.002, 0.25) * 0.6)
    growl = lowpass(noise(1.0, 13), 30) * (0.6 + 0.4 * np.sin(2 * np.pi * 21 * t(1.0)))
    s["roar"] = mix(growl * env(1.0, 0.12, 0.5) * 1.5, sweep(95, 60, 1.0, "tri") * env(1.0, 0.1, 0.5))
    s["boss_die"] = mix(lowpass(noise(1.6, 14), 26) * env(1.6, 0.01, 1.4, 2), sweep(140, 35, 1.6) * env(1.6, 0.01, 1.3),
                        np.concatenate([np.zeros(int(SR * 0.7)), mix(*[np.sin(2 * np.pi * f * t(1.4)) * np.exp(-t(1.4) * 2.4) * 0.5 for f in (523.25, 783.99, 1046.5)])]))
    s["fall"] = mix(*[np.concatenate([np.zeros(int(SR * 0.16 * k)), np.sin(2 * np.pi * f * t(0.7)) * np.exp(-t(0.7) * 4)]) for k, f in enumerate((392.0, 329.63, 261.63, 196.0))])
    s["rest"] = mix(*[np.concatenate([np.zeros(int(SR * 0.12 * k)), np.sin(2 * np.pi * f * t(0.9)) * np.exp(-t(0.9) * 3.5)]) for k, f in enumerate((261.63, 392.0, 523.25, 659.25))])
    s["chime"] = mix(*[np.sin(2 * np.pi * f * t(1.0)) * np.exp(-t(1.0) * d) * a for f, d, a in ((880, 3, 1), (1320, 4, 0.5), (2217, 6, 0.3))])
    s["heal"] = sweep(440, 880, 0.3) * env(0.3, 0.03, 0.2) * (0.7 + 0.3 * np.sin(2 * np.pi * 12 * t(0.3)))
    s["evade"] = mix(np.sin(2 * np.pi * 1568 * t(0.18)) * np.exp(-t(0.18) * 12), np.sin(2 * np.pi * 2093 * t(0.18)) * np.exp(-t(0.18) * 16) * 0.6)
    s["deny"] = sweep(180, 140, 0.1, "square") * env(0.1, 0.003, 0.06) * 0.6
    s["bell"] = mix(*[np.sin(2 * np.pi * f * t(2.2)) * np.exp(-t(2.2) * d) * a for f, d, a in ((196, 1.2, 1), (392.5, 1.6, 0.6), (523, 2.2, 0.45), (784.7, 3.0, 0.3), (1180, 4.0, 0.2))])
    s["step"] = lowpass(noise(0.05, 15), 12) * env(0.05, 0.002, 0.04) * 0.5
    s["tame"] = mix(*[np.concatenate([np.zeros(int(SR * 0.1 * k)), np.sin(2 * np.pi * f * t(0.35)) * np.exp(-t(0.35) * 8)]) for k, f in enumerate((659.25, 783.99, 987.77))])
    s["bleat"] = sweep(520, 430, 0.28, "tri") * env(0.28, 0.02, 0.1) * (0.6 + 0.4 * np.sin(2 * np.pi * 34 * t(0.28)))
    for name, x in s.items():
        save("sfx/%s.wav" % name, x, 0.8)
    return len(s)


# ------------------------------------------------------------------ music

def note(midi):
    return 440.0 * 2 ** ((midi - 69) / 12.0)


def pluck(f, dur, bright=1.0):
    tt = t(dur)
    out = np.zeros(len(tt))
    for k in range(1, 7):
        out += np.sin(2 * np.pi * f * k * tt) * (bright ** (k - 1)) / k * np.exp(-tt * (2.5 + k * 1.6))
    return out * env(dur, 0.004, min(0.08, dur * 0.3))


def soft(f, dur):
    tt = t(dur)
    out = (np.sin(2 * np.pi * f * tt) + 0.5 * np.sin(2 * np.pi * f * 1.004 * tt) + 0.3 * np.sin(2 * np.pi * f * 2 * tt) + 0.12 * np.sin(2 * np.pi * f * 3 * tt))
    return out * env(dur, min(0.5, dur * 0.3), min(0.6, dur * 0.35))


def bass(f, dur):
    tt = t(dur)
    return (np.sin(2 * np.pi * f * tt) + 0.35 * np.sin(2 * np.pi * f * 2 * tt)) * env(dur, 0.01, min(0.12, dur * 0.4)) * np.exp(-tt * 1.2)


def kick():
    return sweep(130, 42, 0.16) * env(0.16, 0.001, 0.12)


def hat(seed):
    return highpass(noise(0.05, seed), 3) * env(0.05, 0.001, 0.045, 2) * 0.35


def snare(seed):
    return mix(highpass(noise(0.14, seed), 6) * env(0.14, 0.001, 0.12, 2), sweep(210, 150, 0.08) * env(0.08, 0.001, 0.06) * 0.5)


SCALES = {"major": [0, 2, 4, 5, 7, 9, 11], "minor": [0, 2, 3, 5, 7, 8, 10], "dorian": [0, 2, 3, 5, 7, 9, 10], "lydian": [0, 2, 4, 6, 7, 9, 11], "phrygian": [0, 1, 3, 5, 7, 8, 10]}


def piece(name, key, scale, bpm, degrees, bars=16, seed=1, lead=0.8, pad=0.5, low=0.6, drums=0.0, busy=0.6, bright=0.8, octave=0):
    """One loop: `degrees` is the chord round (scale degrees, one a bar)."""
    rnd = random.Random(seed)
    sc = SCALES[scale]
    beat = 60.0 / bpm
    bar = beat * 4
    total = bar * bars
    n = int(SR * total)
    out = np.zeros(n)

    def put(x, at, gain):
        i = int(SR * at) % n
        end = i + len(x)
        if end <= n:
            out[i:end] += x * gain
        else:                        # the tail wraps to the start, so the loop has no seam
            out[i:] += x[:n - i] * gain
            out[:end - n] += x[n - i:] * gain

    def deg(d, octv=0):
        return key + sc[d % 7] + 12 * (d // 7 + octv)

    step = rnd.choice((0, 2, 4))
    for b in range(bars):
        root = degrees[b % len(degrees)]
        chord = [root, root + 2, root + 4]
        # the pad: the whole chord, held for the bar
        for c in chord:
            put(soft(note(deg(c, 0)), bar * 1.15), b * bar, pad * 0.33)
        # the bass: root on one, fifth or root again on three
        put(bass(note(deg(root, -2)), beat * 1.8), b * bar, low)
        put(bass(note(deg(root + (4 if rnd.random() < 0.5 else 0), -2)), beat * 1.6), b * bar + beat * 2, low * 0.8)
        # the lead: a walk through the chord and its neighbours, in eighths, with rests
        for e in range(8):
            if rnd.random() > busy and e % 4 != 0:
                continue
            move = rnd.choice((-2, -1, -1, 0, 1, 1, 2))
            step = max(-3, min(9, step + move))
            pitch = step if rnd.random() < 0.35 else min(chord + [c + 7 for c in chord], key=lambda c: abs(c - step))
            dur = beat * rnd.choice((0.5, 0.5, 1.0, 1.5))
            put(pluck(note(deg(pitch, 1 + octave)), dur + 0.5, bright), b * bar + e * beat * 0.5, lead * (0.55 + 0.25 * (e % 2 == 0)))
        if drums > 0.0:
            for q in range(4):
                put(kick(), b * bar + q * beat, drums)
                if q % 2 == 1:
                    put(snare(seed * 31 + b * 4 + q), b * bar + q * beat, drums * 0.7)
                put(hat(seed * 7 + b * 8 + q), b * bar + q * beat + beat * 0.5, drums * 0.8)
    # a little room: two quiet echoes, wrapped
    echo = np.roll(out, int(SR * beat * 0.75)) * 0.22 + np.roll(out, int(SR * beat * 1.5)) * 0.1
    save("music/%s.wav" % name, lowpass(out + echo, 2), 0.7)


def music():
    D, A, C, E, F, G = 62, 57, 60, 64, 65, 55
    piece("title", D, "dorian", 66, [0, 5, 3, 4, 0, 5, 6, 4], seed=11, lead=0.7, pad=0.7, busy=0.45, bright=0.7)
    piece("meadow", G, "major", 84, [0, 4, 5, 3, 0, 4, 3, 4], seed=12, lead=0.8, pad=0.5, busy=0.6, bright=0.85, octave=0)
    piece("town", F, "lydian", 96, [0, 1, 4, 0, 5, 1, 4, 0], seed=13, lead=0.85, pad=0.45, busy=0.75, bright=0.9)
    piece("wilds", A, "minor", 72, [0, 5, 3, 4, 0, 2, 5, 4], seed=14, lead=0.65, pad=0.6, busy=0.45, bright=0.7)
    piece("deep", E - 12, "phrygian", 58, [0, 1, 0, 3, 0, 1, 5, 4], seed=15, lead=0.5, pad=0.75, low=0.7, busy=0.3, bright=0.55, octave=1)
    piece("sky", C, "lydian", 76, [0, 4, 1, 5, 0, 4, 2, 4], seed=16, lead=0.75, pad=0.65, low=0.4, busy=0.55, bright=0.95, octave=1)
    piece("ash", D, "phrygian", 80, [0, 1, 0, 4, 3, 1, 0, 4], seed=17, lead=0.6, pad=0.6, low=0.75, drums=0.25, busy=0.5, bright=0.75)
    piece("boss", A, "minor", 132, [0, 0, 5, 4, 0, 3, 5, 4], seed=18, lead=0.75, pad=0.45, low=0.85, drums=0.6, busy=0.85, bright=0.95)
    piece("story", C, "minor", 60, [0, 5, 2, 4, 0, 3, 5, 4], seed=19, lead=0.6, pad=0.8, low=0.45, busy=0.35, bright=0.6)
    return 9


if __name__ == "__main__":
    a = sfx()
    b = music()
    print("generated", a, "sounds and", b, "pieces of music")
