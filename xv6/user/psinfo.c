#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/proc.h"
#include "user/user.h"

#define MAX_PSINFO 64

int
main(void)
{
  struct procinfo info[MAX_PSINFO];
  int count;
  int i;

  count = getprocs(info);

  if (count < 0) {
    printf("Error al obtener los procesos\n");
    exit(1);
  }

  printf("\nPID\tNAME\t\tSTATE\t\tDISPATCHES\n");

  for (i = 0; i < count; i++) {
    printf("%d\t%s\t\t", info[i].pid, info[i].name);

    switch (info[i].state) {
      case 1:
        printf("USED");
        break;
      case 2:
        printf("SLEEPING");
        break;
      case 3:
        printf("RUNNABLE");
        break;
      case 4:
        printf("RUNNING");
        break;
      case 5:
        printf("ZOMBIE");
        break;
      default:
        printf("UNKNOWN");
    }

    printf("\t\t%d\n", info[i].dispatches);
  }

  exit(0);
}