;; -*- lexical-binding: t; -*-

(defvar grail-font-size 20 "default font size")
(defvar grail-transparency 100 "default transparency is opaque")

;;
;; GUI detection
;;

(defun is-frame-gui (&optional this-frame)
    "is-current-frame-x FRAME

   Return t if FRAME or (selected-frame) is a GUI frame, nil
   otherwise.
  "
    (let
        ((frame-type (framep this-frame)))

        (when (and frame-type
                  (or
                      (equal 'x frame-type)
                      (equal 'w32 frame-type)
                      (equal 'ns frame-type)))
            t)))

;;
;; font stuff
;;

(defun grail-select-best-font-family (frame)
    (catch 'best-font
        (dolist (canidate grail-font-family)
            (when (member canidate (font-family-list frame))
                (throw 'best-font canidate)))

        (car (font-family-list frame))))

(defun grail-build-font (frame)
    (concat (grail-select-best-font-family frame) "-" (int-to-string grail-font-size)))

;;
;; frame parameters
;;
(defun grail-graphical-frame-defaults ()
    (add-to-list 'default-frame-alist '(fullscreen . maximized)))

(defun grail-graphical-frame-initial-settings (initial-frame)
    (with-selected-frame initial-frame
        (set-frame-parameter initial-frame 'fullscreen 'maximized)))

(defun grail-graphical-frame-configuration (frame)
    (list
        '(underline . nil)
        '(inverse-video . nil)
        '(box . nil)
        '(strike-through . nil)
        '(overline . nil)
        '(mouse-color . "red")
        '(cursor-color . "yellow")))

(defconst personal-bg-color "#00375a")
(defconst personal-fg-color "grey60")

(defun display-faces-general ()
    (interactive)

    (require 'erc)
    (require 'erc-stamp)
    (require 'treesit)

    (setq treesit-font-lock-level 4)

    (set-face-background 'region "RoyalBlue")
    (set-face-foreground 'region "grey65")

    (set-face-background 'erc-notice-face personal-bg-color)
    (set-face-foreground 'erc-notice-face "grey70")

    (set-face-background 'erc-input-face personal-bg-color)
    (set-face-foreground 'erc-input-face "khaki3")

    (set-face-background 'erc-my-nick-face personal-bg-color)
    (set-face-foreground 'erc-my-nick-face "gold3")

    (set-face-background 'erc-timestamp-face personal-bg-color)
    (set-face-foreground 'erc-timestamp-face "DarkOliveGreen4")

    (set-face-background 'font-lock-type-face personal-bg-color)
    (set-face-foreground 'font-lock-type-face "orange3")

    (set-face-background 'font-lock-function-call-face personal-bg-color)
    (set-face-foreground 'font-lock-function-call-face "DarkCyan")

    (set-face-background 'font-lock-function-name-face personal-bg-color)
    (set-face-foreground 'font-lock-function-name-face "gold3")

    (set-face-background 'font-lock-variable-name-face personal-bg-color)
    (set-face-foreground 'font-lock-variable-name-face "DarkOliveGreen4")

    ;; comments are set off-tempature to distingiush them better.
    ;; orange was chosen as a red that wasn't harsh.
    (set-face-background 'font-lock-comment-face personal-bg-color)
    (set-face-foreground 'font-lock-comment-face "khaki4")

    ;; grammar is the lightest shade of blue
    (set-face-background 'font-lock-keyword-face personal-bg-color)
    (set-face-foreground 'font-lock-keyword-face "DeepSkyBlue3")

    (set-face-background 'font-lock-builtin-face personal-bg-color)
    (set-face-foreground 'font-lock-builtin-face "goldenrod3")

    ;; this should be for any form of literal value in code medium contrast.
    (set-face-background 'font-lock-string-face personal-bg-color)
    (set-face-foreground 'font-lock-string-face "tan3")

    (set-face-background 'font-lock-constant-face personal-bg-color)
    (set-face-foreground 'font-lock-constant-face "yellow3")

    (set-face-background 'font-lock-warning-face personal-bg-color)
    (set-face-foreground 'font-lock-warning-face "grey70"))

(defun grail-elisp-faces ()
    (interactive)

    (setq elisp-fontify-semantically t)

    (set-face-attribute 'elisp-non-local-exit nil
                        :foreground "grey65"
                        :weight 'normal
                        :slant 'normal
                        :underline nil)

    (set-face-attribute 'elisp-condition nil
                        :foreground "grey65"
                        :weight 'normal
                        :slant 'normal
                        :underline nil)

    (set-face-attribute 'elisp-binding-variable nil
                        :foreground "grey65"
                        :weight 'normal
                        :slant 'normal
                        :underline nil)

    (set-face-attribute 'elisp-bound-variable nil
                        :foreground "grey65"
                        :weight 'normal
                        :slant 'normal
                        :underline nil)

    (set-face-attribute 'elisp-free-variable nil
                        :foreground personal-fg-color
                        :weight 'bold
                        :slant 'normal
                        :underline nil))

(defun grail-load-graphical (frame)
    "grail-load-display

   load/reload the graphical display configuration
  "
    (when (is-frame-gui frame)
        (add-hook 'before-make-frame-hook 'grail-graphical-frame-defaults)
        (grail-graphical-frame-initial-settings frame)

        (setq-default
            use-dialog-box nil
            cursor-type 'hollow)

        ;; this never worked as a frame parameter.
        (set-cursor-color "yellow")

        (blink-cursor-mode 0)

        (setq grail-graphical-config (grail-graphical-frame-configuration frame))

        (setq default-frame-alist grail-graphical-config)

        (grail-set-font (grail-build-font frame))
        (grail-set-transparency grail-transparency)

        (grail-default-transparency grail-transparency)

        (display-faces-general)

        (grail-emacs-version 31
            (grail-elisp-faces))

        (add-hook 'after-make-frame-functions
            (lambda (frame)
                (grail-set-font (grail-build-font frame))))

        (set-face-background 'default personal-bg-color)
        (set-face-foreground 'default personal-fg-color)
        (set-face-attribute 'default nil :extend t)))

(defun grail-reload-graphical ()
    "command to reload the graphical configuration"
    (interactive)
    (grail-load-graphical (selected-frame)))

(defun grail-set-font (font-spec)
    (interactive "sFont Spec \"<family> <size>\": ")

    (set-frame-font font-spec nil t t))

(defun grail-set-transparency (percent)
    (interactive "nEnter Percent: ")
    (set-frame-parameter (selected-frame) 'alpha `(,percent . ,percent)))

(defun grail-default-transparency (percent)
    (add-to-list 'default-frame-alist `(alpha . (,percent . ,percent))))

(defun show-fonts ()
    (interactive)
    (message (concat "available fonts: " (string-join (font-family-list (selected-frame)) "\n"))))

(defun set-completed-font (font)
    (interactive (list (completing-read "Font: " (font-family-list (selected-frame)))))
    (let
        ((size (read-number "Size: " 20)))

        (grail-set-font (concat font "-" (number-to-string size)))))

(defconst font-sample-text "abcdefghijklmnopqrustuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*()")
(defconst font-sample-size 20)
(defconst font-sample-height (* 10 font-sample-size))
(defconst font-sample-buffer "Font Samples")

(defun grail-show-fonts ()
    (interactive)
    (let ((sample-buffer  (get-buffer-create font-sample-buffer)))

        (with-current-buffer sample-buffer
            (erase-buffer))

        (pop-to-buffer sample-buffer)

        (defun write-sample (font-name)
            (with-current-buffer sample-buffer
                (let ((start (point)))
                    (insert (concat font-name " -> " font-sample-text "\n"))

                    (put-text-property start (point) 'face `(:family ,font-name :height ,font-sample-height)))))

        (dolist (font grail-font-family)
            (when (member font (font-family-list (selected-frame)))
                (message (concat "would write" font))
                (write-sample font)))))

(grail-reload-graphical)

