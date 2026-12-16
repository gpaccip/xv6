
user/_memtest:     formato del fichero elf64-littleriscv


Desensamblado de la sección .text:

0000000000000000 <imprimir>:

#define PAGE_BYTES 4096

static void
imprimir(const char *titulo, struct meminfo *m)
{
   0:	1101                	addi	sp,sp,-32
   2:	ec06                	sd	ra,24(sp)
   4:	e822                	sd	s0,16(sp)
   6:	e426                	sd	s1,8(sp)
   8:	1000                	addi	s0,sp,32
   a:	84ae                	mv	s1,a1
  printf("\n[%s]\n", titulo);
   c:	85aa                	mv	a1,a0
   e:	00001517          	auipc	a0,0x1
  12:	b2250513          	addi	a0,a0,-1246 # b30 <malloc+0xf8>
  16:	16b000ef          	jal	980 <printf>
  printf("  Marcos libres        : %d\n", (int)m->free_frames);
  1a:	448c                	lw	a1,8(s1)
  1c:	00001517          	auipc	a0,0x1
  20:	b2450513          	addi	a0,a0,-1244 # b40 <malloc+0x108>
  24:	15d000ef          	jal	980 <printf>
  printf("  Memoria fisica libre : %d KiB\n", (int)(m->free_bytes / 1024));
  28:	688c                	ld	a1,16(s1)
  2a:	81a9                	srli	a1,a1,0xa
  2c:	2581                	sext.w	a1,a1
  2e:	00001517          	auipc	a0,0x1
  32:	b3250513          	addi	a0,a0,-1230 # b60 <malloc+0x128>
  36:	14b000ef          	jal	980 <printf>
  printf("  Memoria del proceso  : %d bytes\n", (int)m->proc_sz);
  3a:	4c8c                	lw	a1,24(s1)
  3c:	00001517          	auipc	a0,0x1
  40:	b4c50513          	addi	a0,a0,-1204 # b88 <malloc+0x150>
  44:	13d000ef          	jal	980 <printf>
}
  48:	60e2                	ld	ra,24(sp)
  4a:	6442                	ld	s0,16(sp)
  4c:	64a2                	ld	s1,8(sp)
  4e:	6105                	addi	sp,sp,32
  50:	8082                	ret

0000000000000052 <main>:

