;;; local.el --- private, per-machine settings (NOT in git)  -*- lexical-binding: t; -*-
;;
;; bootstrap.sh copies this to ~/.emacs.d/local.el.  init.el loads it before
;; any module, so plain `setq's here override the defaults in user-lisp/.
;; Put anything personal or machine-specific here, never in the repo.
;; Passwords/tokens belong in ~/.authinfo.gpg (read via auth-source).

;; (setq user-full-name    "Your Name"
;;       user-mail-address "you@example.com")

;; Use an existing nano-emacs checkout instead of cloning one:
;; (setq zb-nano-dir "~/src/nano-emacs")

;; Notes elsewhere on this machine:
;; (setq org-roam-directory "~/Notes/roam/"
;;       org-roam-dailies-directory "~/Notes/daily/")

;; Code to run after everything else has loaded:
;; (add-hook 'after-init-hook (lambda () (load-theme 'doom-one t)))
