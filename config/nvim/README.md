# Neovim configuration

A personal Lua configuration using **lazy.nvim**, Telescope, native LSP, Mason,
Treesitter, nvim-cmp, and Conform. The leader key is **Space**.

## Where to change things

| File or directory | Purpose |
| --- | --- |
| `init.lua` | Startup order; keep this small |
| `lua/configs/settings.lua` | Themes, font, clipboard, formatters, tools, parsers, search roots |
| `lua/configs/options.lua` | Neovim's built-in editor options |
| `lua/configs/mappings.lua` | Editor-only shortcuts |
| `lua/configs/autocmds.lua` | General editor event handlers |
| `lua/configs/servers.lua` | Language servers and their settings |
| `lua/configs/lazy.lua` | Plugin manager bootstrap and discovery |
| `lua/plugins/*.lua` | Plugin declarations, shortcuts, and configuration, grouped by feature |
| `lua/custom/*.lua` | Shared functionality: recent folders, theme sync, C/C++ colors, socket aliases |
| `after/ftplugin/<filetype>.lua` | Optional per-language editor overrides you add |

Options and editor mappings load first, followed by plugins and the socket alias.
Plugins in `lua/plugins/` are discovered automatically. Use dotted module names
in Lua, for example `require("configs.settings")`.

## Setup and maintenance

- Use **Neovim 0.12+** with the current Treesitter API.
- Install Git, `ripgrep` (`rg`, for text search), and preferably `fd` (for file search).
- Parser installation needs `tree-sitter` CLI **0.26.1+**, a C compiler, `tar`, and `curl`.
- `make` enables Telescope's optional native fuzzy matcher and LuaSnip's regex build.
- A Nerd Font provides the UI icons. GUI font settings apply to Neovide; terminal
  fonts are configured in the terminal itself.
- First launch bootstraps lazy.nvim. `:Lazy` manages plugins; `:Lazy sync` installs
  and updates them. The existing `.gitignore` excludes the local `lazy-lock.json`;
  remove that ignore rule and track the lockfile if you want reproducible versions.
- `:Mason` manages language tools. Servers in `configs/servers.lua` and tools in
  `configs/settings.lua` are installed automatically when LSP loads on a file.
- `:checkhealth`, `:checkhealth vim.lsp`, `:ConformInfo`, and `:messages` are useful
  when troubleshooting. After installing parsers for the first time, reopen the
  buffer to activate highlighting.

## Common shortcuts

Plugin shortcuts live beside their plugin configuration. Most have descriptions:
pause after **Space** for which-key, or use **Space f k** to search all mappings.

| Shortcut | Action |
| --- | --- |
| `Ctrl-p`, `fp`, Space `ff` | Find files |
| Space `fw` / `fc` | Search text / word under cursor |
| Space `fo` / `fh` / `fk` | Recent files / help / keymaps |
| Space `fb` | Folder browser; `Ctrl-c` enters the selected folder and remembers it |
| Space `bb` | Open buffers |
| `fu`, Space `ds` | Document symbols (with an attached LSP) |
| `Ctrl-n`, Space `e` | Toggle / focus file tree |
| `Ctrl-h/j/k/l`, `fh/fj/fk/fl` | Navigate Neovim splits and tmux panes |
| `Tab` / `Shift-Tab` | Next / previous buffer in normal mode |
| Space `x` | Close buffer while keeping the window layout |
| `gd`, `gr`, `gI`, `gD`, `K` | LSP definition, references, implementation, declaration, hover |
| Space `rn` / `ca` | Rename symbol / code action |
| Space `fm` | Format buffer or visual selection |
| Space `vf` | Toggle automatic formatting for this session |
| Space `vs` | Toggle Neovim's cursor smear |
| Space `vd` / `vl` | Line diagnostics / diagnostic list |
| Space `tt` / `td` / `tl` | Theme picker / dark / light |
| Space `dd` / `vc` | Dashboard / edit this config |
| Space `q` | Floating terminal |
| `jk` | Leave insert or terminal input mode |
| `Alt-j/k` | Move line or selection down/up |
| `af` / `if`, `ac` / `ic` | Function/class text objects in visual or operator-pending mode |
| Space `h…`, `[c` / `]c` | Git hunk actions / previous-next hunk |
| `Ctrl-d` | Start or extend a multiple-cursor selection |

