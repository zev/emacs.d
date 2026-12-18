;;; zb-commands.el --- small helper commands kept from the old config  -*- lexical-binding: t; -*-
;; None of these are bound to keys; call them with M-x.
;; (For renaming, Emacs has `rename-visited-file' built in since 29.)

(defun zb/delete-this-buffer-and-file ()
  "Delete the file visited by the current buffer and kill the buffer."
  (interactive)
  (let ((filename (buffer-file-name)))
    (unless (and filename (file-exists-p filename))
      (user-error "Buffer `%s' is not visiting a file" (buffer-name)))
    (when (yes-or-no-p (format "Really delete %s? " filename))
      (delete-file filename delete-by-moving-to-trash)
      (kill-buffer)
      (message "Deleted %s" filename))))

(defun zb/copy-file-path ()
  "Copy the current file's path (or `default-directory') to the clipboard."
  (interactive)
  (let ((path (expand-file-name (or (buffer-file-name) default-directory))))
    (kill-new path)
    (message "%s" path)))

(defun zb/sudo-edit ()
  "Reopen the current file as root via TRAMP."
  (interactive)
  (unless buffer-file-name (user-error "Buffer is not visiting a file"))
  (find-alternate-file (concat "/sudo:root@localhost:" buffer-file-name)))

(defun zb/open-buffer-in-other-frame ()
  "Show the current buffer in another frame too."
  (interactive)
  (let ((buf (current-buffer)))
    (other-frame 1)
    (switch-to-buffer buf)))

(defun zb/insert-url-at-point-into-buffer ()
  "Fetch the URL at point and show its body in a new buffer."
  (interactive)
  (let ((url (or (thing-at-point 'url t) (user-error "No URL at point"))))
    (url-retrieve url
                  (lambda (_status)
                    (goto-char (point-min))
                    (re-search-forward "\r?\n\r?\n" nil t)
                    (let ((body (buffer-substring (point) (point-max))))
                      (with-current-buffer (generate-new-buffer (format "*url %s*" url))
                        (insert body)
                        (goto-char (point-min))
                        (display-buffer (current-buffer))))))))

(defun zb/colorize-log ()
  "Render ANSI color escapes in the current (log) buffer."
  (interactive)
  (let ((inhibit-read-only t))
    (ansi-color-apply-on-region (point-min) (point-max))))

(provide 'zb-commands)
;;; zb-commands.el ends here
