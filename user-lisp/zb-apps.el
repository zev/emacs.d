;;; zb-apps.el --- everything else: git, feeds, markdown, chat, themes  -*- lexical-binding: t; -*-

(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status))

(use-package markdown-mode
  :ensure t)

(use-package gh-md                      ; render markdown via the GitHub API
  :ensure t
  :defer t)

(use-package elfeed
  :ensure t
  :custom
  (elfeed-feeds
   '("https://railsatscale.com/feed.xml"
     "https://lwn.net/headlines/rss"
     "https://news.apache.org/feed"
     "https://www.thoughtworks.com/rss/engineering.xml"
     "https://feed.infoq.com"
     "https://github.blog/changelog/feed/"
     "https://rubyweekly.com/rss/"
     "https://rubyonrails.org/feed/news.xml"
     "https://www.jvm-weekly.com/feed"
     "https://www.architecture-weekly.com/feed"
     "https://martinfowler.com/feed.atom")))

(use-package ement                      ; Matrix client; log in with M-x ement-connect
  :ensure t
  :defer t)

;; Themes to try with M-x consult-theme (nano's own theme is the default).
;; :no-require: these packages only ship themes, there's no library to load.
(use-package doom-themes       :ensure t :defer t :no-require t)
(use-package solarized-theme   :ensure t :defer t :no-require t)
(use-package spacemacs-theme   :ensure t :defer t :no-require t)
(use-package monokai-pro-theme :ensure t :defer t :no-require t)
(use-package monokai-alt-theme :ensure t :defer t :no-require t)

;; Local LLM client pointed at Ollama.  Uncomment to use.
;; (use-package gptel
;;   :ensure t
;;   :config
;;   (setq gptel-backend
;;         (gptel-make-ollama "ollama"
;;           :host "localhost:11434"
;;           :stream t
;;           :models '(llama3.1:8b))))

(provide 'zb-apps)
;;; zb-apps.el ends here
