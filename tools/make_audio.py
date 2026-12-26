#!/usr/bin/env python3
"""Makes every sound in audio/ from scratch. Run: python3 tools/make_audio.py"""
import wave
from pathlib import Path

import numpy as np

RATE = 22050
OUT = Path(__file__).resolve().parent.parent / "audio"
rng = np.random.default_rng(7)


def t(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def sweep(start, end, seconds):
    """Phase for a tone gliding from one pitch to another."""
    return 2 * np.pi * np.cumsum(np.geomspace(start, end, len(t(seconds)))) / RATE


def noise(seconds, smooth=1):
    raw = rng.uniform(-1, 1, len(t(seconds)))
    return np.convolve(raw, np.ones(smooth) / smooth, "same")


def fade(signal, attack=0.005, release=0.05):
    out = signal.copy()
    a, r = int(attack * RATE), min(int(release * RATE), len(out))
    out[:a] *= np.linspace(0, 1, a)
    out[-r:] *= np.linspace(1, 0, r)
    return out


def decay(signal, rate):
    return fade(signal * np.exp(-np.arange(len(signal)) / RATE * rate))


def save(name, signal, peak):
    signal = signal / np.max(np.abs(signal)) * peak
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((signal * 32767).astype("<i2").tobytes())


def hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def notes(pitches, each, rate=12):
    return np.concatenate([decay(np.sin(2 * np.pi * hz(p) * t(each))
                                 + 0.3 * np.sign(np.sin(2 * np.pi * hz(p) * t(each))), rate)
                           for p in pitches])


def effects():
    save("draw", decay(np.sin(sweep(500, 900, 0.09)), 25), 0.4)
    save("launch", fade(np.sin(sweep(120, 900, 0.5)) * 0.6 + noise(0.5, 6), 0.02, 0.2), 0.7)
    save("land", decay(np.sin(sweep(160, 60, 0.18)) + noise(0.18, 12), 22), 0.6)
    save("flip", fade(np.sin(sweep(350, 1400, 0.25)), 0.01, 0.08), 0.5)
    save("shard", notes([88, 95], 0.08, 18), 0.5)
    save("near_miss", fade(noise(0.22, 4) * np.sin(np.pi * t(0.22) / 0.22) ** 2), 0.6)
    save("crash", decay(noise(0.7, 5) + 0.7 * np.sin(sweep(220, 40, 0.7)), 6), 0.85)
    save("unlock", notes([72, 76, 79, 84], 0.11, 9), 0.6)


def music():
    """Sixteen bars of synthwave at 100 bpm that loop without a gap."""
    beat = 60 / 100
    bar = int(round(beat * 4 * RATE))
    song = np.zeros(bar * 16)

    def add(at, sound, gain):
        index = (np.arange(len(sound)) + int(at)) % len(song)  # tails wrap round
        np.add.at(song, index, sound * gain)

    def saw(f, seconds, harmonics):
        x = t(seconds)
        return sum(np.sin(2 * np.pi * f * n * x) / n for n in range(1, harmonics + 1))

    chords = [(45, [57, 60, 64]), (41, [53, 57, 60]), (48, [55, 60, 64]), (43, [55, 59, 62])]
    kick = decay(np.sin(sweep(130, 45, 0.22)), 14)
    snare = decay(noise(0.18, 2) + 0.5 * np.sin(2 * np.pi * 190 * t(0.18)), 24)
    hat = decay(np.diff(noise(0.06), prepend=0), 60)
    for b in range(16):
        root, chord = chords[b % 4]
        start = b * bar
        for note in chord:
            x = t(beat * 4)
            pad = sum(np.sin(2 * np.pi * hz(note) * d * x) + 0.3 * np.sin(4 * np.pi * hz(note) * d * x)
                      for d in (0.996, 1.004))
            add(start, fade(pad, 0.25, 0.4), 0.035)
        for e in range(8):
            at = start + e * beat / 2 * RATE
            add(at, decay(saw(hz(root - 12 if e % 2 == 0 else root), beat / 2, 6), 7), 0.16)
            add(at, hat, 0.09 if e % 2 else 0.04)
        for q in range(4):
            at = start + q * beat * RATE
            add(at, kick, 0.5)
            if q % 2:
                add(at, snare, 0.2)
        if b >= 4:  # the arpeggio joins after four bars
            order = [0, 1, 2, 1] if b < 12 else [2, 1, 0, 1]
            for s in range(16):
                note = chord[order[s % 4]] + (24 if b >= 8 and s % 8 >= 4 else 12)
                pluck = decay(saw(hz(note), beat / 4, 3), 14)
                add(start + s * beat / 4 * RATE, pluck, 0.075)
                add(start + (s + 3) * beat / 4 * RATE, pluck, 0.025)  # echo
    save("music", song, 0.55)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    effects()
    music()
