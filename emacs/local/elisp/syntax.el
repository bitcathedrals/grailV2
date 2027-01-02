;;
;; break out this piece as a stub for the full syntax-move
;; loading as a profile
;;

(defun syntax-move/enabled ()
    "syntax-move/enabled

   return non-nil if syntax-move is enabled in the buffer.
  "
    (when (boundp 'syntax-move/configured)
        t))

(provide 'syntax)
