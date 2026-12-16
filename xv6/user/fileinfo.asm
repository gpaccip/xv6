
user/_fileinfo:     formato del fichero elf64-littleriscv


Desensamblado de la sección .text:

0000000000000000 <main>:
#include "kernel/fcntl.h"
#include "kernel/fs.h"
#include "user/user.h"


int main(int argc, char *argv[]) {
   0:	715d                	addi	sp,sp,-80
   2:	e486                	sd	ra,72(sp)
   4:	e0a2                	sd	s0,64(sp)
   6:	0880                	addi	s0,sp,80
    struct stat st;
    int fd, bloques;


    if (argc != 2) {
   8:	4789                	li	a5,2
   a:	00f50e63          	beq	a0,a5,26 <main+0x26>
   e:	fc26                	sd	s1,56(sp)
  10:	f84a                	sd	s2,48(sp)
  12:	f44e                	sd	s3,40(sp)
        printf("Uso: fileinfo archivo\n");
  14:	00001517          	auipc	a0,0x1
  18:	9dc50513          	addi	a0,a0,-1572 # 9f0 <malloc+0xf4>
  1c:	029000ef          	jal	844 <printf>
        exit(1);
  20:	4505                	li	a0,1
  22:	3c4000ef          	jal	3e6 <exit>
  26:	fc26                	sd	s1,56(sp)
  28:	f84a                	sd	s2,48(sp)
  2a:	892e                	mv	s2,a1
    }


    fd = open(argv[1], O_RDONLY);
  2c:	4581                	li	a1,0
  2e:	00893503          	ld	a0,8(s2)
  32:	3f4000ef          	jal	426 <open>
  36:	84aa                	mv	s1,a0


    if (fd < 0) {
  38:	0a054063          	bltz	a0,d8 <main+0xd8>
        printf("No se pudo abrir el archivo\n");
        exit(1);
    }


    if (fstat(fd, &st) < 0) {
  3c:	fb840593          	addi	a1,s0,-72
  40:	3fe000ef          	jal	43e <fstat>
  44:	0a054463          	bltz	a0,ec <main+0xec>
  48:	f44e                	sd	s3,40(sp)
        close(fd);
        exit(1);
    }


    bloques = (st.size + BSIZE - 1) / BSIZE;
  4a:	fc843783          	ld	a5,-56(s0)
  4e:	3ff78793          	addi	a5,a5,1023
  52:	83a9                	srli	a5,a5,0xa
  54:	2781                	sext.w	a5,a5
  56:	89be                	mv	s3,a5


    printf("Archivo: %s\n", argv[1]);
  58:	00893583          	ld	a1,8(s2)
  5c:	00001517          	auipc	a0,0x1
  60:	9ec50513          	addi	a0,a0,-1556 # a48 <malloc+0x14c>
  64:	7e0000ef          	jal	844 <printf>


    if (st.type == T_FILE)
  68:	fc041783          	lh	a5,-64(s0)
  6c:	4709                	li	a4,2
  6e:	08e78c63          	beq	a5,a4,106 <main+0x106>
        printf("Tipo: Archivo regular\n");
    else if (st.type == T_DIR)
  72:	4705                	li	a4,1
  74:	0ae78063          	beq	a5,a4,114 <main+0x114>
        printf("Tipo: Directorio\n");
    else if (st.type == T_DEVICE)
  78:	470d                	li	a4,3
  7a:	0ae78463          	beq	a5,a4,122 <main+0x122>
        printf("Tipo: Dispositivo\n");


    printf("Inodo: %d\n", st.ino);
  7e:	fbc42583          	lw	a1,-68(s0)
  82:	00001517          	auipc	a0,0x1
  86:	a1e50513          	addi	a0,a0,-1506 # aa0 <malloc+0x1a4>
  8a:	7ba000ef          	jal	844 <printf>
    printf("Tamano: %d bytes\n", (int)st.size);
  8e:	fc842583          	lw	a1,-56(s0)
  92:	00001517          	auipc	a0,0x1
  96:	a1e50513          	addi	a0,a0,-1506 # ab0 <malloc+0x1b4>
  9a:	7aa000ef          	jal	844 <printf>
    printf("Enlaces: %d\n", st.nlink);
  9e:	fc241583          	lh	a1,-62(s0)
  a2:	00001517          	auipc	a0,0x1
  a6:	a2650513          	addi	a0,a0,-1498 # ac8 <malloc+0x1cc>
  aa:	79a000ef          	jal	844 <printf>
    printf("Tamano de bloque: %d bytes\n", BSIZE);
  ae:	40000593          	li	a1,1024
  b2:	00001517          	auipc	a0,0x1
  b6:	a2650513          	addi	a0,a0,-1498 # ad8 <malloc+0x1dc>
  ba:	78a000ef          	jal	844 <printf>
    printf("Bloques de datos: %d (estimado)\n", bloques);
  be:	85ce                	mv	a1,s3
  c0:	00001517          	auipc	a0,0x1
  c4:	a3850513          	addi	a0,a0,-1480 # af8 <malloc+0x1fc>
  c8:	77c000ef          	jal	844 <printf>


    close(fd);
  cc:	8526                	mv	a0,s1
  ce:	340000ef          	jal	40e <close>
    exit(0);
  d2:	4501                	li	a0,0
  d4:	312000ef          	jal	3e6 <exit>
  d8:	f44e                	sd	s3,40(sp)
        printf("No se pudo abrir el archivo\n");
  da:	00001517          	auipc	a0,0x1
  de:	92e50513          	addi	a0,a0,-1746 # a08 <malloc+0x10c>
  e2:	762000ef          	jal	844 <printf>
        exit(1);
  e6:	4505                	li	a0,1
  e8:	2fe000ef          	jal	3e6 <exit>
  ec:	f44e                	sd	s3,40(sp)
        printf("Error al consultar el archivo\n");
  ee:	00001517          	auipc	a0,0x1
  f2:	93a50513          	addi	a0,a0,-1734 # a28 <malloc+0x12c>
  f6:	74e000ef          	jal	844 <printf>
        close(fd);
  fa:	8526                	mv	a0,s1
  fc:	312000ef          	jal	40e <close>
        exit(1);
 100:	4505                	li	a0,1
 102:	2e4000ef          	jal	3e6 <exit>
        printf("Tipo: Archivo regular\n");
 106:	00001517          	auipc	a0,0x1
 10a:	95250513          	addi	a0,a0,-1710 # a58 <malloc+0x15c>
 10e:	736000ef          	jal	844 <printf>
 112:	b7b5                	j	7e <main+0x7e>
        printf("Tipo: Directorio\n");
 114:	00001517          	auipc	a0,0x1
 118:	95c50513          	addi	a0,a0,-1700 # a70 <malloc+0x174>
 11c:	728000ef          	jal	844 <printf>
 120:	bfb9                	j	7e <main+0x7e>
        printf("Tipo: Dispositivo\n");
 122:	00001517          	auipc	a0,0x1
 126:	96650513          	addi	a0,a0,-1690 # a88 <malloc+0x18c>
 12a:	71a000ef          	jal	844 <printf>
 12e:	bf81                	j	7e <main+0x7e>

0000000000000130 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 130:	1141                	addi	sp,sp,-16
 132:	e406                	sd	ra,8(sp)
 134:	e022                	sd	s0,0(sp)
 136:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 138:	ec9ff0ef          	jal	0 <main>
  exit(r);
 13c:	2aa000ef          	jal	3e6 <exit>

0000000000000140 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 140:	1141                	addi	sp,sp,-16
 142:	e406                	sd	ra,8(sp)
 144:	e022                	sd	s0,0(sp)
 146:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 148:	87aa                	mv	a5,a0
 14a:	0585                	addi	a1,a1,1
 14c:	0785                	addi	a5,a5,1
 14e:	fff5c703          	lbu	a4,-1(a1)
 152:	fee78fa3          	sb	a4,-1(a5)
 156:	fb75                	bnez	a4,14a <strcpy+0xa>
    ;
  return os;
}
 158:	60a2                	ld	ra,8(sp)
 15a:	6402                	ld	s0,0(sp)
 15c:	0141                	addi	sp,sp,16
 15e:	8082                	ret

