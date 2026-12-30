"""Synthesize the sound effects that no free pack covers, into assets/audio/sfx/.

Usage: uv run --group voice python tools/make_sounds.py
Needs ffmpeg on PATH, or its location in the FFMPEG environment variable, for the looping .ogg files.
"""

import os
import subprocess
from pathlib import Path

import numpy as np
import soundfile

FOLDER = Path(__file__).resolve().parent.parent / "assets" / "audio" / "sfx"
RATE = 44100
random = np.random.default_rng(7)


def clock(seconds: float) -> np.ndarray:
    return np.arange(int(RATE * seconds)) / RATE


def noise(seconds: float, low: float, high: float) -> np.ndarray:
    """Noise limited to a band of frequencies."""
    spectrum = np.fft.rfft(random.standard_normal(int(RATE * seconds)))
    pitch = np.fft.rfftfreq(int(RATE * seconds), 1 / RATE)
    spectrum *= np.exp(-((np.log2(np.maximum(pitch, 1) / np.sqrt(low * high)) / (np.log2(high / low) / 2)) ** 2))
    result = np.fft.irfft(spectrum, int(RATE * seconds))
    return result / np.abs(result).max()


def sweep(t: np.ndarray, start: float, end: float) -> np.ndarray:
    """A tone that slides from one pitch to another."""
    return np.sin(2 * np.pi * np.cumsum(start * (end / start) ** (t / t[-1])) / RATE)


def agong() -> np.ndarray:
    """Three strokes on a deep bronze gong with a wide rim."""
    t = clock(3.6)
    stroke = sum(
        level * np.sin(2 * np.pi * pitch * t * (1 + 0.004 * np.exp(-6 * t))) * np.exp(-decay * t)
        for pitch, level, decay in [(98, 1, 1.3), (147, 0.5, 1.9), (233, 0.35, 2.8), (391, 0.2, 4.5), (610, 0.1, 7)]
    )
    stroke += 0.35 * noise(3.6, 200, 1800) * np.exp(-45 * t)
    result = np.zeros_like(t)
    for start in (0.0, 0.62, 1.24):
        offset = int(start * RATE)
        result[offset:] += stroke[: len(t) - offset]
    return result * np.minimum(1, (t[-1] - t) / 0.4)


def war_drum() -> np.ndarray:
    t = clock(0.9)
    return sweep(t, 130, 52) * np.exp(-6 * t) + 0.3 * noise(0.9, 120, 900) * np.exp(-40 * t)


def gunshot() -> np.ndarray:
    t = clock(0.9)
    crack = noise(0.9, 700, 7000) * np.exp(-38 * t) + 0.8 * noise(0.9, 90, 700) * np.exp(-11 * t)
    return crack + 0.4 * sweep(t, 2400, 300) * np.exp(-22 * t)


def clash() -> np.ndarray:
    t = clock(0.8)
    ring = sum(np.sin(2 * np.pi * pitch * t) * np.exp(-decay * t) for pitch, decay in [(2130, 9), (3370, 12), (5210, 17)])
    return 0.3 * ring + noise(0.8, 2500, 9000) * np.exp(-50 * t)


def white_blast() -> np.ndarray:
    """A choir-like charge that opens into a bright roar."""
    t = clock(2.2)
    shape = np.minimum(1, t / 0.12) * np.exp(-1.7 * np.maximum(t - 0.5, 0))
    tones = sum(np.sin(2 * np.pi * pitch * t + 2.5 * np.sin(2 * np.pi * 7 * t)) for pitch in (294, 441, 588, 882))
    return shape * (0.16 * tones + 0.75 * noise(2.2, 500, 5000) + 0.5 * sweep(t, 90, 45))


def white_ball() -> np.ndarray:
    t = clock(0.7)
    return np.exp(-6 * t) * (0.6 * sweep(t, 380, 1250) + 0.5 * noise(0.7, 900, 6000)) * np.minimum(1, t / 0.02)


def dark_slash() -> np.ndarray:
    """A blade that tears the air, with a sinking growl under it."""
    t = clock(1.6)
    tear = noise(1.6, 900, 6500) * np.exp(-(((t - 0.13) / 0.10) ** 2))
    growl = np.sign(sweep(t, 150, 38)) * np.exp(-2.6 * t) * np.minimum(1, t / 0.05)
    return 1.1 * tear + 0.32 * growl + 0.5 * noise(1.6, 60, 300) * np.exp(-3 * t)


