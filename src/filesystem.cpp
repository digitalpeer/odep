/*
 * odep - Generate Object Dependency Graph
 *
 * Copyright (C) 2003-2005, J.D. Henderson <www.digitalpeer.com>
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
 */
#include "filesystem.h"

#include <string.h>
#include <iostream>
#include <vector>

#include <sys/stat.h>
#include <sys/types.h>
#include <libgen.h>   // used for stripping filenames or directories from a path
#include <errno.h>

using namespace std;

string
Basename(const string& path)
{
   vector<char> temp(path.size() + 1);
   strcpy(temp.data(), path.c_str());
   // ::basename() may modify its argument buffer
   string base = ::basename(temp.data());
   return base;
}

int
FileType(const string& name)
{
   struct stat statbuf;

   if (::stat(name.c_str(), &statbuf) < 0)
   {
      if (errno != ENOENT)
      {
         cerr << "Failed to stat file " << name.c_str() << endl;
      }
      return FILE_TYPE_NONE;
   }

   if (S_ISREG(statbuf.st_mode))
   {
      return FILE_TYPE_FILE;
   }

   if (S_ISDIR(statbuf.st_mode))
   {
      return FILE_TYPE_DIRECTORY;
   }

   return FILE_TYPE_UNKNOWN;
}

DIR*
OpenDirectory(const string& name)
{
   return opendir(name.c_str());
}

void
CloseDirectory(DIR* dir)
{
   closedir(dir);
}

char*
NextFilename(DIR* dir)
{
   struct dirent* entry;

   do
   {
      entry = readdir(dir);
      if (entry == NULL)
      {
         return NULL;
      }
   }
   while ((entry->d_name[0] == '.' &&
           (entry->d_name[1] == '\0'
            ||
            (entry->d_name[1] == '.' && entry->d_name[2] == '\0'))));

   return entry->d_name;
}
