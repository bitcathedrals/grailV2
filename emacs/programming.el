;; -*- lexical-binding: t; -*-

(defconst my-tab-width 4 "my tab indention")

(require 'buffer-ring)

(require 'programming-generic)
(require 'borg-repl)

(require 'grail-diff)

(grail-diff-configure)

;;
;; language support
;;

(require 'treesit)

(setq treesit-font-lock-level 4)

;; disable treesit entirely until font lock issues are resolved
(setq use-tree-sitter t)

(defun use-tree-sitter (lang)
    (and
        (eq use-tree-sitter t)
        (treesit-language-available-p lang)))

(require 'eglot)

(add-hook 'after-save-hook
          #'executable-make-buffer-file-executable-if-script-p)

(grail-ignore
    "programming.el"
    "loading lsp support"
    (require 'lsp-mode)
    (require 'lsp-lens)
    (require 'lsp-modeline)
    (require 'lsp-headerline)

    (add-hook 'lsp-mode-hook #'lsp-lens-mode)
    (setq lsp-signature-render-documentation nil))

;; disable electric stuff to avoid problems with my more sophisticated
;; modes

(electric-indent-mode 0)

(setq-default tab-width my-tab-width)
(setq-default indent-tabs-mode nil)
(setq-default lisp-body-indent my-tab-width)

(setq-default sh-basic-offset my-tab-width)
(setq-default sh-indentation my-tab-width)

;; programming packages not dependent on third party support

;; "code-formatting" - filladapt is orphaned
(use-grail-profiles 0 "code-highlighting" "parentheses" "syntax-move")

;; higher level functionality
(use-grail-profiles 1 "emacs-lisp" "common-lisp" "scheme" "shell-scripting" "python")

;; advanced functionality
(use-grail-profiles 3 "slime" "git")

(setq vc-follow-symlinks t)

;;
;; C/C++
;;

(defun makefile-tuning ()
    (setq indent-tabs-mode t))

(add-hook 'makefile-mode-hook 'makefile-tuning)

(require 'cc-mode)

(add-to-list 'auto-mode-alist (if (use-tree-sitter 'c)
                                  '("\\.c\\'" . c-ts-mode)
                                  '("\\.c\\'" . c-mode)))

(add-to-list 'auto-mode-alist (if (use-tree-sitter 'cpp)
                                  '("\\.cc\\'"      . c++-ts-mode)
                                  '("\\.cc\\'"      . c++-mode)))

(add-to-list 'auto-mode-alist (if (use-tree-sitter 'cpp)
                                  '("\\.cpp\\'"      . c++-ts-mode)
                                  '("\\.cpp\\'"      . c++-mode)))

(add-to-list 'auto-mode-alist (if (use-tree-sitter 'cpp)
                                  '("\\.h\\'"      . c++-ts-mode)
                                  '("\\.h\\'"      . c++-mode)))

(defun cc-syntax-offset ()
    (interactive)

    (c-set-offset 'substatement-open 0)
    (c-set-offset 'defun-open 0))

(add-hook 'c-mode-common-hook 'cc-syntax-offset)

(defun c-mode-generic-setup ()
    (setq
        c-basic-offset my-tab-width
        indent-tabs-mode nil)

    (setq c-default-style '((c++-mode . "stroustrup")
                               (c-mode . "linux")
                               (other . "k&r")))

    (c-toggle-auto-hungry-state 1))

(add-hook 'c-mode-common-hook 'c-mode-generic-setup t)

(defconst c-mode-name "C")

(defun c-mode-setup ()
    (programming-mode-generic 'c))

(add-hook 'c-mode-hook 'c-mode-setup t)

(defconst c-mode-name "C++")

(defun c++-mode-setup ()
    (c-set-offset 'statement-case-intro '+)
    (c-set-offset 'case-label '+)
    (c-set-offset 'substatement-open 0)

    (programming-mode-generic 'c++))

(add-hook 'c++-mode-hook (ignore-errors-wrapper 'c++-mode-setup) t)

;;
;; bash mode
;;

(require 'sh-script)

(add-to-list 'auto-mode-alist (if (use-tree-sitter 'bash)
                                  '("\\.sh\\'" . bash-ts-mode)
                                  '("\\.sh\\'" . bash-mode)))

(when (use-tree-sitter 'bash)
    (add-to-list 'major-mode-remap-alist '(sh-mode . bash-ts-mode)))

(defun shell-mode-functions ()
    "shell-mode-functions

   occur all the functions in a shell mode buffer
  "
    (interactive)
    (occur "function.*"))

(defun shell-mode-setup ()
    "shell-mode-setup

   setup shell mode with enhanced features
  "
    (interactive)
    (programming-mode-generic 'shell 'shell-mode-functions))

(add-hook 'shell-mode-hook (ignore-errors-wrapper 'shell-mode-setup))

;;
;; python
;;

(add-to-list 'auto-mode-alist (if (use-tree-sitter 'python)
                                  '("\\.py\\'" . python-ts-mode)
                                  '("\\.py\\'" . python-mode)))

(defun python/mode-functions ()
    "python-mode-functions

   occur all the functions in a python mode buffer
  "
    (interactive)

    (occur "def.*"))

(setq
    eldoc-documentation-strategy 'ignore
    global-eldoc-mode nil
    eldoc-documentation-functions nil)

(setq eglot-ignored-server-capabilities '(:completionProvider))

(add-to-list 'eglot-server-programs  (if (treesit-language-available-p 'python)
                                         '(python-ts-mode . ("pylsp"))
                                         '(python-mode . ("pylsp"))))
(defconst python/mode-name "python")

(defun python/mode-setup ()
    "python-mode-setup

   setup python-mode enhanced features.
  "
    (interactive)

    (eglot-ensure)

    (programming-mode-generic 'python 'python/mode-functions))

(add-hook
    (if (treesit-language-available-p 'python)
        'python-ts-mode-hook
        'python-mode-hook)

    (ignore-errors-wrapper 'python/mode-setup))

;;
;; java
;;

(add-to-list 'auto-mode-alist (if (use-tree-sitter 'java)
                                  '("\\.java\\'" . java-ts-mode)
                                  '("\\.java\\'" . java-mode)))
;;
;; scheme
;;

(add-to-list 'auto-mode-alist '("\\.scheme\\'"  . scheme-mode))

;;
;; html
;;

(require 'sgml-mode)

(defconst html-mode-config/name "html")

(add-to-list 'auto-mode-alist (if (use-tree-sitter 'html)
                                  '("\\.html\\'" . html-ts-mode)
                                  '("\\.html\\'" . html-mode)))

(defun html-mode/configuration ()
    (programming-mode-generic 'html nil html-mode-config/name)

    (dwim-tab-make-expander 'dwim-tab/after-word 'complete-at-point))

(add-hook 'html-mode-hook (ignore-errors-wrapper 'html-mode/configuration))

;;
;; cperl-mode
;;

(require 'my-perl)