def waves() -> np.ndarray:
    """Surf that repeats without a seam, because each swell is a whole part of the loop."""
    seconds = 16.0
    t = clock(seconds)
    swell = 0.35 + 0.65 * np.sin(np.pi * t * 2 / seconds) ** 2
    hiss = 0.25 + 0.75 * np.sin(np.pi * (t * 3 / seconds + 0.2)) ** 4
    return 0.7 * swell * noise(seconds, 120, 700) + 0.35 * hiss * noise(seconds, 900, 5000)


def ring(t: np.ndarray, partials: list[tuple[float, float, float]]) -> np.ndarray:
    """Struck metal or a bell: (pitch, level, decay) for each partial."""
    return sum(level * np.sin(2 * np.pi * pitch * t) * np.exp(-decay * t) for pitch, level, decay in partials)


def white_hit() -> np.ndarray:
    """White fire bursting on its target."""
    t = clock(0.8)
    burst = noise(0.8, 500, 6000) * np.exp(-13 * t) + 0.7 * sweep(t, 210, 60) * np.exp(-10 * t)
    return burst + 0.16 * ring(t, [(1175, 1, 6), (1760, 0.6, 8)])


def footstep() -> np.ndarray:
    """An armored boot in the sand."""
    t = clock(0.28)
    return noise(0.28, 150, 900) * np.exp(-26 * t) + 0.12 * ring(t, [(2700, 1, 38), (4100, 0.6, 45)])


def heavy_swing() -> np.ndarray:
    t = clock(0.55)
    return noise(0.55, 250, 2600) * np.exp(-(((t - 0.2) / 0.09) ** 2)) + 0.3 * sweep(t, 160, 70) * np.exp(-9 * t)


def sword_hit() -> np.ndarray:
    """A greatsword that lands: a thump, a cut and the ring of the blade."""
    t = clock(0.9)
    thump = sweep(t, 150, 45) * np.exp(-11 * t) + 0.8 * noise(0.9, 600, 5000) * np.exp(-24 * t)
    return thump + 0.16 * ring(t, [(1430, 1, 7), (2290, 0.7, 9), (3610, 0.4, 12)])


def dark_pulse() -> np.ndarray:
    """Darkness that swells and then drops."""
    t = clock(1.0)
    swell = np.minimum(1, t / 0.16) * np.exp(-4.5 * np.maximum(t - 0.16, 0))
    return swell * (sweep(t, 48, 92) + 0.4 * np.sign(sweep(t, 72, 138)) + 0.5 * noise(1.0, 90, 700))


def dark_hit() -> np.ndarray:
    t = clock(1.1)
    boom = sweep(t, 120, 32) * np.exp(-4.5 * t) + 0.7 * noise(1.1, 100, 1400) * np.exp(-9 * t)
    return boom + 0.4 * noise(1.1, 1500, 7000) * np.exp(-30 * t)


def armor_hit() -> np.ndarray:
    t = clock(0.6)
    plate = ring(t, [(620, 1, 13), (1490, 0.7, 16), (2380, 0.5, 20)])
    return 0.5 * plate + noise(0.6, 300, 3500) * np.exp(-34 * t)


def cloth_hit() -> np.ndarray:
    t = clock(0.4)
    return noise(0.4, 180, 1500) * np.exp(-20 * t) + 0.7 * sweep(t, 190, 75) * np.exp(-17 * t)


def body_fall() -> np.ndarray:
    """A knee or a body meets the sand, and then settles."""
    t = clock(1.0)
    late = np.maximum(t - 0.22, 0)
    first = (sweep(t, 110, 42) + 0.7 * noise(1.0, 120, 900)) * np.exp(-12 * t)
    return first + 0.4 * noise(1.0, 200, 1800) * np.exp(-9 * late) * (t > 0.22)


def turn_ready() -> np.ndarray:
    """Two small kulintang gongs: it is Amihan's turn."""
    t = clock(0.9)
    result = ring(t, [(587, 1, 6), (1180, 0.35, 9), (1790, 0.15, 13)])
    offset = int(0.11 * RATE)
    result[offset:] += ring(t[: len(t) - offset], [(880, 1, 6), (1770, 0.35, 9), (2680, 0.15, 13)])
    return result * np.minimum(1, (t[-1] - t) / 0.1)


