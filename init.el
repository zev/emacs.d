;;; init.el --- Zev's Emacs config  -*- lexical-binding: t; -*-
;;
;; Layout:
;;   init.el / early-init.el   entry points (bootstrap.sh symlinks them into ~/.emacs.d)
;;   user-lisp/zb-*.el         one file per area, loaded in order below
;;                             (Emacs 31's user-lisp-directory, set in early-init.el)
;;   local.el (not in git)     per-machine / private settings, see local.example.el
;;
;; Packages auto-install on first start: every external package is
;; declared with `use-package ... :ensure t'.  On a new machine run
;; ./bootstrap.sh to install the CLI tools and do that first install headless.

;;;; Where things live ------------------------------------------------------

;; The repo dir, even when init.el is a symlink into ~/.emacs.d.
(defconst zb-config-dir
  (file-name-directory (file-truename (or load-file-name buffer-file-name)))
  "Directory of this config's git checkout.")

;; Customize writes here, not into init.el.  It is per-machine and ignored by git.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))

;; Emacs puts user-lisp/ on `load-path' itself at startup, but not in
;; --batch runs (bootstrap.sh) or with -q, so make sure it's there.
(add-to-list 'load-path (expand-file-name "user-lisp" zb-config-dir))

;;;; Packages ---------------------------------------------------------------

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
;; Prefer GNU/NonGNU builds when a package is in more than one archive.
(setq package-archive-priorities '(("gnu" . 10) ("nongnu" . 5) ("melpa" . 0)))

(require 'use-package)

;;;; Private / per-machine settings ------------------------------------------
;; Loaded early so it can override defaults such as `zb-nano-dir'.
(load (expand-file-name "local.el" user-emacs-directory) 'noerror 'nomessage)

;;;; Modules -----------------------------------------------------------------
(when (eq system-type 'darwin)
  (require 'zb-mac))
(require 'zb-defaults)
(require 'zb-commands)
(require 'zb-nano)         ; before zb-completion: nano resets completion-styles
(require 'zb-completion)
(require 'zb-ruby)
(require 'zb-org)
(require 'zb-apps)

(load custom-file 'noerror 'nomessage)

;; Long-term GC tuning (early-init.el raised it for startup).
(setq gc-cons-threshold (* 10 1024 1024)
      read-process-output-max (* 4 1024 1024))

;;; init.el ends here
