#! /bin/sh

touch NEWS AUTHORS ChangeLog
aclocal
autoconf -f
automake --add-missing -c
