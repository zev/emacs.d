;;; zb-completion.el --- minibuffer + in-buffer completion  -*- lexical-binding: t; -*-
;;
;; What replaced what (from the old ido/smex/auto-complete setup):
;;   ido-mode        -> vertico (+ vertico-directory for ido-style paths, C-d for Dired)
;;   ido flex        -> orderless
;;   smex            -> M-x + vertico + savehist (recent commands first)
;;   grep-a-lot      -> consult (consult-ripgrep, consult-line, ...)
;;   (new)           -> marginalia annotations, embark actions
;;   auto-complete   -> corfu + cape
;;
;; Load this *after* zb-nano: nano-defaults sets `completion-styles' to
;; (basic substring), which would switch orderless off.

;; History survives restarts, so vertico sorts recent picks first.
(savehist-mode 1)
(recentf-mode 1)

;;;; Vertico: the minibuffer list ------------------------------------------

(use-package vertico
  :ensure t
  :custom
  (vertico-count 20)     ; tall list, like ido's expanded view
  (vertico-resize nil)   ; fixed height
  (vertico-cycle t)
  :init
  (vertico-mode 1))

;; ido-style file prompts: RET enters a directory, DEL removes a whole
;; path component, and typing ~/ or / mid-path starts over from there.
(use-package vertico-directory          ; ships inside the vertico package
  :after vertico
  :bind (:map vertico-map
         ("RET"   . vertico-directory-enter)
         ("DEL"   . vertico-directory-delete-char)
         ("M-DEL" . vertico-directory-delete-word))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

;; ido's C-d: open Dired on the directory typed so far.
(defun zb/minibuffer-dired-here ()
  "Abort the file prompt and open Dired on the directory typed so far."
  (interactive)
  (let* ((input (substitute-in-file-name (minibuffer-contents)))
         (dir (expand-file-name (or (file-name-directory input)
                                    default-directory))))
    (run-at-time 0 nil #'dired dir)
    (abort-recursive-edit)))
;; Only in file-name prompts, so C-d still deletes characters elsewhere.
(keymap-set minibuffer-local-filename-completion-map "C-d" #'zb/minibuffer-dired-here)

;; Per-command layouts, e.g. a grid for files (closer to ido's horizontal
;; list).  Uncomment to try:
;; (use-package vertico-multiform
;;   :after vertico
;;   :init (vertico-multiform-mode 1)
;;   :custom
;;   (vertico-multiform-categories '((file grid)))
;;   (vertico-multiform-commands '((consult-ripgrep buffer))))

;;;; Orderless: how typed text matches -------------------------------------

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion orderless))))
  (completion-pcm-leading-wildcard t)) ; Emacs 31: partial-completion acts like substring

;;;; Marginalia: annotations beside candidates ------------------------------

(use-package marginalia
  :ensure t
  :bind (:map minibuffer-local-map
         ("M-A" . marginalia-cycle))
  :init
  (marginalia-mode 1))

;;;; Consult: search and navigation commands --------------------------------
;; Note: don't bind M-g to `goto-line'; it would replace the whole M-g
;; prefix and break every M-g / M-s binding below.  M-g g is goto-line.

(use-package consult
  :ensure t
  :bind (;; C-c bindings in `mode-specific-map'
         ("C-c M-x" . consult-mode-command)
         ("C-c h" . consult-history)
         ("C-c k" . consult-kmacro)
         ("C-c m" . consult-man)
         ("C-c i" . consult-info)
         ([remap Info-search] . consult-info)
         ;; C-x bindings in `ctl-x-map'
         ("C-x M-:" . consult-complex-command)
         ("C-x b" . consult-buffer)
         ("C-x 4 b" . consult-buffer-other-window)
         ("C-x 5 b" . consult-buffer-other-frame)
         ("C-x t b" . consult-buffer-other-tab)
         ("C-x r b" . consult-bookmark)
         ("C-x p b" . consult-project-buffer)
         ;; Registers
         ("M-#" . consult-register-load)
         ("M-'" . consult-register-store)
         ("C-M-#" . consult-register)
         ("M-y" . consult-yank-pop)
         ;; M-g bindings in `goto-map'
         ("M-g e" . consult-compile-error)
         ("M-g r" . consult-grep-match)
         ("M-g f" . consult-flymake)
         ("M-g g" . consult-goto-line)
         ("M-g M-g" . consult-goto-line)
         ("M-g o" . consult-outline)
         ("M-g m" . consult-mark)
         ("M-g k" . consult-global-mark)
         ("M-g i" . consult-imenu)
         ("M-g I" . consult-imenu-multi)
         ;; M-s bindings in `search-map'
         ("M-s d" . consult-find)
         ("M-s c" . consult-locate)
         ("M-s g" . consult-grep)
         ("M-s G" . consult-git-grep)
         ("M-s r" . consult-ripgrep)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi)
         ("M-s k" . consult-keep-lines)
         ("M-s u" . consult-focus-lines)
         ("M-s e" . consult-isearch-history)
         :map isearch-mode-map
         ("M-e" . consult-isearch-history)
         ("M-s e" . consult-isearch-history)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi)
         :map minibuffer-local-map
         ("M-s" . consult-history)
         ("M-r" . consult-history))
  :init
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :config
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   consult-source-bookmark consult-source-file-register
   consult-source-recent-file consult-source-project-recent-file
   :preview-key '(:debounce 0.4 any))
  (setq consult-narrow-key "<"))

;;;; Embark: actions on the thing at point / the current candidate ----------

(use-package embark
  :ensure t
  :bind (("C-." . embark-act)
         ("C-;" . embark-dwim)
         ("C-h B" . embark-bindings))
  :init
  ;; C-x C-h etc. show the prefix's keys through completion.
  (setq prefix-help-command #'embark-prefix-help-command)
  :config
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

(use-package embark-consult             ; embark loads it after consult
  :ensure t
  :after (embark consult))

;;;; Corfu + Cape: completion popup while typing in a buffer ----------------

(use-package corfu
  :ensure t
  :custom
  (corfu-auto t)              ; pop up without pressing TAB
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 2)
  ;; Doc popup beside the candidate.  While it's open: C-M-v / C-M-S-v
  ;; scroll it, M-t toggles it, M-g shows the source, M-H opens full docs.
  (corfu-popupinfo-max-height 25)
  (corfu-popupinfo-max-width 100)
  (corfu-popupinfo-delay '(0.5 . 0.2))
  :init
  (global-corfu-mode 1)
  (corfu-history-mode 1)
  (corfu-popupinfo-mode 1)
  :config
  (defun zb/corfu-doc-buffer ()
    "Open the current Corfu candidate's docs in a window that stays open."
    (interactive)
    (corfu-info-documentation t))
  (keymap-set corfu-map "M-H" #'zb/corfu-doc-buffer))

(use-package cape
  :ensure t
  :bind ("C-c p" . cape-prefix-map)   ; C-c p ? lists the sources
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block))

;;;; Tempel: snippets --------------------------------------------------------
;; Templates live in ~/.emacs.d/templates (see the tempel README).

(use-package tempel
  :ensure t
  :bind (("M-+" . tempel-complete)
         ("M-*" . tempel-insert)))

(provide 'zb-completion)
;;; zb-completion.el ends here
