;;; early-init.el --- loaded before packages and the first frame  -*- lexical-binding: t; -*-

;; Fewer GCs during startup; init.el sets the long-term value at the end.
(setq gc-cons-threshold (* 64 1024 1024))

;; Emacs 31 "user-lisp" directory: at startup Emacs adds it to `load-path',
;; byte-compiles the files in it and loads their autoloads (Info node
;; `(emacs) User Lisp Directory').  Its default is ~/.emacs.d/user-lisp/;
;; point it at the repo's copy, since early-init.el is a symlink into the
;; repo.  This must be set here: Emacs reads it before init.el.
(setq user-lisp-directory
      (expand-file-name "user-lisp/"
                        (file-name-directory
                         (file-truename (or load-file-name buffer-file-name)))))

;; Skip the flash of toolbar/scrollbars before nano lays out the frame.
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;;; early-init.el ends here
