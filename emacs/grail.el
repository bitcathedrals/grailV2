;; -*- lexical-binding: t; -*-

;; Grail loads an Emacs configuration in a robust, modular, and mode
;; aware manner.

;; The user has the opportunity to split their emacs configuration
;; into seperate files making it much easier to maintain. If the elisp
;; is sorted into the files treated as special, where grail loads them
;; directly by name, then the user configuration, it will work
;; properly when emacs in started in different modes:

;; * tty           - a console frame
;; * gui           - a graphical frame

;; The error trapping in grail catches errors in both errors in grail
;; itself, and in the configuration. This allows Emacs to start
;; containing the errors and reporting them. This is vital to using
;; Emacs to fix such errors :) and avoiding the dreaded --debug-init.

;; The second level of features involve managing load-path and third
;; party code not distributed with emacs itself.

;; It is very common for load-path to evolve, or devolve :) in a
;; hackish way until it is difficult to maintain. The tree structure
;; for a configuration defined by grail is used to construct a
;; load-path that scales from simple configuration to ambitious elisp
;; hacking.

;; There wealth of third party emacs packages provide powerful
;; functionality, but they are a burden to maintain, and especially to
;; replicate across multiple machines.

;; grail provides a sophisticated loader for loading custom code and
;; third party packages.

