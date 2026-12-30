AC_INIT([odep], [0.1.0])
AC_CANONICAL_HOST
AM_INIT_AUTOMAKE(AC_PACKAGE_NAME, AC_PACKAGE_VERSION)

CFLAGS=" $CFLAGS"
CXXFLAGS=" $CXXFLAGS"
LDFLAGS=" $LDFLAGS"

AC_ARG_ENABLE(debug,   [  --enable-debug         enable debug support],,enable_debug=no)

if test "$enable_debug" = yes ; then
	CFLAGS=" $CFLAGS -DDEBUG"
	CXXFLAGS=" $CXXFLAGS -DDEBUG"
	AC_DEFINE(DEBUG, 1, [Define if debugging is enabled.])
fi

# Checks for programs.
AC_PROG_CXX
AC_PROG_INSTALL
AC_PROG_AWK
AC_PROG_RANLIB

# Checks for header files.
AC_CHECK_HEADERS([sys/stat.h unistd.h dirent.h])

# Checks for typedefs, structures, and compiler characteristics.
AC_C_CONST
AC_C_INLINE
AC_TYPE_SIZE_T

# Checks for library functions
AC_CHECK_FUNCS([gethostbyname gettimeofday memmove memset pow select socket])

AC_CONFIG_FILES(Makefile src/Makefile tests/Makefile Doxyfile)
AC_OUTPUT

echo
echo $PACKAGE $VERSION configured
echo
