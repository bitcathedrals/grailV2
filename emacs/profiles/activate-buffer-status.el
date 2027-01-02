;; -*- lexical-binding: t; -*-

(require 'buffer-status)

(add-hook 'after-change-major-mode-hook 'buffer-display-status)

(provide 'profile/activate-buffer-status)
