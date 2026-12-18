;;; zb-org.el --- org-roam notes  -*- lexical-binding: t; -*-
;; The note directories are created on first use.  Change them in local.el
;; with (setq org-roam-directory ...) if notes live elsewhere on a machine.

(use-package org-roam
  :ensure t
  :init (setq org-roam-v2-ack t)
  :custom
  (org-roam-directory "~/Documents/org/roam/")
  (org-roam-dailies-directory "~/Documents/org/daily/")
  :bind (("C-c n l" . org-roam-buffer-toggle)
         ("C-c n f" . org-roam-node-find)
         ("C-c n i" . org-roam-node-insert)
         ("C-c j"   . org-roam-dailies-goto-today))
  :config
  (make-directory org-roam-directory t)
  (org-roam-db-autosync-mode))

;; Visual graph of notes, opens in the browser: M-x org-roam-ui-mode
(use-package org-roam-ui
  :ensure t
  :after org-roam
  :custom
  (org-roam-ui-sync-theme t)
  (org-roam-ui-follow t))

;; Embed one note's content inside another.
(use-package org-transclusion
  :ensure t
  :after org
  :bind ("C-c n t" . org-transclusion-mode))

(provide 'zb-org)
;;; zb-org.el ends here
