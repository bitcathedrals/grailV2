;; -*- lexical-binding: t; -*-

(defvar-local my-perl/perl-scratch-files "" "Shell file expression passed to perl.")
(defvar-local my-perl/perl-scratch-dir nil "Directory perl runs in.")
(defvar-local my-perl/perl-scratch-output nil "Output buffer for this code buffer.")

;; Keep the settings if saving the buffer changes its major mode.
(dolist (var '(my-perl/perl-scratch-files my-perl/perl-scratch-dir
                                          my-perl/perl-scratch-output my-perl/scratch-mode))
    (put var 'permanent-local t))

(define-minor-mode my-perl/scratch-mode
    "Run the current Perl buffer with \\<my-perl/scratch-mode-map>\\[my-perl/perl-scratch-run]."
    :lighter " PlRun"
    :keymap (let ((map (make-sparse-keymap)))
                (define-key map (kbd "C-c C-c") #'my-perl/run-code)
                map))

(defun my-perl/code (files dir)
    "Open a Perl code window and an output window.
FILES is a shell file expression, such as *.log.  Perl runs in DIR."
    (interactive
     (list (read-string "File expression: ")
           (read-directory-name "Run perl in: " nil nil t)))
    (let ((code (generate-new-buffer "*perl-code*"))
          (out (generate-new-buffer "*perl-output*"))
          (dir (file-name-as-directory (expand-file-name dir))))

        (with-current-buffer out
            (setq default-directory dir))

        (with-current-buffer code
            (setq default-directory dir)

            (perl-mode)
            (my-perl/scratch-mode 1)

            (setq my-perl/perl-scratch-files files
                  my-perl/perl-scratch-dir dir
                  my-perl/perl-scratch-output out))

        (delete-other-windows)
        (switch-to-buffer code)
        (set-window-buffer (split-window-right) out)))

(defun my-perl/run-code ()
    "Run the code buffer with perl and show the result in its output buffer."
    (interactive)

    (when (and buffer-file-name (buffer-modified-p))
        (save-buffer))

    (let* ((temp (unless buffer-file-name
                     (make-temp-file "perl-" nil ".pl")))
           (script (or temp buffer-file-name))

           (dir my-perl/perl-scratch-dir)

           (command (format "perl %s %s"
                            (shell-quote-argument script)
                            my-perl/perl-scratch-files))

           (out (if (buffer-live-p my-perl/perl-scratch-output)
                        my-perl/perl-scratch-output
                    (setq my-perl/perl-scratch-output
                          (generate-new-buffer "*perl-output*")))))
        (unwind-protect
                (progn
                    (when temp
                        (save-restriction
                            (widen)
                            (write-region nil nil temp nil 'silent)))

                    (with-current-buffer out
                        (setq default-directory dir)
                        (let ((inhibit-read-only t))
                            (erase-buffer)
                            (let ((status (call-process-shell-command command nil t)))
                                (goto-char (point-min))
                                (message "perl exited with status %s" status))))

                    (display-buffer out))
            (when temp
                (delete-file temp)))))

(provide 'perl-code)
