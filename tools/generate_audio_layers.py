#!/usr/bin/env python3
"""Generate staggered, quieter IKUN layers for the revolutionary movement FMOD event."""

from __future__ import annotations

import argparse
import sys
import wave
from array import array
from pathlib import Path


LAYER_SETTINGS = {
    "item_revolutionary_movement_angry_crowd_01.wav": {
        "gain_db": -12.0,
        "delay_ms": 70,
        "speed": 1.04,
    },
    "item_revolutionary_movement_angry_crowd_02.wav": {
        "gain_db": -14.0,
        "delay_ms": 150,
        "speed": 1.08,
    },
    "item_revolutionary_movement_angry_crowd_teens_01.wav": {
        "gain_db": -16.0,
        "delay_ms": 230,
        "speed": 1.12,
    },
    "item_revolutionary_movement_angry_crowd_teens_02.wav": {
        "gain_db": -18.0,
        "delay_ms": 320,
        "speed": 1.16,
    },
}


def read_pcm16(path: Path) -> tuple[wave._wave_params, array]:
    with wave.open(str(path), "rb") as audio:
        params = audio.getparams()
        if params.sampwidth != 2:
            raise ValueError(f"{path} must be 16-bit PCM")
        samples = array("h")
        samples.frombytes(audio.readframes(params.nframes))
    if sys.byteorder != "little":
        samples.byteswap()
    return params, samples


def write_pcm16(path: Path, params: wave._wave_params, samples: array) -> None:
    output = array("h", samples)
    if sys.byteorder != "little":
        output.byteswap()
    with wave.open(str(path), "wb") as audio:
        audio.setparams(params)
        audio.writeframes(output.tobytes())


def generate_layer(
    source_params: wave._wave_params,
    source: array,
    template_path: Path,
    gain_db: float,
    delay_ms: int,
    speed: float,
) -> None:
    template_params, _ = read_pcm16(template_path)
    if (
        source_params.framerate != template_params.framerate
        or source_params.nchannels != template_params.nchannels
    ):
        raise ValueError(f"Format mismatch between source and {template_path}")

    channels = source_params.nchannels
    source_frames = source_params.nframes
    target_frames = template_params.nframes
    delay_frames = round(template_params.framerate * delay_ms / 1000)
    gain = 10 ** (gain_db / 20)
    output = array("h", [0]) * (target_frames * channels)

    for target_frame in range(delay_frames, target_frames):
        source_position = (target_frame - delay_frames) * speed
        source_frame = int(source_position)
        if source_frame >= source_frames:
            break
        next_frame = min(source_frame + 1, source_frames - 1)
        fraction = source_position - source_frame

        for channel in range(channels):
            first = source[source_frame * channels + channel]
            second = source[next_frame * channels + channel]
            value = (first + (second - first) * fraction) * gain
            output[target_frame * channels + channel] = max(
                -32768, min(32767, round(value))
            )

    write_pcm16(template_path, template_params, output)
    print(
        f"Generated {template_path.name}: "
        f"{gain_db:.0f} dB, {delay_ms} ms delay, {speed:.2f}x speed"
    )


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--target-dir", type=Path, required=True)
    args = parser.parse_args()

    source_params, source = read_pcm16(args.source)
    if (
        source_params.framerate != 48000
        or source_params.nchannels != 2
        or source_params.sampwidth != 2
    ):
        raise ValueError("Source must be 48 kHz, stereo, 16-bit PCM")

    for filename, settings in LAYER_SETTINGS.items():
        target_path = args.target_dir / filename
        if not target_path.is_file():
            raise FileNotFoundError(target_path)
        generate_layer(source_params, source, target_path, **settings)


if __name__ == "__main__":
    main()
