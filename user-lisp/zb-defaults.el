;;; zb-defaults.el --- general editing behaviour  -*- lexical-binding: t; -*-

;; Shift+arrows move between windows.
(windmove-default-keybindings)

;; chmod +x files that start with #!
(add-hook 'after-save-hook #'executable-make-buffer-file-executable-if-script-p)

(add-hook 'before-save-hook #'delete-trailing-whitespace)

;; Create missing parent directories when saving a new file.
(defun zb--make-parent-dirs ()
  (when buffer-file-name
    (let ((dir (file-name-directory buffer-file-name)))
      (unless (file-exists-p dir)
        (make-directory dir t)))))
(add-hook 'before-save-hook #'zb--make-parent-dirs)

(put 'narrow-to-region 'disabled nil)

(use-package emacs
  :custom
  ;; TAB indents, or completes when the line is already indented.
  (tab-always-indent 'complete)
  ;; Emacs 30+: don't offer ispell words as completions in text buffers.
  (text-mode-ispell-word-completion nil)
  ;; M-x hides commands that don't apply to the current mode.
  (read-extended-command-predicate #'command-completion-default-include-p))

(provide 'zb-defaults)
;;; zb-defaults.el ends here
