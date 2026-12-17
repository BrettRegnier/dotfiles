#!/usr/bin/env bash
set -euo pipefail

CONF="$HOME/.config/ghostty/cursor-effects.conf"
SHADER_LINE="custom-shader = ~/.config/ghostty/shaders/cursor_smear.glsl"

mkdir -p "$(dirname "$CONF")"

if grep -qE '^[[:space:]]*custom-shader[[:space:]]*=.*cursor_smear' "$CONF" 2>/dev/null; then
    # Disable: drop the shader line so Ghostty recompiles without the effect.
    printf '# Cursor smear disabled (toggle with SUPER+SHIFT+L)\n' > "$CONF"
    echo "Cursor smear: off"
else
    # Enable.
    {
        printf '# Cursor smear enabled (toggle with SUPER+SHIFT+L)\n'
        printf '%s\n' "$SHADER_LINE"
        printf 'custom-shader-animation = true\n'
    } > "$CONF"
    echo "Cursor smear: on"
fi

# Ghostty only recompiles custom shaders when the configured path changes.
if ! pkill -SIGUSR2 -x ghostty; then
    printf 'Cursor smear setting saved, but Ghostty could not be reloaded. Run this on the desktop hosting Ghostty.\n' >&2
    exit 1
fi
