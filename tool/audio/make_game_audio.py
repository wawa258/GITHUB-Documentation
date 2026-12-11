"""Makes Codenect's music loops and sound effects (original chiptune).

Everything is synthesized here: square / triangle / noise channels like an
old handheld console. Run from the project folder:

    python tool/audio/make_game_audio.py

and it writes assets/audio/music/*.wav and assets/audio/sfx/*.wav.
"""

from __future__ import annotations

import math
import os
import wave

import numpy as np

RATE = 22050
ROOT = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'audio')

NOTE_INDEX = {'C': 0, 'C#': 1, 'Db': 1, 'D': 2, 'D#': 3, 'Eb': 3, 'E': 4,
              'F': 5, 'F#': 6, 'Gb': 6, 'G': 7, 'G#': 8, 'Ab': 8, 'A': 9,
              'A#': 10, 'Bb': 10, 'B': 11}


def freq(note: str) -> float:
    name, octave = note[:-1], int(note[-1])
    midi = 12 * (octave + 1) + NOTE_INDEX[name]
    return 440.0 * 2 ** ((midi - 69) / 12)


# ----------------------------------------------------------------- voices

def square(f: float, n: int, duty: float = 0.5, phase0: float = 0.0):
    t = (phase0 + np.arange(n) * f / RATE) % 1.0
    return np.where(t < duty, 1.0, -1.0)


def triangle(f: float, n: int):
    t = (np.arange(n) * f / RATE) % 1.0
    return 4.0 * np.abs(t - 0.5) - 1.0


def sine(f: float, n: int):
    return np.sin(2 * math.pi * f * np.arange(n) / RATE)


_rng = np.random.default_rng(7)


def noise(n: int, lowpass: float = 1.0):
    """White noise; lowpass 0..1 smooths it (1 = none)."""
    x = _rng.uniform(-1, 1, n)
    if lowpass < 1.0:
        y = np.empty(n)
        acc = 0.0
        for i in range(n):
            acc += lowpass * (x[i] - acc)
            y[i] = acc
        x = y / max(1e-6, np.max(np.abs(y)))
    return x


def envelope(n: int, attack=0.005, decay=0.08, sustain=0.6, release=0.05):
    a = max(1, int(attack * RATE))
    d = max(1, int(decay * RATE))
    r = max(1, int(release * RATE))
    env = np.full(n, sustain)
    env[:min(a, n)] = np.linspace(0, 1, a)[:min(a, n)]
    if a < n:
        seg = np.linspace(1, sustain, d)[:max(0, min(d, n - a))]
        env[a:a + len(seg)] = seg
    if n > r:
        env[n - r:] *= np.linspace(1, 0, r)
    return env


# ----------------------------------------------------------------- music

def render_track(bpm: float, beats: float, parts, tail: float = 1.0):
    """parts: list of (events, voice_fn, volume) where events are
    (start_beat, length_beats, note). Rendered as a seamless loop: sound
    that rings past the end wraps round to the start."""
    spb = 60.0 / bpm
    total = int(round(beats * spb * RATE))
    buf = np.zeros(total + int(tail * RATE))
    for events, voice, vol in parts:
        for start, length, note in events:
            if note is None:
                continue
            s = int(round(start * spb * RATE))
            n = int(round(length * spb * RATE))
            wave_ = voice(note, n) * vol
            buf[s:s + len(wave_)] += wave_
    loop = buf[:total].copy()
    over = buf[total:]
    loop[:len(over)] += over
    return loop


def seq(notes, start=0.0):
    """[(note or '-', beats), ...] -> events."""
    events, t = [], start
    for note, beats in notes:
        events.append((t, beats, None if note == '-' else note))
        t += beats
    return events, t


def lead(duty=0.25, decay=0.12, sustain=0.55, vibrato=True):
    def voice(note, n):
        f = freq(note)
        if vibrato and n > RATE * 0.25:
            # A little vibrato on long notes, like handheld game leads.
            t = np.arange(n) / RATE
            depth = np.clip((t - 0.18) * 4, 0, 1) * 0.006
            phase = np.cumsum(f * (1 + depth * np.sin(2 * math.pi * 5.5 * t))) / RATE
            w = np.where((phase % 1.0) < duty, 1.0, -1.0)
        else:
            w = square(f, n, duty)
        return w * envelope(n, 0.004, decay, sustain, min(0.06, n / RATE / 3))
    return voice