0000000000000160 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 160:	1141                	addi	sp,sp,-16
 162:	e406                	sd	ra,8(sp)
 164:	e022                	sd	s0,0(sp)
 166:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 168:	00054783          	lbu	a5,0(a0)
 16c:	cb91                	beqz	a5,180 <strcmp+0x20>
 16e:	0005c703          	lbu	a4,0(a1)
 172:	00f71763          	bne	a4,a5,180 <strcmp+0x20>
    p++, q++;
 176:	0505                	addi	a0,a0,1
 178:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 17a:	00054783          	lbu	a5,0(a0)
 17e:	fbe5                	bnez	a5,16e <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 180:	0005c503          	lbu	a0,0(a1)
}
 184:	40a7853b          	subw	a0,a5,a0
 188:	60a2                	ld	ra,8(sp)
 18a:	6402                	ld	s0,0(sp)
 18c:	0141                	addi	sp,sp,16
 18e:	8082                	ret

0000000000000190 <strlen>:

uint
strlen(const char *s)
{
 190:	1141                	addi	sp,sp,-16
 192:	e406                	sd	ra,8(sp)
 194:	e022                	sd	s0,0(sp)
 196:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 198:	00054783          	lbu	a5,0(a0)
 19c:	cf91                	beqz	a5,1b8 <strlen+0x28>
 19e:	00150793          	addi	a5,a0,1
 1a2:	86be                	mv	a3,a5
 1a4:	0785                	addi	a5,a5,1
 1a6:	fff7c703          	lbu	a4,-1(a5)
 1aa:	ff65                	bnez	a4,1a2 <strlen+0x12>
 1ac:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 1b0:	60a2                	ld	ra,8(sp)
 1b2:	6402                	ld	s0,0(sp)
 1b4:	0141                	addi	sp,sp,16
 1b6:	8082                	ret
  for (n = 0; s[n]; n++)
 1b8:	4501                	li	a0,0
 1ba:	bfdd                	j	1b0 <strlen+0x20>

00000000000001bc <memset>:

void *
memset(void *dst, int c, uint n)
{
 1bc:	1141                	addi	sp,sp,-16
 1be:	e406                	sd	ra,8(sp)
 1c0:	e022                	sd	s0,0(sp)
 1c2:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 1c4:	ca19                	beqz	a2,1da <memset+0x1e>
 1c6:	87aa                	mv	a5,a0
 1c8:	1602                	slli	a2,a2,0x20
 1ca:	9201                	srli	a2,a2,0x20
 1cc:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 1d0:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 1d4:	0785                	addi	a5,a5,1
 1d6:	fee79de3          	bne	a5,a4,1d0 <memset+0x14>
  }
  return dst;
}
 1da:	60a2                	ld	ra,8(sp)
 1dc:	6402                	ld	s0,0(sp)
 1de:	0141                	addi	sp,sp,16
 1e0:	8082                	ret

00000000000001e2 <strchr>:

char *
strchr(const char *s, char c)
{
 1e2:	1141                	addi	sp,sp,-16
 1e4:	e406                	sd	ra,8(sp)
 1e6:	e022                	sd	s0,0(sp)
 1e8:	0800                	addi	s0,sp,16
  for (; *s; s++)
 1ea:	00054783          	lbu	a5,0(a0)
 1ee:	cf81                	beqz	a5,206 <strchr+0x24>
    if (*s == c)
 1f0:	00f58763          	beq	a1,a5,1fe <strchr+0x1c>
  for (; *s; s++)
 1f4:	0505                	addi	a0,a0,1
 1f6:	00054783          	lbu	a5,0(a0)
 1fa:	fbfd                	bnez	a5,1f0 <strchr+0xe>
      return (char *)s;
  return 0;
 1fc:	4501                	li	a0,0
}
 1fe:	60a2                	ld	ra,8(sp)
 200:	6402                	ld	s0,0(sp)
 202:	0141                	addi	sp,sp,16
 204:	8082                	ret
  return 0;
 206:	4501                	li	a0,0
 208:	bfdd                	j	1fe <strchr+0x1c>

000000000000020a <gets>:

