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


def main() -> None:
    for sound in (agong, war_drum, gunshot, clash, white_blast, white_ball, dark_slash, waves):
        samples = sound()
        samples = 0.85 * samples / np.abs(samples).max()
        wav = FOLDER / f"{sound.__name__}.wav"
        soundfile.write(wav, samples.astype(np.float32), RATE, subtype="PCM_16")
        if sound is waves:
            ffmpeg = os.environ.get("FFMPEG", "ffmpeg")
            encode = ["-c:a", "libvorbis", "-q:a", "5", str(wav.with_suffix(".ogg"))]
            subprocess.run([ffmpeg, "-v", "error", "-y", "-i", str(wav), *encode], check=True)
            wav.unlink()
        print(f"made {sound.__name__}")


if __name__ == "__main__":
    main()
