# Dotfiles

A complete, low-idle Arch Linux desktop managed with [chezmoi](https://www.chezmoi.io/).

i3 + polybar, `ly` login manager, kitty + fish + tmux, PipeWire, and the **Vague** palette across the desktop—designed so infrequent tools consume **0 MiB when idle**.

---

## What's in here

| Area | App / Tool | Notes |
| --- | --- | --- |
| Login | `ly` | TUI display manager (`ly@tty2.service`, replaces `lightdm`) |
| WM | `i3-wm` | Vague palette, deduplicated `autostart.conf`, `picom` compositor |
| Bar | `polybar` | `aniii_colors.ini` palette (`animishraa05/minimalbar`) |
| Launcher | `rofi` | Shared `base.rasi` theme |
| Terminal / Shell | `kitty`, `fish`, `tmux` | `starship`, `fzf`, `fisher`, TPM, `tmux-sessionizer` |
| Editor | `neovim` | `lazy.nvim`, Vague colourscheme (`animishraa05/nvim`) |
| Wallpaper | `feh` + `systemd --user` timer | `wallpaper-rotate.timer` replaces `variety` (**0 MiB idle**) |
| Bluetooth | `bt-on-demand.sh` | Starts `bluetooth.service` via `pkexec` and opens `blueman-manager` (**0 MiB idle**) |
| Local LLM | `ollama-ondemand` | Socket-activated on `127.0.0.1:11434`, auto-stops after 10m idle (**0 MiB idle**) |
| AI coding | `opencode` | `opencode.jsonc` keeps only remote `context7` MCP (**0 MiB local**) |
| Notifications | `dunst` | Vague urgency colours |
| Files / Media | `yazi`, `mpv`, `yt-dlp`, `fastfetch`, `lazygit` | CLI-first workflow |
| Browser | `zen` (`user.js` only) | Credentials, history, and cache excluded via `.chezmoiignore` |

---

## Fresh Arch Linux Install

On a clean Arch system, install `git` and `chezmoi`, then apply:

```bash
sudo pacman -S --needed git chezmoi
chezmoi init --apply git@github.com:animishraa05/chezmoi.git
# (or HTTPS if SSH keys aren't set up yet:)
# chezmoi init --apply https://github.com/animishraa05/chezmoi.git
```

The apply runs two one-shot scripts automatically:

1. **`run_once_before_10-install-packages.sh`** — installs official packages via `pacman -S --needed` (`i3-wm`, `ly`, `xorg-*`, `pipewire`, `wireplumber`, `polkit-gnome`, `redshift`, `fcitx5`, `feh`, `kitty`, `fish`, `tmux`, `neovim`, `polybar`, `rofi`, `dunst`, `picom`, `networkmanager`, `blueman`, etc.) plus AUR packages (`betterlockscreen`) via `yay`/`paru` if available. Safe to re-run.
2. **`run_once_after_20-setup-runtime.sh`** — safely sets up optional `qutebrowser` `.env`/dictionary if present, enables `wallpaper-rotate.timer`, clones TPM and installs tmux plugins, and runs `fisher update`.

### Required One-Time Root Steps

After `chezmoi apply` finishes, run:

```bash
sudo systemctl enable --now NetworkManager ly@tty2
sudo ~/.local/share/ollama-ondemand/install.sh     # 0 MiB idle ollama (optional)
sudo systemctl disable --now bluetooth.service     # optional if using bt-on-demand.sh
```

Then reboot (or log out and back in) so `ly` and `i3` autostart pick everything up.

---

## Zero-Idle-Cost Design & Advice

1. **Avoid resident daemons for infrequent tasks.**
   - *Periodic* (wallpapers) → one-shot script (`wallpaper-rotate.sh`) + `systemd --user` timer (**0 MiB** instead of `variety`'s ~115 MiB Python GTK daemon).
   - *Rare UI* (Bluetooth pairing) → launch `bt-on-demand.sh` from a keybind/bar (**0 MiB** instead of `blueman-applet` + `blueman-tray`'s ~66 MiB).
   - *Network daemons* (`ollama`) → `systemd-socket-proxyd --exit-idle-time=10min` (**0 MiB** until a request hits `127.0.0.1:11434`).
2. **Watch MCP wrapper bloat.**
   - Spawning local MCP servers with `npx -y` or `uvx` keeps an extra parent process alive for the whole session (`uv` + `npm exec` alone easily burn **400+ MiB PSS**).
   - Prefer **remote HTTP MCPs** (`context7`) or direct installed binaries. Keep specialist MCPs disabled when not actively using them.
3. **Measure PSS, not RSS.**
   - `ps` RSS double-counts shared libraries. Use `smem -tk` or sum `Pss:` from `/proc/*/smaps_rollup` before optimizing anything.
4. **Don't chase tiny wins.**
   - On a 16 GiB machine, trimming `picom` (tearing) or fighting `i3`'s 25 MiB `/dev/shm` log isn't worth the UX trade-off. Focus on big wins: browser tabs, unused MCP servers, and heavy background daemons.
5. **Avoid `ly` `custom-sessions` for X11 WMs.**
   - `/etc/ly/custom-sessions/` sets `XDG_SESSION_TYPE` to `tty` or `unspecified`, not `x11`. Use `/usr/share/xsessions/` (or `~/.xinitrc`) for X11 sessions like `i3`.

---

## Daily Use

```bash
chezmoi status        # check drift between $HOME and source state
chezmoi diff          # preview pending apply changes
chezmoi re-add        # pull local edits back into chezmoi (auto-commits if configured)
chezmoi apply         # push source state into $HOME
chezmoi update        # git pull + apply on another machine
```

Adding a new config file or script:

```bash
chezmoi add ~/.config/<app>/<file>
```

> **Note:** Check `chezmoi.toml` — if `autoCommit` / `autoPush` are enabled, `chezmoi add` and `chezmoi re-add` commit and push immediately. Always check `chezmoi diff` before adding directories that might contain caches or tokens.

---

## Maintenance & Gotchas

- **Multi-repo overlap:** `i3`, `polybar` (`minimalbar`), and `nvim` also have their own GitHub repos. **Chezmoi is the single source of truth for restoring a machine**; keep the standalone repos in sync when you make larger changes.
- **Secrets & browser data:** Never commit API keys, SSH keys, or browser credentials. `.chezmoiignore` strictly limits `.config/zen/` to `user.js` only. Put shell secrets in an ignored file rather than `fish/config.fish`.
- **Hardcoded `/home/ani` paths:** A few configs still reference `/home/ani` directly. On a machine with a different username, update those paths or convert them to chezmoi templates (`.tmpl`).
- **Bootstrap idempotency:** Re-run `chezmoi state delete-bucket --bucket=scriptState && chezmoi apply` only when you intentionally want `run_once_*` scripts to execute again.
- **Keep packages lean:** When you drop a tool from your workflow (like `variety`), remove it from `run_once_before_10-install-packages.sh` too so fresh installs stay just as clean.

---

## Structure

```text
chezmoi/
├── README.md
├── .chezmoiignore                           excludes .git/.env/__pycache__/zen profile data
├── run_once_before_10-install-packages.sh   pacman + AUR bootstrap (ly, i3, pipewire, etc.)
├── run_once_after_20-setup-runtime.sh       timers, TPM, fisher, optional qutebrowser setup
├── dot_tmux.conf
├── dot_config/
│   ├── i3/            (includes wallpaper-rotate.sh & bt-on-demand.sh)
│   ├── systemd/user/  (wallpaper-rotate.{service,timer})
│   ├── opencode/      (trimmed opencode.jsonc)
│   ├── polybar/       rofi/      dunst/     kitty/
│   ├── fish/          nvim/      yazi/      fastfetch/
│   └── zen/           (user.js only)
└── dot_local/
    ├── bin/           tmux-sessionizer
    └── share/ollama-ondemand/   (socket activation units + install.sh)
```

---

## License

MIT
