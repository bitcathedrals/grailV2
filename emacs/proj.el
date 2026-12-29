(require 'projectile)
(require 'helm-projectile)

(setq projectile-project-search-path '("~/code/"))

(global-set-key (kbd "C-c p") 'projectile-command-map)

(helm-projectile-on)
(projectile-mode +1)
