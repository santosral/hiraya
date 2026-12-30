"""Compose and synthesize the music of Cainta, into assets/audio/music/cainta.ogg.

Usage: uv run --group voice python tools/make_music.py
Needs ffmpeg on PATH, or its location in the FFMPEG environment variable.

An original piece for bamboo flute, plucked lute, small gongs and a soft drum. It repeats without
a seam, because every note and echo that runs past the end continues at the beginning.
"""

import os
import subprocess
from pathlib import Path

import numpy as np
import soundfile
from make_sounds import RATE, clock, noise, ring, sweep

TARGET = Path(__file__).resolve().parent.parent / "assets" / "audio" / "music" / "cainta.ogg"
BEAT = 60.0 / 76.0
SECTION = 16
NAMES = {"C": 0, "D": 2, "E": 4, "F": 6, "G": 7, "A": 9, "B": 11}  # F is F sharp.
random = np.random.default_rng(1571)

# Beat, note, length in beats.
CALM = "0 A4 1.5,1.5 B4 .5,2 D5 2,4 B4 1,5 A4 1,6 F4 2,8 E4 1.5,9.5 F4 .5,10 A4 2,12 F4 1,13 E4 1,14 D4 2"
OPEN = "0 D5 1.5,1.5 E5 .5,2 F5 2,4 E5 1,5 D5 1,6 B4 2,8 A4 1.5,9.5 B4 .5,10 D5 2,12 B4 1,13 A4 .5,13.5 B4 .5,14 A4 2"
REPLY = "2.5 A5 .5,3 F5 .5,3.5 E5 .5,7 D5 .5,7.5 F5 .5,10.5 F5 .5,11 A5 .5,11.5 B5 .5,15 A5 .5,15.5 F5 .5"
CHORDS = ("D3 A3 D4 F4", "B2 F3 B3 D4", "G2 D3 G3 B3", "A2 E3 A3 E4")
# What plays in each section: flute, gongs, lute melody.
PARTS = (("", REPLY, ""), (CALM, "", ""), (CALM, REPLY, ""), (OPEN, "", ""), (CALM, REPLY, ""), ("", REPLY, CALM), (OPEN, REPLY, ""), (CALM, "", ""))


def pitch(note: str) -> float:
    return 440.0 * 2 ** ((NAMES[note[0]] - 9 + 12 * (int(note[1]) - 4)) / 12)


def pluck(hertz: float, seconds: float, bright: float = 0.5) -> np.ndarray:
    """A plucked string: a burst of noise that runs round and gets softer each time."""
    period = RATE / hertz
    size = int(period)
    string = random.uniform(-1, 1, size)
    string = bright * string + (1 - bright) * (np.roll(string, 1) + np.roll(string, 2)) / 2
    result = np.empty(int(RATE * seconds))
    for start in range(0, len(result), size):
        piece = result[start : start + size]
        piece[:] = string[: len(piece)]
        string = 0.996 * (0.5 * string + 0.5 * np.roll(string, 1))
    # The loop length is a whole number, so the rest of the tuning is done by resampling.
    spots = np.arange(int(len(result) * 0.98)) * (size + 0.5) / period
    result = np.interp(spots[spots < len(result) - 1], np.arange(len(result)), result)
    t = np.arange(len(result)) / RATE
    return result * np.minimum(1, t / 0.002) * np.minimum(1, (t[-1] - t) / 0.08)


def flute(hertz: float, seconds: float) -> np.ndarray:
    """Bamboo: nearly a pure tone, with breath in it and a vibrato that comes late."""
    t = clock(seconds + 0.12)
    slow = np.clip((t - 0.35) / 0.5, 0, 1)
    bend = 1 + 0.0045 * slow * np.sin(2 * np.pi * 4.8 * t) - 0.02 * np.exp(-t / 0.03)
    phase = 2 * np.pi * np.cumsum(hertz * bend) / RATE
    tone = np.sin(phase) + 0.22 * np.sin(2 * phase) + 0.10 * np.sin(3 * phase) + 0.03 * np.sin(4 * phase)
    breath = noise(t[-1] + 1 / RATE, hertz * 0.8, hertz * 5)[: len(t)]
    level = np.minimum(1, t / 0.07) * np.minimum(1, (t[-1] - t) / 0.14) * (0.88 + 0.12 * np.sin(2 * np.pi * 4.8 * t) * slow)
    return level * (tone + breath * (0.10 + 0.5 * np.exp(-t / 0.04)))