int
main(int argc, char *argv[])
{
  52:	7119                	addi	sp,sp,-128
  54:	fc86                	sd	ra,120(sp)
  56:	f8a2                	sd	s0,112(sp)
  58:	f4a6                	sd	s1,104(sp)
  5a:	0100                	addi	s0,sp,128
  struct meminfo m1, m2, m3;
  int paginas = 32; // Por defecto 32 paginas = 128 KiB

  if(argc == 2) {
  5c:	4789                	li	a5,2
  int paginas = 32; // Por defecto 32 paginas = 128 KiB
  5e:	02000493          	li	s1,32
  if(argc == 2) {
  62:	16f50363          	beq	a0,a5,1c8 <main+0x176>
      exit(1);
    }
  }

  int bytes = paginas * PAGE_BYTES;
  printf("=== EXPERIMENTO MEMTEST (%d paginas = %d KiB) ===\n", paginas, bytes / 1024);
  66:	0024961b          	slliw	a2,s1,0x2
  6a:	85a6                	mv	a1,s1
  6c:	00001517          	auipc	a0,0x1
  70:	b8450513          	addi	a0,a0,-1148 # bf0 <malloc+0x1b8>
  74:	10d000ef          	jal	980 <printf>

  // 1. Estado inicial
  if(getmeminfo(&m1) < 0) {
  78:	fc040513          	addi	a0,s0,-64
  7c:	54e000ef          	jal	5ca <getmeminfo>
  80:	16054963          	bltz	a0,1f2 <main+0x1a0>
  84:	f0ca                	sd	s2,96(sp)
  int bytes = paginas * PAGE_BYTES;
  86:	00c4991b          	slliw	s2,s1,0xc
    fprintf(2, "memtest: error en consulta inicial\n");
    exit(1);
  }
  imprimir("1. ESTADO INICIAL", &m1);
  8a:	fc040593          	addi	a1,s0,-64
  8e:	00001517          	auipc	a0,0x1
  92:	bc250513          	addi	a0,a0,-1086 # c50 <malloc+0x218>
  96:	f6bff0ef          	jal	0 <imprimir>

  // 2. Solicitar memoria con sbrk()
  char *ptr = sbrk(bytes);
  9a:	854a                	mv	a0,s2
  9c:	452000ef          	jal	4ee <sbrk>
  a0:	86aa                	mv	a3,a0
  if(ptr == (char *)-1) {
  a2:	57fd                	li	a5,-1
  a4:	16f50263          	beq	a0,a5,208 <main+0x1b6>
    fprintf(2, "memtest: fallo sbrk()\n");
    exit(1);
  }

  // 3. Escribir datos en cada pagina reservada
  for(int i = 0; i < paginas; i++) {
  a8:	4701                	li	a4,0
    ptr[i * PAGE_BYTES] = (char)('A' + (i % 26));
  aa:	4ec4f5b7          	lui	a1,0x4ec4f
  ae:	c4f58593          	addi	a1,a1,-945 # 4ec4ec4f <base+0x4ec4cc3f>
  b2:	4869                	li	a6,26
  for(int i = 0; i < paginas; i++) {
  b4:	6505                	lui	a0,0x1
    ptr[i * PAGE_BYTES] = (char)('A' + (i % 26));
  b6:	02b707b3          	mul	a5,a4,a1
  ba:	978d                	srai	a5,a5,0x23
  bc:	41f7561b          	sraiw	a2,a4,0x1f
  c0:	9f91                	subw	a5,a5,a2
  c2:	02f807bb          	mulw	a5,a6,a5
  c6:	40f707bb          	subw	a5,a4,a5
  ca:	0417879b          	addiw	a5,a5,65
  ce:	00f68023          	sb	a5,0(a3)
  for(int i = 0; i < paginas; i++) {
  d2:	2705                	addiw	a4,a4,1
  d4:	96aa                	add	a3,a3,a0
  d6:	fee490e3          	bne	s1,a4,b6 <main+0x64>
  }

  // 4. Consultar nuevamente despues de asignar y escribir
  if(getmeminfo(&m2) < 0) {
  da:	fa040513          	addi	a0,s0,-96
  de:	4ec000ef          	jal	5ca <getmeminfo>
  e2:	12054d63          	bltz	a0,21c <main+0x1ca>
    fprintf(2, "memtest: error en segunda consulta\n");
    exit(1);
  }
  imprimir("2. DESPUES DE sbrk() Y ESCRITURA", &m2);
  e6:	fa040593          	addi	a1,s0,-96
  ea:	00001517          	auipc	a0,0x1
  ee:	bbe50513          	addi	a0,a0,-1090 # ca8 <malloc+0x270>
  f2:	f0fff0ef          	jal	0 <imprimir>

  // 5. Liberar memoria y comprobar recuperacion
  if(sbrk(-bytes) == (char *)-1) {
  f6:	4120053b          	negw	a0,s2
  fa:	3f4000ef          	jal	4ee <sbrk>
  fe:	57fd                	li	a5,-1
 100:	12f50863          	beq	a0,a5,230 <main+0x1de>
    fprintf(2, "memtest: fallo al liberar con sbrk()\n");
    exit(1);
  }

  if(getmeminfo(&m3) < 0) {
 104:	f8040513          	addi	a0,s0,-128
 108:	4c2000ef          	jal	5ca <getmeminfo>
 10c:	12054c63          	bltz	a0,244 <main+0x1f2>
    fprintf(2, "memtest: error en consulta final\n");
    exit(1);
  }
  imprimir("3. DESPUES DE LIBERAR MEMORIA", &m3);
 110:	f8040593          	addi	a1,s0,-128
 114:	00001517          	auipc	a0,0x1
 118:	c0c50513          	addi	a0,a0,-1012 # d20 <malloc+0x2e8>
 11c:	ee5ff0ef          	jal	0 <imprimir>

  printf("\n--- RESUMEN COMPARATIVO ---\n");
 120:	00001517          	auipc	a0,0x1
 124:	c2050513          	addi	a0,a0,-992 # d40 <malloc+0x308>
 128:	059000ef          	jal	980 <printf>
  printf("Marcos consumidos al asignar : %d\n", (int)(m1.free_frames - m2.free_frames));
 12c:	fc843583          	ld	a1,-56(s0)
 130:	fa843783          	ld	a5,-88(s0)
 134:	9d9d                	subw	a1,a1,a5
 136:	00001517          	auipc	a0,0x1
 13a:	c2a50513          	addi	a0,a0,-982 # d60 <malloc+0x328>
 13e:	043000ef          	jal	980 <printf>
  printf("Incremento de p->sz          : +%d bytes\n", (int)(m2.proc_sz - m1.proc_sz));
 142:	fb843583          	ld	a1,-72(s0)
 146:	fd843783          	ld	a5,-40(s0)
 14a:	9d9d                	subw	a1,a1,a5
 14c:	00001517          	auipc	a0,0x1
 150:	c3c50513          	addi	a0,a0,-964 # d88 <malloc+0x350>
 154:	02d000ef          	jal	980 <printf>
  printf("Marcos recuperados al liberar: %d\n", (int)(m3.free_frames - m2.free_frames));
 158:	f8843583          	ld	a1,-120(s0)
 15c:	fa843783          	ld	a5,-88(s0)
 160:	9d9d                	subw	a1,a1,a5
 162:	00001517          	auipc	a0,0x1
 166:	c5650513          	addi	a0,a0,-938 # db8 <malloc+0x380>
 16a:	017000ef          	jal	980 <printf>

  // Pruebas de validacion de seguridad (Entregable 4A)
  printf("\n--- VALIDACION DE PARAMETROS INVALIDOS ---\n");
 16e:	00001517          	auipc	a0,0x1
 172:	c7250513          	addi	a0,a0,-910 # de0 <malloc+0x3a8>
 176:	00b000ef          	jal	980 <printf>
  int r_null = getmeminfo((struct meminfo *)0);
 17a:	4501                	li	a0,0
 17c:	44e000ef          	jal	5ca <getmeminfo>
 180:	892a                	mv	s2,a0
  int r_bad  = getmeminfo((struct meminfo *)0xFFFFFFFFFFFFFFFFULL);
 182:	557d                	li	a0,-1
 184:	446000ef          	jal	5ca <getmeminfo>
 188:	84aa                	mv	s1,a0
  printf("getmeminfo(NULL)               -> retorno %d (%s)\n", r_null, r_null == -1 ? "PASS" : "FAIL");
 18a:	57fd                	li	a5,-1
 18c:	00001617          	auipc	a2,0x1
 190:	a2c60613          	addi	a2,a2,-1492 # bb8 <malloc+0x180>
 194:	0cf90263          	beq	s2,a5,258 <main+0x206>
 198:	85ca                	mv	a1,s2
 19a:	00001517          	auipc	a0,0x1
 19e:	c7650513          	addi	a0,a0,-906 # e10 <malloc+0x3d8>
 1a2:	7de000ef          	jal	980 <printf>
  printf("getmeminfo(direccion invalida) -> retorno %d (%s)\n", r_bad,  r_bad == -1 ? "PASS" : "FAIL");
 1a6:	57fd                	li	a5,-1
 1a8:	00001617          	auipc	a2,0x1
 1ac:	a1060613          	addi	a2,a2,-1520 # bb8 <malloc+0x180>
 1b0:	0af48963          	beq	s1,a5,262 <main+0x210>
 1b4:	85a6                	mv	a1,s1
 1b6:	00001517          	auipc	a0,0x1
 1ba:	c9250513          	addi	a0,a0,-878 # e48 <malloc+0x410>
 1be:	7c2000ef          	jal	980 <printf>

  exit(0);
 1c2:	4501                	li	a0,0
 1c4:	35e000ef          	jal	522 <exit>
    paginas = atoi(argv[1]);
 1c8:	6588                	ld	a0,8(a1)
 1ca:	22e000ef          	jal	3f8 <atoi>
 1ce:	84aa                	mv	s1,a0
    if(paginas <= 0 || paginas > 2048) {
 1d0:	fff5071b          	addiw	a4,a0,-1
 1d4:	7ff00793          	li	a5,2047
 1d8:	e8e7f7e3          	bgeu	a5,a4,66 <main+0x14>
 1dc:	f0ca                	sd	s2,96(sp)
      fprintf(2, "Uso: memtest [numero_paginas (1..2048)]\n");
 1de:	00001597          	auipc	a1,0x1
 1e2:	9e258593          	addi	a1,a1,-1566 # bc0 <malloc+0x188>
 1e6:	4509                	li	a0,2
 1e8:	76e000ef          	jal	956 <fprintf>
      exit(1);
 1ec:	4505                	li	a0,1
 1ee:	334000ef          	jal	522 <exit>
 1f2:	f0ca                	sd	s2,96(sp)
    fprintf(2, "memtest: error en consulta inicial\n");
 1f4:	00001597          	auipc	a1,0x1
 1f8:	a3458593          	addi	a1,a1,-1484 # c28 <malloc+0x1f0>
 1fc:	4509                	li	a0,2
 1fe:	758000ef          	jal	956 <fprintf>
    exit(1);
 202:	4505                	li	a0,1
 204:	31e000ef          	jal	522 <exit>
    fprintf(2, "memtest: fallo sbrk()\n");
 208:	00001597          	auipc	a1,0x1
 20c:	a6058593          	addi	a1,a1,-1440 # c68 <malloc+0x230>
 210:	4509                	li	a0,2
 212:	744000ef          	jal	956 <fprintf>
    exit(1);
 216:	4505                	li	a0,1
 218:	30a000ef          	jal	522 <exit>
    fprintf(2, "memtest: error en segunda consulta\n");
 21c:	00001597          	auipc	a1,0x1
 220:	a6458593          	addi	a1,a1,-1436 # c80 <malloc+0x248>
 224:	4509                	li	a0,2
 226:	730000ef          	jal	956 <fprintf>
    exit(1);
 22a:	4505                	li	a0,1
 22c:	2f6000ef          	jal	522 <exit>
    fprintf(2, "memtest: fallo al liberar con sbrk()\n");
 230:	00001597          	auipc	a1,0x1
 234:	aa058593          	addi	a1,a1,-1376 # cd0 <malloc+0x298>
 238:	4509                	li	a0,2
 23a:	71c000ef          	jal	956 <fprintf>
    exit(1);
 23e:	4505                	li	a0,1
 240:	2e2000ef          	jal	522 <exit>
    fprintf(2, "memtest: error en consulta final\n");
 244:	00001597          	auipc	a1,0x1
 248:	ab458593          	addi	a1,a1,-1356 # cf8 <malloc+0x2c0>
 24c:	4509                	li	a0,2
 24e:	708000ef          	jal	956 <fprintf>
    exit(1);
 252:	4505                	li	a0,1
 254:	2ce000ef          	jal	522 <exit>
  printf("getmeminfo(NULL)               -> retorno %d (%s)\n", r_null, r_null == -1 ? "PASS" : "FAIL");
 258:	00001617          	auipc	a2,0x1
 25c:	95860613          	addi	a2,a2,-1704 # bb0 <malloc+0x178>
 260:	bf25                	j	198 <main+0x146>
  printf("getmeminfo(direccion invalida) -> retorno %d (%s)\n", r_bad,  r_bad == -1 ? "PASS" : "FAIL");
 262:	00001617          	auipc	a2,0x1
 266:	94e60613          	addi	a2,a2,-1714 # bb0 <malloc+0x178>
 26a:	b7a9                	j	1b4 <main+0x162>

000000000000026c <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 26c:	1141                	addi	sp,sp,-16
 26e:	e406                	sd	ra,8(sp)
 270:	e022                	sd	s0,0(sp)
 272:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 274:	ddfff0ef          	jal	52 <main>
  exit(r);
 278:	2aa000ef          	jal	522 <exit>

000000000000027c <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 27c:	1141                	addi	sp,sp,-16
 27e:	e406                	sd	ra,8(sp)
 280:	e022                	sd	s0,0(sp)
 282:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 284:	87aa                	mv	a5,a0
 286:	0585                	addi	a1,a1,1
 288:	0785                	addi	a5,a5,1
 28a:	fff5c703          	lbu	a4,-1(a1)
 28e:	fee78fa3          	sb	a4,-1(a5)
 292:	fb75                	bnez	a4,286 <strcpy+0xa>
    ;
  return os;
}
 294:	60a2                	ld	ra,8(sp)
 296:	6402                	ld	s0,0(sp)
 298:	0141                	addi	sp,sp,16
 29a:	8082                	ret

000000000000029c <strcmp>:

int
strcmp(const char *p, const char *q)
{
 29c:	1141                	addi	sp,sp,-16
 29e:	e406                	sd	ra,8(sp)
 2a0:	e022                	sd	s0,0(sp)
 2a2:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 2a4:	00054783          	lbu	a5,0(a0)
 2a8:	cb91                	beqz	a5,2bc <strcmp+0x20>
 2aa:	0005c703          	lbu	a4,0(a1)
 2ae:	00f71763          	bne	a4,a5,2bc <strcmp+0x20>
    p++, q++;
 2b2:	0505                	addi	a0,a0,1
 2b4:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 2b6:	00054783          	lbu	a5,0(a0)
 2ba:	fbe5                	bnez	a5,2aa <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 2bc:	0005c503          	lbu	a0,0(a1)
}
 2c0:	40a7853b          	subw	a0,a5,a0
 2c4:	60a2                	ld	ra,8(sp)
 2c6:	6402                	ld	s0,0(sp)
 2c8:	0141                	addi	sp,sp,16
 2ca:	8082                	ret

00000000000002cc <strlen>:

uint
strlen(const char *s)
{
 2cc:	1141                	addi	sp,sp,-16
 2ce:	e406                	sd	ra,8(sp)
 2d0:	e022                	sd	s0,0(sp)
 2d2:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 2d4:	00054783          	lbu	a5,0(a0)
 2d8:	cf91                	beqz	a5,2f4 <strlen+0x28>
 2da:	00150793          	addi	a5,a0,1
 2de:	86be                	mv	a3,a5
 2e0:	0785                	addi	a5,a5,1
 2e2:	fff7c703          	lbu	a4,-1(a5)
 2e6:	ff65                	bnez	a4,2de <strlen+0x12>
 2e8:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 2ec:	60a2                	ld	ra,8(sp)
 2ee:	6402                	ld	s0,0(sp)
 2f0:	0141                	addi	sp,sp,16
 2f2:	8082                	ret
  for (n = 0; s[n]; n++)
 2f4:	4501                	li	a0,0
 2f6:	bfdd                	j	2ec <strlen+0x20>

00000000000002f8 <memset>:

void *
memset(void *dst, int c, uint n)
{
 2f8:	1141                	addi	sp,sp,-16
 2fa:	e406                	sd	ra,8(sp)
 2fc:	e022                	sd	s0,0(sp)
 2fe:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 300:	ca19                	beqz	a2,316 <memset+0x1e>
 302:	87aa                	mv	a5,a0
 304:	1602                	slli	a2,a2,0x20
 306:	9201                	srli	a2,a2,0x20
 308:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 30c:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 310:	0785                	addi	a5,a5,1
 312:	fee79de3          	bne	a5,a4,30c <memset+0x14>
  }
  return dst;
}
 316:	60a2                	ld	ra,8(sp)
 318:	6402                	ld	s0,0(sp)
 31a:	0141                	addi	sp,sp,16
 31c:	8082                	ret

000000000000031e <strchr>:

char *
strchr(const char *s, char c)
{
 31e:	1141                	addi	sp,sp,-16
 320:	e406                	sd	ra,8(sp)
 322:	e022                	sd	s0,0(sp)
 324:	0800                	addi	s0,sp,16
  for (; *s; s++)
 326:	00054783          	lbu	a5,0(a0)
 32a:	cf81                	beqz	a5,342 <strchr+0x24>
    if (*s == c)
 32c:	00f58763          	beq	a1,a5,33a <strchr+0x1c>
  for (; *s; s++)
 330:	0505                	addi	a0,a0,1
 332:	00054783          	lbu	a5,0(a0)
 336:	fbfd                	bnez	a5,32c <strchr+0xe>
      return (char *)s;
  return 0;
 338:	4501                	li	a0,0
}
 33a:	60a2                	ld	ra,8(sp)
 33c:	6402                	ld	s0,0(sp)
 33e:	0141                	addi	sp,sp,16
 340:	8082                	ret
  return 0;
 342:	4501                	li	a0,0
 344:	bfdd                	j	33a <strchr+0x1c>

0000000000000346 <gets>:

char *
gets(char *buf, int max)
{
 346:	711d                	addi	sp,sp,-96
 348:	ec86                	sd	ra,88(sp)
 34a:	e8a2                	sd	s0,80(sp)
 34c:	e4a6                	sd	s1,72(sp)
 34e:	e0ca                	sd	s2,64(sp)
 350:	fc4e                	sd	s3,56(sp)
 352:	f852                	sd	s4,48(sp)
 354:	f456                	sd	s5,40(sp)
 356:	f05a                	sd	s6,32(sp)
 358:	ec5e                	sd	s7,24(sp)
 35a:	e862                	sd	s8,16(sp)
 35c:	1080                	addi	s0,sp,96
 35e:	8baa                	mv	s7,a0
 360:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 362:	892a                	mv	s2,a0
 364:	4481                	li	s1,0
    cc = read(0, &c, 1);
 366:	faf40b13          	addi	s6,s0,-81
 36a:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 36c:	8c26                	mv	s8,s1
 36e:	0014899b          	addiw	s3,s1,1
 372:	84ce                	mv	s1,s3
 374:	0349d463          	bge	s3,s4,39c <gets+0x56>
    cc = read(0, &c, 1);
 378:	8656                	mv	a2,s5
 37a:	85da                	mv	a1,s6
 37c:	4501                	li	a0,0
 37e:	1bc000ef          	jal	53a <read>
    if (cc < 1)
 382:	00a05d63          	blez	a0,39c <gets+0x56>
      break;
    buf[i++] = c;
 386:	faf44783          	lbu	a5,-81(s0)
 38a:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 38e:	0905                	addi	s2,s2,1
 390:	ff678713          	addi	a4,a5,-10
 394:	c319                	beqz	a4,39a <gets+0x54>
 396:	17cd                	addi	a5,a5,-13
 398:	fbf1                	bnez	a5,36c <gets+0x26>
    buf[i++] = c;
 39a:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 39c:	9c5e                	add	s8,s8,s7
 39e:	000c0023          	sb	zero,0(s8)
  return buf;
}
 3a2:	855e                	mv	a0,s7
 3a4:	60e6                	ld	ra,88(sp)
 3a6:	6446                	ld	s0,80(sp)
 3a8:	64a6                	ld	s1,72(sp)
 3aa:	6906                	ld	s2,64(sp)
 3ac:	79e2                	ld	s3,56(sp)
 3ae:	7a42                	ld	s4,48(sp)
 3b0:	7aa2                	ld	s5,40(sp)
 3b2:	7b02                	ld	s6,32(sp)
 3b4:	6be2                	ld	s7,24(sp)
 3b6:	6c42                	ld	s8,16(sp)
 3b8:	6125                	addi	sp,sp,96
 3ba:	8082                	ret

00000000000003bc <stat>:

int
stat(const char *n, struct stat *st)
{
 3bc:	1101                	addi	sp,sp,-32
 3be:	ec06                	sd	ra,24(sp)
 3c0:	e822                	sd	s0,16(sp)
 3c2:	e04a                	sd	s2,0(sp)
 3c4:	1000                	addi	s0,sp,32
 3c6:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 3c8:	4581                	li	a1,0
 3ca:	198000ef          	jal	562 <open>
  if (fd < 0)
 3ce:	02054263          	bltz	a0,3f2 <stat+0x36>
 3d2:	e426                	sd	s1,8(sp)
 3d4:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 3d6:	85ca                	mv	a1,s2
 3d8:	1a2000ef          	jal	57a <fstat>
 3dc:	892a                	mv	s2,a0
  close(fd);
 3de:	8526                	mv	a0,s1
 3e0:	16a000ef          	jal	54a <close>
  return r;
 3e4:	64a2                	ld	s1,8(sp)
}
 3e6:	854a                	mv	a0,s2
 3e8:	60e2                	ld	ra,24(sp)
 3ea:	6442                	ld	s0,16(sp)
 3ec:	6902                	ld	s2,0(sp)
 3ee:	6105                	addi	sp,sp,32
 3f0:	8082                	ret
    return -1;
 3f2:	57fd                	li	a5,-1
 3f4:	893e                	mv	s2,a5
 3f6:	bfc5                	j	3e6 <stat+0x2a>

00000000000003f8 <atoi>:

int
atoi(const char *s)
{
 3f8:	1141                	addi	sp,sp,-16
 3fa:	e406                	sd	ra,8(sp)
 3fc:	e022                	sd	s0,0(sp)
 3fe:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 400:	00054683          	lbu	a3,0(a0)
 404:	fd06879b          	addiw	a5,a3,-48
 408:	0ff7f793          	zext.b	a5,a5
 40c:	4625                	li	a2,9
 40e:	02f66963          	bltu	a2,a5,440 <atoi+0x48>
 412:	872a                	mv	a4,a0
  n = 0;
 414:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 416:	0705                	addi	a4,a4,1
 418:	0025179b          	slliw	a5,a0,0x2
 41c:	9fa9                	addw	a5,a5,a0
 41e:	0017979b          	slliw	a5,a5,0x1
 422:	9fb5                	addw	a5,a5,a3
 424:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 428:	00074683          	lbu	a3,0(a4)
 42c:	fd06879b          	addiw	a5,a3,-48
 430:	0ff7f793          	zext.b	a5,a5
 434:	fef671e3          	bgeu	a2,a5,416 <atoi+0x1e>
  return n;
}
 438:	60a2                	ld	ra,8(sp)
 43a:	6402                	ld	s0,0(sp)
 43c:	0141                	addi	sp,sp,16
 43e:	8082                	ret
  n = 0;
 440:	4501                	li	a0,0
 442:	bfdd                	j	438 <atoi+0x40>

0000000000000444 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 444:	1141                	addi	sp,sp,-16
 446:	e406                	sd	ra,8(sp)
 448:	e022                	sd	s0,0(sp)
 44a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 44c:	02b57563          	bgeu	a0,a1,476 <memmove+0x32>
    while (n-- > 0)
 450:	00c05f63          	blez	a2,46e <memmove+0x2a>
 454:	1602                	slli	a2,a2,0x20
 456:	9201                	srli	a2,a2,0x20
 458:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 45c:	872a                	mv	a4,a0
      *dst++ = *src++;
 45e:	0585                	addi	a1,a1,1
 460:	0705                	addi	a4,a4,1
 462:	fff5c683          	lbu	a3,-1(a1)
 466:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 46a:	fee79ae3          	bne	a5,a4,45e <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 46e:	60a2                	ld	ra,8(sp)
 470:	6402                	ld	s0,0(sp)
 472:	0141                	addi	sp,sp,16
 474:	8082                	ret
    while (n-- > 0)
 476:	fec05ce3          	blez	a2,46e <memmove+0x2a>
    dst += n;
 47a:	00c50733          	add	a4,a0,a2
    src += n;
 47e:	95b2                	add	a1,a1,a2
 480:	fff6079b          	addiw	a5,a2,-1
 484:	1782                	slli	a5,a5,0x20
 486:	9381                	srli	a5,a5,0x20
 488:	fff7c793          	not	a5,a5
 48c:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 48e:	15fd                	addi	a1,a1,-1
 490:	177d                	addi	a4,a4,-1
 492:	0005c683          	lbu	a3,0(a1)
 496:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 49a:	fef71ae3          	bne	a4,a5,48e <memmove+0x4a>
 49e:	bfc1                	j	46e <memmove+0x2a>

00000000000004a0 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 4a0:	1141                	addi	sp,sp,-16
 4a2:	e406                	sd	ra,8(sp)
 4a4:	e022                	sd	s0,0(sp)
 4a6:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 4a8:	c61d                	beqz	a2,4d6 <memcmp+0x36>
 4aa:	1602                	slli	a2,a2,0x20
 4ac:	9201                	srli	a2,a2,0x20
 4ae:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 4b2:	00054783          	lbu	a5,0(a0)
 4b6:	0005c703          	lbu	a4,0(a1)
 4ba:	00e79863          	bne	a5,a4,4ca <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 4be:	0505                	addi	a0,a0,1
    p2++;
 4c0:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 4c2:	fed518e3          	bne	a0,a3,4b2 <memcmp+0x12>
  }
  return 0;
 4c6:	4501                	li	a0,0
 4c8:	a019                	j	4ce <memcmp+0x2e>
      return *p1 - *p2;
 4ca:	40e7853b          	subw	a0,a5,a4
}
 4ce:	60a2                	ld	ra,8(sp)
 4d0:	6402                	ld	s0,0(sp)
 4d2:	0141                	addi	sp,sp,16
 4d4:	8082                	ret
  return 0;
 4d6:	4501                	li	a0,0
 4d8:	bfdd                	j	4ce <memcmp+0x2e>

00000000000004da <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 4da:	1141                	addi	sp,sp,-16
 4dc:	e406                	sd	ra,8(sp)
 4de:	e022                	sd	s0,0(sp)
 4e0:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 4e2:	f63ff0ef          	jal	444 <memmove>
}
 4e6:	60a2                	ld	ra,8(sp)
 4e8:	6402                	ld	s0,0(sp)
 4ea:	0141                	addi	sp,sp,16
 4ec:	8082                	ret

