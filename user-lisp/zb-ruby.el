;;; zb-ruby.el --- Ruby: tree-sitter + eglot/ruby-lsp  -*- lexical-binding: t; -*-
;;
;; Needs:  gem install ruby-lsp && rbenv rehash   (bootstrap.sh does this)
;; The Ruby grammar installs itself the first time a .rb file is opened
;; (Emacs 31 asks first; bootstrap.sh pre-installs it).

(add-to-list 'major-mode-remap-alist '(ruby-mode . ruby-ts-mode))

(use-package eglot                      ; built in
  :hook ((ruby-ts-mode ruby-mode) . eglot-ensure)
  :bind (:map eglot-mode-map
         ("C-c l r" . eglot-rename)
         ("C-c l a" . eglot-code-actions)
         ("C-c l f" . eglot-format-buffer)
         ("C-c l h" . eldoc-doc-buffer))
  :custom
  (eglot-autoshutdown t)                ; stop the server with its last buffer
  :config
  ;; Eglot tries solargraph first; prefer Shopify's ruby-lsp.
  ;; For one session: C-u M-x eglot, then type "solargraph stdio".
  (add-to-list 'eglot-server-programs '((ruby-mode ruby-ts-mode) "ruby-lsp")))

;;;; Filling ruby-lsp gaps -----------------------------------------------------
;; ruby-lsp only renames constants, and only hovers when it knows the
;; receiver's type.  These two commands cover the rest.

(defun zb/ri (name)
  "Show Ruby docs for NAME (String#each_line, each_line, Enumerable) via ri."
  (interactive (list (read-string "ri: " (thing-at-point 'symbol t))))
  (let ((buf (get-buffer-create "*ri*")))
    (with-current-buffer buf
      (let ((inhibit-read-only t))
        (erase-buffer)
        (call-process "ri" nil t nil "--no-pager" "-f" "markdown" name)
        (goto-char (point-min)))
      (if (fboundp 'gfm-view-mode) (gfm-view-mode) (special-mode)))
    (display-buffer buf)))

(defun zb--ruby-symbol-at-point ()
  "Symbol at point including a leading @, @@ or $ sigil."
  (when-let* ((bounds (bounds-of-thing-at-point 'symbol)))
    (save-excursion
      (goto-char (car bounds))
      (skip-chars-backward "@$")
      (buffer-substring-no-properties (point) (cdr bounds)))))

(defun zb/rename-symbol-in-defun (new &optional whole-buffer)
  "Rename the symbol at point to NEW within the current method.
With a prefix arg, rename in the whole buffer (use this for @ivars).
`name', `@name' and `@@name' are treated as different names."
  (interactive
   (let ((old (zb--ruby-symbol-at-point)))
     (list (read-string (format "Rename %s to: " old) old) current-prefix-arg)))
  (let ((old (zb--ruby-symbol-at-point))
        (case-fold-search nil)
        (n 0))
    (save-excursion
      (save-restriction
        (unless whole-buffer (narrow-to-defun))
        (goto-char (point-min))
        ;; OLD not preceded by a sigil/word char, so renaming `name' leaves
        ;; `@name' alone and renaming `@name' leaves `@@name' alone.
        (while (re-search-forward
                (concat "\\(?:^\\|[^@$[:alnum:]_]\\)\\(" (regexp-quote old) "\\)\\_>")
                nil t)
          (replace-match new t t nil 1)
          (setq n (1+ n)))))
    (message "Renamed %d occurrence(s) of %s -> %s%s" n old new
             (if whole-buffer " (whole buffer)" " (this method)"))))

(with-eval-after-load 'ruby-ts-mode
  (keymap-set ruby-ts-mode-map "C-c l d" #'zb/ri)
  (keymap-set ruby-ts-mode-map "C-c l R" #'zb/rename-symbol-in-defun))

(provide 'zb-ruby)
;;; zb-ruby.el ends here
