#!/usr/bin/env bash

set -Eeuo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
COMPONENTS=(sway ide terminal tmuxinator llm oh-my-zsh fonts systemd)
MODE=install

usage() {
  echo "Usage: $0 [--check | --dry-run] [component ...]"
  echo "Components: ${COMPONENTS[*]}"
}

parse_args() {
  local -a selected=()
  while (($#)); do
    case "$1" in
    --check)
      [[ "$MODE" == install ]] || {
        echo "Choose only one mode" >&2
        return 2
      }
      MODE=check
      ;;
    --dry-run)
      [[ "$MODE" == install ]] || {
        echo "Choose only one mode" >&2
        return 2
      }
      MODE=dry-run
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    --*)
      echo "Unknown option: $1" >&2
      usage >&2
      return 2
      ;;
    *) selected+=("$1") ;;
    esac
    shift
  done
  if ((${#selected[@]})); then
    set -- "${selected[@]}"
  else
    set -- "${COMPONENTS[@]}"
  fi
  SELECTED_COMPONENTS=("$@")
}

declare -a SELECTED_COMPONENTS=()

backup_target() {
  local target="$1" relative backup
  relative="${target#"$HOME"/}"
  backup="$BACKUP_DIR/$relative"
  mkdir -p "$(dirname "$backup")"
  mv "$target" "$backup"
  echo "Backed up: $target -> $backup"
}

link() {
  local source="$1"
  local target="$2"

  if [[ ! -e "$source" && ! -L "$source" ]]; then
    echo "Missing source, skipping: $source"
    if [[ "$MODE" == check ]]; then CHECK_FAILED=1; fi
    return
  fi

  if [[ "$MODE" == check ]]; then
    if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
      echo "OK: $target"
      return
    fi
    echo "Needs link: $target -> $source"
    CHECK_FAILED=1
    return
  fi

  if [[ "$MODE" == dry-run ]]; then
    if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
      echo "Already linked: $target"
    elif [[ -e "$target" || -L "$target" ]]; then
      echo "Would back up: $target -> $BACKUP_DIR/${target#"$HOME"/}"
      echo "Would link: $target -> $source"
    else
      echo "Would link: $target -> $source"
    fi
    return
  fi

  mkdir -p "$(dirname "$target")"

  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    echo "Already linked: $target"
    return
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    backup_target "$target"
  fi

  ln -s "$source" "$target"
  echo "Linked: $target -> $source"
}

install_sway() {
  # Sway desktop configuration
  link \
    "$DOTFILES_DIR/mako" \
    "$HOME/.config/mako"

  link \
    "$DOTFILES_DIR/sway" \
    "$HOME/.config/sway"

  link \
    "$DOTFILES_DIR/waybar" \
    "$HOME/.config/waybar"

  link \
    "$DOTFILES_DIR/fuzzel" \
    "$HOME/.config/fuzzel"
}

install_ide() {
  link \
    "$DOTFILES_DIR/neovim" \
    "$HOME/.config/nvim"
}

install_terminal() {
  # Terminal and shell configuration
  link \
    "$DOTFILES_DIR/alacritty" \
    "$HOME/.config/alacritty"

  link \
    "$DOTFILES_DIR/tmux/.tmux.conf" \
    "$HOME/.tmux.conf"

  link \
    "$DOTFILES_DIR/zsh/.zshrc" \
    "$HOME/.zshrc"
}

install_tmuxinator() {
  # Tmuxinator projects
  link \
    "$DOTFILES_DIR/tmuxinator" \
    "$HOME/.config/tmuxinator"
}

install_llm() {
  # Shared Coding Harness
  link \
    "$DOTFILES_DIR/llm" \
    "$HOME/.config/llm"

  # Codex Entry Point
  link \
    "$HOME/.config/llm/AGENTS.md" \
    "$HOME/.codex/AGENTS.md"

  # Claude Code Entry Point
  link \
    "$HOME/.config/llm/AGENTS.md" \
    "$HOME/.claude/CLAUDE.md"

  # Install Agent Skills
  if [[ -d "$HOME/.config/llm/skills" ]]; then
    for skill in "$HOME/.config/llm/skills/"*/; do
      [[ -d "$skill" ]] || continue

      name=$(basename "$skill")

      link "$skill" "$HOME/.agents/skills/$name"
      link "$skill" "$HOME/.claude/skills/$name"
    done
  fi

  # Project harness CLI
  link \
    "$HOME/.config/llm/skills/project-harness/scripts/project-harness.sh" \
    "$HOME/.local/bin/project-harness"
}

install_oh_my_zsh() {
  # Oh My Zsh custom content
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    link \
      "$DOTFILES_DIR/oh-my-zsh/custom" \
      "$HOME/.oh-my-zsh/custom"

    link \
      "$DOTFILES_DIR/oh-my-zsh/themes" \
      "$HOME/.oh-my-zsh/themes"

    link \
      "$DOTFILES_DIR/oh-my-zsh/completions" \
      "$HOME/.oh-my-zsh/completions"
  else
    echo "Oh My Zsh is not installed; skipping Oh My Zsh links"
  fi
}

install_fonts() {
  # Fonts
  link \
    "$DOTFILES_DIR/fonts" \
    "$HOME/.local/share/fonts/dotfiles"

  # Refresh the font cache
  if [[ "$MODE" == install ]] && command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$HOME/.local/share/fonts/dotfiles"
    echo "Font cache refreshed"
  fi
}

install_systemd_units() {
  link \
    "$DOTFILES_DIR/systemd/keepass-sync.service" \
    "$HOME/.config/systemd/user/keepass-sync.service"

  link \
    "$DOTFILES_DIR/systemd/keepass-sync.timer" \
    "$HOME/.config/systemd/user/keepass-sync.timer"

  link \
    "$DOTFILES_DIR/systemd/scripts/keepass-sync.sh" \
    "$HOME/.local/bin/keepass-sync"

  link \
    "$DOTFILES_DIR/systemd/obsidian-sync@.service" \
    "$HOME/.config/systemd/user/obsidian-sync@.service"
}

install_component() {
  case "$1" in
  sway) install_sway ;;
  ide) install_ide ;;
  terminal) install_terminal ;;
  tmuxinator) install_tmuxinator ;;
  llm) install_llm ;;
  oh-my-zsh) install_oh_my_zsh ;;
  fonts) install_fonts ;;
  systemd) install_systemd_units ;;
  *)
    echo "Unknown component: $1" >&2
    return 1
    ;;
  esac
}

CHECK_FAILED=0
parse_args "$@"

echo "Installing dotfiles from:"
echo "  $DOTFILES_DIR"
echo

for component in "${SELECTED_COMPONENTS[@]}"; do
  install_component "$component"
done

if [[ "$MODE" == check && $CHECK_FAILED -ne 0 ]]; then
  echo "Installation check failed." >&2
  exit 1
fi

if [[ "$MODE" != install ]]; then
  echo "${MODE^} complete."
  exit 0
fi

echo

if [[ -d "$BACKUP_DIR" ]]; then
  echo "Existing files were backed up to:"
  echo "  $BACKUP_DIR"
fi

echo "Dotfiles installation complete."
