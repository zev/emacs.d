emacs.d
=======

My Emacs configuration: Emacs 31 + [N Λ N O](https://github.com/rougier/nano-emacs)
look, vertico/orderless/consult/embark completion (the ido/smex replacement),
corfu/cape in-buffer completion, eglot + ruby-lsp, org-roam, magit and elfeed.

New machine
-----------

    git clone https://github.com/zev/emacs.d.git ~/projects/emacs.d
    ~/projects/emacs.d/bootstrap.sh

`bootstrap.sh` (safe to re-run):

1. `brew install emacs git ripgrep fd`, plus the Roboto Mono and Fira Code fonts nano uses
2. symlinks `init.el` and `early-init.el` into `~/.emacs.d` (existing files are
   renamed to `*.bak-<timestamp>`), and creates `~/.emacs.d/local.el`
3. `gem install ruby-lsp` if a non-system Ruby is installed
4. runs Emacs headless once: installs every package, clones nano-emacs into
   `~/.emacs.d/site-lisp/`, builds the Ruby and Dockerfile tree-sitter grammars,
   and byte-compiles `user-lisp/`

Options: `--no-brew`, `--no-ruby`. Set `EMACS_DIR` to install somewhere other
than `~/.emacs.d`.

Without the script, cloning straight into `~/.emacs.d` also works: on first
start, every package declared with `:ensure t` installs itself and nano-emacs
gets cloned.

Layout
------

| File                         | What                                                       |
|------------------------------|------------------------------------------------------------|
| `init.el`                    | package archives, loads the modules below in order         |
| `early-init.el`              | startup GC and frame tweaks                                |
| `user-lisp/zb-mac.el`        | Cmd=Meta, PATH for GUI Emacs (Homebrew, rbenv shims)        |
| `user-lisp/zb-defaults.el`   | save hooks, windmove, TAB completes                        |
| `user-lisp/zb-commands.el`   | small M-x helpers kept from the old config                 |
| `user-lisp/zb-nano.el`       | clones and loads nano-emacs                                |
| `user-lisp/zb-completion.el` | vertico (ido-style paths, `C-d` opens Dired), orderless, marginalia, consult, embark, corfu, cape, tempel |
| `user-lisp/zb-ruby.el`       | ruby-ts-mode, eglot + ruby-lsp, `zb/ri`, `zb/rename-symbol-in-defun` |
| `user-lisp/zb-org.el`        | org-roam, org-roam-ui, org-transclusion                    |
| `user-lisp/zb-apps.el`       | magit, markdown, elfeed, ement, themes                     |
| `local.example.el`           | template for the private `~/.emacs.d/local.el`             |

`user-lisp/` is Emacs 31's [user Lisp directory](https://www.gnu.org/software/emacs/manual/html_node/emacs/User-Lisp-Directory.html)
(`user-lisp-directory`, pointed at this repo in `early-init.el`). At
startup Emacs adds it to `load-path`, byte-compiles any file that changed
(the `.elc` files are gitignored) and loads autoloads. To force a full rebuild:
`C-u M-x prepare-user-lisp`.

Private settings
----------------

Anything personal or machine-specific (name, email, other note directories)
goes in `~/.emacs.d/local.el`. It isn't in this repo and is loaded before
the modules. Passwords and tokens go in `~/.authinfo.gpg`. Customize writes to
`~/.emacs.d/custom.el`, also outside git.

After upgrading Emacs
---------------------

Packages compiled by an older Emacs can break in odd ways (e.g. marginalia's
`void-function compat--seconds-to-string`). Run `M-x package-recompile-all`
and restart.

If Emacs won't start with `dyld: Library not loaded: ...libtree-sitter...`,
Homebrew upgraded tree-sitter underneath it: run `brew upgrade emacs` (or
`brew reinstall emacs`).
