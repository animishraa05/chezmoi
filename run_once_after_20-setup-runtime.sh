#!/usr/bin/env bash
# Post-apply setup: the bits chezmoi cannot manage because they are
# generated, downloaded, or machine-specific.
#
# Runs once, after chezmoi has written the dotfiles.

set -euo pipefail

log() { echo "--> $*"; }

# --- 1. qutebrowser .env -----------------------------------------------------
# Only copy if the repo and example actually exist (avoid aborting fresh installs).
QUTE_ENV="$HOME/.config/qutebrowser/.env"
QUTE_EXAMPLE="$HOME/.config/qutebrowser/.env.example"

if [[ -f "$QUTE_ENV" ]]; then
    log "qutebrowser .env already present"
elif [[ -f "$QUTE_EXAMPLE" ]]; then
    cp "$QUTE_EXAMPLE" "$QUTE_ENV"
    log "created qutebrowser .env from .env.example"
    log ">>> EDIT IT: set SCREENSHORT_DIR, DOWNLOAD_DIR, GITHUB_USERNAME, HOMEPAGE"
else
    log "skipping qutebrowser .env (no .env.example found)"
fi

# --- 2. qutebrowser spellcheck dictionary ------------------------------------
DICT_DIR="$HOME/.local/share/qutebrowser/qtwebengine_dictionaries"

if [[ -d "$HOME/.config/qutebrowser" ]]; then
    if [[ -n "$(find "$DICT_DIR" -name 'en-*.bdic' 2>/dev/null || true)" ]]; then
        log "qutebrowser en-US dictionary already present"
    else
        mkdir -p "$DICT_DIR"
        found=""
        for candidate in \
            "$HOME/.config/vesktop/sessionData/Dictionaries" \
            "$HOME/.config/thorium/Dictionaries" \
            "$HOME/.config/obsidian/Dictionaries"; do
            [[ -d "$candidate" ]] || continue
            bdic=$(find "$candidate" -maxdepth 1 -name 'en-US*.bdic' 2>/dev/null | head -1 || true)
            if [[ -n "$bdic" ]]; then
                cp "$bdic" "$DICT_DIR/"
                found=$(basename "$bdic")
                break
            fi
        done

        if [[ -n "$found" ]]; then
            log "installed qutebrowser dictionary from local Chromium app: $found"
        else
            log "no local .bdic found; skipping spellcheck dictionary"
        fi
    fi
fi

# --- 3. User systemd timers (0 MiB idle wallpaper rotation) ------------------
if command -v systemctl >/dev/null && [[ -f "$HOME/.config/systemd/user/wallpaper-rotate.timer" ]]; then
    systemctl --user daemon-reload || true
    systemctl --user enable --now wallpaper-rotate.timer || \
        log ">>> could not enable wallpaper-rotate.timer yet (run after starting user session)"
    log "enabled wallpaper-rotate.timer"
fi

# --- 4. tmux plugins (TPM) ---------------------------------------------------
TPM_DIR="$HOME/.tmux/plugins/tpm"

if [[ -d "$TPM_DIR" ]]; then
    log "TPM already installed"
else
    log "cloning tpm"
    git clone -q --depth 1 \
        https://github.com/tmux-plugins/tpm.git "$TPM_DIR"

    if [[ -f "$HOME/.tmux.conf" ]] && grep -q "@plugin" "$HOME/.tmux.conf"; then
        log "installing plugins declared in .tmux.conf"
        "$TPM_DIR/bin/install_plugins" || \
            log ">>> some plugins failed; run '$TPM_DIR/bin/install_plugins' later"
    fi
fi

# --- 5. fish plugins ---------------------------------------------------------
if command -v fish >/dev/null && command -v fisher >/dev/null; then
    log "running fisher update"
    fish -c 'fisher update' || log ">>> fisher update reported errors"
else
    log "fisher not on PATH yet; run 'fish -c \"fisher update\"' after restarting your shell"
fi

# --- 6. Manual root-level follow-ups -----------------------------------------
log "optional root-level steps on a fresh Arch install:"
log "    sudo systemctl enable --now NetworkManager ly@tty2"
log "    sudo systemctl disable --now bluetooth.service  # if using bt-on-demand.sh"
if [[ -x "$HOME/.local/share/ollama-ondemand/install.sh" ]]; then
    log "    sudo $HOME/.local/share/ollama-ondemand/install.sh  # 0 MiB idle ollama"
fi

log "post-apply setup finished"
