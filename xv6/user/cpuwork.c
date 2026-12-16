#include "kernel/types.h"
#include "kernel/procinfo.h"
#include "user/user.h"

#define N_HIJOS 3

struct child_report {
  int pid;
  int ticks;
  uint64 checksum;
};

static const char *
state_name(int state)
{
  switch (state) {
  case PROC_USED:
    return "USED";
  case PROC_SLEEPING:
    return "SLEEPING";
  case PROC_RUNNABLE:
    return "RUNNABLE";
  case PROC_RUNNING:
    return "RUNNING";
  case PROC_ZOMBIE:
    return "ZOMBIE";
  default:
    return "UNKNOWN";
  }
}

static void
print_padded(const char *s, int width)
{
  int len = strlen(s);
  printf("%s", s);
  for (int i = len; i < width; i++)
    printf(" ");
}

static void
print_procs_table(struct procinfo *info, int count)
{
  printf("PID\t");
  print_padded("NOMBRE", 16);
  print_padded("ESTADO", 12);
  printf("DESPACHOS\n");

  for (int i = 0; i < count; i++) {
    printf("%d\t", info[i].pid);
    print_padded(info[i].name, 16);
    print_padded(state_name(info[i].state), 12);
    printf("%d\n", info[i].dispatches);
  }
}

static int
find_dispatches(struct procinfo *info, int count, int pid)
{
  for (int i = 0; i < count; i++) {
    if (info[i].pid == pid)
      return info[i].dispatches;
  }
  return -1;
}

int
main(int argc, char *argv[])
{
  int millones = 60;
  int pfd[2];
  int pids[N_HIJOS];
  struct child_report reps[N_HIJOS];
  struct procinfo info[MAX_PSINFO];

  if (argc == 2) {
    millones = atoi(argv[1]);
    if (millones <= 0 || millones > 2000) {
      fprintf(2, "Uso: cpuwork [iteraciones_millones (1..2000)]\n");
      exit(1);
    }
  } else if (argc > 2) {
    fprintf(2, "Uso: cpuwork [iteraciones_millones (1..2000)]\n");
    exit(1);
  }

  if (pipe(pfd) < 0) {
    fprintf(2, "cpuwork: error al crear pipe\n");
    exit(1);
  }

  printf("=== EXPERIMENTO CPUWORK (%d hijos, %dM iteraciones/hijo) ===\n",
         N_HIJOS, millones);

  int t_inicio = uptime();

  for (int i = 0; i < N_HIJOS; i++) {
    int pid = fork();
    if (pid < 0) {
      fprintf(2, "cpuwork: fallo fork()\n");
      close(pfd[0]);
      close(pfd[1]);
      for (int j = 0; j < i; j++)
        wait(0);
      exit(1);
    }

    if (pid == 0) {
      close(pfd[0]);
      int t0 = uptime();
      volatile uint64 acc = 0;
      uint64 total_iters = (uint64)millones * 1000000ULL;

      for (uint64 k = 0; k < total_iters; k++) {
        acc += (k ^ 0x5a5aULL) & 0xffULL;
      }

      struct child_report rep;
      rep.pid = getpid();
      rep.ticks = uptime() - t0;
      rep.checksum = acc;
      write(pfd[1], &rep, sizeof(rep));
      close(pfd[1]);
      exit(0);
    }

    pids[i] = pid;
  }

  close(pfd[1]);

  // Dar tiempo a que los hijos sean planificados y consultar antes de que terminen
  pause(5);
  int count_mid = getprocs(info, MAX_PSINFO);
  if (count_mid >= 0) {
    printf("\n[1. ESTADISTICAS DURANTE LA EJECUCION (getprocs)]\n");
    print_procs_table(info, count_mid);
  }

  // Esperar los reportes de los 3 hijos (los hijos quedan ZOMBIE hasta wait())
  for (int i = 0; i < N_HIJOS; i++) {
    int n = read(pfd[0], &reps[i], sizeof(reps[i]));
    if (n != sizeof(reps[i])) {
      fprintf(2, "cpuwork: error leyendo reporte del hijo\n");
      close(pfd[0]);
      for (int j = 0; j < N_HIJOS; j++)
        wait(0);
      exit(1);
    }
  }
  close(pfd[0]);

  int t_total = uptime() - t_inicio;

  // Consultar despachos finales antes de liberar los procesos hijos con wait()
  int count_end = getprocs(info, MAX_PSINFO);

  for (int i = 0; i < N_HIJOS; i++) {
    wait(0);
  }

  printf("\n[2. RESULTADOS FINALES]\n");
  printf("Tiempo total del experimento: %d ticks\n", t_total);
  printf("PID\tTICKS\tDESPACHOS_FINALES\n");
  for (int i = 0; i < N_HIJOS; i++) {
    int desp = (count_end >= 0) ? find_dispatches(info, count_end, reps[i].pid) : -1;
    printf("%d\t%d\t%d\n", reps[i].pid, reps[i].ticks, desp);
  }
  (void)pids;

  // Pruebas de validacion de seguridad para getprocs (Entregable 4A)
  printf("\n--- VALIDACION DE PARAMETROS INVALIDOS (getprocs) ---\n");
  int r_null = getprocs((struct procinfo *)0, MAX_PSINFO);
  int r_bad  = getprocs((struct procinfo *)0xFFFFFFFFFFFFFFFFULL, MAX_PSINFO);
  int r_zero = getprocs(info, 0);
  int r_neg  = getprocs(info, -5);
  struct procinfo small_buf[1];
  int r_small = getprocs(small_buf, 1);

  printf("getprocs(NULL, MAX)          -> retorno %d (%s)\n", r_null,  r_null  == -1 ? "PASS" : "FAIL");
  printf("getprocs(dir invalida, MAX)  -> retorno %d (%s)\n", r_bad,   r_bad   == -1 ? "PASS" : "FAIL");
  printf("getprocs(buf, 0)             -> retorno %d (%s)\n", r_zero,  r_zero  == -1 ? "PASS" : "FAIL");
  printf("getprocs(buf, -5)            -> retorno %d (%s)\n", r_neg,   r_neg   == -1 ? "PASS" : "FAIL");
  printf("getprocs(buf[1], 1) [insuf.] -> retorno %d (%s)\n", r_small, r_small == -1 ? "PASS" : "FAIL");

  exit(0);
}
