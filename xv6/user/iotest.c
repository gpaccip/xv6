#include "kernel/types.h"
#include "kernel/fcntl.h"
#include "user/user.h"


int main() {
    char buffer[1024];
    int tamanos[] = {1, 128, 1024};
    int total = 64 * 1024;
    int fd, tam, inicio;
    int escrituras, lecturas;
    int tiempoEscritura, tiempoLectura;


    memset(buffer, 'A', sizeof(buffer));


    for (int i = 0; i < 3; i++) {
        tam = tamanos[i];
	printf("\nProbando buffer de %d bytes\n", tam);
        escrituras = 0;
        lecturas = 0;


        fd = open("iotest.tmp", O_CREATE | O_WRONLY | O_TRUNC);


        if (fd < 0) {
            printf("Error al crear el archivo\n");
            exit(1);
        }


        inicio = uptime();


        for (int j = 0; j < total; j += tam) {
            if (write(fd, buffer, tam) != tam) {
                printf("Error de escritura\n");
                close(fd);
                exit(1);
            }
            escrituras++;
        }


        tiempoEscritura = uptime() - inicio;
        close(fd);


        fd = open("iotest.tmp", O_RDONLY);


        if (fd < 0) {
            printf("Error al abrir el archivo\n");
            exit(1);
        }


        inicio = uptime();


        for (int j = 0; j < total; j += tam) {
            if (read(fd, buffer, tam) != tam) {
                printf("Error de lectura\n");
                close(fd);
                exit(1);
            }
            lecturas++;
        }


        tiempoLectura = uptime() - inicio;
        close(fd);


        printf("\nBuffer: %d bytes\n", tam);
        printf("Datos: %d bytes\n", total);
        printf("Escrituras: %d\n", escrituras);
        printf("Lecturas: %d\n", lecturas);
        printf("Tiempo de escritura: %d ticks\n", tiempoEscritura);
        printf("Tiempo de lectura: %d ticks\n", tiempoLectura);


        unlink("iotest.tmp");
    }


    exit(0);
}