char *
gets(char *buf, int max)
{
 20a:	711d                	addi	sp,sp,-96
 20c:	ec86                	sd	ra,88(sp)
 20e:	e8a2                	sd	s0,80(sp)
 210:	e4a6                	sd	s1,72(sp)
 212:	e0ca                	sd	s2,64(sp)
 214:	fc4e                	sd	s3,56(sp)
 216:	f852                	sd	s4,48(sp)
 218:	f456                	sd	s5,40(sp)
 21a:	f05a                	sd	s6,32(sp)
 21c:	ec5e                	sd	s7,24(sp)
 21e:	e862                	sd	s8,16(sp)
 220:	1080                	addi	s0,sp,96
 222:	8baa                	mv	s7,a0
 224:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 226:	892a                	mv	s2,a0
 228:	4481                	li	s1,0
    cc = read(0, &c, 1);
 22a:	faf40b13          	addi	s6,s0,-81
 22e:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 230:	8c26                	mv	s8,s1
 232:	0014899b          	addiw	s3,s1,1
 236:	84ce                	mv	s1,s3
 238:	0349d463          	bge	s3,s4,260 <gets+0x56>
    cc = read(0, &c, 1);
 23c:	8656                	mv	a2,s5
 23e:	85da                	mv	a1,s6
 240:	4501                	li	a0,0
 242:	1bc000ef          	jal	3fe <read>
    if (cc < 1)
 246:	00a05d63          	blez	a0,260 <gets+0x56>
      break;
    buf[i++] = c;
 24a:	faf44783          	lbu	a5,-81(s0)
 24e:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 252:	0905                	addi	s2,s2,1
 254:	ff678713          	addi	a4,a5,-10
 258:	c319                	beqz	a4,25e <gets+0x54>
 25a:	17cd                	addi	a5,a5,-13
 25c:	fbf1                	bnez	a5,230 <gets+0x26>
    buf[i++] = c;
 25e:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 260:	9c5e                	add	s8,s8,s7
 262:	000c0023          	sb	zero,0(s8)
  return buf;
}
 266:	855e                	mv	a0,s7
 268:	60e6                	ld	ra,88(sp)
 26a:	6446                	ld	s0,80(sp)
 26c:	64a6                	ld	s1,72(sp)
 26e:	6906                	ld	s2,64(sp)
 270:	79e2                	ld	s3,56(sp)
 272:	7a42                	ld	s4,48(sp)
 274:	7aa2                	ld	s5,40(sp)
 276:	7b02                	ld	s6,32(sp)
 278:	6be2                	ld	s7,24(sp)
 27a:	6c42                	ld	s8,16(sp)
 27c:	6125                	addi	sp,sp,96
 27e:	8082                	ret

0000000000000280 <stat>:

int
stat(const char *n, struct stat *st)
{
 280:	1101                	addi	sp,sp,-32
 282:	ec06                	sd	ra,24(sp)
 284:	e822                	sd	s0,16(sp)
 286:	e04a                	sd	s2,0(sp)
 288:	1000                	addi	s0,sp,32
 28a:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 28c:	4581                	li	a1,0
 28e:	198000ef          	jal	426 <open>
  if (fd < 0)
 292:	02054263          	bltz	a0,2b6 <stat+0x36>
 296:	e426                	sd	s1,8(sp)
 298:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 29a:	85ca                	mv	a1,s2
 29c:	1a2000ef          	jal	43e <fstat>
 2a0:	892a                	mv	s2,a0
  close(fd);
 2a2:	8526                	mv	a0,s1
 2a4:	16a000ef          	jal	40e <close>
  return r;
 2a8:	64a2                	ld	s1,8(sp)
}
 2aa:	854a                	mv	a0,s2
 2ac:	60e2                	ld	ra,24(sp)
 2ae:	6442                	ld	s0,16(sp)
 2b0:	6902                	ld	s2,0(sp)
 2b2:	6105                	addi	sp,sp,32
 2b4:	8082                	ret
    return -1;
 2b6:	57fd                	li	a5,-1
 2b8:	893e                	mv	s2,a5
 2ba:	bfc5                	j	2aa <stat+0x2a>

00000000000002bc <atoi>:

int
atoi(const char *s)
{
 2bc:	1141                	addi	sp,sp,-16
 2be:	e406                	sd	ra,8(sp)
 2c0:	e022                	sd	s0,0(sp)
 2c2:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 2c4:	00054683          	lbu	a3,0(a0)
 2c8:	fd06879b          	addiw	a5,a3,-48
 2cc:	0ff7f793          	zext.b	a5,a5
 2d0:	4625                	li	a2,9
 2d2:	02f66963          	bltu	a2,a5,304 <atoi+0x48>
 2d6:	872a                	mv	a4,a0
  n = 0;
 2d8:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 2da:	0705                	addi	a4,a4,1
 2dc:	0025179b          	slliw	a5,a0,0x2
 2e0:	9fa9                	addw	a5,a5,a0
 2e2:	0017979b          	slliw	a5,a5,0x1
 2e6:	9fb5                	addw	a5,a5,a3
 2e8:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 2ec:	00074683          	lbu	a3,0(a4)
 2f0:	fd06879b          	addiw	a5,a3,-48
 2f4:	0ff7f793          	zext.b	a5,a5
 2f8:	fef671e3          	bgeu	a2,a5,2da <atoi+0x1e>
  return n;
}
 2fc:	60a2                	ld	ra,8(sp)
 2fe:	6402                	ld	s0,0(sp)
 300:	0141                	addi	sp,sp,16
 302:	8082                	ret
  n = 0;
 304:	4501                	li	a0,0
 306:	bfdd                	j	2fc <atoi+0x40>

0000000000000308 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 308:	1141                	addi	sp,sp,-16
 30a:	e406                	sd	ra,8(sp)
 30c:	e022                	sd	s0,0(sp)
 30e:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 310:	02b57563          	bgeu	a0,a1,33a <memmove+0x32>
    while (n-- > 0)
 314:	00c05f63          	blez	a2,332 <memmove+0x2a>
 318:	1602                	slli	a2,a2,0x20
 31a:	9201                	srli	a2,a2,0x20
 31c:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 320:	872a                	mv	a4,a0
      *dst++ = *src++;
 322:	0585                	addi	a1,a1,1
 324:	0705                	addi	a4,a4,1
 326:	fff5c683          	lbu	a3,-1(a1)
 32a:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 32e:	fee79ae3          	bne	a5,a4,322 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 332:	60a2                	ld	ra,8(sp)
 334:	6402                	ld	s0,0(sp)
 336:	0141                	addi	sp,sp,16
 338:	8082                	ret
    while (n-- > 0)
 33a:	fec05ce3          	blez	a2,332 <memmove+0x2a>
    dst += n;
 33e:	00c50733          	add	a4,a0,a2
    src += n;
 342:	95b2                	add	a1,a1,a2
 344:	fff6079b          	addiw	a5,a2,-1
 348:	1782                	slli	a5,a5,0x20
 34a:	9381                	srli	a5,a5,0x20
 34c:	fff7c793          	not	a5,a5
 350:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 352:	15fd                	addi	a1,a1,-1
 354:	177d                	addi	a4,a4,-1
 356:	0005c683          	lbu	a3,0(a1)
 35a:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 35e:	fef71ae3          	bne	a4,a5,352 <memmove+0x4a>
 362:	bfc1                	j	332 <memmove+0x2a>

