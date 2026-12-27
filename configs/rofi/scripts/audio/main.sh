#!/usr/bin/env bash

## Rofi: audio device / volume menu (PipeWire via pactl).
## Usage: main.sh output | input

mode="${1:-output}"
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

export AUDIO_MODE="${mode}"

exec rofi \
  -show audio \
  -modi "audio:${dir}/mode.sh" \
  -theme "${dir}/style.rasi" \
  -no-custom
