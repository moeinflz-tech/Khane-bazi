from pathlib import Path
import wave

import numpy as np

SAMPLE_RATE = 22050
BPM = 60
BEAT = 60.0 / BPM
BAR = 4 * BEAT
BAR_COUNT = 8
DURATION = BAR * BAR_COUNT

root = Path(__file__).resolve().parent.parent
output_dir = root / "assets" / "audio"
output_dir.mkdir(parents=True, exist_ok=True)
output_path = output_dir / "calm_music.wav"

music = np.zeros(
    (int(DURATION * SAMPLE_RATE), 2),
    dtype=np.float64,
)


def frequency(midi_note):
    return 440.0 * (2.0 ** ((midi_note - 69) / 12.0))


def add_sound(sound, start, volume=1.0, pan=0.0):
    start_index = int(start * SAMPLE_RATE)

    if start_index >= len(music):
        return

    length = min(
        len(sound),
        len(music) - start_index,
    )

    left = np.sqrt((1.0 - pan) / 2.0)
    right = np.sqrt((1.0 + pan) / 2.0)

    music[start_index:start_index + length, 0] += (
        sound[:length] * volume * left
    )
    music[start_index:start_index + length, 1] += (
        sound[:length] * volume * right
    )


def soft_pad(note_frequency, duration):
    count = int(duration * SAMPLE_RATE)
    time = np.arange(count) / SAMPLE_RATE

    attack = np.clip(time / 1.4, 0.0, 1.0)
    release = np.clip((duration - time) / 1.4, 0.0, 1.0)
    envelope = attack * release

    tone = (
        np.sin(2 * np.pi * note_frequency * time)
        + 0.14 * np.sin(2 * np.pi * note_frequency * 2 * time)
        + 0.04 * np.sin(2 * np.pi * note_frequency * 3 * time)
    )

    return tone * envelope


def gentle_bell(note_frequency, duration):
    total_duration = duration + 1.8
    count = int(total_duration * SAMPLE_RATE)
    time = np.arange(count) / SAMPLE_RATE

    attack = 1.0 - np.exp(-time / 0.035)
    decay = np.exp(-time / 1.15)
    ending = np.clip((total_duration - time) / 0.35, 0.0, 1.0)
    envelope = attack * decay * ending

    tone = (
        np.sin(2 * np.pi * note_frequency * time)
        + 0.22
        * np.sin(2 * np.pi * note_frequency * 2 * time)
        * np.exp(-time / 0.5)
        + 0.06
        * np.sin(2 * np.pi * note_frequency * 3 * time)
        * np.exp(-time / 0.3)
    )

    return tone * envelope


# هارمونی‌های نرم؛ بدون استفاده از ملودی آهنگ شناخته‌شده
chords = [
    [48, 55, 64, 71],  # Cmaj7
    [57, 60, 64, 67],  # Am7
    [53, 57, 60, 64],  # Fmaj7
    [55, 57, 62, 67],  # Gsus2
    [52, 59, 62, 67],  # Em7
    [57, 60, 64, 67],  # Am7
    [53, 57, 60, 69],  # Fmaj7
    [48, 55, 62, 64],  # Cadd9
]

for bar_index, chord in enumerate(chords):
    start = bar_index * BAR

    for note_index, note in enumerate(chord):
        pan = -0.35 + note_index * 0.23

        add_sound(
            soft_pad(frequency(note), BAR + 1.1),
            start,
            volume=0.055,
            pan=pan,
        )


# ملودی کوتاه و خلوت؛ هر مقدار: مهره زمان، نت، مدت
melody = [
    (0.50, 76, 1.8),
    (2.50, 79, 1.2),
    (4.25, 79, 1.2),
    (5.75, 76, 1.8),
    (8.50, 72, 1.4),
    (10.00, 76, 1.6),
    (12.25, 74, 1.6),
    (14.25, 71, 1.2),
    (16.50, 71, 1.4),
    (18.00, 74, 1.4),
    (20.25, 76, 1.6),
    (22.25, 72, 1.3),
    (24.50, 69, 1.4),
    (26.00, 72, 1.6),
    (28.50, 72, 2.4),
]

for index, (start, note, duration) in enumerate(melody):
    add_sound(
        gentle_bell(frequency(note), duration),
        start,
        volume=0.16,
        pan=-0.12 if index % 2 == 0 else 0.12,
    )


# اکوی بسیار ملایم برای فضاسازی
dry = music.copy()

for delay_seconds, gain in [
    (0.19, 0.13),
    (0.33, 0.09),
    (0.49, 0.05),
]:
    delay = int(delay_seconds * SAMPLE_RATE)

    music[delay:, 0] += dry[:-delay, 1] * gain
    music[delay:, 1] += dry[:-delay, 0] * gain


# کنترل بلندی صدا و جلوگیری از صدای ناگهانی
peak = np.max(np.abs(music))

if peak > 0:
    music *= 0.72 / peak

fade_in_length = int(1.2 * SAMPLE_RATE)
fade_out_length = int(1.8 * SAMPLE_RATE)

music[:fade_in_length] *= np.linspace(
    0.0,
    1.0,
    fade_in_length,
)[:, None]

music[-fade_out_length:] *= np.linspace(
    1.0,
    0.0,
    fade_out_length,
)[:, None]

pcm = (
    np.clip(music, -1.0, 1.0) * 32767
).astype("<i2")

with wave.open(str(output_path), "wb") as wav_file:
    wav_file.setnchannels(2)
    wav_file.setsampwidth(2)
    wav_file.setframerate(SAMPLE_RATE)
    wav_file.writeframes(pcm.tobytes())

print(f"Calm music created: {output_path}")
print(f"Duration: {DURATION:.0f} seconds")