0000000000000364 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 364:	1141                	addi	sp,sp,-16
 366:	e406                	sd	ra,8(sp)
 368:	e022                	sd	s0,0(sp)
 36a:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 36c:	c61d                	beqz	a2,39a <memcmp+0x36>
 36e:	1602                	slli	a2,a2,0x20
 370:	9201                	srli	a2,a2,0x20
 372:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 376:	00054783          	lbu	a5,0(a0)
 37a:	0005c703          	lbu	a4,0(a1)
 37e:	00e79863          	bne	a5,a4,38e <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 382:	0505                	addi	a0,a0,1
    p2++;
 384:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 386:	fed518e3          	bne	a0,a3,376 <memcmp+0x12>
  }
  return 0;
 38a:	4501                	li	a0,0
 38c:	a019                	j	392 <memcmp+0x2e>
      return *p1 - *p2;
 38e:	40e7853b          	subw	a0,a5,a4
}
 392:	60a2                	ld	ra,8(sp)
 394:	6402                	ld	s0,0(sp)
 396:	0141                	addi	sp,sp,16
 398:	8082                	ret
  return 0;
 39a:	4501                	li	a0,0
 39c:	bfdd                	j	392 <memcmp+0x2e>

000000000000039e <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 39e:	1141                	addi	sp,sp,-16
 3a0:	e406                	sd	ra,8(sp)
 3a2:	e022                	sd	s0,0(sp)
 3a4:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 3a6:	f63ff0ef          	jal	308 <memmove>
}
 3aa:	60a2                	ld	ra,8(sp)
 3ac:	6402                	ld	s0,0(sp)
 3ae:	0141                	addi	sp,sp,16
 3b0:	8082                	ret

00000000000003b2 <sbrk>:

char *
sbrk(int n)
{
 3b2:	1141                	addi	sp,sp,-16
 3b4:	e406                	sd	ra,8(sp)
 3b6:	e022                	sd	s0,0(sp)
 3b8:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 3ba:	4585                	li	a1,1
 3bc:	0b2000ef          	jal	46e <sys_sbrk>
}
 3c0:	60a2                	ld	ra,8(sp)
 3c2:	6402                	ld	s0,0(sp)
 3c4:	0141                	addi	sp,sp,16
 3c6:	8082                	ret

00000000000003c8 <sbrklazy>:

char *
sbrklazy(int n)
{
 3c8:	1141                	addi	sp,sp,-16
 3ca:	e406                	sd	ra,8(sp)
 3cc:	e022                	sd	s0,0(sp)
 3ce:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 3d0:	4589                	li	a1,2
 3d2:	09c000ef          	jal	46e <sys_sbrk>
}
 3d6:	60a2                	ld	ra,8(sp)
 3d8:	6402                	ld	s0,0(sp)
 3da:	0141                	addi	sp,sp,16
 3dc:	8082                	ret

00000000000003de <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 3de:	4885                	li	a7,1
 ecall
 3e0:	00000073          	ecall
 ret
 3e4:	8082                	ret

00000000000003e6 <exit>:
.global exit
exit:
 li a7, SYS_exit
 3e6:	4889                	li	a7,2
 ecall
 3e8:	00000073          	ecall
 ret
 3ec:	8082                	ret

00000000000003ee <wait>:
.global wait
wait:
 li a7, SYS_wait
 3ee:	488d                	li	a7,3
 ecall
 3f0:	00000073          	ecall
 ret
 3f4:	8082                	ret

00000000000003f6 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 3f6:	4891                	li	a7,4
 ecall
 3f8:	00000073          	ecall
 ret
 3fc:	8082                	ret

00000000000003fe <read>:
.global read
read:
 li a7, SYS_read
 3fe:	4895                	li	a7,5
 ecall
 400:	00000073          	ecall
 ret
 404:	8082                	ret

0000000000000406 <write>:
.global write
write:
 li a7, SYS_write
 406:	48c1                	li	a7,16
 ecall
 408:	00000073          	ecall
 ret
 40c:	8082                	ret

000000000000040e <close>:
.global close
close:
 li a7, SYS_close
 40e:	48d5                	li	a7,21
 ecall
 410:	00000073          	ecall
 ret
 414:	8082                	ret

0000000000000416 <kill>:
.global kill
kill:
 li a7, SYS_kill
 416:	4899                	li	a7,6
 ecall
 418:	00000073          	ecall
 ret
 41c:	8082                	ret

000000000000041e <exec>:
.global exec
exec:
 li a7, SYS_exec
 41e:	489d                	li	a7,7
 ecall
 420:	00000073          	ecall
 ret
 424:	8082                	ret

0000000000000426 <open>:
.global open
open:
 li a7, SYS_open
 426:	48bd                	li	a7,15
 ecall
 428:	00000073          	ecall
 ret
 42c:	8082                	ret

000000000000042e <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 42e:	48c5                	li	a7,17
 ecall
 430:	00000073          	ecall
 ret
 434:	8082                	ret

0000000000000436 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 436:	48c9                	li	a7,18
 ecall
 438:	00000073          	ecall
 ret
 43c:	8082                	ret

000000000000043e <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 43e:	48a1                	li	a7,8
 ecall
 440:	00000073          	ecall
 ret
 444:	8082                	ret

0000000000000446 <link>:
.global link
link:
 li a7, SYS_link
 446:	48cd                	li	a7,19
 ecall
 448:	00000073          	ecall
 ret
 44c:	8082                	ret

000000000000044e <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 44e:	48d1                	li	a7,20
 ecall
 450:	00000073          	ecall
 ret
 454:	8082                	ret

0000000000000456 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 456:	48a5                	li	a7,9
 ecall
 458:	00000073          	ecall
 ret
 45c:	8082                	ret

000000000000045e <dup>:
.global dup
dup:
 li a7, SYS_dup
 45e:	48a9                	li	a7,10
 ecall
 460:	00000073          	ecall
 ret
 464:	8082                	ret

0000000000000466 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 466:	48ad                	li	a7,11
 ecall
 468:	00000073          	ecall
 ret
 46c:	8082                	ret

000000000000046e <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 46e:	48b1                	li	a7,12
 ecall
 470:	00000073          	ecall
 ret
 474:	8082                	ret

0000000000000476 <pause>:
.global pause
pause:
 li a7, SYS_pause
 476:	48b5                	li	a7,13
 ecall
 478:	00000073          	ecall
 ret
 47c:	8082                	ret

000000000000047e <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 47e:	48b9                	li	a7,14
 ecall
 480:	00000073          	ecall
 ret
 484:	8082                	ret

0000000000000486 <sync>:
.global sync
sync:
 li a7, SYS_sync
 486:	48d9                	li	a7,22
 ecall
 488:	00000073          	ecall
 ret
 48c:	8082                	ret

000000000000048e <getmeminfo>:
.global getmeminfo
getmeminfo:
 li a7, SYS_getmeminfo
 48e:	48dd                	li	a7,23
 ecall
 490:	00000073          	ecall
 ret
 494:	8082                	ret

