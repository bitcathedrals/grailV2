#! /usr/bin/env bash

run-emacs : '(byte-recompile-directory "~/code/grail/emacs/local" 0 t)'
run-emacs : '(byte-recompile-directory "~/code/grail/emacs/profiles" 0 t)'
