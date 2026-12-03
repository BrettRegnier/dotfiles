#!/usr/bin/env bash
set -euo pipefail

CONF="$HOME/.config/ghostty/cursor-effects.conf"
SHADER_LINE="custom-shader = ~/.config/ghostty/shaders/cursor_lightning.glsl"

mkdir -p "$(dirname "$CONF")"

if grep -qE '^[[:space:]]*custom-shader[[:space:]]*=.*cursor_lightning' "$CONF" 2>/dev/null; then
    # Disable: drop the shader line so Ghostty recompiles without the effect.
    printf '# Cursor lightning disabled (toggle with SUPER+SHIFT+L)\n' > "$CONF"
    echo "Cursor lightning: off"
else
    # Enable.
    {
        printf '# Cursor lightning enabled (toggle with SUPER+SHIFT+L)\n'
        printf '%s\n' "$SHADER_LINE"
        printf 'custom-shader-animation = always\n'
    } > "$CONF"
    echo "Cursor lightning: on"
fi

# Ghostty only recompiles custom shaders when the configured path changes.
pkill -SIGUSR2 -x ghostty 2>/dev/null || true
