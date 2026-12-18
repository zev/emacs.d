;;; zb-mac.el --- macOS keys and PATH  -*- lexical-binding: t; -*-

;; Command is Meta; Option stays Option so it can type special characters.
(setq mac-option-modifier 'none
      mac-command-modifier 'meta)

;; GUI Emacs launched from the Dock doesn't get the shell's PATH, so add
;; Homebrew and the rbenv shims (eglot needs ruby-lsp from there).
(dolist (dir (list "/usr/local/bin"
                   "/opt/homebrew/bin"
                   (expand-file-name "~/.rbenv/shims")))
  (when (file-directory-p dir)
    (setenv "PATH" (concat dir path-separator (getenv "PATH")))
    (add-to-list 'exec-path dir)))

(keymap-global-set "M-<f10>" #'toggle-frame-fullscreen)

;; Deleting files in Dired etc. goes to the Trash.
(setq delete-by-moving-to-trash t
      trash-directory "~/.Trash/emacs")

(provide 'zb-mac)
;;; zb-mac.el ends here
