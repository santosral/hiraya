"""Build sword and step sounds from real recordings, into assets/audio/sfx/<sound>_<number>.wav.

Usage: uv run --group voice python tools/make_blades.py <unpacked folder of "80 CC0 RPG SFX">
The pack is credited in assets/CREDITS.md. Blades there are small and short, so they are
slowed down to sound big, and the ring of struck metal is stretched to last as long as a sword's.
"""

import os
import subprocess
import sys
from pathlib import Path

import numpy as np
import soundfile

FOLDER = Path(__file__).resolve().parent.parent / "assets" / "audio" / "sfx"
RATE = 44100
random = np.random.default_rng(11)


def load(name: str) -> np.ndarray:
    """A recording without the silence before it, at full level."""
    source = Path(sys.argv[1]) / f"{name}.ogg"
    decode = ["-ac", "1", "-ar", str(RATE), "-f", "f32le", "-"]
    ffmpeg = os.environ.get("FFMPEG", "ffmpeg")
    raw = subprocess.run([ffmpeg, "-v", "error", "-i", str(source), *decode], check=True, capture_output=True)
    sound = np.frombuffer(raw.stdout, np.float32).astype(float)
    start = np.argmax(np.abs(sound) > 0.05 * np.abs(sound).max())
    return fade(sound[start:] / np.abs(sound).max())


def fade(sound: np.ndarray, seconds: float = 0.02) -> np.ndarray:
    length = min(len(sound), int(seconds * RATE))
    sound = sound.copy()
    sound[-length:] *= np.linspace(1, 0, length)
    return sound


def pitch(sound: np.ndarray, factor: float) -> np.ndarray:
    """Slower and lower below 1, as with a tape."""
    places = np.arange(0, len(sound) - 1, factor)
    return np.interp(places, np.arange(len(sound)), sound)


def band(sound: np.ndarray, low: float, high: float) -> np.ndarray:
    spectrum = np.fft.rfft(sound, 2 * len(sound))
    hertz = np.fft.rfftfreq(2 * len(sound), 1 / RATE)
    spectrum *= 1 / np.sqrt(1 + (hertz / high) ** 6) / np.sqrt(1 + (low / np.maximum(hertz, 1)) ** 6)
    return np.fft.irfft(spectrum)[: len(sound)]


def from_impact(sound: np.ndarray) -> np.ndarray:
    """Starts right where the metal is struck."""
    level = np.convolve(np.abs(sound), np.ones(200) / 200, "same")
    return sound[max(0, int(np.argmax(level)) - 300) :]


def ring(sound: np.ndarray, seconds: float, decay: float) -> np.ndarray:
    """The metal's own partials, held longer than in the short recording."""
    struck = from_impact(sound)[:8192]
    spectrum = np.abs(np.fft.rfft(struck * np.hanning(len(struck)), 16384))
    hertz = np.fft.rfftfreq(16384, 1 / RATE)
    around = np.convolve(spectrum, np.ones(181) / 181, "same")
    peaks = [
        i for i in range(40, len(spectrum) - 40)
        if spectrum[i] == spectrum[i - 12 : i + 13].max() and spectrum[i] > 2.0 * around[i] and 700 < hertz[i] < 11000
    ]
    peaks = sorted(peaks, key=lambda i: -spectrum[i])[:14]
    t = np.arange(int(seconds * RATE)) / RATE
    result = np.zeros(len(t))
    for i in peaks:
        # High partials die first, and two close tones beat against each other like real steel.
        fall = decay * (0.6 + hertz[i] / 4000)
        beat = 1 + 0.0012 * random.uniform(0.5, 1.5)
        tone = np.sin(2 * np.pi * hertz[i] * t) + 0.7 * np.sin(2 * np.pi * hertz[i] * beat * t + random.uniform(0, 6))
        result += spectrum[i] * tone * np.exp(-fall * t)
    return result / max(np.abs(result).max(), 1e-9)


def room(sound: np.ndarray, level: float, seconds: float = 0.35) -> np.ndarray:
    """A few early echoes and a short tail, or the recordings sound like a closet."""
    t = np.arange(int(seconds * RATE)) / RATE
    echo = band(random.standard_normal(len(t)) * np.exp(-14 * t), 300, 5000)
    size = len(sound) + len(echo)
    wet = np.fft.irfft(np.fft.rfft(sound, 2 * size) * np.fft.rfft(echo, 2 * size))[:size]
    return mix((sound, 1.0, 0.0), (wet / np.abs(wet).max(), level * np.abs(sound).max(), 0.012))


def mix(*layers: tuple[np.ndarray, float, float]) -> np.ndarray:
    """Layers of (sound, level, start in seconds)."""
    result = np.zeros(max(len(sound) + int(start * RATE) for sound, _, start in layers))
    for sound, level, start in layers:
        begin = int(start * RATE)
        result[begin : begin + len(sound)] += level * sound
    return result


def air(seconds: float, low: float, high: float) -> np.ndarray:
    """The rush of a blade: noise that rises fast and falls."""
    t = np.linspace(0, 1, int(seconds * RATE))
    rush = band(random.standard_normal(len(t)), low, high) * np.sin(np.pi * t**0.7) ** 3
    return rush / np.abs(rush).max()


def slash(n: int) -> np.ndarray:
    """Kaito's quick cut."""
    edge = band(pitch(load(f"blade_0{n}"), 0.72 + 0.05 * n), 500, 8000)
    return room(mix((air(0.26, 700, 4200), 0.75, 0.0), (edge, 0.55, 0.03)), 0.12)


