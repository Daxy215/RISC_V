
#define _DEFAULT_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <fcntl.h>
#include <termios.h>
#include <signal.h>
#include <errno.h>
#include <string.h>
#include <sys/select.h>

static volatile sig_atomic_t running = 1;

void stop(int sig) {
    (void)sig;
    running = 0;
}

int main(void) {
    const char *port = "/dev/ttyUSB1";
    int fd;
    struct termios tty;

    signal(SIGINT, stop);
    signal(SIGTERM, stop);

    while (running) {
        fd = open(port, O_RDWR | O_NOCTTY | O_NONBLOCK);

        if (fd < 0) {
            perror("Opening serial port");
            sleep(2);
            continue;
        }

        if (tcgetattr(fd, &tty) != 0) {
            perror("tcgetattr");
            close(fd);
            sleep(2);
            continue;
        }

        cfmakeraw(&tty);
        cfsetispeed(&tty, B9600);
        cfsetospeed(&tty, B9600);

        tty.c_cflag |= CLOCAL | CREAD;
        tty.c_cflag &= ~CSTOPB;
        tty.c_cflag &= ~CRTSCTS;
        tty.c_cflag &= ~PARENB;
        tty.c_cflag &= ~CSIZE;
        tty.c_cflag |= CS8;
        tty.c_cc[VMIN] = 0;
        tty.c_cc[VTIME] = 1;

        if (tcsetattr(fd, TCSANOW, &tty) != 0) {
            perror("tcsetattr");
            close(fd);
            sleep(2);
            continue;
        }

        tcflush(fd, TCIOFLUSH);
        fprintf(stderr, "\nFPGA connected. Ctrl+C to exit.\n");

        while (running) {
            fd_set readfds;
            FD_ZERO(&readfds);
            FD_SET(fd, &readfds);
            FD_SET(STDIN_FILENO, &readfds);

            int maxfd = fd > STDIN_FILENO ? fd : STDIN_FILENO;
            int result = select(maxfd + 1, &readfds, NULL, NULL, NULL);

            if (result < 0) {
                if (errno == EINTR) continue;
                break;
            }

            char buffer[256];

            if (FD_ISSET(fd, &readfds)) {
                ssize_t n = read(fd, buffer, sizeof(buffer));
                if (n > 0)
                    write(STDOUT_FILENO, buffer, n);
                else if (n < 0 && errno != EAGAIN && errno != EINTR)
                    break;
            }

            if (FD_ISSET(STDIN_FILENO, &readfds)) {
                ssize_t n = read(STDIN_FILENO, buffer, sizeof(buffer));
                if (n <= 0) break;

                ssize_t sent = 0;
                while (sent < n) {
                    ssize_t w = write(fd, buffer + sent, n - sent);
                    if (w > 0) sent += w;
                    else if (w < 0 && errno == EINTR) continue;
                    else break;
                }
            }
        }

        close(fd);

        if (running) {
            fprintf(stderr, "\nUSB serial disconnected. Reconnecting...\n");
            sleep(2);
        }
    }

    return 0;
}

