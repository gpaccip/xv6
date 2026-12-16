
user/_psinfo:     formato del fichero elf64-littleriscv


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
  12:	218000ef          	jal	22a <strlen>
  16:	84aa                	mv	s1,a0
  printf("%s", s);
  18:	85ce                	mv	a1,s3
  1a:	00001517          	auipc	a0,0x1
  1e:	a7650513          	addi	a0,a0,-1418 # a90 <malloc+0xfa>
  22:	0bd000ef          	jal	8de <printf>
  for (int i = len; i < width; i++)
  26:	0124dc63          	bge	s1,s2,3e <print_padded+0x3e>
    printf(" ");
  2a:	00001997          	auipc	s3,0x1
  2e:	a6e98993          	addi	s3,s3,-1426 # a98 <malloc+0x102>
  32:	854e                	mv	a0,s3
  34:	0ab000ef          	jal	8de <printf>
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

int
main(int argc, char *argv[])
{
  4c:	8b010113          	addi	sp,sp,-1872
  50:	74113423          	sd	ra,1864(sp)
  54:	74813023          	sd	s0,1856(sp)
  58:	75010413          	addi	s0,sp,1872
  struct procinfo info[MAX_PSINFO];
  int count;

  if (argc > 1) {
  5c:	4785                	li	a5,1
  5e:	02a7da63          	bge	a5,a0,92 <main+0x46>
  62:	72913c23          	sd	s1,1848(sp)
  66:	73213823          	sd	s2,1840(sp)
  6a:	73313423          	sd	s3,1832(sp)
  6e:	73413023          	sd	s4,1824(sp)
  72:	71513c23          	sd	s5,1816(sp)
  76:	71613823          	sd	s6,1808(sp)
  7a:	71713423          	sd	s7,1800(sp)
    fprintf(2, "Uso: psinfo\n");
  7e:	00001597          	auipc	a1,0x1
  82:	a6258593          	addi	a1,a1,-1438 # ae0 <malloc+0x14a>
  86:	4509                	li	a0,2
  88:	02d000ef          	jal	8b4 <fprintf>
    exit(1);
  8c:	4505                	li	a0,1
  8e:	3f2000ef          	jal	480 <exit>
  92:	73213823          	sd	s2,1840(sp)
  }

  count = getprocs(info, MAX_PSINFO);
  96:	04000593          	li	a1,64
  9a:	8b040513          	addi	a0,s0,-1872
  9e:	492000ef          	jal	530 <getprocs>
  a2:	892a                	mv	s2,a0
  if (count < 0) {
  a4:	06054b63          	bltz	a0,11a <main+0xce>
  a8:	72913c23          	sd	s1,1848(sp)
  ac:	73313423          	sd	s3,1832(sp)
  b0:	73413023          	sd	s4,1824(sp)
  b4:	71513c23          	sd	s5,1816(sp)
  b8:	71613823          	sd	s6,1808(sp)
  bc:	71713423          	sd	s7,1800(sp)
    fprintf(2, "psinfo: error al obtener la tabla de procesos\n");
    exit(1);
  }

  printf("PID\t");
  c0:	00001517          	auipc	a0,0x1
  c4:	a6050513          	addi	a0,a0,-1440 # b20 <malloc+0x18a>
  c8:	017000ef          	jal	8de <printf>
  print_padded("NOMBRE", 16);
  cc:	45c1                	li	a1,16
  ce:	00001517          	auipc	a0,0x1
  d2:	a5a50513          	addi	a0,a0,-1446 # b28 <malloc+0x192>
  d6:	f2bff0ef          	jal	0 <print_padded>
  print_padded("ESTADO", 12);
  da:	45b1                	li	a1,12
  dc:	00001517          	auipc	a0,0x1
  e0:	a5450513          	addi	a0,a0,-1452 # b30 <malloc+0x19a>
  e4:	f1dff0ef          	jal	0 <print_padded>
  printf("DESPACHOS\n");
  e8:	00001517          	auipc	a0,0x1
  ec:	a5050513          	addi	a0,a0,-1456 # b38 <malloc+0x1a2>
  f0:	7ee000ef          	jal	8de <printf>

  for (int i = 0; i < count; i++) {
  f4:	0d205863          	blez	s2,1c4 <main+0x178>
  f8:	8b440493          	addi	s1,s0,-1868
  fc:	47f1                	li	a5,28
  fe:	02f90933          	mul	s2,s2,a5
 102:	9926                	add	s2,s2,s1
    printf("%d\t", info[i].pid);
 104:	00001b97          	auipc	s7,0x1
 108:	a44b8b93          	addi	s7,s7,-1468 # b48 <malloc+0x1b2>
    print_padded(info[i].name, 16);
 10c:	4b41                	li	s6,16
  switch (state) {
 10e:	4a95                	li	s5,5
 110:	00001997          	auipc	s3,0x1
 114:	a5098993          	addi	s3,s3,-1456 # b60 <malloc+0x1ca>
 118:	a889                	j	16a <main+0x11e>
 11a:	72913c23          	sd	s1,1848(sp)
 11e:	73313423          	sd	s3,1832(sp)
 122:	73413023          	sd	s4,1824(sp)
 126:	71513c23          	sd	s5,1816(sp)
 12a:	71613823          	sd	s6,1808(sp)
 12e:	71713423          	sd	s7,1800(sp)
    fprintf(2, "psinfo: error al obtener la tabla de procesos\n");
 132:	00001597          	auipc	a1,0x1
 136:	9be58593          	addi	a1,a1,-1602 # af0 <malloc+0x15a>
 13a:	4509                	li	a0,2
 13c:	778000ef          	jal	8b4 <fprintf>
    exit(1);
 140:	4505                	li	a0,1
 142:	33e000ef          	jal	480 <exit>
    return "USED";
 146:	00001517          	auipc	a0,0x1
 14a:	95a50513          	addi	a0,a0,-1702 # aa0 <malloc+0x10a>
    print_padded(state_name(info[i].state), 12);
 14e:	45b1                	li	a1,12
 150:	eb1ff0ef          	jal	0 <print_padded>
    printf("%d\n", info[i].dispatches);
 154:	014a2583          	lw	a1,20(s4)
 158:	00001517          	auipc	a0,0x1
 15c:	9f850513          	addi	a0,a0,-1544 # b50 <malloc+0x1ba>
 160:	77e000ef          	jal	8de <printf>
  for (int i = 0; i < count; i++) {
 164:	04f1                	addi	s1,s1,28
 166:	05248f63          	beq	s1,s2,1c4 <main+0x178>
    printf("%d\t", info[i].pid);
 16a:	8a26                	mv	s4,s1
 16c:	ffc4a583          	lw	a1,-4(s1)
 170:	855e                	mv	a0,s7
 172:	76c000ef          	jal	8de <printf>
    print_padded(info[i].name, 16);
 176:	85da                	mv	a1,s6
 178:	8526                	mv	a0,s1
 17a:	e87ff0ef          	jal	0 <print_padded>
  switch (state) {
 17e:	489c                	lw	a5,16(s1)
 180:	02fae863          	bltu	s5,a5,1b0 <main+0x164>
 184:	0104e783          	lwu	a5,16(s1)
 188:	078a                	slli	a5,a5,0x2
 18a:	97ce                	add	a5,a5,s3
 18c:	439c                	lw	a5,0(a5)
 18e:	97ce                	add	a5,a5,s3
 190:	8782                	jr	a5
    return "RUNNABLE";
 192:	00001517          	auipc	a0,0x1
 196:	92650513          	addi	a0,a0,-1754 # ab8 <malloc+0x122>
 19a:	bf55                	j	14e <main+0x102>
    return "RUNNING";
 19c:	00001517          	auipc	a0,0x1
 1a0:	92c50513          	addi	a0,a0,-1748 # ac8 <malloc+0x132>
 1a4:	b76d                	j	14e <main+0x102>
    return "ZOMBIE";
 1a6:	00001517          	auipc	a0,0x1
 1aa:	92a50513          	addi	a0,a0,-1750 # ad0 <malloc+0x13a>
 1ae:	b745                	j	14e <main+0x102>
    return "UNKNOWN";
 1b0:	00001517          	auipc	a0,0x1
 1b4:	92850513          	addi	a0,a0,-1752 # ad8 <malloc+0x142>
 1b8:	bf59                	j	14e <main+0x102>
  switch (state) {
 1ba:	00001517          	auipc	a0,0x1
 1be:	8ee50513          	addi	a0,a0,-1810 # aa8 <malloc+0x112>
 1c2:	b771                	j	14e <main+0x102>
  }

  exit(0);
 1c4:	4501                	li	a0,0
 1c6:	2ba000ef          	jal	480 <exit>

00000000000001ca <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 1ca:	1141                	addi	sp,sp,-16
 1cc:	e406                	sd	ra,8(sp)
 1ce:	e022                	sd	s0,0(sp)
 1d0:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 1d2:	e7bff0ef          	jal	4c <main>
  exit(r);
 1d6:	2aa000ef          	jal	480 <exit>

00000000000001da <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 1da:	1141                	addi	sp,sp,-16
 1dc:	e406                	sd	ra,8(sp)
 1de:	e022                	sd	s0,0(sp)
 1e0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 1e2:	87aa                	mv	a5,a0
 1e4:	0585                	addi	a1,a1,1
 1e6:	0785                	addi	a5,a5,1
 1e8:	fff5c703          	lbu	a4,-1(a1)
 1ec:	fee78fa3          	sb	a4,-1(a5)
 1f0:	fb75                	bnez	a4,1e4 <strcpy+0xa>
    ;
  return os;
}
 1f2:	60a2                	ld	ra,8(sp)
 1f4:	6402                	ld	s0,0(sp)
 1f6:	0141                	addi	sp,sp,16
 1f8:	8082                	ret

00000000000001fa <strcmp>:

int
strcmp(const char *p, const char *q)
{
 1fa:	1141                	addi	sp,sp,-16
 1fc:	e406                	sd	ra,8(sp)
 1fe:	e022                	sd	s0,0(sp)
 200:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 202:	00054783          	lbu	a5,0(a0)
 206:	cb91                	beqz	a5,21a <strcmp+0x20>
 208:	0005c703          	lbu	a4,0(a1)
 20c:	00f71763          	bne	a4,a5,21a <strcmp+0x20>
    p++, q++;
 210:	0505                	addi	a0,a0,1
 212:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 214:	00054783          	lbu	a5,0(a0)
 218:	fbe5                	bnez	a5,208 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 21a:	0005c503          	lbu	a0,0(a1)
}
 21e:	40a7853b          	subw	a0,a5,a0
 222:	60a2                	ld	ra,8(sp)
 224:	6402                	ld	s0,0(sp)
 226:	0141                	addi	sp,sp,16
 228:	8082                	ret

000000000000022a <strlen>:

uint
strlen(const char *s)
{
 22a:	1141                	addi	sp,sp,-16
 22c:	e406                	sd	ra,8(sp)
 22e:	e022                	sd	s0,0(sp)
 230:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 232:	00054783          	lbu	a5,0(a0)
 236:	cf91                	beqz	a5,252 <strlen+0x28>
 238:	00150793          	addi	a5,a0,1
 23c:	86be                	mv	a3,a5
 23e:	0785                	addi	a5,a5,1
 240:	fff7c703          	lbu	a4,-1(a5)
 244:	ff65                	bnez	a4,23c <strlen+0x12>
 246:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 24a:	60a2                	ld	ra,8(sp)
 24c:	6402                	ld	s0,0(sp)
 24e:	0141                	addi	sp,sp,16
 250:	8082                	ret
  for (n = 0; s[n]; n++)
 252:	4501                	li	a0,0
 254:	bfdd                	j	24a <strlen+0x20>

0000000000000256 <memset>:

void *
memset(void *dst, int c, uint n)
{
 256:	1141                	addi	sp,sp,-16
 258:	e406                	sd	ra,8(sp)
 25a:	e022                	sd	s0,0(sp)
 25c:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 25e:	ca19                	beqz	a2,274 <memset+0x1e>
 260:	87aa                	mv	a5,a0
 262:	1602                	slli	a2,a2,0x20
 264:	9201                	srli	a2,a2,0x20
 266:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 26a:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 26e:	0785                	addi	a5,a5,1
 270:	fee79de3          	bne	a5,a4,26a <memset+0x14>
  }
  return dst;
}
 274:	60a2                	ld	ra,8(sp)
 276:	6402                	ld	s0,0(sp)
 278:	0141                	addi	sp,sp,16
 27a:	8082                	ret

000000000000027c <strchr>:

char *
strchr(const char *s, char c)
{
 27c:	1141                	addi	sp,sp,-16
 27e:	e406                	sd	ra,8(sp)
 280:	e022                	sd	s0,0(sp)
 282:	0800                	addi	s0,sp,16
  for (; *s; s++)
 284:	00054783          	lbu	a5,0(a0)
 288:	cf81                	beqz	a5,2a0 <strchr+0x24>
    if (*s == c)
 28a:	00f58763          	beq	a1,a5,298 <strchr+0x1c>
  for (; *s; s++)
 28e:	0505                	addi	a0,a0,1
 290:	00054783          	lbu	a5,0(a0)
 294:	fbfd                	bnez	a5,28a <strchr+0xe>
      return (char *)s;
  return 0;
 296:	4501                	li	a0,0
}
 298:	60a2                	ld	ra,8(sp)
 29a:	6402                	ld	s0,0(sp)
 29c:	0141                	addi	sp,sp,16
 29e:	8082                	ret
  return 0;
 2a0:	4501                	li	a0,0
 2a2:	bfdd                	j	298 <strchr+0x1c>

00000000000002a4 <gets>:

char *
gets(char *buf, int max)
{
 2a4:	711d                	addi	sp,sp,-96
 2a6:	ec86                	sd	ra,88(sp)
 2a8:	e8a2                	sd	s0,80(sp)
 2aa:	e4a6                	sd	s1,72(sp)
 2ac:	e0ca                	sd	s2,64(sp)
 2ae:	fc4e                	sd	s3,56(sp)
 2b0:	f852                	sd	s4,48(sp)
 2b2:	f456                	sd	s5,40(sp)
 2b4:	f05a                	sd	s6,32(sp)
 2b6:	ec5e                	sd	s7,24(sp)
 2b8:	e862                	sd	s8,16(sp)
 2ba:	1080                	addi	s0,sp,96
 2bc:	8baa                	mv	s7,a0
 2be:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 2c0:	892a                	mv	s2,a0
 2c2:	4481                	li	s1,0
    cc = read(0, &c, 1);
 2c4:	faf40b13          	addi	s6,s0,-81
 2c8:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 2ca:	8c26                	mv	s8,s1
 2cc:	0014899b          	addiw	s3,s1,1
 2d0:	84ce                	mv	s1,s3
 2d2:	0349d463          	bge	s3,s4,2fa <gets+0x56>
    cc = read(0, &c, 1);
 2d6:	8656                	mv	a2,s5
 2d8:	85da                	mv	a1,s6
 2da:	4501                	li	a0,0
 2dc:	1bc000ef          	jal	498 <read>
    if (cc < 1)
 2e0:	00a05d63          	blez	a0,2fa <gets+0x56>
      break;
    buf[i++] = c;
 2e4:	faf44783          	lbu	a5,-81(s0)
 2e8:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 2ec:	0905                	addi	s2,s2,1
 2ee:	ff678713          	addi	a4,a5,-10
 2f2:	c319                	beqz	a4,2f8 <gets+0x54>
 2f4:	17cd                	addi	a5,a5,-13
 2f6:	fbf1                	bnez	a5,2ca <gets+0x26>
    buf[i++] = c;
 2f8:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 2fa:	9c5e                	add	s8,s8,s7
 2fc:	000c0023          	sb	zero,0(s8)
  return buf;
}
 300:	855e                	mv	a0,s7
 302:	60e6                	ld	ra,88(sp)
 304:	6446                	ld	s0,80(sp)
 306:	64a6                	ld	s1,72(sp)
 308:	6906                	ld	s2,64(sp)
 30a:	79e2                	ld	s3,56(sp)
 30c:	7a42                	ld	s4,48(sp)
 30e:	7aa2                	ld	s5,40(sp)
 310:	7b02                	ld	s6,32(sp)
 312:	6be2                	ld	s7,24(sp)
 314:	6c42                	ld	s8,16(sp)
 316:	6125                	addi	sp,sp,96
 318:	8082                	ret

000000000000031a <stat>:

int
stat(const char *n, struct stat *st)
{
 31a:	1101                	addi	sp,sp,-32
 31c:	ec06                	sd	ra,24(sp)
 31e:	e822                	sd	s0,16(sp)
 320:	e04a                	sd	s2,0(sp)
 322:	1000                	addi	s0,sp,32
 324:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 326:	4581                	li	a1,0
 328:	198000ef          	jal	4c0 <open>
  if (fd < 0)
 32c:	02054263          	bltz	a0,350 <stat+0x36>
 330:	e426                	sd	s1,8(sp)
 332:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 334:	85ca                	mv	a1,s2
 336:	1a2000ef          	jal	4d8 <fstat>
 33a:	892a                	mv	s2,a0
  close(fd);
 33c:	8526                	mv	a0,s1
 33e:	16a000ef          	jal	4a8 <close>
  return r;
 342:	64a2                	ld	s1,8(sp)
}
 344:	854a                	mv	a0,s2
 346:	60e2                	ld	ra,24(sp)
 348:	6442                	ld	s0,16(sp)
 34a:	6902                	ld	s2,0(sp)
 34c:	6105                	addi	sp,sp,32
 34e:	8082                	ret
    return -1;
 350:	57fd                	li	a5,-1
 352:	893e                	mv	s2,a5
 354:	bfc5                	j	344 <stat+0x2a>

0000000000000356 <atoi>:

int
atoi(const char *s)
{
 356:	1141                	addi	sp,sp,-16
 358:	e406                	sd	ra,8(sp)
 35a:	e022                	sd	s0,0(sp)
 35c:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 35e:	00054683          	lbu	a3,0(a0)
 362:	fd06879b          	addiw	a5,a3,-48
 366:	0ff7f793          	zext.b	a5,a5
 36a:	4625                	li	a2,9
 36c:	02f66963          	bltu	a2,a5,39e <atoi+0x48>
 370:	872a                	mv	a4,a0
  n = 0;
 372:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 374:	0705                	addi	a4,a4,1
 376:	0025179b          	slliw	a5,a0,0x2
 37a:	9fa9                	addw	a5,a5,a0
 37c:	0017979b          	slliw	a5,a5,0x1
 380:	9fb5                	addw	a5,a5,a3
 382:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 386:	00074683          	lbu	a3,0(a4)
 38a:	fd06879b          	addiw	a5,a3,-48
 38e:	0ff7f793          	zext.b	a5,a5
 392:	fef671e3          	bgeu	a2,a5,374 <atoi+0x1e>
  return n;
}
 396:	60a2                	ld	ra,8(sp)
 398:	6402                	ld	s0,0(sp)
 39a:	0141                	addi	sp,sp,16
 39c:	8082                	ret
  n = 0;
 39e:	4501                	li	a0,0
 3a0:	bfdd                	j	396 <atoi+0x40>

00000000000003a2 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 3a2:	1141                	addi	sp,sp,-16
 3a4:	e406                	sd	ra,8(sp)
 3a6:	e022                	sd	s0,0(sp)
 3a8:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 3aa:	02b57563          	bgeu	a0,a1,3d4 <memmove+0x32>
    while (n-- > 0)
 3ae:	00c05f63          	blez	a2,3cc <memmove+0x2a>
 3b2:	1602                	slli	a2,a2,0x20
 3b4:	9201                	srli	a2,a2,0x20
 3b6:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 3ba:	872a                	mv	a4,a0
      *dst++ = *src++;
 3bc:	0585                	addi	a1,a1,1
 3be:	0705                	addi	a4,a4,1
 3c0:	fff5c683          	lbu	a3,-1(a1)
 3c4:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 3c8:	fee79ae3          	bne	a5,a4,3bc <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 3cc:	60a2                	ld	ra,8(sp)
 3ce:	6402                	ld	s0,0(sp)
 3d0:	0141                	addi	sp,sp,16
 3d2:	8082                	ret
    while (n-- > 0)
 3d4:	fec05ce3          	blez	a2,3cc <memmove+0x2a>
    dst += n;
 3d8:	00c50733          	add	a4,a0,a2
    src += n;
 3dc:	95b2                	add	a1,a1,a2
 3de:	fff6079b          	addiw	a5,a2,-1
 3e2:	1782                	slli	a5,a5,0x20
 3e4:	9381                	srli	a5,a5,0x20
 3e6:	fff7c793          	not	a5,a5
 3ea:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 3ec:	15fd                	addi	a1,a1,-1
 3ee:	177d                	addi	a4,a4,-1
 3f0:	0005c683          	lbu	a3,0(a1)
 3f4:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 3f8:	fef71ae3          	bne	a4,a5,3ec <memmove+0x4a>
 3fc:	bfc1                	j	3cc <memmove+0x2a>

00000000000003fe <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 3fe:	1141                	addi	sp,sp,-16
 400:	e406                	sd	ra,8(sp)
 402:	e022                	sd	s0,0(sp)
 404:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 406:	c61d                	beqz	a2,434 <memcmp+0x36>
 408:	1602                	slli	a2,a2,0x20
 40a:	9201                	srli	a2,a2,0x20
 40c:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 410:	00054783          	lbu	a5,0(a0)
 414:	0005c703          	lbu	a4,0(a1)
 418:	00e79863          	bne	a5,a4,428 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 41c:	0505                	addi	a0,a0,1
    p2++;
 41e:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 420:	fed518e3          	bne	a0,a3,410 <memcmp+0x12>
  }
  return 0;
 424:	4501                	li	a0,0
 426:	a019                	j	42c <memcmp+0x2e>
      return *p1 - *p2;
 428:	40e7853b          	subw	a0,a5,a4
}
 42c:	60a2                	ld	ra,8(sp)
 42e:	6402                	ld	s0,0(sp)
 430:	0141                	addi	sp,sp,16
 432:	8082                	ret
  return 0;
 434:	4501                	li	a0,0
 436:	bfdd                	j	42c <memcmp+0x2e>

0000000000000438 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 438:	1141                	addi	sp,sp,-16
 43a:	e406                	sd	ra,8(sp)
 43c:	e022                	sd	s0,0(sp)
 43e:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 440:	f63ff0ef          	jal	3a2 <memmove>
}
 444:	60a2                	ld	ra,8(sp)
 446:	6402                	ld	s0,0(sp)
 448:	0141                	addi	sp,sp,16
 44a:	8082                	ret

000000000000044c <sbrk>:

char *
sbrk(int n)
{
 44c:	1141                	addi	sp,sp,-16
 44e:	e406                	sd	ra,8(sp)
 450:	e022                	sd	s0,0(sp)
 452:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 454:	4585                	li	a1,1
 456:	0b2000ef          	jal	508 <sys_sbrk>
}
 45a:	60a2                	ld	ra,8(sp)
 45c:	6402                	ld	s0,0(sp)
 45e:	0141                	addi	sp,sp,16
 460:	8082                	ret

0000000000000462 <sbrklazy>:

char *
sbrklazy(int n)
{
 462:	1141                	addi	sp,sp,-16
 464:	e406                	sd	ra,8(sp)
 466:	e022                	sd	s0,0(sp)
 468:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 46a:	4589                	li	a1,2
 46c:	09c000ef          	jal	508 <sys_sbrk>
}
 470:	60a2                	ld	ra,8(sp)
 472:	6402                	ld	s0,0(sp)
 474:	0141                	addi	sp,sp,16
 476:	8082                	ret

0000000000000478 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 478:	4885                	li	a7,1
 ecall
 47a:	00000073          	ecall
 ret
 47e:	8082                	ret

0000000000000480 <exit>:
.global exit
exit:
 li a7, SYS_exit
 480:	4889                	li	a7,2
 ecall
 482:	00000073          	ecall
 ret
 486:	8082                	ret

0000000000000488 <wait>:
.global wait
wait:
 li a7, SYS_wait
 488:	488d                	li	a7,3
 ecall
 48a:	00000073          	ecall
 ret
 48e:	8082                	ret

0000000000000490 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 490:	4891                	li	a7,4
 ecall
 492:	00000073          	ecall
 ret
 496:	8082                	ret

0000000000000498 <read>:
.global read
read:
 li a7, SYS_read
 498:	4895                	li	a7,5
 ecall
 49a:	00000073          	ecall
 ret
 49e:	8082                	ret

00000000000004a0 <write>:
.global write
write:
 li a7, SYS_write
 4a0:	48c1                	li	a7,16
 ecall
 4a2:	00000073          	ecall
 ret
 4a6:	8082                	ret

00000000000004a8 <close>:
.global close
close:
 li a7, SYS_close
 4a8:	48d5                	li	a7,21
 ecall
 4aa:	00000073          	ecall
 ret
 4ae:	8082                	ret

00000000000004b0 <kill>:
.global kill
kill:
 li a7, SYS_kill
 4b0:	4899                	li	a7,6
 ecall
 4b2:	00000073          	ecall
 ret
 4b6:	8082                	ret

00000000000004b8 <exec>:
.global exec
exec:
 li a7, SYS_exec
 4b8:	489d                	li	a7,7
 ecall
 4ba:	00000073          	ecall
 ret
 4be:	8082                	ret

00000000000004c0 <open>:
.global open
open:
 li a7, SYS_open
 4c0:	48bd                	li	a7,15
 ecall
 4c2:	00000073          	ecall
 ret
 4c6:	8082                	ret

00000000000004c8 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 4c8:	48c5                	li	a7,17
 ecall
 4ca:	00000073          	ecall
 ret
 4ce:	8082                	ret

00000000000004d0 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 4d0:	48c9                	li	a7,18
 ecall
 4d2:	00000073          	ecall
 ret
 4d6:	8082                	ret

00000000000004d8 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 4d8:	48a1                	li	a7,8
 ecall
 4da:	00000073          	ecall
 ret
 4de:	8082                	ret

00000000000004e0 <link>:
.global link
link:
 li a7, SYS_link
 4e0:	48cd                	li	a7,19
 ecall
 4e2:	00000073          	ecall
 ret
 4e6:	8082                	ret

00000000000004e8 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 4e8:	48d1                	li	a7,20
 ecall
 4ea:	00000073          	ecall
 ret
 4ee:	8082                	ret

00000000000004f0 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 4f0:	48a5                	li	a7,9
 ecall
 4f2:	00000073          	ecall
 ret
 4f6:	8082                	ret

00000000000004f8 <dup>:
.global dup
dup:
 li a7, SYS_dup
 4f8:	48a9                	li	a7,10
 ecall
 4fa:	00000073          	ecall
 ret
 4fe:	8082                	ret

0000000000000500 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 500:	48ad                	li	a7,11
 ecall
 502:	00000073          	ecall
 ret
 506:	8082                	ret

0000000000000508 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 508:	48b1                	li	a7,12
 ecall
 50a:	00000073          	ecall
 ret
 50e:	8082                	ret

0000000000000510 <pause>:
.global pause
pause:
 li a7, SYS_pause
 510:	48b5                	li	a7,13
 ecall
 512:	00000073          	ecall
 ret
 516:	8082                	ret

0000000000000518 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 518:	48b9                	li	a7,14
 ecall
 51a:	00000073          	ecall
 ret
 51e:	8082                	ret

0000000000000520 <sync>:
.global sync
sync:
 li a7, SYS_sync
 520:	48d9                	li	a7,22
 ecall
 522:	00000073          	ecall
 ret
 526:	8082                	ret

0000000000000528 <getmeminfo>:
.global getmeminfo
getmeminfo:
 li a7, SYS_getmeminfo
 528:	48dd                	li	a7,23
 ecall
 52a:	00000073          	ecall
 ret
 52e:	8082                	ret

0000000000000530 <getprocs>:
.global getprocs
getprocs:
 li a7, SYS_getprocs
 530:	48e1                	li	a7,24
 ecall
 532:	00000073          	ecall
 ret
 536:	8082                	ret

0000000000000538 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 538:	1101                	addi	sp,sp,-32
 53a:	ec06                	sd	ra,24(sp)
 53c:	e822                	sd	s0,16(sp)
 53e:	1000                	addi	s0,sp,32
 540:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 544:	4605                	li	a2,1
 546:	fef40593          	addi	a1,s0,-17
 54a:	f57ff0ef          	jal	4a0 <write>
}
 54e:	60e2                	ld	ra,24(sp)
 550:	6442                	ld	s0,16(sp)
 552:	6105                	addi	sp,sp,32
 554:	8082                	ret