00000000000004ee <sbrk>:

char *
sbrk(int n)
{
 4ee:	1141                	addi	sp,sp,-16
 4f0:	e406                	sd	ra,8(sp)
 4f2:	e022                	sd	s0,0(sp)
 4f4:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 4f6:	4585                	li	a1,1
 4f8:	0b2000ef          	jal	5aa <sys_sbrk>
}
 4fc:	60a2                	ld	ra,8(sp)
 4fe:	6402                	ld	s0,0(sp)
 500:	0141                	addi	sp,sp,16
 502:	8082                	ret

0000000000000504 <sbrklazy>:

char *
sbrklazy(int n)
{
 504:	1141                	addi	sp,sp,-16
 506:	e406                	sd	ra,8(sp)
 508:	e022                	sd	s0,0(sp)
 50a:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 50c:	4589                	li	a1,2
 50e:	09c000ef          	jal	5aa <sys_sbrk>
}
 512:	60a2                	ld	ra,8(sp)
 514:	6402                	ld	s0,0(sp)
 516:	0141                	addi	sp,sp,16
 518:	8082                	ret

000000000000051a <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 51a:	4885                	li	a7,1
 ecall
 51c:	00000073          	ecall
 ret
 520:	8082                	ret

0000000000000522 <exit>:
.global exit
exit:
 li a7, SYS_exit
 522:	4889                	li	a7,2
 ecall
 524:	00000073          	ecall
 ret
 528:	8082                	ret

