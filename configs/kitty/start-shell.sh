#!/bin/sh
# Show a random Pokémon when Kitty opens a window, then start the user shell.
if command -v pokemon-colorscripts >/dev/null 2>&1; then
  pokemon-colorscripts -r
fi

exec "${SHELL:-/bin/zsh}"
