"""Generate a voice file for each line in assets/voice/lines.json that changed.

Usage: uv run --group voice python tools/make_voices.py
Needs ffmpeg on PATH, or its location in the FFMPEG environment variable.
"""

import hashlib
import json
import os
import subprocess
from pathlib import Path

import numpy as np
import soundfile
from kokoro import KPipeline

FOLDER = Path(__file__).resolve().parent.parent / "assets" / "voice"
RATE = 24000
LEVEL = "loudnorm=I=-17:TP=-1.5:LRA=7"
EFFECTS = {
    "": LEVEL,
    "radio": f"highpass=f=350,lowpass=f=3400,acompressor=ratio=6,aecho=0.8:0.5:90:0.25,{LEVEL}",
    "tale": f"bass=g=3,aecho=0.8:0.4:60:0.12,{LEVEL}",
    # Many voices out of one.
    "crowd": "asplit=4[a][b][c][d];[b]asetrate=22000,aresample=24000,adelay=60[b1];"
    "[c]asetrate=26000,aresample=24000,adelay=110[c1];[d]asetrate=20500,aresample=24000,adelay=30[d1];"
    f"[a][b1][c1][d1]amix=inputs=4:normalize=0,aecho=0.8:0.5:120|210:0.3|0.2,{LEVEL}",
    # Lower and slower, with a cathedral-like echo.
    "dark": f"asetrate={RATE}*0.88,aresample={RATE},aecho=0.8:0.7:70|140|260:0.35|0.25|0.15,bass=g=4,{LEVEL}",
}


def save_stamps(file: Path, stamps: dict[str, str], lines: dict) -> None:
    kept = {key: stamps[key] for key in lines if key in stamps}
    file.write_text(json.dumps(kept, indent=2) + "\n", newline="\n")


def main() -> None:
    lines = json.loads((FOLDER / "lines.json").read_text(encoding="utf-8"))
    stamps_file = FOLDER / "stamps.json"
    stamps = json.loads(stamps_file.read_text()) if stamps_file.exists() else {}
    pipelines: dict[str, KPipeline] = {}
    for line_id, line in lines.items():
        effect = EFFECTS[line.get("effect", "")]
        source = json.dumps([line.get("spoken", line["text"]), line["voice"], line["speed"], effect])
        stamp = hashlib.sha256(source.encode()).hexdigest()[:16]
        target = FOLDER / f"{line_id}.ogg"
        if target.exists() and stamps.get(line_id) == stamp:
            continue
        language = line["voice"][0]
        if language not in pipelines:
            pipelines[language] = KPipeline(lang_code=language, repo_id="hexgrad/Kokoro-82M")
        parts = pipelines[language](
            line.get("spoken", line["text"]), voice=line["voice"], speed=line["speed"]
        )
        raw = target.with_suffix(".wav")
        soundfile.write(raw, np.concatenate([np.asarray(part.audio) for part in parts]), RATE)
        subprocess.run(
            [os.environ.get("FFMPEG", "ffmpeg"), "-v", "error", "-y", "-i", str(raw)]
            + ["-af", effect, "-ar", "44100", "-ac", "1", "-c:a", "libvorbis", "-q:a", "5", str(target)],
            check=True,
        )
        raw.unlink()
        # Saved after each line, so an interrupted run never leaves a wrong stamp.
        stamps[line_id] = stamp
        save_stamps(stamps_file, stamps, lines)
        print(f"made {target.name}")
    save_stamps(stamps_file, stamps, lines)


if __name__ == "__main__":
    main()