000000000000052a <wait>:
.global wait
wait:
 li a7, SYS_wait
 52a:	488d                	li	a7,3
 ecall
 52c:	00000073          	ecall
 ret
 530:	8082                	ret

0000000000000532 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 532:	4891                	li	a7,4
 ecall
 534:	00000073          	ecall
 ret
 538:	8082                	ret

000000000000053a <read>:
.global read
read:
 li a7, SYS_read
 53a:	4895                	li	a7,5
 ecall
 53c:	00000073          	ecall
 ret
 540:	8082                	ret

0000000000000542 <write>:
.global write
write:
 li a7, SYS_write
 542:	48c1                	li	a7,16
 ecall
 544:	00000073          	ecall
 ret
 548:	8082                	ret

000000000000054a <close>:
.global close
close:
 li a7, SYS_close
 54a:	48d5                	li	a7,21
 ecall
 54c:	00000073          	ecall
 ret
 550:	8082                	ret

0000000000000552 <kill>:
.global kill
kill:
 li a7, SYS_kill
 552:	4899                	li	a7,6
 ecall
 554:	00000073          	ecall
 ret
 558:	8082                	ret

000000000000055a <exec>:
.global exec
exec:
 li a7, SYS_exec
 55a:	489d                	li	a7,7
 ecall
 55c:	00000073          	ecall
 ret
 560:	8082                	ret

