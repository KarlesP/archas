# Neovim

Key maps and plugin choice follow [ThePrimeagen's public setup](https://github.com/ThePrimeagen/init.lua). File templates and project generators are ARCHAS additions. The Lua files carry no comments; the notes are here. The key list is in the [main README](../../README.md#neovim), and inside Neovim under Space ?.

| File | What it does |
|---|---|
| `init.lua` | Loads the modules below |
| `lua/archas/set.lua` | Options |
| `lua/archas/remap.lua` | Key maps. Leader is Space |
| `lua/archas/plugins.lua` | Plugins, managed by lazy.nvim, and their key maps |
| `lua/archas/lsp.lua` | Language servers |
| `lua/archas/hints.lua` | The key reminder line and the key list pop-up |
| `lua/archas/templates.lua` | File templates |
| `lua/archas/projects.lua` | Project generators |
| `colors/archas.lua` | The ARCHAS colour scheme |
| `tests/check.lua` | Self-check for the config |

## Notes per file

**Options.** Undo history is kept on disk; swap and backup files are off. The built-in file explorer (Space p v) shows no banner.

**Key maps.** Space q exits with a confirmation: it asks to save instead of refusing when there are unsaved changes. J and K in visual mode move the selected lines and keep their indentation. Joining, scrolling and searching keep the cursor where it is. Plugin key maps live next to each plugin in `plugins.lua`.

**Plugins.** Versions are pinned in `lazy-lock.json`: `:Lazy restore` installs exactly those, `:Lazy update` moves them forward. There are no background update checks; plugins change only when asked to. The theme plugin loads before the others, so they pick up its colours. File-type icons are drawn with the terminal's Nerd Font.

**Colours.** The colour scheme is Tokyo Night in its "night" style, set in `plugins.lua`. For the ARCHAS forest palette instead, run `:colorscheme archas`; it uses the same values as the bar, terminal and menu.

**Language servers.** They use Neovim's built-in client. The servers themselves are installed by `install.sh`; one that is missing is skipped without an error. Built in already: K hover, `grn` rename, `gra` code action, `grr` references, `gri` implementation.

**Key reminders.** A one-line strip at the top shows only how to leave and where the full list is. It takes the place of the tab bar, so the tab number is shown at its right end. Space ? opens the full list in a floating window; q or Esc closes it, and a list taller than the screen scrolls inside the window.

**File templates.** A new file is filled from `templates/skeleton.<extension>` when one exists. Add a template by dropping a file there; no code change is needed. Placeholders: `{{name}}` is the file name without extension, `{{date}}` is today. A `%` in a file name is taken literally.

**Project generators.** Space p n picks a cookiecutter template from `cookiecutters/` and creates a new project from it. Add one by dropping a cookiecutter folder there. The folder name you type is passed as an argument, never through a shell. Cookiecutter asks its questions in the Neovim window.

## Self-check

```bash
nvim --headless -c "luafile ~/.config/nvim/tests/check.lua" -c "qa!"
```

It opens the key list pop-up and exercises save and save as on real files.
