(require 'custom-key)
(require 'visual-regexp-steroids)

(require 'rg)
(require 'helm-rg)

(custom-key-group "search" "s" t
  ("s" . helm-rg)
  ("r" . vr/query-replace))

;; we only have python3 so make visual-regex-steroids use that instead
;; of python
(setq vr/command-python
      (format "python3 %s"
              (shell-quote-argument
               (expand-file-name
                "regexp.py"
                (file-name-directory (locate-library "visual-regexp-steroids"))))))

(provide 'profile/search)


