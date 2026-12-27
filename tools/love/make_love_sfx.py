"""LOVE YOU — minimal SFX (numpy; no external samples).
WH / BL "啦" are Windows SAPI (Microsoft Huihui) TTS processed by ffmpeg; see ly_la_* source notes in README.
"""
import numpy as np, wave, pathlib, subprocess
SR = 44100
ROOT = pathlib.Path(r"D:\3DGame_New\work_ilove\love_sfx")
ROOT.mkdir(parents=True, exist_ok=True)
FF = r"D:\3DGame_New\.venv_art\Lib\site-packages\imageio_ffmpeg\binaries\ffmpeg-win-x86_64-v9.0.2.exe"
rng = np.random.default_rng(2201)

def env(n, a=0.006, d=0.08):
    t = np.arange(n) / SR
    return np.clip(np.minimum(1.0, t / max(a, 1e-5)) * np.exp(-np.maximum(0, t - a) / d), 0, 1)

def save(name, x, gain=0.65):
    x = np.asarray(x, dtype=np.float64)
    x = x / max(1e-9, np.max(np.abs(x))) * gain
    with wave.open(str(ROOT / (name + ".wav")), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
    print(name, round(len(x) / SR, 2), "s")

def sweep(f0, f1, dur, wave_type="sine"):
    n = int(SR * dur); t = np.arange(n) / SR
    f = f0 + (f1 - f0) * (t / dur) ** 0.8
    ph = 2 * np.pi * np.cumsum(f) / SR
    if wave_type == "sine": return np.sin(ph)
    if wave_type == "tri": return 2 / np.pi * np.arcsin(np.sin(ph))
    if wave_type == "square": return np.sign(np.sin(ph)) * 0.65
    if wave_type == "saw": return 2 * ((ph / (2 * np.pi)) % 1.0) - 1

# jump: soft upward pop
n = int(0.11 * SR); t = np.arange(n) / SR
save("ly_jump", sweep(340, 700, 0.11, "tri") * env(n, .004, .05), 0.36)
# land: low soft thud
n = int(0.085 * SR); t = np.arange(n) / SR
save("ly_land", (np.sin(2 * np.pi * (92 - 40 * t / .085) * t) + 0.2 * rng.normal(0, 1, n)) * env(n, .002, .028), 0.30)
# dash: whoosh (band noise + rising tone) — B towards BL
n = int(0.26 * SR); t = np.arange(n) / SR
noise = rng.normal(0, 1, n)
# cheap lowpass-ish smoothing
k = 7
noise = np.convolve(noise, np.ones(k) / k, mode="same")
x = (0.55 * noise * np.sin(np.pi * np.clip(t / 0.26, 0, 1)) ** 1.4 + 0.35 * sweep(240, 980, .26, "tri") * env(n, .05, .10))
save("ly_dash", x, 0.42)
# bump: low muted knock
n = int(0.10 * SR); t = np.arange(n) / SR
save("ly_bump", (np.sin(2 * np.pi * 150 * t) * env(n, .003, .028) + 0.25 * rng.normal(0, 1, n) * env(n, .002, .015)), 0.34)
# deny: little dull two-tone (B not aligned)
n1 = int(0.07 * SR); n2 = int(0.11 * SR)
x = np.concatenate([sweep(300, 290, .07, "tri") * env(n1, .004, .03), sweep(230, 200, .11, "tri") * env(n2, .004, .05)])
save("ly_deny", x, 0.28)
# beam: glassy light shimmer — N sees BL
n = int(0.40 * SR); t = np.arange(n) / SR
x = (0.45 * np.sin(2 * np.pi * 880 * t) + 0.28 * np.sin(2 * np.pi * 1320 * t) + 0.22 * np.sin(2 * np.pi * 1760 * t) + 0.18 * np.sin(2 * np.pi * 2637 * t)) * env(n, .02, .14)
x += 0.15 * sweep(1200, 2400, .40, "sine") * env(n, .04, .12)
save("ly_beam", x, 0.34)
# sonar: warm low ping with airy sweep — M sound
n = int(0.62 * SR); t = np.arange(n) / SR
x = (0.7 * np.sin(2 * np.pi * 130.8 * t) + 0.3 * np.sin(2 * np.pi * 261.6 * t) + 0.18 * np.sin(2 * np.pi * 392 * t)) * env(n, .008, .20)
x += 0.22 * sweep(420, 110, 0.62, "sine") * env(n, .02, .22)
x += 0.08 * rng.normal(0, 1, n) * env(n, .01, .16)
save("ly_sonar", x, 0.42)
# win: gentle arpeggio
seq = [(523.25, .13), (659.25, .13), (783.99, .13), (1046.5, .32)]
parts = []
for f, d in seq:
    nn = int(d * SR); tt = np.arange(nn) / SR
    parts.append((np.sin(2 * np.pi * f * tt) + .3 * np.sin(2 * np.pi * 2 * f * tt) + .15 * np.sin(2 * np.pi * 3 * f * tt)) * env(nn, .006, d * .5))
save("ly_win", np.concatenate(parts), 0.42)
# glass tinkle when walking through passable glass
n = int(0.22 * SR); t = np.arange(n) / SR
x = (np.sin(2 * np.pi * 2093 * t) + .5 * np.sin(2 * np.pi * 3136 * t) + .3 * np.sin(2 * np.pi * 4186 * t)) * env(n, .004, .06)
save("ly_glass", x, 0.26)