def bass_voice(note, n):
    return triangle(freq(note), n) * envelope(n, 0.003, 0.05, 0.85, 0.03)


def pluck(duty=0.5, decay=0.09):
    def voice(note, n):
        return square(freq(note), n, duty) * envelope(n, 0.002, decay, 0.0, 0.01)
    return voice


def kick(_note, n):
    n = min(n, int(0.12 * RATE))
    t = np.arange(n) / RATE
    f = 150 * np.exp(-t * 30) + 45
    phase = np.cumsum(f) / RATE
    return np.sin(2 * math.pi * phase) * np.exp(-t * 22)


def snare(_note, n):
    n = min(n, int(0.14 * RATE))
    t = np.arange(n) / RATE
    return noise(n) * np.exp(-t * 28) * 0.8 + triangle(190, n) * np.exp(-t * 40) * 0.4


def hat(_note, n):
    n = min(n, int(0.04 * RATE))
    t = np.arange(n) / RATE
    x = noise(n)
    x = np.diff(np.concatenate([[0], x]))  # brighter
    return x * np.exp(-t * 90) * 0.6


CHORDS = {
    'C': ['C', 'E', 'G'], 'Am': ['A', 'C', 'E'], 'F': ['F', 'A', 'C'],
    'G': ['G', 'B', 'D'], 'Dm': ['D', 'F', 'A'], 'Em': ['E', 'G', 'B'],
    'Bb': ['Bb', 'D', 'F'], 'E': ['E', 'G#', 'B'],
}


def bass_line(chords, style='bounce'):
    events = []
    for bar, chord in enumerate(chords):
        root = CHORDS[chord][0]
        fifth = CHORDS[chord][2]
        b = bar * 4
        if style == 'bounce':
            pattern = [(root + '2', 0.5), (root + '3', 0.5), (fifth + '2', 0.5),
                       (root + '3', 0.5)] * 2
        elif style == 'calm':
            pattern = [(root + '2', 1.5), (fifth + '2', 0.5), (root + '3', 1),
                       (fifth + '2', 1)]
        else:  # 'pulse'
            pattern = [(root + '2', 0.5)] * 8
        ev, _ = seq(pattern, b)
        events += ev
    return events


def arpeggio(chords, octave=4, step=0.25, pattern=(0, 1, 2, 1)):
    events = []
    for bar, chord in enumerate(chords):
        tones = CHORDS[chord]
        t = bar * 4.0
        i = 0
        while t < bar * 4 + 4 - 1e-9:
            idx = pattern[i % len(pattern)]
            name = tones[idx]
            octv = octave + (1 if NOTE_INDEX[name] < NOTE_INDEX[tones[0]] else 0)
            events.append((t, step, f'{name}{octv}'))
            t += step
            i += 1
    return events


def offbeat_stabs(chords, octave=4):
    events = []
    for bar, chord in enumerate(chords):
        for beat in range(4):
            for name in CHORDS[chord][1:]:
                octv = octave + (1 if NOTE_INDEX[name] < NOTE_INDEX[CHORDS[chord][0]] else 0)
                events.append((bar * 4 + beat + 0.5, 0.35, f'{name}{octv}'))
    return events


def drums(bars, kick_beats=(0, 2), snare_beats=(1, 3), hats=True, fill_every=4):
    k, s, h = [], [], []
    for bar in range(bars):
        b = bar * 4
        for x in kick_beats:
            k.append((b + x, 0.5, 'C2'))
        for x in snare_beats:
            s.append((b + x, 0.5, 'C2'))
        if hats:
            for i in range(8):
                h.append((b + i * 0.5, 0.25, 'C2'))
        if fill_every and bar % fill_every == fill_every - 1 and snare_beats:
            s.append((b + 3.5, 0.25, 'C2'))
            s.append((b + 3.75, 0.25, 'C2'))
    return k, s, h


