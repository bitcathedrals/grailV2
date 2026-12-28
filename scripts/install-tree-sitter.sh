#! /usr/bin/env bash

TARGET=$HOME/.emacs.d/tree-sitter/
test -d $TARGET || mkdir -p $TARGET

system=$(uname)

GRAIL_ROOT="$(dirname $0)/.."
GRAIL_TREE_SITTER=$(readlink -f "$GRAIL_ROOT/emacs/dist/tree-sitter/")

echo "tree-sitter repos in: $GRAIL_TREE_SITTER"

MAKE=make
SHARED_OBJECTS="so"

case $system in
    "Darwin")
        eval "$(/opt/emacs/bin/brew shellenv)"

        SHARED_OBJECTS="dylib"
        ;;
    "OpenBSD")
        MAKE="gmake"
        ;;
esac

for lang in $(find $GRAIL_TREE_SITTER -maxdepth 1 -type d -print)
do
    echo "installing language: $lang"

    (cd $lang && ${MAKE} clean && ${MAKE} && cp *.${SHARED_OBJECTS} $TARGET)
done
