#include "kernel/types.h"
#include "kernel/meminfo.h"
#include "user/user.h"

#define PAGE_BYTES 4096

static void
imprimir(const char *titulo, struct meminfo *m)
{
  printf("\n[%s]\n", titulo);
  printf("  Marcos libres        : %d\n", (int)m->free_frames);
  printf("  Memoria fisica libre : %d KiB\n", (int)(m->free_bytes / 1024));
  printf("  Memoria del proceso  : %d bytes\n", (int)m->proc_sz);
}

int
main(int argc, char *argv[])
{
  struct meminfo m1, m2, m3;
  int paginas = 32; // Por defecto 32 paginas = 128 KiB

  if(argc == 2) {
    paginas = atoi(argv[1]);
    if(paginas <= 0 || paginas > 2048) {
      fprintf(2, "Uso: memtest [numero_paginas (1..2048)]\n");
      exit(1);
    }
  }

  int bytes = paginas * PAGE_BYTES;
  printf("=== EXPERIMENTO MEMTEST (%d paginas = %d KiB) ===\n", paginas, bytes / 1024);

  // 1. Estado inicial
  if(getmeminfo(&m1) < 0) {
    fprintf(2, "memtest: error en consulta inicial\n");
    exit(1);
  }
  imprimir("1. ESTADO INICIAL", &m1);

  // 2. Solicitar memoria con sbrk()
  char *ptr = sbrk(bytes);
  if(ptr == (char *)-1) {
    fprintf(2, "memtest: fallo sbrk()\n");
    exit(1);
  }

  // 3. Escribir datos en cada pagina reservada
  for(int i = 0; i < paginas; i++) {
    ptr[i * PAGE_BYTES] = (char)('A' + (i % 26));
  }

  // 4. Consultar nuevamente despues de asignar y escribir
  if(getmeminfo(&m2) < 0) {
    fprintf(2, "memtest: error en segunda consulta\n");
    exit(1);
  }
  imprimir("2. DESPUES DE sbrk() Y ESCRITURA", &m2);

  // 5. Liberar memoria y comprobar recuperacion
  if(sbrk(-bytes) == (char *)-1) {
    fprintf(2, "memtest: fallo al liberar con sbrk()\n");
    exit(1);
  }

  if(getmeminfo(&m3) < 0) {
    fprintf(2, "memtest: error en consulta final\n");
    exit(1);
  }
  imprimir("3. DESPUES DE LIBERAR MEMORIA", &m3);

  printf("\n--- RESUMEN COMPARATIVO ---\n");
  printf("Marcos consumidos al asignar : %d\n", (int)(m1.free_frames - m2.free_frames));
  printf("Incremento de p->sz          : +%d bytes\n", (int)(m2.proc_sz - m1.proc_sz));
  printf("Marcos recuperados al liberar: %d\n", (int)(m3.free_frames - m2.free_frames));

  // Pruebas de validacion de seguridad (Entregable 4A)
  printf("\n--- VALIDACION DE PARAMETROS INVALIDOS ---\n");
  int r_null = getmeminfo((struct meminfo *)0);
  int r_bad  = getmeminfo((struct meminfo *)0xFFFFFFFFFFFFFFFFULL);
  printf("getmeminfo(NULL)               -> retorno %d (%s)\n", r_null, r_null == -1 ? "PASS" : "FAIL");
  printf("getmeminfo(direccion invalida) -> retorno %d (%s)\n", r_bad,  r_bad == -1 ? "PASS" : "FAIL");

  exit(0);
}