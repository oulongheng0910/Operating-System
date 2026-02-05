#include <unistd.h>
#include <fcntl.h>
#include <time.h>
#include <string.h>
#include <stdio.h>

int main(void) {
    int fd;
    time_t t = time(NULL);
    char buf[128];

    int len = snprintf(buf, sizeof(buf),
        "Name: Heng oulong\nDate: %s", ctime(&t));

    write(1, buf, len);                      
    fd = open("result.txt", O_WRONLY | O_CREAT | O_TRUNC, 0644);
    write(fd, buf, len);                        
    close(fd);

    return 0;
}
