
user/_iotest:     formato del fichero elf64-littleriscv


Desensamblado de la sección .text:

0000000000000000 <main>:
#include "kernel/types.h"
#include "kernel/fcntl.h"
#include "user/user.h"


int main() {
   0:	b6010113          	addi	sp,sp,-1184
   4:	48113c23          	sd	ra,1176(sp)
   8:	48813823          	sd	s0,1168(sp)
   c:	48913423          	sd	s1,1160(sp)
  10:	49213023          	sd	s2,1152(sp)
  14:	47313c23          	sd	s3,1144(sp)
  18:	47413823          	sd	s4,1136(sp)
  1c:	47513423          	sd	s5,1128(sp)
  20:	47613023          	sd	s6,1120(sp)
  24:	45713c23          	sd	s7,1112(sp)
  28:	45813823          	sd	s8,1104(sp)
  2c:	45913423          	sd	s9,1096(sp)
  30:	45a13023          	sd	s10,1088(sp)
  34:	43b13c23          	sd	s11,1080(sp)
  38:	4a010413          	addi	s0,sp,1184
    char buffer[1024];
    int tamanos[] = {1, 128, 1024};
  3c:	4785                	li	a5,1
  3e:	b8f42023          	sw	a5,-1152(s0)
  42:	08000793          	li	a5,128
  46:	b8f42223          	sw	a5,-1148(s0)
  4a:	40000793          	li	a5,1024
  4e:	b8f42423          	sw	a5,-1144(s0)
    int fd, tam, inicio;
    int escrituras, lecturas;
    int tiempoEscritura, tiempoLectura;


    memset(buffer, 'A', sizeof(buffer));
  52:	863e                	mv	a2,a5
  54:	04100593          	li	a1,65
  58:	b9040513          	addi	a0,s0,-1136
  5c:	220000ef          	jal	27c <memset>


    for (int i = 0; i < 3; i++) {
  60:	b8040c93          	addi	s9,s0,-1152
        tam = tamanos[i];
	printf("\nProbando buffer de %d bytes\n", tam);
  64:	00001d97          	auipc	s11,0x1
  68:	a4cd8d93          	addi	s11,s11,-1460 # ab0 <malloc+0xf4>
        escrituras = 0;
        lecturas = 0;


        fd = open("iotest.tmp", O_CREATE | O_WRONLY | O_TRUNC);
  6c:	60100d13          	li	s10,1537
        tam = tamanos[i];
  70:	000ca483          	lw	s1,0(s9)
	printf("\nProbando buffer de %d bytes\n", tam);
  74:	85a6                	mv	a1,s1
  76:	856e                	mv	a0,s11
  78:	08d000ef          	jal	904 <printf>
        fd = open("iotest.tmp", O_CREATE | O_WRONLY | O_TRUNC);
  7c:	85ea                	mv	a1,s10
  7e:	00001517          	auipc	a0,0x1
  82:	a5a50513          	addi	a0,a0,-1446 # ad8 <malloc+0x11c>
  86:	460000ef          	jal	4e6 <open>
  8a:	8aaa                	mv	s5,a0


        if (fd < 0) {
  8c:	10054863          	bltz	a0,19c <main+0x19c>
            printf("Error al crear el archivo\n");
            exit(1);
        }


        inicio = uptime();
  90:	4ae000ef          	jal	53e <uptime>
  94:	b6a43c23          	sd	a0,-1160(s0)


        for (int j = 0; j < total; j += tam) {
  98:	4981                	li	s3,0
        escrituras = 0;
  9a:	4a01                	li	s4,0
            if (write(fd, buffer, tam) != tam) {
  9c:	b9040b13          	addi	s6,s0,-1136
        for (int j = 0; j < total; j += tam) {
  a0:	6bc1                	lui	s7,0x10
            if (write(fd, buffer, tam) != tam) {
  a2:	8626                	mv	a2,s1
  a4:	85da                	mv	a1,s6
  a6:	8556                	mv	a0,s5
  a8:	41e000ef          	jal	4c6 <write>
  ac:	10951163          	bne	a0,s1,1ae <main+0x1ae>
                printf("Error de escritura\n");
                close(fd);
                exit(1);
            }
            escrituras++;
  b0:	001a091b          	addiw	s2,s4,1
  b4:	8a4a                	mv	s4,s2
        for (int j = 0; j < total; j += tam) {
  b6:	013489bb          	addw	s3,s1,s3
  ba:	ff79c4e3          	blt	s3,s7,a2 <main+0xa2>
        }


        tiempoEscritura = uptime() - inicio;
  be:	480000ef          	jal	53e <uptime>
  c2:	b6a43823          	sd	a0,-1168(s0)
        close(fd);
  c6:	8556                	mv	a0,s5
  c8:	406000ef          	jal	4ce <close>


        fd = open("iotest.tmp", O_RDONLY);
  cc:	4581                	li	a1,0
  ce:	00001517          	auipc	a0,0x1
  d2:	a0a50513          	addi	a0,a0,-1526 # ad8 <malloc+0x11c>
  d6:	410000ef          	jal	4e6 <open>
  da:	8b2a                	mv	s6,a0


        if (fd < 0) {
  dc:	0e054563          	bltz	a0,1c6 <main+0x1c6>
            printf("Error al abrir el archivo\n");
            exit(1);
        }


        inicio = uptime();
  e0:	45e000ef          	jal	53e <uptime>
  e4:	b6a43423          	sd	a0,-1176(s0)


        for (int j = 0; j < total; j += tam) {
  e8:	4981                	li	s3,0
        lecturas = 0;
  ea:	4a01                	li	s4,0
            if (read(fd, buffer, tam) != tam) {
  ec:	b9040b93          	addi	s7,s0,-1136
        for (int j = 0; j < total; j += tam) {
  f0:	6c41                	lui	s8,0x10
            if (read(fd, buffer, tam) != tam) {
  f2:	8626                	mv	a2,s1
  f4:	85de                	mv	a1,s7
  f6:	855a                	mv	a0,s6
  f8:	3c6000ef          	jal	4be <read>
  fc:	0c951e63          	bne	a0,s1,1d8 <main+0x1d8>
                printf("Error de lectura\n");
                close(fd);
                exit(1);
            }
            lecturas++;
 100:	001a0a9b          	addiw	s5,s4,1
 104:	8a56                	mv	s4,s5
        for (int j = 0; j < total; j += tam) {
 106:	013489bb          	addw	s3,s1,s3
 10a:	ff89c4e3          	blt	s3,s8,f2 <main+0xf2>
        tiempoEscritura = uptime() - inicio;
 10e:	b7043783          	ld	a5,-1168(s0)
 112:	b7843703          	ld	a4,-1160(s0)
 116:	40e789bb          	subw	s3,a5,a4
        }


        tiempoLectura = uptime() - inicio;
 11a:	424000ef          	jal	53e <uptime>
 11e:	b6843783          	ld	a5,-1176(s0)
 122:	40f50a3b          	subw	s4,a0,a5
        close(fd);
 126:	855a                	mv	a0,s6
 128:	3a6000ef          	jal	4ce <close>


        printf("\nBuffer: %d bytes\n", tam);
 12c:	85a6                	mv	a1,s1
 12e:	00001517          	auipc	a0,0x1
 132:	a2a50513          	addi	a0,a0,-1494 # b58 <malloc+0x19c>
 136:	7ce000ef          	jal	904 <printf>
        printf("Datos: %d bytes\n", total);
 13a:	65c1                	lui	a1,0x10
 13c:	00001517          	auipc	a0,0x1
 140:	a3450513          	addi	a0,a0,-1484 # b70 <malloc+0x1b4>
 144:	7c0000ef          	jal	904 <printf>
        printf("Escrituras: %d\n", escrituras);
 148:	85ca                	mv	a1,s2
 14a:	00001517          	auipc	a0,0x1
 14e:	a3e50513          	addi	a0,a0,-1474 # b88 <malloc+0x1cc>
 152:	7b2000ef          	jal	904 <printf>
        printf("Lecturas: %d\n", lecturas);
 156:	85d6                	mv	a1,s5
 158:	00001517          	auipc	a0,0x1
 15c:	a4050513          	addi	a0,a0,-1472 # b98 <malloc+0x1dc>
 160:	7a4000ef          	jal	904 <printf>
        printf("Tiempo de escritura: %d ticks\n", tiempoEscritura);
 164:	85ce                	mv	a1,s3
 166:	00001517          	auipc	a0,0x1
 16a:	a4250513          	addi	a0,a0,-1470 # ba8 <malloc+0x1ec>
 16e:	796000ef          	jal	904 <printf>
        printf("Tiempo de lectura: %d ticks\n", tiempoLectura);
 172:	85d2                	mv	a1,s4
 174:	00001517          	auipc	a0,0x1
 178:	a5450513          	addi	a0,a0,-1452 # bc8 <malloc+0x20c>
 17c:	788000ef          	jal	904 <printf>


        unlink("iotest.tmp");
 180:	00001517          	auipc	a0,0x1
 184:	95850513          	addi	a0,a0,-1704 # ad8 <malloc+0x11c>
 188:	36e000ef          	jal	4f6 <unlink>
    for (int i = 0; i < 3; i++) {
 18c:	0c91                	addi	s9,s9,4
 18e:	b8c40793          	addi	a5,s0,-1140
 192:	ed979fe3          	bne	a5,s9,70 <main+0x70>
    }


    exit(0);
 196:	4501                	li	a0,0
 198:	30e000ef          	jal	4a6 <exit>
            printf("Error al crear el archivo\n");
 19c:	00001517          	auipc	a0,0x1
 1a0:	94c50513          	addi	a0,a0,-1716 # ae8 <malloc+0x12c>
 1a4:	760000ef          	jal	904 <printf>
            exit(1);
 1a8:	4505                	li	a0,1
 1aa:	2fc000ef          	jal	4a6 <exit>
                printf("Error de escritura\n");
 1ae:	00001517          	auipc	a0,0x1
 1b2:	95a50513          	addi	a0,a0,-1702 # b08 <malloc+0x14c>
 1b6:	74e000ef          	jal	904 <printf>
                close(fd);
 1ba:	8556                	mv	a0,s5
 1bc:	312000ef          	jal	4ce <close>
                exit(1);
 1c0:	4505                	li	a0,1
 1c2:	2e4000ef          	jal	4a6 <exit>
            printf("Error al abrir el archivo\n");
 1c6:	00001517          	auipc	a0,0x1
 1ca:	95a50513          	addi	a0,a0,-1702 # b20 <malloc+0x164>
 1ce:	736000ef          	jal	904 <printf>
            exit(1);
 1d2:	4505                	li	a0,1
 1d4:	2d2000ef          	jal	4a6 <exit>
                printf("Error de lectura\n");
 1d8:	00001517          	auipc	a0,0x1
 1dc:	96850513          	addi	a0,a0,-1688 # b40 <malloc+0x184>
 1e0:	724000ef          	jal	904 <printf>
                close(fd);
 1e4:	855a                	mv	a0,s6
 1e6:	2e8000ef          	jal	4ce <close>
                exit(1);
 1ea:	4505                	li	a0,1
 1ec:	2ba000ef          	jal	4a6 <exit>

00000000000001f0 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 1f0:	1141                	addi	sp,sp,-16
 1f2:	e406                	sd	ra,8(sp)
 1f4:	e022                	sd	s0,0(sp)
 1f6:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 1f8:	e09ff0ef          	jal	0 <main>
  exit(r);
 1fc:	2aa000ef          	jal	4a6 <exit>

0000000000000200 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 200:	1141                	addi	sp,sp,-16
 202:	e406                	sd	ra,8(sp)
 204:	e022                	sd	s0,0(sp)
 206:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 208:	87aa                	mv	a5,a0
 20a:	0585                	addi	a1,a1,1 # 10001 <base+0xdff1>
 20c:	0785                	addi	a5,a5,1
 20e:	fff5c703          	lbu	a4,-1(a1)
 212:	fee78fa3          	sb	a4,-1(a5)
 216:	fb75                	bnez	a4,20a <strcpy+0xa>
    ;
  return os;
}
 218:	60a2                	ld	ra,8(sp)
 21a:	6402                	ld	s0,0(sp)
 21c:	0141                	addi	sp,sp,16
 21e:	8082                	ret

0000000000000220 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 220:	1141                	addi	sp,sp,-16
 222:	e406                	sd	ra,8(sp)
 224:	e022                	sd	s0,0(sp)
 226:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 228:	00054783          	lbu	a5,0(a0)
 22c:	cb91                	beqz	a5,240 <strcmp+0x20>
 22e:	0005c703          	lbu	a4,0(a1)
 232:	00f71763          	bne	a4,a5,240 <strcmp+0x20>
    p++, q++;
 236:	0505                	addi	a0,a0,1
 238:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 23a:	00054783          	lbu	a5,0(a0)
 23e:	fbe5                	bnez	a5,22e <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 240:	0005c503          	lbu	a0,0(a1)
}
 244:	40a7853b          	subw	a0,a5,a0
 248:	60a2                	ld	ra,8(sp)
 24a:	6402                	ld	s0,0(sp)
 24c:	0141                	addi	sp,sp,16
 24e:	8082                	ret

0000000000000250 <strlen>:

uint
strlen(const char *s)
{
 250:	1141                	addi	sp,sp,-16
 252:	e406                	sd	ra,8(sp)
 254:	e022                	sd	s0,0(sp)
 256:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 258:	00054783          	lbu	a5,0(a0)
 25c:	cf91                	beqz	a5,278 <strlen+0x28>
 25e:	00150793          	addi	a5,a0,1
 262:	86be                	mv	a3,a5
 264:	0785                	addi	a5,a5,1
 266:	fff7c703          	lbu	a4,-1(a5)
 26a:	ff65                	bnez	a4,262 <strlen+0x12>
 26c:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 270:	60a2                	ld	ra,8(sp)
 272:	6402                	ld	s0,0(sp)
 274:	0141                	addi	sp,sp,16
 276:	8082                	ret
  for (n = 0; s[n]; n++)
 278:	4501                	li	a0,0
 27a:	bfdd                	j	270 <strlen+0x20>

000000000000027c <memset>:

void *
memset(void *dst, int c, uint n)
{
 27c:	1141                	addi	sp,sp,-16
 27e:	e406                	sd	ra,8(sp)
 280:	e022                	sd	s0,0(sp)
 282:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 284:	ca19                	beqz	a2,29a <memset+0x1e>
 286:	87aa                	mv	a5,a0
 288:	1602                	slli	a2,a2,0x20
 28a:	9201                	srli	a2,a2,0x20
 28c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 290:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 294:	0785                	addi	a5,a5,1
 296:	fee79de3          	bne	a5,a4,290 <memset+0x14>
  }
  return dst;
}
 29a:	60a2                	ld	ra,8(sp)
 29c:	6402                	ld	s0,0(sp)
 29e:	0141                	addi	sp,sp,16
 2a0:	8082                	ret

00000000000002a2 <strchr>:

char *
strchr(const char *s, char c)
{
 2a2:	1141                	addi	sp,sp,-16
 2a4:	e406                	sd	ra,8(sp)
 2a6:	e022                	sd	s0,0(sp)
 2a8:	0800                	addi	s0,sp,16
  for (; *s; s++)
 2aa:	00054783          	lbu	a5,0(a0)
 2ae:	cf81                	beqz	a5,2c6 <strchr+0x24>
    if (*s == c)
 2b0:	00f58763          	beq	a1,a5,2be <strchr+0x1c>
  for (; *s; s++)
 2b4:	0505                	addi	a0,a0,1
 2b6:	00054783          	lbu	a5,0(a0)
 2ba:	fbfd                	bnez	a5,2b0 <strchr+0xe>
      return (char *)s;
  return 0;
 2bc:	4501                	li	a0,0
}
 2be:	60a2                	ld	ra,8(sp)
 2c0:	6402                	ld	s0,0(sp)
 2c2:	0141                	addi	sp,sp,16
 2c4:	8082                	ret
  return 0;
 2c6:	4501                	li	a0,0
 2c8:	bfdd                	j	2be <strchr+0x1c>

00000000000002ca <gets>:

char *
gets(char *buf, int max)
{
 2ca:	711d                	addi	sp,sp,-96
 2cc:	ec86                	sd	ra,88(sp)
 2ce:	e8a2                	sd	s0,80(sp)
 2d0:	e4a6                	sd	s1,72(sp)
 2d2:	e0ca                	sd	s2,64(sp)
 2d4:	fc4e                	sd	s3,56(sp)
 2d6:	f852                	sd	s4,48(sp)
 2d8:	f456                	sd	s5,40(sp)
 2da:	f05a                	sd	s6,32(sp)
 2dc:	ec5e                	sd	s7,24(sp)
 2de:	e862                	sd	s8,16(sp)
 2e0:	1080                	addi	s0,sp,96
 2e2:	8baa                	mv	s7,a0
 2e4:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 2e6:	892a                	mv	s2,a0
 2e8:	4481                	li	s1,0
    cc = read(0, &c, 1);
 2ea:	faf40b13          	addi	s6,s0,-81
 2ee:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 2f0:	8c26                	mv	s8,s1
 2f2:	0014899b          	addiw	s3,s1,1
 2f6:	84ce                	mv	s1,s3
 2f8:	0349d463          	bge	s3,s4,320 <gets+0x56>
    cc = read(0, &c, 1);
 2fc:	8656                	mv	a2,s5
 2fe:	85da                	mv	a1,s6
 300:	4501                	li	a0,0
 302:	1bc000ef          	jal	4be <read>
    if (cc < 1)
 306:	00a05d63          	blez	a0,320 <gets+0x56>
      break;
    buf[i++] = c;
 30a:	faf44783          	lbu	a5,-81(s0)
 30e:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 312:	0905                	addi	s2,s2,1
 314:	ff678713          	addi	a4,a5,-10
 318:	c319                	beqz	a4,31e <gets+0x54>
 31a:	17cd                	addi	a5,a5,-13
 31c:	fbf1                	bnez	a5,2f0 <gets+0x26>
    buf[i++] = c;
 31e:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 320:	9c5e                	add	s8,s8,s7
 322:	000c0023          	sb	zero,0(s8) # 10000 <base+0xdff0>
  return buf;
}
 326:	855e                	mv	a0,s7
 328:	60e6                	ld	ra,88(sp)
 32a:	6446                	ld	s0,80(sp)
 32c:	64a6                	ld	s1,72(sp)
 32e:	6906                	ld	s2,64(sp)
 330:	79e2                	ld	s3,56(sp)
 332:	7a42                	ld	s4,48(sp)
 334:	7aa2                	ld	s5,40(sp)
 336:	7b02                	ld	s6,32(sp)
 338:	6be2                	ld	s7,24(sp)
 33a:	6c42                	ld	s8,16(sp)
 33c:	6125                	addi	sp,sp,96
 33e:	8082                	ret

0000000000000340 <stat>:

int
stat(const char *n, struct stat *st)
{
 340:	1101                	addi	sp,sp,-32
 342:	ec06                	sd	ra,24(sp)
 344:	e822                	sd	s0,16(sp)
 346:	e04a                	sd	s2,0(sp)
 348:	1000                	addi	s0,sp,32
 34a:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 34c:	4581                	li	a1,0
 34e:	198000ef          	jal	4e6 <open>
  if (fd < 0)
 352:	02054263          	bltz	a0,376 <stat+0x36>
 356:	e426                	sd	s1,8(sp)
 358:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 35a:	85ca                	mv	a1,s2
 35c:	1a2000ef          	jal	4fe <fstat>
 360:	892a                	mv	s2,a0
  close(fd);
 362:	8526                	mv	a0,s1
 364:	16a000ef          	jal	4ce <close>
  return r;
 368:	64a2                	ld	s1,8(sp)
}
 36a:	854a                	mv	a0,s2
 36c:	60e2                	ld	ra,24(sp)
 36e:	6442                	ld	s0,16(sp)
 370:	6902                	ld	s2,0(sp)
 372:	6105                	addi	sp,sp,32
 374:	8082                	ret
    return -1;
 376:	57fd                	li	a5,-1
 378:	893e                	mv	s2,a5
 37a:	bfc5                	j	36a <stat+0x2a>

000000000000037c <atoi>:

int
atoi(const char *s)
{
 37c:	1141                	addi	sp,sp,-16
 37e:	e406                	sd	ra,8(sp)
 380:	e022                	sd	s0,0(sp)
 382:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 384:	00054683          	lbu	a3,0(a0)
 388:	fd06879b          	addiw	a5,a3,-48
 38c:	0ff7f793          	zext.b	a5,a5
 390:	4625                	li	a2,9
 392:	02f66963          	bltu	a2,a5,3c4 <atoi+0x48>
 396:	872a                	mv	a4,a0
  n = 0;
 398:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 39a:	0705                	addi	a4,a4,1
 39c:	0025179b          	slliw	a5,a0,0x2
 3a0:	9fa9                	addw	a5,a5,a0
 3a2:	0017979b          	slliw	a5,a5,0x1
 3a6:	9fb5                	addw	a5,a5,a3
 3a8:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 3ac:	00074683          	lbu	a3,0(a4)
 3b0:	fd06879b          	addiw	a5,a3,-48
 3b4:	0ff7f793          	zext.b	a5,a5
 3b8:	fef671e3          	bgeu	a2,a5,39a <atoi+0x1e>
  return n;
}
 3bc:	60a2                	ld	ra,8(sp)
 3be:	6402                	ld	s0,0(sp)
 3c0:	0141                	addi	sp,sp,16
 3c2:	8082                	ret
  n = 0;
 3c4:	4501                	li	a0,0
 3c6:	bfdd                	j	3bc <atoi+0x40>

00000000000003c8 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 3c8:	1141                	addi	sp,sp,-16
 3ca:	e406                	sd	ra,8(sp)
 3cc:	e022                	sd	s0,0(sp)
 3ce:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 3d0:	02b57563          	bgeu	a0,a1,3fa <memmove+0x32>
    while (n-- > 0)
 3d4:	00c05f63          	blez	a2,3f2 <memmove+0x2a>
 3d8:	1602                	slli	a2,a2,0x20
 3da:	9201                	srli	a2,a2,0x20
 3dc:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 3e0:	872a                	mv	a4,a0
      *dst++ = *src++;
 3e2:	0585                	addi	a1,a1,1
 3e4:	0705                	addi	a4,a4,1
 3e6:	fff5c683          	lbu	a3,-1(a1)
 3ea:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 3ee:	fee79ae3          	bne	a5,a4,3e2 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 3f2:	60a2                	ld	ra,8(sp)
 3f4:	6402                	ld	s0,0(sp)
 3f6:	0141                	addi	sp,sp,16
 3f8:	8082                	ret
    while (n-- > 0)
 3fa:	fec05ce3          	blez	a2,3f2 <memmove+0x2a>
    dst += n;
 3fe:	00c50733          	add	a4,a0,a2
    src += n;
 402:	95b2                	add	a1,a1,a2
 404:	fff6079b          	addiw	a5,a2,-1
 408:	1782                	slli	a5,a5,0x20
 40a:	9381                	srli	a5,a5,0x20
 40c:	fff7c793          	not	a5,a5
 410:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 412:	15fd                	addi	a1,a1,-1
 414:	177d                	addi	a4,a4,-1
 416:	0005c683          	lbu	a3,0(a1)
 41a:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 41e:	fef71ae3          	bne	a4,a5,412 <memmove+0x4a>
 422:	bfc1                	j	3f2 <memmove+0x2a>

0000000000000424 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 424:	1141                	addi	sp,sp,-16
 426:	e406                	sd	ra,8(sp)
 428:	e022                	sd	s0,0(sp)
 42a:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 42c:	c61d                	beqz	a2,45a <memcmp+0x36>
 42e:	1602                	slli	a2,a2,0x20
 430:	9201                	srli	a2,a2,0x20
 432:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 436:	00054783          	lbu	a5,0(a0)
 43a:	0005c703          	lbu	a4,0(a1)
 43e:	00e79863          	bne	a5,a4,44e <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 442:	0505                	addi	a0,a0,1
    p2++;
 444:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 446:	fed518e3          	bne	a0,a3,436 <memcmp+0x12>
  }
  return 0;
 44a:	4501                	li	a0,0
 44c:	a019                	j	452 <memcmp+0x2e>
      return *p1 - *p2;
 44e:	40e7853b          	subw	a0,a5,a4
}
 452:	60a2                	ld	ra,8(sp)
 454:	6402                	ld	s0,0(sp)
 456:	0141                	addi	sp,sp,16
 458:	8082                	ret
  return 0;
 45a:	4501                	li	a0,0
 45c:	bfdd                	j	452 <memcmp+0x2e>

000000000000045e <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 45e:	1141                	addi	sp,sp,-16
 460:	e406                	sd	ra,8(sp)
 462:	e022                	sd	s0,0(sp)
 464:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 466:	f63ff0ef          	jal	3c8 <memmove>
}
 46a:	60a2                	ld	ra,8(sp)
 46c:	6402                	ld	s0,0(sp)
 46e:	0141                	addi	sp,sp,16
 470:	8082                	ret

0000000000000472 <sbrk>:

char *
sbrk(int n)
{
 472:	1141                	addi	sp,sp,-16
 474:	e406                	sd	ra,8(sp)
 476:	e022                	sd	s0,0(sp)
 478:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 47a:	4585                	li	a1,1
 47c:	0b2000ef          	jal	52e <sys_sbrk>
}
 480:	60a2                	ld	ra,8(sp)
 482:	6402                	ld	s0,0(sp)
 484:	0141                	addi	sp,sp,16
 486:	8082                	ret

0000000000000488 <sbrklazy>:

char *
sbrklazy(int n)
{
 488:	1141                	addi	sp,sp,-16
 48a:	e406                	sd	ra,8(sp)
 48c:	e022                	sd	s0,0(sp)
 48e:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 490:	4589                	li	a1,2
 492:	09c000ef          	jal	52e <sys_sbrk>
}
 496:	60a2                	ld	ra,8(sp)
 498:	6402                	ld	s0,0(sp)
 49a:	0141                	addi	sp,sp,16
 49c:	8082                	ret

000000000000049e <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 49e:	4885                	li	a7,1
 ecall
 4a0:	00000073          	ecall
 ret
 4a4:	8082                	ret

00000000000004a6 <exit>:
.global exit
exit:
 li a7, SYS_exit
 4a6:	4889                	li	a7,2
 ecall
 4a8:	00000073          	ecall
 ret
 4ac:	8082                	ret

00000000000004ae <wait>:
.global wait
wait:
 li a7, SYS_wait
 4ae:	488d                	li	a7,3
 ecall
 4b0:	00000073          	ecall
 ret
 4b4:	8082                	ret

00000000000004b6 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 4b6:	4891                	li	a7,4
 ecall
 4b8:	00000073          	ecall
 ret
 4bc:	8082                	ret

00000000000004be <read>:
.global read
read:
 li a7, SYS_read
 4be:	4895                	li	a7,5
 ecall
 4c0:	00000073          	ecall
 ret
 4c4:	8082                	ret

00000000000004c6 <write>:
.global write
write:
 li a7, SYS_write
 4c6:	48c1                	li	a7,16
 ecall
 4c8:	00000073          	ecall
 ret
 4cc:	8082                	ret

00000000000004ce <close>:
.global close
close:
 li a7, SYS_close
 4ce:	48d5                	li	a7,21
 ecall
 4d0:	00000073          	ecall
 ret
 4d4:	8082                	ret

00000000000004d6 <kill>:
.global kill
kill:
 li a7, SYS_kill
 4d6:	4899                	li	a7,6
 ecall
 4d8:	00000073          	ecall
 ret
 4dc:	8082                	ret

00000000000004de <exec>:
.global exec
exec:
 li a7, SYS_exec
 4de:	489d                	li	a7,7
 ecall
 4e0:	00000073          	ecall
 ret
 4e4:	8082                	ret

00000000000004e6 <open>:
.global open
open:
 li a7, SYS_open
 4e6:	48bd                	li	a7,15
 ecall
 4e8:	00000073          	ecall
 ret
 4ec:	8082                	ret

00000000000004ee <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 4ee:	48c5                	li	a7,17
 ecall
 4f0:	00000073          	ecall
 ret
 4f4:	8082                	ret

00000000000004f6 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 4f6:	48c9                	li	a7,18
 ecall
 4f8:	00000073          	ecall
 ret
 4fc:	8082                	ret

00000000000004fe <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 4fe:	48a1                	li	a7,8
 ecall
 500:	00000073          	ecall
 ret
 504:	8082                	ret

0000000000000506 <link>:
.global link
link:
 li a7, SYS_link
 506:	48cd                	li	a7,19
 ecall
 508:	00000073          	ecall
 ret
 50c:	8082                	ret

000000000000050e <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 50e:	48d1                	li	a7,20
 ecall
 510:	00000073          	ecall
 ret
 514:	8082                	ret

0000000000000516 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 516:	48a5                	li	a7,9
 ecall
 518:	00000073          	ecall
 ret
 51c:	8082                	ret

000000000000051e <dup>:
.global dup
dup:
 li a7, SYS_dup
 51e:	48a9                	li	a7,10
 ecall
 520:	00000073          	ecall
 ret
 524:	8082                	ret

0000000000000526 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 526:	48ad                	li	a7,11
 ecall
 528:	00000073          	ecall
 ret
 52c:	8082                	ret

000000000000052e <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 52e:	48b1                	li	a7,12
 ecall
 530:	00000073          	ecall
 ret
 534:	8082                	ret

0000000000000536 <pause>:
.global pause
pause:
 li a7, SYS_pause
 536:	48b5                	li	a7,13
 ecall
 538:	00000073          	ecall
 ret
 53c:	8082                	ret

000000000000053e <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 53e:	48b9                	li	a7,14
 ecall
 540:	00000073          	ecall
 ret
 544:	8082                	ret

0000000000000546 <sync>:
.global sync
sync:
 li a7, SYS_sync
 546:	48d9                	li	a7,22
 ecall
 548:	00000073          	ecall
 ret
 54c:	8082                	ret

000000000000054e <getmeminfo>:
.global getmeminfo
getmeminfo:
 li a7, SYS_getmeminfo
 54e:	48dd                	li	a7,23
 ecall
 550:	00000073          	ecall
 ret
 554:	8082                	ret

0000000000000556 <getprocs>:
.global getprocs
getprocs:
 li a7, SYS_getprocs
 556:	48e1                	li	a7,24
 ecall
 558:	00000073          	ecall
 ret
 55c:	8082                	ret

000000000000055e <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 55e:	1101                	addi	sp,sp,-32
 560:	ec06                	sd	ra,24(sp)
 562:	e822                	sd	s0,16(sp)
 564:	1000                	addi	s0,sp,32
 566:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 56a:	4605                	li	a2,1
 56c:	fef40593          	addi	a1,s0,-17
 570:	f57ff0ef          	jal	4c6 <write>
}
 574:	60e2                	ld	ra,24(sp)
 576:	6442                	ld	s0,16(sp)
 578:	6105                	addi	sp,sp,32
 57a:	8082                	ret

000000000000057c <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 57c:	715d                	addi	sp,sp,-80
 57e:	e486                	sd	ra,72(sp)
 580:	e0a2                	sd	s0,64(sp)
 582:	f84a                	sd	s2,48(sp)
 584:	f44e                	sd	s3,40(sp)
 586:	0880                	addi	s0,sp,80
 588:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 58a:	c6d1                	beqz	a3,616 <printint+0x9a>
 58c:	0805d563          	bgez	a1,616 <printint+0x9a>
    neg = 1;
    x = -xx;
 590:	40b005b3          	neg	a1,a1
    neg = 1;
 594:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 596:	fb840993          	addi	s3,s0,-72
  neg = 0;
 59a:	86ce                	mv	a3,s3
  i = 0;
 59c:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 59e:	00000817          	auipc	a6,0x0
 5a2:	65280813          	addi	a6,a6,1618 # bf0 <digits>
 5a6:	88ba                	mv	a7,a4
 5a8:	0017051b          	addiw	a0,a4,1
 5ac:	872a                	mv	a4,a0
 5ae:	02c5f7b3          	remu	a5,a1,a2
 5b2:	97c2                	add	a5,a5,a6
 5b4:	0007c783          	lbu	a5,0(a5)
 5b8:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 5bc:	87ae                	mv	a5,a1
 5be:	02c5d5b3          	divu	a1,a1,a2
 5c2:	0685                	addi	a3,a3,1
 5c4:	fec7f1e3          	bgeu	a5,a2,5a6 <printint+0x2a>
  if (neg)
 5c8:	00030c63          	beqz	t1,5e0 <printint+0x64>
    buf[i++] = '-';
 5cc:	fd050793          	addi	a5,a0,-48
 5d0:	00878533          	add	a0,a5,s0
 5d4:	02d00793          	li	a5,45
 5d8:	fef50423          	sb	a5,-24(a0)
 5dc:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 5e0:	02e05563          	blez	a4,60a <printint+0x8e>
 5e4:	fc26                	sd	s1,56(sp)
 5e6:	377d                	addiw	a4,a4,-1
 5e8:	00e984b3          	add	s1,s3,a4
 5ec:	19fd                	addi	s3,s3,-1
 5ee:	99ba                	add	s3,s3,a4
 5f0:	1702                	slli	a4,a4,0x20
 5f2:	9301                	srli	a4,a4,0x20
 5f4:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 5f8:	0004c583          	lbu	a1,0(s1)
 5fc:	854a                	mv	a0,s2
 5fe:	f61ff0ef          	jal	55e <putc>
  while (--i >= 0)
 602:	14fd                	addi	s1,s1,-1
 604:	ff349ae3          	bne	s1,s3,5f8 <printint+0x7c>
 608:	74e2                	ld	s1,56(sp)
}
 60a:	60a6                	ld	ra,72(sp)
 60c:	6406                	ld	s0,64(sp)
 60e:	7942                	ld	s2,48(sp)
 610:	79a2                	ld	s3,40(sp)
 612:	6161                	addi	sp,sp,80
 614:	8082                	ret
  neg = 0;
 616:	4301                	li	t1,0
 618:	bfbd                	j	596 <printint+0x1a>

000000000000061a <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 61a:	711d                	addi	sp,sp,-96
 61c:	ec86                	sd	ra,88(sp)
 61e:	e8a2                	sd	s0,80(sp)
 620:	e4a6                	sd	s1,72(sp)
 622:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 624:	0005c483          	lbu	s1,0(a1)
 628:	22048363          	beqz	s1,84e <vprintf+0x234>
 62c:	e0ca                	sd	s2,64(sp)
 62e:	fc4e                	sd	s3,56(sp)
 630:	f852                	sd	s4,48(sp)
 632:	f456                	sd	s5,40(sp)
 634:	f05a                	sd	s6,32(sp)
 636:	ec5e                	sd	s7,24(sp)
 638:	e862                	sd	s8,16(sp)
 63a:	8b2a                	mv	s6,a0
 63c:	8a2e                	mv	s4,a1
 63e:	8bb2                	mv	s7,a2
  state = 0;
 640:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 642:	4901                	li	s2,0
 644:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 646:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 64a:	06400c13          	li	s8,100
 64e:	a00d                	j	670 <vprintf+0x56>
        putc(fd, c0);
 650:	85a6                	mv	a1,s1
 652:	855a                	mv	a0,s6
 654:	f0bff0ef          	jal	55e <putc>
 658:	a019                	j	65e <vprintf+0x44>
    } else if (state == '%') {
 65a:	03598363          	beq	s3,s5,680 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 65e:	0019079b          	addiw	a5,s2,1
 662:	893e                	mv	s2,a5
 664:	873e                	mv	a4,a5
 666:	97d2                	add	a5,a5,s4
 668:	0007c483          	lbu	s1,0(a5)
 66c:	1c048a63          	beqz	s1,840 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 670:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 674:	fe0993e3          	bnez	s3,65a <vprintf+0x40>
      if (c0 == '%') {
 678:	fd579ce3          	bne	a5,s5,650 <vprintf+0x36>
        state = '%';
 67c:	89be                	mv	s3,a5
 67e:	b7c5                	j	65e <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 680:	00ea06b3          	add	a3,s4,a4
 684:	0016c603          	lbu	a2,1(a3)
      if (c1)
 688:	1c060863          	beqz	a2,858 <vprintf+0x23e>
      if (c0 == 'd') {
 68c:	03878763          	beq	a5,s8,6ba <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 690:	f9478693          	addi	a3,a5,-108
 694:	0016b693          	seqz	a3,a3
 698:	f9c60593          	addi	a1,a2,-100
 69c:	e99d                	bnez	a1,6d2 <vprintf+0xb8>
 69e:	ca95                	beqz	a3,6d2 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6a0:	008b8493          	addi	s1,s7,8 # 10008 <base+0xdff8>
 6a4:	4685                	li	a3,1
 6a6:	4629                	li	a2,10
 6a8:	000bb583          	ld	a1,0(s7)
 6ac:	855a                	mv	a0,s6
 6ae:	ecfff0ef          	jal	57c <printint>
        i += 1;
 6b2:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 6b4:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 6b6:	4981                	li	s3,0
 6b8:	b75d                	j	65e <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 6ba:	008b8493          	addi	s1,s7,8
 6be:	4685                	li	a3,1
 6c0:	4629                	li	a2,10
 6c2:	000ba583          	lw	a1,0(s7)
 6c6:	855a                	mv	a0,s6
 6c8:	eb5ff0ef          	jal	57c <printint>
 6cc:	8ba6                	mv	s7,s1
      state = 0;
 6ce:	4981                	li	s3,0
 6d0:	b779                	j	65e <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 6d2:	9752                	add	a4,a4,s4
 6d4:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 6d8:	f9460713          	addi	a4,a2,-108
 6dc:	00173713          	seqz	a4,a4
 6e0:	8f75                	and	a4,a4,a3
 6e2:	f9c58513          	addi	a0,a1,-100
 6e6:	18051363          	bnez	a0,86c <vprintf+0x252>
 6ea:	18070163          	beqz	a4,86c <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6ee:	008b8493          	addi	s1,s7,8
 6f2:	4685                	li	a3,1
 6f4:	4629                	li	a2,10
 6f6:	000bb583          	ld	a1,0(s7)
 6fa:	855a                	mv	a0,s6
 6fc:	e81ff0ef          	jal	57c <printint>
        i += 2;
 700:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 702:	8ba6                	mv	s7,s1
      state = 0;
 704:	4981                	li	s3,0
        i += 2;
 706:	bfa1                	j	65e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 708:	008b8493          	addi	s1,s7,8
 70c:	4681                	li	a3,0
 70e:	4629                	li	a2,10
 710:	000be583          	lwu	a1,0(s7)
 714:	855a                	mv	a0,s6
 716:	e67ff0ef          	jal	57c <printint>
 71a:	8ba6                	mv	s7,s1
      state = 0;
 71c:	4981                	li	s3,0
 71e:	b781                	j	65e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 720:	008b8493          	addi	s1,s7,8
 724:	4681                	li	a3,0
 726:	4629                	li	a2,10
 728:	000bb583          	ld	a1,0(s7)
 72c:	855a                	mv	a0,s6
 72e:	e4fff0ef          	jal	57c <printint>
        i += 1;
 732:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 734:	8ba6                	mv	s7,s1
      state = 0;
 736:	4981                	li	s3,0
 738:	b71d                	j	65e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 73a:	008b8493          	addi	s1,s7,8
 73e:	4681                	li	a3,0
 740:	4629                	li	a2,10
 742:	000bb583          	ld	a1,0(s7)
 746:	855a                	mv	a0,s6
 748:	e35ff0ef          	jal	57c <printint>
        i += 2;
 74c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 74e:	8ba6                	mv	s7,s1
      state = 0;
 750:	4981                	li	s3,0
        i += 2;
 752:	b731                	j	65e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 754:	008b8493          	addi	s1,s7,8
 758:	4681                	li	a3,0
 75a:	4641                	li	a2,16
 75c:	000be583          	lwu	a1,0(s7)
 760:	855a                	mv	a0,s6
 762:	e1bff0ef          	jal	57c <printint>
 766:	8ba6                	mv	s7,s1
      state = 0;
 768:	4981                	li	s3,0
 76a:	bdd5                	j	65e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 76c:	008b8493          	addi	s1,s7,8
 770:	4681                	li	a3,0
 772:	4641                	li	a2,16
 774:	000bb583          	ld	a1,0(s7)
 778:	855a                	mv	a0,s6
 77a:	e03ff0ef          	jal	57c <printint>
        i += 1;
 77e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 780:	8ba6                	mv	s7,s1
      state = 0;
 782:	4981                	li	s3,0
 784:	bde9                	j	65e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 786:	008b8493          	addi	s1,s7,8
 78a:	4681                	li	a3,0
 78c:	4641                	li	a2,16
 78e:	000bb583          	ld	a1,0(s7)
 792:	855a                	mv	a0,s6
 794:	de9ff0ef          	jal	57c <printint>
        i += 2;
 798:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 79a:	8ba6                	mv	s7,s1
      state = 0;
 79c:	4981                	li	s3,0
        i += 2;
 79e:	b5c1                	j	65e <vprintf+0x44>
 7a0:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 7a2:	008b8793          	addi	a5,s7,8
 7a6:	8cbe                	mv	s9,a5
 7a8:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 7ac:	03000593          	li	a1,48
 7b0:	855a                	mv	a0,s6
 7b2:	dadff0ef          	jal	55e <putc>
  putc(fd, 'x');
 7b6:	07800593          	li	a1,120
 7ba:	855a                	mv	a0,s6
 7bc:	da3ff0ef          	jal	55e <putc>
 7c0:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 7c2:	00000b97          	auipc	s7,0x0
 7c6:	42eb8b93          	addi	s7,s7,1070 # bf0 <digits>
 7ca:	03c9d793          	srli	a5,s3,0x3c
 7ce:	97de                	add	a5,a5,s7
 7d0:	0007c583          	lbu	a1,0(a5)
 7d4:	855a                	mv	a0,s6
 7d6:	d89ff0ef          	jal	55e <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 7da:	0992                	slli	s3,s3,0x4
 7dc:	34fd                	addiw	s1,s1,-1
 7de:	f4f5                	bnez	s1,7ca <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 7e0:	8be6                	mv	s7,s9
      state = 0;
 7e2:	4981                	li	s3,0
 7e4:	6ca2                	ld	s9,8(sp)
 7e6:	bda5                	j	65e <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 7e8:	008b8493          	addi	s1,s7,8
 7ec:	000bc583          	lbu	a1,0(s7)
 7f0:	855a                	mv	a0,s6
 7f2:	d6dff0ef          	jal	55e <putc>
 7f6:	8ba6                	mv	s7,s1
      state = 0;
 7f8:	4981                	li	s3,0
 7fa:	b595                	j	65e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 7fc:	008b8993          	addi	s3,s7,8
 800:	000bb483          	ld	s1,0(s7)
 804:	cc91                	beqz	s1,820 <vprintf+0x206>
        for (; *s; s++)
 806:	0004c583          	lbu	a1,0(s1)
 80a:	c985                	beqz	a1,83a <vprintf+0x220>
          putc(fd, *s);
 80c:	855a                	mv	a0,s6
 80e:	d51ff0ef          	jal	55e <putc>
        for (; *s; s++)
 812:	0485                	addi	s1,s1,1
 814:	0004c583          	lbu	a1,0(s1)
 818:	f9f5                	bnez	a1,80c <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 81a:	8bce                	mv	s7,s3
      state = 0;
 81c:	4981                	li	s3,0
 81e:	b581                	j	65e <vprintf+0x44>
          s = "(null)";
 820:	00000497          	auipc	s1,0x0
 824:	3c848493          	addi	s1,s1,968 # be8 <malloc+0x22c>
        for (; *s; s++)
 828:	02800593          	li	a1,40
 82c:	b7c5                	j	80c <vprintf+0x1f2>
        putc(fd, '%');
 82e:	85be                	mv	a1,a5
 830:	855a                	mv	a0,s6
 832:	d2dff0ef          	jal	55e <putc>
      state = 0;
 836:	4981                	li	s3,0
 838:	b51d                	j	65e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 83a:	8bce                	mv	s7,s3
      state = 0;
 83c:	4981                	li	s3,0
 83e:	b505                	j	65e <vprintf+0x44>
 840:	6906                	ld	s2,64(sp)
 842:	79e2                	ld	s3,56(sp)
 844:	7a42                	ld	s4,48(sp)
 846:	7aa2                	ld	s5,40(sp)
 848:	7b02                	ld	s6,32(sp)
 84a:	6be2                	ld	s7,24(sp)
 84c:	6c42                	ld	s8,16(sp)
    }
  }
}
 84e:	60e6                	ld	ra,88(sp)
 850:	6446                	ld	s0,80(sp)
 852:	64a6                	ld	s1,72(sp)
 854:	6125                	addi	sp,sp,96
 856:	8082                	ret
      if (c0 == 'd') {
 858:	06400713          	li	a4,100
 85c:	e4e78fe3          	beq	a5,a4,6ba <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 860:	f9478693          	addi	a3,a5,-108
 864:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 868:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 86a:	4701                	li	a4,0
      } else if (c0 == 'u') {
 86c:	07500513          	li	a0,117
 870:	e8a78ce3          	beq	a5,a0,708 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 874:	f8b60513          	addi	a0,a2,-117
 878:	e119                	bnez	a0,87e <vprintf+0x264>
 87a:	ea0693e3          	bnez	a3,720 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 87e:	f8b58513          	addi	a0,a1,-117
 882:	e119                	bnez	a0,888 <vprintf+0x26e>
 884:	ea071be3          	bnez	a4,73a <vprintf+0x120>
      } else if (c0 == 'x') {
 888:	07800513          	li	a0,120
 88c:	eca784e3          	beq	a5,a0,754 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 890:	f8860613          	addi	a2,a2,-120
 894:	e219                	bnez	a2,89a <vprintf+0x280>
 896:	ec069be3          	bnez	a3,76c <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 89a:	f8858593          	addi	a1,a1,-120
 89e:	e199                	bnez	a1,8a4 <vprintf+0x28a>
 8a0:	ee0713e3          	bnez	a4,786 <vprintf+0x16c>
      } else if (c0 == 'p') {
 8a4:	07000713          	li	a4,112
 8a8:	eee78ce3          	beq	a5,a4,7a0 <vprintf+0x186>
      } else if (c0 == 'c') {
 8ac:	06300713          	li	a4,99
 8b0:	f2e78ce3          	beq	a5,a4,7e8 <vprintf+0x1ce>
      } else if (c0 == 's') {
 8b4:	07300713          	li	a4,115
 8b8:	f4e782e3          	beq	a5,a4,7fc <vprintf+0x1e2>
      } else if (c0 == '%') {
 8bc:	02500713          	li	a4,37
 8c0:	f6e787e3          	beq	a5,a4,82e <vprintf+0x214>
        putc(fd, '%');
 8c4:	02500593          	li	a1,37
 8c8:	855a                	mv	a0,s6
 8ca:	c95ff0ef          	jal	55e <putc>
        putc(fd, c0);
 8ce:	85a6                	mv	a1,s1
 8d0:	855a                	mv	a0,s6
 8d2:	c8dff0ef          	jal	55e <putc>
      state = 0;
 8d6:	4981                	li	s3,0
 8d8:	b359                	j	65e <vprintf+0x44>

00000000000008da <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 8da:	715d                	addi	sp,sp,-80
 8dc:	ec06                	sd	ra,24(sp)
 8de:	e822                	sd	s0,16(sp)
 8e0:	1000                	addi	s0,sp,32
 8e2:	e010                	sd	a2,0(s0)
 8e4:	e414                	sd	a3,8(s0)
 8e6:	e818                	sd	a4,16(s0)
 8e8:	ec1c                	sd	a5,24(s0)
 8ea:	03043023          	sd	a6,32(s0)
 8ee:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 8f2:	8622                	mv	a2,s0
 8f4:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 8f8:	d23ff0ef          	jal	61a <vprintf>
}
 8fc:	60e2                	ld	ra,24(sp)
 8fe:	6442                	ld	s0,16(sp)
 900:	6161                	addi	sp,sp,80
 902:	8082                	ret

