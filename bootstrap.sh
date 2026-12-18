#!/usr/bin/env bash
# Set up this Emacs config on a (new) Mac.
#
#   git clone https://github.com/zev/emacs.d.git ~/projects/emacs.d
#   ~/projects/emacs.d/bootstrap.sh
#
# Safe to re-run.  Steps:
#   1. Homebrew: emacs, git, ripgrep, fd + the fonts nano uses
#   2. Symlink init.el / early-init.el into ~/.emacs.d (old files are backed up)
#   3. ruby-lsp for eglot (if a Ruby is installed)
#   4. Headless Emacs run: installs all packages, clones nano-emacs,
#      builds the tree-sitter grammars and byte-compiles user-lisp/
#
# Options:  --no-brew   skip step 1      --no-ruby   skip step 3
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
EMACS_DIR="${EMACS_DIR:-$HOME/.emacs.d}"
DO_BREW=1
DO_RUBY=1
for arg in "$@"; do
  case "$arg" in
    --no-brew) DO_BREW=0 ;;
    --no-ruby) DO_RUBY=0 ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

# --- 1. Homebrew packages ----------------------------------------------------
if [[ $DO_BREW == 1 && "$(uname)" == Darwin ]]; then
  if ! command -v brew >/dev/null; then
    echo "Homebrew is not installed. Install it from https://brew.sh, then re-run." >&2
    exit 1
  fi
  say "Installing Homebrew packages"
  brew install emacs git ripgrep fd
  brew install --cask font-roboto-mono font-fira-code || true

  # A tree-sitter upgrade can leave Emacs linked to a library that no longer
  # exists (dyld "Library not loaded").  Reinstalling relinks it.
  if ! emacs --version >/dev/null 2>&1; then
    say "Emacs won't start (stale library link?), reinstalling it"
    brew upgrade emacs || brew reinstall emacs
  fi
fi

command -v emacs >/dev/null || { echo "emacs not found on PATH" >&2; exit 1; }
emacs --version | head -1

# --- 2. Link the config into ~/.emacs.d ----------------------------------------
if [[ "$(cd "$EMACS_DIR" 2>/dev/null && pwd -P)" == "$REPO" ]]; then
  say "Repo is $EMACS_DIR itself, nothing to link"
else
  say "Linking config into $EMACS_DIR"
  mkdir -p "$EMACS_DIR"
  stamp="$(date +%Y%m%d-%H%M%S)"
  for f in init.el early-init.el; do
    target="$EMACS_DIR/$f"
    if [[ -L "$target" && "$(readlink "$target")" == "$REPO/$f" ]]; then
      echo "  $f already linked"
      continue
    fi
    if [[ -e "$target" || -L "$target" ]]; then
      mv "$target" "$target.bak-$stamp"
      echo "  backed up old $f -> $f.bak-$stamp"
    fi
    ln -s "$REPO/$f" "$target"
    echo "  $target -> $REPO/$f"
  done
fi

if [[ ! -e "$EMACS_DIR/local.el" ]]; then
  cp "$REPO/local.example.el" "$EMACS_DIR/local.el"
  echo "  created $EMACS_DIR/local.el (private settings, not in git)"
fi

# --- 3. Ruby language server ---------------------------------------------------
if [[ $DO_RUBY == 1 ]] && command -v gem >/dev/null; then
  if [[ "$(command -v gem)" == /usr/bin/gem ]]; then
    echo "Only the system Ruby found; skipping ruby-lsp (install rbenv + a Ruby, then re-run)."
  elif ! command -v ruby-lsp >/dev/null; then
    say "Installing ruby-lsp"
    gem install ruby-lsp
    command -v rbenv >/dev/null && rbenv rehash
  fi
fi

# --- 4. First run, headless ------------------------------------------------------
say "Installing Emacs packages, nano-emacs and tree-sitter grammars (takes a minute)"
emacs --batch --init-directory "$EMACS_DIR/" \
  -l "$EMACS_DIR/early-init.el" \
  --eval "(package-initialize)" \
  -l "$EMACS_DIR/init.el" \
  --eval "(let ((treesit-auto-install-grammar 'always))
            (dolist (spec '((ruby-ts-mode . ruby) (dockerfile-ts-mode . dockerfile)))
              (require (car spec))
              (unless (treesit-ensure-installed (cdr spec))
                (message \"!! grammar %s not installed\" (cdr spec)))))" \
  --eval "(prepare-user-lisp)" \
  --eval "(message \"==> Emacs setup OK\")"

say "Done. Start Emacs."
echo "Private settings: $EMACS_DIR/local.el"
