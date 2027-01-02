;; -*- lexical-binding: t; -*-

(require 'elisp-utilities)

(require 'programming-generic)
(require 'dwim-tab)

(defconst shell-function-regex "^function")
(defconst profile/shell-name "shell")

(defun shell-list-fn-signatures ()
  (interactive)
  (occur shell-function-regex))

(defun profile/shell-mode-setup ()
  (programming-mode-generic 'shell 'shell-list-fn-signatures))

(add-hook
  (if (treesit-language-available-p 'bash)
    'bash-ts-mode-hook
    'bash-mode-hook)

  (ignore-errors-wrapper 'profile/shell-mode-setup))

(provide 'profile/shell-scripting)