0000000000000562 <open>:
.global open
open:
 li a7, SYS_open
 562:	48bd                	li	a7,15
 ecall
 564:	00000073          	ecall
 ret
 568:	8082                	ret

000000000000056a <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 56a:	48c5                	li	a7,17
 ecall
 56c:	00000073          	ecall
 ret
 570:	8082                	ret

0000000000000572 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 572:	48c9                	li	a7,18
 ecall
 574:	00000073          	ecall
 ret
 578:	8082                	ret

000000000000057a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 57a:	48a1                	li	a7,8
 ecall
 57c:	00000073          	ecall
 ret
 580:	8082                	ret

0000000000000582 <link>:
.global link
link:
 li a7, SYS_link
 582:	48cd                	li	a7,19
 ecall
 584:	00000073          	ecall
 ret
 588:	8082                	ret

000000000000058a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 58a:	48d1                	li	a7,20
 ecall
 58c:	00000073          	ecall
 ret
 590:	8082                	ret

0000000000000592 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 592:	48a5                	li	a7,9
 ecall
 594:	00000073          	ecall
 ret
 598:	8082                	ret

000000000000059a <dup>:
.global dup
dup:
 li a7, SYS_dup
 59a:	48a9                	li	a7,10
 ecall
 59c:	00000073          	ecall
 ret
 5a0:	8082                	ret

00000000000005a2 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 5a2:	48ad                	li	a7,11
 ecall
 5a4:	00000073          	ecall
 ret
 5a8:	8082                	ret

00000000000005aa <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 5aa:	48b1                	li	a7,12
 ecall
 5ac:	00000073          	ecall
 ret
 5b0:	8082                	ret

00000000000005b2 <pause>:
.global pause
pause:
 li a7, SYS_pause
 5b2:	48b5                	li	a7,13
 ecall
 5b4:	00000073          	ecall
 ret
 5b8:	8082                	ret

00000000000005ba <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 5ba:	48b9                	li	a7,14
 ecall
 5bc:	00000073          	ecall
 ret
 5c0:	8082                	ret

00000000000005c2 <sync>:
.global sync
sync:
 li a7, SYS_sync
 5c2:	48d9                	li	a7,22
 ecall
 5c4:	00000073          	ecall
 ret
 5c8:	8082                	ret

00000000000005ca <getmeminfo>:
.global getmeminfo
getmeminfo:
 li a7, SYS_getmeminfo
 5ca:	48dd                	li	a7,23
 ecall
 5cc:	00000073          	ecall
 ret
 5d0:	8082                	ret

00000000000005d2 <getprocs>:
.global getprocs
getprocs:
 li a7, SYS_getprocs
 5d2:	48e1                	li	a7,24
 ecall
 5d4:	00000073          	ecall
 ret
 5d8:	8082                	ret

00000000000005da <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 5da:	1101                	addi	sp,sp,-32
 5dc:	ec06                	sd	ra,24(sp)
 5de:	e822                	sd	s0,16(sp)
 5e0:	1000                	addi	s0,sp,32
 5e2:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 5e6:	4605                	li	a2,1
 5e8:	fef40593          	addi	a1,s0,-17
 5ec:	f57ff0ef          	jal	542 <write>
}
 5f0:	60e2                	ld	ra,24(sp)
 5f2:	6442                	ld	s0,16(sp)
 5f4:	6105                	addi	sp,sp,32
 5f6:	8082                	ret

00000000000005f8 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 5f8:	715d                	addi	sp,sp,-80
 5fa:	e486                	sd	ra,72(sp)
 5fc:	e0a2                	sd	s0,64(sp)
 5fe:	f84a                	sd	s2,48(sp)
 600:	f44e                	sd	s3,40(sp)
 602:	0880                	addi	s0,sp,80
 604:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 606:	c6d1                	beqz	a3,692 <printint+0x9a>
 608:	0805d563          	bgez	a1,692 <printint+0x9a>
    neg = 1;
    x = -xx;
 60c:	40b005b3          	neg	a1,a1
    neg = 1;
 610:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 612:	fb840993          	addi	s3,s0,-72
  neg = 0;
 616:	86ce                	mv	a3,s3
  i = 0;
 618:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 61a:	00001817          	auipc	a6,0x1
 61e:	86e80813          	addi	a6,a6,-1938 # e88 <digits>
 622:	88ba                	mv	a7,a4
 624:	0017051b          	addiw	a0,a4,1
 628:	872a                	mv	a4,a0
 62a:	02c5f7b3          	remu	a5,a1,a2
 62e:	97c2                	add	a5,a5,a6
 630:	0007c783          	lbu	a5,0(a5)
 634:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 638:	87ae                	mv	a5,a1
 63a:	02c5d5b3          	divu	a1,a1,a2
 63e:	0685                	addi	a3,a3,1
 640:	fec7f1e3          	bgeu	a5,a2,622 <printint+0x2a>
  if (neg)
 644:	00030c63          	beqz	t1,65c <printint+0x64>
    buf[i++] = '-';
 648:	fd050793          	addi	a5,a0,-48
 64c:	00878533          	add	a0,a5,s0
 650:	02d00793          	li	a5,45
 654:	fef50423          	sb	a5,-24(a0)
 658:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 65c:	02e05563          	blez	a4,686 <printint+0x8e>
 660:	fc26                	sd	s1,56(sp)
 662:	377d                	addiw	a4,a4,-1
 664:	00e984b3          	add	s1,s3,a4
 668:	19fd                	addi	s3,s3,-1
 66a:	99ba                	add	s3,s3,a4
 66c:	1702                	slli	a4,a4,0x20
 66e:	9301                	srli	a4,a4,0x20
 670:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 674:	0004c583          	lbu	a1,0(s1)
 678:	854a                	mv	a0,s2
 67a:	f61ff0ef          	jal	5da <putc>
  while (--i >= 0)
 67e:	14fd                	addi	s1,s1,-1
 680:	ff349ae3          	bne	s1,s3,674 <printint+0x7c>
 684:	74e2                	ld	s1,56(sp)
}
 686:	60a6                	ld	ra,72(sp)
 688:	6406                	ld	s0,64(sp)
 68a:	7942                	ld	s2,48(sp)
 68c:	79a2                	ld	s3,40(sp)
 68e:	6161                	addi	sp,sp,80
 690:	8082                	ret
  neg = 0;
 692:	4301                	li	t1,0
 694:	bfbd                	j	612 <printint+0x1a>