0000000000000496 <getprocs>:
.global getprocs
getprocs:
 li a7, SYS_getprocs
 496:	48e1                	li	a7,24
 ecall
 498:	00000073          	ecall
 ret
 49c:	8082                	ret

000000000000049e <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 49e:	1101                	addi	sp,sp,-32
 4a0:	ec06                	sd	ra,24(sp)
 4a2:	e822                	sd	s0,16(sp)
 4a4:	1000                	addi	s0,sp,32
 4a6:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 4aa:	4605                	li	a2,1
 4ac:	fef40593          	addi	a1,s0,-17
 4b0:	f57ff0ef          	jal	406 <write>
}
 4b4:	60e2                	ld	ra,24(sp)
 4b6:	6442                	ld	s0,16(sp)
 4b8:	6105                	addi	sp,sp,32
 4ba:	8082                	ret

00000000000004bc <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 4bc:	715d                	addi	sp,sp,-80
 4be:	e486                	sd	ra,72(sp)
 4c0:	e0a2                	sd	s0,64(sp)
 4c2:	f84a                	sd	s2,48(sp)
 4c4:	f44e                	sd	s3,40(sp)
 4c6:	0880                	addi	s0,sp,80
 4c8:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 4ca:	c6d1                	beqz	a3,556 <printint+0x9a>
 4cc:	0805d563          	bgez	a1,556 <printint+0x9a>
    neg = 1;
    x = -xx;
 4d0:	40b005b3          	neg	a1,a1
    neg = 1;
 4d4:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 4d6:	fb840993          	addi	s3,s0,-72
  neg = 0;
 4da:	86ce                	mv	a3,s3
  i = 0;
 4dc:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 4de:	00000817          	auipc	a6,0x0
 4e2:	64a80813          	addi	a6,a6,1610 # b28 <digits>
 4e6:	88ba                	mv	a7,a4
 4e8:	0017051b          	addiw	a0,a4,1
 4ec:	872a                	mv	a4,a0
 4ee:	02c5f7b3          	remu	a5,a1,a2
 4f2:	97c2                	add	a5,a5,a6
 4f4:	0007c783          	lbu	a5,0(a5)
 4f8:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 4fc:	87ae                	mv	a5,a1
 4fe:	02c5d5b3          	divu	a1,a1,a2
 502:	0685                	addi	a3,a3,1
 504:	fec7f1e3          	bgeu	a5,a2,4e6 <printint+0x2a>
  if (neg)
 508:	00030c63          	beqz	t1,520 <printint+0x64>
    buf[i++] = '-';
 50c:	fd050793          	addi	a5,a0,-48
 510:	00878533          	add	a0,a5,s0
 514:	02d00793          	li	a5,45
 518:	fef50423          	sb	a5,-24(a0)
 51c:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 520:	02e05563          	blez	a4,54a <printint+0x8e>
 524:	fc26                	sd	s1,56(sp)
 526:	377d                	addiw	a4,a4,-1
 528:	00e984b3          	add	s1,s3,a4
 52c:	19fd                	addi	s3,s3,-1
 52e:	99ba                	add	s3,s3,a4
 530:	1702                	slli	a4,a4,0x20
 532:	9301                	srli	a4,a4,0x20
 534:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 538:	0004c583          	lbu	a1,0(s1)
 53c:	854a                	mv	a0,s2
 53e:	f61ff0ef          	jal	49e <putc>
  while (--i >= 0)
 542:	14fd                	addi	s1,s1,-1
 544:	ff349ae3          	bne	s1,s3,538 <printint+0x7c>
 548:	74e2                	ld	s1,56(sp)
}
 54a:	60a6                	ld	ra,72(sp)
 54c:	6406                	ld	s0,64(sp)
 54e:	7942                	ld	s2,48(sp)
 550:	79a2                	ld	s3,40(sp)
 552:	6161                	addi	sp,sp,80
 554:	8082                	ret
  neg = 0;
 556:	4301                	li	t1,0
 558:	bfbd                	j	4d6 <printint+0x1a>

