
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
        (set-face-foreground 'paren-face-no-match "IndianRed")))

(defun display-faces-for-cperl ()
    (setq cperl-invalid-face nil)

    (set-face-background 'cperl-array-face personal-bg-color)
    (set-face-foreground 'cperl-array-face "khaki3")

    (set-face-background 'cperl-hash-face personal-bg-color)
    (set-face-foreground 'cperl-hash-face "aquamarine3")

    (set-face-background 'cperl-nonoverridable-face personal-bg-color)
    (set-face-foreground 'cperl-nonoverridable-face "goldenrod3"))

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
        (set-face-foreground 'ediff-fine-diff-Ancestor diff-merge-fg)))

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

    (require 'diff-mode)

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
    (set-face-foreground 'term "DarkOrange2"))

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

(defun grail-reload-graphical-modes ()
    (interactive)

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

(grail-reload-graphical-modes)
