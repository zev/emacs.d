;;; zb-nano.el --- N Λ N O look (rougier/nano-emacs)  -*- lexical-binding: t; -*-
;;
;; nano-emacs isn't on an ELPA, so it is cloned from GitHub on first start.
;; Point `zb-nano-dir' at another checkout in local.el if you keep one elsewhere.
;; Update it with:  git -C ~/.emacs.d/site-lisp/nano-emacs pull

(defvar zb-nano-dir (expand-file-name "site-lisp/nano-emacs" user-emacs-directory)
  "Checkout of https://github.com/rougier/nano-emacs.")

(defvar zb-nano-repo "https://github.com/rougier/nano-emacs.git")

(defun zb-nano-ensure ()
  "Clone nano-emacs into `zb-nano-dir' if missing.\nReturn non-nil when nano-emacs is present."
  (or (file-exists-p (expand-file-name "nano.el" zb-nano-dir))
      (and (executable-find "git")
           (progn
             (message "Cloning nano-emacs into %s ..." zb-nano-dir)
             (make-directory (file-name-directory (directory-file-name zb-nano-dir)) t)
             (zerop (call-process "git" nil "*nano-clone*" nil
                                  "clone" "--depth" "1" zb-nano-repo zb-nano-dir))))
      (progn (display-warning 'zb-nano
                              (format "Couldn't get nano-emacs into %s; using plain Emacs look"
                                      zb-nano-dir))
             nil)))

(when (and (zb-nano-ensure)
           (not noninteractive))      ; batch install (bootstrap.sh) only needs the clone
  (add-to-list 'load-path zb-nano-dir)
  ;; Upstream nano files have no `lexical-binding' cookie, which Emacs 31
  ;; warns about on every load.  Silence that warning just while nano loads
  ;; (`warning-inhibit-types' is what's checked during startup).
  (require 'warnings)
  (let* ((type '(files missing-lexbind-cookie))
         (warning-inhibit-types (cons type warning-inhibit-types))
         (warning-suppress-types (cons type warning-suppress-types)))
    (require 'nano)))

(provide 'zb-nano)
;;; zb-nano.el ends here