000000000000055a <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 55a:	711d                	addi	sp,sp,-96
 55c:	ec86                	sd	ra,88(sp)
 55e:	e8a2                	sd	s0,80(sp)
 560:	e4a6                	sd	s1,72(sp)
 562:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 564:	0005c483          	lbu	s1,0(a1)
 568:	22048363          	beqz	s1,78e <vprintf+0x234>
 56c:	e0ca                	sd	s2,64(sp)
 56e:	fc4e                	sd	s3,56(sp)
 570:	f852                	sd	s4,48(sp)
 572:	f456                	sd	s5,40(sp)
 574:	f05a                	sd	s6,32(sp)
 576:	ec5e                	sd	s7,24(sp)
 578:	e862                	sd	s8,16(sp)
 57a:	8b2a                	mv	s6,a0
 57c:	8a2e                	mv	s4,a1
 57e:	8bb2                	mv	s7,a2
  state = 0;
 580:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 582:	4901                	li	s2,0
 584:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 586:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 58a:	06400c13          	li	s8,100
 58e:	a00d                	j	5b0 <vprintf+0x56>
        putc(fd, c0);
 590:	85a6                	mv	a1,s1
 592:	855a                	mv	a0,s6
 594:	f0bff0ef          	jal	49e <putc>
 598:	a019                	j	59e <vprintf+0x44>
    } else if (state == '%') {
 59a:	03598363          	beq	s3,s5,5c0 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 59e:	0019079b          	addiw	a5,s2,1
 5a2:	893e                	mv	s2,a5
 5a4:	873e                	mv	a4,a5
 5a6:	97d2                	add	a5,a5,s4
 5a8:	0007c483          	lbu	s1,0(a5)
 5ac:	1c048a63          	beqz	s1,780 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 5b0:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 5b4:	fe0993e3          	bnez	s3,59a <vprintf+0x40>
      if (c0 == '%') {
 5b8:	fd579ce3          	bne	a5,s5,590 <vprintf+0x36>
        state = '%';
 5bc:	89be                	mv	s3,a5
 5be:	b7c5                	j	59e <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 5c0:	00ea06b3          	add	a3,s4,a4
 5c4:	0016c603          	lbu	a2,1(a3)
      if (c1)
 5c8:	1c060863          	beqz	a2,798 <vprintf+0x23e>
      if (c0 == 'd') {
 5cc:	03878763          	beq	a5,s8,5fa <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 5d0:	f9478693          	addi	a3,a5,-108
 5d4:	0016b693          	seqz	a3,a3
 5d8:	f9c60593          	addi	a1,a2,-100
 5dc:	e99d                	bnez	a1,612 <vprintf+0xb8>
 5de:	ca95                	beqz	a3,612 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 5e0:	008b8493          	addi	s1,s7,8
 5e4:	4685                	li	a3,1
 5e6:	4629                	li	a2,10
 5e8:	000bb583          	ld	a1,0(s7)
 5ec:	855a                	mv	a0,s6
 5ee:	ecfff0ef          	jal	4bc <printint>
        i += 1;
 5f2:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 5f4:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 5f6:	4981                	li	s3,0
 5f8:	b75d                	j	59e <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 5fa:	008b8493          	addi	s1,s7,8
 5fe:	4685                	li	a3,1
 600:	4629                	li	a2,10
 602:	000ba583          	lw	a1,0(s7)
 606:	855a                	mv	a0,s6
 608:	eb5ff0ef          	jal	4bc <printint>
 60c:	8ba6                	mv	s7,s1
      state = 0;
 60e:	4981                	li	s3,0
 610:	b779                	j	59e <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 612:	9752                	add	a4,a4,s4
 614:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 618:	f9460713          	addi	a4,a2,-108
 61c:	00173713          	seqz	a4,a4
 620:	8f75                	and	a4,a4,a3
 622:	f9c58513          	addi	a0,a1,-100
 626:	18051363          	bnez	a0,7ac <vprintf+0x252>
 62a:	18070163          	beqz	a4,7ac <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 62e:	008b8493          	addi	s1,s7,8
 632:	4685                	li	a3,1
 634:	4629                	li	a2,10
 636:	000bb583          	ld	a1,0(s7)
 63a:	855a                	mv	a0,s6
 63c:	e81ff0ef          	jal	4bc <printint>
        i += 2;
 640:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 642:	8ba6                	mv	s7,s1
      state = 0;
 644:	4981                	li	s3,0
        i += 2;
 646:	bfa1                	j	59e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 648:	008b8493          	addi	s1,s7,8
 64c:	4681                	li	a3,0
 64e:	4629                	li	a2,10
 650:	000be583          	lwu	a1,0(s7)
 654:	855a                	mv	a0,s6
 656:	e67ff0ef          	jal	4bc <printint>
 65a:	8ba6                	mv	s7,s1
      state = 0;
 65c:	4981                	li	s3,0
 65e:	b781                	j	59e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 660:	008b8493          	addi	s1,s7,8
 664:	4681                	li	a3,0
 666:	4629                	li	a2,10
 668:	000bb583          	ld	a1,0(s7)
 66c:	855a                	mv	a0,s6
 66e:	e4fff0ef          	jal	4bc <printint>
        i += 1;
 672:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 674:	8ba6                	mv	s7,s1
      state = 0;
 676:	4981                	li	s3,0
 678:	b71d                	j	59e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 67a:	008b8493          	addi	s1,s7,8
 67e:	4681                	li	a3,0
 680:	4629                	li	a2,10
 682:	000bb583          	ld	a1,0(s7)
 686:	855a                	mv	a0,s6
 688:	e35ff0ef          	jal	4bc <printint>
        i += 2;
 68c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 68e:	8ba6                	mv	s7,s1
      state = 0;
 690:	4981                	li	s3,0
        i += 2;
 692:	b731                	j	59e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 694:	008b8493          	addi	s1,s7,8
 698:	4681                	li	a3,0
 69a:	4641                	li	a2,16
 69c:	000be583          	lwu	a1,0(s7)
 6a0:	855a                	mv	a0,s6
 6a2:	e1bff0ef          	jal	4bc <printint>
 6a6:	8ba6                	mv	s7,s1
      state = 0;
 6a8:	4981                	li	s3,0
 6aa:	bdd5                	j	59e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 6ac:	008b8493          	addi	s1,s7,8
 6b0:	4681                	li	a3,0
 6b2:	4641                	li	a2,16
 6b4:	000bb583          	ld	a1,0(s7)
 6b8:	855a                	mv	a0,s6
 6ba:	e03ff0ef          	jal	4bc <printint>
        i += 1;
 6be:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 6c0:	8ba6                	mv	s7,s1
      state = 0;
 6c2:	4981                	li	s3,0
 6c4:	bde9                	j	59e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 6c6:	008b8493          	addi	s1,s7,8
 6ca:	4681                	li	a3,0
 6cc:	4641                	li	a2,16
 6ce:	000bb583          	ld	a1,0(s7)
 6d2:	855a                	mv	a0,s6
 6d4:	de9ff0ef          	jal	4bc <printint>
        i += 2;
 6d8:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 6da:	8ba6                	mv	s7,s1
      state = 0;
 6dc:	4981                	li	s3,0
        i += 2;
 6de:	b5c1                	j	59e <vprintf+0x44>
 6e0:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 6e2:	008b8793          	addi	a5,s7,8
 6e6:	8cbe                	mv	s9,a5
 6e8:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 6ec:	03000593          	li	a1,48
 6f0:	855a                	mv	a0,s6
 6f2:	dadff0ef          	jal	49e <putc>
  putc(fd, 'x');
 6f6:	07800593          	li	a1,120
 6fa:	855a                	mv	a0,s6
 6fc:	da3ff0ef          	jal	49e <putc>
 700:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 702:	00000b97          	auipc	s7,0x0
 706:	426b8b93          	addi	s7,s7,1062 # b28 <digits>
 70a:	03c9d793          	srli	a5,s3,0x3c
 70e:	97de                	add	a5,a5,s7
 710:	0007c583          	lbu	a1,0(a5)
 714:	855a                	mv	a0,s6
 716:	d89ff0ef          	jal	49e <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 71a:	0992                	slli	s3,s3,0x4
 71c:	34fd                	addiw	s1,s1,-1
 71e:	f4f5                	bnez	s1,70a <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 720:	8be6                	mv	s7,s9
      state = 0;
 722:	4981                	li	s3,0
 724:	6ca2                	ld	s9,8(sp)
 726:	bda5                	j	59e <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 728:	008b8493          	addi	s1,s7,8
 72c:	000bc583          	lbu	a1,0(s7)
 730:	855a                	mv	a0,s6
 732:	d6dff0ef          	jal	49e <putc>
 736:	8ba6                	mv	s7,s1
      state = 0;
 738:	4981                	li	s3,0
 73a:	b595                	j	59e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 73c:	008b8993          	addi	s3,s7,8
 740:	000bb483          	ld	s1,0(s7)
 744:	cc91                	beqz	s1,760 <vprintf+0x206>
        for (; *s; s++)
 746:	0004c583          	lbu	a1,0(s1)
 74a:	c985                	beqz	a1,77a <vprintf+0x220>
          putc(fd, *s);
 74c:	855a                	mv	a0,s6
 74e:	d51ff0ef          	jal	49e <putc>
        for (; *s; s++)
 752:	0485                	addi	s1,s1,1
 754:	0004c583          	lbu	a1,0(s1)
 758:	f9f5                	bnez	a1,74c <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 75a:	8bce                	mv	s7,s3
      state = 0;
 75c:	4981                	li	s3,0
 75e:	b581                	j	59e <vprintf+0x44>
          s = "(null)";
 760:	00000497          	auipc	s1,0x0
 764:	3c048493          	addi	s1,s1,960 # b20 <malloc+0x224>
        for (; *s; s++)
 768:	02800593          	li	a1,40
 76c:	b7c5                	j	74c <vprintf+0x1f2>
        putc(fd, '%');
 76e:	85be                	mv	a1,a5
 770:	855a                	mv	a0,s6
 772:	d2dff0ef          	jal	49e <putc>
      state = 0;
 776:	4981                	li	s3,0
 778:	b51d                	j	59e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 77a:	8bce                	mv	s7,s3
      state = 0;
 77c:	4981                	li	s3,0
 77e:	b505                	j	59e <vprintf+0x44>
 780:	6906                	ld	s2,64(sp)
 782:	79e2                	ld	s3,56(sp)
 784:	7a42                	ld	s4,48(sp)
 786:	7aa2                	ld	s5,40(sp)
 788:	7b02                	ld	s6,32(sp)
 78a:	6be2                	ld	s7,24(sp)
 78c:	6c42                	ld	s8,16(sp)
    }
  }
}
 78e:	60e6                	ld	ra,88(sp)
 790:	6446                	ld	s0,80(sp)
 792:	64a6                	ld	s1,72(sp)
 794:	6125                	addi	sp,sp,96
 796:	8082                	ret
      if (c0 == 'd') {
 798:	06400713          	li	a4,100
 79c:	e4e78fe3          	beq	a5,a4,5fa <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 7a0:	f9478693          	addi	a3,a5,-108
 7a4:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 7a8:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 7aa:	4701                	li	a4,0
      } else if (c0 == 'u') {
 7ac:	07500513          	li	a0,117
 7b0:	e8a78ce3          	beq	a5,a0,648 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 7b4:	f8b60513          	addi	a0,a2,-117
 7b8:	e119                	bnez	a0,7be <vprintf+0x264>
 7ba:	ea0693e3          	bnez	a3,660 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 7be:	f8b58513          	addi	a0,a1,-117
 7c2:	e119                	bnez	a0,7c8 <vprintf+0x26e>
 7c4:	ea071be3          	bnez	a4,67a <vprintf+0x120>
      } else if (c0 == 'x') {
 7c8:	07800513          	li	a0,120
 7cc:	eca784e3          	beq	a5,a0,694 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 7d0:	f8860613          	addi	a2,a2,-120
 7d4:	e219                	bnez	a2,7da <vprintf+0x280>
 7d6:	ec069be3          	bnez	a3,6ac <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 7da:	f8858593          	addi	a1,a1,-120
 7de:	e199                	bnez	a1,7e4 <vprintf+0x28a>
 7e0:	ee0713e3          	bnez	a4,6c6 <vprintf+0x16c>
      } else if (c0 == 'p') {
 7e4:	07000713          	li	a4,112
 7e8:	eee78ce3          	beq	a5,a4,6e0 <vprintf+0x186>
      } else if (c0 == 'c') {
 7ec:	06300713          	li	a4,99
 7f0:	f2e78ce3          	beq	a5,a4,728 <vprintf+0x1ce>
      } else if (c0 == 's') {
 7f4:	07300713          	li	a4,115
 7f8:	f4e782e3          	beq	a5,a4,73c <vprintf+0x1e2>
      } else if (c0 == '%') {
 7fc:	02500713          	li	a4,37
 800:	f6e787e3          	beq	a5,a4,76e <vprintf+0x214>
        putc(fd, '%');
 804:	02500593          	li	a1,37
 808:	855a                	mv	a0,s6
 80a:	c95ff0ef          	jal	49e <putc>
        putc(fd, c0);
 80e:	85a6                	mv	a1,s1
 810:	855a                	mv	a0,s6
 812:	c8dff0ef          	jal	49e <putc>
      state = 0;
 816:	4981                	li	s3,0
 818:	b359                	j	59e <vprintf+0x44>

000000000000081a <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 81a:	715d                	addi	sp,sp,-80
 81c:	ec06                	sd	ra,24(sp)
 81e:	e822                	sd	s0,16(sp)
 820:	1000                	addi	s0,sp,32
 822:	e010                	sd	a2,0(s0)
 824:	e414                	sd	a3,8(s0)
 826:	e818                	sd	a4,16(s0)
 828:	ec1c                	sd	a5,24(s0)
 82a:	03043023          	sd	a6,32(s0)
 82e:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 832:	8622                	mv	a2,s0
 834:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 838:	d23ff0ef          	jal	55a <vprintf>
}
 83c:	60e2                	ld	ra,24(sp)
 83e:	6442                	ld	s0,16(sp)
 840:	6161                	addi	sp,sp,80
 842:	8082                	ret

