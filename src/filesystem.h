#ifndef COMMON_FILESYSTEM_H
#define COMMON_FILESYSTEM_H

#include <string>

#include <dirent.h>

/**
 * File types returned by FileType.
*/
enum
{
   FILE_TYPE_NONE,
   FILE_TYPE_FILE,
   FILE_TYPE_DIRECTORY,
   FILE_TYPE_UNKNOWN
};

/**
 * Get the base name of a path.
*/
std::string Basename(const std::string& path);

/**
 * Returns the type of file.
*/
int FileType(const std::string& name);

/**
 * Opens a directory handle.
*/
DIR* OpenDirectory(const std::string& name);

/**
 * Closes a directory handle.
*/
void CloseDirectory(DIR* dir);

/**
 * Returns the next filename on a directory handle, skipping "." and "..".
*/
char* NextFilename(DIR* dir);

#endif