0000000000000904 <printf>:

void
printf(const char *fmt, ...)
{
 904:	711d                	addi	sp,sp,-96
 906:	ec06                	sd	ra,24(sp)
 908:	e822                	sd	s0,16(sp)
 90a:	1000                	addi	s0,sp,32
 90c:	e40c                	sd	a1,8(s0)
 90e:	e810                	sd	a2,16(s0)
 910:	ec14                	sd	a3,24(s0)
 912:	f018                	sd	a4,32(s0)
 914:	f41c                	sd	a5,40(s0)
 916:	03043823          	sd	a6,48(s0)
 91a:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 91e:	00840613          	addi	a2,s0,8
 922:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 926:	85aa                	mv	a1,a0
 928:	4505                	li	a0,1
 92a:	cf1ff0ef          	jal	61a <vprintf>
}
 92e:	60e2                	ld	ra,24(sp)
 930:	6442                	ld	s0,16(sp)
 932:	6125                	addi	sp,sp,96
 934:	8082                	ret

0000000000000936 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 936:	1141                	addi	sp,sp,-16
 938:	e406                	sd	ra,8(sp)
 93a:	e022                	sd	s0,0(sp)
 93c:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 93e:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 942:	00001797          	auipc	a5,0x1
 946:	6be7b783          	ld	a5,1726(a5) # 2000 <freep>
 94a:	a039                	j	958 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 94c:	6398                	ld	a4,0(a5)
 94e:	00e7e463          	bltu	a5,a4,956 <free+0x20>
 952:	00e6ea63          	bltu	a3,a4,966 <free+0x30>
{
 956:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 958:	fed7fae3          	bgeu	a5,a3,94c <free+0x16>
 95c:	6398                	ld	a4,0(a5)
 95e:	00e6e463          	bltu	a3,a4,966 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 962:	fee7eae3          	bltu	a5,a4,956 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 966:	ff852583          	lw	a1,-8(a0)
 96a:	6390                	ld	a2,0(a5)
 96c:	02059813          	slli	a6,a1,0x20
 970:	01c85713          	srli	a4,a6,0x1c
 974:	9736                	add	a4,a4,a3
 976:	02e60563          	beq	a2,a4,9a0 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 97a:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 97e:	4790                	lw	a2,8(a5)
 980:	02061593          	slli	a1,a2,0x20
 984:	01c5d713          	srli	a4,a1,0x1c
 988:	973e                	add	a4,a4,a5
 98a:	02e68263          	beq	a3,a4,9ae <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 98e:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 990:	00001717          	auipc	a4,0x1
 994:	66f73823          	sd	a5,1648(a4) # 2000 <freep>
}
 998:	60a2                	ld	ra,8(sp)
 99a:	6402                	ld	s0,0(sp)
 99c:	0141                	addi	sp,sp,16
 99e:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 9a0:	4618                	lw	a4,8(a2)
 9a2:	9f2d                	addw	a4,a4,a1
 9a4:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 9a8:	6398                	ld	a4,0(a5)
 9aa:	6310                	ld	a2,0(a4)
 9ac:	b7f9                	j	97a <free+0x44>
    p->s.size += bp->s.size;
 9ae:	ff852703          	lw	a4,-8(a0)
 9b2:	9f31                	addw	a4,a4,a2
 9b4:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 9b6:	ff053683          	ld	a3,-16(a0)
 9ba:	bfd1                	j	98e <free+0x58>