def town_theme():
    chords = ['C', 'Am', 'F', 'G', 'C', 'Am', 'Dm', 'G',
              'F', 'G', 'Em', 'Am', 'F', 'G', 'C', 'C']
    melody, _ = seq([
        ('G4', .5), ('C5', .5), ('E5', .5), ('G5', .5), ('E5', 1), ('C5', 1),
        ('A4', .5), ('C5', .5), ('E5', .5), ('A5', .5), ('G5', 1), ('E5', 1),
        ('F5', .5), ('E5', .5), ('D5', .5), ('C5', .5), ('A4', 1), ('C5', 1),
        ('D5', 1.5), ('B4', .5), ('G4', 1), ('-', 1),
        ('G4', .5), ('C5', .5), ('E5', .5), ('G5', .5), ('C6', 1), ('B5', .5), ('A5', .5),
        ('G5', 1), ('E5', .5), ('C5', .5), ('A4', 1), ('C5', 1),
        ('D5', .5), ('F5', .5), ('A5', .5), ('F5', .5), ('E5', .5), ('D5', .5), ('C5', .5), ('B4', .5),
        ('D5', 2), ('-', 1), ('G4', 1),
        ('A4', .5), ('C5', .5), ('F5', 1), ('E5', .5), ('F5', .5), ('A5', 1),
        ('G5', 1.5), ('F5', .5), ('E5', 1), ('D5', 1),
        ('E5', .5), ('G5', .5), ('B5', 1), ('A5', .5), ('G5', .5), ('E5', 1),
        ('A5', 1.5), ('G5', .5), ('E5', 1), ('C5', 1),
        ('F5', .5), ('A5', .5), ('C6', 1), ('A5', .5), ('F5', .5), ('C5', 1),
        ('D5', .5), ('G5', .5), ('B5', 1), ('A5', .5), ('G5', .5), ('F5', 1),
        ('E5', 1), ('G5', .5), ('E5', .5), ('D5', 1), ('C5', 1),
        ('C5', 2), ('-', 1), ('G4', .5), ('B4', .5),
    ])
    k, s, h = drums(16)
    return render_track(118, 64, [
        (melody, lead(0.25), 0.16),
        (offbeat_stabs(chords), pluck(0.5, 0.07), 0.05),
        (bass_line(chords, 'bounce'), bass_voice, 0.30),
        (k, kick, 0.35), (s, snare, 0.12), (h, hat, 0.06),
    ])


def indoor_theme():
    chords = ['F', 'Dm', 'Bb', 'C', 'F', 'Am', 'Bb', 'C'] * 2
    first, _ = seq([
        ('A5', 1.5), ('G5', .5), ('F5', 1), ('C5', 1),
        ('D5', 1), ('F5', 1), ('A5', 1.5), ('G5', .5),
        ('F5', 1), ('D5', 1), ('Bb4', 1), ('D5', 1),
        ('C5', 1.5), ('D5', .5), ('E5', 1), ('G5', 1),
        ('A5', 1), ('C6', 1), ('A5', 1), ('F5', 1),
        ('E5', 1.5), ('F5', .5), ('E5', 1), ('C5', 1),
        ('D5', 1), ('F5', 1), ('Bb5', 1), ('A5', .5), ('G5', .5),
        ('G5', 2), ('E5', 1), ('C5', 1),
    ])
    second, _ = seq([
        ('C6', 1.5), ('Bb5', .5), ('A5', 1), ('F5', 1),
        ('F5', 1), ('A5', 1), ('D6', 1.5), ('C6', .5),
        ('Bb5', 1), ('A5', 1), ('G5', 1), ('F5', 1),
        ('E5', 1.5), ('F5', .5), ('G5', 2),
        ('A5', 1), ('G5', 1), ('F5', 1), ('C5', 1),
        ('E5', 1), ('C5', 1), ('A4', 2),
        ('Bb4', 1), ('D5', 1), ('F5', 1), ('E5', 1),
        ('F5', 3), ('-', 1),
    ], 32)
    k, _s, h = drums(16, kick_beats=(0,), snare_beats=(), hats=True, fill_every=0)
    return render_track(92, 64, [
        (first + second, lead(0.5, 0.2, 0.45), 0.11),
        (arpeggio(chords, 4, 0.5, (0, 1, 2, 1)), pluck(0.25, 0.18), 0.05),
        (bass_line(chords, 'calm'), bass_voice, 0.28),
        (k, kick, 0.18), (h, hat, 0.03),
    ], tail=1.5)


