#!/usr/bin/env python3
"""Generate the Waterworks 1024 icon and synthesized WAV audio cues."""
import math
import random
import struct
import wave
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
AUDIO = ROOT / "assets" / "audio"
ASSETS = ROOT / "assets"
AUDIO.mkdir(parents=True, exist_ok=True)
SR = 22050


def save_wav(name, samples):
    samples = np.asarray(samples, dtype=np.float64)
    peak = max(1e-6, float(np.max(np.abs(samples))))
    samples = samples / peak * 0.82
    pcm = (np.clip(samples, -1.0, 1.0) * 32767).astype("<i2")
    with wave.open(str(AUDIO / name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())


def env(n, attack=0.015, release=0.3):
    a = max(1, int(SR * attack))
    r = max(1, int(SR * release))
    e = np.ones(n)
    e[:min(a, n)] = np.linspace(0, 1, min(a, n))
    e[-min(r, n):] *= np.linspace(1, 0, min(r, n))
    return e


def tone(freq, dur, kind="sine", attack=0.01, release=0.2, detune=0.0):
    n = int(SR * dur)
    t = np.arange(n) / SR
    if kind == "sine":
        y = np.sin(2 * math.pi * freq * t)
    elif kind == "bell":
        y = np.sin(2 * math.pi * freq * t) + 0.36 * np.sin(2 * math.pi * freq * 2.01 * t) + 0.18 * np.sin(2 * math.pi * freq * 2.99 * t)
    elif kind == "brass":
        y = np.tanh(2.4 * (np.sin(2 * math.pi * freq * t) + 0.45 * np.sin(2 * math.pi * freq * 2 * t) + 0.2 * np.sin(2 * math.pi * freq * 3 * t)))
    else:
        y = np.sin(2 * math.pi * (freq + detune) * t)
    return y * env(n, attack, release)


def plink(freq=620.0, dur=0.22, drop=0.55):
    n = int(SR * dur)
    t = np.arange(n) / SR
    f = freq * (1 + drop * np.exp(-t * 26))
    phase = 2 * math.pi * np.cumsum(f) / SR
    y = np.sin(phase) + 0.3 * np.sin(phase * 2.4) * np.exp(-t * 18)
    return y * env(n, 0.004, 0.15)


def mix_at(total_s, events):
    n = int(SR * total_s)
    out = np.zeros(n)
    for start, sig in events:
        i = int(SR * start)
        m = min(len(sig), n - i)
        if m > 0:
            out[i:i + m] += sig[:m]
    return out


def build_audio():
    rng = np.random.default_rng(20261224)
    # 10-second seamless-ish waterworks bed: low storm hum, drips, distant pump.
    n = int(SR * 12)
    t = np.arange(n) / SR
    drone = 0.30 * np.sin(2 * math.pi * 41 * t) + 0.16 * np.sin(2 * math.pi * 62 * t) + 0.08 * np.sin(2 * math.pi * 123 * t)
    drone *= 0.55 + 0.45 * np.sin(2 * math.pi * 0.11 * t) ** 2
    noise = rng.normal(0, 1, n)
    noise = np.convolve(noise, np.ones(180) / 180, mode="same")
    water = noise * (0.15 + 0.10 * np.sin(2 * math.pi * 0.19 * t + 1.0))
    bed = drone + water
    fade = min(4000, n // 4)
    bed[:fade] *= np.linspace(0, 1, fade)
    bed[-fade:] *= np.linspace(1, 0, fade)
    save_wav("storm_drone.wav", bed)

    save_wav("set.wav", plink(520, 0.24, 0.35))
    save_wav("clear.wav", mix_at(0.5, [(0.0, plink(680, 0.25, 0.4)), (0.12, plink(820, 0.25, 0.35)), (0.24, plink(980, 0.24, 0.3))]))
    save_wav("combo.wav", mix_at(0.55, [(0.0, tone(523.25, 0.25, "bell")), (0.09, tone(659.25, 0.28, "bell")), (0.18, tone(783.99, 0.32, "bell"))]))
    save_wav("hint.wav", mix_at(0.42, [(0.0, tone(783.99, 0.18, "sine")), (0.14, tone(1046.5, 0.26, "sine"))]))
    save_wav("undo.wav", mix_at(0.34, [(0.0, plink(540, 0.20, -0.25)), (0.11, plink(400, 0.22, -0.25))]))
    save_wav("deny.wav", tone(150, 0.20, "brass", 0.005, 0.16))
    save_wav("print.wav", mix_at(0.9, [(0.0, tone(220, 0.55, "brass")), (0.08, tone(329.63, 0.55, "brass")), (0.16, tone(440, 0.6, "bell")), (0.24, tone(659.25, 0.6, "bell"))]))
    save_wav("seal.wav", mix_at(0.8, [(0.0, tone(110, 0.5, "brass")), (0.06, tone(82, 0.7, "sine")), (0.24, plink(240, 0.3, -0.3))]))
    save_wav("chime.wav", mix_at(1.5, [(0.0, tone(523.25, 0.7, "bell")), (0.1, tone(659.25, 0.7, "bell")), (0.2, tone(783.99, 0.8, "bell")), (0.32, tone(1046.5, 1.1, "bell"))]))
    save_wav("click.wav", plink(430, 0.08, 0.2))


def build_icon():
    s = 1024
    img = Image.new("RGB", (s, s), (7, 22, 30))
    px = np.zeros((s, s, 3), dtype=np.float64)
    yy, xx = np.mgrid[0:s, 0:s]
    cx, cy = s / 2, s / 2
    r = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / (s * 0.72)
    for c, (a, b) in enumerate([(8, 16), (32, 74), (46, 92)]):
        px[:, :, c] = a + (1 - np.clip(r, 0, 1)) * (b - a)
    bg = Image.fromarray(px.astype(np.uint8))
    d = ImageDraw.Draw(bg, "RGBA")
    # Brass valve wheel.
    brass = (214, 164, 78, 255)
    brass_dark = (126, 84, 34, 255)
    teal = (93, 202, 214, 255)
    cream = (240, 226, 190, 255)
    for rr, wd, col in [(330, 46, brass_dark), (330, 26, brass), (238, 20, brass), (150, 18, brass)]:
        d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), outline=col, width=wd)
    for k in range(6):
        ang = k * math.pi / 3 + math.pi / 6
        x1, y1 = cx + 70 * math.cos(ang), cy + 70 * math.sin(ang)
        x2, y2 = cx + 320 * math.cos(ang), cy + 320 * math.sin(ang)
        d.line((x1, y1, x2, y2), fill=brass, width=38)
        d.ellipse((x2 - 28, y2 - 28, x2 + 28, y2 + 28), fill=brass_dark, outline=brass, width=8)
    d.ellipse((cx - 116, cy - 116, cx + 116, cy + 116), fill=(24, 56, 69, 255), outline=cream, width=16)
    # Pipe elbow and bright water drop at the centre.
    d.arc((cx - 180, cy - 120, cx + 130, cy + 190), 185, 300, fill=teal, width=48)
    d.line((cx - 176, cy - 6, cx - 176, cy - 92), fill=teal, width=48)
    d.line((cx - 176, cy - 92, cx - 64, cy - 92), fill=teal, width=48)
    drop = [(cx + 76, cy - 155), (cx + 136, cy - 36), (cx + 128, cy + 40), (cx + 76, cy + 76), (cx + 22, cy + 40), (cx + 16, cy - 30)]
    d.polygon(drop, fill=(164, 236, 244, 255))
    d.ellipse((cx + 43, cy - 24, cx + 75, cy + 28), fill=(240, 252, 255, 210))
    d.arc((cx - 412, cy - 412, cx + 412, cy + 412), 20, 160, fill=(70, 150, 170, 180), width=8)
    bg = bg.filter(ImageFilter.GaussianBlur(0.6))
    bg.save(ASSETS / "icon.png")
    bg.resize((512, 512), Image.LANCZOS).save(ASSETS / "icon_512.png")
    print("Icon generated: assets/icon.png 1024x1024")


if __name__ == "__main__":
    build_audio()
    build_icon()
    print("Audio cues:", sorted(p.name for p in AUDIO.glob("*.wav")))