In insert mode, `Tab` selects completion or advances snippets, `Shift-Tab` goes
back, `Ctrl-Space` opens completion, and `Ctrl-e` dismisses it.

### Shortcut changes worth knowing

- Space `fb` consistently opens the folder browser; buffers are Space `bb`.
- `Ctrl-u` retains native half-page scrolling; use `fu` or Space `ds` for symbols.
- In terminal input mode, `:q` is passed to the shell normally. Use `Esc` or `jk`
  before running Neovim commands.
- Space `tl` now uses the same light theme as desktop theme sync.

## Extending the config

### Add a plugin

Create `lua/plugins/my_plugin.lua`. Return a lazy.nvim specification:

```lua
return {
    "author/plugin.nvim",
    cmd = "PluginCommand",
    keys = {
        { "<leader>op", "<cmd>PluginCommand<CR>", desc = "Open my plugin" },
    },
    opts = {},
}
```

Use `opts` for ordinary `setup()` options. Use `config = function() ... end`
when setup needs extra logic. Declare dependencies explicitly. Keep plugin
keymaps in `keys` or buffer-local attach callbacks; reserve
`configs/mappings.lua` for mappings that don't depend on plugins.

### Add a language

1. Add its **LSP server name** to `lua/configs/servers.lua`, e.g. `pyright = {}`.
   Mason installs/enables the servers in this table and Neovim applies each entry
   with `vim.lsp.config()`.
2. Add its **parser name** to `settings.parsers` if it isn't there already.
3. Add its formatter chain to `settings.formatters` and the corresponding **Mason
   package names** to `settings.tools`. Server names, parser names, and package
   names may differ; use `:Mason` and `:help lspconfig-all` to look them up.

For indentation overrides, create (for example) `after/ftplugin/python.lua`:

```lua
vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.expandtab = true
```

Formatting runs on save by default. Disable it globally with
`settings.format_on_save = false`, or per buffer with
`vim.b.disable_autoformat = true`. C/C++ use clang-format without falling back to
LSP formatting on save; manual formatting still allows an LSP fallback.

Single-line comments (`//`, `#`, and similar) do not repeat when pressing Enter
or opening a new line with `o`/`O`. Block comments such as `/* ... */` still
continue with `*`. This is configured in `configs/autocmds.lua`, preserving each
filetype's block-comment rules rather than disabling comment continuation entirely.

### Project-specific settings

Trusted project-local `.nvim.lua` files are enabled (`:help 'exrc'`, `:help trust`).
For example, include an additional file-search root, even if it contains spaces:

```lua
require("configs.settings").search_dirs = { "../shared library" }
```

The old `vim.g.extra_search_dir` whitespace-separated string is also supported.
Recent folders remain in `stdpath("data") .. "/folders.txt"`, newest first,
deduplicated and limited to nine by default.

## Desktop integration and cursor animation

Theme sync reads `~/.local/state/theme` (`dark` or `light`) on startup, on desktop
`User GlobalNotify` events, and when the file's mode changes while Neovim is
unfocused. UI highlights refresh on every colorscheme change, and the pastel
semantic colors are scoped to C/C++.

Socket aliases live in `stdpath("cache") .. "/sockets/nvim_<pid>.pipe"` and are
removed on exit, allowing the existing desktop scripts to find running instances.

Neovim uses **smear-cursor.nvim**, configured in `lua/plugins/smear_cursor.lua`.
It loads automatically at startup and is enabled by default.
It animates normal-mode editing movement using buffer-aware scrolling, skips
mouse-triggered movement and command-line transitions, and does not animate
across buffers/windows. Toggle it with Space `vs` or `:SmearCursorToggle`.

Ghostty's separate terminal-wide smear is **off by default**. The desktop shortcut
**Super+Shift+L** runs `scripts/toggle-cursor-smear.sh` to toggle it and reload
Ghostty; this replaces the lightning toggle. The state lives in
`../ghostty/cursor-effects.conf`. This is a manual, terminal-wide toggle: leave it
off while using Neovim's animation to avoid overlapping effects.

The optional shader remains in `../ghostty/shaders/cursor_smear.glsl`; its timing
and distance limits are configured at the top of that file. Reload Ghostty after
the initial config change so the old always-on shader is removed.

## Lua style

Run `stylua init.lua lua` from this directory; `.stylua.toml` keeps formatting
consistent. Restart Neovim after configuration changes to check the full load order.
