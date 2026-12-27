;; -*-no-byte-compile: t; -*-

(defvar grail-font-size 20 "default font size")
(defvar grail-transparency 100 "default transparency is opaque")

;;
;; GUI detection
;;

(defun is-frame-gui ( &optional this-frame )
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

(defun grail-select-best-font-family ( frame )
    (catch 'best-font
        (dolist (canidate grail-font-family)
            (when (member canidate (font-family-list frame))
                (throw 'best-font canidate)) )

        (car (font-family-list frame)) ))

(defun grail-build-font (frame)
    (concat (grail-select-best-font-family frame) "-" (int-to-string grail-font-size)) )

;;
;; frame parameters
;;
(defun grail-graphical-frame-defaults ()
    (add-to-list 'default-frame-alist '(fullscreen . maximized)) )

(defun grail-graphical-frame-initial-settings (initial-frame)
    (with-selected-frame initial-frame
        (set-frame-parameter initial-frame 'fullscreen 'maximized)) )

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

    (set-face-attribute 'elisp-binding-variable nil
                        :foreground "grey65"
                        :weight 'normal
                        :slant 'italic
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

(defconst grail-micparen-background "grey20")

(defun display-mic-paren ()
    (grail-ignore
        "Load and configure mic-paren"
        "configure mic-paren which performs background highlighting"

        (require 'mic-paren)

        (paren-activate)

        (set-face-background 'paren-face-match grail-micparen-background)
        (set-face-foreground 'paren-face-match "SandyBrown")

        (set-face-background 'paren-face-mismatch grail-micparen-background)
        (set-face-foreground 'paren-face-mismatch "IndianRed")

        (set-face-background 'paren-face-no-match grail-micparen-background)
        (set-face-foreground 'paren-face-no-match "IndianRed") ))

(defun display-faces-for-cperl ()
    (setq cperl-invalid-face nil)

    (set-face-background 'cperl-array-face personal-bg-color)
    (set-face-foreground 'cperl-array-face "khaki3")

    (set-face-background 'cperl-hash-face personal-bg-color)
    (set-face-foreground 'cperl-hash-face "aquamarine3")

    (set-face-background 'cperl-nonoverridable-face personal-bg-color)
    (set-face-foreground 'cperl-nonoverridable-face "goldenrod3") )

(defun display-faces-for-ediff ()
    "display-faces-for-ediff

   set the ediff graphical colors
  "
    (interactive)
    (let
        ((diff-bg-color "black")

            (diff-selected-bg "Aquamarine4")
            (diff-selected-fg "white")

            (diff-odd-bg "CadetBlue4")
            (diff-odd-fg "white")

            (diff-even-bg "Khahi4")
            (diff-even-fg "white")

            (diff-fine-bg "bisque4")
            (diff-fine-fg "white")

            (diff-merge-bg "seashell4")
            (diff-merge-fg "white")

            (diff-ancestor-fg "ivory4")
            (diff-ancestor-bg "OliveDrab4"))

        (set-face-background 'ediff-current-diff-A diff-selected-bg)
        (set-face-foreground 'ediff-current-diff-A diff-selected-fg)

        (set-face-background 'ediff-current-diff-B diff-selected-bg)
        (set-face-foreground 'ediff-current-diff-B diff-selected-fg)

        (set-face-background 'ediff-current-diff-C diff-selected-bg)
        (set-face-foreground 'ediff-current-diff-C diff-selected-fg)

        (set-face-background 'ediff-current-diff-Ancestor diff-selected-bg)
        (set-face-foreground 'ediff-current-diff-Ancestor diff-selected-fg)

        (set-face-background 'ediff-even-diff-A diff-even-bg)
        (set-face-foreground 'ediff-even-diff-A diff-even-fg)

        (set-face-background 'ediff-even-diff-B diff-even-bg)
        (set-face-foreground 'ediff-even-diff-B diff-even-fg)
        (set-face-background 'ediff-even-diff-C diff-even-bg)
        (set-face-foreground 'ediff-even-diff-C diff-even-fg)

        (set-face-background 'ediff-even-diff-Ancestor diff-even-bg)
        (set-face-foreground 'ediff-even-diff-Ancestor diff-even-fg)

        (set-face-background 'ediff-odd-diff-A diff-odd-bg)
        (set-face-foreground 'ediff-odd-diff-A diff-odd-fg)

        (set-face-background 'ediff-odd-diff-B diff-odd-bg)
        (set-face-foreground 'ediff-odd-diff-B diff-odd-fg)

        (set-face-background 'ediff-odd-diff-C diff-odd-bg)
        (set-face-foreground 'ediff-odd-diff-C diff-odd-fg)

        (set-face-background 'ediff-odd-diff-Ancestor diff-odd-bg)
        (set-face-foreground 'ediff-odd-diff-Ancestor diff-odd-fg)

        (set-face-background 'ediff-fine-diff-A diff-fine-bg)
        (set-face-foreground 'ediff-fine-diff-A diff-fine-fg)

        (set-face-background 'ediff-fine-diff-B diff-fine-bg)
        (set-face-foreground 'ediff-fine-diff-B diff-fine-fg)

        (set-face-background 'ediff-fine-diff-C diff-merge-bg)
        (set-face-foreground 'ediff-fine-diff-C diff-merge-fg)

        (set-face-background 'ediff-fine-diff-Ancestor diff-merge-bg)
        (set-face-foreground 'ediff-fine-diff-Ancestor diff-merge-fg) ))

(defun display-faces-for-magit ()
    "display-faces-for-magit

     set the faces colors for magit
  "
    (interactive)

    (grail-ignore
        "Load and configure magit"
        "theme magit"
        (require 'magit)

        (set-face-foreground 'git-commit-summary "grey60")

        (set-face-background 'magit-diff-removed-highlight "DarkOrange4")
        (set-face-foreground 'magit-diff-removed-highlight "grey60")

        (set-face-background 'magit-diff-context-highlight "grey20")
        (set-face-foreground 'magit-diff-context-highlight "grey60")

        (set-face-background 'magit-diff-added-highlight "DarkOliveGreen")
        (set-face-foreground 'magit-diff-added-highlight "grey60")

        (set-face-background 'magit-diff-removed "DarkOrange4")
        (set-face-foreground 'magit-diff-removed "grey60")

        (set-face-background 'magit-diff-context "grey20")
        (set-face-foreground 'magit-diff-context "grey60")

        (set-face-background 'magit-diff-added "DarkOliveGreen")
        (set-face-foreground 'magit-diff-added "grey60")))

(defun display-faces-for-diff-mode ()
    "display-faces-for-diff-mode

     set the diff-mode colors
  "
    (interactive)

    (set-face-background 'diff-file-header "grey50")
    (set-face-foreground 'diff-file-header "black")

    (set-face-background 'diff-header "grey50")
    (set-face-foreground 'diff-header "black")

    (set-face-background 'diff-context "grey20")
    (set-face-foreground 'diff-context "grey60")

    (set-face-background 'diff-hunk-header "grey50")
    (set-face-foreground 'diff-hunk-header "black")

    (set-face-background 'diff-removed "DarkOrange4")
    (set-face-foreground 'diff-removed "grey60")

    (set-face-background 'diff-indicator-removed "DarkOrange4")
    (set-face-foreground 'diff-indicator-removed "grey60")

    (set-face-background 'diff-refine-removed "DarkOrange4")
    (set-face-foreground 'diff-refine-removed "grey60")
    (set-face-attribute 'diff-refine-removed nil :strike-through t)

    (set-face-background 'diff-added "DarkOliveGreen")
    (set-face-foreground 'diff-added "grey60")

    (set-face-background 'diff-indicator-added "DarkOliveGreen")
    (set-face-foreground 'diff-indicator-added "grey60")

    (set-face-background 'diff-refine-added "DarkOliveGreen")
    (set-face-foreground 'diff-refine-added "grey60")
    (set-face-attribute 'diff-refine-added nil :underline t))

(defun display-faces-for-whitespace-mode ()
    (set-face-background 'whitespace-tab "red")
    (set-face-foreground 'whitespace-tab "yellow")

    (set-face-attribute 'whitespace-tab nil :underline t)
    (set-face-attribute 'whitespace-tab nil :inverse-video nil)

    (set-face-background 'whitespace-trailing personal-bg-color)
    (set-face-foreground 'whitespace-trailing "yellow")

    (set-face-attribute 'whitespace-trailing nil :underline t)
    (set-face-attribute 'whitespace-trailing nil :inverse-video nil))

(defun display-faces-for-helm ()
    (interactive)
    (grail-ignore
        "Load and configure helm"
        "theme helm"

        (require 'helm)

        (set-face-background 'helm-source-header "black")
        (set-face-foreground 'helm-source-header "DeepSkyBlue4")

        (set-face-background 'helm-visible-mark "black")
        (set-face-foreground 'helm-visible-mark "orange1")

        (set-face-background 'helm-header "black")
        (set-face-foreground 'helm-header "LightSteelBlue")

        (set-face-background 'helm-candidate-number "black")
        (set-face-foreground 'helm-candidate-number "firebrick1")

        (set-face-background 'helm-selection "grey20")
        (set-face-foreground 'helm-selection "LightSteelBlue")

        (set-face-background 'helm-selection "grey20")
        (set-face-foreground 'helm-selection "LightSteelBlue")

        (set-face-background 'helm-ff-directory personal-bg-color)
        (set-face-foreground 'helm-selection "LightSteelBlue4")

        (set-face-background 'helm-ff-directory personal-bg-color)
        (set-face-foreground 'helm-ff-directory "LightSteelBlue4")))

(defun display-faces-for-paren ()
    (interactive)
    (set-face-background 'paren-face-match "grey15"))

(defun display-faces-for-flyspell ()
    (set-face-attribute  'flyspell-incorrect nil :underline t))

(defun display-faces-for-term ()
    (set-face-foreground 'term "DarkOrange2") )

(defun display-faces-for-smerge ()
    "display-faces-for-smerge

     set the ediff graphical colors
    "
    (interactive)

    (set-face-foreground 'smerge-upper "DarkOrange4")
    (set-face-background 'smerge-upper "grey60")

    (set-face-foreground 'smerge-base "grey20")
    (set-face-background 'smerge-base "grey60")

    (set-face-foreground 'smerge-lower "DarkOliveGreen")
    (set-face-background 'smerge-lower "grey60"))

(defun display-faces-graphical ()
    (require 'cperl-mode)
    (display-faces-for-cperl)

    (require 'ediff)
    (display-faces-for-ediff)

    (display-faces-for-diff-mode)

    (display-faces-for-magit)

    (require 'whitespace)
    (display-faces-for-whitespace-mode)

    (display-faces-for-helm)

    ;; seems to collide with mic-paren
;;     (display-faces-for-paren)

    (require 'flyspell)
    (display-faces-for-flyspell)

    (require 'term)
    (display-faces-for-term)

    (require 'smerge-mode)
    (display-faces-for-smerge)

    (set-face-background 'region "RoyalBlue")
    (set-face-foreground 'region "grey65"))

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

        (display-faces-graphical)

        (grail-emacs-version 31
            (grail-elisp-faces))

        (add-hook 'after-make-frame-functions
            (lambda (frame)
                (grail-set-font (grail-build-font frame)) ))

        (set-face-background 'default personal-bg-color)
        (set-face-foreground 'default personal-fg-color)
        (set-face-attribute 'default nil :extend t)

        (display-faces-general)
        (display-mic-paren) ))

(defun grail-reload-graphical ()
    "command to reload the graphical configuration"
    (interactive)
    (grail-load-graphical (selected-frame)) )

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

        (grail-set-font (concat font "-" (number-to-string size)))  ))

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

(provide 'graphical-display)

