;; -*- lexical-binding: t; -*-

(require 'perl-code)
(require 'perl-oneline)

(defconst perl-mode-name "perl-mode")

(add-to-list 'major-mode-remap-alist '(perl-mode . cperl-mode))
(add-to-list 'auto-mode-alist '("\\.pl\\'" . cperl-mode))

(defun perl-mode-setup ()
    (programming-mode-generic 'perl nil perl-mode-name)

    (dwim-tab-make-expander 'dwim-tab/after-word 'complete-at-point))

(add-hook 'cperl-mode-hook 'perl-mode-setup)

(provide 'my-perl)
