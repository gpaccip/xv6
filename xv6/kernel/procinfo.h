#ifndef _PROCINFO_H_
#define _PROCINFO_H_

#define MAX_PSINFO 64

// Estados de proceso compatibles con enum procstate en kernel/proc.h
#define PROC_UNUSED   0
#define PROC_USED     1
#define PROC_SLEEPING 2
#define PROC_RUNNABLE 3
#define PROC_RUNNING  4
#define PROC_ZOMBIE   5

struct procinfo {
  int pid;         // Identificador del proceso
  char name[16];   // Nombre del proceso
  int state;       // Estado actual del proceso
  int dispatches;  // Numero de veces seleccionado por el planificador
};

#endif
