#!/bin/bash

if ! command -v astyle >/dev/null 2>&1; then
    echo "astyle not found; install it (e.g. apt install astyle)";
    exit 1;
fi

style="--style=allman --indent=spaces=3 --indent-namespaces --lineend=linux --min-conditional-indent=0 --indent-col1-comments"
options="--options=none --pad-header --unpad-paren --suffix=none --convert-tabs --add-brackets"

astyle $style $options src/*.cpp src/*.h
