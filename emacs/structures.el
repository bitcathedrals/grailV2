;; -*- lexical-binding: t; -*-

(require 'elisp-utilities)

(require 'programming-generic)
(require 'yaml-mode)

(defun configure-structure-modes ()
  "toml-mode-configure

   configure toml mode
  "
  (interactive)

  (programming-mode-generic nil))

(setq auto-mode-alist (append '(("\\.toml\\'"    . toml-ts-mode)
                                ("\\.yaml\\'"    . yaml-mode)
                                ("\\.yml\\'"     . yaml-mode)) auto-mode-alist))

(fset 'cfg-structure-wrapper (ignore-errors-wrapper 'configure-structure-modes))

(add-hook 'yaml-mode-hook 'cfg-structure-wrapper)
(add-hook 'toml-ts-mode 'cfg-structure-wrapper)
