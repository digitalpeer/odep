AM_CXXFLAGS = -Wall

bin_PROGRAMS = odep

odep_SOURCES = 	main.cpp

# libutils.a must be listed here (not as -lutils) so automake
# builds it before odep is linked.
odep_LDADD = libutils.a

noinst_LIBRARIES = libutils.a

libutils_a_SOURCES = filesystem.cpp \
filesystem.h \
process.cpp \
process.h \
stringmanip.cpp \
stringmanip.h \
tokenize.cpp \
tokenize.h \
utils.h