def heavy_swing(n: int) -> np.ndarray:
    """A greatsword on its way: slow, low and wide."""
    edge = band(pitch(load(f"blade_0{n}"), 0.40 + 0.03 * n), 120, 3000)
    return room(mix((air(0.52, 160, 1300), 1.0, 0.0), (edge, 0.45, 0.10)), 0.15)


def clash(n: int) -> np.ndarray:
    """Steel on steel."""
    metal = load(f"metal_0{n}")
    strike = band(pitch(from_impact(metal), 0.80), 350, 9000)
    chime = pitch(ring(metal, 1.3, 2.6), 0.62 + 0.04 * n)
    return room(mix((strike, 0.9, 0.0), (band(pitch(load("lock_02"), 0.8), 100, 4000), 0.4, 0.0), (chime, 0.38, 0.002)), 0.2)


def sword_hit(n: int) -> np.ndarray:
    """A heavy blade that lands: weight first, then the cut, then the steel."""
    thud = band(pitch(load("wood_03"), 0.42 + 0.03 * n), 35, 500)
    cut = band(pitch(load(f"blade_0{n}"), 0.62), 400, 6000)
    chime = pitch(ring(load(f"metal_0{n}"), 0.9, 4.5), 0.42)
    return room(mix((thud, 1.0, 0.0), (cut, 0.55, 0.0), (band(from_impact(load(f"metal_0{n}")), 500, 5000), 0.35, 0.0), (chime, 0.16, 0.0)), 0.18)


def armor_hit(n: int) -> np.ndarray:
    """A blade on a steel plate: a dull clank with loose straps."""
    plate = band(pitch(from_impact(load(f"metal_0{n}")), 0.48), 150, 5000)
    straps = band(load(f"chain_0{n}"), 1500, 9000)
    thud = band(pitch(load("wood_03"), 0.6), 50, 600)
    return room(mix((plate, 0.9, 0.0), (thud, 0.7, 0.0), (straps, 0.14, 0.03)), 0.15)


def sword_draw(n: int) -> np.ndarray:
    """A blade leaves its sheath: a scrape that rises, and a last ring."""
    scrape = band(pitch(load("blade_03"), 0.55 + 0.05 * n), 900, 9000)
    scrape = scrape * np.linspace(0.25, 1, len(scrape)) ** 1.5
    chime = pitch(ring(load("metal_01"), 1.0, 3.2), 0.80 + 0.04 * n)
    # The blade starts to sing while it still moves, not all at once.
    chime = chime * np.minimum(1, np.arange(len(chime)) / (0.12 * RATE))
    return room(mix((scrape, 0.8, 0.0), (chime, 0.26, len(scrape) / RATE - 0.22)), 0.15)


def dark_slash(n: int) -> np.ndarray:
    """Magellan's greatsword tears the air, with a growl under it."""
    edge = band(pitch(load(f"blade_0{n}"), 0.30), 150, 4000)
    growl = band(pitch(load(f"creature_monster_0{n}"), 0.45), 40, 700)
    chime = pitch(ring(load("metal_02"), 1.2, 3.0), 0.34)
    return room(mix((air(0.34, 500, 4500), 1.0, 0.0), (edge, 0.7, 0.05), (growl, 0.55, 0.06), (chime, 0.14, 0.12)), 0.3, 0.6)


def sword_crack(_n: int) -> np.ndarray:
    """A blade that gives way: a snap, splinters on the ground, and a sour note that dies fast."""
    snap = from_impact(load("metal_01"))
    sour = mix((pitch(ring(load("metal_02"), 0.7, 6.0), 0.52), 1.0, 0.0), (pitch(ring(load("metal_03"), 0.7, 7.0), 0.49), 0.8, 0.0))
    return room(mix((snap, 1.0, 0.0), (pitch(load("stones_04"), 1.3), 0.6, 0.015), (sour, 0.32, 0.01), (load("item_gem_03"), 0.35, 0.16)), 0.25)


def footstep(n: int) -> np.ndarray:
    """A bare or armored foot on packed earth."""
    grit = fade(band(from_impact(load(f"stones_0{n}"))[: int(0.10 * RATE)], 300, 2600), 0.03)
    return fade(mix((band(pitch(load("wood_03"), 0.55), 50, 320), 0.8, 0.0), (grit, 0.35, 0.004)), 0.05)


def footstep_grass(n: int) -> np.ndarray:
    blades = fade(band(pitch(load(f"book_0{n}"), 0.9)[: int(0.22 * RATE)], 700, 5000), 0.08)
    return fade(mix((band(pitch(load("wood_03"), 0.5), 50, 240), 0.5, 0.0), (blades, 0.6, 0.0)), 0.08)


def footstep_wood(n: int) -> np.ndarray:
    """Hollow bamboo planks."""
    plank = band(pitch(load(("wood_02", "wood_03", "wood_05")[n - 1]), 0.85), 90, 2400)
    return fade(plank, 0.05)


SOUNDS = {
    **{sound: 3 for sound in (slash, heavy_swing, clash, sword_hit, armor_hit, footstep, footstep_grass, footstep_wood)},
    sword_draw: 2,
    dark_slash: 2,
    sword_crack: 1,
}


def main() -> None:
    for sound, count in SOUNDS.items():
        for number in range(1, count + 1):
            samples = sound(number)
            samples = 0.85 * samples / np.abs(samples).max()
            name = f"{sound.__name__}_{number}" if count > 1 else sound.__name__
            soundfile.write(FOLDER / f"{name}.wav", samples.astype(np.float32), RATE, subtype="PCM_16")
        print(f"made {sound.__name__} x{count}")


if __name__ == "__main__":
    main()
