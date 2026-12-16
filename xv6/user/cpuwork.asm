
user/_cpuwork:     formato del fichero elf64-littleriscv


Desensamblado de la sección .text:

0000000000000000 <print_padded>:
  }
}

static void
print_padded(const char *s, int width)
{
   0:	7179                	addi	sp,sp,-48
   2:	f406                	sd	ra,40(sp)
   4:	f022                	sd	s0,32(sp)
   6:	ec26                	sd	s1,24(sp)
   8:	e84a                	sd	s2,16(sp)
   a:	e44e                	sd	s3,8(sp)
   c:	1800                	addi	s0,sp,48
   e:	89aa                	mv	s3,a0
  10:	892e                	mv	s2,a1
  int len = strlen(s);
  12:	522000ef          	jal	534 <strlen>
  16:	84aa                	mv	s1,a0
  printf("%s", s);
  18:	85ce                	mv	a1,s3
  1a:	00001517          	auipc	a0,0x1
  1e:	d8650513          	addi	a0,a0,-634 # da0 <malloc+0x100>
  22:	3c7000ef          	jal	be8 <printf>
  for (int i = len; i < width; i++)
  26:	0124dc63          	bge	s1,s2,3e <print_padded+0x3e>
    printf(" ");
  2a:	00001997          	auipc	s3,0x1
  2e:	d7e98993          	addi	s3,s3,-642 # da8 <malloc+0x108>
  32:	854e                	mv	a0,s3
  34:	3b5000ef          	jal	be8 <printf>
  for (int i = len; i < width; i++)
  38:	2485                	addiw	s1,s1,1
  3a:	fe991ce3          	bne	s2,s1,32 <print_padded+0x32>
}
  3e:	70a2                	ld	ra,40(sp)
  40:	7402                	ld	s0,32(sp)
  42:	64e2                	ld	s1,24(sp)
  44:	6942                	ld	s2,16(sp)
  46:	69a2                	ld	s3,8(sp)
  48:	6145                	addi	sp,sp,48
  4a:	8082                	ret

000000000000004c <main>:
  return -1;
}