def low_hp() -> np.ndarray:
    """Two heartbeats under a warning gong."""
    t = clock(1.3)
    result = 0.35 * ring(t, [(311, 1, 3.5), (466, 0.6, 4.5)])
    for start in (0.0, 0.2, 0.75, 0.95):
        late = np.maximum(t - start, 0)
        result += np.sin(2 * np.pi * 62 * late) * np.exp(-17 * late) * (t >= start)
    return result * np.minimum(1, (t[-1] - t) / 0.1)


def shore_fire() -> np.ndarray:
    """The beach at war: surf, burning houses, and cannons far out at sea. Repeats without a seam."""
    seconds = 24.0
    t = clock(seconds)
    swell = 0.4 + 0.6 * np.sin(np.pi * t * 3 / seconds) ** 2
    result = 0.42 * swell * noise(seconds, 130, 800) + 0.10 * noise(seconds, 300, 2200)
    for start in random.uniform(0, seconds, 170):
        pop = np.exp(-900 * clock(0.02)) * random.uniform(0.08, 0.3) * random.choice([-1, 1])
        result[(int(start * RATE) + np.arange(len(pop))) % len(result)] += pop
    for start, level in ((3.1, 0.5), (4.0, 0.3), (11.4, 0.42), (18.2, 0.5), (19.3, 0.26)):
        far = clock(3.0)
        boom = level * noise(3.0, 35, 170) * np.exp(-2.2 * far) * np.minimum(1, far / 0.03)
        result[(int(start * RATE) + np.arange(len(boom))) % len(result)] += boom
    return result


def sword_crack() -> np.ndarray:
    """A blade that gives way: a sharp snap, and a sour note that does not ring for long."""
    t = clock(1.1)
    snap = noise(1.1, 1500, 9000) * np.exp(-70 * t) + 0.6 * noise(1.1, 400, 2500) * np.exp(-30 * t)
    late = np.maximum(t - 0.07, 0)
    splinter = 0.5 * noise(1.1, 3000, 11000) * np.exp(-55 * late) * (t > 0.07)
    return snap + splinter + 0.5 * ring(t, [(1310, 1, 9), (1790, 0.8, 12), (2950, 0.6, 16), (4410, 0.3, 22)])


def river() -> np.ndarray:
    """A river at dawn, with a few birds. Repeats without a seam."""
    seconds = 20.0
    t = clock(seconds)
    flow = 0.7 + 0.3 * np.sin(2 * np.pi * t * 3 / seconds) * np.sin(2 * np.pi * t * 5 / seconds)
    result = 0.30 * flow * noise(seconds, 250, 1600) + 0.12 * noise(seconds, 1500, 5000)
    for start, pitch, notes in ((2.2, 2900, 3), (6.8, 3500, 2), (9.1, 2700, 4), (14.6, 3300, 3), (17.5, 2950, 2)):
        for note in range(notes):
            chirp = clock(0.11)
            tone = sweep(chirp, pitch * (1 + 0.05 * note), pitch * 1.28) * np.sin(np.pi * chirp / 0.11) ** 2
            offset = int((start + 0.17 * note) * RATE)
            result[(offset + np.arange(len(tone))) % len(result)] += 0.16 * tone
    return result


# Loops are stored as .ogg. New sounds go last, because every sound draws from one random sequence.
LOOPS = (waves, shore_fire, river)
SOUNDS = (
    *(agong, war_drum, gunshot, clash, white_blast, white_ball, dark_slash, waves),
    *(white_hit, footstep, heavy_swing, sword_hit, dark_pulse, dark_hit, armor_hit, cloth_hit),
    *(body_fall, turn_ready, low_hp, shore_fire),
    *(sword_crack, river),
)


def main() -> None:
    for sound in SOUNDS:
        samples = sound()
        samples = 0.85 * samples / np.abs(samples).max()
        wav = FOLDER / f"{sound.__name__}.wav"
        soundfile.write(wav, samples.astype(np.float32), RATE, subtype="PCM_16")
        if sound in LOOPS:
            ffmpeg = os.environ.get("FFMPEG", "ffmpeg")
            encode = ["-c:a", "libvorbis", "-q:a", "5", str(wav.with_suffix(".ogg"))]
            subprocess.run([ffmpeg, "-v", "error", "-y", "-i", str(wav), *encode], check=True)
            wav.unlink()
        print(f"made {sound.__name__}")


if __name__ == "__main__":
    main()
