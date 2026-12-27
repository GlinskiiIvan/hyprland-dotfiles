#!/usr/bin/env bash

## Rofi: Bluetooth device menu (BlueZ via bluetoothctl).

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

exec rofi \
  -show bluetooth \
  -modi "bluetooth:${dir}/mode.sh" \
  -theme "${dir}/style.rasi" \
  -no-custom