def gong(hertz: float) -> np.ndarray:
    """A small bronze gong with a knob, struck with soft wood."""
    t = clock(2.6)
    partials = [(1, 1, 1.9), (2.01, 0.45, 3.0), (2.74, 0.28, 4.2), (4.07, 0.14, 6.5), (5.4, 0.08, 10)]
    tone = ring(t, [(hertz * ratio, level, decay) for ratio, level, decay in partials])
    return tone * np.minimum(1, t / 0.004) + 0.12 * noise(2.6, 800, 4000) * np.exp(-60 * t)


def drum() -> np.ndarray:
    t = clock(0.7)
    return sweep(t, 105, 62) * np.exp(-8 * t) + 0.12 * noise(0.7, 200, 1200) * np.exp(-45 * t)


class Song:
    def __init__(self) -> None:
        self.size = int(RATE * BEAT * SECTION * len(PARTS))
        self.sides = np.zeros((2, self.size))

    def add(self, beat: float, sound: np.ndarray, level: float, side: float) -> None:
        """`side` goes from -1 (left) to 1 (right). Nobody plays exactly on the beat."""
        start = int(RATE * (beat * BEAT + random.normal(0, 0.008)))
        spots = (start + np.arange(len(sound))) % self.size
        for index, share in enumerate((1 - side, 1 + side)):
            self.sides[index, spots] += level * random.uniform(0.88, 1.08) * share / 2 * sound

    def echo(self) -> np.ndarray:
        """An open place between wooden houses."""
        t = clock(1.8)
        result = []
        for dry in self.sides:
            tail = noise(1.8, 250, 5000) * np.exp(-4.2 * t) * np.minimum(1, t / 0.012)
            tail /= np.sqrt(np.sum(tail**2))
            wet = np.fft.irfft(np.fft.rfft(dry) * np.fft.rfft(tail, self.size), self.size)
            result.append(dry + 0.30 * wet)
        return np.stack(result, axis=1)


def notes(line: str) -> list[tuple[float, float, float]]:
    rows = [row.split() for row in line.split(",") if row]
    return [(float(beat), pitch(note), float(length)) for beat, note, length in rows]


def main() -> None:
    song = Song()
    for index, (melody, bells, lute) in enumerate(PARTS):
        first = index * SECTION
        for beat, hertz, length in notes(melody):
            song.add(first + beat, flute(hertz, length * BEAT * 0.96), 0.30, -0.15)
        for beat, hertz, _ in notes(bells):
            song.add(first + beat, gong(hertz / 2), 0.17, 0.45)
        for beat, hertz, length in notes(lute):
            song.add(first + beat, pluck(hertz, length * BEAT + 0.9, 0.7), 0.42, 0.1)
        for bar, chord in enumerate(CHORDS):
            strings = [pitch(name) for name in chord.split()]
            for step, string in enumerate((0, 2, 1, 3, 2, 1, 3, 2)):
                level = 0.30 if step == 0 else 0.19
                song.add(first + bar * 4 + step / 2, pluck(strings[string], 1.8), level, -0.4)
            song.add(first + bar * 4, drum(), 0.26, 0.0)
            song.add(first + bar * 4 + 2.5, drum(), 0.12, 0.05)
    samples = song.echo()
    samples = 0.5 * samples / np.abs(samples).max()
    wav = TARGET.with_suffix(".wav")
    soundfile.write(wav, samples.astype(np.float32), RATE, subtype="PCM_16")
    encode = ["-c:a", "libvorbis", "-q:a", "5", str(TARGET)]
    subprocess.run([os.environ.get("FFMPEG", "ffmpeg"), "-v", "error", "-y", "-i", str(wav), *encode], check=True)
    wav.unlink()
    print(f"made {TARGET.name}, {len(samples) / RATE:.0f} s")


if __name__ == "__main__":
    main()