int
main(int argc, char *argv[])
{
  4c:	85010113          	addi	sp,sp,-1968
  50:	7a113423          	sd	ra,1960(sp)
  54:	7a813023          	sd	s0,1952(sp)
  58:	78913c23          	sd	s1,1944(sp)
  5c:	79213823          	sd	s2,1936(sp)
  60:	79313423          	sd	s3,1928(sp)
  64:	77613823          	sd	s6,1904(sp)
  68:	7b010413          	addi	s0,sp,1968
  int pfd[2];
  int pids[N_HIJOS];
  struct child_report reps[N_HIJOS];
  struct procinfo info[MAX_PSINFO];

  if (argc == 2) {
  6c:	4789                	li	a5,2
  6e:	0ef50963          	beq	a0,a5,160 <main+0x114>
    millones = atoi(argv[1]);
    if (millones <= 0 || millones > 2000) {
      fprintf(2, "Uso: cpuwork [iteraciones_millones (1..2000)]\n");
      exit(1);
    }
  } else if (argc > 2) {
  72:	4789                	li	a5,2
  int millones = 60;
  74:	03c00913          	li	s2,60
  } else if (argc > 2) {
  78:	10a7cc63          	blt	a5,a0,190 <main+0x144>
    fprintf(2, "Uso: cpuwork [iteraciones_millones (1..2000)]\n");
    exit(1);
  }

  if (pipe(pfd) < 0) {
  7c:	fb840513          	addi	a0,s0,-72
  80:	71a000ef          	jal	79a <pipe>
  84:	12054463          	bltz	a0,1ac <main+0x160>
    fprintf(2, "cpuwork: error al crear pipe\n");
    exit(1);
  }

  printf("=== EXPERIMENTO CPUWORK (%d hijos, %dM iteraciones/hijo) ===\n",
  88:	864a                	mv	a2,s2
  8a:	458d                	li	a1,3
  8c:	00001517          	auipc	a0,0x1
  90:	dc450513          	addi	a0,a0,-572 # e50 <malloc+0x1b0>
  94:	355000ef          	jal	be8 <printf>
         N_HIJOS, millones);

  int t_inicio = uptime();
  98:	78a000ef          	jal	822 <uptime>
  9c:	8b2a                	mv	s6,a0

  for (int i = 0; i < N_HIJOS; i++) {
  9e:	4481                	li	s1,0
  a0:	498d                	li	s3,3
    int pid = fork();
  a2:	6e0000ef          	jal	782 <fork>
    if (pid < 0) {
  a6:	12054163          	bltz	a0,1c8 <main+0x17c>
      for (int j = 0; j < i; j++)
        wait(0);
      exit(1);
    }

    if (pid == 0) {
  aa:	14050d63          	beqz	a0,204 <main+0x1b8>
  for (int i = 0; i < N_HIJOS; i++) {
  ae:	2485                	addiw	s1,s1,1
  b0:	ff3499e3          	bne	s1,s3,a2 <main+0x56>
  b4:	79413023          	sd	s4,1920(sp)
  b8:	77513c23          	sd	s5,1912(sp)
    }

    pids[i] = pid;
  }

  close(pfd[1]);
  bc:	fbc42503          	lw	a0,-68(s0)
  c0:	6f2000ef          	jal	7b2 <close>

  // Dar tiempo a que los hijos sean planificados y consultar antes de que terminen
  pause(5);
  c4:	4515                	li	a0,5
  c6:	754000ef          	jal	81a <pause>
  int count_mid = getprocs(info, MAX_PSINFO);
  ca:	04000593          	li	a1,64
  ce:	88840513          	addi	a0,s0,-1912
  d2:	768000ef          	jal	83a <getprocs>
  d6:	892a                	mv	s2,a0
  if (count_mid >= 0) {
  d8:	1a055563          	bgez	a0,282 <main+0x236>
    printf("\n[1. ESTADISTICAS DURANTE LA EJECUCION (getprocs)]\n");
    print_procs_table(info, count_mid);
  }

  // Esperar los reportes de los 3 hijos (los hijos quedan ZOMBIE hasta wait())
  for (int i = 0; i < N_HIJOS; i++) {
  dc:	f8840913          	addi	s2,s0,-120
  e0:	fb840993          	addi	s3,s0,-72
    return "UNKNOWN";
  e4:	84ca                	mv	s1,s2
    int n = read(pfd[0], &reps[i], sizeof(reps[i]));
  e6:	4a41                	li	s4,16
  e8:	8652                	mv	a2,s4
  ea:	85a6                	mv	a1,s1
  ec:	fb842503          	lw	a0,-72(s0)
  f0:	6b2000ef          	jal	7a2 <read>
    if (n != sizeof(reps[i])) {
  f4:	27451763          	bne	a0,s4,362 <main+0x316>
  for (int i = 0; i < N_HIJOS; i++) {
  f8:	04c1                	addi	s1,s1,16
  fa:	ff3497e3          	bne	s1,s3,e8 <main+0x9c>
      for (int j = 0; j < N_HIJOS; j++)
        wait(0);
      exit(1);
    }
  }
  close(pfd[0]);
  fe:	fb842503          	lw	a0,-72(s0)
 102:	6b0000ef          	jal	7b2 <close>

  int t_total = uptime() - t_inicio;
 106:	71c000ef          	jal	822 <uptime>
 10a:	416504bb          	subw	s1,a0,s6

  // Consultar despachos finales antes de liberar los procesos hijos con wait()
  int count_end = getprocs(info, MAX_PSINFO);
 10e:	88840a93          	addi	s5,s0,-1912
 112:	04000593          	li	a1,64
 116:	8556                	mv	a0,s5
 118:	722000ef          	jal	83a <getprocs>
 11c:	8a2a                	mv	s4,a0

  for (int i = 0; i < N_HIJOS; i++) {
    wait(0);
 11e:	4501                	li	a0,0
 120:	672000ef          	jal	792 <wait>
 124:	4501                	li	a0,0
 126:	66c000ef          	jal	792 <wait>
 12a:	4501                	li	a0,0
 12c:	666000ef          	jal	792 <wait>
  }

  printf("\n[2. RESULTADOS FINALES]\n");
 130:	00001517          	auipc	a0,0x1
 134:	e1850513          	addi	a0,a0,-488 # f48 <malloc+0x2a8>
 138:	2b1000ef          	jal	be8 <printf>
  printf("Tiempo total del experimento: %d ticks\n", t_total);
 13c:	85a6                	mv	a1,s1
 13e:	00001517          	auipc	a0,0x1
 142:	e2a50513          	addi	a0,a0,-470 # f68 <malloc+0x2c8>
 146:	2a3000ef          	jal	be8 <printf>
  printf("PID\tTICKS\tDESPACHOS_FINALES\n");
 14a:	00001517          	auipc	a0,0x1
 14e:	e4650513          	addi	a0,a0,-442 # f90 <malloc+0x2f0>
 152:	297000ef          	jal	be8 <printf>
  for (int i = 0; i < N_HIJOS; i++) {
 156:	44f1                	li	s1,28
 158:	029a04b3          	mul	s1,s4,s1
 15c:	94d6                	add	s1,s1,s5
 15e:	a4b9                	j	3ac <main+0x360>
    millones = atoi(argv[1]);
 160:	6588                	ld	a0,8(a1)
 162:	4fe000ef          	jal	660 <atoi>
 166:	892a                	mv	s2,a0
    if (millones <= 0 || millones > 2000) {
 168:	fff5071b          	addiw	a4,a0,-1
 16c:	7cf00793          	li	a5,1999
 170:	f0e7f6e3          	bgeu	a5,a4,7c <main+0x30>
 174:	79413023          	sd	s4,1920(sp)
 178:	77513c23          	sd	s5,1912(sp)
      fprintf(2, "Uso: cpuwork [iteraciones_millones (1..2000)]\n");
 17c:	00001597          	auipc	a1,0x1
 180:	c8458593          	addi	a1,a1,-892 # e00 <malloc+0x160>
 184:	4509                	li	a0,2
 186:	239000ef          	jal	bbe <fprintf>
      exit(1);
 18a:	4505                	li	a0,1
 18c:	5fe000ef          	jal	78a <exit>
 190:	79413023          	sd	s4,1920(sp)
 194:	77513c23          	sd	s5,1912(sp)
    fprintf(2, "Uso: cpuwork [iteraciones_millones (1..2000)]\n");
 198:	00001597          	auipc	a1,0x1
 19c:	c6858593          	addi	a1,a1,-920 # e00 <malloc+0x160>
 1a0:	853e                	mv	a0,a5
 1a2:	21d000ef          	jal	bbe <fprintf>
    exit(1);
 1a6:	4505                	li	a0,1
 1a8:	5e2000ef          	jal	78a <exit>
 1ac:	79413023          	sd	s4,1920(sp)
 1b0:	77513c23          	sd	s5,1912(sp)
    fprintf(2, "cpuwork: error al crear pipe\n");
 1b4:	00001597          	auipc	a1,0x1
 1b8:	c7c58593          	addi	a1,a1,-900 # e30 <malloc+0x190>
 1bc:	4509                	li	a0,2
 1be:	201000ef          	jal	bbe <fprintf>
    exit(1);
 1c2:	4505                	li	a0,1
 1c4:	5c6000ef          	jal	78a <exit>
 1c8:	79413023          	sd	s4,1920(sp)
 1cc:	77513c23          	sd	s5,1912(sp)
      fprintf(2, "cpuwork: fallo fork()\n");
 1d0:	00001597          	auipc	a1,0x1
 1d4:	cc058593          	addi	a1,a1,-832 # e90 <malloc+0x1f0>
 1d8:	4509                	li	a0,2
 1da:	1e5000ef          	jal	bbe <fprintf>
      close(pfd[0]);
 1de:	fb842503          	lw	a0,-72(s0)
 1e2:	5d0000ef          	jal	7b2 <close>
      close(pfd[1]);
 1e6:	fbc42503          	lw	a0,-68(s0)
 1ea:	5c8000ef          	jal	7b2 <close>
      for (int j = 0; j < i; j++)
 1ee:	4901                	li	s2,0
 1f0:	a029                	j	1fa <main+0x1ae>
        wait(0);
 1f2:	4501                	li	a0,0
 1f4:	59e000ef          	jal	792 <wait>
      for (int j = 0; j < i; j++)
 1f8:	2905                	addiw	s2,s2,1
 1fa:	fe994ce3          	blt	s2,s1,1f2 <main+0x1a6>
      exit(1);
 1fe:	4505                	li	a0,1
 200:	58a000ef          	jal	78a <exit>
 204:	79413023          	sd	s4,1920(sp)
 208:	77513c23          	sd	s5,1912(sp)
      close(pfd[0]);
 20c:	fb842503          	lw	a0,-72(s0)
 210:	5a2000ef          	jal	7b2 <close>
      int t0 = uptime();
 214:	60e000ef          	jal	822 <uptime>
 218:	84aa                	mv	s1,a0
      volatile uint64 acc = 0;
 21a:	84043823          	sd	zero,-1968(s0)
      uint64 total_iters = (uint64)millones * 1000000ULL;
 21e:	000f47b7          	lui	a5,0xf4
 222:	24078793          	addi	a5,a5,576 # f4240 <base+0xf2230>
 226:	02f90933          	mul	s2,s2,a5
      for (uint64 k = 0; k < total_iters; k++) {
 22a:	4701                	li	a4,0
        acc += (k ^ 0x5a5aULL) & 0xffULL;
 22c:	6619                	lui	a2,0x6
 22e:	a5a60613          	addi	a2,a2,-1446 # 5a5a <base+0x3a4a>
 232:	85043683          	ld	a3,-1968(s0)
 236:	00c747b3          	xor	a5,a4,a2
 23a:	0ff7f793          	zext.b	a5,a5
 23e:	97b6                	add	a5,a5,a3
 240:	84f43823          	sd	a5,-1968(s0)
      for (uint64 k = 0; k < total_iters; k++) {
 244:	0705                	addi	a4,a4,1
 246:	ff2766e3          	bltu	a4,s2,232 <main+0x1e6>
      rep.pid = getpid();
 24a:	5c0000ef          	jal	80a <getpid>
 24e:	84a42c23          	sw	a0,-1960(s0)
      rep.ticks = uptime() - t0;
 252:	5d0000ef          	jal	822 <uptime>
 256:	409507bb          	subw	a5,a0,s1
 25a:	84f42e23          	sw	a5,-1956(s0)
      rep.checksum = acc;
 25e:	85043783          	ld	a5,-1968(s0)
 262:	86f43023          	sd	a5,-1952(s0)
      write(pfd[1], &rep, sizeof(rep));
 266:	4641                	li	a2,16
 268:	85840593          	addi	a1,s0,-1960
 26c:	fbc42503          	lw	a0,-68(s0)
 270:	53a000ef          	jal	7aa <write>
      close(pfd[1]);
 274:	fbc42503          	lw	a0,-68(s0)
 278:	53a000ef          	jal	7b2 <close>
      exit(0);
 27c:	4501                	li	a0,0
 27e:	50c000ef          	jal	78a <exit>
    printf("\n[1. ESTADISTICAS DURANTE LA EJECUCION (getprocs)]\n");
 282:	00001517          	auipc	a0,0x1
 286:	c2650513          	addi	a0,a0,-986 # ea8 <malloc+0x208>
 28a:	15f000ef          	jal	be8 <printf>
  printf("PID\t");
 28e:	00001517          	auipc	a0,0x1
 292:	c5250513          	addi	a0,a0,-942 # ee0 <malloc+0x240>
 296:	153000ef          	jal	be8 <printf>
  print_padded("NOMBRE", 16);
 29a:	45c1                	li	a1,16
 29c:	00001517          	auipc	a0,0x1
 2a0:	c4c50513          	addi	a0,a0,-948 # ee8 <malloc+0x248>
 2a4:	d5dff0ef          	jal	0 <print_padded>
  print_padded("ESTADO", 12);
 2a8:	45b1                	li	a1,12
 2aa:	00001517          	auipc	a0,0x1
 2ae:	c4650513          	addi	a0,a0,-954 # ef0 <malloc+0x250>
 2b2:	d4fff0ef          	jal	0 <print_padded>
  printf("DESPACHOS\n");
 2b6:	00001517          	auipc	a0,0x1
 2ba:	c4250513          	addi	a0,a0,-958 # ef8 <malloc+0x258>
 2be:	12b000ef          	jal	be8 <printf>
  for (int i = 0; i < count; i++) {
 2c2:	e1205de3          	blez	s2,dc <main+0x90>
 2c6:	88c40493          	addi	s1,s0,-1908
 2ca:	47f1                	li	a5,28
 2cc:	02f90933          	mul	s2,s2,a5
 2d0:	9926                	add	s2,s2,s1
  switch (state) {
 2d2:	4a95                	li	s5,5
 2d4:	00001997          	auipc	s3,0x1
 2d8:	e4498993          	addi	s3,s3,-444 # 1118 <malloc+0x478>
 2dc:	a01d                	j	302 <main+0x2b6>
    return "USED";
 2de:	00001517          	auipc	a0,0x1
 2e2:	ad250513          	addi	a0,a0,-1326 # db0 <malloc+0x110>
    print_padded(state_name(info[i].state), 12);
 2e6:	45b1                	li	a1,12
 2e8:	d19ff0ef          	jal	0 <print_padded>
    printf("%d\n", info[i].dispatches);
 2ec:	014a2583          	lw	a1,20(s4)
 2f0:	00001517          	auipc	a0,0x1
 2f4:	c2050513          	addi	a0,a0,-992 # f10 <malloc+0x270>
 2f8:	0f1000ef          	jal	be8 <printf>
  for (int i = 0; i < count; i++) {
 2fc:	04f1                	addi	s1,s1,28
 2fe:	dd248fe3          	beq	s1,s2,dc <main+0x90>
    printf("%d\t", info[i].pid);
 302:	8a26                	mv	s4,s1
 304:	ffc4a583          	lw	a1,-4(s1)
 308:	00001517          	auipc	a0,0x1
 30c:	c0050513          	addi	a0,a0,-1024 # f08 <malloc+0x268>
 310:	0d9000ef          	jal	be8 <printf>
    print_padded(info[i].name, 16);
 314:	45c1                	li	a1,16
 316:	8526                	mv	a0,s1
 318:	ce9ff0ef          	jal	0 <print_padded>
  switch (state) {
 31c:	489c                	lw	a5,16(s1)
 31e:	02fae863          	bltu	s5,a5,34e <main+0x302>
 322:	0104e783          	lwu	a5,16(s1)
 326:	078a                	slli	a5,a5,0x2
 328:	97ce                	add	a5,a5,s3
 32a:	439c                	lw	a5,0(a5)
 32c:	97ce                	add	a5,a5,s3
 32e:	8782                	jr	a5
    return "RUNNABLE";
 330:	00001517          	auipc	a0,0x1
 334:	a9850513          	addi	a0,a0,-1384 # dc8 <malloc+0x128>
 338:	b77d                	j	2e6 <main+0x29a>
    return "RUNNING";
 33a:	00001517          	auipc	a0,0x1
 33e:	a9e50513          	addi	a0,a0,-1378 # dd8 <malloc+0x138>
 342:	b755                	j	2e6 <main+0x29a>
    return "ZOMBIE";
 344:	00001517          	auipc	a0,0x1
 348:	a9c50513          	addi	a0,a0,-1380 # de0 <malloc+0x140>
 34c:	bf69                	j	2e6 <main+0x29a>
    return "UNKNOWN";
 34e:	00001517          	auipc	a0,0x1
 352:	a9a50513          	addi	a0,a0,-1382 # de8 <malloc+0x148>
 356:	bf41                	j	2e6 <main+0x29a>
  switch (state) {
 358:	00001517          	auipc	a0,0x1
 35c:	a6050513          	addi	a0,a0,-1440 # db8 <malloc+0x118>
 360:	b759                	j	2e6 <main+0x29a>
      fprintf(2, "cpuwork: error leyendo reporte del hijo\n");
 362:	00001597          	auipc	a1,0x1
 366:	bb658593          	addi	a1,a1,-1098 # f18 <malloc+0x278>
 36a:	4509                	li	a0,2
 36c:	053000ef          	jal	bbe <fprintf>
      close(pfd[0]);
 370:	fb842503          	lw	a0,-72(s0)
 374:	43e000ef          	jal	7b2 <close>
        wait(0);
 378:	4501                	li	a0,0
 37a:	418000ef          	jal	792 <wait>
 37e:	4501                	li	a0,0
 380:	412000ef          	jal	792 <wait>
 384:	4501                	li	a0,0
 386:	40c000ef          	jal	792 <wait>
      exit(1);
 38a:	4505                	li	a0,1
 38c:	3fe000ef          	jal	78a <exit>
      return info[i].dispatches;
 390:	4f94                	lw	a3,24(a5)
    int desp = (count_end >= 0) ? find_dispatches(info, count_end, reps[i].pid) : -1;
    printf("%d\t%d\t%d\n", reps[i].pid, reps[i].ticks, desp);
 392:	00492603          	lw	a2,4(s2)
 396:	00092583          	lw	a1,0(s2)
 39a:	00001517          	auipc	a0,0x1
 39e:	c1650513          	addi	a0,a0,-1002 # fb0 <malloc+0x310>
 3a2:	047000ef          	jal	be8 <printf>
  for (int i = 0; i < N_HIJOS; i++) {
 3a6:	0941                	addi	s2,s2,16
 3a8:	03390063          	beq	s2,s3,3c8 <main+0x37c>
    int desp = (count_end >= 0) ? find_dispatches(info, count_end, reps[i].pid) : -1;
 3ac:	56fd                	li	a3,-1
 3ae:	ff4052e3          	blez	s4,392 <main+0x346>
 3b2:	00092683          	lw	a3,0(s2)
 3b6:	87d6                	mv	a5,s5
    if (info[i].pid == pid)
 3b8:	4398                	lw	a4,0(a5)
 3ba:	fcd70be3          	beq	a4,a3,390 <main+0x344>
  for (int i = 0; i < count; i++) {
 3be:	07f1                	addi	a5,a5,28
 3c0:	fe979ce3          	bne	a5,s1,3b8 <main+0x36c>
  return -1;
 3c4:	56fd                	li	a3,-1
 3c6:	b7f1                	j	392 <main+0x346>
  }
  (void)pids;

  // Pruebas de validacion de seguridad para getprocs (Entregable 4A)
  printf("\n--- VALIDACION DE PARAMETROS INVALIDOS (getprocs) ---\n");
 3c8:	00001517          	auipc	a0,0x1
 3cc:	bf850513          	addi	a0,a0,-1032 # fc0 <malloc+0x320>
 3d0:	019000ef          	jal	be8 <printf>
  int r_null = getprocs((struct procinfo *)0, MAX_PSINFO);
 3d4:	04000593          	li	a1,64
 3d8:	4501                	li	a0,0
 3da:	460000ef          	jal	83a <getprocs>
 3de:	8aaa                	mv	s5,a0
  int r_bad  = getprocs((struct procinfo *)0xFFFFFFFFFFFFFFFFULL, MAX_PSINFO);
 3e0:	04000593          	li	a1,64
 3e4:	557d                	li	a0,-1
 3e6:	454000ef          	jal	83a <getprocs>
 3ea:	8a2a                	mv	s4,a0
  int r_zero = getprocs(info, 0);
 3ec:	88840493          	addi	s1,s0,-1912
 3f0:	4581                	li	a1,0
 3f2:	8526                	mv	a0,s1
 3f4:	446000ef          	jal	83a <getprocs>
 3f8:	89aa                	mv	s3,a0
  int r_neg  = getprocs(info, -5);
 3fa:	55ed                	li	a1,-5
 3fc:	8526                	mv	a0,s1
 3fe:	43c000ef          	jal	83a <getprocs>
 402:	892a                	mv	s2,a0
  struct procinfo small_buf[1];
  int r_small = getprocs(small_buf, 1);
 404:	4585                	li	a1,1
 406:	86840513          	addi	a0,s0,-1944
 40a:	430000ef          	jal	83a <getprocs>
 40e:	84aa                	mv	s1,a0

  printf("getprocs(NULL, MAX)          -> retorno %d (%s)\n", r_null,  r_null  == -1 ? "PASS" : "FAIL");
 410:	57fd                	li	a5,-1
 412:	00001617          	auipc	a2,0x1
 416:	9e660613          	addi	a2,a2,-1562 # df8 <malloc+0x158>
 41a:	08fa8463          	beq	s5,a5,4a2 <main+0x456>
 41e:	85d6                	mv	a1,s5
 420:	00001517          	auipc	a0,0x1
 424:	bd850513          	addi	a0,a0,-1064 # ff8 <malloc+0x358>
 428:	7c0000ef          	jal	be8 <printf>
  printf("getprocs(dir invalida, MAX)  -> retorno %d (%s)\n", r_bad,   r_bad   == -1 ? "PASS" : "FAIL");
 42c:	57fd                	li	a5,-1
 42e:	00001617          	auipc	a2,0x1
 432:	9ca60613          	addi	a2,a2,-1590 # df8 <malloc+0x158>
 436:	06fa0b63          	beq	s4,a5,4ac <main+0x460>
 43a:	85d2                	mv	a1,s4
 43c:	00001517          	auipc	a0,0x1
 440:	bf450513          	addi	a0,a0,-1036 # 1030 <malloc+0x390>
 444:	7a4000ef          	jal	be8 <printf>
  printf("getprocs(buf, 0)             -> retorno %d (%s)\n", r_zero,  r_zero  == -1 ? "PASS" : "FAIL");
 448:	57fd                	li	a5,-1
 44a:	00001617          	auipc	a2,0x1
 44e:	9ae60613          	addi	a2,a2,-1618 # df8 <malloc+0x158>
 452:	06f98263          	beq	s3,a5,4b6 <main+0x46a>
 456:	85ce                	mv	a1,s3
 458:	00001517          	auipc	a0,0x1
 45c:	c1050513          	addi	a0,a0,-1008 # 1068 <malloc+0x3c8>
 460:	788000ef          	jal	be8 <printf>
  printf("getprocs(buf, -5)            -> retorno %d (%s)\n", r_neg,   r_neg   == -1 ? "PASS" : "FAIL");
 464:	57fd                	li	a5,-1
 466:	00001617          	auipc	a2,0x1
 46a:	99260613          	addi	a2,a2,-1646 # df8 <malloc+0x158>
 46e:	04f90963          	beq	s2,a5,4c0 <main+0x474>
 472:	85ca                	mv	a1,s2
 474:	00001517          	auipc	a0,0x1
 478:	c2c50513          	addi	a0,a0,-980 # 10a0 <malloc+0x400>
 47c:	76c000ef          	jal	be8 <printf>
  printf("getprocs(buf[1], 1) [insuf.] -> retorno %d (%s)\n", r_small, r_small == -1 ? "PASS" : "FAIL");
 480:	57fd                	li	a5,-1
 482:	00001617          	auipc	a2,0x1
 486:	97660613          	addi	a2,a2,-1674 # df8 <malloc+0x158>
 48a:	04f48063          	beq	s1,a5,4ca <main+0x47e>
 48e:	85a6                	mv	a1,s1
 490:	00001517          	auipc	a0,0x1
 494:	c4850513          	addi	a0,a0,-952 # 10d8 <malloc+0x438>
 498:	750000ef          	jal	be8 <printf>

  exit(0);
 49c:	4501                	li	a0,0
 49e:	2ec000ef          	jal	78a <exit>
  printf("getprocs(NULL, MAX)          -> retorno %d (%s)\n", r_null,  r_null  == -1 ? "PASS" : "FAIL");
 4a2:	00001617          	auipc	a2,0x1
 4a6:	94e60613          	addi	a2,a2,-1714 # df0 <malloc+0x150>
 4aa:	bf95                	j	41e <main+0x3d2>
  printf("getprocs(dir invalida, MAX)  -> retorno %d (%s)\n", r_bad,   r_bad   == -1 ? "PASS" : "FAIL");
 4ac:	00001617          	auipc	a2,0x1
 4b0:	94460613          	addi	a2,a2,-1724 # df0 <malloc+0x150>
 4b4:	b759                	j	43a <main+0x3ee>
  printf("getprocs(buf, 0)             -> retorno %d (%s)\n", r_zero,  r_zero  == -1 ? "PASS" : "FAIL");
 4b6:	00001617          	auipc	a2,0x1
 4ba:	93a60613          	addi	a2,a2,-1734 # df0 <malloc+0x150>
 4be:	bf61                	j	456 <main+0x40a>
  printf("getprocs(buf, -5)            -> retorno %d (%s)\n", r_neg,   r_neg   == -1 ? "PASS" : "FAIL");
 4c0:	00001617          	auipc	a2,0x1
 4c4:	93060613          	addi	a2,a2,-1744 # df0 <malloc+0x150>
 4c8:	b76d                	j	472 <main+0x426>
  printf("getprocs(buf[1], 1) [insuf.] -> retorno %d (%s)\n", r_small, r_small == -1 ? "PASS" : "FAIL");
 4ca:	00001617          	auipc	a2,0x1
 4ce:	92660613          	addi	a2,a2,-1754 # df0 <malloc+0x150>
 4d2:	bf75                	j	48e <main+0x442>

00000000000004d4 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 4d4:	1141                	addi	sp,sp,-16
 4d6:	e406                	sd	ra,8(sp)
 4d8:	e022                	sd	s0,0(sp)
 4da:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 4dc:	b71ff0ef          	jal	4c <main>
  exit(r);
 4e0:	2aa000ef          	jal	78a <exit>

00000000000004e4 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 4e4:	1141                	addi	sp,sp,-16
 4e6:	e406                	sd	ra,8(sp)
 4e8:	e022                	sd	s0,0(sp)
 4ea:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 4ec:	87aa                	mv	a5,a0
 4ee:	0585                	addi	a1,a1,1
 4f0:	0785                	addi	a5,a5,1
 4f2:	fff5c703          	lbu	a4,-1(a1)
 4f6:	fee78fa3          	sb	a4,-1(a5)
 4fa:	fb75                	bnez	a4,4ee <strcpy+0xa>
    ;
  return os;
}
 4fc:	60a2                	ld	ra,8(sp)
 4fe:	6402                	ld	s0,0(sp)
 500:	0141                	addi	sp,sp,16
 502:	8082                	ret

0000000000000504 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 504:	1141                	addi	sp,sp,-16
 506:	e406                	sd	ra,8(sp)
 508:	e022                	sd	s0,0(sp)
 50a:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 50c:	00054783          	lbu	a5,0(a0)
 510:	cb91                	beqz	a5,524 <strcmp+0x20>
 512:	0005c703          	lbu	a4,0(a1)
 516:	00f71763          	bne	a4,a5,524 <strcmp+0x20>
    p++, q++;
 51a:	0505                	addi	a0,a0,1
 51c:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 51e:	00054783          	lbu	a5,0(a0)
 522:	fbe5                	bnez	a5,512 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 524:	0005c503          	lbu	a0,0(a1)
}
 528:	40a7853b          	subw	a0,a5,a0
 52c:	60a2                	ld	ra,8(sp)
 52e:	6402                	ld	s0,0(sp)
 530:	0141                	addi	sp,sp,16
 532:	8082                	ret

0000000000000534 <strlen>:

uint
strlen(const char *s)
{
 534:	1141                	addi	sp,sp,-16
 536:	e406                	sd	ra,8(sp)
 538:	e022                	sd	s0,0(sp)
 53a:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 53c:	00054783          	lbu	a5,0(a0)
 540:	cf91                	beqz	a5,55c <strlen+0x28>
 542:	00150793          	addi	a5,a0,1
 546:	86be                	mv	a3,a5
 548:	0785                	addi	a5,a5,1
 54a:	fff7c703          	lbu	a4,-1(a5)
 54e:	ff65                	bnez	a4,546 <strlen+0x12>
 550:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 554:	60a2                	ld	ra,8(sp)
 556:	6402                	ld	s0,0(sp)
 558:	0141                	addi	sp,sp,16
 55a:	8082                	ret
  for (n = 0; s[n]; n++)
 55c:	4501                	li	a0,0
 55e:	bfdd                	j	554 <strlen+0x20>

0000000000000560 <memset>:

void *
memset(void *dst, int c, uint n)
{
 560:	1141                	addi	sp,sp,-16
 562:	e406                	sd	ra,8(sp)
 564:	e022                	sd	s0,0(sp)
 566:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 568:	ca19                	beqz	a2,57e <memset+0x1e>
 56a:	87aa                	mv	a5,a0
 56c:	1602                	slli	a2,a2,0x20
 56e:	9201                	srli	a2,a2,0x20
 570:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 574:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 578:	0785                	addi	a5,a5,1
 57a:	fee79de3          	bne	a5,a4,574 <memset+0x14>
  }
  return dst;
}
 57e:	60a2                	ld	ra,8(sp)
 580:	6402                	ld	s0,0(sp)
 582:	0141                	addi	sp,sp,16
 584:	8082                	ret

0000000000000586 <strchr>:

char *
strchr(const char *s, char c)
{
 586:	1141                	addi	sp,sp,-16
 588:	e406                	sd	ra,8(sp)
 58a:	e022                	sd	s0,0(sp)
 58c:	0800                	addi	s0,sp,16
  for (; *s; s++)
 58e:	00054783          	lbu	a5,0(a0)
 592:	cf81                	beqz	a5,5aa <strchr+0x24>
    if (*s == c)
 594:	00f58763          	beq	a1,a5,5a2 <strchr+0x1c>
  for (; *s; s++)
 598:	0505                	addi	a0,a0,1
 59a:	00054783          	lbu	a5,0(a0)
 59e:	fbfd                	bnez	a5,594 <strchr+0xe>
      return (char *)s;
  return 0;
 5a0:	4501                	li	a0,0
}
 5a2:	60a2                	ld	ra,8(sp)
 5a4:	6402                	ld	s0,0(sp)
 5a6:	0141                	addi	sp,sp,16
 5a8:	8082                	ret
  return 0;
 5aa:	4501                	li	a0,0
 5ac:	bfdd                	j	5a2 <strchr+0x1c>

00000000000005ae <gets>:

char *
gets(char *buf, int max)
{
 5ae:	711d                	addi	sp,sp,-96
 5b0:	ec86                	sd	ra,88(sp)
 5b2:	e8a2                	sd	s0,80(sp)
 5b4:	e4a6                	sd	s1,72(sp)
 5b6:	e0ca                	sd	s2,64(sp)
 5b8:	fc4e                	sd	s3,56(sp)
 5ba:	f852                	sd	s4,48(sp)
 5bc:	f456                	sd	s5,40(sp)
 5be:	f05a                	sd	s6,32(sp)
 5c0:	ec5e                	sd	s7,24(sp)
 5c2:	e862                	sd	s8,16(sp)
 5c4:	1080                	addi	s0,sp,96
 5c6:	8baa                	mv	s7,a0
 5c8:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 5ca:	892a                	mv	s2,a0
 5cc:	4481                	li	s1,0
    cc = read(0, &c, 1);
 5ce:	faf40b13          	addi	s6,s0,-81
 5d2:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 5d4:	8c26                	mv	s8,s1
 5d6:	0014899b          	addiw	s3,s1,1
 5da:	84ce                	mv	s1,s3
 5dc:	0349d463          	bge	s3,s4,604 <gets+0x56>
    cc = read(0, &c, 1);
 5e0:	8656                	mv	a2,s5
 5e2:	85da                	mv	a1,s6
 5e4:	4501                	li	a0,0
 5e6:	1bc000ef          	jal	7a2 <read>
    if (cc < 1)
 5ea:	00a05d63          	blez	a0,604 <gets+0x56>
      break;
    buf[i++] = c;
 5ee:	faf44783          	lbu	a5,-81(s0)
 5f2:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 5f6:	0905                	addi	s2,s2,1
 5f8:	ff678713          	addi	a4,a5,-10
 5fc:	c319                	beqz	a4,602 <gets+0x54>
 5fe:	17cd                	addi	a5,a5,-13
 600:	fbf1                	bnez	a5,5d4 <gets+0x26>
    buf[i++] = c;
 602:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 604:	9c5e                	add	s8,s8,s7
 606:	000c0023          	sb	zero,0(s8)
  return buf;
}
 60a:	855e                	mv	a0,s7
 60c:	60e6                	ld	ra,88(sp)
 60e:	6446                	ld	s0,80(sp)
 610:	64a6                	ld	s1,72(sp)
 612:	6906                	ld	s2,64(sp)
 614:	79e2                	ld	s3,56(sp)
 616:	7a42                	ld	s4,48(sp)
 618:	7aa2                	ld	s5,40(sp)
 61a:	7b02                	ld	s6,32(sp)
 61c:	6be2                	ld	s7,24(sp)
 61e:	6c42                	ld	s8,16(sp)
 620:	6125                	addi	sp,sp,96
 622:	8082                	ret

0000000000000624 <stat>:

int
stat(const char *n, struct stat *st)
{
 624:	1101                	addi	sp,sp,-32
 626:	ec06                	sd	ra,24(sp)
 628:	e822                	sd	s0,16(sp)
 62a:	e04a                	sd	s2,0(sp)
 62c:	1000                	addi	s0,sp,32
 62e:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 630:	4581                	li	a1,0
 632:	198000ef          	jal	7ca <open>
  if (fd < 0)
 636:	02054263          	bltz	a0,65a <stat+0x36>
 63a:	e426                	sd	s1,8(sp)
 63c:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 63e:	85ca                	mv	a1,s2
 640:	1a2000ef          	jal	7e2 <fstat>
 644:	892a                	mv	s2,a0
  close(fd);
 646:	8526                	mv	a0,s1
 648:	16a000ef          	jal	7b2 <close>
  return r;
 64c:	64a2                	ld	s1,8(sp)
}
 64e:	854a                	mv	a0,s2
 650:	60e2                	ld	ra,24(sp)
 652:	6442                	ld	s0,16(sp)
 654:	6902                	ld	s2,0(sp)
 656:	6105                	addi	sp,sp,32
 658:	8082                	ret
    return -1;
 65a:	57fd                	li	a5,-1
 65c:	893e                	mv	s2,a5
 65e:	bfc5                	j	64e <stat+0x2a>

0000000000000660 <atoi>:

int
atoi(const char *s)
{
 660:	1141                	addi	sp,sp,-16
 662:	e406                	sd	ra,8(sp)
 664:	e022                	sd	s0,0(sp)
 666:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 668:	00054683          	lbu	a3,0(a0)
 66c:	fd06879b          	addiw	a5,a3,-48
 670:	0ff7f793          	zext.b	a5,a5
 674:	4625                	li	a2,9
 676:	02f66963          	bltu	a2,a5,6a8 <atoi+0x48>
 67a:	872a                	mv	a4,a0
  n = 0;
 67c:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 67e:	0705                	addi	a4,a4,1
 680:	0025179b          	slliw	a5,a0,0x2
 684:	9fa9                	addw	a5,a5,a0
 686:	0017979b          	slliw	a5,a5,0x1
 68a:	9fb5                	addw	a5,a5,a3
 68c:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 690:	00074683          	lbu	a3,0(a4)
 694:	fd06879b          	addiw	a5,a3,-48
 698:	0ff7f793          	zext.b	a5,a5
 69c:	fef671e3          	bgeu	a2,a5,67e <atoi+0x1e>
  return n;
}
 6a0:	60a2                	ld	ra,8(sp)
 6a2:	6402                	ld	s0,0(sp)
 6a4:	0141                	addi	sp,sp,16
 6a6:	8082                	ret
  n = 0;
 6a8:	4501                	li	a0,0
 6aa:	bfdd                	j	6a0 <atoi+0x40>

00000000000006ac <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 6ac:	1141                	addi	sp,sp,-16
 6ae:	e406                	sd	ra,8(sp)
 6b0:	e022                	sd	s0,0(sp)
 6b2:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 6b4:	02b57563          	bgeu	a0,a1,6de <memmove+0x32>
    while (n-- > 0)
 6b8:	00c05f63          	blez	a2,6d6 <memmove+0x2a>
 6bc:	1602                	slli	a2,a2,0x20
 6be:	9201                	srli	a2,a2,0x20
 6c0:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 6c4:	872a                	mv	a4,a0
      *dst++ = *src++;
 6c6:	0585                	addi	a1,a1,1
 6c8:	0705                	addi	a4,a4,1
 6ca:	fff5c683          	lbu	a3,-1(a1)
 6ce:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 6d2:	fee79ae3          	bne	a5,a4,6c6 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 6d6:	60a2                	ld	ra,8(sp)
 6d8:	6402                	ld	s0,0(sp)
 6da:	0141                	addi	sp,sp,16
 6dc:	8082                	ret
    while (n-- > 0)
 6de:	fec05ce3          	blez	a2,6d6 <memmove+0x2a>
    dst += n;
 6e2:	00c50733          	add	a4,a0,a2
    src += n;
 6e6:	95b2                	add	a1,a1,a2
 6e8:	fff6079b          	addiw	a5,a2,-1
 6ec:	1782                	slli	a5,a5,0x20
 6ee:	9381                	srli	a5,a5,0x20
 6f0:	fff7c793          	not	a5,a5
 6f4:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 6f6:	15fd                	addi	a1,a1,-1
 6f8:	177d                	addi	a4,a4,-1
 6fa:	0005c683          	lbu	a3,0(a1)
 6fe:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 702:	fef71ae3          	bne	a4,a5,6f6 <memmove+0x4a>
 706:	bfc1                	j	6d6 <memmove+0x2a>

0000000000000708 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 708:	1141                	addi	sp,sp,-16
 70a:	e406                	sd	ra,8(sp)
 70c:	e022                	sd	s0,0(sp)
 70e:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 710:	c61d                	beqz	a2,73e <memcmp+0x36>
 712:	1602                	slli	a2,a2,0x20
 714:	9201                	srli	a2,a2,0x20
 716:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 71a:	00054783          	lbu	a5,0(a0)
 71e:	0005c703          	lbu	a4,0(a1)
 722:	00e79863          	bne	a5,a4,732 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 726:	0505                	addi	a0,a0,1
    p2++;
 728:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 72a:	fed518e3          	bne	a0,a3,71a <memcmp+0x12>
  }
  return 0;
 72e:	4501                	li	a0,0
 730:	a019                	j	736 <memcmp+0x2e>
      return *p1 - *p2;
 732:	40e7853b          	subw	a0,a5,a4
}
 736:	60a2                	ld	ra,8(sp)
 738:	6402                	ld	s0,0(sp)
 73a:	0141                	addi	sp,sp,16
 73c:	8082                	ret
  return 0;
 73e:	4501                	li	a0,0
 740:	bfdd                	j	736 <memcmp+0x2e>

0000000000000742 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 742:	1141                	addi	sp,sp,-16
 744:	e406                	sd	ra,8(sp)
 746:	e022                	sd	s0,0(sp)
 748:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 74a:	f63ff0ef          	jal	6ac <memmove>
}
 74e:	60a2                	ld	ra,8(sp)
 750:	6402                	ld	s0,0(sp)
 752:	0141                	addi	sp,sp,16
 754:	8082                	ret

0000000000000756 <sbrk>:

char *
sbrk(int n)
{
 756:	1141                	addi	sp,sp,-16
 758:	e406                	sd	ra,8(sp)
 75a:	e022                	sd	s0,0(sp)
 75c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 75e:	4585                	li	a1,1
 760:	0b2000ef          	jal	812 <sys_sbrk>
}
 764:	60a2                	ld	ra,8(sp)
 766:	6402                	ld	s0,0(sp)
 768:	0141                	addi	sp,sp,16
 76a:	8082                	ret

000000000000076c <sbrklazy>:

char *
sbrklazy(int n)
{
 76c:	1141                	addi	sp,sp,-16
 76e:	e406                	sd	ra,8(sp)
 770:	e022                	sd	s0,0(sp)
 772:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 774:	4589                	li	a1,2
 776:	09c000ef          	jal	812 <sys_sbrk>
}
 77a:	60a2                	ld	ra,8(sp)
 77c:	6402                	ld	s0,0(sp)
 77e:	0141                	addi	sp,sp,16
 780:	8082                	ret

0000000000000782 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 782:	4885                	li	a7,1
 ecall
 784:	00000073          	ecall
 ret
 788:	8082                	ret

000000000000078a <exit>:
.global exit
exit:
 li a7, SYS_exit
 78a:	4889                	li	a7,2
 ecall
 78c:	00000073          	ecall
 ret
 790:	8082                	ret

0000000000000792 <wait>:
.global wait
wait:
 li a7, SYS_wait
 792:	488d                	li	a7,3
 ecall
 794:	00000073          	ecall
 ret
 798:	8082                	ret

000000000000079a <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 79a:	4891                	li	a7,4
 ecall
 79c:	00000073          	ecall
 ret
 7a0:	8082                	ret

00000000000007a2 <read>:
.global read
read:
 li a7, SYS_read
 7a2:	4895                	li	a7,5
 ecall
 7a4:	00000073          	ecall
 ret
 7a8:	8082                	ret

00000000000007aa <write>:
.global write
write:
 li a7, SYS_write
 7aa:	48c1                	li	a7,16
 ecall
 7ac:	00000073          	ecall
 ret
 7b0:	8082                	ret

00000000000007b2 <close>:
.global close
close:
 li a7, SYS_close
 7b2:	48d5                	li	a7,21
 ecall
 7b4:	00000073          	ecall
 ret
 7b8:	8082                	ret

00000000000007ba <kill>:
.global kill
kill:
 li a7, SYS_kill
 7ba:	4899                	li	a7,6
 ecall
 7bc:	00000073          	ecall
 ret
 7c0:	8082                	ret

00000000000007c2 <exec>:
.global exec
exec:
 li a7, SYS_exec
 7c2:	489d                	li	a7,7
 ecall
 7c4:	00000073          	ecall
 ret
 7c8:	8082                	ret

00000000000007ca <open>:
.global open
open:
 li a7, SYS_open
 7ca:	48bd                	li	a7,15
 ecall
 7cc:	00000073          	ecall
 ret
 7d0:	8082                	ret

00000000000007d2 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 7d2:	48c5                	li	a7,17
 ecall
 7d4:	00000073          	ecall
 ret
 7d8:	8082                	ret

00000000000007da <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 7da:	48c9                	li	a7,18
 ecall
 7dc:	00000073          	ecall
 ret
 7e0:	8082                	ret

00000000000007e2 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 7e2:	48a1                	li	a7,8
 ecall
 7e4:	00000073          	ecall
 ret
 7e8:	8082                	ret

00000000000007ea <link>:
.global link
link:
 li a7, SYS_link
 7ea:	48cd                	li	a7,19
 ecall
 7ec:	00000073          	ecall
 ret
 7f0:	8082                	ret

00000000000007f2 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 7f2:	48d1                	li	a7,20
 ecall
 7f4:	00000073          	ecall
 ret
 7f8:	8082                	ret

00000000000007fa <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 7fa:	48a5                	li	a7,9
 ecall
 7fc:	00000073          	ecall
 ret
 800:	8082                	ret

0000000000000802 <dup>:
.global dup
dup:
 li a7, SYS_dup
 802:	48a9                	li	a7,10
 ecall
 804:	00000073          	ecall
 ret
 808:	8082                	ret

000000000000080a <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 80a:	48ad                	li	a7,11
 ecall
 80c:	00000073          	ecall
 ret
 810:	8082                	ret

0000000000000812 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 812:	48b1                	li	a7,12
 ecall
 814:	00000073          	ecall
 ret
 818:	8082                	ret

000000000000081a <pause>:
.global pause
pause:
 li a7, SYS_pause
 81a:	48b5                	li	a7,13
 ecall
 81c:	00000073          	ecall
 ret
 820:	8082                	ret

0000000000000822 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 822:	48b9                	li	a7,14
 ecall
 824:	00000073          	ecall
 ret
 828:	8082                	ret

000000000000082a <sync>:
.global sync
sync:
 li a7, SYS_sync
 82a:	48d9                	li	a7,22
 ecall
 82c:	00000073          	ecall
 ret
 830:	8082                	ret

0000000000000832 <getmeminfo>:
.global getmeminfo
getmeminfo:
 li a7, SYS_getmeminfo
 832:	48dd                	li	a7,23
 ecall
 834:	00000073          	ecall
 ret
 838:	8082                	ret

000000000000083a <getprocs>:
.global getprocs
getprocs:
 li a7, SYS_getprocs
 83a:	48e1                	li	a7,24
 ecall
 83c:	00000073          	ecall
 ret
 840:	8082                	ret

0000000000000842 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 842:	1101                	addi	sp,sp,-32
 844:	ec06                	sd	ra,24(sp)
 846:	e822                	sd	s0,16(sp)
 848:	1000                	addi	s0,sp,32
 84a:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 84e:	4605                	li	a2,1
 850:	fef40593          	addi	a1,s0,-17
 854:	f57ff0ef          	jal	7aa <write>
}
 858:	60e2                	ld	ra,24(sp)
 85a:	6442                	ld	s0,16(sp)
 85c:	6105                	addi	sp,sp,32
 85e:	8082                	ret

0000000000000860 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 860:	715d                	addi	sp,sp,-80
 862:	e486                	sd	ra,72(sp)
 864:	e0a2                	sd	s0,64(sp)
 866:	f84a                	sd	s2,48(sp)
 868:	f44e                	sd	s3,40(sp)
 86a:	0880                	addi	s0,sp,80
 86c:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 86e:	c6d1                	beqz	a3,8fa <printint+0x9a>
 870:	0805d563          	bgez	a1,8fa <printint+0x9a>
    neg = 1;
    x = -xx;
 874:	40b005b3          	neg	a1,a1
    neg = 1;
 878:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 87a:	fb840993          	addi	s3,s0,-72
  neg = 0;
 87e:	86ce                	mv	a3,s3
  i = 0;
 880:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 882:	00001817          	auipc	a6,0x1
 886:	8ae80813          	addi	a6,a6,-1874 # 1130 <digits>
 88a:	88ba                	mv	a7,a4
 88c:	0017051b          	addiw	a0,a4,1
 890:	872a                	mv	a4,a0
 892:	02c5f7b3          	remu	a5,a1,a2
 896:	97c2                	add	a5,a5,a6
 898:	0007c783          	lbu	a5,0(a5)
 89c:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 8a0:	87ae                	mv	a5,a1
 8a2:	02c5d5b3          	divu	a1,a1,a2
 8a6:	0685                	addi	a3,a3,1
 8a8:	fec7f1e3          	bgeu	a5,a2,88a <printint+0x2a>
  if (neg)
 8ac:	00030c63          	beqz	t1,8c4 <printint+0x64>
    buf[i++] = '-';
 8b0:	fd050793          	addi	a5,a0,-48
 8b4:	00878533          	add	a0,a5,s0
 8b8:	02d00793          	li	a5,45
 8bc:	fef50423          	sb	a5,-24(a0)
 8c0:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 8c4:	02e05563          	blez	a4,8ee <printint+0x8e>
 8c8:	fc26                	sd	s1,56(sp)
 8ca:	377d                	addiw	a4,a4,-1
 8cc:	00e984b3          	add	s1,s3,a4
 8d0:	19fd                	addi	s3,s3,-1
 8d2:	99ba                	add	s3,s3,a4
 8d4:	1702                	slli	a4,a4,0x20
 8d6:	9301                	srli	a4,a4,0x20
 8d8:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 8dc:	0004c583          	lbu	a1,0(s1)
 8e0:	854a                	mv	a0,s2
 8e2:	f61ff0ef          	jal	842 <putc>
  while (--i >= 0)
 8e6:	14fd                	addi	s1,s1,-1
 8e8:	ff349ae3          	bne	s1,s3,8dc <printint+0x7c>
 8ec:	74e2                	ld	s1,56(sp)
}
 8ee:	60a6                	ld	ra,72(sp)
 8f0:	6406                	ld	s0,64(sp)
 8f2:	7942                	ld	s2,48(sp)
 8f4:	79a2                	ld	s3,40(sp)
 8f6:	6161                	addi	sp,sp,80
 8f8:	8082                	ret
  neg = 0;
 8fa:	4301                	li	t1,0
 8fc:	bfbd                	j	87a <printint+0x1a>

00000000000008fe <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 8fe:	711d                	addi	sp,sp,-96
 900:	ec86                	sd	ra,88(sp)
 902:	e8a2                	sd	s0,80(sp)
 904:	e4a6                	sd	s1,72(sp)
 906:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 908:	0005c483          	lbu	s1,0(a1)
 90c:	22048363          	beqz	s1,b32 <vprintf+0x234>
 910:	e0ca                	sd	s2,64(sp)
 912:	fc4e                	sd	s3,56(sp)
 914:	f852                	sd	s4,48(sp)
 916:	f456                	sd	s5,40(sp)
 918:	f05a                	sd	s6,32(sp)
 91a:	ec5e                	sd	s7,24(sp)
 91c:	e862                	sd	s8,16(sp)
 91e:	8b2a                	mv	s6,a0
 920:	8a2e                	mv	s4,a1
 922:	8bb2                	mv	s7,a2
  state = 0;
 924:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 926:	4901                	li	s2,0
 928:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 92a:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 92e:	06400c13          	li	s8,100
 932:	a00d                	j	954 <vprintf+0x56>
        putc(fd, c0);
 934:	85a6                	mv	a1,s1
 936:	855a                	mv	a0,s6
 938:	f0bff0ef          	jal	842 <putc>
 93c:	a019                	j	942 <vprintf+0x44>
    } else if (state == '%') {
 93e:	03598363          	beq	s3,s5,964 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 942:	0019079b          	addiw	a5,s2,1
 946:	893e                	mv	s2,a5
 948:	873e                	mv	a4,a5
 94a:	97d2                	add	a5,a5,s4
 94c:	0007c483          	lbu	s1,0(a5)
 950:	1c048a63          	beqz	s1,b24 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 954:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 958:	fe0993e3          	bnez	s3,93e <vprintf+0x40>
      if (c0 == '%') {
 95c:	fd579ce3          	bne	a5,s5,934 <vprintf+0x36>
        state = '%';
 960:	89be                	mv	s3,a5
 962:	b7c5                	j	942 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 964:	00ea06b3          	add	a3,s4,a4
 968:	0016c603          	lbu	a2,1(a3)
      if (c1)
 96c:	1c060863          	beqz	a2,b3c <vprintf+0x23e>
      if (c0 == 'd') {
 970:	03878763          	beq	a5,s8,99e <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 974:	f9478693          	addi	a3,a5,-108
 978:	0016b693          	seqz	a3,a3
 97c:	f9c60593          	addi	a1,a2,-100
 980:	e99d                	bnez	a1,9b6 <vprintf+0xb8>
 982:	ca95                	beqz	a3,9b6 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 984:	008b8493          	addi	s1,s7,8
 988:	4685                	li	a3,1
 98a:	4629                	li	a2,10
 98c:	000bb583          	ld	a1,0(s7)
 990:	855a                	mv	a0,s6
 992:	ecfff0ef          	jal	860 <printint>
        i += 1;
 996:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 998:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 99a:	4981                	li	s3,0
 99c:	b75d                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 99e:	008b8493          	addi	s1,s7,8
 9a2:	4685                	li	a3,1
 9a4:	4629                	li	a2,10
 9a6:	000ba583          	lw	a1,0(s7)
 9aa:	855a                	mv	a0,s6
 9ac:	eb5ff0ef          	jal	860 <printint>
 9b0:	8ba6                	mv	s7,s1
      state = 0;
 9b2:	4981                	li	s3,0
 9b4:	b779                	j	942 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 9b6:	9752                	add	a4,a4,s4
 9b8:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 9bc:	f9460713          	addi	a4,a2,-108
 9c0:	00173713          	seqz	a4,a4
 9c4:	8f75                	and	a4,a4,a3
 9c6:	f9c58513          	addi	a0,a1,-100
 9ca:	18051363          	bnez	a0,b50 <vprintf+0x252>
 9ce:	18070163          	beqz	a4,b50 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 9d2:	008b8493          	addi	s1,s7,8
 9d6:	4685                	li	a3,1
 9d8:	4629                	li	a2,10
 9da:	000bb583          	ld	a1,0(s7)
 9de:	855a                	mv	a0,s6
 9e0:	e81ff0ef          	jal	860 <printint>
        i += 2;
 9e4:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 9e6:	8ba6                	mv	s7,s1
      state = 0;
 9e8:	4981                	li	s3,0
        i += 2;
 9ea:	bfa1                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 9ec:	008b8493          	addi	s1,s7,8
 9f0:	4681                	li	a3,0
 9f2:	4629                	li	a2,10
 9f4:	000be583          	lwu	a1,0(s7)
 9f8:	855a                	mv	a0,s6
 9fa:	e67ff0ef          	jal	860 <printint>
 9fe:	8ba6                	mv	s7,s1
      state = 0;
 a00:	4981                	li	s3,0
 a02:	b781                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 a04:	008b8493          	addi	s1,s7,8
 a08:	4681                	li	a3,0
 a0a:	4629                	li	a2,10
 a0c:	000bb583          	ld	a1,0(s7)
 a10:	855a                	mv	a0,s6
 a12:	e4fff0ef          	jal	860 <printint>
        i += 1;
 a16:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 a18:	8ba6                	mv	s7,s1
      state = 0;
 a1a:	4981                	li	s3,0
 a1c:	b71d                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 a1e:	008b8493          	addi	s1,s7,8
 a22:	4681                	li	a3,0
 a24:	4629                	li	a2,10
 a26:	000bb583          	ld	a1,0(s7)
 a2a:	855a                	mv	a0,s6
 a2c:	e35ff0ef          	jal	860 <printint>
        i += 2;
 a30:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 a32:	8ba6                	mv	s7,s1
      state = 0;
 a34:	4981                	li	s3,0
        i += 2;
 a36:	b731                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 a38:	008b8493          	addi	s1,s7,8
 a3c:	4681                	li	a3,0
 a3e:	4641                	li	a2,16
 a40:	000be583          	lwu	a1,0(s7)
 a44:	855a                	mv	a0,s6
 a46:	e1bff0ef          	jal	860 <printint>
 a4a:	8ba6                	mv	s7,s1
      state = 0;
 a4c:	4981                	li	s3,0
 a4e:	bdd5                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 a50:	008b8493          	addi	s1,s7,8
 a54:	4681                	li	a3,0
 a56:	4641                	li	a2,16
 a58:	000bb583          	ld	a1,0(s7)
 a5c:	855a                	mv	a0,s6
 a5e:	e03ff0ef          	jal	860 <printint>
        i += 1;
 a62:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 a64:	8ba6                	mv	s7,s1
      state = 0;
 a66:	4981                	li	s3,0
 a68:	bde9                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 a6a:	008b8493          	addi	s1,s7,8
 a6e:	4681                	li	a3,0
 a70:	4641                	li	a2,16
 a72:	000bb583          	ld	a1,0(s7)
 a76:	855a                	mv	a0,s6
 a78:	de9ff0ef          	jal	860 <printint>
        i += 2;
 a7c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 a7e:	8ba6                	mv	s7,s1
      state = 0;
 a80:	4981                	li	s3,0
        i += 2;
 a82:	b5c1                	j	942 <vprintf+0x44>
 a84:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 a86:	008b8793          	addi	a5,s7,8
 a8a:	8cbe                	mv	s9,a5
 a8c:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 a90:	03000593          	li	a1,48
 a94:	855a                	mv	a0,s6
 a96:	dadff0ef          	jal	842 <putc>
  putc(fd, 'x');
 a9a:	07800593          	li	a1,120
 a9e:	855a                	mv	a0,s6
 aa0:	da3ff0ef          	jal	842 <putc>
 aa4:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 aa6:	00000b97          	auipc	s7,0x0
 aaa:	68ab8b93          	addi	s7,s7,1674 # 1130 <digits>
 aae:	03c9d793          	srli	a5,s3,0x3c
 ab2:	97de                	add	a5,a5,s7
 ab4:	0007c583          	lbu	a1,0(a5)
 ab8:	855a                	mv	a0,s6
 aba:	d89ff0ef          	jal	842 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 abe:	0992                	slli	s3,s3,0x4
 ac0:	34fd                	addiw	s1,s1,-1
 ac2:	f4f5                	bnez	s1,aae <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 ac4:	8be6                	mv	s7,s9
      state = 0;
 ac6:	4981                	li	s3,0
 ac8:	6ca2                	ld	s9,8(sp)
 aca:	bda5                	j	942 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 acc:	008b8493          	addi	s1,s7,8
 ad0:	000bc583          	lbu	a1,0(s7)
 ad4:	855a                	mv	a0,s6
 ad6:	d6dff0ef          	jal	842 <putc>
 ada:	8ba6                	mv	s7,s1
      state = 0;
 adc:	4981                	li	s3,0
 ade:	b595                	j	942 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 ae0:	008b8993          	addi	s3,s7,8
 ae4:	000bb483          	ld	s1,0(s7)
 ae8:	cc91                	beqz	s1,b04 <vprintf+0x206>
        for (; *s; s++)
 aea:	0004c583          	lbu	a1,0(s1)
 aee:	c985                	beqz	a1,b1e <vprintf+0x220>
          putc(fd, *s);
 af0:	855a                	mv	a0,s6
 af2:	d51ff0ef          	jal	842 <putc>
        for (; *s; s++)
 af6:	0485                	addi	s1,s1,1
 af8:	0004c583          	lbu	a1,0(s1)
 afc:	f9f5                	bnez	a1,af0 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 afe:	8bce                	mv	s7,s3
      state = 0;
 b00:	4981                	li	s3,0
 b02:	b581                	j	942 <vprintf+0x44>
          s = "(null)";
 b04:	00000497          	auipc	s1,0x0
 b08:	60c48493          	addi	s1,s1,1548 # 1110 <malloc+0x470>
        for (; *s; s++)
 b0c:	02800593          	li	a1,40
 b10:	b7c5                	j	af0 <vprintf+0x1f2>
        putc(fd, '%');
 b12:	85be                	mv	a1,a5
 b14:	855a                	mv	a0,s6
 b16:	d2dff0ef          	jal	842 <putc>
      state = 0;
 b1a:	4981                	li	s3,0
 b1c:	b51d                	j	942 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 b1e:	8bce                	mv	s7,s3
      state = 0;
 b20:	4981                	li	s3,0
 b22:	b505                	j	942 <vprintf+0x44>
 b24:	6906                	ld	s2,64(sp)
 b26:	79e2                	ld	s3,56(sp)
 b28:	7a42                	ld	s4,48(sp)
 b2a:	7aa2                	ld	s5,40(sp)
 b2c:	7b02                	ld	s6,32(sp)
 b2e:	6be2                	ld	s7,24(sp)
 b30:	6c42                	ld	s8,16(sp)
    }
  }
}
 b32:	60e6                	ld	ra,88(sp)
 b34:	6446                	ld	s0,80(sp)
 b36:	64a6                	ld	s1,72(sp)
 b38:	6125                	addi	sp,sp,96
 b3a:	8082                	ret
      if (c0 == 'd') {
 b3c:	06400713          	li	a4,100
 b40:	e4e78fe3          	beq	a5,a4,99e <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 b44:	f9478693          	addi	a3,a5,-108
 b48:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 b4c:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 b4e:	4701                	li	a4,0
      } else if (c0 == 'u') {
 b50:	07500513          	li	a0,117
 b54:	e8a78ce3          	beq	a5,a0,9ec <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 b58:	f8b60513          	addi	a0,a2,-117
 b5c:	e119                	bnez	a0,b62 <vprintf+0x264>
 b5e:	ea0693e3          	bnez	a3,a04 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 b62:	f8b58513          	addi	a0,a1,-117
 b66:	e119                	bnez	a0,b6c <vprintf+0x26e>
 b68:	ea071be3          	bnez	a4,a1e <vprintf+0x120>
      } else if (c0 == 'x') {
 b6c:	07800513          	li	a0,120
 b70:	eca784e3          	beq	a5,a0,a38 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 b74:	f8860613          	addi	a2,a2,-120
 b78:	e219                	bnez	a2,b7e <vprintf+0x280>
 b7a:	ec069be3          	bnez	a3,a50 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 b7e:	f8858593          	addi	a1,a1,-120
 b82:	e199                	bnez	a1,b88 <vprintf+0x28a>
 b84:	ee0713e3          	bnez	a4,a6a <vprintf+0x16c>
      } else if (c0 == 'p') {
 b88:	07000713          	li	a4,112
 b8c:	eee78ce3          	beq	a5,a4,a84 <vprintf+0x186>
      } else if (c0 == 'c') {
 b90:	06300713          	li	a4,99
 b94:	f2e78ce3          	beq	a5,a4,acc <vprintf+0x1ce>
      } else if (c0 == 's') {
 b98:	07300713          	li	a4,115
 b9c:	f4e782e3          	beq	a5,a4,ae0 <vprintf+0x1e2>
      } else if (c0 == '%') {
 ba0:	02500713          	li	a4,37
 ba4:	f6e787e3          	beq	a5,a4,b12 <vprintf+0x214>
        putc(fd, '%');
 ba8:	02500593          	li	a1,37
 bac:	855a                	mv	a0,s6
 bae:	c95ff0ef          	jal	842 <putc>
        putc(fd, c0);
 bb2:	85a6                	mv	a1,s1
 bb4:	855a                	mv	a0,s6
 bb6:	c8dff0ef          	jal	842 <putc>
      state = 0;
 bba:	4981                	li	s3,0
 bbc:	b359                	j	942 <vprintf+0x44>

0000000000000bbe <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 bbe:	715d                	addi	sp,sp,-80
 bc0:	ec06                	sd	ra,24(sp)
 bc2:	e822                	sd	s0,16(sp)
 bc4:	1000                	addi	s0,sp,32
 bc6:	e010                	sd	a2,0(s0)
 bc8:	e414                	sd	a3,8(s0)
 bca:	e818                	sd	a4,16(s0)
 bcc:	ec1c                	sd	a5,24(s0)
 bce:	03043023          	sd	a6,32(s0)
 bd2:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 bd6:	8622                	mv	a2,s0
 bd8:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 bdc:	d23ff0ef          	jal	8fe <vprintf>
}
 be0:	60e2                	ld	ra,24(sp)
 be2:	6442                	ld	s0,16(sp)
 be4:	6161                	addi	sp,sp,80
 be6:	8082                	ret

0000000000000be8 <printf>:

void
printf(const char *fmt, ...)
{
 be8:	711d                	addi	sp,sp,-96
 bea:	ec06                	sd	ra,24(sp)
 bec:	e822                	sd	s0,16(sp)
 bee:	1000                	addi	s0,sp,32
 bf0:	e40c                	sd	a1,8(s0)
 bf2:	e810                	sd	a2,16(s0)
 bf4:	ec14                	sd	a3,24(s0)
 bf6:	f018                	sd	a4,32(s0)
 bf8:	f41c                	sd	a5,40(s0)
 bfa:	03043823          	sd	a6,48(s0)
 bfe:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 c02:	00840613          	addi	a2,s0,8
 c06:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 c0a:	85aa                	mv	a1,a0
 c0c:	4505                	li	a0,1
 c0e:	cf1ff0ef          	jal	8fe <vprintf>
}
 c12:	60e2                	ld	ra,24(sp)
 c14:	6442                	ld	s0,16(sp)
 c16:	6125                	addi	sp,sp,96
 c18:	8082                	ret

0000000000000c1a <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 c1a:	1141                	addi	sp,sp,-16
 c1c:	e406                	sd	ra,8(sp)
 c1e:	e022                	sd	s0,0(sp)
 c20:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 c22:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 c26:	00001797          	auipc	a5,0x1
 c2a:	3da7b783          	ld	a5,986(a5) # 2000 <freep>
 c2e:	a039                	j	c3c <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 c30:	6398                	ld	a4,0(a5)
 c32:	00e7e463          	bltu	a5,a4,c3a <free+0x20>
 c36:	00e6ea63          	bltu	a3,a4,c4a <free+0x30>
{
 c3a:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 c3c:	fed7fae3          	bgeu	a5,a3,c30 <free+0x16>
 c40:	6398                	ld	a4,0(a5)
 c42:	00e6e463          	bltu	a3,a4,c4a <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 c46:	fee7eae3          	bltu	a5,a4,c3a <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 c4a:	ff852583          	lw	a1,-8(a0)
 c4e:	6390                	ld	a2,0(a5)
 c50:	02059813          	slli	a6,a1,0x20
 c54:	01c85713          	srli	a4,a6,0x1c
 c58:	9736                	add	a4,a4,a3
 c5a:	02e60563          	beq	a2,a4,c84 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 c5e:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 c62:	4790                	lw	a2,8(a5)
 c64:	02061593          	slli	a1,a2,0x20
 c68:	01c5d713          	srli	a4,a1,0x1c
 c6c:	973e                	add	a4,a4,a5
 c6e:	02e68263          	beq	a3,a4,c92 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 c72:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 c74:	00001717          	auipc	a4,0x1
 c78:	38f73623          	sd	a5,908(a4) # 2000 <freep>
}
 c7c:	60a2                	ld	ra,8(sp)
 c7e:	6402                	ld	s0,0(sp)
 c80:	0141                	addi	sp,sp,16
 c82:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 c84:	4618                	lw	a4,8(a2)
 c86:	9f2d                	addw	a4,a4,a1
 c88:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 c8c:	6398                	ld	a4,0(a5)
 c8e:	6310                	ld	a2,0(a4)
 c90:	b7f9                	j	c5e <free+0x44>
    p->s.size += bp->s.size;
 c92:	ff852703          	lw	a4,-8(a0)
 c96:	9f31                	addw	a4,a4,a2
 c98:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 c9a:	ff053683          	ld	a3,-16(a0)
 c9e:	bfd1                	j	c72 <free+0x58>

0000000000000ca0 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 ca0:	7139                	addi	sp,sp,-64
 ca2:	fc06                	sd	ra,56(sp)
 ca4:	f822                	sd	s0,48(sp)
 ca6:	f04a                	sd	s2,32(sp)
 ca8:	ec4e                	sd	s3,24(sp)
 caa:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 cac:	02051993          	slli	s3,a0,0x20
 cb0:	0209d993          	srli	s3,s3,0x20
 cb4:	09bd                	addi	s3,s3,15
 cb6:	0049d993          	srli	s3,s3,0x4
 cba:	2985                	addiw	s3,s3,1
 cbc:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 cbe:	00001517          	auipc	a0,0x1
 cc2:	34253503          	ld	a0,834(a0) # 2000 <freep>
 cc6:	c905                	beqz	a0,cf6 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 cc8:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 cca:	4798                	lw	a4,8(a5)
 ccc:	09377663          	bgeu	a4,s3,d58 <malloc+0xb8>
 cd0:	f426                	sd	s1,40(sp)
 cd2:	e852                	sd	s4,16(sp)
 cd4:	e456                	sd	s5,8(sp)
 cd6:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 cd8:	8a4e                	mv	s4,s3
 cda:	6705                	lui	a4,0x1
 cdc:	00e9f363          	bgeu	s3,a4,ce2 <malloc+0x42>
 ce0:	6a05                	lui	s4,0x1
 ce2:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 ce6:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 cea:	00001497          	auipc	s1,0x1
 cee:	31648493          	addi	s1,s1,790 # 2000 <freep>
  if (p == SBRK_ERROR)
 cf2:	5afd                	li	s5,-1
 cf4:	a83d                	j	d32 <malloc+0x92>
 cf6:	f426                	sd	s1,40(sp)
 cf8:	e852                	sd	s4,16(sp)
 cfa:	e456                	sd	s5,8(sp)
 cfc:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 cfe:	00001797          	auipc	a5,0x1
 d02:	31278793          	addi	a5,a5,786 # 2010 <base>
 d06:	00001717          	auipc	a4,0x1
 d0a:	2ef73d23          	sd	a5,762(a4) # 2000 <freep>
 d0e:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 d10:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 d14:	b7d1                	j	cd8 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 d16:	6398                	ld	a4,0(a5)
 d18:	e118                	sd	a4,0(a0)
 d1a:	a899                	j	d70 <malloc+0xd0>
  hp->s.size = nu;
 d1c:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 d20:	0541                	addi	a0,a0,16
 d22:	ef9ff0ef          	jal	c1a <free>
  return freep;
 d26:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 d28:	c125                	beqz	a0,d88 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 d2a:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 d2c:	4798                	lw	a4,8(a5)
 d2e:	03277163          	bgeu	a4,s2,d50 <malloc+0xb0>
    if (p == freep)
 d32:	6098                	ld	a4,0(s1)
 d34:	853e                	mv	a0,a5
 d36:	fef71ae3          	bne	a4,a5,d2a <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 d3a:	8552                	mv	a0,s4
 d3c:	a1bff0ef          	jal	756 <sbrk>
  if (p == SBRK_ERROR)
 d40:	fd551ee3          	bne	a0,s5,d1c <malloc+0x7c>
        return 0;
 d44:	4501                	li	a0,0
 d46:	74a2                	ld	s1,40(sp)
 d48:	6a42                	ld	s4,16(sp)
 d4a:	6aa2                	ld	s5,8(sp)
 d4c:	6b02                	ld	s6,0(sp)
 d4e:	a03d                	j	d7c <malloc+0xdc>
 d50:	74a2                	ld	s1,40(sp)
 d52:	6a42                	ld	s4,16(sp)
 d54:	6aa2                	ld	s5,8(sp)
 d56:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 d58:	fae90fe3          	beq	s2,a4,d16 <malloc+0x76>
        p->s.size -= nunits;
 d5c:	4137073b          	subw	a4,a4,s3
 d60:	c798                	sw	a4,8(a5)
        p += p->s.size;
 d62:	02071693          	slli	a3,a4,0x20
 d66:	01c6d713          	srli	a4,a3,0x1c
 d6a:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 d6c:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 d70:	00001717          	auipc	a4,0x1
 d74:	28a73823          	sd	a0,656(a4) # 2000 <freep>
      return (void *)(p + 1);
 d78:	01078513          	addi	a0,a5,16
  }
}
 d7c:	70e2                	ld	ra,56(sp)
 d7e:	7442                	ld	s0,48(sp)
 d80:	7902                	ld	s2,32(sp)
 d82:	69e2                	ld	s3,24(sp)
 d84:	6121                	addi	sp,sp,64
 d86:	8082                	ret
 d88:	74a2                	ld	s1,40(sp)
 d8a:	6a42                	ld	s4,16(sp)
 d8c:	6aa2                	ld	s5,8(sp)
 d8e:	6b02                	ld	s6,0(sp)
 d90:	b7f5                	j	d7c <malloc+0xdc>