0000000000000556 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 556:	715d                	addi	sp,sp,-80
 558:	e486                	sd	ra,72(sp)
 55a:	e0a2                	sd	s0,64(sp)
 55c:	f84a                	sd	s2,48(sp)
 55e:	f44e                	sd	s3,40(sp)
 560:	0880                	addi	s0,sp,80
 562:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 564:	c6d1                	beqz	a3,5f0 <printint+0x9a>
 566:	0805d563          	bgez	a1,5f0 <printint+0x9a>
    neg = 1;
    x = -xx;
 56a:	40b005b3          	neg	a1,a1
    neg = 1;
 56e:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 570:	fb840993          	addi	s3,s0,-72
  neg = 0;
 574:	86ce                	mv	a3,s3
  i = 0;
 576:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 578:	00000817          	auipc	a6,0x0
 57c:	60080813          	addi	a6,a6,1536 # b78 <digits>
 580:	88ba                	mv	a7,a4
 582:	0017051b          	addiw	a0,a4,1
 586:	872a                	mv	a4,a0
 588:	02c5f7b3          	remu	a5,a1,a2
 58c:	97c2                	add	a5,a5,a6
 58e:	0007c783          	lbu	a5,0(a5)
 592:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 596:	87ae                	mv	a5,a1
 598:	02c5d5b3          	divu	a1,a1,a2
 59c:	0685                	addi	a3,a3,1
 59e:	fec7f1e3          	bgeu	a5,a2,580 <printint+0x2a>
  if (neg)
 5a2:	00030c63          	beqz	t1,5ba <printint+0x64>
    buf[i++] = '-';
 5a6:	fd050793          	addi	a5,a0,-48
 5aa:	00878533          	add	a0,a5,s0
 5ae:	02d00793          	li	a5,45
 5b2:	fef50423          	sb	a5,-24(a0)
 5b6:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 5ba:	02e05563          	blez	a4,5e4 <printint+0x8e>
 5be:	fc26                	sd	s1,56(sp)
 5c0:	377d                	addiw	a4,a4,-1
 5c2:	00e984b3          	add	s1,s3,a4
 5c6:	19fd                	addi	s3,s3,-1
 5c8:	99ba                	add	s3,s3,a4
 5ca:	1702                	slli	a4,a4,0x20
 5cc:	9301                	srli	a4,a4,0x20
 5ce:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 5d2:	0004c583          	lbu	a1,0(s1)
 5d6:	854a                	mv	a0,s2
 5d8:	f61ff0ef          	jal	538 <putc>
  while (--i >= 0)
 5dc:	14fd                	addi	s1,s1,-1
 5de:	ff349ae3          	bne	s1,s3,5d2 <printint+0x7c>
 5e2:	74e2                	ld	s1,56(sp)
}
 5e4:	60a6                	ld	ra,72(sp)
 5e6:	6406                	ld	s0,64(sp)
 5e8:	7942                	ld	s2,48(sp)
 5ea:	79a2                	ld	s3,40(sp)
 5ec:	6161                	addi	sp,sp,80
 5ee:	8082                	ret
  neg = 0;
 5f0:	4301                	li	t1,0
 5f2:	bfbd                	j	570 <printint+0x1a>

