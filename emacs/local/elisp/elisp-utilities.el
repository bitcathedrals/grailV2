;; -*- lexical-binding: t; -*-

;; this fixes problem where symlink and actual path point to the same file
(setq find-file-visit-truename t)

(defun print-auto-mode-alist (extension)
    (interactive "sextension?")
    (let ((spec (concat extension "\\'")))
          (mapc (lambda (x)
                    (when (string-equal (car x) spec)
                        (message "pl value is: %s" (cdr x)))) auto-mode-alist)))

(setq-default
  lexical-binding t
  deactivate-mark t) ;; turn of mark message and CUA

(setq native-comp-async-report-warnings-errors 'silent)

(defun extract-string-with-regex (regexp)
  (save-excursion
    (goto-char (point-min))
    (when (re-search-forward regexp nil t)
      (match-string 0))))

(defun squeeze-slashes (path)
  (replace-regexp-in-string "//+" "/" path))

(defun maybe-add-path (path path-list)
  (let
    ((candidate-path (squeeze-slashes path)))

    (when (and (not (string-empty-p candidate-path))
               (file-directory-p candidate-path))
      (add-to-list path-list candidate-path t))))

(defun map-paths (dir sub-dirs path-list)
  "from a stem directory DIR look in SUB-DIR and add missing paths to PATH-LIST"
  (mapc
    (lambda (sub)
      (maybe-add-path (concat dir sub) path-list))
    sub-dirs))

(defun iso8601-string ()
  "iso8601-string

   return a iso8601-string"
  (concat
    (format-time-string "%Y-%m-%dT%T")
    ((lambda (x)
       (concat (substring x 0 3) ":" (substring x 3 5)))
      (format-time-string "%z"))))

(defun minor-mode-active-list ()
  "minor-mode-active-list

   Get a list of which minor modes are enabled in the current buffer.
  "
  (let
    ((active nil))

    (mapc
      (lambda (minor-mode)
        (condition-case nil
          (when (and (symbolp minor-mode) (symbol-value minor-mode))
            (setq active (cons minor-mode active)))
          (error nil)))
      minor-mode-list)

    (sort active 'string<)))

(defun make-unique (list)
  (let
    ((seen-table (make-hash-table :test 'equal))
     (output nil))

    (mapc
      (lambda (element)
        (when (not (gethash element seen-table))
          (add-to-list 'output element t)
          (puthash element t seen-table)))
      list)

    output))

(defun print-system-paths ()
  (interactive)
  (mapc
    (lambda (path)
      (princ (concat "exec: " path "\n")))
    exec-path)

  (mapc
    (lambda (path)
      (princ (concat "woman: " path "\n")))
    woman-path))

(defun local-or-nil (variable buffer)
  "local-or-nil VARIABLE BUFFER

   if VARIABLE is local in BUFFER return
   that value, or nil.
  "
  (if (local-variable-p variable buffer)
    (with-current-buffer buffer
      variable)
    nil))

(defun sitter-available-p (language)
  (if (treesit-language-available-p language)
    t
    nil))

(defun sitter-in-buffer-p ()
  "sitter-in-buffer-p

   return true if sitter is active in the buffer
  "
  (interactive)
  (if (treesit-parser-list)
    t
    nil))

(defun ignore-errors-wrapper (fn-sym)
  "Return a cached wrapper function symbol for FN-SYM that traps and ignores errors."
  (let* ((wrapper-name (format "ignore-wrap-%s" (symbol-name fn-sym)))
         (existing (intern-soft wrapper-name)))
    (if (and existing (fboundp existing))
            (let ((wrapper-sym (intern wrapper-name)))
                (fset wrapper-sym
                      (lambda (&rest args)
                          (ignore-errors
                           (apply fn-sym args))))
                wrapper-sym))))

(provide 'elisp-utilities)