0000000000000696 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 696:	711d                	addi	sp,sp,-96
 698:	ec86                	sd	ra,88(sp)
 69a:	e8a2                	sd	s0,80(sp)
 69c:	e4a6                	sd	s1,72(sp)
 69e:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 6a0:	0005c483          	lbu	s1,0(a1)
 6a4:	22048363          	beqz	s1,8ca <vprintf+0x234>
 6a8:	e0ca                	sd	s2,64(sp)
 6aa:	fc4e                	sd	s3,56(sp)
 6ac:	f852                	sd	s4,48(sp)
 6ae:	f456                	sd	s5,40(sp)
 6b0:	f05a                	sd	s6,32(sp)
 6b2:	ec5e                	sd	s7,24(sp)
 6b4:	e862                	sd	s8,16(sp)
 6b6:	8b2a                	mv	s6,a0
 6b8:	8a2e                	mv	s4,a1
 6ba:	8bb2                	mv	s7,a2
  state = 0;
 6bc:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 6be:	4901                	li	s2,0
 6c0:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 6c2:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 6c6:	06400c13          	li	s8,100
 6ca:	a00d                	j	6ec <vprintf+0x56>
        putc(fd, c0);
 6cc:	85a6                	mv	a1,s1
 6ce:	855a                	mv	a0,s6
 6d0:	f0bff0ef          	jal	5da <putc>
 6d4:	a019                	j	6da <vprintf+0x44>
    } else if (state == '%') {
 6d6:	03598363          	beq	s3,s5,6fc <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 6da:	0019079b          	addiw	a5,s2,1
 6de:	893e                	mv	s2,a5
 6e0:	873e                	mv	a4,a5
 6e2:	97d2                	add	a5,a5,s4
 6e4:	0007c483          	lbu	s1,0(a5)
 6e8:	1c048a63          	beqz	s1,8bc <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 6ec:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 6f0:	fe0993e3          	bnez	s3,6d6 <vprintf+0x40>
      if (c0 == '%') {
 6f4:	fd579ce3          	bne	a5,s5,6cc <vprintf+0x36>
        state = '%';
 6f8:	89be                	mv	s3,a5
 6fa:	b7c5                	j	6da <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 6fc:	00ea06b3          	add	a3,s4,a4
 700:	0016c603          	lbu	a2,1(a3)
      if (c1)
 704:	1c060863          	beqz	a2,8d4 <vprintf+0x23e>
      if (c0 == 'd') {
 708:	03878763          	beq	a5,s8,736 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 70c:	f9478693          	addi	a3,a5,-108
 710:	0016b693          	seqz	a3,a3
 714:	f9c60593          	addi	a1,a2,-100
 718:	e99d                	bnez	a1,74e <vprintf+0xb8>
 71a:	ca95                	beqz	a3,74e <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 71c:	008b8493          	addi	s1,s7,8
 720:	4685                	li	a3,1
 722:	4629                	li	a2,10
 724:	000bb583          	ld	a1,0(s7)
 728:	855a                	mv	a0,s6
 72a:	ecfff0ef          	jal	5f8 <printint>
        i += 1;
 72e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 730:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 732:	4981                	li	s3,0
 734:	b75d                	j	6da <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 736:	008b8493          	addi	s1,s7,8
 73a:	4685                	li	a3,1
 73c:	4629                	li	a2,10
 73e:	000ba583          	lw	a1,0(s7)
 742:	855a                	mv	a0,s6
 744:	eb5ff0ef          	jal	5f8 <printint>
 748:	8ba6                	mv	s7,s1
      state = 0;
 74a:	4981                	li	s3,0
 74c:	b779                	j	6da <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 74e:	9752                	add	a4,a4,s4
 750:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 754:	f9460713          	addi	a4,a2,-108
 758:	00173713          	seqz	a4,a4
 75c:	8f75                	and	a4,a4,a3
 75e:	f9c58513          	addi	a0,a1,-100
 762:	18051363          	bnez	a0,8e8 <vprintf+0x252>
 766:	18070163          	beqz	a4,8e8 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 76a:	008b8493          	addi	s1,s7,8
 76e:	4685                	li	a3,1
 770:	4629                	li	a2,10
 772:	000bb583          	ld	a1,0(s7)
 776:	855a                	mv	a0,s6
 778:	e81ff0ef          	jal	5f8 <printint>
        i += 2;
 77c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 77e:	8ba6                	mv	s7,s1
      state = 0;
 780:	4981                	li	s3,0
        i += 2;
 782:	bfa1                	j	6da <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 784:	008b8493          	addi	s1,s7,8
 788:	4681                	li	a3,0
 78a:	4629                	li	a2,10
 78c:	000be583          	lwu	a1,0(s7)
 790:	855a                	mv	a0,s6
 792:	e67ff0ef          	jal	5f8 <printint>
 796:	8ba6                	mv	s7,s1
      state = 0;
 798:	4981                	li	s3,0
 79a:	b781                	j	6da <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 79c:	008b8493          	addi	s1,s7,8
 7a0:	4681                	li	a3,0
 7a2:	4629                	li	a2,10
 7a4:	000bb583          	ld	a1,0(s7)
 7a8:	855a                	mv	a0,s6
 7aa:	e4fff0ef          	jal	5f8 <printint>
        i += 1;
 7ae:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 7b0:	8ba6                	mv	s7,s1
      state = 0;
 7b2:	4981                	li	s3,0
 7b4:	b71d                	j	6da <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7b6:	008b8493          	addi	s1,s7,8
 7ba:	4681                	li	a3,0
 7bc:	4629                	li	a2,10
 7be:	000bb583          	ld	a1,0(s7)
 7c2:	855a                	mv	a0,s6
 7c4:	e35ff0ef          	jal	5f8 <printint>
        i += 2;
 7c8:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 7ca:	8ba6                	mv	s7,s1
      state = 0;
 7cc:	4981                	li	s3,0
        i += 2;
 7ce:	b731                	j	6da <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 7d0:	008b8493          	addi	s1,s7,8
 7d4:	4681                	li	a3,0
 7d6:	4641                	li	a2,16
 7d8:	000be583          	lwu	a1,0(s7)
 7dc:	855a                	mv	a0,s6
 7de:	e1bff0ef          	jal	5f8 <printint>
 7e2:	8ba6                	mv	s7,s1
      state = 0;
 7e4:	4981                	li	s3,0
 7e6:	bdd5                	j	6da <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 7e8:	008b8493          	addi	s1,s7,8
 7ec:	4681                	li	a3,0
 7ee:	4641                	li	a2,16
 7f0:	000bb583          	ld	a1,0(s7)
 7f4:	855a                	mv	a0,s6
 7f6:	e03ff0ef          	jal	5f8 <printint>
        i += 1;
 7fa:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 7fc:	8ba6                	mv	s7,s1
      state = 0;
 7fe:	4981                	li	s3,0
 800:	bde9                	j	6da <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 802:	008b8493          	addi	s1,s7,8
 806:	4681                	li	a3,0
 808:	4641                	li	a2,16
 80a:	000bb583          	ld	a1,0(s7)
 80e:	855a                	mv	a0,s6
 810:	de9ff0ef          	jal	5f8 <printint>
        i += 2;
 814:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 816:	8ba6                	mv	s7,s1
      state = 0;
 818:	4981                	li	s3,0
        i += 2;
 81a:	b5c1                	j	6da <vprintf+0x44>
 81c:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 81e:	008b8793          	addi	a5,s7,8
 822:	8cbe                	mv	s9,a5
 824:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 828:	03000593          	li	a1,48
 82c:	855a                	mv	a0,s6
 82e:	dadff0ef          	jal	5da <putc>
  putc(fd, 'x');
 832:	07800593          	li	a1,120
 836:	855a                	mv	a0,s6
 838:	da3ff0ef          	jal	5da <putc>
 83c:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 83e:	00000b97          	auipc	s7,0x0
 842:	64ab8b93          	addi	s7,s7,1610 # e88 <digits>
 846:	03c9d793          	srli	a5,s3,0x3c
 84a:	97de                	add	a5,a5,s7
 84c:	0007c583          	lbu	a1,0(a5)
 850:	855a                	mv	a0,s6
 852:	d89ff0ef          	jal	5da <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 856:	0992                	slli	s3,s3,0x4
 858:	34fd                	addiw	s1,s1,-1
 85a:	f4f5                	bnez	s1,846 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 85c:	8be6                	mv	s7,s9
      state = 0;
 85e:	4981                	li	s3,0
 860:	6ca2                	ld	s9,8(sp)
 862:	bda5                	j	6da <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 864:	008b8493          	addi	s1,s7,8
 868:	000bc583          	lbu	a1,0(s7)
 86c:	855a                	mv	a0,s6
 86e:	d6dff0ef          	jal	5da <putc>
 872:	8ba6                	mv	s7,s1
      state = 0;
 874:	4981                	li	s3,0
 876:	b595                	j	6da <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 878:	008b8993          	addi	s3,s7,8
 87c:	000bb483          	ld	s1,0(s7)
 880:	cc91                	beqz	s1,89c <vprintf+0x206>
        for (; *s; s++)
 882:	0004c583          	lbu	a1,0(s1)
 886:	c985                	beqz	a1,8b6 <vprintf+0x220>
          putc(fd, *s);
 888:	855a                	mv	a0,s6
 88a:	d51ff0ef          	jal	5da <putc>
        for (; *s; s++)
 88e:	0485                	addi	s1,s1,1
 890:	0004c583          	lbu	a1,0(s1)
 894:	f9f5                	bnez	a1,888 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 896:	8bce                	mv	s7,s3
      state = 0;
 898:	4981                	li	s3,0
 89a:	b581                	j	6da <vprintf+0x44>
          s = "(null)";
 89c:	00000497          	auipc	s1,0x0
 8a0:	5e448493          	addi	s1,s1,1508 # e80 <malloc+0x448>
        for (; *s; s++)
 8a4:	02800593          	li	a1,40
 8a8:	b7c5                	j	888 <vprintf+0x1f2>
        putc(fd, '%');
 8aa:	85be                	mv	a1,a5
 8ac:	855a                	mv	a0,s6
 8ae:	d2dff0ef          	jal	5da <putc>
      state = 0;
 8b2:	4981                	li	s3,0
 8b4:	b51d                	j	6da <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 8b6:	8bce                	mv	s7,s3
      state = 0;
 8b8:	4981                	li	s3,0
 8ba:	b505                	j	6da <vprintf+0x44>
 8bc:	6906                	ld	s2,64(sp)
 8be:	79e2                	ld	s3,56(sp)
 8c0:	7a42                	ld	s4,48(sp)
 8c2:	7aa2                	ld	s5,40(sp)
 8c4:	7b02                	ld	s6,32(sp)
 8c6:	6be2                	ld	s7,24(sp)
 8c8:	6c42                	ld	s8,16(sp)
    }
  }
}
 8ca:	60e6                	ld	ra,88(sp)
 8cc:	6446                	ld	s0,80(sp)
 8ce:	64a6                	ld	s1,72(sp)
 8d0:	6125                	addi	sp,sp,96
 8d2:	8082                	ret
      if (c0 == 'd') {
 8d4:	06400713          	li	a4,100
 8d8:	e4e78fe3          	beq	a5,a4,736 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 8dc:	f9478693          	addi	a3,a5,-108
 8e0:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 8e4:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 8e6:	4701                	li	a4,0
      } else if (c0 == 'u') {
 8e8:	07500513          	li	a0,117
 8ec:	e8a78ce3          	beq	a5,a0,784 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 8f0:	f8b60513          	addi	a0,a2,-117
 8f4:	e119                	bnez	a0,8fa <vprintf+0x264>
 8f6:	ea0693e3          	bnez	a3,79c <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 8fa:	f8b58513          	addi	a0,a1,-117
 8fe:	e119                	bnez	a0,904 <vprintf+0x26e>
 900:	ea071be3          	bnez	a4,7b6 <vprintf+0x120>
      } else if (c0 == 'x') {
 904:	07800513          	li	a0,120
 908:	eca784e3          	beq	a5,a0,7d0 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 90c:	f8860613          	addi	a2,a2,-120
 910:	e219                	bnez	a2,916 <vprintf+0x280>
 912:	ec069be3          	bnez	a3,7e8 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 916:	f8858593          	addi	a1,a1,-120
 91a:	e199                	bnez	a1,920 <vprintf+0x28a>
 91c:	ee0713e3          	bnez	a4,802 <vprintf+0x16c>
      } else if (c0 == 'p') {
 920:	07000713          	li	a4,112
 924:	eee78ce3          	beq	a5,a4,81c <vprintf+0x186>
      } else if (c0 == 'c') {
 928:	06300713          	li	a4,99
 92c:	f2e78ce3          	beq	a5,a4,864 <vprintf+0x1ce>
      } else if (c0 == 's') {
 930:	07300713          	li	a4,115
 934:	f4e782e3          	beq	a5,a4,878 <vprintf+0x1e2>
      } else if (c0 == '%') {
 938:	02500713          	li	a4,37
 93c:	f6e787e3          	beq	a5,a4,8aa <vprintf+0x214>
        putc(fd, '%');
 940:	02500593          	li	a1,37
 944:	855a                	mv	a0,s6
 946:	c95ff0ef          	jal	5da <putc>
        putc(fd, c0);
 94a:	85a6                	mv	a1,s1
 94c:	855a                	mv	a0,s6
 94e:	c8dff0ef          	jal	5da <putc>
      state = 0;
 952:	4981                	li	s3,0
 954:	b359                	j	6da <vprintf+0x44>

0000000000000956 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 956:	715d                	addi	sp,sp,-80
 958:	ec06                	sd	ra,24(sp)
 95a:	e822                	sd	s0,16(sp)
 95c:	1000                	addi	s0,sp,32
 95e:	e010                	sd	a2,0(s0)
 960:	e414                	sd	a3,8(s0)
 962:	e818                	sd	a4,16(s0)
 964:	ec1c                	sd	a5,24(s0)
 966:	03043023          	sd	a6,32(s0)
 96a:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 96e:	8622                	mv	a2,s0
 970:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 974:	d23ff0ef          	jal	696 <vprintf>
}
 978:	60e2                	ld	ra,24(sp)
 97a:	6442                	ld	s0,16(sp)
 97c:	6161                	addi	sp,sp,80
 97e:	8082                	ret