0000000000000844 <printf>:

void
printf(const char *fmt, ...)
{
 844:	711d                	addi	sp,sp,-96
 846:	ec06                	sd	ra,24(sp)
 848:	e822                	sd	s0,16(sp)
 84a:	1000                	addi	s0,sp,32
 84c:	e40c                	sd	a1,8(s0)
 84e:	e810                	sd	a2,16(s0)
 850:	ec14                	sd	a3,24(s0)
 852:	f018                	sd	a4,32(s0)
 854:	f41c                	sd	a5,40(s0)
 856:	03043823          	sd	a6,48(s0)
 85a:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 85e:	00840613          	addi	a2,s0,8
 862:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 866:	85aa                	mv	a1,a0
 868:	4505                	li	a0,1
 86a:	cf1ff0ef          	jal	55a <vprintf>
}
 86e:	60e2                	ld	ra,24(sp)
 870:	6442                	ld	s0,16(sp)
 872:	6125                	addi	sp,sp,96
 874:	8082                	ret

0000000000000876 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 876:	1141                	addi	sp,sp,-16
 878:	e406                	sd	ra,8(sp)
 87a:	e022                	sd	s0,0(sp)
 87c:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 87e:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 882:	00000797          	auipc	a5,0x0
 886:	77e7b783          	ld	a5,1918(a5) # 1000 <freep>
 88a:	a039                	j	898 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 88c:	6398                	ld	a4,0(a5)
 88e:	00e7e463          	bltu	a5,a4,896 <free+0x20>
 892:	00e6ea63          	bltu	a3,a4,8a6 <free+0x30>
{
 896:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 898:	fed7fae3          	bgeu	a5,a3,88c <free+0x16>
 89c:	6398                	ld	a4,0(a5)
 89e:	00e6e463          	bltu	a3,a4,8a6 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8a2:	fee7eae3          	bltu	a5,a4,896 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 8a6:	ff852583          	lw	a1,-8(a0)
 8aa:	6390                	ld	a2,0(a5)
 8ac:	02059813          	slli	a6,a1,0x20
 8b0:	01c85713          	srli	a4,a6,0x1c
 8b4:	9736                	add	a4,a4,a3
 8b6:	02e60563          	beq	a2,a4,8e0 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 8ba:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 8be:	4790                	lw	a2,8(a5)
 8c0:	02061593          	slli	a1,a2,0x20
 8c4:	01c5d713          	srli	a4,a1,0x1c
 8c8:	973e                	add	a4,a4,a5
 8ca:	02e68263          	beq	a3,a4,8ee <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 8ce:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 8d0:	00000717          	auipc	a4,0x0
 8d4:	72f73823          	sd	a5,1840(a4) # 1000 <freep>
}
 8d8:	60a2                	ld	ra,8(sp)
 8da:	6402                	ld	s0,0(sp)
 8dc:	0141                	addi	sp,sp,16
 8de:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 8e0:	4618                	lw	a4,8(a2)
 8e2:	9f2d                	addw	a4,a4,a1
 8e4:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 8e8:	6398                	ld	a4,0(a5)
 8ea:	6310                	ld	a2,0(a4)
 8ec:	b7f9                	j	8ba <free+0x44>
    p->s.size += bp->s.size;
 8ee:	ff852703          	lw	a4,-8(a0)
 8f2:	9f31                	addw	a4,a4,a2
 8f4:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 8f6:	ff053683          	ld	a3,-16(a0)
 8fa:	bfd1                	j	8ce <free+0x58>

