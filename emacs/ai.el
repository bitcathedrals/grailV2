;; -*- lexical-binding: t; -*-

(require 'agent-shell)

(setq agent-shell-anthropic-authentication
      (agent-shell-anthropic-make-authentication
       :api-key (lambda ()
                  (auth-source-pick-first-password
                   :host "https://anthropic.com"
                   :user "apikey"))))

(setq agent-shell-anthropic-default-model-id "haiku") ;

(defun ai/sync-projectile-ignores-to-claude ()
  "Convert -dir entries in .projectile to Read deny rules in .claude/settings.local.json."
  (interactive)
  (let* ((root (or (locate-dominating-file default-directory ".projectile")
                   (user-error "No .projectile file found")))
         (proj-file (expand-file-name ".projectile" root))
         (claude-dir (expand-file-name ".claude" root))
         (claude-settings (expand-file-name "settings.local.json" claude-dir))
         (deny-rules '()))

    (with-temp-buffer
      (insert-file-contents proj-file)

      (while (re-search-forward "^-\\(.+\\)$" nil t)
        (let ((pattern (string-trim (match-string 1))))
            ;; Strip leading slash if present
            (setq pattern (string-remove-prefix "/" pattern))
            (push (format "Read(./%s/**)" pattern) deny-rules))))

    (make-directory claude-dir t)

    (with-temp-file claude-settings
      (insert (json-encode `((permissions . ((deny . ,(vconcat (nreverse deny-rules)))))))))

    (message "Synced %d rules to %s" (length deny-rules) claude-settings)))
