# /usr/bin/env bash

echo "$1 is the source directory"
echo "$2 is the target directory"

echo "source dir is ${1} target is ${2}"

for file in $(ls ${1}/**/*.el ${1}/emacs/local/**/*.el)
do
    if echo $file | grep "/dist/"
    then
        continue
    fi

    target=${file#*/}

    echo "source file = $file target file is ${2}/${target}"

    sed <${file} -e 's,( *,(,g' | sed -e 's, *),),g' >${2}/${target}
done