00000000000008fc <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 8fc:	7139                	addi	sp,sp,-64
 8fe:	fc06                	sd	ra,56(sp)
 900:	f822                	sd	s0,48(sp)
 902:	f04a                	sd	s2,32(sp)
 904:	ec4e                	sd	s3,24(sp)
 906:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 908:	02051993          	slli	s3,a0,0x20
 90c:	0209d993          	srli	s3,s3,0x20
 910:	09bd                	addi	s3,s3,15
 912:	0049d993          	srli	s3,s3,0x4
 916:	2985                	addiw	s3,s3,1
 918:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 91a:	00000517          	auipc	a0,0x0
 91e:	6e653503          	ld	a0,1766(a0) # 1000 <freep>
 922:	c905                	beqz	a0,952 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 924:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 926:	4798                	lw	a4,8(a5)
 928:	09377663          	bgeu	a4,s3,9b4 <malloc+0xb8>
 92c:	f426                	sd	s1,40(sp)
 92e:	e852                	sd	s4,16(sp)
 930:	e456                	sd	s5,8(sp)
 932:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 934:	8a4e                	mv	s4,s3
 936:	6705                	lui	a4,0x1
 938:	00e9f363          	bgeu	s3,a4,93e <malloc+0x42>
 93c:	6a05                	lui	s4,0x1
 93e:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 942:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 946:	00000497          	auipc	s1,0x0
 94a:	6ba48493          	addi	s1,s1,1722 # 1000 <freep>
  if (p == SBRK_ERROR)
 94e:	5afd                	li	s5,-1
 950:	a83d                	j	98e <malloc+0x92>
 952:	f426                	sd	s1,40(sp)
 954:	e852                	sd	s4,16(sp)
 956:	e456                	sd	s5,8(sp)
 958:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 95a:	00000797          	auipc	a5,0x0
 95e:	6b678793          	addi	a5,a5,1718 # 1010 <base>
 962:	00000717          	auipc	a4,0x0
 966:	68f73f23          	sd	a5,1694(a4) # 1000 <freep>
 96a:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 96c:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 970:	b7d1                	j	934 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 972:	6398                	ld	a4,0(a5)
 974:	e118                	sd	a4,0(a0)
 976:	a899                	j	9cc <malloc+0xd0>
  hp->s.size = nu;
 978:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 97c:	0541                	addi	a0,a0,16
 97e:	ef9ff0ef          	jal	876 <free>
  return freep;
 982:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 984:	c125                	beqz	a0,9e4 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 986:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 988:	4798                	lw	a4,8(a5)
 98a:	03277163          	bgeu	a4,s2,9ac <malloc+0xb0>
    if (p == freep)
 98e:	6098                	ld	a4,0(s1)
 990:	853e                	mv	a0,a5
 992:	fef71ae3          	bne	a4,a5,986 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 996:	8552                	mv	a0,s4
 998:	a1bff0ef          	jal	3b2 <sbrk>
  if (p == SBRK_ERROR)
 99c:	fd551ee3          	bne	a0,s5,978 <malloc+0x7c>
        return 0;
 9a0:	4501                	li	a0,0
 9a2:	74a2                	ld	s1,40(sp)
 9a4:	6a42                	ld	s4,16(sp)
 9a6:	6aa2                	ld	s5,8(sp)
 9a8:	6b02                	ld	s6,0(sp)
 9aa:	a03d                	j	9d8 <malloc+0xdc>
 9ac:	74a2                	ld	s1,40(sp)
 9ae:	6a42                	ld	s4,16(sp)
 9b0:	6aa2                	ld	s5,8(sp)
 9b2:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 9b4:	fae90fe3          	beq	s2,a4,972 <malloc+0x76>
        p->s.size -= nunits;
 9b8:	4137073b          	subw	a4,a4,s3
 9bc:	c798                	sw	a4,8(a5)
        p += p->s.size;
 9be:	02071693          	slli	a3,a4,0x20
 9c2:	01c6d713          	srli	a4,a3,0x1c
 9c6:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 9c8:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 9cc:	00000717          	auipc	a4,0x0
 9d0:	62a73a23          	sd	a0,1588(a4) # 1000 <freep>
      return (void *)(p + 1);
 9d4:	01078513          	addi	a0,a5,16
  }
}
 9d8:	70e2                	ld	ra,56(sp)
 9da:	7442                	ld	s0,48(sp)
 9dc:	7902                	ld	s2,32(sp)
 9de:	69e2                	ld	s3,24(sp)
 9e0:	6121                	addi	sp,sp,64
 9e2:	8082                	ret
 9e4:	74a2                	ld	s1,40(sp)
 9e6:	6a42                	ld	s4,16(sp)
 9e8:	6aa2                	ld	s5,8(sp)
 9ea:	6b02                	ld	s6,0(sp)
 9ec:	b7f5                	j	9d8 <malloc+0xdc>