def puzzle_theme():
    chords = ['Am', 'F', 'C', 'G', 'Am', 'F', 'G', 'E'] * 2
    melody, _ = seq([
        ('E5', 2), ('A5', 1), ('G5', 1),
        ('F5', 1.5), ('E5', .5), ('C5', 2),
        ('E5', 1), ('G5', 1), ('C6', 1), ('B5', 1),
        ('D5', 3), ('-', 1),
        ('A5', 1), ('C6', 1), ('B5', 1), ('A5', 1),
        ('F5', 1.5), ('G5', .5), ('A5', 2),
        ('G5', 1), ('F5', 1), ('E5', 1), ('D5', 1),
        ('E5', 2), ('G#5', 1), ('B5', 1),
        ('-', 4), ('-', 4), ('-', 4), ('-', 4),
        ('C6', 1), ('B5', 1), ('A5', 1), ('E5', 1),
        ('F5', 2), ('A5', 2),
        ('G5', 1), ('E5', 1), ('D5', 1), ('B4', 1),
        ('E5', 3), ('-', 1),
    ])
    k, s, h = drums(16, kick_beats=(0, 2.5), snare_beats=(2,), hats=True, fill_every=8)
    return render_track(104, 64, [
        (melody, lead(0.125, 0.15, 0.5), 0.10),
        (arpeggio(chords, 4, 0.25, (0, 1, 2, 1)), pluck(0.5, 0.06), 0.06),
        (bass_line(chords, 'pulse'), bass_voice, 0.26),
        (k, kick, 0.22), (s, snare, 0.07), (h, hat, 0.035),
    ])


# ----------------------------------------------------------------- sfx

def tone_seq(notes, duty=0.5, gap=0.0, decay=0.05, sustain=0.5, voice='square'):
    parts = []
    for note, dur in notes:
        n = int(dur * RATE)
        f = freq(note) if isinstance(note, str) else note
        w = square(f, n, duty) if voice == 'square' else (
            triangle(f, n) if voice == 'tri' else sine(f, n))
        parts.append(w * envelope(n, 0.002, decay, sustain, min(0.03, dur / 2)))
        if gap:
            parts.append(np.zeros(int(gap * RATE)))
    return np.concatenate(parts)


def sweep(f0, f1, dur, duty=0.5, voice='square', curve=1.0):
    n = int(dur * RATE)
    t = np.linspace(0, 1, n) ** curve
    f = f0 + (f1 - f0) * t
    phase = np.cumsum(f) / RATE
    if voice == 'square':
        w = np.where((phase % 1.0) < duty, 1.0, -1.0)
    elif voice == 'tri':
        w = 4.0 * np.abs((phase % 1.0) - 0.5) - 1.0
    else:
        w = np.sin(2 * math.pi * phase)
    return w


