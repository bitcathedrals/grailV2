(defun perl/one-liner (expr files &optional print-lines)
  "Run perl EXPR over FILES and put the output in the *perl* buffer.
FILES is passed to the shell unquoted, so globs like *.log work.
Perl runs with -ne, or with -pe given a prefix argument."
  (interactive
   (list (read-string "Perl expression: " nil 'my/perl-expr-history)
         (read-string "File expression: " nil 'my/perl-file-history)
         current-prefix-arg))
  (let ((buf (get-buffer-create "*perl*"))
        (dir default-directory)
        (command (format "perl %s %s %s"
                         (if print-lines "-pe" "-ne")
                         (shell-quote-argument expr)
                         files)))
    (with-current-buffer buf
      (setq default-directory dir)      ; run where you invoked the command
      (let ((inhibit-read-only t))
        (erase-buffer)
        (let ((status (call-process-shell-command command nil t)))
          (goto-char (point-min))
          (message "%s [exit %s]" command status))))
    (display-buffer buf)))

(provide 'perl-oneline)

