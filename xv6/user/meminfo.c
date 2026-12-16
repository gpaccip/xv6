#include "kernel/types.h"
#include "kernel/meminfo.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
  struct meminfo mi;

  if(argc > 1) {
    fprintf(2, "Uso: meminfo\n");
    exit(1);
  }

  if(getmeminfo(&mi) < 0) {
    fprintf(2, "meminfo: error al obtener informacion de memoria\n");
    exit(1);
  }

  printf("INFORMACION DE MEMORIA\n");
  printf("Tamano de pagina     : %d bytes\n", (int)mi.page_size);
  printf("Marcos libres        : %d\n", (int)mi.free_frames);
  printf("Memoria fisica libre : %d KiB (%d bytes)\n",
         (int)(mi.free_bytes / 1024), (int)mi.free_bytes);
  printf("Memoria del proceso  : %d bytes\n", (int)mi.proc_sz);

  exit(0);
}