0000000000000980 <printf>:

void
printf(const char *fmt, ...)
{
 980:	711d                	addi	sp,sp,-96
 982:	ec06                	sd	ra,24(sp)
 984:	e822                	sd	s0,16(sp)
 986:	1000                	addi	s0,sp,32
 988:	e40c                	sd	a1,8(s0)
 98a:	e810                	sd	a2,16(s0)
 98c:	ec14                	sd	a3,24(s0)
 98e:	f018                	sd	a4,32(s0)
 990:	f41c                	sd	a5,40(s0)
 992:	03043823          	sd	a6,48(s0)
 996:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 99a:	00840613          	addi	a2,s0,8
 99e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 9a2:	85aa                	mv	a1,a0
 9a4:	4505                	li	a0,1
 9a6:	cf1ff0ef          	jal	696 <vprintf>
}
 9aa:	60e2                	ld	ra,24(sp)
 9ac:	6442                	ld	s0,16(sp)
 9ae:	6125                	addi	sp,sp,96
 9b0:	8082                	ret

00000000000009b2 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 9b2:	1141                	addi	sp,sp,-16
 9b4:	e406                	sd	ra,8(sp)
 9b6:	e022                	sd	s0,0(sp)
 9b8:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 9ba:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9be:	00001797          	auipc	a5,0x1
 9c2:	6427b783          	ld	a5,1602(a5) # 2000 <freep>
 9c6:	a039                	j	9d4 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9c8:	6398                	ld	a4,0(a5)
 9ca:	00e7e463          	bltu	a5,a4,9d2 <free+0x20>
 9ce:	00e6ea63          	bltu	a3,a4,9e2 <free+0x30>
{
 9d2:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9d4:	fed7fae3          	bgeu	a5,a3,9c8 <free+0x16>
 9d8:	6398                	ld	a4,0(a5)
 9da:	00e6e463          	bltu	a3,a4,9e2 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9de:	fee7eae3          	bltu	a5,a4,9d2 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 9e2:	ff852583          	lw	a1,-8(a0)
 9e6:	6390                	ld	a2,0(a5)
 9e8:	02059813          	slli	a6,a1,0x20
 9ec:	01c85713          	srli	a4,a6,0x1c
 9f0:	9736                	add	a4,a4,a3
 9f2:	02e60563          	beq	a2,a4,a1c <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 9f6:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 9fa:	4790                	lw	a2,8(a5)
 9fc:	02061593          	slli	a1,a2,0x20
 a00:	01c5d713          	srli	a4,a1,0x1c
 a04:	973e                	add	a4,a4,a5
 a06:	02e68263          	beq	a3,a4,a2a <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 a0a:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 a0c:	00001717          	auipc	a4,0x1
 a10:	5ef73a23          	sd	a5,1524(a4) # 2000 <freep>
}
 a14:	60a2                	ld	ra,8(sp)
 a16:	6402                	ld	s0,0(sp)
 a18:	0141                	addi	sp,sp,16
 a1a:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 a1c:	4618                	lw	a4,8(a2)
 a1e:	9f2d                	addw	a4,a4,a1
 a20:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 a24:	6398                	ld	a4,0(a5)
 a26:	6310                	ld	a2,0(a4)
 a28:	b7f9                	j	9f6 <free+0x44>
    p->s.size += bp->s.size;
 a2a:	ff852703          	lw	a4,-8(a0)
 a2e:	9f31                	addw	a4,a4,a2
 a30:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 a32:	ff053683          	ld	a3,-16(a0)
 a36:	bfd1                	j	a0a <free+0x58>