00000000000005f4 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 5f4:	711d                	addi	sp,sp,-96
 5f6:	ec86                	sd	ra,88(sp)
 5f8:	e8a2                	sd	s0,80(sp)
 5fa:	e4a6                	sd	s1,72(sp)
 5fc:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 5fe:	0005c483          	lbu	s1,0(a1)
 602:	22048363          	beqz	s1,828 <vprintf+0x234>
 606:	e0ca                	sd	s2,64(sp)
 608:	fc4e                	sd	s3,56(sp)
 60a:	f852                	sd	s4,48(sp)
 60c:	f456                	sd	s5,40(sp)
 60e:	f05a                	sd	s6,32(sp)
 610:	ec5e                	sd	s7,24(sp)
 612:	e862                	sd	s8,16(sp)
 614:	8b2a                	mv	s6,a0
 616:	8a2e                	mv	s4,a1
 618:	8bb2                	mv	s7,a2
  state = 0;
 61a:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 61c:	4901                	li	s2,0
 61e:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 620:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 624:	06400c13          	li	s8,100
 628:	a00d                	j	64a <vprintf+0x56>
        putc(fd, c0);
 62a:	85a6                	mv	a1,s1
 62c:	855a                	mv	a0,s6
 62e:	f0bff0ef          	jal	538 <putc>
 632:	a019                	j	638 <vprintf+0x44>
    } else if (state == '%') {
 634:	03598363          	beq	s3,s5,65a <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 638:	0019079b          	addiw	a5,s2,1
 63c:	893e                	mv	s2,a5
 63e:	873e                	mv	a4,a5
 640:	97d2                	add	a5,a5,s4
 642:	0007c483          	lbu	s1,0(a5)
 646:	1c048a63          	beqz	s1,81a <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 64a:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 64e:	fe0993e3          	bnez	s3,634 <vprintf+0x40>
      if (c0 == '%') {
 652:	fd579ce3          	bne	a5,s5,62a <vprintf+0x36>
        state = '%';
 656:	89be                	mv	s3,a5
 658:	b7c5                	j	638 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 65a:	00ea06b3          	add	a3,s4,a4
 65e:	0016c603          	lbu	a2,1(a3)
      if (c1)
 662:	1c060863          	beqz	a2,832 <vprintf+0x23e>
      if (c0 == 'd') {
 666:	03878763          	beq	a5,s8,694 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 66a:	f9478693          	addi	a3,a5,-108
 66e:	0016b693          	seqz	a3,a3
 672:	f9c60593          	addi	a1,a2,-100
 676:	e99d                	bnez	a1,6ac <vprintf+0xb8>
 678:	ca95                	beqz	a3,6ac <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 67a:	008b8493          	addi	s1,s7,8
 67e:	4685                	li	a3,1
 680:	4629                	li	a2,10
 682:	000bb583          	ld	a1,0(s7)
 686:	855a                	mv	a0,s6
 688:	ecfff0ef          	jal	556 <printint>
        i += 1;
 68c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 68e:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 690:	4981                	li	s3,0
 692:	b75d                	j	638 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 694:	008b8493          	addi	s1,s7,8
 698:	4685                	li	a3,1
 69a:	4629                	li	a2,10
 69c:	000ba583          	lw	a1,0(s7)
 6a0:	855a                	mv	a0,s6
 6a2:	eb5ff0ef          	jal	556 <printint>
 6a6:	8ba6                	mv	s7,s1
      state = 0;
 6a8:	4981                	li	s3,0
 6aa:	b779                	j	638 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 6ac:	9752                	add	a4,a4,s4
 6ae:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 6b2:	f9460713          	addi	a4,a2,-108
 6b6:	00173713          	seqz	a4,a4
 6ba:	8f75                	and	a4,a4,a3
 6bc:	f9c58513          	addi	a0,a1,-100
 6c0:	18051363          	bnez	a0,846 <vprintf+0x252>
 6c4:	18070163          	beqz	a4,846 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6c8:	008b8493          	addi	s1,s7,8
 6cc:	4685                	li	a3,1
 6ce:	4629                	li	a2,10
 6d0:	000bb583          	ld	a1,0(s7)
 6d4:	855a                	mv	a0,s6
 6d6:	e81ff0ef          	jal	556 <printint>
        i += 2;
 6da:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 6dc:	8ba6                	mv	s7,s1
      state = 0;
 6de:	4981                	li	s3,0
        i += 2;
 6e0:	bfa1                	j	638 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 6e2:	008b8493          	addi	s1,s7,8
 6e6:	4681                	li	a3,0
 6e8:	4629                	li	a2,10
 6ea:	000be583          	lwu	a1,0(s7)
 6ee:	855a                	mv	a0,s6
 6f0:	e67ff0ef          	jal	556 <printint>
 6f4:	8ba6                	mv	s7,s1
      state = 0;
 6f6:	4981                	li	s3,0
 6f8:	b781                	j	638 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 6fa:	008b8493          	addi	s1,s7,8
 6fe:	4681                	li	a3,0
 700:	4629                	li	a2,10
 702:	000bb583          	ld	a1,0(s7)
 706:	855a                	mv	a0,s6
 708:	e4fff0ef          	jal	556 <printint>
        i += 1;
 70c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 70e:	8ba6                	mv	s7,s1
      state = 0;
 710:	4981                	li	s3,0
 712:	b71d                	j	638 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 714:	008b8493          	addi	s1,s7,8
 718:	4681                	li	a3,0
 71a:	4629                	li	a2,10
 71c:	000bb583          	ld	a1,0(s7)
 720:	855a                	mv	a0,s6
 722:	e35ff0ef          	jal	556 <printint>
        i += 2;
 726:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 728:	8ba6                	mv	s7,s1
      state = 0;
 72a:	4981                	li	s3,0
        i += 2;
 72c:	b731                	j	638 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 72e:	008b8493          	addi	s1,s7,8
 732:	4681                	li	a3,0
 734:	4641                	li	a2,16
 736:	000be583          	lwu	a1,0(s7)
 73a:	855a                	mv	a0,s6
 73c:	e1bff0ef          	jal	556 <printint>
 740:	8ba6                	mv	s7,s1
      state = 0;
 742:	4981                	li	s3,0
 744:	bdd5                	j	638 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 746:	008b8493          	addi	s1,s7,8
 74a:	4681                	li	a3,0
 74c:	4641                	li	a2,16
 74e:	000bb583          	ld	a1,0(s7)
 752:	855a                	mv	a0,s6
 754:	e03ff0ef          	jal	556 <printint>
        i += 1;
 758:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 75a:	8ba6                	mv	s7,s1
      state = 0;
 75c:	4981                	li	s3,0
 75e:	bde9                	j	638 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 760:	008b8493          	addi	s1,s7,8
 764:	4681                	li	a3,0
 766:	4641                	li	a2,16
 768:	000bb583          	ld	a1,0(s7)
 76c:	855a                	mv	a0,s6
 76e:	de9ff0ef          	jal	556 <printint>
        i += 2;
 772:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 774:	8ba6                	mv	s7,s1
      state = 0;
 776:	4981                	li	s3,0
        i += 2;
 778:	b5c1                	j	638 <vprintf+0x44>
 77a:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 77c:	008b8793          	addi	a5,s7,8
 780:	8cbe                	mv	s9,a5
 782:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 786:	03000593          	li	a1,48
 78a:	855a                	mv	a0,s6
 78c:	dadff0ef          	jal	538 <putc>
  putc(fd, 'x');
 790:	07800593          	li	a1,120
 794:	855a                	mv	a0,s6
 796:	da3ff0ef          	jal	538 <putc>
 79a:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 79c:	00000b97          	auipc	s7,0x0
 7a0:	3dcb8b93          	addi	s7,s7,988 # b78 <digits>
 7a4:	03c9d793          	srli	a5,s3,0x3c
 7a8:	97de                	add	a5,a5,s7
 7aa:	0007c583          	lbu	a1,0(a5)
 7ae:	855a                	mv	a0,s6
 7b0:	d89ff0ef          	jal	538 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 7b4:	0992                	slli	s3,s3,0x4
 7b6:	34fd                	addiw	s1,s1,-1
 7b8:	f4f5                	bnez	s1,7a4 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 7ba:	8be6                	mv	s7,s9
      state = 0;
 7bc:	4981                	li	s3,0
 7be:	6ca2                	ld	s9,8(sp)
 7c0:	bda5                	j	638 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 7c2:	008b8493          	addi	s1,s7,8
 7c6:	000bc583          	lbu	a1,0(s7)
 7ca:	855a                	mv	a0,s6
 7cc:	d6dff0ef          	jal	538 <putc>
 7d0:	8ba6                	mv	s7,s1
      state = 0;
 7d2:	4981                	li	s3,0
 7d4:	b595                	j	638 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 7d6:	008b8993          	addi	s3,s7,8
 7da:	000bb483          	ld	s1,0(s7)
 7de:	cc91                	beqz	s1,7fa <vprintf+0x206>
        for (; *s; s++)
 7e0:	0004c583          	lbu	a1,0(s1)
 7e4:	c985                	beqz	a1,814 <vprintf+0x220>
          putc(fd, *s);
 7e6:	855a                	mv	a0,s6
 7e8:	d51ff0ef          	jal	538 <putc>
        for (; *s; s++)
 7ec:	0485                	addi	s1,s1,1
 7ee:	0004c583          	lbu	a1,0(s1)
 7f2:	f9f5                	bnez	a1,7e6 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 7f4:	8bce                	mv	s7,s3
      state = 0;
 7f6:	4981                	li	s3,0
 7f8:	b581                	j	638 <vprintf+0x44>
          s = "(null)";
 7fa:	00000497          	auipc	s1,0x0
 7fe:	35e48493          	addi	s1,s1,862 # b58 <malloc+0x1c2>
        for (; *s; s++)
 802:	02800593          	li	a1,40
 806:	b7c5                	j	7e6 <vprintf+0x1f2>
        putc(fd, '%');
 808:	85be                	mv	a1,a5
 80a:	855a                	mv	a0,s6
 80c:	d2dff0ef          	jal	538 <putc>
      state = 0;
 810:	4981                	li	s3,0
 812:	b51d                	j	638 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 814:	8bce                	mv	s7,s3
      state = 0;
 816:	4981                	li	s3,0
 818:	b505                	j	638 <vprintf+0x44>
 81a:	6906                	ld	s2,64(sp)
 81c:	79e2                	ld	s3,56(sp)
 81e:	7a42                	ld	s4,48(sp)
 820:	7aa2                	ld	s5,40(sp)
 822:	7b02                	ld	s6,32(sp)
 824:	6be2                	ld	s7,24(sp)
 826:	6c42                	ld	s8,16(sp)
    }
  }
}
 828:	60e6                	ld	ra,88(sp)
 82a:	6446                	ld	s0,80(sp)
 82c:	64a6                	ld	s1,72(sp)
 82e:	6125                	addi	sp,sp,96
 830:	8082                	ret
      if (c0 == 'd') {
 832:	06400713          	li	a4,100
 836:	e4e78fe3          	beq	a5,a4,694 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 83a:	f9478693          	addi	a3,a5,-108
 83e:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 842:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 844:	4701                	li	a4,0
      } else if (c0 == 'u') {
 846:	07500513          	li	a0,117
 84a:	e8a78ce3          	beq	a5,a0,6e2 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 84e:	f8b60513          	addi	a0,a2,-117
 852:	e119                	bnez	a0,858 <vprintf+0x264>
 854:	ea0693e3          	bnez	a3,6fa <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 858:	f8b58513          	addi	a0,a1,-117
 85c:	e119                	bnez	a0,862 <vprintf+0x26e>
 85e:	ea071be3          	bnez	a4,714 <vprintf+0x120>
      } else if (c0 == 'x') {
 862:	07800513          	li	a0,120
 866:	eca784e3          	beq	a5,a0,72e <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 86a:	f8860613          	addi	a2,a2,-120
 86e:	e219                	bnez	a2,874 <vprintf+0x280>
 870:	ec069be3          	bnez	a3,746 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 874:	f8858593          	addi	a1,a1,-120
 878:	e199                	bnez	a1,87e <vprintf+0x28a>
 87a:	ee0713e3          	bnez	a4,760 <vprintf+0x16c>
      } else if (c0 == 'p') {
 87e:	07000713          	li	a4,112
 882:	eee78ce3          	beq	a5,a4,77a <vprintf+0x186>
      } else if (c0 == 'c') {
 886:	06300713          	li	a4,99
 88a:	f2e78ce3          	beq	a5,a4,7c2 <vprintf+0x1ce>
      } else if (c0 == 's') {
 88e:	07300713          	li	a4,115
 892:	f4e782e3          	beq	a5,a4,7d6 <vprintf+0x1e2>
      } else if (c0 == '%') {
 896:	02500713          	li	a4,37
 89a:	f6e787e3          	beq	a5,a4,808 <vprintf+0x214>
        putc(fd, '%');
 89e:	02500593          	li	a1,37
 8a2:	855a                	mv	a0,s6
 8a4:	c95ff0ef          	jal	538 <putc>
        putc(fd, c0);
 8a8:	85a6                	mv	a1,s1
 8aa:	855a                	mv	a0,s6
 8ac:	c8dff0ef          	jal	538 <putc>
      state = 0;
 8b0:	4981                	li	s3,0
 8b2:	b359                	j	638 <vprintf+0x44>

00000000000008b4 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 8b4:	715d                	addi	sp,sp,-80
 8b6:	ec06                	sd	ra,24(sp)
 8b8:	e822                	sd	s0,16(sp)
 8ba:	1000                	addi	s0,sp,32
 8bc:	e010                	sd	a2,0(s0)
 8be:	e414                	sd	a3,8(s0)
 8c0:	e818                	sd	a4,16(s0)
 8c2:	ec1c                	sd	a5,24(s0)
 8c4:	03043023          	sd	a6,32(s0)
 8c8:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 8cc:	8622                	mv	a2,s0
 8ce:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 8d2:	d23ff0ef          	jal	5f4 <vprintf>
}
 8d6:	60e2                	ld	ra,24(sp)
 8d8:	6442                	ld	s0,16(sp)
 8da:	6161                	addi	sp,sp,80
 8dc:	8082                	ret

