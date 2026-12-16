#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/fcntl.h"
#include "kernel/fs.h"
#include "user/user.h"


int main(int argc, char *argv[]) {
    struct stat st;
    int fd, bloques;


    if (argc != 2) {
        printf("Uso: fileinfo archivo\n");
        exit(1);
    }


    fd = open(argv[1], O_RDONLY);


    if (fd < 0) {
        printf("No se pudo abrir el archivo\n");
        exit(1);
    }


    if (fstat(fd, &st) < 0) {
        printf("Error al consultar el archivo\n");
        close(fd);
        exit(1);
    }


    bloques = (st.size + BSIZE - 1) / BSIZE;


    printf("Archivo: %s\n", argv[1]);


    if (st.type == T_FILE)
        printf("Tipo: Archivo regular\n");
    else if (st.type == T_DIR)
        printf("Tipo: Directorio\n");
    else if (st.type == T_DEVICE)
        printf("Tipo: Dispositivo\n");


    printf("Inodo: %d\n", st.ino);
    printf("Tamano: %d bytes\n", (int)st.size);
    printf("Enlaces: %d\n", st.nlink);
    printf("Tamano de bloque: %d bytes\n", BSIZE);
    printf("Bloques de datos: %d (estimado)\n", bloques);


    close(fd);
    exit(0);
}
