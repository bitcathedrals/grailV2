;; -*- lexical-binding: t; -*-

(defun grail-elisp-files-in-path (path-arg)
    (directory-files path-arg nil "\\.elc?\\'"))

(defun grail-system-path-p (name)
    (or (string-prefix-p "." name)
        (string-equal "." name)
        (string-equal ".." name)))

(defun grail-elisp-dir-p (path &optional test)
    (let ((name (file-name-base path)))
        (when (and
             (file-directory-p path)
             (not (grail-system-path-p name))
             (if test
                     (funcall test path)
                 t)
             (grail-elisp-files-in-path path))
            t)))

;; (grail-elisp-dir-p  "~/.emacs.grail/local/elisp")

(defun grail-elisp-subdirs-recurse (path-arg &optional test)
  (let ((dirs nil))
    (when (grail-elisp-dir-p path-arg test)
        (add-to-list 'dirs path-arg)

        (mapc (lambda (path)
                  (when (grail-elisp-dir-p path test)
                      (let ((recurse (grail-elisp-subdirs-recurse path)))
                          (when recurse
                              ;; seriously? the order matters
                             (setq dirs (append dirs recurse))))))
              (directory-files path-arg t))
        (mapcar 'expand-file-name dirs))))

;; has subdirs
;; (grail-elisp-subdirs-recurse "~/code/grail/emacs/dist/git/helm")
;; (grail-elisp-subdirs-recurse "~/code/grail/emacs/dist/git/eat")

;; (grail-elisp-subdirs-recurse "~/.emacs.grail/local/")

;; seriously? trailing slash required?
(defun grail-elisp-subdirs-fixed (path-arg &optional test)
    ;; your not going to believe this but the load-path doesnt
    ;; work unless there is a trailing /
    (append (mapcar (lambda (path)
                        (expand-file-name (concat path "/")))
                    (grail-elisp-subdirs-recurse path-arg test))))

;; (grail-elisp-subdirs-fixed grail-local-elisp)

(defun grail-elisp-top-level (path-arg &optional test)
    (when (file-directory-p path-arg)
        (flatten-tree (remq nil (mapcar (lambda (x) (grail-elisp-subdirs-fixed x test))
                                        (directory-files path-arg t))))))

;; (grail-elisp-top-level "~/code/grail/emacs/local/")
;; (flatten-tree (grail-elisp-top-level grail-local-elisp))

(defun grail-update-load-path ()
  (interactive)
  "grail-update-load-path

   update the load path. all of the paths listed are scanned for sub-dirs and
   added. everything is pre-pended to grail-platform-load-path.
  "
  (setq load-path (flatten-tree `(
                                  ;;
                                  ;; my elisp
                                  ;;
                                  ,(grail-elisp-top-level grail-local-elisp)

                                  ;;
                                  ;; vendor elisp code
                                  ;;
                                  ,(grail-elisp-top-level grail-dist-elisp)

                                  ;;
                                  ;; vendor git repositories
                                  ;;
                                  ,(grail-elisp-top-level grail-dist-git)

                                  ;;
                                  ;; boot load-path
                                  ;;
                                  ,grail-boot-load-path))))

;; (grail-update-load-path)
;; (mapc 'print load-path)


