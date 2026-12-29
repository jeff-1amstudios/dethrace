#include "harness/os.h"
#include <dirent.h>
#include <libgen.h>
#include <limits.h>
#include <string.h>

static DIR* directory_iterator;
static char path_buffer[PATH_MAX];

void OS_InstallSignalHandler(char* program_name) {
}

void OS_RemoveSignalHandler(void) {
}

char* OS_GetFirstFileInDirectory(char* path) {
    if (directory_iterator) {
        closedir(directory_iterator);
    }
    directory_iterator = opendir(path);
    return OS_GetNextFileInDirectory();
}

char* OS_GetNextFileInDirectory(void) {
    if (directory_iterator) {
        struct dirent* entry;
        while ((entry = readdir(directory_iterator)) != NULL) {
            if (entry->d_type == DT_REG) {
                return entry->d_name;
            }
        }
        closedir(directory_iterator);
        directory_iterator = NULL;
    }
    return NULL;
}

FILE* OS_fopen(const char* pathname, const char* mode) {
    return fopen(pathname, mode);
}

size_t OS_ConsoleReadPassword(char* buffer, size_t length) {
    if (length) {
        buffer[0] = '\0';
    }
    return 0;
}

char* OS_Dirname(const char* path) {
    snprintf(path_buffer, sizeof(path_buffer), "%s", path);
    return dirname(path_buffer);
}

char* OS_Basename(const char* path) {
    snprintf(path_buffer, sizeof(path_buffer), "%s", path);
    return basename(path_buffer);
}

char* OS_GetWorkingDirectory(char* argv0) {
    return "/";
}

int OS_GetPrefPath(char* dest, char* app) {
    strcpy(dest, "/");
    return 0;
}

// Browsers cannot participate in LAN discovery or open UDP sockets.
int OS_GetAdapterAddress(char* name, void* address) {
    return 0;
}

int OS_InitSockets(void) {
    return -1;
}

void OS_CleanupSockets(void) {
}

int OS_GetLastSocketError(void) {
    return -1;
}

int OS_SetSocketNonBlocking(int socket) {
    return -1;
}

int OS_CloseSocket(int socket) {
    return -1;
}