00000000000008de <printf>:

void
printf(const char *fmt, ...)
{
 8de:	711d                	addi	sp,sp,-96
 8e0:	ec06                	sd	ra,24(sp)
 8e2:	e822                	sd	s0,16(sp)
 8e4:	1000                	addi	s0,sp,32
 8e6:	e40c                	sd	a1,8(s0)
 8e8:	e810                	sd	a2,16(s0)
 8ea:	ec14                	sd	a3,24(s0)
 8ec:	f018                	sd	a4,32(s0)
 8ee:	f41c                	sd	a5,40(s0)
 8f0:	03043823          	sd	a6,48(s0)
 8f4:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 8f8:	00840613          	addi	a2,s0,8
 8fc:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 900:	85aa                	mv	a1,a0
 902:	4505                	li	a0,1
 904:	cf1ff0ef          	jal	5f4 <vprintf>
}
 908:	60e2                	ld	ra,24(sp)
 90a:	6442                	ld	s0,16(sp)
 90c:	6125                	addi	sp,sp,96
 90e:	8082                	ret

0000000000000910 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 910:	1141                	addi	sp,sp,-16
 912:	e406                	sd	ra,8(sp)
 914:	e022                	sd	s0,0(sp)
 916:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 918:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 91c:	00001797          	auipc	a5,0x1
 920:	6e47b783          	ld	a5,1764(a5) # 2000 <freep>
 924:	a039                	j	932 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 926:	6398                	ld	a4,0(a5)
 928:	00e7e463          	bltu	a5,a4,930 <free+0x20>
 92c:	00e6ea63          	bltu	a3,a4,940 <free+0x30>
{
 930:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 932:	fed7fae3          	bgeu	a5,a3,926 <free+0x16>
 936:	6398                	ld	a4,0(a5)
 938:	00e6e463          	bltu	a3,a4,940 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 93c:	fee7eae3          	bltu	a5,a4,930 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 940:	ff852583          	lw	a1,-8(a0)
 944:	6390                	ld	a2,0(a5)
 946:	02059813          	slli	a6,a1,0x20
 94a:	01c85713          	srli	a4,a6,0x1c
 94e:	9736                	add	a4,a4,a3
 950:	02e60563          	beq	a2,a4,97a <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 954:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 958:	4790                	lw	a2,8(a5)
 95a:	02061593          	slli	a1,a2,0x20
 95e:	01c5d713          	srli	a4,a1,0x1c
 962:	973e                	add	a4,a4,a5
 964:	02e68263          	beq	a3,a4,988 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 968:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 96a:	00001717          	auipc	a4,0x1
 96e:	68f73b23          	sd	a5,1686(a4) # 2000 <freep>
}
 972:	60a2                	ld	ra,8(sp)
 974:	6402                	ld	s0,0(sp)
 976:	0141                	addi	sp,sp,16
 978:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 97a:	4618                	lw	a4,8(a2)
 97c:	9f2d                	addw	a4,a4,a1
 97e:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 982:	6398                	ld	a4,0(a5)
 984:	6310                	ld	a2,0(a4)
 986:	b7f9                	j	954 <free+0x44>
    p->s.size += bp->s.size;
 988:	ff852703          	lw	a4,-8(a0)
 98c:	9f31                	addw	a4,a4,a2
 98e:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 990:	ff053683          	ld	a3,-16(a0)
 994:	bfd1                	j	968 <free+0x58>