(require 'server)

;; check all the suffixes and prefer the newer file
(setq load-prefer-newer t)

(defconst grail-project-url "https://github.com/bitcathedrals/grail/"
    "the project page for Grail")

;;
;; grail error handling
;;

(defun grail-format-error (information)
    (string-join
     (mapcar
      (lambda (info)
          (cond
           ((not info)     "no information")
           ((stringp info) info)
           (t              (pp-to-string info))))
      information)
     " -> "))

(defun grail-report (type component message &optional info)
    (with-current-buffer "*scratch*"
        (let
                ((report-start (point))
                 (report (format "Grail %s! (%s) while \"%s\": %s"
                                 type
                                 component
                                 message
                                 (cond
                                  ((not info)      "no information")
                                  ((stringp info)  info)
                                  ((listp info)    (grail-format-error info))
                                  (t               (pp-to-string info))))))

            ;; put in both messages and the scratch buffer
            (message "%s" report)
            (insert (concat "; " report)))

        (insert "\n\n")))

(defun grail-report-fail (component message &optional info)
    (grail-report "Failure" component message info))

(defun grail-report-error (component message &optional info)
    (grail-report "Error/ignored" component message info))

(defun grail-report-info (component &rest info)
    (message "Grail Info (%s) ->%s" component (string-join (mapcar
                                                            (lambda (data)
                                                                (concat " " (if (stringp data)
                                                                                    data
                                                                                (pp-to-string data))))
                                                            info))))

(defun grail-report-quiet (type component message &optional info)
    (message "Grail %s! (%s) while \"%s\": %s"
             type
             component
             message
             (cond
              ((not info)      "no information")
              ((stringp info)  info)
              ((listp info)    (grail-format-error info))
              (t               (pp-to-string info)))))

(define-error 'grail-fail "grail failure")
(defconst grail-abort nil)

(defun grail-mk-signal (&rest other)
    (let
            ((signal-data '()))

        (mapc
         (lambda (x)
             (when x
                 (setq signal-data (cons x signal-data))))
         other)

        signal-data))

(defun grail-signal-fail (fail-where fail-what &optional info)
    (grail-report-fail fail-where fail-what info)
    (signal 'grail-fail (grail-mk-signal (concat fail-where " failed"))))

(defun grail-signal-error (fail-where fail-what &optional info)
    (grail-report-error fail-where fail-what info)
    (signal 'grail-fail (grail-mk-signal (concat fail-where " failed"))))

(defun grail-signal-abort (fail-where fail-what &optional info)
    "dual use. reports the error given and throws abort."
    (condition-case trap-error
            (progn
                (grail-report-error fail-where fail-what info)
                (throw 'grail-abort 'grail-abort))

        ('error
         (grail-signal-fail fail-where "could not throw a grail-fail abort" trap-error))))

(defmacro grail-fail (where what &rest body)
    `(condition-case trap-error
             (let
                     ((trap-abort (catch 'grail-abort ,@body)))

                 (when (equal trap-abort 'grail-abort)
                     (grail-signal-fail ,where ,what trap-abort))

                 trap-abort)

         ('grail-fail
          (grail-signal-fail ,where ,what trap-error))
         ('error
          (grail-signal-fail ,where ,what trap-error))))

(defmacro grail-abort (where what &rest body)
    `(condition-case trap-error
             (progn ,@body)

         ('grail-fail
          (grail-signal-abort ,where ,what trap-error))
         ('error
          (grail-signal-abort ,where ,what trap-error))))

(defmacro grail-recover (where what recover &rest body)
    `(condition-case trap-error
             (progn ,@body)

         ('grail-fail
          (progn
              (grail-report-fail ,where ,what (list "attempting to recover from:" trap-error))

              (unless ,recover
                  (grail-signal-abort ,where ,what trap-error))))
         ('error
          (progn
              (grail-report-fail ,where ,what (list "attempting to recover from:" trap-error))

              (unless ,recover
                  (grail-signal-abort ,where ,what trap-error))))))

(defmacro grail-ignore (where what &rest body)
    `(condition-case trap-error
             (progn ,@body
                    t)

         ('grail-fail
          (grail-report-error ,where ,what trap-error)
          nil)

         ('error
          (grail-report-error ,where ,what trap-error)
          nil)))

(defmacro grail-backtrace (where what &rest body)
    `(let ((captured-bt nil))
         (condition-case err
                (handler-bind ((error (lambda (err)
                                       (setq captured-bt (backtrace-to-string)))))
                     (progn ,@body)
                    t)
             (error
             (progn
                 (grail-report-error ,where ,what (format "grail error+backtrace: %S\nBacktrace:\n%s" err captured-bt))
                 nil)))))

(defmacro grail-emacs-version (version &rest body)
    `(if (>= ,version emacs-major-version)
         (progn
            ,@body
            t)
        nil))

;;
;; path handling
;;

(defun grail-file-if-ok (path)
    "return the path if the file is readable, otherwise nil"
    (if (and path (file-readable-p path))
            (expand-file-name path)))

(defun grail-dir-if-ok (path)
    "return the path if the directory is readable, otherwise nil"

    (if (and path (file-accessible-directory-p path))
            (expand-file-name path)))

(defun grail-dir-always (path)
    "grail-dir-always

   If the directory PATH does not already exist then create it.
   return the path of the directory or nil.
  "
    (if (grail-dir-if-ok path)
            (expand-file-name path)
        (progn
            (make-directory path t)
            (expand-file-name path))))

;;
;; profiling
;;

(defmacro elapsed (&rest body)
  "Execute BODY and return the elapsed time as a formatted string in seconds."
  (declare (indent 0))
  (let ((start (make-symbol "start")))
    `(let ((,start (current-time)))
       ,@body
       (format "%.4fs" (float-time (time-subtract (current-time) ,start))))))

;;
;; elisp loading
;;

(defun grail-load-elisp (path)
    "grail-load-elisp PATH

     load a elisp file at path.
  "
    (let ((success nil))
        (grail-recover
         "grail-load-elisp"
         "loading file"
         t
         (let ((time (elapsed
                         (load (expand-file-name path))
                         (setq success t))))
             (grail-report-info "grail-load-elisp" "load good:" path "elapsed:" time)
             success))))

;;
;; config files
;;

(defun grail-try-config-elisp (name)
    "grail-try-config-elisp NAME

     try to load a optional elisp file.
  "
    (grail-ignore
     "grail-try-config-elisp"
     "loading a optional elisp file."
     (grail-load-elisp (concat grail-elisp-root "/" name))))


(defun grail-skip-config-elisp (name)
    "grail-skip-config-elisp NAME

     try to load a optional elisp file.
  "
    (let ((path (concat grail-elisp-root "/" name)))
        (when (file-exists-p path)

            (grail-report-info "grail-skip-config-elisp" "loading an skipable elisp config" name)

            (grail-ignore
             "grail-skip-config-elisp"
             "loading a skipable elisp file."
             (grail-load-elisp path)))))

(defun grail-elisp-in-directory (path)
    (mapcar (lambda (x) (concat path "/" x)) (directory-files path nil "\\.elc?\\'")))

;;
;; MacOS requires this hack to load native. It assumes the gcc compiler.
;;

(grail-ignore
"Grail Core MacOS"
"configuring LIBRARY_PATH"
    (when (eq system-type 'darwin)
    (let ((lib (if (file-directory-p "/opt/emacs")
                    "/opt/emacs/opt/gcc/lib/gcc/current"
                    "/usr/emacs/opt/gcc/lib/gcc/current")))
        (when (file-directory-p lib)
            (let ((hit (car (directory-files-recursively lib "\\`libemutls_w\\.a\\'"))))
                (when hit
                    (setenv "LIBRARY_PATH"
                        (string-join
                        (delq nil (list (directory-file-name (file-name-directory hit))
                                   lib
                                   (getenv "LIBRARY_PATH")))
                   ":"))))))))

;;
;; Loading Entry Point
;;

(grail-ignore
 "Grail Core"
 "Grail Loading...."

 (grail-fail
  "grail elisp-root"
  "Finding elisp-root"

  ;;
  ;; boot
  ;;

  (defconst grail-elisp-root (concat (getenv "HOME") "/.emacs.grail/")
      "The root of the user's elisp tree")

  (grail-report-info "grail" "checking elisp-root" grail-elisp-root)

  ;; abort the rest of grail if the USER_ELISP tree cannot be found.
  (unless (grail-dir-if-ok grail-elisp-root)
      (grail-signal-fail "grail" "checking directory accessibility" "cannot read directory")))

 (defconst grail-boot-load-path load-path
     "The load-path as constructed by emacs before grail initialization")
 ;;
 ;; local elisp
 ;;

 (defconst grail-local-elisp
     (concat grail-elisp-root "/local/")
     "The directory containing elisp that is not purely configuration")

 (defconst grail-local-profiles (concat grail-elisp-root "/profiles/")
     "The directory containing Grail profiles modules.")

 (defconst grail-local-templates
     (concat grail-elisp-root "/templates/")
     "local templates maintained by the user.")

 ;;
 ;; dist elisp
 ;;

 (defconst grail-dist-dir
     (concat grail-elisp-root "/dist/")
     "The directory for managing distributed packages")

 (defconst grail-dist-elisp
     (concat grail-dist-dir "/elisp/")
     "The directory containing third-party elisp extensions of Emacs.")

 (defconst grail-dist-git
     (concat grail-dist-dir "/git/")
     "git version control managed third party elisp")

 ;;
 ;; state
 ;;

 (defconst grail-state-path (concat (getenv "HOME") "/.emacs.d/")
     "The grail session state & persistent data directory which defaults to .emacs.d")

 (defconst grail-settings-file
     (concat grail-state-path "/" "customize-settings.el")
     "The file where Emacs writes settings and customize data")

 (defconst grail-server-state (concat grail-state-path "/server/")
     "the path to the grail interpreters directory for interpreter files.")

 (defvar grail-font-family nil
     "a list of preferred font families")

 (defvar grail-config-load-ordered nil
     "a list of user-elisp files to load in order")

 ;;
 ;; load grail-load
 ;;

 (grail-fail
  "grail elisp-root"
  "loading grail loader"

  (grail-try-config-elisp "grail-load.el")
  (grail-report-info "grail" "loader loaded" "grail-load"))

 (grail-ignore
  "emacs persistent state"
  "make state dir, redirect user-init-file and custom-file variables to grail-settings-file"

  ;; make sure there is a directory for session state and persistent data
  (grail-dir-always grail-state-path))

 ;;
 ;; load grail-profile so it's functions are available
 ;; for adding profiles
 ;;

 (grail-ignore
  "grail profile load"
  "loading grail profile"

  (grail-try-config-elisp "grail-profile")
  (grail-report-info "grail" "profile modoule loaded" "grail-profile"))

 ;;
 ;; make elisp available early
 ;;

 (grail-ignore
  "load elisp"
  "load elisp file in grail for use early"

  (grail-try-config-elisp "elisp"))

 ;;
 ;; generate load-path
 ;;

 (grail-fail "update load path"
  "grail update load path for platform"

  (grail-update-load-path))

 ;;
 ;; Host specific adaptation
 ;;

 ;; Each host system has a file that normalizes the platform
 ;; and extends the library search space for extra libraries the system
 ;; manages.
 ;;
 ;; these files and platform specific customization are loaded by
 ;; platform here.

 (grail-ignore
  "load system elisp"
  "Loading the OS specific elisp."

  (grail-try-config-elisp
   (concat (cond
            ((string-equal "gnu/linux"      system-type)  "systems/linux")
            ((string-equal "darwin"         system-type)  "systems/macos")
            ((string-equal "berkeley-unix"  system-type)  "systems/BSD")
            ((string-equal "gnu/windows-nt" system-type)  "systems/windows"))))

  (let*
          ((full-hostname (system-name))
           (host (car (split-string full-hostname "\\."))))

      (grail-skip-config-elisp
       (concat "hosts/" host ".el")))

  (grail-skip-config-elisp
   (concat "users/" (concat (user-login-name) ".el"))))

 (defconst grail-config-load-masked '("grail.el"
                                      "grail-load.el"
                                      "grail-profile.el"
                                      "graphical-modes.el"
                                      "grail-graphical.el"
                                      "terminal.el"
                                      "elisp.el"))

 (grail-ignore
  "user-elisp loading"
  "load the ordered emacs config files"
  (mapc
   (lambda (ordered-config)
       (grail-try-config-elisp ordered-config))
   grail-config-load-ordered))

 (grail-ignore
  "user-elisp loading"
  "user elisp files in ~/.emacs.grail"
  (let
          ((config-files (grail-elisp-in-directory grail-elisp-root))
           (no-load (append grail-config-load-ordered grail-config-load-masked)))

      (mapc
       (lambda (config-file)
           (unless (member (file-name-nondirectory config-file) no-load)
               (grail-ignore
                "user elisp loading"
                "User Configuration"
                (grail-report-info "Loading User Config"
                                   (format "loading user configuration \"%s\"" (file-name-base config-file)))
                (grail-load-elisp config-file))))
       config-files)))

 (grail-ignore
  "Load Terminal Display"
  "Configure the display for Terminals"

  (grail-try-config-elisp "terminal"))

 (grail-ignore
  "Load Graphical Display"
  "Configure the display for Graphical Windows"

  (grail-try-config-elisp "grail-graphical")

  (grail-try-config-elisp "graphical-modes"))

 (grail-ignore
  "Grail Profiles"
  "loading Grail Profiles"

  (grail-load-all-profiles))

 (grail-ignore
  "Grail Server"
  "Staring Emacs server"

  (unless server-process
      (server-start))))