def sfx():
    out = {}
    # Footstep: a soft, short scuff.
    n = int(0.05 * RATE)
    t = np.arange(n) / RATE
    out['step'] = (noise(n, 0.25) * np.exp(-t * 70) * 0.5
                   + triangle(95, n) * np.exp(-t * 90) * 0.35)
    # Dialogue letter blip.
    out['talk'] = tone_seq([('A5', 0.035)], 0.5, decay=0.02, sustain=0.3) * 0.35
    # Menu cursor / button tap.
    out['click'] = tone_seq([('E6', 0.03), ('B6', 0.03)], 0.25, decay=0.02, sustain=0.4) * 0.35
    # Confirm / open.
    out['confirm'] = tone_seq([('C6', 0.06), ('G6', 0.10)], 0.25) * 0.4
    # Back / close.
    out['back'] = tone_seq([('G5', 0.06), ('C5', 0.09)], 0.25) * 0.35
    # Talk to someone: "!" pop.
    out['npc'] = tone_seq([('E5', 0.05), ('A5', 0.05), ('E6', 0.09)], 0.5) * 0.35
    # Door: footstep thump + rising whoosh.
    n = int(0.32 * RATE)
    t = np.arange(n) / RATE
    whoosh = noise(n, 0.08) * np.sin(math.pi * t / t[-1]) * 0.5
    thump = sweep(160, 60, 0.12, voice='tri')
    thump = np.concatenate([thump * np.linspace(1, 0, len(thump)), np.zeros(n - len(thump))])
    out['door'] = (whoosh + thump * 0.6) * 0.6
    # Locked door / blocked.
    out['bump'] = np.concatenate([
        sweep(140, 90, 0.07, 0.5) * np.linspace(1, 0.2, int(0.07 * RATE)),
        np.zeros(int(0.03 * RATE)),
        sweep(120, 70, 0.09, 0.5) * np.linspace(1, 0, int(0.09 * RATE)),
    ]) * 0.25
    # Correct answer.
    out['correct'] = tone_seq([('C6', 0.06), ('E6', 0.06), ('G6', 0.06), ('C7', 0.16)],
                              0.25, decay=0.04, sustain=0.6) * 0.35
    # Wrong answer.
    out['wrong'] = tone_seq([(220, 0.12), (165, 0.22)], 0.25, decay=0.05, sustain=0.7) * 0.3
    # Pick up / drop a code block.
    out['pick'] = sweep(600, 1100, 0.06, 0.5) * np.linspace(1, 0, int(0.06 * RATE)) * 0.25
    out['drop'] = sweep(900, 450, 0.07, 0.5) * np.linspace(1, 0, int(0.07 * RATE)) * 0.25
    # Computer / map open.
    out['open'] = tone_seq([('C5', 0.04), ('G5', 0.04), ('C6', 0.04), ('E6', 0.08)], 0.125) * 0.3
    # Task complete: a short jingle.
    jingle = tone_seq([('G5', .09), ('C6', .09), ('E6', .09), ('G6', .09), ('-' if False else 'E6', .09), ('G6', .35)],
                      0.25, decay=0.06, sustain=0.55)
    harm = tone_seq([('E5', .09), ('G5', .09), ('C6', .09), ('E6', .09), ('C6', .09), ('E6', .35)],
                    0.5, decay=0.06, sustain=0.5)
    out['task_done'] = (jingle * 0.3 + harm * 0.15)
    # Level complete: a fanfare.
    mel = tone_seq([('C5', .12), ('C5', .12), ('C5', .12), ('C5', .36), ('Ab4', .36), ('Bb4', .36),
                    ('C5', .2), ('Bb4', .12), ('C5', .9)], 0.25, decay=0.08, sustain=0.6)
    har = tone_seq([('E4', .12), ('E4', .12), ('E4', .12), ('E4', .36), ('C4', .36), ('D4', .36),
                    ('E4', .2), ('D4', .12), ('E4', .9)], 0.5, decay=0.08, sustain=0.5)
    bas = tone_seq([('C3', .72), ('Ab2', .36), ('Bb2', .36), ('C3', 1.22)], voice='tri',
                   decay=0.05, sustain=0.8)
    m = max(len(mel), len(har), len(bas))
    pad = lambda x: np.concatenate([x, np.zeros(m - len(x))])
    out['level_done'] = pad(mel) * 0.28 + pad(har) * 0.14 + pad(bas) * 0.3
    # Pause.
    out['pause'] = tone_seq([('E6', 0.05), ('-' if False else 'C6', 0.05), ('E6', 0.05), ('C6', 0.08)],
                            0.5, decay=0.02, sustain=0.4) * 0.3
    return out


# ----------------------------------------------------------------- files

def write_wav(path: str, samples: np.ndarray, peak: float = 0.89):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    top = np.max(np.abs(samples))
    if top > 0:
        samples = samples / top * peak
    data = (np.clip(samples, -1, 1) * 32767).astype('<i2')
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data.tobytes())
    print(f'{os.path.relpath(path, ROOT):28s} {len(samples) / RATE:6.2f}s')


def main():
    write_wav(os.path.join(ROOT, 'music', 'town.wav'), town_theme(), 0.7)
    write_wav(os.path.join(ROOT, 'music', 'indoor.wav'), indoor_theme(), 0.6)
    write_wav(os.path.join(ROOT, 'music', 'puzzle.wav'), puzzle_theme(), 0.6)
    levels = {'step': 0.35, 'talk': 0.45, 'click': 0.5}
    for name, samples in sfx().items():
        write_wav(os.path.join(ROOT, 'sfx', f'{name}.wav'), samples, levels.get(name, 0.8))


if __name__ == '__main__':
    main()