0000000000000996 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 996:	7139                	addi	sp,sp,-64
 998:	fc06                	sd	ra,56(sp)
 99a:	f822                	sd	s0,48(sp)
 99c:	f04a                	sd	s2,32(sp)
 99e:	ec4e                	sd	s3,24(sp)
 9a0:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 9a2:	02051993          	slli	s3,a0,0x20
 9a6:	0209d993          	srli	s3,s3,0x20
 9aa:	09bd                	addi	s3,s3,15
 9ac:	0049d993          	srli	s3,s3,0x4
 9b0:	2985                	addiw	s3,s3,1
 9b2:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 9b4:	00001517          	auipc	a0,0x1
 9b8:	64c53503          	ld	a0,1612(a0) # 2000 <freep>
 9bc:	c905                	beqz	a0,9ec <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 9be:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 9c0:	4798                	lw	a4,8(a5)
 9c2:	09377663          	bgeu	a4,s3,a4e <malloc+0xb8>
 9c6:	f426                	sd	s1,40(sp)
 9c8:	e852                	sd	s4,16(sp)
 9ca:	e456                	sd	s5,8(sp)
 9cc:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 9ce:	8a4e                	mv	s4,s3
 9d0:	6705                	lui	a4,0x1
 9d2:	00e9f363          	bgeu	s3,a4,9d8 <malloc+0x42>
 9d6:	6a05                	lui	s4,0x1
 9d8:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 9dc:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 9e0:	00001497          	auipc	s1,0x1
 9e4:	62048493          	addi	s1,s1,1568 # 2000 <freep>
  if (p == SBRK_ERROR)
 9e8:	5afd                	li	s5,-1
 9ea:	a83d                	j	a28 <malloc+0x92>
 9ec:	f426                	sd	s1,40(sp)
 9ee:	e852                	sd	s4,16(sp)
 9f0:	e456                	sd	s5,8(sp)
 9f2:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 9f4:	00001797          	auipc	a5,0x1
 9f8:	61c78793          	addi	a5,a5,1564 # 2010 <base>
 9fc:	00001717          	auipc	a4,0x1
 a00:	60f73223          	sd	a5,1540(a4) # 2000 <freep>
 a04:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 a06:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 a0a:	b7d1                	j	9ce <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 a0c:	6398                	ld	a4,0(a5)
 a0e:	e118                	sd	a4,0(a0)
 a10:	a899                	j	a66 <malloc+0xd0>
  hp->s.size = nu;
 a12:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 a16:	0541                	addi	a0,a0,16
 a18:	ef9ff0ef          	jal	910 <free>
  return freep;
 a1c:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 a1e:	c125                	beqz	a0,a7e <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 a20:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 a22:	4798                	lw	a4,8(a5)
 a24:	03277163          	bgeu	a4,s2,a46 <malloc+0xb0>
    if (p == freep)
 a28:	6098                	ld	a4,0(s1)
 a2a:	853e                	mv	a0,a5
 a2c:	fef71ae3          	bne	a4,a5,a20 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 a30:	8552                	mv	a0,s4
 a32:	a1bff0ef          	jal	44c <sbrk>
  if (p == SBRK_ERROR)
 a36:	fd551ee3          	bne	a0,s5,a12 <malloc+0x7c>
        return 0;
 a3a:	4501                	li	a0,0
 a3c:	74a2                	ld	s1,40(sp)
 a3e:	6a42                	ld	s4,16(sp)
 a40:	6aa2                	ld	s5,8(sp)
 a42:	6b02                	ld	s6,0(sp)
 a44:	a03d                	j	a72 <malloc+0xdc>
 a46:	74a2                	ld	s1,40(sp)
 a48:	6a42                	ld	s4,16(sp)
 a4a:	6aa2                	ld	s5,8(sp)
 a4c:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 a4e:	fae90fe3          	beq	s2,a4,a0c <malloc+0x76>
        p->s.size -= nunits;
 a52:	4137073b          	subw	a4,a4,s3
 a56:	c798                	sw	a4,8(a5)
        p += p->s.size;
 a58:	02071693          	slli	a3,a4,0x20
 a5c:	01c6d713          	srli	a4,a3,0x1c
 a60:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 a62:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 a66:	00001717          	auipc	a4,0x1
 a6a:	58a73d23          	sd	a0,1434(a4) # 2000 <freep>
      return (void *)(p + 1);
 a6e:	01078513          	addi	a0,a5,16
  }
}
 a72:	70e2                	ld	ra,56(sp)
 a74:	7442                	ld	s0,48(sp)
 a76:	7902                	ld	s2,32(sp)
 a78:	69e2                	ld	s3,24(sp)
 a7a:	6121                	addi	sp,sp,64
 a7c:	8082                	ret
 a7e:	74a2                	ld	s1,40(sp)
 a80:	6a42                	ld	s4,16(sp)
 a82:	6aa2                	ld	s5,8(sp)
 a84:	6b02                	ld	s6,0(sp)
 a86:	b7f5                	j	a72 <malloc+0xdc>
