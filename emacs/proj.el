;; -*- lexical-binding: t; -*-

(require 'custom-key)

(require 'projectile)
(require 'helm-projectile)

(require 'rg)
(require 'helm-rg)
(require 'wgrep)

(setq projectile-project-search-path '("~/code/"))

(helm-projectile-on)
(projectile-mode +1)

(setq projectile-indexing-method 'hybrid)

(custom-key-group "projectile" "p" t
                  ("s" . projectile-switch-project)
                  ("f" . projectile-find-file)
                  ("d" . projectile-find-dir)
                  ("F" . projectile-find-file-in-known-projects)
                  ("s" . projectile-ripgrep)
                  ("r" . projectile-replace)
                  ("e" . wgrep-change-to-wgrep-mode))

(defun proj/list-dirs ()
    (interactive)

    (with-output-to-temp-buffer "*Projectile Dirs*"
        (dolist (dir (projectile-current-project-dirs))
            (princ (concat dir "\n")))))