00000000000009bc <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 9bc:	7139                	addi	sp,sp,-64
 9be:	fc06                	sd	ra,56(sp)
 9c0:	f822                	sd	s0,48(sp)
 9c2:	f04a                	sd	s2,32(sp)
 9c4:	ec4e                	sd	s3,24(sp)
 9c6:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 9c8:	02051993          	slli	s3,a0,0x20
 9cc:	0209d993          	srli	s3,s3,0x20
 9d0:	09bd                	addi	s3,s3,15
 9d2:	0049d993          	srli	s3,s3,0x4
 9d6:	2985                	addiw	s3,s3,1
 9d8:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 9da:	00001517          	auipc	a0,0x1
 9de:	62653503          	ld	a0,1574(a0) # 2000 <freep>
 9e2:	c905                	beqz	a0,a12 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 9e4:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 9e6:	4798                	lw	a4,8(a5)
 9e8:	09377663          	bgeu	a4,s3,a74 <malloc+0xb8>
 9ec:	f426                	sd	s1,40(sp)
 9ee:	e852                	sd	s4,16(sp)
 9f0:	e456                	sd	s5,8(sp)
 9f2:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 9f4:	8a4e                	mv	s4,s3
 9f6:	6705                	lui	a4,0x1
 9f8:	00e9f363          	bgeu	s3,a4,9fe <malloc+0x42>
 9fc:	6a05                	lui	s4,0x1
 9fe:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 a02:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 a06:	00001497          	auipc	s1,0x1
 a0a:	5fa48493          	addi	s1,s1,1530 # 2000 <freep>
  if (p == SBRK_ERROR)
 a0e:	5afd                	li	s5,-1
 a10:	a83d                	j	a4e <malloc+0x92>
 a12:	f426                	sd	s1,40(sp)
 a14:	e852                	sd	s4,16(sp)
 a16:	e456                	sd	s5,8(sp)
 a18:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 a1a:	00001797          	auipc	a5,0x1
 a1e:	5f678793          	addi	a5,a5,1526 # 2010 <base>
 a22:	00001717          	auipc	a4,0x1
 a26:	5cf73f23          	sd	a5,1502(a4) # 2000 <freep>
 a2a:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 a2c:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 a30:	b7d1                	j	9f4 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 a32:	6398                	ld	a4,0(a5)
 a34:	e118                	sd	a4,0(a0)
 a36:	a899                	j	a8c <malloc+0xd0>
  hp->s.size = nu;
 a38:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 a3c:	0541                	addi	a0,a0,16
 a3e:	ef9ff0ef          	jal	936 <free>
  return freep;
 a42:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 a44:	c125                	beqz	a0,aa4 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 a46:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 a48:	4798                	lw	a4,8(a5)
 a4a:	03277163          	bgeu	a4,s2,a6c <malloc+0xb0>
    if (p == freep)
 a4e:	6098                	ld	a4,0(s1)
 a50:	853e                	mv	a0,a5
 a52:	fef71ae3          	bne	a4,a5,a46 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 a56:	8552                	mv	a0,s4
 a58:	a1bff0ef          	jal	472 <sbrk>
  if (p == SBRK_ERROR)
 a5c:	fd551ee3          	bne	a0,s5,a38 <malloc+0x7c>
        return 0;
 a60:	4501                	li	a0,0
 a62:	74a2                	ld	s1,40(sp)
 a64:	6a42                	ld	s4,16(sp)
 a66:	6aa2                	ld	s5,8(sp)
 a68:	6b02                	ld	s6,0(sp)
 a6a:	a03d                	j	a98 <malloc+0xdc>
 a6c:	74a2                	ld	s1,40(sp)
 a6e:	6a42                	ld	s4,16(sp)
 a70:	6aa2                	ld	s5,8(sp)
 a72:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 a74:	fae90fe3          	beq	s2,a4,a32 <malloc+0x76>
        p->s.size -= nunits;
 a78:	4137073b          	subw	a4,a4,s3
 a7c:	c798                	sw	a4,8(a5)
        p += p->s.size;
 a7e:	02071693          	slli	a3,a4,0x20
 a82:	01c6d713          	srli	a4,a3,0x1c
 a86:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 a88:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 a8c:	00001717          	auipc	a4,0x1
 a90:	56a73a23          	sd	a0,1396(a4) # 2000 <freep>
      return (void *)(p + 1);
 a94:	01078513          	addi	a0,a5,16
  }
}
 a98:	70e2                	ld	ra,56(sp)
 a9a:	7442                	ld	s0,48(sp)
 a9c:	7902                	ld	s2,32(sp)
 a9e:	69e2                	ld	s3,24(sp)
 aa0:	6121                	addi	sp,sp,64
 aa2:	8082                	ret
 aa4:	74a2                	ld	s1,40(sp)
 aa6:	6a42                	ld	s4,16(sp)
 aa8:	6aa2                	ld	s5,8(sp)
 aaa:	6b02                	ld	s6,0(sp)
 aac:	b7f5                	j	a98 <malloc+0xdc>
