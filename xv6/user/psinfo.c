#include "kernel/types.h"
#include "kernel/procinfo.h"
#include "user/user.h"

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

int
main(int argc, char *argv[])
{
  struct procinfo info[MAX_PSINFO];
  int count;

  if (argc > 1) {
    fprintf(2, "Uso: psinfo\n");
    exit(1);
  }

  count = getprocs(info, MAX_PSINFO);
  if (count < 0) {
    fprintf(2, "psinfo: error al obtener la tabla de procesos\n");
    exit(1);
  }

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

  exit(0);
}