0000000000000a38 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 a38:	7139                	addi	sp,sp,-64
 a3a:	fc06                	sd	ra,56(sp)
 a3c:	f822                	sd	s0,48(sp)
 a3e:	f04a                	sd	s2,32(sp)
 a40:	ec4e                	sd	s3,24(sp)
 a42:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 a44:	02051993          	slli	s3,a0,0x20
 a48:	0209d993          	srli	s3,s3,0x20
 a4c:	09bd                	addi	s3,s3,15
 a4e:	0049d993          	srli	s3,s3,0x4
 a52:	2985                	addiw	s3,s3,1
 a54:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 a56:	00001517          	auipc	a0,0x1
 a5a:	5aa53503          	ld	a0,1450(a0) # 2000 <freep>
 a5e:	c905                	beqz	a0,a8e <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 a60:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 a62:	4798                	lw	a4,8(a5)
 a64:	09377663          	bgeu	a4,s3,af0 <malloc+0xb8>
 a68:	f426                	sd	s1,40(sp)
 a6a:	e852                	sd	s4,16(sp)
 a6c:	e456                	sd	s5,8(sp)
 a6e:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 a70:	8a4e                	mv	s4,s3
 a72:	6705                	lui	a4,0x1
 a74:	00e9f363          	bgeu	s3,a4,a7a <malloc+0x42>
 a78:	6a05                	lui	s4,0x1
 a7a:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 a7e:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 a82:	00001497          	auipc	s1,0x1
 a86:	57e48493          	addi	s1,s1,1406 # 2000 <freep>
  if (p == SBRK_ERROR)
 a8a:	5afd                	li	s5,-1
 a8c:	a83d                	j	aca <malloc+0x92>
 a8e:	f426                	sd	s1,40(sp)
 a90:	e852                	sd	s4,16(sp)
 a92:	e456                	sd	s5,8(sp)
 a94:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 a96:	00001797          	auipc	a5,0x1
 a9a:	57a78793          	addi	a5,a5,1402 # 2010 <base>
 a9e:	00001717          	auipc	a4,0x1
 aa2:	56f73123          	sd	a5,1378(a4) # 2000 <freep>
 aa6:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 aa8:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 aac:	b7d1                	j	a70 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 aae:	6398                	ld	a4,0(a5)
 ab0:	e118                	sd	a4,0(a0)
 ab2:	a899                	j	b08 <malloc+0xd0>
  hp->s.size = nu;
 ab4:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 ab8:	0541                	addi	a0,a0,16
 aba:	ef9ff0ef          	jal	9b2 <free>
  return freep;
 abe:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 ac0:	c125                	beqz	a0,b20 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 ac2:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 ac4:	4798                	lw	a4,8(a5)
 ac6:	03277163          	bgeu	a4,s2,ae8 <malloc+0xb0>
    if (p == freep)
 aca:	6098                	ld	a4,0(s1)
 acc:	853e                	mv	a0,a5
 ace:	fef71ae3          	bne	a4,a5,ac2 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 ad2:	8552                	mv	a0,s4
 ad4:	a1bff0ef          	jal	4ee <sbrk>
  if (p == SBRK_ERROR)
 ad8:	fd551ee3          	bne	a0,s5,ab4 <malloc+0x7c>
        return 0;
 adc:	4501                	li	a0,0
 ade:	74a2                	ld	s1,40(sp)
 ae0:	6a42                	ld	s4,16(sp)
 ae2:	6aa2                	ld	s5,8(sp)
 ae4:	6b02                	ld	s6,0(sp)
 ae6:	a03d                	j	b14 <malloc+0xdc>
 ae8:	74a2                	ld	s1,40(sp)
 aea:	6a42                	ld	s4,16(sp)
 aec:	6aa2                	ld	s5,8(sp)
 aee:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 af0:	fae90fe3          	beq	s2,a4,aae <malloc+0x76>
        p->s.size -= nunits;
 af4:	4137073b          	subw	a4,a4,s3
 af8:	c798                	sw	a4,8(a5)
        p += p->s.size;
 afa:	02071693          	slli	a3,a4,0x20
 afe:	01c6d713          	srli	a4,a3,0x1c
 b02:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 b04:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 b08:	00001717          	auipc	a4,0x1
 b0c:	4ea73c23          	sd	a0,1272(a4) # 2000 <freep>
      return (void *)(p + 1);
 b10:	01078513          	addi	a0,a5,16
  }
}
 b14:	70e2                	ld	ra,56(sp)
 b16:	7442                	ld	s0,48(sp)
 b18:	7902                	ld	s2,32(sp)
 b1a:	69e2                	ld	s3,24(sp)
 b1c:	6121                	addi	sp,sp,64
 b1e:	8082                	ret
 b20:	74a2                	ld	s1,40(sp)
 b22:	6a42                	ld	s4,16(sp)
 b24:	6aa2                	ld	s5,8(sp)
 b26:	6b02                	ld	s6,0(sp)
 b28:	b7f5                	j	b14 <malloc+0xdc>
