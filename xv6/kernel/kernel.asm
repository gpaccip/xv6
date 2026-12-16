
kernel/kernel:     formato del fichero elf64-littleriscv


Desensamblado de la sección .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000a117          	auipc	sp,0xa
    80000004:	3e813103          	ld	sp,1000(sp) # 8000a3e8 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	042000ef          	jal	80000058 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e406                	sd	ra,8(sp)
    80000020:	e022                	sd	s0,0(sp)
    80000022:	0800                	addi	s0,sp,16
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    80000024:	30a027f3          	csrr	a5,0x30a
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | MENVCFG_STCE);
    80000028:	577d                	li	a4,-1
    8000002a:	177e                	slli	a4,a4,0x3f
    8000002c:	8fd9                	or	a5,a5,a4

static inline void
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    8000002e:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r"(x));
    80000032:	306027f3          	csrr	a5,mcounteren

  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000036:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r"(x));
    8000003a:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r"(x));
    8000003e:	c01027f3          	rdtime	a5

  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    80000042:	000f4737          	lui	a4,0xf4
    80000046:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    8000004a:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    8000004c:	14d79073          	csrw	stimecmp,a5
}
    80000050:	60a2                	ld	ra,8(sp)
    80000052:	6402                	ld	s0,0(sp)
    80000054:	0141                	addi	sp,sp,16
    80000056:	8082                	ret

0000000080000058 <start>:
{
    80000058:	1141                	addi	sp,sp,-16
    8000005a:	e406                	sd	ra,8(sp)
    8000005c:	e022                	sd	s0,0(sp)
    8000005e:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r"(x));
    80000060:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000064:	7779                	lui	a4,0xffffe
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdb0c7>
    8000006a:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    8000006c:	6705                	lui	a4,0x1
    8000006e:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80000072:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    80000074:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    80000078:	00001797          	auipc	a5,0x1
    8000007c:	e6a78793          	addi	a5,a5,-406 # 80000ee2 <main>
    80000080:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r"(x));
    80000084:	4781                	li	a5,0
    80000086:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r"(x));
    8000008a:	67c1                	lui	a5,0x10
    8000008c:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    8000008e:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r"(x));
    80000092:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r"(x));
    80000096:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    8000009a:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r"(x));
    8000009e:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r"(x));
    800000a2:	57fd                	li	a5,-1
    800000a4:	83a9                	srli	a5,a5,0xa
    800000a6:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r"(x));
    800000aa:	47bd                	li	a5,15
    800000ac:	3a079073          	csrw	pmpcfg0,a5
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    800000b0:	30a027f3          	csrr	a5,0x30a
  w_menvcfg(r_menvcfg() | MENVCFG_ADUE);
    800000b4:	4705                	li	a4,1
    800000b6:	1776                	slli	a4,a4,0x3d
    800000b8:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    800000ba:	30a79073          	csrw	0x30a,a5
  timerinit();
    800000be:	f5fff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r"(x));
    800000c2:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c6:	2781                	sext.w	a5,a5
}

static inline void
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r"(x));
    800000c8:	823e                	mv	tp,a5
  asm volatile("mret");
    800000ca:	30200073          	mret
}
    800000ce:	60a2                	ld	ra,8(sp)
    800000d0:	6402                	ld	s0,0(sp)
    800000d2:	0141                	addi	sp,sp,16
    800000d4:	8082                	ret

00000000800000d6 <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d6:	7119                	addi	sp,sp,-128
    800000d8:	fc86                	sd	ra,120(sp)
    800000da:	f8a2                	sd	s0,112(sp)
    800000dc:	f4a6                	sd	s1,104(sp)
    800000de:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while (i < n) {
    800000e0:	06c05b63          	blez	a2,80000156 <consolewrite+0x80>
    800000e4:	f0ca                	sd	s2,96(sp)
    800000e6:	ecce                	sd	s3,88(sp)
    800000e8:	e8d2                	sd	s4,80(sp)
    800000ea:	e4d6                	sd	s5,72(sp)
    800000ec:	e0da                	sd	s6,64(sp)
    800000ee:	fc5e                	sd	s7,56(sp)
    800000f0:	f862                	sd	s8,48(sp)
    800000f2:	f466                	sd	s9,40(sp)
    800000f4:	f06a                	sd	s10,32(sp)
    800000f6:	8b2a                	mv	s6,a0
    800000f8:	8bae                	mv	s7,a1
    800000fa:	8a32                	mv	s4,a2
  int i = 0;
    800000fc:	4481                	li	s1,0
    int nn = sizeof(buf);
    if (nn > n - i)
    800000fe:	02000c93          	li	s9,32
    80000102:	02000d13          	li	s10,32
      nn = n - i;
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000106:	f8040a93          	addi	s5,s0,-128
    8000010a:	5c7d                	li	s8,-1
    8000010c:	a025                	j	80000134 <consolewrite+0x5e>
    if (nn > n - i)
    8000010e:	0009099b          	sext.w	s3,s2
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000112:	86ce                	mv	a3,s3
    80000114:	01748633          	add	a2,s1,s7
    80000118:	85da                	mv	a1,s6
    8000011a:	8556                	mv	a0,s5
    8000011c:	266020ef          	jal	80002382 <either_copyin>
    80000120:	03850d63          	beq	a0,s8,8000015a <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80000124:	85ce                	mv	a1,s3
    80000126:	8556                	mv	a0,s5
    80000128:	7c2000ef          	jal	800008ea <uartwrite>
    i += nn;
    8000012c:	009904bb          	addw	s1,s2,s1
  while (i < n) {
    80000130:	0144d963          	bge	s1,s4,80000142 <consolewrite+0x6c>
    if (nn > n - i)
    80000134:	409a07bb          	subw	a5,s4,s1
    80000138:	893e                	mv	s2,a5
    8000013a:	fcfcdae3          	bge	s9,a5,8000010e <consolewrite+0x38>
    8000013e:	896a                	mv	s2,s10
    80000140:	b7f9                	j	8000010e <consolewrite+0x38>
    80000142:	7906                	ld	s2,96(sp)
    80000144:	69e6                	ld	s3,88(sp)
    80000146:	6a46                	ld	s4,80(sp)
    80000148:	6aa6                	ld	s5,72(sp)
    8000014a:	6b06                	ld	s6,64(sp)
    8000014c:	7be2                	ld	s7,56(sp)
    8000014e:	7c42                	ld	s8,48(sp)
    80000150:	7ca2                	ld	s9,40(sp)
    80000152:	7d02                	ld	s10,32(sp)
    80000154:	a821                	j	8000016c <consolewrite+0x96>
  int i = 0;
    80000156:	4481                	li	s1,0
    80000158:	a811                	j	8000016c <consolewrite+0x96>
    8000015a:	7906                	ld	s2,96(sp)
    8000015c:	69e6                	ld	s3,88(sp)
    8000015e:	6a46                	ld	s4,80(sp)
    80000160:	6aa6                	ld	s5,72(sp)
    80000162:	6b06                	ld	s6,64(sp)
    80000164:	7be2                	ld	s7,56(sp)
    80000166:	7c42                	ld	s8,48(sp)
    80000168:	7ca2                	ld	s9,40(sp)
    8000016a:	7d02                	ld	s10,32(sp)
  }

  return i;
}
    8000016c:	8526                	mv	a0,s1
    8000016e:	70e6                	ld	ra,120(sp)
    80000170:	7446                	ld	s0,112(sp)
    80000172:	74a6                	ld	s1,104(sp)
    80000174:	6109                	addi	sp,sp,128
    80000176:	8082                	ret

0000000080000178 <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000178:	711d                	addi	sp,sp,-96
    8000017a:	ec86                	sd	ra,88(sp)
    8000017c:	e8a2                	sd	s0,80(sp)
    8000017e:	e4a6                	sd	s1,72(sp)
    80000180:	e0ca                	sd	s2,64(sp)
    80000182:	fc4e                	sd	s3,56(sp)
    80000184:	f852                	sd	s4,48(sp)
    80000186:	f05a                	sd	s6,32(sp)
    80000188:	ec5e                	sd	s7,24(sp)
    8000018a:	1080                	addi	s0,sp,96
    8000018c:	8b2a                	mv	s6,a0
    8000018e:	8a2e                	mv	s4,a1
    80000190:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000192:	8bb2                	mv	s7,a2
  acquire(&cons.lock);
    80000194:	00012517          	auipc	a0,0x12
    80000198:	29c50513          	addi	a0,a0,668 # 80012430 <cons>
    8000019c:	2d1000ef          	jal	80000c6c <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00012497          	auipc	s1,0x12
    800001a4:	29048493          	addi	s1,s1,656 # 80012430 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00012917          	auipc	s2,0x12
    800001ac:	32090913          	addi	s2,s2,800 # 800124c8 <cons+0x98>
  while (n > 0) {
    800001b0:	0d305263          	blez	s3,80000274 <consoleread+0xfc>
    while (cons.r == cons.w) {
    800001b4:	0984a783          	lw	a5,152(s1)
    800001b8:	09c4a703          	lw	a4,156(s1)
    800001bc:	0af71763          	bne	a4,a5,8000026a <consoleread+0xf2>
      if (killed(myproc())) {
    800001c0:	7cc010ef          	jal	8000198c <myproc>
    800001c4:	03e020ef          	jal	80002202 <killed>
    800001c8:	e925                	bnez	a0,80000238 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    800001ca:	854a                	mv	a0,s2
    800001cc:	5d9010ef          	jal	80001fa4 <sleep_prepare>
      release(&cons.lock);
    800001d0:	8526                	mv	a0,s1
    800001d2:	323000ef          	jal	80000cf4 <release>
      sleep();
    800001d6:	60b010ef          	jal	80001fe0 <sleep>
      acquire(&cons.lock);
    800001da:	8526                	mv	a0,s1
    800001dc:	291000ef          	jal	80000c6c <acquire>
    while (cons.r == cons.w) {
    800001e0:	0984a783          	lw	a5,152(s1)
    800001e4:	09c4a703          	lw	a4,156(s1)
    800001e8:	fcf70ce3          	beq	a4,a5,800001c0 <consoleread+0x48>
    800001ec:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001ee:	00012717          	auipc	a4,0x12
    800001f2:	24270713          	addi	a4,a4,578 # 80012430 <cons>
    800001f6:	0017869b          	addiw	a3,a5,1
    800001fa:	08d72c23          	sw	a3,152(a4)
    800001fe:	07f7f693          	andi	a3,a5,127
    80000202:	9736                	add	a4,a4,a3
    80000204:	01874703          	lbu	a4,24(a4)
    80000208:	00070a9b          	sext.w	s5,a4

    if (c == C('D')) { // end-of-file
    8000020c:	4691                	li	a3,4
    8000020e:	04da8663          	beq	s5,a3,8000025a <consoleread+0xe2>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80000212:	fae407a3          	sb	a4,-81(s0)
    if (either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000216:	4685                	li	a3,1
    80000218:	faf40613          	addi	a2,s0,-81
    8000021c:	85d2                	mv	a1,s4
    8000021e:	855a                	mv	a0,s6
    80000220:	116020ef          	jal	80002336 <either_copyout>
    80000224:	57fd                	li	a5,-1
    80000226:	04f50663          	beq	a0,a5,80000272 <consoleread+0xfa>
      break;

    dst++;
    8000022a:	0a05                	addi	s4,s4,1
    --n;
    8000022c:	39fd                	addiw	s3,s3,-1

    if (c == '\n') {
    8000022e:	47a9                	li	a5,10
    80000230:	04fa8b63          	beq	s5,a5,80000286 <consoleread+0x10e>
    80000234:	7aa2                	ld	s5,40(sp)
    80000236:	bfad                	j	800001b0 <consoleread+0x38>
        release(&cons.lock);
    80000238:	00012517          	auipc	a0,0x12
    8000023c:	1f850513          	addi	a0,a0,504 # 80012430 <cons>
    80000240:	2b5000ef          	jal	80000cf4 <release>
        return -1;
    80000244:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000246:	60e6                	ld	ra,88(sp)
    80000248:	6446                	ld	s0,80(sp)
    8000024a:	64a6                	ld	s1,72(sp)
    8000024c:	6906                	ld	s2,64(sp)
    8000024e:	79e2                	ld	s3,56(sp)
    80000250:	7a42                	ld	s4,48(sp)
    80000252:	7b02                	ld	s6,32(sp)
    80000254:	6be2                	ld	s7,24(sp)
    80000256:	6125                	addi	sp,sp,96
    80000258:	8082                	ret
      if (n < target) {
    8000025a:	0179fa63          	bgeu	s3,s7,8000026e <consoleread+0xf6>
        cons.r--;
    8000025e:	00012717          	auipc	a4,0x12
    80000262:	26f72523          	sw	a5,618(a4) # 800124c8 <cons+0x98>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00012517          	auipc	a0,0x12
    80000278:	1bc50513          	addi	a0,a0,444 # 80012430 <cons>
    8000027c:	279000ef          	jal	80000cf4 <release>
  return target - n;
    80000280:	413b853b          	subw	a0,s7,s3
    80000284:	b7c9                	j	80000246 <consoleread+0xce>
    80000286:	7aa2                	ld	s5,40(sp)
    80000288:	b7f5                	j	80000274 <consoleread+0xfc>

000000008000028a <consputc>:
{
    8000028a:	1141                	addi	sp,sp,-16
    8000028c:	e406                	sd	ra,8(sp)
    8000028e:	e022                	sd	s0,0(sp)
    80000290:	0800                	addi	s0,sp,16
  if (c == BACKSPACE) {
    80000292:	10000793          	li	a5,256
    80000296:	00f50863          	beq	a0,a5,800002a6 <consputc+0x1c>
    uartputc_sync(c);
    8000029a:	6f6000ef          	jal	80000990 <uartputc_sync>
}
    8000029e:	60a2                	ld	ra,8(sp)
    800002a0:	6402                	ld	s0,0(sp)
    800002a2:	0141                	addi	sp,sp,16
    800002a4:	8082                	ret
    uartputc_sync('\b');
    800002a6:	4521                	li	a0,8
    800002a8:	6e8000ef          	jal	80000990 <uartputc_sync>
    uartputc_sync(' ');
    800002ac:	02000513          	li	a0,32
    800002b0:	6e0000ef          	jal	80000990 <uartputc_sync>
    uartputc_sync('\b');
    800002b4:	4521                	li	a0,8
    800002b6:	6da000ef          	jal	80000990 <uartputc_sync>
    800002ba:	b7d5                	j	8000029e <consputc+0x14>

00000000800002bc <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002bc:	1101                	addi	sp,sp,-32
    800002be:	ec06                	sd	ra,24(sp)
    800002c0:	e822                	sd	s0,16(sp)
    800002c2:	e426                	sd	s1,8(sp)
    800002c4:	1000                	addi	s0,sp,32
    800002c6:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002c8:	00012517          	auipc	a0,0x12
    800002cc:	16850513          	addi	a0,a0,360 # 80012430 <cons>
    800002d0:	19d000ef          	jal	80000c6c <acquire>

  switch (c) {
    800002d4:	47d5                	li	a5,21
    800002d6:	08f48d63          	beq	s1,a5,80000370 <consoleintr+0xb4>
    800002da:	0297c563          	blt	a5,s1,80000304 <consoleintr+0x48>
    800002de:	47a1                	li	a5,8
    800002e0:	0ef48263          	beq	s1,a5,800003c4 <consoleintr+0x108>
    800002e4:	47c1                	li	a5,16
    800002e6:	10f49363          	bne	s1,a5,800003ec <consoleintr+0x130>
  case C('P'): // Print process list.
    procdump();
    800002ea:	0e4020ef          	jal	800023ce <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ee:	00012517          	auipc	a0,0x12
    800002f2:	14250513          	addi	a0,a0,322 # 80012430 <cons>
    800002f6:	1ff000ef          	jal	80000cf4 <release>
}
    800002fa:	60e2                	ld	ra,24(sp)
    800002fc:	6442                	ld	s0,16(sp)
    800002fe:	64a2                	ld	s1,8(sp)
    80000300:	6105                	addi	sp,sp,32
    80000302:	8082                	ret
  switch (c) {
    80000304:	07f00793          	li	a5,127
    80000308:	0af48e63          	beq	s1,a5,800003c4 <consoleintr+0x108>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    8000030c:	00012717          	auipc	a4,0x12
    80000310:	12470713          	addi	a4,a4,292 # 80012430 <cons>
    80000314:	0a072783          	lw	a5,160(a4)
    80000318:	09872703          	lw	a4,152(a4)
    8000031c:	9f99                	subw	a5,a5,a4
    8000031e:	07f00713          	li	a4,127
    80000322:	fcf766e3          	bltu	a4,a5,800002ee <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000326:	47b5                	li	a5,13
    80000328:	0cf48563          	beq	s1,a5,800003f2 <consoleintr+0x136>
      consputc(c);
    8000032c:	8526                	mv	a0,s1
    8000032e:	f5dff0ef          	jal	8000028a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000332:	00012717          	auipc	a4,0x12
    80000336:	0fe70713          	addi	a4,a4,254 # 80012430 <cons>
    8000033a:	0a072683          	lw	a3,160(a4)
    8000033e:	0016879b          	addiw	a5,a3,1
    80000342:	863e                	mv	a2,a5
    80000344:	0af72023          	sw	a5,160(a4)
    80000348:	07f6f693          	andi	a3,a3,127
    8000034c:	9736                	add	a4,a4,a3
    8000034e:	00970c23          	sb	s1,24(a4)
      if (c == '\n' || c == C('D') || cons.e - cons.r == INPUT_BUF_SIZE) {
    80000352:	ff648713          	addi	a4,s1,-10
    80000356:	c371                	beqz	a4,8000041a <consoleintr+0x15e>
    80000358:	14f1                	addi	s1,s1,-4
    8000035a:	c0e1                	beqz	s1,8000041a <consoleintr+0x15e>
    8000035c:	00012717          	auipc	a4,0x12
    80000360:	16c72703          	lw	a4,364(a4) # 800124c8 <cons+0x98>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00012717          	auipc	a4,0x12
    80000376:	0be70713          	addi	a4,a4,190 # 80012430 <cons>
    8000037a:	0a072783          	lw	a5,160(a4)
    8000037e:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00012497          	auipc	s1,0x12
    80000386:	0ae48493          	addi	s1,s1,174 # 80012430 <cons>
    while (cons.e != cons.w &&
    8000038a:	4929                	li	s2,10
    8000038c:	02f70863          	beq	a4,a5,800003bc <consoleintr+0x100>
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000390:	37fd                	addiw	a5,a5,-1
    80000392:	07f7f713          	andi	a4,a5,127
    80000396:	9726                	add	a4,a4,s1
    while (cons.e != cons.w &&
    80000398:	01874703          	lbu	a4,24(a4)
    8000039c:	03270263          	beq	a4,s2,800003c0 <consoleintr+0x104>
      cons.e--;
    800003a0:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003a4:	10000513          	li	a0,256
    800003a8:	ee3ff0ef          	jal	8000028a <consputc>
    while (cons.e != cons.w &&
    800003ac:	0a04a783          	lw	a5,160(s1)
    800003b0:	09c4a703          	lw	a4,156(s1)
    800003b4:	fcf71ee3          	bne	a4,a5,80000390 <consoleintr+0xd4>
    800003b8:	6902                	ld	s2,0(sp)
    800003ba:	bf15                	j	800002ee <consoleintr+0x32>
    800003bc:	6902                	ld	s2,0(sp)
    800003be:	bf05                	j	800002ee <consoleintr+0x32>
    800003c0:	6902                	ld	s2,0(sp)
    800003c2:	b735                	j	800002ee <consoleintr+0x32>
    if (cons.e != cons.w) {
    800003c4:	00012717          	auipc	a4,0x12
    800003c8:	06c70713          	addi	a4,a4,108 # 80012430 <cons>
    800003cc:	0a072783          	lw	a5,160(a4)
    800003d0:	09c72703          	lw	a4,156(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00012717          	auipc	a4,0x12
    800003de:	0ef72b23          	sw	a5,246(a4) # 800124d0 <cons+0xa0>
      consputc(BACKSPACE);
    800003e2:	10000513          	li	a0,256
    800003e6:	ea5ff0ef          	jal	8000028a <consputc>
    800003ea:	b711                	j	800002ee <consoleintr+0x32>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    800003ec:	f00481e3          	beqz	s1,800002ee <consoleintr+0x32>
    800003f0:	bf31                	j	8000030c <consoleintr+0x50>
      consputc(c);
    800003f2:	4529                	li	a0,10
    800003f4:	e97ff0ef          	jal	8000028a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003f8:	00012797          	auipc	a5,0x12
    800003fc:	03878793          	addi	a5,a5,56 # 80012430 <cons>
    80000400:	0a07a703          	lw	a4,160(a5)
    80000404:	0017069b          	addiw	a3,a4,1
    80000408:	8636                	mv	a2,a3
    8000040a:	0ad7a023          	sw	a3,160(a5)
    8000040e:	07f77713          	andi	a4,a4,127
    80000412:	97ba                	add	a5,a5,a4
    80000414:	4729                	li	a4,10
    80000416:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000041a:	00012797          	auipc	a5,0x12
    8000041e:	0ac7a923          	sw	a2,178(a5) # 800124cc <cons+0x9c>
        wakeup(&cons.r);
    80000422:	00012517          	auipc	a0,0x12
    80000426:	0a650513          	addi	a0,a0,166 # 800124c8 <cons+0x98>
    8000042a:	3e7010ef          	jal	80002010 <wakeup>
    8000042e:	b5c1                	j	800002ee <consoleintr+0x32>

0000000080000430 <consoleinit>:

void
consoleinit(void)
{
    80000430:	1141                	addi	sp,sp,-16
    80000432:	e406                	sd	ra,8(sp)
    80000434:	e022                	sd	s0,0(sp)
    80000436:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    80000438:	00007597          	auipc	a1,0x7
    8000043c:	bc858593          	addi	a1,a1,-1080 # 80007000 <etext>
    80000440:	00012517          	auipc	a0,0x12
    80000444:	ff050513          	addi	a0,a0,-16 # 80012430 <cons>
    80000448:	7a4000ef          	jal	80000bec <initlock>

  uartinit();
    8000044c:	448000ef          	jal	80000894 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00022797          	auipc	a5,0x22
    80000454:	15078793          	addi	a5,a5,336 # 800225a0 <devsw>
    80000458:	00000717          	auipc	a4,0x0
    8000045c:	d2070713          	addi	a4,a4,-736 # 80000178 <consoleread>
    80000460:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000462:	00000717          	auipc	a4,0x0
    80000466:	c7470713          	addi	a4,a4,-908 # 800000d6 <consolewrite>
    8000046a:	ef98                	sd	a4,24(a5)
}
    8000046c:	60a2                	ld	ra,8(sp)
    8000046e:	6402                	ld	s0,0(sp)
    80000470:	0141                	addi	sp,sp,16
    80000472:	8082                	ret

0000000080000474 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000474:	7139                	addi	sp,sp,-64
    80000476:	fc06                	sd	ra,56(sp)
    80000478:	f822                	sd	s0,48(sp)
    8000047a:	f04a                	sd	s2,32(sp)
    8000047c:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if (sign && (sign = (xx < 0)))
    8000047e:	c219                	beqz	a2,80000484 <printint+0x10>
    80000480:	08054163          	bltz	a0,80000502 <printint+0x8e>
    x = -xx;
  else
    x = xx;
    80000484:	4301                	li	t1,0

  i = 0;
    80000486:	fc840913          	addi	s2,s0,-56
    x = xx;
    8000048a:	86ca                	mv	a3,s2
  i = 0;
    8000048c:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    8000048e:	00007817          	auipc	a6,0x7
    80000492:	2a280813          	addi	a6,a6,674 # 80007730 <digits>
    80000496:	88ba                	mv	a7,a4
    80000498:	0017061b          	addiw	a2,a4,1
    8000049c:	8732                	mv	a4,a2
    8000049e:	02b577b3          	remu	a5,a0,a1
    800004a2:	97c2                	add	a5,a5,a6
    800004a4:	0007c783          	lbu	a5,0(a5)
    800004a8:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    800004ac:	87aa                	mv	a5,a0
    800004ae:	02b55533          	divu	a0,a0,a1
    800004b2:	0685                	addi	a3,a3,1
    800004b4:	feb7f1e3          	bgeu	a5,a1,80000496 <printint+0x22>

  if (sign)
    800004b8:	00030c63          	beqz	t1,800004d0 <printint+0x5c>
    buf[i++] = '-';
    800004bc:	fe060793          	addi	a5,a2,-32
    800004c0:	00878633          	add	a2,a5,s0
    800004c4:	02d00793          	li	a5,45
    800004c8:	fef60423          	sb	a5,-24(a2)
    800004cc:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    800004d0:	02e05463          	blez	a4,800004f8 <printint+0x84>
    800004d4:	f426                	sd	s1,40(sp)
    800004d6:	377d                	addiw	a4,a4,-1
    800004d8:	00e904b3          	add	s1,s2,a4
    800004dc:	197d                	addi	s2,s2,-1
    800004de:	993a                	add	s2,s2,a4
    800004e0:	1702                	slli	a4,a4,0x20
    800004e2:	9301                	srli	a4,a4,0x20
    800004e4:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    800004e8:	0004c503          	lbu	a0,0(s1)
    800004ec:	d9fff0ef          	jal	8000028a <consputc>
  while (--i >= 0)
    800004f0:	14fd                	addi	s1,s1,-1
    800004f2:	ff249be3          	bne	s1,s2,800004e8 <printint+0x74>
    800004f6:	74a2                	ld	s1,40(sp)
}
    800004f8:	70e2                	ld	ra,56(sp)
    800004fa:	7442                	ld	s0,48(sp)
    800004fc:	7902                	ld	s2,32(sp)
    800004fe:	6121                	addi	sp,sp,64
    80000500:	8082                	ret
    x = -xx;
    80000502:	40a00533          	neg	a0,a0
  if (sign && (sign = (xx < 0)))
    80000506:	4305                	li	t1,1
    x = -xx;
    80000508:	bfbd                	j	80000486 <printint+0x12>

000000008000050a <printk>:
}

// Print to the console.
int
printk(char *fmt, ...)
{
    8000050a:	7131                	addi	sp,sp,-192
    8000050c:	fc86                	sd	ra,120(sp)
    8000050e:	f8a2                	sd	s0,112(sp)
    80000510:	f0ca                	sd	s2,96(sp)
    80000512:	0100                	addi	s0,sp,128
    80000514:	892a                	mv	s2,a0
    80000516:	e40c                	sd	a1,8(s0)
    80000518:	e810                	sd	a2,16(s0)
    8000051a:	ec14                	sd	a3,24(s0)
    8000051c:	f018                	sd	a4,32(s0)
    8000051e:	f41c                	sd	a5,40(s0)
    80000520:	03043823          	sd	a6,48(s0)
    80000524:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if (panicking == 0)
    80000528:	0000a797          	auipc	a5,0xa
    8000052c:	edc7a783          	lw	a5,-292(a5) # 8000a404 <panicking>
    80000530:	cf9d                	beqz	a5,8000056e <printk+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000532:	00840793          	addi	a5,s0,8
    80000536:	f8f43423          	sd	a5,-120(s0)
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    8000053a:	00094503          	lbu	a0,0(s2)
    8000053e:	22050663          	beqz	a0,8000076a <printk+0x260>
    80000542:	f4a6                	sd	s1,104(sp)
    80000544:	ecce                	sd	s3,88(sp)
    80000546:	e8d2                	sd	s4,80(sp)
    80000548:	e4d6                	sd	s5,72(sp)
    8000054a:	e0da                	sd	s6,64(sp)
    8000054c:	fc5e                	sd	s7,56(sp)
    8000054e:	f862                	sd	s8,48(sp)
    80000550:	f06a                	sd	s10,32(sp)
    80000552:	ec6e                	sd	s11,24(sp)
    80000554:	4a01                	li	s4,0
    if (cx != '%') {
    80000556:	02500993          	li	s3,37
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if (c0 == 'u') {
    8000055a:	07500c13          	li	s8,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if (c0 == 'x') {
    8000055e:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if (c0 == 'p') {
    80000562:	07000d93          	li	s11,112
      printint(va_arg(ap, uint64), 10, 0);
    80000566:	4b29                	li	s6,10
    if (c0 == 'd') {
    80000568:	06400b93          	li	s7,100
    8000056c:	a015                	j	80000590 <printk+0x86>
    acquire(&pr.lock);
    8000056e:	00012517          	auipc	a0,0x12
    80000572:	f6a50513          	addi	a0,a0,-150 # 800124d8 <pr>
    80000576:	6f6000ef          	jal	80000c6c <acquire>
    8000057a:	bf65                	j	80000532 <printk+0x28>
      consputc(cx);
    8000057c:	d0fff0ef          	jal	8000028a <consputc>
      continue;
    80000580:	84d2                	mv	s1,s4
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    80000582:	2485                	addiw	s1,s1,1
    80000584:	8a26                	mv	s4,s1
    80000586:	94ca                	add	s1,s1,s2
    80000588:	0004c503          	lbu	a0,0(s1)
    8000058c:	1c050663          	beqz	a0,80000758 <printk+0x24e>
    if (cx != '%') {
    80000590:	ff3516e3          	bne	a0,s3,8000057c <printk+0x72>
    i++;
    80000594:	001a079b          	addiw	a5,s4,1
    80000598:	84be                	mv	s1,a5
    c0 = fmt[i + 0] & 0xff;
    8000059a:	00f90733          	add	a4,s2,a5
    8000059e:	00074a83          	lbu	s5,0(a4)
    if (c0)
    800005a2:	200a8963          	beqz	s5,800007b4 <printk+0x2aa>
      c1 = fmt[i + 1] & 0xff;
    800005a6:	00174683          	lbu	a3,1(a4)
    if (c1)
    800005aa:	1e068c63          	beqz	a3,800007a2 <printk+0x298>
    if (c0 == 'd') {
    800005ae:	037a8863          	beq	s5,s7,800005de <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    800005b2:	f94a8713          	addi	a4,s5,-108
    800005b6:	00173713          	seqz	a4,a4
    800005ba:	f9c68613          	addi	a2,a3,-100
    800005be:	ee05                	bnez	a2,800005f6 <printk+0xec>
    800005c0:	cb1d                	beqz	a4,800005f6 <printk+0xec>
      printint(va_arg(ap, uint64), 10, 1);
    800005c2:	f8843783          	ld	a5,-120(s0)
    800005c6:	00878713          	addi	a4,a5,8
    800005ca:	f8e43423          	sd	a4,-120(s0)
    800005ce:	4605                	li	a2,1
    800005d0:	85da                	mv	a1,s6
    800005d2:	6388                	ld	a0,0(a5)
    800005d4:	ea1ff0ef          	jal	80000474 <printint>
      i += 1;
    800005d8:	002a049b          	addiw	s1,s4,2
    800005dc:	b75d                	j	80000582 <printk+0x78>
      printint(va_arg(ap, int), 10, 1);
    800005de:	f8843783          	ld	a5,-120(s0)
    800005e2:	00878713          	addi	a4,a5,8
    800005e6:	f8e43423          	sd	a4,-120(s0)
    800005ea:	4605                	li	a2,1
    800005ec:	85da                	mv	a1,s6
    800005ee:	4388                	lw	a0,0(a5)
    800005f0:	e85ff0ef          	jal	80000474 <printint>
    800005f4:	b779                	j	80000582 <printk+0x78>
      c2 = fmt[i + 2] & 0xff;
    800005f6:	97ca                	add	a5,a5,s2
    800005f8:	8636                	mv	a2,a3
    800005fa:	0027c683          	lbu	a3,2(a5)
    800005fe:	a2c9                	j	800007c0 <printk+0x2b6>
      printint(va_arg(ap, uint64), 10, 1);
    80000600:	f8843783          	ld	a5,-120(s0)
    80000604:	00878713          	addi	a4,a5,8
    80000608:	f8e43423          	sd	a4,-120(s0)
    8000060c:	4605                	li	a2,1
    8000060e:	45a9                	li	a1,10
    80000610:	6388                	ld	a0,0(a5)
    80000612:	e63ff0ef          	jal	80000474 <printint>
      i += 2;
    80000616:	003a049b          	addiw	s1,s4,3
    8000061a:	b7a5                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint32), 10, 0);
    8000061c:	f8843783          	ld	a5,-120(s0)
    80000620:	00878713          	addi	a4,a5,8
    80000624:	f8e43423          	sd	a4,-120(s0)
    80000628:	4601                	li	a2,0
    8000062a:	85da                	mv	a1,s6
    8000062c:	0007e503          	lwu	a0,0(a5)
    80000630:	e45ff0ef          	jal	80000474 <printint>
    80000634:	b7b9                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000636:	f8843783          	ld	a5,-120(s0)
    8000063a:	00878713          	addi	a4,a5,8
    8000063e:	f8e43423          	sd	a4,-120(s0)
    80000642:	4601                	li	a2,0
    80000644:	85da                	mv	a1,s6
    80000646:	6388                	ld	a0,0(a5)
    80000648:	e2dff0ef          	jal	80000474 <printint>
      i += 1;
    8000064c:	002a049b          	addiw	s1,s4,2
    80000650:	bf0d                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000652:	f8843783          	ld	a5,-120(s0)
    80000656:	00878713          	addi	a4,a5,8
    8000065a:	f8e43423          	sd	a4,-120(s0)
    8000065e:	4601                	li	a2,0
    80000660:	45a9                	li	a1,10
    80000662:	6388                	ld	a0,0(a5)
    80000664:	e11ff0ef          	jal	80000474 <printint>
      i += 2;
    80000668:	003a049b          	addiw	s1,s4,3
    8000066c:	bf19                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint32), 16, 0);
    8000066e:	f8843783          	ld	a5,-120(s0)
    80000672:	00878713          	addi	a4,a5,8
    80000676:	f8e43423          	sd	a4,-120(s0)
    8000067a:	4601                	li	a2,0
    8000067c:	45c1                	li	a1,16
    8000067e:	0007e503          	lwu	a0,0(a5)
    80000682:	df3ff0ef          	jal	80000474 <printint>
    80000686:	bdf5                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    80000688:	f8843783          	ld	a5,-120(s0)
    8000068c:	00878713          	addi	a4,a5,8
    80000690:	f8e43423          	sd	a4,-120(s0)
    80000694:	45c1                	li	a1,16
    80000696:	6388                	ld	a0,0(a5)
    80000698:	dddff0ef          	jal	80000474 <printint>
      i += 1;
    8000069c:	002a049b          	addiw	s1,s4,2
    800006a0:	b5cd                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    800006a2:	f8843783          	ld	a5,-120(s0)
    800006a6:	00878713          	addi	a4,a5,8
    800006aa:	f8e43423          	sd	a4,-120(s0)
    800006ae:	4601                	li	a2,0
    800006b0:	45c1                	li	a1,16
    800006b2:	6388                	ld	a0,0(a5)
    800006b4:	dc1ff0ef          	jal	80000474 <printint>
      i += 2;
    800006b8:	003a049b          	addiw	s1,s4,3
    800006bc:	b5d9                	j	80000582 <printk+0x78>
    800006be:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    800006c0:	f8843783          	ld	a5,-120(s0)
    800006c4:	00878713          	addi	a4,a5,8
    800006c8:	f8e43423          	sd	a4,-120(s0)
    800006cc:	0007ba83          	ld	s5,0(a5)
  consputc('0');
    800006d0:	03000513          	li	a0,48
    800006d4:	bb7ff0ef          	jal	8000028a <consputc>
  consputc('x');
    800006d8:	07800513          	li	a0,120
    800006dc:	bafff0ef          	jal	8000028a <consputc>
    800006e0:	4a41                	li	s4,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006e2:	00007c97          	auipc	s9,0x7
    800006e6:	04ec8c93          	addi	s9,s9,78 # 80007730 <digits>
    800006ea:	03cad793          	srli	a5,s5,0x3c
    800006ee:	97e6                	add	a5,a5,s9
    800006f0:	0007c503          	lbu	a0,0(a5)
    800006f4:	b97ff0ef          	jal	8000028a <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006f8:	0a92                	slli	s5,s5,0x4
    800006fa:	3a7d                	addiw	s4,s4,-1
    800006fc:	fe0a17e3          	bnez	s4,800006ea <printk+0x1e0>
    80000700:	7ca2                	ld	s9,40(sp)
    80000702:	b541                	j	80000582 <printk+0x78>
    } else if (c0 == 'c') {
      consputc(va_arg(ap, uint));
    80000704:	f8843783          	ld	a5,-120(s0)
    80000708:	00878713          	addi	a4,a5,8
    8000070c:	f8e43423          	sd	a4,-120(s0)
    80000710:	4388                	lw	a0,0(a5)
    80000712:	b79ff0ef          	jal	8000028a <consputc>
    80000716:	b5b5                	j	80000582 <printk+0x78>
    } else if (c0 == 's') {
      if ((s = va_arg(ap, char *)) == 0)
    80000718:	f8843783          	ld	a5,-120(s0)
    8000071c:	00878713          	addi	a4,a5,8
    80000720:	f8e43423          	sd	a4,-120(s0)
    80000724:	0007ba03          	ld	s4,0(a5)
    80000728:	000a0d63          	beqz	s4,80000742 <printk+0x238>
        s = "(null)";
      for (; *s; s++)
    8000072c:	000a4503          	lbu	a0,0(s4)
    80000730:	e40509e3          	beqz	a0,80000582 <printk+0x78>
        consputc(*s);
    80000734:	b57ff0ef          	jal	8000028a <consputc>
      for (; *s; s++)
    80000738:	0a05                	addi	s4,s4,1
    8000073a:	000a4503          	lbu	a0,0(s4)
    8000073e:	f97d                	bnez	a0,80000734 <printk+0x22a>
    80000740:	b589                	j	80000582 <printk+0x78>
        s = "(null)";
    80000742:	00007a17          	auipc	s4,0x7
    80000746:	8c6a0a13          	addi	s4,s4,-1850 # 80007008 <etext+0x8>
      for (; *s; s++)
    8000074a:	02800513          	li	a0,40
    8000074e:	b7dd                	j	80000734 <printk+0x22a>
    } else if (c0 == '%') {
      consputc('%');
    80000750:	8556                	mv	a0,s5
    80000752:	b39ff0ef          	jal	8000028a <consputc>
    80000756:	b535                	j	80000582 <printk+0x78>
    80000758:	74a6                	ld	s1,104(sp)
    8000075a:	69e6                	ld	s3,88(sp)
    8000075c:	6a46                	ld	s4,80(sp)
    8000075e:	6aa6                	ld	s5,72(sp)
    80000760:	6b06                	ld	s6,64(sp)
    80000762:	7be2                	ld	s7,56(sp)
    80000764:	7c42                	ld	s8,48(sp)
    80000766:	7d02                	ld	s10,32(sp)
    80000768:	6de2                	ld	s11,24(sp)
      consputc(c0);
    }
  }
  va_end(ap);

  if (panicking == 0)
    8000076a:	0000a797          	auipc	a5,0xa
    8000076e:	c9a7a783          	lw	a5,-870(a5) # 8000a404 <panicking>
    80000772:	c38d                	beqz	a5,80000794 <printk+0x28a>
    release(&pr.lock);

  return 0;
}
    80000774:	4501                	li	a0,0
    80000776:	70e6                	ld	ra,120(sp)
    80000778:	7446                	ld	s0,112(sp)
    8000077a:	7906                	ld	s2,96(sp)
    8000077c:	6129                	addi	sp,sp,192
    8000077e:	8082                	ret
    80000780:	74a6                	ld	s1,104(sp)
    80000782:	69e6                	ld	s3,88(sp)
    80000784:	6a46                	ld	s4,80(sp)
    80000786:	6aa6                	ld	s5,72(sp)
    80000788:	6b06                	ld	s6,64(sp)
    8000078a:	7be2                	ld	s7,56(sp)
    8000078c:	7c42                	ld	s8,48(sp)
    8000078e:	7d02                	ld	s10,32(sp)
    80000790:	6de2                	ld	s11,24(sp)
    80000792:	bfe1                	j	8000076a <printk+0x260>
    release(&pr.lock);
    80000794:	00012517          	auipc	a0,0x12
    80000798:	d4450513          	addi	a0,a0,-700 # 800124d8 <pr>
    8000079c:	558000ef          	jal	80000cf4 <release>
  return 0;
    800007a0:	bfd1                	j	80000774 <printk+0x26a>
    if (c0 == 'd') {
    800007a2:	e37a8ee3          	beq	s5,s7,800005de <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    800007a6:	f94a8713          	addi	a4,s5,-108
    800007aa:	00173713          	seqz	a4,a4
    800007ae:	8636                	mv	a2,a3
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    800007b0:	4781                	li	a5,0
    800007b2:	a00d                	j	800007d4 <printk+0x2ca>
    } else if (c0 == 'l' && c1 == 'd') {
    800007b4:	f94a8713          	addi	a4,s5,-108
    800007b8:	00173713          	seqz	a4,a4
    c1 = c2 = 0;
    800007bc:	8656                	mv	a2,s5
    800007be:	86d6                	mv	a3,s5
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    800007c0:	f9460793          	addi	a5,a2,-108
    800007c4:	0017b793          	seqz	a5,a5
    800007c8:	8ff9                	and	a5,a5,a4
    800007ca:	f9c68593          	addi	a1,a3,-100
    800007ce:	e199                	bnez	a1,800007d4 <printk+0x2ca>
    800007d0:	e20798e3          	bnez	a5,80000600 <printk+0xf6>
    } else if (c0 == 'u') {
    800007d4:	e58a84e3          	beq	s5,s8,8000061c <printk+0x112>
    } else if (c0 == 'l' && c1 == 'u') {
    800007d8:	f8b60593          	addi	a1,a2,-117
    800007dc:	e199                	bnez	a1,800007e2 <printk+0x2d8>
    800007de:	e4071ce3          	bnez	a4,80000636 <printk+0x12c>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    800007e2:	f8b68593          	addi	a1,a3,-117
    800007e6:	e199                	bnez	a1,800007ec <printk+0x2e2>
    800007e8:	e60795e3          	bnez	a5,80000652 <printk+0x148>
    } else if (c0 == 'x') {
    800007ec:	e9aa81e3          	beq	s5,s10,8000066e <printk+0x164>
    } else if (c0 == 'l' && c1 == 'x') {
    800007f0:	f8860613          	addi	a2,a2,-120
    800007f4:	e219                	bnez	a2,800007fa <printk+0x2f0>
    800007f6:	e80719e3          	bnez	a4,80000688 <printk+0x17e>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    800007fa:	f8868693          	addi	a3,a3,-120
    800007fe:	e299                	bnez	a3,80000804 <printk+0x2fa>
    80000800:	ea0791e3          	bnez	a5,800006a2 <printk+0x198>
    } else if (c0 == 'p') {
    80000804:	ebba8de3          	beq	s5,s11,800006be <printk+0x1b4>
    } else if (c0 == 'c') {
    80000808:	06300793          	li	a5,99
    8000080c:	eefa8ce3          	beq	s5,a5,80000704 <printk+0x1fa>
    } else if (c0 == 's') {
    80000810:	07300793          	li	a5,115
    80000814:	f0fa82e3          	beq	s5,a5,80000718 <printk+0x20e>
    } else if (c0 == '%') {
    80000818:	02500793          	li	a5,37
    8000081c:	f2fa8ae3          	beq	s5,a5,80000750 <printk+0x246>
    } else if (c0 == 0) {
    80000820:	f60a80e3          	beqz	s5,80000780 <printk+0x276>
      consputc('%');
    80000824:	02500513          	li	a0,37
    80000828:	a63ff0ef          	jal	8000028a <consputc>
      consputc(c0);
    8000082c:	8556                	mv	a0,s5
    8000082e:	a5dff0ef          	jal	8000028a <consputc>
    80000832:	bb81                	j	80000582 <printk+0x78>

0000000080000834 <panic>:

void
panic(char *s)
{
    80000834:	1101                	addi	sp,sp,-32
    80000836:	ec06                	sd	ra,24(sp)
    80000838:	e822                	sd	s0,16(sp)
    8000083a:	e426                	sd	s1,8(sp)
    8000083c:	e04a                	sd	s2,0(sp)
    8000083e:	1000                	addi	s0,sp,32
    80000840:	892a                	mv	s2,a0
  panicking = 1;
    80000842:	4485                	li	s1,1
    80000844:	0000a797          	auipc	a5,0xa
    80000848:	bc97a023          	sw	s1,-1088(a5) # 8000a404 <panicking>
  printk("panic: ");
    8000084c:	00006517          	auipc	a0,0x6
    80000850:	7cc50513          	addi	a0,a0,1996 # 80007018 <etext+0x18>
    80000854:	cb7ff0ef          	jal	8000050a <printk>
  printk("%s\n", s);
    80000858:	85ca                	mv	a1,s2
    8000085a:	00006517          	auipc	a0,0x6
    8000085e:	7c650513          	addi	a0,a0,1990 # 80007020 <etext+0x20>
    80000862:	ca9ff0ef          	jal	8000050a <printk>
  panicked = 1; // freeze uart output from other CPUs
    80000866:	0000a797          	auipc	a5,0xa
    8000086a:	b897ad23          	sw	s1,-1126(a5) # 8000a400 <panicked>
  for (;;)
    8000086e:	a001                	j	8000086e <panic+0x3a>

0000000080000870 <printkinit>:
    ;
}

void
printkinit(void)
{
    80000870:	1141                	addi	sp,sp,-16
    80000872:	e406                	sd	ra,8(sp)
    80000874:	e022                	sd	s0,0(sp)
    80000876:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000878:	00006597          	auipc	a1,0x6
    8000087c:	7b058593          	addi	a1,a1,1968 # 80007028 <etext+0x28>
    80000880:	00012517          	auipc	a0,0x12
    80000884:	c5850513          	addi	a0,a0,-936 # 800124d8 <pr>
    80000888:	364000ef          	jal	80000bec <initlock>
}
    8000088c:	60a2                	ld	ra,8(sp)
    8000088e:	6402                	ld	s0,0(sp)
    80000890:	0141                	addi	sp,sp,16
    80000892:	8082                	ret

0000000080000894 <uartinit>:
extern volatile int panicking; // from printk.c
extern volatile int panicked;  // from printk.c

void
uartinit(void)
{
    80000894:	1141                	addi	sp,sp,-16
    80000896:	e406                	sd	ra,8(sp)
    80000898:	e022                	sd	s0,0(sp)
    8000089a:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    8000089c:	100007b7          	lui	a5,0x10000
    800008a0:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800008a4:	10000737          	lui	a4,0x10000
    800008a8:	f8000693          	li	a3,-128
    800008ac:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800008b0:	468d                	li	a3,3
    800008b2:	10000637          	lui	a2,0x10000
    800008b6:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800008ba:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800008be:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800008c2:	8732                	mv	a4,a2
    800008c4:	461d                	li	a2,7
    800008c6:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800008ca:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    800008ce:	00006597          	auipc	a1,0x6
    800008d2:	76258593          	addi	a1,a1,1890 # 80007030 <etext+0x30>
    800008d6:	00012517          	auipc	a0,0x12
    800008da:	c1a50513          	addi	a0,a0,-998 # 800124f0 <tx_lock>
    800008de:	30e000ef          	jal	80000bec <initlock>
}
    800008e2:	60a2                	ld	ra,8(sp)
    800008e4:	6402                	ld	s0,0(sp)
    800008e6:	0141                	addi	sp,sp,16
    800008e8:	8082                	ret

00000000800008ea <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800008ea:	715d                	addi	sp,sp,-80
    800008ec:	e486                	sd	ra,72(sp)
    800008ee:	e0a2                	sd	s0,64(sp)
    800008f0:	fc26                	sd	s1,56(sp)
    800008f2:	ec56                	sd	s5,24(sp)
    800008f4:	0880                	addi	s0,sp,80
    800008f6:	8aaa                	mv	s5,a0
    800008f8:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008fa:	00012517          	auipc	a0,0x12
    800008fe:	bf650513          	addi	a0,a0,-1034 # 800124f0 <tx_lock>
    80000902:	36a000ef          	jal	80000c6c <acquire>

  int i = 0;
  while (i < n) {
    80000906:	06905963          	blez	s1,80000978 <uartwrite+0x8e>
    8000090a:	f84a                	sd	s2,48(sp)
    8000090c:	f44e                	sd	s3,40(sp)
    8000090e:	f052                	sd	s4,32(sp)
    80000910:	e85a                	sd	s6,16(sp)
    80000912:	e45e                	sd	s7,8(sp)
    80000914:	8a56                	mv	s4,s5
    80000916:	9aa6                	add	s5,s5,s1
    while (tx_busy != 0) {
    80000918:	0000a917          	auipc	s2,0xa
    8000091c:	af490913          	addi	s2,s2,-1292 # 8000a40c <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000920:	0000a997          	auipc	s3,0xa
    80000924:	ae898993          	addi	s3,s3,-1304 # 8000a408 <tx_chan>
      release(&tx_lock);
    80000928:	00012497          	auipc	s1,0x12
    8000092c:	bc848493          	addi	s1,s1,-1080 # 800124f0 <tx_lock>
      sleep();
      acquire(&tx_lock);
    }
    WriteReg(THR, buf[i]);
    80000930:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    80000934:	4b05                	li	s6,1
    80000936:	a805                	j	80000966 <uartwrite+0x7c>
      sleep_prepare(&tx_chan);
    80000938:	854e                	mv	a0,s3
    8000093a:	66a010ef          	jal	80001fa4 <sleep_prepare>
      release(&tx_lock);
    8000093e:	8526                	mv	a0,s1
    80000940:	3b4000ef          	jal	80000cf4 <release>
      sleep();
    80000944:	69c010ef          	jal	80001fe0 <sleep>
      acquire(&tx_lock);
    80000948:	8526                	mv	a0,s1
    8000094a:	322000ef          	jal	80000c6c <acquire>
    while (tx_busy != 0) {
    8000094e:	00092783          	lw	a5,0(s2)
    80000952:	f3fd                	bnez	a5,80000938 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80000954:	000a4783          	lbu	a5,0(s4)
    80000958:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    8000095c:	01692023          	sw	s6,0(s2)
  while (i < n) {
    80000960:	0a05                	addi	s4,s4,1
    80000962:	015a0663          	beq	s4,s5,8000096e <uartwrite+0x84>
    while (tx_busy != 0) {
    80000966:	00092783          	lw	a5,0(s2)
    8000096a:	f7f9                	bnez	a5,80000938 <uartwrite+0x4e>
    8000096c:	b7e5                	j	80000954 <uartwrite+0x6a>
    8000096e:	7942                	ld	s2,48(sp)
    80000970:	79a2                	ld	s3,40(sp)
    80000972:	7a02                	ld	s4,32(sp)
    80000974:	6b42                	ld	s6,16(sp)
    80000976:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000978:	00012517          	auipc	a0,0x12
    8000097c:	b7850513          	addi	a0,a0,-1160 # 800124f0 <tx_lock>
    80000980:	374000ef          	jal	80000cf4 <release>
}
    80000984:	60a6                	ld	ra,72(sp)
    80000986:	6406                	ld	s0,64(sp)
    80000988:	74e2                	ld	s1,56(sp)
    8000098a:	6ae2                	ld	s5,24(sp)
    8000098c:	6161                	addi	sp,sp,80
    8000098e:	8082                	ret

0000000080000990 <uartputc_sync>:
// interrupts, for use by kernel printk() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000990:	1101                	addi	sp,sp,-32
    80000992:	ec06                	sd	ra,24(sp)
    80000994:	e822                	sd	s0,16(sp)
    80000996:	e426                	sd	s1,8(sp)
    80000998:	1000                	addi	s0,sp,32
    8000099a:	84aa                	mv	s1,a0
  if (panicking == 0)
    8000099c:	0000a797          	auipc	a5,0xa
    800009a0:	a687a783          	lw	a5,-1432(a5) # 8000a404 <panicking>
    800009a4:	cf95                	beqz	a5,800009e0 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009a6:	0000a797          	auipc	a5,0xa
    800009aa:	a5a7a783          	lw	a5,-1446(a5) # 8000a400 <panicked>
    800009ae:	ef85                	bnez	a5,800009e6 <uartputc_sync+0x56>
    for (;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    800009b0:	10000737          	lui	a4,0x10000
    800009b4:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    800009b6:	00074783          	lbu	a5,0(a4)
    800009ba:	0207f793          	andi	a5,a5,32
    800009be:	dfe5                	beqz	a5,800009b6 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    800009c0:	0ff4f513          	zext.b	a0,s1
    800009c4:	100007b7          	lui	a5,0x10000
    800009c8:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if (panicking == 0)
    800009cc:	0000a797          	auipc	a5,0xa
    800009d0:	a387a783          	lw	a5,-1480(a5) # 8000a404 <panicking>
    800009d4:	cb91                	beqz	a5,800009e8 <uartputc_sync+0x58>
    pop_off();
}
    800009d6:	60e2                	ld	ra,24(sp)
    800009d8:	6442                	ld	s0,16(sp)
    800009da:	64a2                	ld	s1,8(sp)
    800009dc:	6105                	addi	sp,sp,32
    800009de:	8082                	ret
    push_off();
    800009e0:	252000ef          	jal	80000c32 <push_off>
    800009e4:	b7c9                	j	800009a6 <uartputc_sync+0x16>
    for (;;)
    800009e6:	a001                	j	800009e6 <uartputc_sync+0x56>
    pop_off();
    800009e8:	2c4000ef          	jal	80000cac <pop_off>
}
    800009ec:	b7ed                	j	800009d6 <uartputc_sync+0x46>

00000000800009ee <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009ee:	1101                	addi	sp,sp,-32
    800009f0:	ec06                	sd	ra,24(sp)
    800009f2:	e822                	sd	s0,16(sp)
    800009f4:	e426                	sd	s1,8(sp)
    800009f6:	e04a                	sd	s2,0(sp)
    800009f8:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009fa:	100007b7          	lui	a5,0x10000
    800009fe:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  acquire(&tx_lock);
    80000a02:	00012517          	auipc	a0,0x12
    80000a06:	aee50513          	addi	a0,a0,-1298 # 800124f0 <tx_lock>
    80000a0a:	262000ef          	jal	80000c6c <acquire>
  if (ReadReg(LSR) & LSR_TX_IDLE) {
    80000a0e:	100007b7          	lui	a5,0x10000
    80000a12:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80000a16:	0207f793          	andi	a5,a5,32
    80000a1a:	e78d                	bnez	a5,80000a44 <uartintr+0x56>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    80000a1c:	00012517          	auipc	a0,0x12
    80000a20:	ad450513          	addi	a0,a0,-1324 # 800124f0 <tx_lock>
    80000a24:	2d0000ef          	jal	80000cf4 <release>
  if (ReadReg(LSR) & LSR_RX_READY) {
    80000a28:	100004b7          	lui	s1,0x10000
    80000a2c:	0495                	addi	s1,s1,5 # 10000005 <_entry-0x6ffffffb>
    return ReadReg(RHR);
    80000a2e:	10000937          	lui	s2,0x10000
  if (ReadReg(LSR) & LSR_RX_READY) {
    80000a32:	0004c783          	lbu	a5,0(s1)
    80000a36:	8b85                	andi	a5,a5,1
    80000a38:	c38d                	beqz	a5,80000a5a <uartintr+0x6c>
    return ReadReg(RHR);
    80000a3a:	00094503          	lbu	a0,0(s2) # 10000000 <_entry-0x70000000>
  // read and process incoming characters, if any.
  while (1) {
    int c = uartgetc();
    if (c == -1)
      break;
    consoleintr(c);
    80000a3e:	87fff0ef          	jal	800002bc <consoleintr>
  while (1) {
    80000a42:	bfc5                	j	80000a32 <uartintr+0x44>
    tx_busy = 0;
    80000a44:	0000a797          	auipc	a5,0xa
    80000a48:	9c07a423          	sw	zero,-1592(a5) # 8000a40c <tx_busy>
    wakeup(&tx_chan);
    80000a4c:	0000a517          	auipc	a0,0xa
    80000a50:	9bc50513          	addi	a0,a0,-1604 # 8000a408 <tx_chan>
    80000a54:	5bc010ef          	jal	80002010 <wakeup>
    80000a58:	b7d1                	j	80000a1c <uartintr+0x2e>
  }
}
    80000a5a:	60e2                	ld	ra,24(sp)
    80000a5c:	6442                	ld	s0,16(sp)
    80000a5e:	64a2                	ld	s1,8(sp)
    80000a60:	6902                	ld	s2,0(sp)
    80000a62:	6105                	addi	sp,sp,32
    80000a64:	8082                	ret

0000000080000a66 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a66:	1101                	addi	sp,sp,-32
    80000a68:	ec06                	sd	ra,24(sp)
    80000a6a:	e822                	sd	s0,16(sp)
    80000a6c:	e426                	sd	s1,8(sp)
    80000a6e:	e04a                	sd	s2,0(sp)
    80000a70:	1000                	addi	s0,sp,32
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    80000a72:	00023797          	auipc	a5,0x23
    80000a76:	cc678793          	addi	a5,a5,-826 # 80023738 <end>
    80000a7a:	00f53733          	sltu	a4,a0,a5
    80000a7e:	47c5                	li	a5,17
    80000a80:	07ee                	slli	a5,a5,0x1b
    80000a82:	17fd                	addi	a5,a5,-1
    80000a84:	00a7b7b3          	sltu	a5,a5,a0
    80000a88:	8fd9                	or	a5,a5,a4
    80000a8a:	ef95                	bnez	a5,80000ac6 <kfree+0x60>
    80000a8c:	84aa                	mv	s1,a0
    80000a8e:	03451793          	slli	a5,a0,0x34
    80000a92:	eb95                	bnez	a5,80000ac6 <kfree+0x60>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a94:	6605                	lui	a2,0x1
    80000a96:	4585                	li	a1,1
    80000a98:	294000ef          	jal	80000d2c <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000a9c:	00012917          	auipc	s2,0x12
    80000aa0:	a6c90913          	addi	s2,s2,-1428 # 80012508 <kmem>
    80000aa4:	854a                	mv	a0,s2
    80000aa6:	1c6000ef          	jal	80000c6c <acquire>
  r->next = kmem.freelist;
    80000aaa:	01893783          	ld	a5,24(s2)
    80000aae:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000ab0:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000ab4:	854a                	mv	a0,s2
    80000ab6:	23e000ef          	jal	80000cf4 <release>
}
    80000aba:	60e2                	ld	ra,24(sp)
    80000abc:	6442                	ld	s0,16(sp)
    80000abe:	64a2                	ld	s1,8(sp)
    80000ac0:	6902                	ld	s2,0(sp)
    80000ac2:	6105                	addi	sp,sp,32
    80000ac4:	8082                	ret
    panic("kfree");
    80000ac6:	00006517          	auipc	a0,0x6
    80000aca:	57250513          	addi	a0,a0,1394 # 80007038 <etext+0x38>
    80000ace:	d67ff0ef          	jal	80000834 <panic>

0000000080000ad2 <freerange>:
{
    80000ad2:	7179                	addi	sp,sp,-48
    80000ad4:	f406                	sd	ra,40(sp)
    80000ad6:	f022                	sd	s0,32(sp)
    80000ad8:	ec26                	sd	s1,24(sp)
    80000ada:	1800                	addi	s0,sp,48
  p = (char *)PGROUNDUP((uint64)pa_start);
    80000adc:	6785                	lui	a5,0x1
    80000ade:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000ae2:	00e504b3          	add	s1,a0,a4
    80000ae6:	777d                	lui	a4,0xfffff
    80000ae8:	8cf9                	and	s1,s1,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000aea:	94be                	add	s1,s1,a5
    80000aec:	0295e263          	bltu	a1,s1,80000b10 <freerange+0x3e>
    80000af0:	e84a                	sd	s2,16(sp)
    80000af2:	e44e                	sd	s3,8(sp)
    80000af4:	e052                	sd	s4,0(sp)
    80000af6:	892e                	mv	s2,a1
    kfree(p);
    80000af8:	8a3a                	mv	s4,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000afa:	89be                	mv	s3,a5
    kfree(p);
    80000afc:	01448533          	add	a0,s1,s4
    80000b00:	f67ff0ef          	jal	80000a66 <kfree>
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000b04:	94ce                	add	s1,s1,s3
    80000b06:	fe997be3          	bgeu	s2,s1,80000afc <freerange+0x2a>
    80000b0a:	6942                	ld	s2,16(sp)
    80000b0c:	69a2                	ld	s3,8(sp)
    80000b0e:	6a02                	ld	s4,0(sp)
}
    80000b10:	70a2                	ld	ra,40(sp)
    80000b12:	7402                	ld	s0,32(sp)
    80000b14:	64e2                	ld	s1,24(sp)
    80000b16:	6145                	addi	sp,sp,48
    80000b18:	8082                	ret

0000000080000b1a <kinit>:
{
    80000b1a:	1141                	addi	sp,sp,-16
    80000b1c:	e406                	sd	ra,8(sp)
    80000b1e:	e022                	sd	s0,0(sp)
    80000b20:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b22:	00006597          	auipc	a1,0x6
    80000b26:	51e58593          	addi	a1,a1,1310 # 80007040 <etext+0x40>
    80000b2a:	00012517          	auipc	a0,0x12
    80000b2e:	9de50513          	addi	a0,a0,-1570 # 80012508 <kmem>
    80000b32:	0ba000ef          	jal	80000bec <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b36:	45c5                	li	a1,17
    80000b38:	05ee                	slli	a1,a1,0x1b
    80000b3a:	00023517          	auipc	a0,0x23
    80000b3e:	bfe50513          	addi	a0,a0,-1026 # 80023738 <end>
    80000b42:	f91ff0ef          	jal	80000ad2 <freerange>
}
    80000b46:	60a2                	ld	ra,8(sp)
    80000b48:	6402                	ld	s0,0(sp)
    80000b4a:	0141                	addi	sp,sp,16
    80000b4c:	8082                	ret

0000000080000b4e <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b4e:	1101                	addi	sp,sp,-32
    80000b50:	ec06                	sd	ra,24(sp)
    80000b52:	e822                	sd	s0,16(sp)
    80000b54:	e426                	sd	s1,8(sp)
    80000b56:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b58:	00012517          	auipc	a0,0x12
    80000b5c:	9b050513          	addi	a0,a0,-1616 # 80012508 <kmem>
    80000b60:	10c000ef          	jal	80000c6c <acquire>
  r = kmem.freelist;
    80000b64:	00012497          	auipc	s1,0x12
    80000b68:	9bc4b483          	ld	s1,-1604(s1) # 80012520 <kmem+0x18>
  if (r)
    80000b6c:	c49d                	beqz	s1,80000b9a <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b6e:	609c                	ld	a5,0(s1)
    80000b70:	00012717          	auipc	a4,0x12
    80000b74:	9af73823          	sd	a5,-1616(a4) # 80012520 <kmem+0x18>
  release(&kmem.lock);
    80000b78:	00012517          	auipc	a0,0x12
    80000b7c:	99050513          	addi	a0,a0,-1648 # 80012508 <kmem>
    80000b80:	174000ef          	jal	80000cf4 <release>

  if (r)
    memset((char *)r, 5, PGSIZE); // fill with junk
    80000b84:	6605                	lui	a2,0x1
    80000b86:	4595                	li	a1,5
    80000b88:	8526                	mv	a0,s1
    80000b8a:	1a2000ef          	jal	80000d2c <memset>
  return (void *)r;
}
    80000b8e:	8526                	mv	a0,s1
    80000b90:	60e2                	ld	ra,24(sp)
    80000b92:	6442                	ld	s0,16(sp)
    80000b94:	64a2                	ld	s1,8(sp)
    80000b96:	6105                	addi	sp,sp,32
    80000b98:	8082                	ret
  release(&kmem.lock);
    80000b9a:	00012517          	auipc	a0,0x12
    80000b9e:	96e50513          	addi	a0,a0,-1682 # 80012508 <kmem>
    80000ba2:	152000ef          	jal	80000cf4 <release>
  if (r)
    80000ba6:	b7e5                	j	80000b8e <kalloc+0x40>

0000000080000ba8 <kfreemem_pages>:

// Cuenta dinamicamente cuantos marcos de 4096 bytes hay en la lista libre
uint64
kfreemem_pages(void)
{
    80000ba8:	1101                	addi	sp,sp,-32
    80000baa:	ec06                	sd	ra,24(sp)
    80000bac:	e822                	sd	s0,16(sp)
    80000bae:	e426                	sd	s1,8(sp)
    80000bb0:	1000                	addi	s0,sp,32
  struct run *r;
  uint64 count = 0;

  acquire(&kmem.lock);       // Exclusion mutua: protege la lista compartida
    80000bb2:	00012517          	auipc	a0,0x12
    80000bb6:	95650513          	addi	a0,a0,-1706 # 80012508 <kmem>
    80000bba:	0b2000ef          	jal	80000c6c <acquire>
  r = kmem.freelist;
    80000bbe:	00012797          	auipc	a5,0x12
    80000bc2:	9627b783          	ld	a5,-1694(a5) # 80012520 <kmem+0x18>
  while(r) {
    80000bc6:	c38d                	beqz	a5,80000be8 <kfreemem_pages+0x40>
  uint64 count = 0;
    80000bc8:	4481                	li	s1,0
    count++;
    80000bca:	0485                	addi	s1,s1,1
    r = r->next;
    80000bcc:	639c                	ld	a5,0(a5)
  while(r) {
    80000bce:	fff5                	bnez	a5,80000bca <kfreemem_pages+0x22>
  }
  release(&kmem.lock);
    80000bd0:	00012517          	auipc	a0,0x12
    80000bd4:	93850513          	addi	a0,a0,-1736 # 80012508 <kmem>
    80000bd8:	11c000ef          	jal	80000cf4 <release>

  return count;
    80000bdc:	8526                	mv	a0,s1
    80000bde:	60e2                	ld	ra,24(sp)
    80000be0:	6442                	ld	s0,16(sp)
    80000be2:	64a2                	ld	s1,8(sp)
    80000be4:	6105                	addi	sp,sp,32
    80000be6:	8082                	ret
  uint64 count = 0;
    80000be8:	4481                	li	s1,0
    80000bea:	b7dd                	j	80000bd0 <kfreemem_pages+0x28>

0000000080000bec <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000bec:	1141                	addi	sp,sp,-16
    80000bee:	e406                	sd	ra,8(sp)
    80000bf0:	e022                	sd	s0,0(sp)
    80000bf2:	0800                	addi	s0,sp,16
  lk->name = name;
    80000bf4:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000bf6:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bfa:	00053823          	sd	zero,16(a0)
}
    80000bfe:	60a2                	ld	ra,8(sp)
    80000c00:	6402                	ld	s0,0(sp)
    80000c02:	0141                	addi	sp,sp,16
    80000c04:	8082                	ret

0000000080000c06 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000c06:	411c                	lw	a5,0(a0)
    80000c08:	e399                	bnez	a5,80000c0e <holding+0x8>
    80000c0a:	4501                	li	a0,0
  return r;
}
    80000c0c:	8082                	ret
{
    80000c0e:	1101                	addi	sp,sp,-32
    80000c10:	ec06                	sd	ra,24(sp)
    80000c12:	e822                	sd	s0,16(sp)
    80000c14:	e426                	sd	s1,8(sp)
    80000c16:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000c18:	691c                	ld	a5,16(a0)
    80000c1a:	84be                	mv	s1,a5
    80000c1c:	551000ef          	jal	8000196c <mycpu>
    80000c20:	40a48533          	sub	a0,s1,a0
    80000c24:	00153513          	seqz	a0,a0
}
    80000c28:	60e2                	ld	ra,24(sp)
    80000c2a:	6442                	ld	s0,16(sp)
    80000c2c:	64a2                	ld	s1,8(sp)
    80000c2e:	6105                	addi	sp,sp,32
    80000c30:	8082                	ret

0000000080000c32 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000c32:	1101                	addi	sp,sp,-32
    80000c34:	ec06                	sd	ra,24(sp)
    80000c36:	e822                	sd	s0,16(sp)
    80000c38:	e426                	sd	s1,8(sp)
    80000c3a:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80000c3c:	100177f3          	csrrci	a5,sstatus,2
    80000c40:	84be                	mv	s1,a5
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80000c42:	52b000ef          	jal	8000196c <mycpu>
    80000c46:	5d3c                	lw	a5,120(a0)
    80000c48:	cb99                	beqz	a5,80000c5e <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c4a:	523000ef          	jal	8000196c <mycpu>
    80000c4e:	5d3c                	lw	a5,120(a0)
    80000c50:	2785                	addiw	a5,a5,1
    80000c52:	dd3c                	sw	a5,120(a0)
}
    80000c54:	60e2                	ld	ra,24(sp)
    80000c56:	6442                	ld	s0,16(sp)
    80000c58:	64a2                	ld	s1,8(sp)
    80000c5a:	6105                	addi	sp,sp,32
    80000c5c:	8082                	ret
    mycpu()->intena = old;
    80000c5e:	50f000ef          	jal	8000196c <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80000c62:	0014d793          	srli	a5,s1,0x1
    80000c66:	8b85                	andi	a5,a5,1
    mycpu()->intena = old;
    80000c68:	dd7c                	sw	a5,124(a0)
    80000c6a:	b7c5                	j	80000c4a <push_off+0x18>

0000000080000c6c <acquire>:
{
    80000c6c:	1101                	addi	sp,sp,-32
    80000c6e:	ec06                	sd	ra,24(sp)
    80000c70:	e822                	sd	s0,16(sp)
    80000c72:	e426                	sd	s1,8(sp)
    80000c74:	1000                	addi	s0,sp,32
    80000c76:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c78:	fbbff0ef          	jal	80000c32 <push_off>
  if (holding(lk))
    80000c7c:	8526                	mv	a0,s1
    80000c7e:	f89ff0ef          	jal	80000c06 <holding>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000c82:	4705                	li	a4,1
  if (holding(lk))
    80000c84:	ed11                	bnez	a0,80000ca0 <acquire+0x34>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000c86:	87ba                	mv	a5,a4
    80000c88:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c8c:	2781                	sext.w	a5,a5
    80000c8e:	ffe5                	bnez	a5,80000c86 <acquire+0x1a>
  lk->cpu = mycpu();
    80000c90:	4dd000ef          	jal	8000196c <mycpu>
    80000c94:	e888                	sd	a0,16(s1)
}
    80000c96:	60e2                	ld	ra,24(sp)
    80000c98:	6442                	ld	s0,16(sp)
    80000c9a:	64a2                	ld	s1,8(sp)
    80000c9c:	6105                	addi	sp,sp,32
    80000c9e:	8082                	ret
    panic("acquire");
    80000ca0:	00006517          	auipc	a0,0x6
    80000ca4:	3a850513          	addi	a0,a0,936 # 80007048 <etext+0x48>
    80000ca8:	b8dff0ef          	jal	80000834 <panic>

0000000080000cac <pop_off>:

void
pop_off(void)
{
    80000cac:	1141                	addi	sp,sp,-16
    80000cae:	e406                	sd	ra,8(sp)
    80000cb0:	e022                	sd	s0,0(sp)
    80000cb2:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000cb4:	4b9000ef          	jal	8000196c <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80000cb8:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000cbc:	8b89                	andi	a5,a5,2
  if (intr_get())
    80000cbe:	ef99                	bnez	a5,80000cdc <pop_off+0x30>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80000cc0:	5d3c                	lw	a5,120(a0)
    80000cc2:	02f05363          	blez	a5,80000ce8 <pop_off+0x3c>
    panic("pop_off");
  c->noff -= 1;
    80000cc6:	37fd                	addiw	a5,a5,-1
    80000cc8:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80000cca:	e789                	bnez	a5,80000cd4 <pop_off+0x28>
    80000ccc:	5d7c                	lw	a5,124(a0)
    80000cce:	c399                	beqz	a5,80000cd4 <pop_off+0x28>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80000cd0:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80000cd4:	60a2                	ld	ra,8(sp)
    80000cd6:	6402                	ld	s0,0(sp)
    80000cd8:	0141                	addi	sp,sp,16
    80000cda:	8082                	ret
    panic("pop_off - interruptible");
    80000cdc:	00006517          	auipc	a0,0x6
    80000ce0:	37450513          	addi	a0,a0,884 # 80007050 <etext+0x50>
    80000ce4:	b51ff0ef          	jal	80000834 <panic>
    panic("pop_off");
    80000ce8:	00006517          	auipc	a0,0x6
    80000cec:	38050513          	addi	a0,a0,896 # 80007068 <etext+0x68>
    80000cf0:	b45ff0ef          	jal	80000834 <panic>

0000000080000cf4 <release>:
{
    80000cf4:	1101                	addi	sp,sp,-32
    80000cf6:	ec06                	sd	ra,24(sp)
    80000cf8:	e822                	sd	s0,16(sp)
    80000cfa:	e426                	sd	s1,8(sp)
    80000cfc:	1000                	addi	s0,sp,32
    80000cfe:	84aa                	mv	s1,a0
  if (!holding(lk))
    80000d00:	f07ff0ef          	jal	80000c06 <holding>
    80000d04:	cd11                	beqz	a0,80000d20 <release+0x2c>
  lk->cpu = 0;
    80000d06:	0004b823          	sd	zero,16(s1)
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80000d0a:	0310000f          	fence	rw,w
    80000d0e:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000d12:	f9bff0ef          	jal	80000cac <pop_off>
}
    80000d16:	60e2                	ld	ra,24(sp)
    80000d18:	6442                	ld	s0,16(sp)
    80000d1a:	64a2                	ld	s1,8(sp)
    80000d1c:	6105                	addi	sp,sp,32
    80000d1e:	8082                	ret
    panic("release");
    80000d20:	00006517          	auipc	a0,0x6
    80000d24:	35050513          	addi	a0,a0,848 # 80007070 <etext+0x70>
    80000d28:	b0dff0ef          	jal	80000834 <panic>

0000000080000d2c <memset>:
#include "types.h"

void *
memset(void *dst, int c, uint n)
{
    80000d2c:	1141                	addi	sp,sp,-16
    80000d2e:	e406                	sd	ra,8(sp)
    80000d30:	e022                	sd	s0,0(sp)
    80000d32:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    80000d34:	ca19                	beqz	a2,80000d4a <memset+0x1e>
    80000d36:	87aa                	mv	a5,a0
    80000d38:	1602                	slli	a2,a2,0x20
    80000d3a:	9201                	srli	a2,a2,0x20
    80000d3c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000d40:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    80000d44:	0785                	addi	a5,a5,1
    80000d46:	fee79de3          	bne	a5,a4,80000d40 <memset+0x14>
  }
  return dst;
}
    80000d4a:	60a2                	ld	ra,8(sp)
    80000d4c:	6402                	ld	s0,0(sp)
    80000d4e:	0141                	addi	sp,sp,16
    80000d50:	8082                	ret

0000000080000d52 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d52:	1141                	addi	sp,sp,-16
    80000d54:	e406                	sd	ra,8(sp)
    80000d56:	e022                	sd	s0,0(sp)
    80000d58:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while (n-- > 0) {
    80000d5a:	c61d                	beqz	a2,80000d88 <memcmp+0x36>
    80000d5c:	1602                	slli	a2,a2,0x20
    80000d5e:	9201                	srli	a2,a2,0x20
    80000d60:	00c506b3          	add	a3,a0,a2
    if (*s1 != *s2)
    80000d64:	00054783          	lbu	a5,0(a0)
    80000d68:	0005c703          	lbu	a4,0(a1)
    80000d6c:	00e79863          	bne	a5,a4,80000d7c <memcmp+0x2a>
      return *s1 - *s2;
    s1++, s2++;
    80000d70:	0505                	addi	a0,a0,1
    80000d72:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    80000d74:	fed518e3          	bne	a0,a3,80000d64 <memcmp+0x12>
  }

  return 0;
    80000d78:	4501                	li	a0,0
    80000d7a:	a019                	j	80000d80 <memcmp+0x2e>
      return *s1 - *s2;
    80000d7c:	40e7853b          	subw	a0,a5,a4
}
    80000d80:	60a2                	ld	ra,8(sp)
    80000d82:	6402                	ld	s0,0(sp)
    80000d84:	0141                	addi	sp,sp,16
    80000d86:	8082                	ret
  return 0;
    80000d88:	4501                	li	a0,0
    80000d8a:	bfdd                	j	80000d80 <memcmp+0x2e>

0000000080000d8c <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    80000d8c:	1141                	addi	sp,sp,-16
    80000d8e:	e406                	sd	ra,8(sp)
    80000d90:	e022                	sd	s0,0(sp)
    80000d92:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    80000d94:	c205                	beqz	a2,80000db4 <memmove+0x28>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    80000d96:	02a5e363          	bltu	a1,a0,80000dbc <memmove+0x30>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    80000d9a:	1602                	slli	a2,a2,0x20
    80000d9c:	9201                	srli	a2,a2,0x20
    80000d9e:	00c587b3          	add	a5,a1,a2
{
    80000da2:	872a                	mv	a4,a0
      *d++ = *s++;
    80000da4:	0585                	addi	a1,a1,1
    80000da6:	0705                	addi	a4,a4,1
    80000da8:	fff5c683          	lbu	a3,-1(a1)
    80000dac:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    80000db0:	feb79ae3          	bne	a5,a1,80000da4 <memmove+0x18>

  return dst;
}
    80000db4:	60a2                	ld	ra,8(sp)
    80000db6:	6402                	ld	s0,0(sp)
    80000db8:	0141                	addi	sp,sp,16
    80000dba:	8082                	ret
  if (s < d && s + n > d) {
    80000dbc:	02061693          	slli	a3,a2,0x20
    80000dc0:	9281                	srli	a3,a3,0x20
    80000dc2:	00d58733          	add	a4,a1,a3
    80000dc6:	fce57ae3          	bgeu	a0,a4,80000d9a <memmove+0xe>
    d += n;
    80000dca:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    80000dcc:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    80000dd0:	1782                	slli	a5,a5,0x20
    80000dd2:	9381                	srli	a5,a5,0x20
    80000dd4:	fff7c793          	not	a5,a5
    80000dd8:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000dda:	177d                	addi	a4,a4,-1
    80000ddc:	16fd                	addi	a3,a3,-1
    80000dde:	00074603          	lbu	a2,0(a4)
    80000de2:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000de6:	fee79ae3          	bne	a5,a4,80000dda <memmove+0x4e>
    80000dea:	b7e9                	j	80000db4 <memmove+0x28>

0000000080000dec <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    80000dec:	1141                	addi	sp,sp,-16
    80000dee:	e406                	sd	ra,8(sp)
    80000df0:	e022                	sd	s0,0(sp)
    80000df2:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000df4:	f99ff0ef          	jal	80000d8c <memmove>
}
    80000df8:	60a2                	ld	ra,8(sp)
    80000dfa:	6402                	ld	s0,0(sp)
    80000dfc:	0141                	addi	sp,sp,16
    80000dfe:	8082                	ret

0000000080000e00 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000e00:	1141                	addi	sp,sp,-16
    80000e02:	e406                	sd	ra,8(sp)
    80000e04:	e022                	sd	s0,0(sp)
    80000e06:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    80000e08:	ce11                	beqz	a2,80000e24 <strncmp+0x24>
    80000e0a:	00054783          	lbu	a5,0(a0)
    80000e0e:	cf89                	beqz	a5,80000e28 <strncmp+0x28>
    80000e10:	0005c703          	lbu	a4,0(a1)
    80000e14:	00f71a63          	bne	a4,a5,80000e28 <strncmp+0x28>
    n--, p++, q++;
    80000e18:	367d                	addiw	a2,a2,-1
    80000e1a:	0505                	addi	a0,a0,1
    80000e1c:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    80000e1e:	f675                	bnez	a2,80000e0a <strncmp+0xa>
  if (n == 0)
    return 0;
    80000e20:	4501                	li	a0,0
    80000e22:	a801                	j	80000e32 <strncmp+0x32>
    80000e24:	4501                	li	a0,0
    80000e26:	a031                	j	80000e32 <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    80000e28:	00054503          	lbu	a0,0(a0)
    80000e2c:	0005c783          	lbu	a5,0(a1)
    80000e30:	9d1d                	subw	a0,a0,a5
}
    80000e32:	60a2                	ld	ra,8(sp)
    80000e34:	6402                	ld	s0,0(sp)
    80000e36:	0141                	addi	sp,sp,16
    80000e38:	8082                	ret

0000000080000e3a <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    80000e3a:	1141                	addi	sp,sp,-16
    80000e3c:	e406                	sd	ra,8(sp)
    80000e3e:	e022                	sd	s0,0(sp)
    80000e40:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    80000e42:	87aa                	mv	a5,a0
    80000e44:	a011                	j	80000e48 <strncpy+0xe>
    80000e46:	8636                	mv	a2,a3
    80000e48:	02c05863          	blez	a2,80000e78 <strncpy+0x3e>
    80000e4c:	fff6069b          	addiw	a3,a2,-1
    80000e50:	8836                	mv	a6,a3
    80000e52:	0785                	addi	a5,a5,1
    80000e54:	0005c703          	lbu	a4,0(a1)
    80000e58:	fee78fa3          	sb	a4,-1(a5)
    80000e5c:	0585                	addi	a1,a1,1
    80000e5e:	f765                	bnez	a4,80000e46 <strncpy+0xc>
    ;
  while (n-- > 0)
    80000e60:	873e                	mv	a4,a5
    80000e62:	01005b63          	blez	a6,80000e78 <strncpy+0x3e>
    80000e66:	9fb1                	addw	a5,a5,a2
    80000e68:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000e6a:	0705                	addi	a4,a4,1
    80000e6c:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    80000e70:	40e786bb          	subw	a3,a5,a4
    80000e74:	fed04be3          	bgtz	a3,80000e6a <strncpy+0x30>
  return os;
}
    80000e78:	60a2                	ld	ra,8(sp)
    80000e7a:	6402                	ld	s0,0(sp)
    80000e7c:	0141                	addi	sp,sp,16
    80000e7e:	8082                	ret

0000000080000e80 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    80000e80:	1141                	addi	sp,sp,-16
    80000e82:	e406                	sd	ra,8(sp)
    80000e84:	e022                	sd	s0,0(sp)
    80000e86:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    80000e88:	02c05363          	blez	a2,80000eae <safestrcpy+0x2e>
    80000e8c:	fff6069b          	addiw	a3,a2,-1
    80000e90:	1682                	slli	a3,a3,0x20
    80000e92:	9281                	srli	a3,a3,0x20
    80000e94:	96ae                	add	a3,a3,a1
    80000e96:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    80000e98:	00d58963          	beq	a1,a3,80000eaa <safestrcpy+0x2a>
    80000e9c:	0585                	addi	a1,a1,1
    80000e9e:	0785                	addi	a5,a5,1
    80000ea0:	fff5c703          	lbu	a4,-1(a1)
    80000ea4:	fee78fa3          	sb	a4,-1(a5)
    80000ea8:	fb65                	bnez	a4,80000e98 <safestrcpy+0x18>
    ;
  *s = 0;
    80000eaa:	00078023          	sb	zero,0(a5)
  return os;
}
    80000eae:	60a2                	ld	ra,8(sp)
    80000eb0:	6402                	ld	s0,0(sp)
    80000eb2:	0141                	addi	sp,sp,16
    80000eb4:	8082                	ret

0000000080000eb6 <strlen>:

int
strlen(const char *s)
{
    80000eb6:	1141                	addi	sp,sp,-16
    80000eb8:	e406                	sd	ra,8(sp)
    80000eba:	e022                	sd	s0,0(sp)
    80000ebc:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    80000ebe:	00054783          	lbu	a5,0(a0)
    80000ec2:	cf91                	beqz	a5,80000ede <strlen+0x28>
    80000ec4:	00150793          	addi	a5,a0,1
    80000ec8:	86be                	mv	a3,a5
    80000eca:	0785                	addi	a5,a5,1
    80000ecc:	fff7c703          	lbu	a4,-1(a5)
    80000ed0:	ff65                	bnez	a4,80000ec8 <strlen+0x12>
    80000ed2:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    80000ed6:	60a2                	ld	ra,8(sp)
    80000ed8:	6402                	ld	s0,0(sp)
    80000eda:	0141                	addi	sp,sp,16
    80000edc:	8082                	ret
  for (n = 0; s[n]; n++)
    80000ede:	4501                	li	a0,0
    80000ee0:	bfdd                	j	80000ed6 <strlen+0x20>

0000000080000ee2 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000ee2:	1141                	addi	sp,sp,-16
    80000ee4:	e406                	sd	ra,8(sp)
    80000ee6:	e022                	sd	s0,0(sp)
    80000ee8:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80000eea:	26f000ef          	jal	80001958 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000eee:	00009717          	auipc	a4,0x9
    80000ef2:	52270713          	addi	a4,a4,1314 # 8000a410 <started>
  if (cpuid() == 0) {
    80000ef6:	c51d                	beqz	a0,80000f24 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000ef8:	431c                	lw	a5,0(a4)
    80000efa:	0230000f          	fence	r,rw
    80000efe:	2781                	sext.w	a5,a5
    80000f00:	dfe5                	beqz	a5,80000ef8 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000f02:	257000ef          	jal	80001958 <cpuid>
    80000f06:	85aa                	mv	a1,a0
    80000f08:	00006517          	auipc	a0,0x6
    80000f0c:	19050513          	addi	a0,a0,400 # 80007098 <etext+0x98>
    80000f10:	dfaff0ef          	jal	8000050a <printk>
    kvminithart();  // turn on paging
    80000f14:	082000ef          	jal	80000f96 <kvminithart>
    trapinithart(); // install kernel trap vector
    80000f18:	6f8010ef          	jal	80002610 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000f1c:	18d040ef          	jal	800058a8 <plicinithart>
  }

  scheduler();
    80000f20:	6e3000ef          	jal	80001e02 <scheduler>
    consoleinit();
    80000f24:	d0cff0ef          	jal	80000430 <consoleinit>
    printkinit();
    80000f28:	949ff0ef          	jal	80000870 <printkinit>
    printk("\n");
    80000f2c:	00006517          	auipc	a0,0x6
    80000f30:	14c50513          	addi	a0,a0,332 # 80007078 <etext+0x78>
    80000f34:	dd6ff0ef          	jal	8000050a <printk>
    printk("xv6 kernel is booting\n");
    80000f38:	00006517          	auipc	a0,0x6
    80000f3c:	14850513          	addi	a0,a0,328 # 80007080 <etext+0x80>
    80000f40:	dcaff0ef          	jal	8000050a <printk>
    printk("\n");
    80000f44:	00006517          	auipc	a0,0x6
    80000f48:	13450513          	addi	a0,a0,308 # 80007078 <etext+0x78>
    80000f4c:	dbeff0ef          	jal	8000050a <printk>
    kinit();            // physical page allocator
    80000f50:	bcbff0ef          	jal	80000b1a <kinit>
    kvminit();          // create kernel page table
    80000f54:	2ce000ef          	jal	80001222 <kvminit>
    kvminithart();      // turn on paging
    80000f58:	03e000ef          	jal	80000f96 <kvminithart>
    procinit();         // process table
    80000f5c:	147000ef          	jal	800018a2 <procinit>
    trapinit();         // trap vectors
    80000f60:	68c010ef          	jal	800025ec <trapinit>
    trapinithart();     // install kernel trap vector
    80000f64:	6ac010ef          	jal	80002610 <trapinithart>
    plicinit();         // set up interrupt controller
    80000f68:	127040ef          	jal	8000588e <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000f6c:	13d040ef          	jal	800058a8 <plicinithart>
    binit();            // buffer cache
    80000f70:	5e3010ef          	jal	80002d52 <binit>
    iinit();            // inode table
    80000f74:	334020ef          	jal	800032a8 <iinit>
    fileinit();         // file table
    80000f78:	362030ef          	jal	800042da <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f7c:	223040ef          	jal	8000599e <virtio_disk_init>
    userinit();         // first user process
    80000f80:	4d7000ef          	jal	80001c56 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000f84:	00009797          	auipc	a5,0x9
    80000f88:	48c78793          	addi	a5,a5,1164 # 8000a410 <started>
    80000f8c:	4705                	li	a4,1
    80000f8e:	0310000f          	fence	rw,w
    80000f92:	c398                	sw	a4,0(a5)
    80000f94:	b771                	j	80000f20 <main+0x3e>

0000000080000f96 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000f96:	1141                	addi	sp,sp,-16
    80000f98:	e406                	sd	ra,8(sp)
    80000f9a:	e022                	sd	s0,0(sp)
    80000f9c:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f9e:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000fa2:	00009797          	auipc	a5,0x9
    80000fa6:	4767b783          	ld	a5,1142(a5) # 8000a418 <kernel_pagetable>
    80000faa:	83b1                	srli	a5,a5,0xc
    80000fac:	577d                	li	a4,-1
    80000fae:	177e                	slli	a4,a4,0x3f
    80000fb0:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    80000fb2:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000fb6:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000fba:	60a2                	ld	ra,8(sp)
    80000fbc:	6402                	ld	s0,0(sp)
    80000fbe:	0141                	addi	sp,sp,16
    80000fc0:	8082                	ret

0000000080000fc2 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000fc2:	7139                	addi	sp,sp,-64
    80000fc4:	fc06                	sd	ra,56(sp)
    80000fc6:	f822                	sd	s0,48(sp)
    80000fc8:	f426                	sd	s1,40(sp)
    80000fca:	f04a                	sd	s2,32(sp)
    80000fcc:	ec4e                	sd	s3,24(sp)
    80000fce:	e852                	sd	s4,16(sp)
    80000fd0:	e456                	sd	s5,8(sp)
    80000fd2:	e05a                	sd	s6,0(sp)
    80000fd4:	0080                	addi	s0,sp,64
    80000fd6:	84aa                	mv	s1,a0
    80000fd8:	89ae                	mv	s3,a1
    80000fda:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    80000fdc:	57fd                	li	a5,-1
    80000fde:	83e9                	srli	a5,a5,0x1a
    80000fe0:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80000fe2:	4ab1                	li	s5,12
  if (va >= MAXVA)
    80000fe4:	04b7e263          	bltu	a5,a1,80001028 <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80000fe8:	0149d933          	srl	s2,s3,s4
    80000fec:	1ff97913          	andi	s2,s2,511
    80000ff0:	090e                	slli	s2,s2,0x3
    80000ff2:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80000ff4:	00093483          	ld	s1,0(s2)
    80000ff8:	0014f793          	andi	a5,s1,1
    80000ffc:	cf85                	beqz	a5,80001034 <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000ffe:	80a9                	srli	s1,s1,0xa
    80001000:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--) {
    80001002:	3a5d                	addiw	s4,s4,-9
    80001004:	ff5a12e3          	bne	s4,s5,80000fe8 <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80001008:	00c9d513          	srli	a0,s3,0xc
    8000100c:	1ff57513          	andi	a0,a0,511
    80001010:	050e                	slli	a0,a0,0x3
    80001012:	9526                	add	a0,a0,s1
}
    80001014:	70e2                	ld	ra,56(sp)
    80001016:	7442                	ld	s0,48(sp)
    80001018:	74a2                	ld	s1,40(sp)
    8000101a:	7902                	ld	s2,32(sp)
    8000101c:	69e2                	ld	s3,24(sp)
    8000101e:	6a42                	ld	s4,16(sp)
    80001020:	6aa2                	ld	s5,8(sp)
    80001022:	6b02                	ld	s6,0(sp)
    80001024:	6121                	addi	sp,sp,64
    80001026:	8082                	ret
    panic("walk");
    80001028:	00006517          	auipc	a0,0x6
    8000102c:	08850513          	addi	a0,a0,136 # 800070b0 <etext+0xb0>
    80001030:	805ff0ef          	jal	80000834 <panic>
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    80001034:	020b0263          	beqz	s6,80001058 <walk+0x96>
    80001038:	b17ff0ef          	jal	80000b4e <kalloc>
    8000103c:	84aa                	mv	s1,a0
    8000103e:	d979                	beqz	a0,80001014 <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    80001040:	6605                	lui	a2,0x1
    80001042:	4581                	li	a1,0
    80001044:	ce9ff0ef          	jal	80000d2c <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001048:	00c4d793          	srli	a5,s1,0xc
    8000104c:	07aa                	slli	a5,a5,0xa
    8000104e:	0017e793          	ori	a5,a5,1
    80001052:	00f93023          	sd	a5,0(s2)
    80001056:	b775                	j	80001002 <walk+0x40>
        return 0;
    80001058:	4501                	li	a0,0
    8000105a:	bf6d                	j	80001014 <walk+0x52>

000000008000105c <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    8000105c:	57fd                	li	a5,-1
    8000105e:	83e9                	srli	a5,a5,0x1a
    80001060:	00b7f463          	bgeu	a5,a1,80001068 <walkaddr+0xc>
    return 0;
    80001064:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001066:	8082                	ret
{
    80001068:	1141                	addi	sp,sp,-16
    8000106a:	e406                	sd	ra,8(sp)
    8000106c:	e022                	sd	s0,0(sp)
    8000106e:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80001070:	4601                	li	a2,0
    80001072:	f51ff0ef          	jal	80000fc2 <walk>
  if (pte == 0)
    80001076:	c901                	beqz	a0,80001086 <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    80001078:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    8000107a:	0117f693          	andi	a3,a5,17
    8000107e:	4745                	li	a4,17
    return 0;
    80001080:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    80001082:	00e68663          	beq	a3,a4,8000108e <walkaddr+0x32>
}
    80001086:	60a2                	ld	ra,8(sp)
    80001088:	6402                	ld	s0,0(sp)
    8000108a:	0141                	addi	sp,sp,16
    8000108c:	8082                	ret
  pa = PTE2PA(*pte);
    8000108e:	83a9                	srli	a5,a5,0xa
    80001090:	00c79513          	slli	a0,a5,0xc
  return pa;
    80001094:	bfcd                	j	80001086 <walkaddr+0x2a>

0000000080001096 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001096:	715d                	addi	sp,sp,-80
    80001098:	e486                	sd	ra,72(sp)
    8000109a:	e0a2                	sd	s0,64(sp)
    8000109c:	fc26                	sd	s1,56(sp)
    8000109e:	f84a                	sd	s2,48(sp)
    800010a0:	f44e                	sd	s3,40(sp)
    800010a2:	f052                	sd	s4,32(sp)
    800010a4:	ec56                	sd	s5,24(sp)
    800010a6:	e85a                	sd	s6,16(sp)
    800010a8:	e45e                	sd	s7,8(sp)
    800010aa:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    800010ac:	03459793          	slli	a5,a1,0x34
    800010b0:	eba1                	bnez	a5,80001100 <mappages+0x6a>
    800010b2:	8a2a                	mv	s4,a0
    800010b4:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    800010b6:	03461793          	slli	a5,a2,0x34
    800010ba:	eba9                	bnez	a5,8000110c <mappages+0x76>
    panic("mappages: size not aligned");

  if (size == 0)
    800010bc:	ce31                	beqz	a2,80001118 <mappages+0x82>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    800010be:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    800010c2:	80060613          	addi	a2,a2,-2048
    800010c6:	00b60933          	add	s2,a2,a1
  a = va;
    800010ca:	84ae                	mv	s1,a1
  for (;;) {
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010cc:	4b05                	li	s6,1
    800010ce:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    800010d2:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010d4:	865a                	mv	a2,s6
    800010d6:	85a6                	mv	a1,s1
    800010d8:	8552                	mv	a0,s4
    800010da:	ee9ff0ef          	jal	80000fc2 <walk>
    800010de:	c929                	beqz	a0,80001130 <mappages+0x9a>
    if (*pte & PTE_V)
    800010e0:	611c                	ld	a5,0(a0)
    800010e2:	8b85                	andi	a5,a5,1
    800010e4:	e3a1                	bnez	a5,80001124 <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800010e6:	013487b3          	add	a5,s1,s3
    800010ea:	83b1                	srli	a5,a5,0xc
    800010ec:	07aa                	slli	a5,a5,0xa
    800010ee:	0157e7b3          	or	a5,a5,s5
    800010f2:	0017e793          	ori	a5,a5,1
    800010f6:	e11c                	sd	a5,0(a0)
    if (a == last)
    800010f8:	05248863          	beq	s1,s2,80001148 <mappages+0xb2>
    a += PGSIZE;
    800010fc:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010fe:	bfd9                	j	800010d4 <mappages+0x3e>
    panic("mappages: va not aligned");
    80001100:	00006517          	auipc	a0,0x6
    80001104:	fb850513          	addi	a0,a0,-72 # 800070b8 <etext+0xb8>
    80001108:	f2cff0ef          	jal	80000834 <panic>
    panic("mappages: size not aligned");
    8000110c:	00006517          	auipc	a0,0x6
    80001110:	fcc50513          	addi	a0,a0,-52 # 800070d8 <etext+0xd8>
    80001114:	f20ff0ef          	jal	80000834 <panic>
    panic("mappages: size");
    80001118:	00006517          	auipc	a0,0x6
    8000111c:	fe050513          	addi	a0,a0,-32 # 800070f8 <etext+0xf8>
    80001120:	f14ff0ef          	jal	80000834 <panic>
      panic("mappages: remap");
    80001124:	00006517          	auipc	a0,0x6
    80001128:	fe450513          	addi	a0,a0,-28 # 80007108 <etext+0x108>
    8000112c:	f08ff0ef          	jal	80000834 <panic>
      return -1;
    80001130:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001132:	60a6                	ld	ra,72(sp)
    80001134:	6406                	ld	s0,64(sp)
    80001136:	74e2                	ld	s1,56(sp)
    80001138:	7942                	ld	s2,48(sp)
    8000113a:	79a2                	ld	s3,40(sp)
    8000113c:	7a02                	ld	s4,32(sp)
    8000113e:	6ae2                	ld	s5,24(sp)
    80001140:	6b42                	ld	s6,16(sp)
    80001142:	6ba2                	ld	s7,8(sp)
    80001144:	6161                	addi	sp,sp,80
    80001146:	8082                	ret
  return 0;
    80001148:	4501                	li	a0,0
    8000114a:	b7e5                	j	80001132 <mappages+0x9c>

000000008000114c <kvmmap>:
{
    8000114c:	1141                	addi	sp,sp,-16
    8000114e:	e406                	sd	ra,8(sp)
    80001150:	e022                	sd	s0,0(sp)
    80001152:	0800                	addi	s0,sp,16
    80001154:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001156:	86b2                	mv	a3,a2
    80001158:	863e                	mv	a2,a5
    8000115a:	f3dff0ef          	jal	80001096 <mappages>
    8000115e:	e509                	bnez	a0,80001168 <kvmmap+0x1c>
}
    80001160:	60a2                	ld	ra,8(sp)
    80001162:	6402                	ld	s0,0(sp)
    80001164:	0141                	addi	sp,sp,16
    80001166:	8082                	ret
    panic("kvmmap");
    80001168:	00006517          	auipc	a0,0x6
    8000116c:	fb050513          	addi	a0,a0,-80 # 80007118 <etext+0x118>
    80001170:	ec4ff0ef          	jal	80000834 <panic>

0000000080001174 <kvmmake>:
{
    80001174:	1101                	addi	sp,sp,-32
    80001176:	ec06                	sd	ra,24(sp)
    80001178:	e822                	sd	s0,16(sp)
    8000117a:	e426                	sd	s1,8(sp)
    8000117c:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    8000117e:	9d1ff0ef          	jal	80000b4e <kalloc>
    80001182:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    80001184:	6605                	lui	a2,0x1
    80001186:	4581                	li	a1,0
    80001188:	ba5ff0ef          	jal	80000d2c <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    8000118c:	4719                	li	a4,6
    8000118e:	6685                	lui	a3,0x1
    80001190:	10000637          	lui	a2,0x10000
    80001194:	85b2                	mv	a1,a2
    80001196:	8526                	mv	a0,s1
    80001198:	fb5ff0ef          	jal	8000114c <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    8000119c:	4719                	li	a4,6
    8000119e:	6685                	lui	a3,0x1
    800011a0:	10001637          	lui	a2,0x10001
    800011a4:	85b2                	mv	a1,a2
    800011a6:	8526                	mv	a0,s1
    800011a8:	fa5ff0ef          	jal	8000114c <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800011ac:	4719                	li	a4,6
    800011ae:	040006b7          	lui	a3,0x4000
    800011b2:	0c000637          	lui	a2,0xc000
    800011b6:	85b2                	mv	a1,a2
    800011b8:	8526                	mv	a0,s1
    800011ba:	f93ff0ef          	jal	8000114c <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    800011be:	4729                	li	a4,10
    800011c0:	80006697          	auipc	a3,0x80006
    800011c4:	e4068693          	addi	a3,a3,-448 # 7000 <_entry-0x7fff9000>
    800011c8:	4605                	li	a2,1
    800011ca:	067e                	slli	a2,a2,0x1f
    800011cc:	85b2                	mv	a1,a2
    800011ce:	8526                	mv	a0,s1
    800011d0:	f7dff0ef          	jal	8000114c <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    800011d4:	4719                	li	a4,6
    800011d6:	00006697          	auipc	a3,0x6
    800011da:	e2a68693          	addi	a3,a3,-470 # 80007000 <etext>
    800011de:	47c5                	li	a5,17
    800011e0:	07ee                	slli	a5,a5,0x1b
    800011e2:	40d786b3          	sub	a3,a5,a3
    800011e6:	00006617          	auipc	a2,0x6
    800011ea:	e1a60613          	addi	a2,a2,-486 # 80007000 <etext>
    800011ee:	85b2                	mv	a1,a2
    800011f0:	8526                	mv	a0,s1
    800011f2:	f5bff0ef          	jal	8000114c <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800011f6:	4729                	li	a4,10
    800011f8:	6685                	lui	a3,0x1
    800011fa:	00005617          	auipc	a2,0x5
    800011fe:	e0660613          	addi	a2,a2,-506 # 80006000 <_trampoline>
    80001202:	040005b7          	lui	a1,0x4000
    80001206:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001208:	05b2                	slli	a1,a1,0xc
    8000120a:	8526                	mv	a0,s1
    8000120c:	f41ff0ef          	jal	8000114c <kvmmap>
  proc_mapstacks(kpgtbl);
    80001210:	8526                	mv	a0,s1
    80001212:	5ec000ef          	jal	800017fe <proc_mapstacks>
}
    80001216:	8526                	mv	a0,s1
    80001218:	60e2                	ld	ra,24(sp)
    8000121a:	6442                	ld	s0,16(sp)
    8000121c:	64a2                	ld	s1,8(sp)
    8000121e:	6105                	addi	sp,sp,32
    80001220:	8082                	ret

0000000080001222 <kvminit>:
{
    80001222:	1141                	addi	sp,sp,-16
    80001224:	e406                	sd	ra,8(sp)
    80001226:	e022                	sd	s0,0(sp)
    80001228:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    8000122a:	f4bff0ef          	jal	80001174 <kvmmake>
    8000122e:	00009797          	auipc	a5,0x9
    80001232:	1ea7b523          	sd	a0,490(a5) # 8000a418 <kernel_pagetable>
}
    80001236:	60a2                	ld	ra,8(sp)
    80001238:	6402                	ld	s0,0(sp)
    8000123a:	0141                	addi	sp,sp,16
    8000123c:	8082                	ret

000000008000123e <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    8000123e:	1101                	addi	sp,sp,-32
    80001240:	ec06                	sd	ra,24(sp)
    80001242:	e822                	sd	s0,16(sp)
    80001244:	e426                	sd	s1,8(sp)
    80001246:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    80001248:	907ff0ef          	jal	80000b4e <kalloc>
    8000124c:	84aa                	mv	s1,a0
  if (pagetable == 0)
    8000124e:	c509                	beqz	a0,80001258 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80001250:	6605                	lui	a2,0x1
    80001252:	4581                	li	a1,0
    80001254:	ad9ff0ef          	jal	80000d2c <memset>
  return pagetable;
}
    80001258:	8526                	mv	a0,s1
    8000125a:	60e2                	ld	ra,24(sp)
    8000125c:	6442                	ld	s0,16(sp)
    8000125e:	64a2                	ld	s1,8(sp)
    80001260:	6105                	addi	sp,sp,32
    80001262:	8082                	ret

0000000080001264 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001264:	7139                	addi	sp,sp,-64
    80001266:	fc06                	sd	ra,56(sp)
    80001268:	f822                	sd	s0,48(sp)
    8000126a:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    8000126c:	03459793          	slli	a5,a1,0x34
    80001270:	e38d                	bnez	a5,80001292 <uvmunmap+0x2e>
    80001272:	f04a                	sd	s2,32(sp)
    80001274:	ec4e                	sd	s3,24(sp)
    80001276:	e852                	sd	s4,16(sp)
    80001278:	e456                	sd	s5,8(sp)
    8000127a:	e05a                	sd	s6,0(sp)
    8000127c:	8a2a                	mv	s4,a0
    8000127e:	892e                	mv	s2,a1
    80001280:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    80001282:	0632                	slli	a2,a2,0xc
    80001284:	00b609b3          	add	s3,a2,a1
    80001288:	6b05                	lui	s6,0x1
    8000128a:	0535f963          	bgeu	a1,s3,800012dc <uvmunmap+0x78>
    8000128e:	f426                	sd	s1,40(sp)
    80001290:	a015                	j	800012b4 <uvmunmap+0x50>
    80001292:	f426                	sd	s1,40(sp)
    80001294:	f04a                	sd	s2,32(sp)
    80001296:	ec4e                	sd	s3,24(sp)
    80001298:	e852                	sd	s4,16(sp)
    8000129a:	e456                	sd	s5,8(sp)
    8000129c:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    8000129e:	00006517          	auipc	a0,0x6
    800012a2:	e8250513          	addi	a0,a0,-382 # 80007120 <etext+0x120>
    800012a6:	d8eff0ef          	jal	80000834 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    800012aa:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800012ae:	995a                	add	s2,s2,s6
    800012b0:	03397563          	bgeu	s2,s3,800012da <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    800012b4:	4601                	li	a2,0
    800012b6:	85ca                	mv	a1,s2
    800012b8:	8552                	mv	a0,s4
    800012ba:	d09ff0ef          	jal	80000fc2 <walk>
    800012be:	84aa                	mv	s1,a0
    800012c0:	d57d                	beqz	a0,800012ae <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    800012c2:	611c                	ld	a5,0(a0)
    800012c4:	0017f713          	andi	a4,a5,1
    800012c8:	d37d                	beqz	a4,800012ae <uvmunmap+0x4a>
    if (do_free) {
    800012ca:	fe0a80e3          	beqz	s5,800012aa <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    800012ce:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    800012d0:	00c79513          	slli	a0,a5,0xc
    800012d4:	f92ff0ef          	jal	80000a66 <kfree>
    800012d8:	bfc9                	j	800012aa <uvmunmap+0x46>
    800012da:	74a2                	ld	s1,40(sp)
    800012dc:	7902                	ld	s2,32(sp)
    800012de:	69e2                	ld	s3,24(sp)
    800012e0:	6a42                	ld	s4,16(sp)
    800012e2:	6aa2                	ld	s5,8(sp)
    800012e4:	6b02                	ld	s6,0(sp)
  }
}
    800012e6:	70e2                	ld	ra,56(sp)
    800012e8:	7442                	ld	s0,48(sp)
    800012ea:	6121                	addi	sp,sp,64
    800012ec:	8082                	ret

00000000800012ee <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800012ee:	1101                	addi	sp,sp,-32
    800012f0:	ec06                	sd	ra,24(sp)
    800012f2:	e822                	sd	s0,16(sp)
    800012f4:	e426                	sd	s1,8(sp)
    800012f6:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    800012f8:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    800012fa:	00b67d63          	bgeu	a2,a1,80001314 <uvmdealloc+0x26>
    800012fe:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    80001300:	6785                	lui	a5,0x1
    80001302:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001304:	00f60733          	add	a4,a2,a5
    80001308:	76fd                	lui	a3,0xfffff
    8000130a:	8f75                	and	a4,a4,a3
    8000130c:	97ae                	add	a5,a5,a1
    8000130e:	8ff5                	and	a5,a5,a3
    80001310:	00f76863          	bltu	a4,a5,80001320 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    80001314:	8526                	mv	a0,s1
    80001316:	60e2                	ld	ra,24(sp)
    80001318:	6442                	ld	s0,16(sp)
    8000131a:	64a2                	ld	s1,8(sp)
    8000131c:	6105                	addi	sp,sp,32
    8000131e:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001320:	8f99                	sub	a5,a5,a4
    80001322:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80001324:	4685                	li	a3,1
    80001326:	0007861b          	sext.w	a2,a5
    8000132a:	85ba                	mv	a1,a4
    8000132c:	f39ff0ef          	jal	80001264 <uvmunmap>
    80001330:	b7d5                	j	80001314 <uvmdealloc+0x26>

0000000080001332 <uvmalloc>:
  if (newsz < oldsz)
    80001332:	0ab66163          	bltu	a2,a1,800013d4 <uvmalloc+0xa2>
{
    80001336:	715d                	addi	sp,sp,-80
    80001338:	e486                	sd	ra,72(sp)
    8000133a:	e0a2                	sd	s0,64(sp)
    8000133c:	f84a                	sd	s2,48(sp)
    8000133e:	f052                	sd	s4,32(sp)
    80001340:	ec56                	sd	s5,24(sp)
    80001342:	e45e                	sd	s7,8(sp)
    80001344:	0880                	addi	s0,sp,80
    80001346:	8aaa                	mv	s5,a0
    80001348:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    8000134a:	6785                	lui	a5,0x1
    8000134c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000134e:	95be                	add	a1,a1,a5
    80001350:	77fd                	lui	a5,0xfffff
    80001352:	00f5f933          	and	s2,a1,a5
    80001356:	8bca                	mv	s7,s2
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001358:	08c97063          	bgeu	s2,a2,800013d8 <uvmalloc+0xa6>
    8000135c:	fc26                	sd	s1,56(sp)
    8000135e:	f44e                	sd	s3,40(sp)
    80001360:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    80001362:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001364:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80001368:	fe6ff0ef          	jal	80000b4e <kalloc>
    8000136c:	84aa                	mv	s1,a0
    if (mem == 0) {
    8000136e:	c50d                	beqz	a0,80001398 <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    80001370:	864e                	mv	a2,s3
    80001372:	4581                	li	a1,0
    80001374:	9b9ff0ef          	jal	80000d2c <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001378:	875a                	mv	a4,s6
    8000137a:	86a6                	mv	a3,s1
    8000137c:	864e                	mv	a2,s3
    8000137e:	85ca                	mv	a1,s2
    80001380:	8556                	mv	a0,s5
    80001382:	d15ff0ef          	jal	80001096 <mappages>
    80001386:	e915                	bnez	a0,800013ba <uvmalloc+0x88>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001388:	994e                	add	s2,s2,s3
    8000138a:	fd496fe3          	bltu	s2,s4,80001368 <uvmalloc+0x36>
  return newsz;
    8000138e:	8552                	mv	a0,s4
    80001390:	74e2                	ld	s1,56(sp)
    80001392:	79a2                	ld	s3,40(sp)
    80001394:	6b42                	ld	s6,16(sp)
    80001396:	a811                	j	800013aa <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    80001398:	865e                	mv	a2,s7
    8000139a:	85ca                	mv	a1,s2
    8000139c:	8556                	mv	a0,s5
    8000139e:	f51ff0ef          	jal	800012ee <uvmdealloc>
      return 0;
    800013a2:	4501                	li	a0,0
    800013a4:	74e2                	ld	s1,56(sp)
    800013a6:	79a2                	ld	s3,40(sp)
    800013a8:	6b42                	ld	s6,16(sp)
}
    800013aa:	60a6                	ld	ra,72(sp)
    800013ac:	6406                	ld	s0,64(sp)
    800013ae:	7942                	ld	s2,48(sp)
    800013b0:	7a02                	ld	s4,32(sp)
    800013b2:	6ae2                	ld	s5,24(sp)
    800013b4:	6ba2                	ld	s7,8(sp)
    800013b6:	6161                	addi	sp,sp,80
    800013b8:	8082                	ret
      kfree(mem);
    800013ba:	8526                	mv	a0,s1
    800013bc:	eaaff0ef          	jal	80000a66 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800013c0:	865e                	mv	a2,s7
    800013c2:	85ca                	mv	a1,s2
    800013c4:	8556                	mv	a0,s5
    800013c6:	f29ff0ef          	jal	800012ee <uvmdealloc>
      return 0;
    800013ca:	4501                	li	a0,0
    800013cc:	74e2                	ld	s1,56(sp)
    800013ce:	79a2                	ld	s3,40(sp)
    800013d0:	6b42                	ld	s6,16(sp)
    800013d2:	bfe1                	j	800013aa <uvmalloc+0x78>
    return oldsz;
    800013d4:	852e                	mv	a0,a1
}
    800013d6:	8082                	ret
  return newsz;
    800013d8:	8532                	mv	a0,a2
    800013da:	bfc1                	j	800013aa <uvmalloc+0x78>

00000000800013dc <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800013dc:	7179                	addi	sp,sp,-48
    800013de:	f406                	sd	ra,40(sp)
    800013e0:	f022                	sd	s0,32(sp)
    800013e2:	ec26                	sd	s1,24(sp)
    800013e4:	e84a                	sd	s2,16(sp)
    800013e6:	e44e                	sd	s3,8(sp)
    800013e8:	1800                	addi	s0,sp,48
    800013ea:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    800013ec:	84aa                	mv	s1,a0
    800013ee:	6905                	lui	s2,0x1
    800013f0:	992a                	add	s2,s2,a0
    800013f2:	a811                	j	80001406 <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if (pte & PTE_V) {
      panic("freewalk: leaf");
    800013f4:	00006517          	auipc	a0,0x6
    800013f8:	d4450513          	addi	a0,a0,-700 # 80007138 <etext+0x138>
    800013fc:	c38ff0ef          	jal	80000834 <panic>
  for (int i = 0; i < 512; i++) {
    80001400:	04a1                	addi	s1,s1,8
    80001402:	03248163          	beq	s1,s2,80001424 <freewalk+0x48>
    pte_t pte = pagetable[i];
    80001406:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001408:	0017f713          	andi	a4,a5,1
    8000140c:	db75                	beqz	a4,80001400 <freewalk+0x24>
    8000140e:	00e7f713          	andi	a4,a5,14
    80001412:	f36d                	bnez	a4,800013f4 <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    80001414:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001416:	00c79513          	slli	a0,a5,0xc
    8000141a:	fc3ff0ef          	jal	800013dc <freewalk>
      pagetable[i] = 0;
    8000141e:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001422:	bff9                	j	80001400 <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
    80001424:	854e                	mv	a0,s3
    80001426:	e40ff0ef          	jal	80000a66 <kfree>
}
    8000142a:	70a2                	ld	ra,40(sp)
    8000142c:	7402                	ld	s0,32(sp)
    8000142e:	64e2                	ld	s1,24(sp)
    80001430:	6942                	ld	s2,16(sp)
    80001432:	69a2                	ld	s3,8(sp)
    80001434:	6145                	addi	sp,sp,48
    80001436:	8082                	ret

0000000080001438 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001438:	1101                	addi	sp,sp,-32
    8000143a:	ec06                	sd	ra,24(sp)
    8000143c:	e822                	sd	s0,16(sp)
    8000143e:	e426                	sd	s1,8(sp)
    80001440:	1000                	addi	s0,sp,32
    80001442:	84aa                	mv	s1,a0
  if (sz > 0)
    80001444:	e989                	bnez	a1,80001456 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    80001446:	8526                	mv	a0,s1
    80001448:	f95ff0ef          	jal	800013dc <freewalk>
}
    8000144c:	60e2                	ld	ra,24(sp)
    8000144e:	6442                	ld	s0,16(sp)
    80001450:	64a2                	ld	s1,8(sp)
    80001452:	6105                	addi	sp,sp,32
    80001454:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    80001456:	6785                	lui	a5,0x1
    80001458:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000145a:	95be                	add	a1,a1,a5
    8000145c:	4685                	li	a3,1
    8000145e:	00c5d613          	srli	a2,a1,0xc
    80001462:	4581                	li	a1,0
    80001464:	e01ff0ef          	jal	80001264 <uvmunmap>
    80001468:	bff9                	j	80001446 <uvmfree+0xe>

000000008000146a <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    8000146a:	ca59                	beqz	a2,80001500 <uvmcopy+0x96>
{
    8000146c:	715d                	addi	sp,sp,-80
    8000146e:	e486                	sd	ra,72(sp)
    80001470:	e0a2                	sd	s0,64(sp)
    80001472:	fc26                	sd	s1,56(sp)
    80001474:	f84a                	sd	s2,48(sp)
    80001476:	f44e                	sd	s3,40(sp)
    80001478:	f052                	sd	s4,32(sp)
    8000147a:	ec56                	sd	s5,24(sp)
    8000147c:	e85a                	sd	s6,16(sp)
    8000147e:	e45e                	sd	s7,8(sp)
    80001480:	0880                	addi	s0,sp,80
    80001482:	8b2a                	mv	s6,a0
    80001484:	8bae                	mv	s7,a1
    80001486:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    80001488:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    8000148a:	6a05                	lui	s4,0x1
    8000148c:	a021                	j	80001494 <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    8000148e:	94d2                	add	s1,s1,s4
    80001490:	0554fc63          	bgeu	s1,s5,800014e8 <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    80001494:	4601                	li	a2,0
    80001496:	85a6                	mv	a1,s1
    80001498:	855a                	mv	a0,s6
    8000149a:	b29ff0ef          	jal	80000fc2 <walk>
    8000149e:	d965                	beqz	a0,8000148e <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    800014a0:	00053983          	ld	s3,0(a0)
    800014a4:	0019f793          	andi	a5,s3,1
    800014a8:	d3fd                	beqz	a5,8000148e <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    800014aa:	ea4ff0ef          	jal	80000b4e <kalloc>
    800014ae:	892a                	mv	s2,a0
    800014b0:	c11d                	beqz	a0,800014d6 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    800014b2:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    800014b6:	8652                	mv	a2,s4
    800014b8:	05b2                	slli	a1,a1,0xc
    800014ba:	8d3ff0ef          	jal	80000d8c <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    800014be:	3ff9f713          	andi	a4,s3,1023
    800014c2:	86ca                	mv	a3,s2
    800014c4:	8652                	mv	a2,s4
    800014c6:	85a6                	mv	a1,s1
    800014c8:	855e                	mv	a0,s7
    800014ca:	bcdff0ef          	jal	80001096 <mappages>
    800014ce:	d161                	beqz	a0,8000148e <uvmcopy+0x24>
      kfree(mem);
    800014d0:	854a                	mv	a0,s2
    800014d2:	d94ff0ef          	jal	80000a66 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800014d6:	4685                	li	a3,1
    800014d8:	00c4d613          	srli	a2,s1,0xc
    800014dc:	4581                	li	a1,0
    800014de:	855e                	mv	a0,s7
    800014e0:	d85ff0ef          	jal	80001264 <uvmunmap>
  return -1;
    800014e4:	557d                	li	a0,-1
    800014e6:	a011                	j	800014ea <uvmcopy+0x80>
  return 0;
    800014e8:	4501                	li	a0,0
}
    800014ea:	60a6                	ld	ra,72(sp)
    800014ec:	6406                	ld	s0,64(sp)
    800014ee:	74e2                	ld	s1,56(sp)
    800014f0:	7942                	ld	s2,48(sp)
    800014f2:	79a2                	ld	s3,40(sp)
    800014f4:	7a02                	ld	s4,32(sp)
    800014f6:	6ae2                	ld	s5,24(sp)
    800014f8:	6b42                	ld	s6,16(sp)
    800014fa:	6ba2                	ld	s7,8(sp)
    800014fc:	6161                	addi	sp,sp,80
    800014fe:	8082                	ret
  return 0;
    80001500:	4501                	li	a0,0
}
    80001502:	8082                	ret

0000000080001504 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80001504:	1141                	addi	sp,sp,-16
    80001506:	e406                	sd	ra,8(sp)
    80001508:	e022                	sd	s0,0(sp)
    8000150a:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    8000150c:	4601                	li	a2,0
    8000150e:	ab5ff0ef          	jal	80000fc2 <walk>
  if (pte == 0)
    80001512:	c901                	beqz	a0,80001522 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80001514:	611c                	ld	a5,0(a0)
    80001516:	9bbd                	andi	a5,a5,-17
    80001518:	e11c                	sd	a5,0(a0)
}
    8000151a:	60a2                	ld	ra,8(sp)
    8000151c:	6402                	ld	s0,0(sp)
    8000151e:	0141                	addi	sp,sp,16
    80001520:	8082                	ret
    panic("uvmclear");
    80001522:	00006517          	auipc	a0,0x6
    80001526:	c2650513          	addi	a0,a0,-986 # 80007148 <etext+0x148>
    8000152a:	b0aff0ef          	jal	80000834 <panic>

000000008000152e <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    8000152e:	1141                	addi	sp,sp,-16
    80001530:	e406                	sd	ra,8(sp)
    80001532:	e022                	sd	s0,0(sp)
    80001534:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001536:	4601                	li	a2,0
    80001538:	a8bff0ef          	jal	80000fc2 <walk>
  if (pte == 0) {
    8000153c:	c119                	beqz	a0,80001542 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V) {
    8000153e:	6108                	ld	a0,0(a0)
    80001540:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80001542:	60a2                	ld	ra,8(sp)
    80001544:	6402                	ld	s0,0(sp)
    80001546:	0141                	addi	sp,sp,16
    80001548:	8082                	ret

000000008000154a <vmfault>:
{
    8000154a:	7179                	addi	sp,sp,-48
    8000154c:	f406                	sd	ra,40(sp)
    8000154e:	f022                	sd	s0,32(sp)
    80001550:	e052                	sd	s4,0(sp)
    80001552:	1800                	addi	s0,sp,48
    return 0;
    80001554:	4a01                	li	s4,0
  if (va >= psz)
    80001556:	00b66863          	bltu	a2,a1,80001566 <vmfault+0x1c>
}
    8000155a:	8552                	mv	a0,s4
    8000155c:	70a2                	ld	ra,40(sp)
    8000155e:	7402                	ld	s0,32(sp)
    80001560:	6a02                	ld	s4,0(sp)
    80001562:	6145                	addi	sp,sp,48
    80001564:	8082                	ret
    80001566:	ec26                	sd	s1,24(sp)
    80001568:	e44e                	sd	s3,8(sp)
    8000156a:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    8000156c:	77fd                	lui	a5,0xfffff
    8000156e:	00f679b3          	and	s3,a2,a5
  if (ismapped(pagetable, va)) {
    80001572:	85ce                	mv	a1,s3
    80001574:	fbbff0ef          	jal	8000152e <ismapped>
    return 0;
    80001578:	4a01                	li	s4,0
  if (ismapped(pagetable, va)) {
    8000157a:	c501                	beqz	a0,80001582 <vmfault+0x38>
    8000157c:	64e2                	ld	s1,24(sp)
    8000157e:	69a2                	ld	s3,8(sp)
    80001580:	bfe9                	j	8000155a <vmfault+0x10>
    80001582:	e84a                	sd	s2,16(sp)
  mem = (uint64)kalloc();
    80001584:	dcaff0ef          	jal	80000b4e <kalloc>
    80001588:	892a                	mv	s2,a0
  if (mem == 0)
    8000158a:	c915                	beqz	a0,800015be <vmfault+0x74>
  mem = (uint64)kalloc();
    8000158c:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    8000158e:	6605                	lui	a2,0x1
    80001590:	4581                	li	a1,0
    80001592:	f9aff0ef          	jal	80000d2c <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    80001596:	4759                	li	a4,22
    80001598:	86ca                	mv	a3,s2
    8000159a:	6605                	lui	a2,0x1
    8000159c:	85ce                	mv	a1,s3
    8000159e:	8526                	mv	a0,s1
    800015a0:	af7ff0ef          	jal	80001096 <mappages>
    800015a4:	e509                	bnez	a0,800015ae <vmfault+0x64>
    800015a6:	64e2                	ld	s1,24(sp)
    800015a8:	6942                	ld	s2,16(sp)
    800015aa:	69a2                	ld	s3,8(sp)
    800015ac:	b77d                	j	8000155a <vmfault+0x10>
    kfree((void *)mem);
    800015ae:	854a                	mv	a0,s2
    800015b0:	cb6ff0ef          	jal	80000a66 <kfree>
    return 0;
    800015b4:	4a01                	li	s4,0
    800015b6:	64e2                	ld	s1,24(sp)
    800015b8:	6942                	ld	s2,16(sp)
    800015ba:	69a2                	ld	s3,8(sp)
    800015bc:	bf79                	j	8000155a <vmfault+0x10>
    800015be:	64e2                	ld	s1,24(sp)
    800015c0:	6942                	ld	s2,16(sp)
    800015c2:	69a2                	ld	s3,8(sp)
    800015c4:	bf59                	j	8000155a <vmfault+0x10>

00000000800015c6 <copyout>:
  while (len > 0) {
    800015c6:	cf49                	beqz	a4,80001660 <copyout+0x9a>
{
    800015c8:	7159                	addi	sp,sp,-112
    800015ca:	f486                	sd	ra,104(sp)
    800015cc:	f0a2                	sd	s0,96(sp)
    800015ce:	eca6                	sd	s1,88(sp)
    800015d0:	e8ca                	sd	s2,80(sp)
    800015d2:	e4ce                	sd	s3,72(sp)
    800015d4:	e0d2                	sd	s4,64(sp)
    800015d6:	fc56                	sd	s5,56(sp)
    800015d8:	f85a                	sd	s6,48(sp)
    800015da:	f45e                	sd	s7,40(sp)
    800015dc:	f062                	sd	s8,32(sp)
    800015de:	ec66                	sd	s9,24(sp)
    800015e0:	e86a                	sd	s10,16(sp)
    800015e2:	e46e                	sd	s11,8(sp)
    800015e4:	1880                	addi	s0,sp,112
    800015e6:	8baa                	mv	s7,a0
    800015e8:	8dae                	mv	s11,a1
    800015ea:	8a32                	mv	s4,a2
    800015ec:	8b36                	mv	s6,a3
    800015ee:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    800015f0:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    800015f2:	5cfd                	li	s9,-1
    800015f4:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    800015f8:	6c05                	lui	s8,0x1
    800015fa:	a005                	j	8000161a <copyout+0x54>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    800015fc:	409a0533          	sub	a0,s4,s1
    80001600:	0009061b          	sext.w	a2,s2
    80001604:	85da                	mv	a1,s6
    80001606:	954e                	add	a0,a0,s3
    80001608:	f84ff0ef          	jal	80000d8c <memmove>
    len -= n;
    8000160c:	412a8ab3          	sub	s5,s5,s2
    src += n;
    80001610:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    80001612:	01848a33          	add	s4,s1,s8
  while (len > 0) {
    80001616:	040a8363          	beqz	s5,8000165c <copyout+0x96>
    va0 = PGROUNDDOWN(dstva);
    8000161a:	01aa74b3          	and	s1,s4,s10
    if (va0 >= MAXVA)
    8000161e:	049ce363          	bltu	s9,s1,80001664 <copyout+0x9e>
    pa0 = walkaddr(pagetable, va0);
    80001622:	85a6                	mv	a1,s1
    80001624:	855e                	mv	a0,s7
    80001626:	a37ff0ef          	jal	8000105c <walkaddr>
    8000162a:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    8000162c:	e909                	bnez	a0,8000163e <copyout+0x78>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    8000162e:	4681                	li	a3,0
    80001630:	8626                	mv	a2,s1
    80001632:	85ee                	mv	a1,s11
    80001634:	855e                	mv	a0,s7
    80001636:	f15ff0ef          	jal	8000154a <vmfault>
    8000163a:	89aa                	mv	s3,a0
    8000163c:	c521                	beqz	a0,80001684 <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    8000163e:	4601                	li	a2,0
    80001640:	85a6                	mv	a1,s1
    80001642:	855e                	mv	a0,s7
    80001644:	97fff0ef          	jal	80000fc2 <walk>
    if ((*pte & PTE_W) == 0)
    80001648:	611c                	ld	a5,0(a0)
    8000164a:	8b91                	andi	a5,a5,4
    8000164c:	cf95                	beqz	a5,80001688 <copyout+0xc2>
    n = PGSIZE - (dstva - va0);
    8000164e:	41448933          	sub	s2,s1,s4
    80001652:	9962                	add	s2,s2,s8
    if (n > len)
    80001654:	fb2af4e3          	bgeu	s5,s2,800015fc <copyout+0x36>
    80001658:	8956                	mv	s2,s5
    8000165a:	b74d                	j	800015fc <copyout+0x36>
  return 0;
    8000165c:	4501                	li	a0,0
    8000165e:	a021                	j	80001666 <copyout+0xa0>
    80001660:	4501                	li	a0,0
}
    80001662:	8082                	ret
      return -1;
    80001664:	557d                	li	a0,-1
}
    80001666:	70a6                	ld	ra,104(sp)
    80001668:	7406                	ld	s0,96(sp)
    8000166a:	64e6                	ld	s1,88(sp)
    8000166c:	6946                	ld	s2,80(sp)
    8000166e:	69a6                	ld	s3,72(sp)
    80001670:	6a06                	ld	s4,64(sp)
    80001672:	7ae2                	ld	s5,56(sp)
    80001674:	7b42                	ld	s6,48(sp)
    80001676:	7ba2                	ld	s7,40(sp)
    80001678:	7c02                	ld	s8,32(sp)
    8000167a:	6ce2                	ld	s9,24(sp)
    8000167c:	6d42                	ld	s10,16(sp)
    8000167e:	6da2                	ld	s11,8(sp)
    80001680:	6165                	addi	sp,sp,112
    80001682:	8082                	ret
        return -1;
    80001684:	557d                	li	a0,-1
    80001686:	b7c5                	j	80001666 <copyout+0xa0>
      return -1;
    80001688:	557d                	li	a0,-1
    8000168a:	bff1                	j	80001666 <copyout+0xa0>

000000008000168c <copyin>:
  while (len > 0) {
    8000168c:	cf41                	beqz	a4,80001724 <copyin+0x98>
{
    8000168e:	711d                	addi	sp,sp,-96
    80001690:	ec86                	sd	ra,88(sp)
    80001692:	e8a2                	sd	s0,80(sp)
    80001694:	e4a6                	sd	s1,72(sp)
    80001696:	e0ca                	sd	s2,64(sp)
    80001698:	fc4e                	sd	s3,56(sp)
    8000169a:	f852                	sd	s4,48(sp)
    8000169c:	f456                	sd	s5,40(sp)
    8000169e:	f05a                	sd	s6,32(sp)
    800016a0:	ec5e                	sd	s7,24(sp)
    800016a2:	e862                	sd	s8,16(sp)
    800016a4:	e466                	sd	s9,8(sp)
    800016a6:	e06a                	sd	s10,0(sp)
    800016a8:	1080                	addi	s0,sp,96
    800016aa:	8baa                	mv	s7,a0
    800016ac:	8cae                	mv	s9,a1
    800016ae:	8ab2                	mv	s5,a2
    800016b0:	8936                	mv	s2,a3
    800016b2:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    800016b4:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016b6:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    800016b8:	6b05                	lui	s6,0x1
    800016ba:	a035                	j	800016e6 <copyin+0x5a>
    800016bc:	412984b3          	sub	s1,s3,s2
    800016c0:	94da                	add	s1,s1,s6
    if (n > len)
    800016c2:	009a7363          	bgeu	s4,s1,800016c8 <copyin+0x3c>
    800016c6:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800016c8:	413905b3          	sub	a1,s2,s3
    800016cc:	0004861b          	sext.w	a2,s1
    800016d0:	95aa                	add	a1,a1,a0
    800016d2:	8556                	mv	a0,s5
    800016d4:	eb8ff0ef          	jal	80000d8c <memmove>
    len -= n;
    800016d8:	409a0a33          	sub	s4,s4,s1
    dst += n;
    800016dc:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    800016de:	01698933          	add	s2,s3,s6
  while (len > 0) {
    800016e2:	020a0263          	beqz	s4,80001706 <copyin+0x7a>
    va0 = PGROUNDDOWN(srcva);
    800016e6:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    800016ea:	85ce                	mv	a1,s3
    800016ec:	855e                	mv	a0,s7
    800016ee:	96fff0ef          	jal	8000105c <walkaddr>
    if (pa0 == 0) {
    800016f2:	f569                	bnez	a0,800016bc <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016f4:	86ea                	mv	a3,s10
    800016f6:	864e                	mv	a2,s3
    800016f8:	85e6                	mv	a1,s9
    800016fa:	855e                	mv	a0,s7
    800016fc:	e4fff0ef          	jal	8000154a <vmfault>
    80001700:	fd55                	bnez	a0,800016bc <copyin+0x30>
        return -1;
    80001702:	557d                	li	a0,-1
    80001704:	a011                	j	80001708 <copyin+0x7c>
  return 0;
    80001706:	4501                	li	a0,0
}
    80001708:	60e6                	ld	ra,88(sp)
    8000170a:	6446                	ld	s0,80(sp)
    8000170c:	64a6                	ld	s1,72(sp)
    8000170e:	6906                	ld	s2,64(sp)
    80001710:	79e2                	ld	s3,56(sp)
    80001712:	7a42                	ld	s4,48(sp)
    80001714:	7aa2                	ld	s5,40(sp)
    80001716:	7b02                	ld	s6,32(sp)
    80001718:	6be2                	ld	s7,24(sp)
    8000171a:	6c42                	ld	s8,16(sp)
    8000171c:	6ca2                	ld	s9,8(sp)
    8000171e:	6d02                	ld	s10,0(sp)
    80001720:	6125                	addi	sp,sp,96
    80001722:	8082                	ret
  return 0;
    80001724:	4501                	li	a0,0
}
    80001726:	8082                	ret

0000000080001728 <copyinstr>:
  while (got_null == 0 && max > 0) {
    80001728:	c769                	beqz	a4,800017f2 <copyinstr+0xca>
{
    8000172a:	711d                	addi	sp,sp,-96
    8000172c:	ec86                	sd	ra,88(sp)
    8000172e:	e8a2                	sd	s0,80(sp)
    80001730:	e4a6                	sd	s1,72(sp)
    80001732:	e0ca                	sd	s2,64(sp)
    80001734:	fc4e                	sd	s3,56(sp)
    80001736:	f852                	sd	s4,48(sp)
    80001738:	f456                	sd	s5,40(sp)
    8000173a:	f05a                	sd	s6,32(sp)
    8000173c:	ec5e                	sd	s7,24(sp)
    8000173e:	e862                	sd	s8,16(sp)
    80001740:	e466                	sd	s9,8(sp)
    80001742:	1080                	addi	s0,sp,96
    80001744:	8b2a                	mv	s6,a0
    80001746:	8c2e                	mv	s8,a1
    80001748:	89b2                	mv	s3,a2
    8000174a:	84b6                	mv	s1,a3
    8000174c:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    8000174e:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001750:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    80001752:	6a85                	lui	s5,0x1
    80001754:	a881                	j	800017a4 <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001756:	86e6                	mv	a3,s9
    80001758:	864a                	mv	a2,s2
    8000175a:	85e2                	mv	a1,s8
    8000175c:	855a                	mv	a0,s6
    8000175e:	dedff0ef          	jal	8000154a <vmfault>
    80001762:	e921                	bnez	a0,800017b2 <copyinstr+0x8a>
        return -1;
    80001764:	557d                	li	a0,-1
    80001766:	a801                	j	80001776 <copyinstr+0x4e>
        *dst = '\0';
    80001768:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffdb8c8>
        got_null = 1;
    8000176c:	4785                	li	a5,1
  if (got_null) {
    8000176e:	0017c793          	xori	a5,a5,1
    80001772:	40f0053b          	negw	a0,a5
}
    80001776:	60e6                	ld	ra,88(sp)
    80001778:	6446                	ld	s0,80(sp)
    8000177a:	64a6                	ld	s1,72(sp)
    8000177c:	6906                	ld	s2,64(sp)
    8000177e:	79e2                	ld	s3,56(sp)
    80001780:	7a42                	ld	s4,48(sp)
    80001782:	7aa2                	ld	s5,40(sp)
    80001784:	7b02                	ld	s6,32(sp)
    80001786:	6be2                	ld	s7,24(sp)
    80001788:	6c42                	ld	s8,16(sp)
    8000178a:	6ca2                	ld	s9,8(sp)
    8000178c:	6125                	addi	sp,sp,96
    8000178e:	8082                	ret
    80001790:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    80001794:	974e                	add	a4,a4,s3
      --max;
    80001796:	40b70a33          	sub	s4,a4,a1
    srcva = va0 + PGSIZE;
    8000179a:	015904b3          	add	s1,s2,s5
  while (got_null == 0 && max > 0) {
    8000179e:	04e58463          	beq	a1,a4,800017e6 <copyinstr+0xbe>
{
    800017a2:	89be                	mv	s3,a5
    va0 = PGROUNDDOWN(srcva);
    800017a4:	0174f933          	and	s2,s1,s7
    pa0 = walkaddr(pagetable, va0);
    800017a8:	85ca                	mv	a1,s2
    800017aa:	855a                	mv	a0,s6
    800017ac:	8b1ff0ef          	jal	8000105c <walkaddr>
    if (pa0 == 0) {
    800017b0:	d15d                	beqz	a0,80001756 <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    800017b2:	40990633          	sub	a2,s2,s1
    800017b6:	9656                	add	a2,a2,s5
    if (n > max)
    800017b8:	00ca7363          	bgeu	s4,a2,800017be <copyinstr+0x96>
    800017bc:	8652                	mv	a2,s4
    while (n > 0) {
    800017be:	c615                	beqz	a2,800017ea <copyinstr+0xc2>
    char *p = (char *)(pa0 + (srcva - va0));
    800017c0:	412484b3          	sub	s1,s1,s2
    800017c4:	94aa                	add	s1,s1,a0
    800017c6:	87ce                	mv	a5,s3
      if (*p == '\0') {
    800017c8:	413484b3          	sub	s1,s1,s3
    while (n > 0) {
    800017cc:	964e                	add	a2,a2,s3
    800017ce:	85be                	mv	a1,a5
      if (*p == '\0') {
    800017d0:	00f48733          	add	a4,s1,a5
    800017d4:	00074683          	lbu	a3,0(a4)
    800017d8:	dac1                	beqz	a3,80001768 <copyinstr+0x40>
        *dst = *p;
    800017da:	00d78023          	sb	a3,0(a5)
      dst++;
    800017de:	0785                	addi	a5,a5,1
    while (n > 0) {
    800017e0:	fec797e3          	bne	a5,a2,800017ce <copyinstr+0xa6>
    800017e4:	b775                	j	80001790 <copyinstr+0x68>
    800017e6:	4781                	li	a5,0
    800017e8:	b759                	j	8000176e <copyinstr+0x46>
    srcva = va0 + PGSIZE;
    800017ea:	6485                	lui	s1,0x1
    800017ec:	94ca                	add	s1,s1,s2
    800017ee:	87ce                	mv	a5,s3
    800017f0:	bf4d                	j	800017a2 <copyinstr+0x7a>
  int got_null = 0;
    800017f2:	4781                	li	a5,0
  if (got_null) {
    800017f4:	0017c793          	xori	a5,a5,1
    800017f8:	40f0053b          	negw	a0,a5
}
    800017fc:	8082                	ret

00000000800017fe <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800017fe:	715d                	addi	sp,sp,-80
    80001800:	e486                	sd	ra,72(sp)
    80001802:	e0a2                	sd	s0,64(sp)
    80001804:	fc26                	sd	s1,56(sp)
    80001806:	f84a                	sd	s2,48(sp)
    80001808:	f44e                	sd	s3,40(sp)
    8000180a:	f052                	sd	s4,32(sp)
    8000180c:	ec56                	sd	s5,24(sp)
    8000180e:	e85a                	sd	s6,16(sp)
    80001810:	e45e                	sd	s7,8(sp)
    80001812:	e062                	sd	s8,0(sp)
    80001814:	0880                	addi	s0,sp,80
    80001816:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80001818:	00011497          	auipc	s1,0x11
    8000181c:	14048493          	addi	s1,s1,320 # 80012958 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80001820:	8c26                	mv	s8,s1
    80001822:	000a57b7          	lui	a5,0xa5
    80001826:	fa578793          	addi	a5,a5,-91 # a4fa5 <_entry-0x7ff5b05b>
    8000182a:	07b2                	slli	a5,a5,0xc
    8000182c:	fa578793          	addi	a5,a5,-91
    80001830:	4fa50937          	lui	s2,0x4fa50
    80001834:	a4f90913          	addi	s2,s2,-1457 # 4fa4fa4f <_entry-0x305b05b1>
    80001838:	1902                	slli	s2,s2,0x20
    8000183a:	993e                	add	s2,s2,a5
    8000183c:	040009b7          	lui	s3,0x4000
    80001840:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001842:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001844:	4b99                	li	s7,6
    80001846:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    80001848:	00017a97          	auipc	s5,0x17
    8000184c:	b10a8a93          	addi	s5,s5,-1264 # 80018358 <tickslock>
    char *pa = kalloc();
    80001850:	afeff0ef          	jal	80000b4e <kalloc>
    80001854:	862a                	mv	a2,a0
    if (pa == 0)
    80001856:	c121                	beqz	a0,80001896 <proc_mapstacks+0x98>
    uint64 va = KSTACK((int)(p - proc));
    80001858:	418485b3          	sub	a1,s1,s8
    8000185c:	858d                	srai	a1,a1,0x3
    8000185e:	032585b3          	mul	a1,a1,s2
    80001862:	05b6                	slli	a1,a1,0xd
    80001864:	6789                	lui	a5,0x2
    80001866:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001868:	875e                	mv	a4,s7
    8000186a:	86da                	mv	a3,s6
    8000186c:	40b985b3          	sub	a1,s3,a1
    80001870:	8552                	mv	a0,s4
    80001872:	8dbff0ef          	jal	8000114c <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001876:	16848493          	addi	s1,s1,360
    8000187a:	fd549be3          	bne	s1,s5,80001850 <proc_mapstacks+0x52>
  }
}
    8000187e:	60a6                	ld	ra,72(sp)
    80001880:	6406                	ld	s0,64(sp)
    80001882:	74e2                	ld	s1,56(sp)
    80001884:	7942                	ld	s2,48(sp)
    80001886:	79a2                	ld	s3,40(sp)
    80001888:	7a02                	ld	s4,32(sp)
    8000188a:	6ae2                	ld	s5,24(sp)
    8000188c:	6b42                	ld	s6,16(sp)
    8000188e:	6ba2                	ld	s7,8(sp)
    80001890:	6c02                	ld	s8,0(sp)
    80001892:	6161                	addi	sp,sp,80
    80001894:	8082                	ret
      panic("kalloc");
    80001896:	00006517          	auipc	a0,0x6
    8000189a:	8c250513          	addi	a0,a0,-1854 # 80007158 <etext+0x158>
    8000189e:	f97fe0ef          	jal	80000834 <panic>

00000000800018a2 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    800018a2:	7139                	addi	sp,sp,-64
    800018a4:	fc06                	sd	ra,56(sp)
    800018a6:	f822                	sd	s0,48(sp)
    800018a8:	f426                	sd	s1,40(sp)
    800018aa:	f04a                	sd	s2,32(sp)
    800018ac:	ec4e                	sd	s3,24(sp)
    800018ae:	e852                	sd	s4,16(sp)
    800018b0:	e456                	sd	s5,8(sp)
    800018b2:	e05a                	sd	s6,0(sp)
    800018b4:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    800018b6:	00006597          	auipc	a1,0x6
    800018ba:	8aa58593          	addi	a1,a1,-1878 # 80007160 <etext+0x160>
    800018be:	00011517          	auipc	a0,0x11
    800018c2:	c6a50513          	addi	a0,a0,-918 # 80012528 <pid_lock>
    800018c6:	b26ff0ef          	jal	80000bec <initlock>
  initlock(&wait_lock, "wait_lock");
    800018ca:	00006597          	auipc	a1,0x6
    800018ce:	89e58593          	addi	a1,a1,-1890 # 80007168 <etext+0x168>
    800018d2:	00011517          	auipc	a0,0x11
    800018d6:	c6e50513          	addi	a0,a0,-914 # 80012540 <wait_lock>
    800018da:	b12ff0ef          	jal	80000bec <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    800018de:	00011497          	auipc	s1,0x11
    800018e2:	07a48493          	addi	s1,s1,122 # 80012958 <proc>
    initlock(&p->lock, "proc");
    800018e6:	00006b17          	auipc	s6,0x6
    800018ea:	892b0b13          	addi	s6,s6,-1902 # 80007178 <etext+0x178>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    800018ee:	8aa6                	mv	s5,s1
    800018f0:	000a57b7          	lui	a5,0xa5
    800018f4:	fa578793          	addi	a5,a5,-91 # a4fa5 <_entry-0x7ff5b05b>
    800018f8:	07b2                	slli	a5,a5,0xc
    800018fa:	fa578793          	addi	a5,a5,-91
    800018fe:	4fa50937          	lui	s2,0x4fa50
    80001902:	a4f90913          	addi	s2,s2,-1457 # 4fa4fa4f <_entry-0x305b05b1>
    80001906:	1902                	slli	s2,s2,0x20
    80001908:	993e                	add	s2,s2,a5
    8000190a:	040009b7          	lui	s3,0x4000
    8000190e:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001910:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    80001912:	00017a17          	auipc	s4,0x17
    80001916:	a46a0a13          	addi	s4,s4,-1466 # 80018358 <tickslock>
    initlock(&p->lock, "proc");
    8000191a:	85da                	mv	a1,s6
    8000191c:	8526                	mv	a0,s1
    8000191e:	aceff0ef          	jal	80000bec <initlock>
    p->state = UNUSED;
    80001922:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    80001926:	415487b3          	sub	a5,s1,s5
    8000192a:	878d                	srai	a5,a5,0x3
    8000192c:	032787b3          	mul	a5,a5,s2
    80001930:	07b6                	slli	a5,a5,0xd
    80001932:	6709                	lui	a4,0x2
    80001934:	9fb9                	addw	a5,a5,a4
    80001936:	40f987b3          	sub	a5,s3,a5
    8000193a:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    8000193c:	16848493          	addi	s1,s1,360
    80001940:	fd449de3          	bne	s1,s4,8000191a <procinit+0x78>
  }
}
    80001944:	70e2                	ld	ra,56(sp)
    80001946:	7442                	ld	s0,48(sp)
    80001948:	74a2                	ld	s1,40(sp)
    8000194a:	7902                	ld	s2,32(sp)
    8000194c:	69e2                	ld	s3,24(sp)
    8000194e:	6a42                	ld	s4,16(sp)
    80001950:	6aa2                	ld	s5,8(sp)
    80001952:	6b02                	ld	s6,0(sp)
    80001954:	6121                	addi	sp,sp,64
    80001956:	8082                	ret

0000000080001958 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001958:	1141                	addi	sp,sp,-16
    8000195a:	e406                	sd	ra,8(sp)
    8000195c:	e022                	sd	s0,0(sp)
    8000195e:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    80001960:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001962:	2501                	sext.w	a0,a0
    80001964:	60a2                	ld	ra,8(sp)
    80001966:	6402                	ld	s0,0(sp)
    80001968:	0141                	addi	sp,sp,16
    8000196a:	8082                	ret

000000008000196c <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    8000196c:	1141                	addi	sp,sp,-16
    8000196e:	e406                	sd	ra,8(sp)
    80001970:	e022                	sd	s0,0(sp)
    80001972:	0800                	addi	s0,sp,16
    80001974:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001976:	2781                	sext.w	a5,a5
    80001978:	079e                	slli	a5,a5,0x7
  return c;
}
    8000197a:	00011517          	auipc	a0,0x11
    8000197e:	bde50513          	addi	a0,a0,-1058 # 80012558 <cpus>
    80001982:	953e                	add	a0,a0,a5
    80001984:	60a2                	ld	ra,8(sp)
    80001986:	6402                	ld	s0,0(sp)
    80001988:	0141                	addi	sp,sp,16
    8000198a:	8082                	ret

000000008000198c <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    8000198c:	1101                	addi	sp,sp,-32
    8000198e:	ec06                	sd	ra,24(sp)
    80001990:	e822                	sd	s0,16(sp)
    80001992:	e426                	sd	s1,8(sp)
    80001994:	1000                	addi	s0,sp,32
  push_off();
    80001996:	a9cff0ef          	jal	80000c32 <push_off>
    8000199a:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    8000199c:	2781                	sext.w	a5,a5
    8000199e:	079e                	slli	a5,a5,0x7
    800019a0:	00011717          	auipc	a4,0x11
    800019a4:	b8870713          	addi	a4,a4,-1144 # 80012528 <pid_lock>
    800019a8:	97ba                	add	a5,a5,a4
    800019aa:	7b9c                	ld	a5,48(a5)
    800019ac:	84be                	mv	s1,a5
  pop_off();
    800019ae:	afeff0ef          	jal	80000cac <pop_off>
  return p;
}
    800019b2:	8526                	mv	a0,s1
    800019b4:	60e2                	ld	ra,24(sp)
    800019b6:	6442                	ld	s0,16(sp)
    800019b8:	64a2                	ld	s1,8(sp)
    800019ba:	6105                	addi	sp,sp,32
    800019bc:	8082                	ret

00000000800019be <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    800019be:	7179                	addi	sp,sp,-48
    800019c0:	f406                	sd	ra,40(sp)
    800019c2:	f022                	sd	s0,32(sp)
    800019c4:	ec26                	sd	s1,24(sp)
    800019c6:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    800019c8:	fc5ff0ef          	jal	8000198c <myproc>
    800019cc:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    800019ce:	b26ff0ef          	jal	80000cf4 <release>

  if (first) {
    800019d2:	00009797          	auipc	a5,0x9
    800019d6:	9fe7a783          	lw	a5,-1538(a5) # 8000a3d0 <first.1>
    800019da:	cf85                	beqz	a5,80001a12 <forkret+0x54>
    first = 0;
    800019dc:	00009797          	auipc	a5,0x9
    800019e0:	9e07aa23          	sw	zero,-1548(a5) # 8000a3d0 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    800019e4:	4505                	li	a0,1
    800019e6:	5c7010ef          	jal	800037ac <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    800019ea:	00005797          	auipc	a5,0x5
    800019ee:	79678793          	addi	a5,a5,1942 # 80007180 <etext+0x180>
    800019f2:	fcf43823          	sd	a5,-48(s0)
    800019f6:	fc043c23          	sd	zero,-40(s0)
    800019fa:	fd040593          	addi	a1,s0,-48
    800019fe:	853e                	mv	a0,a5
    80001a00:	060030ef          	jal	80004a60 <kexec>
    80001a04:	6cbc                	ld	a5,88(s1)
    80001a06:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80001a08:	6cbc                	ld	a5,88(s1)
    80001a0a:	7bb8                	ld	a4,112(a5)
    80001a0c:	57fd                	li	a5,-1
    80001a0e:	02f70d63          	beq	a4,a5,80001a48 <forkret+0x8a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001a12:	41b000ef          	jal	8000262c <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001a16:	68a8                	ld	a0,80(s1)
    80001a18:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001a1a:	04000737          	lui	a4,0x4000
    80001a1e:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001a20:	0732                	slli	a4,a4,0xc
    80001a22:	00004797          	auipc	a5,0x4
    80001a26:	67a78793          	addi	a5,a5,1658 # 8000609c <userret>
    80001a2a:	00004697          	auipc	a3,0x4
    80001a2e:	5d668693          	addi	a3,a3,1494 # 80006000 <_trampoline>
    80001a32:	8f95                	sub	a5,a5,a3
    80001a34:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001a36:	577d                	li	a4,-1
    80001a38:	177e                	slli	a4,a4,0x3f
    80001a3a:	8d59                	or	a0,a0,a4
    80001a3c:	9782                	jalr	a5
}
    80001a3e:	70a2                	ld	ra,40(sp)
    80001a40:	7402                	ld	s0,32(sp)
    80001a42:	64e2                	ld	s1,24(sp)
    80001a44:	6145                	addi	sp,sp,48
    80001a46:	8082                	ret
      panic("exec");
    80001a48:	00005517          	auipc	a0,0x5
    80001a4c:	74050513          	addi	a0,a0,1856 # 80007188 <etext+0x188>
    80001a50:	de5fe0ef          	jal	80000834 <panic>

0000000080001a54 <allocpid>:
{
    80001a54:	1101                	addi	sp,sp,-32
    80001a56:	ec06                	sd	ra,24(sp)
    80001a58:	e822                	sd	s0,16(sp)
    80001a5a:	e426                	sd	s1,8(sp)
    80001a5c:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001a5e:	00011517          	auipc	a0,0x11
    80001a62:	aca50513          	addi	a0,a0,-1334 # 80012528 <pid_lock>
    80001a66:	a06ff0ef          	jal	80000c6c <acquire>
  pid = nextpid;
    80001a6a:	00009797          	auipc	a5,0x9
    80001a6e:	96a78793          	addi	a5,a5,-1686 # 8000a3d4 <nextpid>
    80001a72:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001a74:	0014871b          	addiw	a4,s1,1
    80001a78:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001a7a:	00011517          	auipc	a0,0x11
    80001a7e:	aae50513          	addi	a0,a0,-1362 # 80012528 <pid_lock>
    80001a82:	a72ff0ef          	jal	80000cf4 <release>
}
    80001a86:	8526                	mv	a0,s1
    80001a88:	60e2                	ld	ra,24(sp)
    80001a8a:	6442                	ld	s0,16(sp)
    80001a8c:	64a2                	ld	s1,8(sp)
    80001a8e:	6105                	addi	sp,sp,32
    80001a90:	8082                	ret

0000000080001a92 <proc_pagetable>:
{
    80001a92:	1101                	addi	sp,sp,-32
    80001a94:	ec06                	sd	ra,24(sp)
    80001a96:	e822                	sd	s0,16(sp)
    80001a98:	e426                	sd	s1,8(sp)
    80001a9a:	e04a                	sd	s2,0(sp)
    80001a9c:	1000                	addi	s0,sp,32
    80001a9e:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001aa0:	f9eff0ef          	jal	8000123e <uvmcreate>
    80001aa4:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001aa6:	cd05                	beqz	a0,80001ade <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001aa8:	4729                	li	a4,10
    80001aaa:	00004697          	auipc	a3,0x4
    80001aae:	55668693          	addi	a3,a3,1366 # 80006000 <_trampoline>
    80001ab2:	6605                	lui	a2,0x1
    80001ab4:	040005b7          	lui	a1,0x4000
    80001ab8:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001aba:	05b2                	slli	a1,a1,0xc
    80001abc:	ddaff0ef          	jal	80001096 <mappages>
    80001ac0:	02054663          	bltz	a0,80001aec <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001ac4:	4719                	li	a4,6
    80001ac6:	05893683          	ld	a3,88(s2)
    80001aca:	6605                	lui	a2,0x1
    80001acc:	020005b7          	lui	a1,0x2000
    80001ad0:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001ad2:	05b6                	slli	a1,a1,0xd
    80001ad4:	8526                	mv	a0,s1
    80001ad6:	dc0ff0ef          	jal	80001096 <mappages>
    80001ada:	00054f63          	bltz	a0,80001af8 <proc_pagetable+0x66>
}
    80001ade:	8526                	mv	a0,s1
    80001ae0:	60e2                	ld	ra,24(sp)
    80001ae2:	6442                	ld	s0,16(sp)
    80001ae4:	64a2                	ld	s1,8(sp)
    80001ae6:	6902                	ld	s2,0(sp)
    80001ae8:	6105                	addi	sp,sp,32
    80001aea:	8082                	ret
    uvmfree(pagetable, 0);
    80001aec:	4581                	li	a1,0
    80001aee:	8526                	mv	a0,s1
    80001af0:	949ff0ef          	jal	80001438 <uvmfree>
    return 0;
    80001af4:	4481                	li	s1,0
    80001af6:	b7e5                	j	80001ade <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001af8:	4681                	li	a3,0
    80001afa:	4605                	li	a2,1
    80001afc:	040005b7          	lui	a1,0x4000
    80001b00:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b02:	05b2                	slli	a1,a1,0xc
    80001b04:	8526                	mv	a0,s1
    80001b06:	f5eff0ef          	jal	80001264 <uvmunmap>
    uvmfree(pagetable, 0);
    80001b0a:	4581                	li	a1,0
    80001b0c:	8526                	mv	a0,s1
    80001b0e:	92bff0ef          	jal	80001438 <uvmfree>
    return 0;
    80001b12:	4481                	li	s1,0
    80001b14:	b7e9                	j	80001ade <proc_pagetable+0x4c>

0000000080001b16 <proc_freepagetable>:
{
    80001b16:	1101                	addi	sp,sp,-32
    80001b18:	ec06                	sd	ra,24(sp)
    80001b1a:	e822                	sd	s0,16(sp)
    80001b1c:	e426                	sd	s1,8(sp)
    80001b1e:	e04a                	sd	s2,0(sp)
    80001b20:	1000                	addi	s0,sp,32
    80001b22:	84aa                	mv	s1,a0
    80001b24:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b26:	4681                	li	a3,0
    80001b28:	4605                	li	a2,1
    80001b2a:	040005b7          	lui	a1,0x4000
    80001b2e:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b30:	05b2                	slli	a1,a1,0xc
    80001b32:	f32ff0ef          	jal	80001264 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001b36:	4681                	li	a3,0
    80001b38:	4605                	li	a2,1
    80001b3a:	020005b7          	lui	a1,0x2000
    80001b3e:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b40:	05b6                	slli	a1,a1,0xd
    80001b42:	8526                	mv	a0,s1
    80001b44:	f20ff0ef          	jal	80001264 <uvmunmap>
  uvmfree(pagetable, sz);
    80001b48:	85ca                	mv	a1,s2
    80001b4a:	8526                	mv	a0,s1
    80001b4c:	8edff0ef          	jal	80001438 <uvmfree>
}
    80001b50:	60e2                	ld	ra,24(sp)
    80001b52:	6442                	ld	s0,16(sp)
    80001b54:	64a2                	ld	s1,8(sp)
    80001b56:	6902                	ld	s2,0(sp)
    80001b58:	6105                	addi	sp,sp,32
    80001b5a:	8082                	ret

0000000080001b5c <freeproc>:
{
    80001b5c:	1101                	addi	sp,sp,-32
    80001b5e:	ec06                	sd	ra,24(sp)
    80001b60:	e822                	sd	s0,16(sp)
    80001b62:	e426                	sd	s1,8(sp)
    80001b64:	1000                	addi	s0,sp,32
    80001b66:	84aa                	mv	s1,a0
  if (p->trapframe)
    80001b68:	6d28                	ld	a0,88(a0)
    80001b6a:	c119                	beqz	a0,80001b70 <freeproc+0x14>
    kfree((void *)p->trapframe);
    80001b6c:	efbfe0ef          	jal	80000a66 <kfree>
  p->trapframe = 0;
    80001b70:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001b74:	68a8                	ld	a0,80(s1)
    80001b76:	c501                	beqz	a0,80001b7e <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001b78:	64ac                	ld	a1,72(s1)
    80001b7a:	f9dff0ef          	jal	80001b16 <proc_freepagetable>
  p->pagetable = 0;
    80001b7e:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001b82:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001b86:	0204a823          	sw	zero,48(s1)
  p->dispatches = 0;
    80001b8a:	0204aa23          	sw	zero,52(s1)
  p->name[0] = 0;
    80001b8e:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001b92:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001b96:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001b9a:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001b9e:	0004ac23          	sw	zero,24(s1)
}
    80001ba2:	60e2                	ld	ra,24(sp)
    80001ba4:	6442                	ld	s0,16(sp)
    80001ba6:	64a2                	ld	s1,8(sp)
    80001ba8:	6105                	addi	sp,sp,32
    80001baa:	8082                	ret

0000000080001bac <allocproc>:
{
    80001bac:	1101                	addi	sp,sp,-32
    80001bae:	ec06                	sd	ra,24(sp)
    80001bb0:	e822                	sd	s0,16(sp)
    80001bb2:	e426                	sd	s1,8(sp)
    80001bb4:	e04a                	sd	s2,0(sp)
    80001bb6:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001bb8:	00011497          	auipc	s1,0x11
    80001bbc:	da048493          	addi	s1,s1,-608 # 80012958 <proc>
    80001bc0:	00016917          	auipc	s2,0x16
    80001bc4:	79890913          	addi	s2,s2,1944 # 80018358 <tickslock>
    acquire(&p->lock);
    80001bc8:	8526                	mv	a0,s1
    80001bca:	8a2ff0ef          	jal	80000c6c <acquire>
    if (p->state == UNUSED) {
    80001bce:	4c9c                	lw	a5,24(s1)
    80001bd0:	cb91                	beqz	a5,80001be4 <allocproc+0x38>
      release(&p->lock);
    80001bd2:	8526                	mv	a0,s1
    80001bd4:	920ff0ef          	jal	80000cf4 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001bd8:	16848493          	addi	s1,s1,360
    80001bdc:	ff2496e3          	bne	s1,s2,80001bc8 <allocproc+0x1c>
  return 0;
    80001be0:	4481                	li	s1,0
    80001be2:	a099                	j	80001c28 <allocproc+0x7c>
  p->pid = allocpid();
    80001be4:	e71ff0ef          	jal	80001a54 <allocpid>
    80001be8:	d888                	sw	a0,48(s1)
  p->dispatches = 0;
    80001bea:	0204aa23          	sw	zero,52(s1)
  p->state = USED;
    80001bee:	4785                	li	a5,1
    80001bf0:	cc9c                	sw	a5,24(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001bf2:	f5dfe0ef          	jal	80000b4e <kalloc>
    80001bf6:	892a                	mv	s2,a0
    80001bf8:	eca8                	sd	a0,88(s1)
    80001bfa:	cd15                	beqz	a0,80001c36 <allocproc+0x8a>
  p->pagetable = proc_pagetable(p);
    80001bfc:	8526                	mv	a0,s1
    80001bfe:	e95ff0ef          	jal	80001a92 <proc_pagetable>
    80001c02:	892a                	mv	s2,a0
    80001c04:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001c06:	c121                	beqz	a0,80001c46 <allocproc+0x9a>
  memset(&p->context, 0, sizeof(p->context));
    80001c08:	07000613          	li	a2,112
    80001c0c:	4581                	li	a1,0
    80001c0e:	06048513          	addi	a0,s1,96
    80001c12:	91aff0ef          	jal	80000d2c <memset>
  p->context.ra = (uint64)forkret;
    80001c16:	00000797          	auipc	a5,0x0
    80001c1a:	da878793          	addi	a5,a5,-600 # 800019be <forkret>
    80001c1e:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001c20:	60bc                	ld	a5,64(s1)
    80001c22:	6705                	lui	a4,0x1
    80001c24:	97ba                	add	a5,a5,a4
    80001c26:	f4bc                	sd	a5,104(s1)
}
    80001c28:	8526                	mv	a0,s1
    80001c2a:	60e2                	ld	ra,24(sp)
    80001c2c:	6442                	ld	s0,16(sp)
    80001c2e:	64a2                	ld	s1,8(sp)
    80001c30:	6902                	ld	s2,0(sp)
    80001c32:	6105                	addi	sp,sp,32
    80001c34:	8082                	ret
    freeproc(p);
    80001c36:	8526                	mv	a0,s1
    80001c38:	f25ff0ef          	jal	80001b5c <freeproc>
    release(&p->lock);
    80001c3c:	8526                	mv	a0,s1
    80001c3e:	8b6ff0ef          	jal	80000cf4 <release>
    return 0;
    80001c42:	84ca                	mv	s1,s2
    80001c44:	b7d5                	j	80001c28 <allocproc+0x7c>
    freeproc(p);
    80001c46:	8526                	mv	a0,s1
    80001c48:	f15ff0ef          	jal	80001b5c <freeproc>
    release(&p->lock);
    80001c4c:	8526                	mv	a0,s1
    80001c4e:	8a6ff0ef          	jal	80000cf4 <release>
    return 0;
    80001c52:	84ca                	mv	s1,s2
    80001c54:	bfd1                	j	80001c28 <allocproc+0x7c>

0000000080001c56 <userinit>:
{
    80001c56:	1101                	addi	sp,sp,-32
    80001c58:	ec06                	sd	ra,24(sp)
    80001c5a:	e822                	sd	s0,16(sp)
    80001c5c:	e426                	sd	s1,8(sp)
    80001c5e:	1000                	addi	s0,sp,32
  p = allocproc();
    80001c60:	f4dff0ef          	jal	80001bac <allocproc>
    80001c64:	84aa                	mv	s1,a0
  initproc = p;
    80001c66:	00008797          	auipc	a5,0x8
    80001c6a:	7aa7bd23          	sd	a0,1978(a5) # 8000a420 <initproc>
  p->cwd = namei("/");
    80001c6e:	00005517          	auipc	a0,0x5
    80001c72:	52250513          	addi	a0,a0,1314 # 80007190 <etext+0x190>
    80001c76:	094020ef          	jal	80003d0a <namei>
    80001c7a:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001c7e:	478d                	li	a5,3
    80001c80:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001c82:	8526                	mv	a0,s1
    80001c84:	870ff0ef          	jal	80000cf4 <release>
}
    80001c88:	60e2                	ld	ra,24(sp)
    80001c8a:	6442                	ld	s0,16(sp)
    80001c8c:	64a2                	ld	s1,8(sp)
    80001c8e:	6105                	addi	sp,sp,32
    80001c90:	8082                	ret

0000000080001c92 <growproc>:
{
    80001c92:	1101                	addi	sp,sp,-32
    80001c94:	ec06                	sd	ra,24(sp)
    80001c96:	e822                	sd	s0,16(sp)
    80001c98:	e426                	sd	s1,8(sp)
    80001c9a:	e04a                	sd	s2,0(sp)
    80001c9c:	1000                	addi	s0,sp,32
    80001c9e:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001ca0:	cedff0ef          	jal	8000198c <myproc>
    80001ca4:	892a                	mv	s2,a0
  sz = p->sz;
    80001ca6:	652c                	ld	a1,72(a0)
  if (n > 0) {
    80001ca8:	02905963          	blez	s1,80001cda <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001cac:	00b48633          	add	a2,s1,a1
    80001cb0:	020007b7          	lui	a5,0x2000
    80001cb4:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001cb6:	07b6                	slli	a5,a5,0xd
    80001cb8:	02c7ea63          	bltu	a5,a2,80001cec <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001cbc:	4691                	li	a3,4
    80001cbe:	6928                	ld	a0,80(a0)
    80001cc0:	e72ff0ef          	jal	80001332 <uvmalloc>
    80001cc4:	85aa                	mv	a1,a0
    80001cc6:	c50d                	beqz	a0,80001cf0 <growproc+0x5e>
  p->sz = sz;
    80001cc8:	04b93423          	sd	a1,72(s2)
  return 0;
    80001ccc:	4501                	li	a0,0
}
    80001cce:	60e2                	ld	ra,24(sp)
    80001cd0:	6442                	ld	s0,16(sp)
    80001cd2:	64a2                	ld	s1,8(sp)
    80001cd4:	6902                	ld	s2,0(sp)
    80001cd6:	6105                	addi	sp,sp,32
    80001cd8:	8082                	ret
  } else if (n < 0) {
    80001cda:	fe04d7e3          	bgez	s1,80001cc8 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001cde:	00b48633          	add	a2,s1,a1
    80001ce2:	6928                	ld	a0,80(a0)
    80001ce4:	e0aff0ef          	jal	800012ee <uvmdealloc>
    80001ce8:	85aa                	mv	a1,a0
    80001cea:	bff9                	j	80001cc8 <growproc+0x36>
      return -1;
    80001cec:	557d                	li	a0,-1
    80001cee:	b7c5                	j	80001cce <growproc+0x3c>
      return -1;
    80001cf0:	557d                	li	a0,-1
    80001cf2:	bff1                	j	80001cce <growproc+0x3c>

0000000080001cf4 <kfork>:
{
    80001cf4:	7139                	addi	sp,sp,-64
    80001cf6:	fc06                	sd	ra,56(sp)
    80001cf8:	f822                	sd	s0,48(sp)
    80001cfa:	f426                	sd	s1,40(sp)
    80001cfc:	e456                	sd	s5,8(sp)
    80001cfe:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001d00:	c8dff0ef          	jal	8000198c <myproc>
    80001d04:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001d06:	ea7ff0ef          	jal	80001bac <allocproc>
    80001d0a:	0e050a63          	beqz	a0,80001dfe <kfork+0x10a>
    80001d0e:	e852                	sd	s4,16(sp)
    80001d10:	8a2a                	mv	s4,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001d12:	048ab603          	ld	a2,72(s5)
    80001d16:	692c                	ld	a1,80(a0)
    80001d18:	050ab503          	ld	a0,80(s5)
    80001d1c:	f4eff0ef          	jal	8000146a <uvmcopy>
    80001d20:	04054863          	bltz	a0,80001d70 <kfork+0x7c>
    80001d24:	f04a                	sd	s2,32(sp)
    80001d26:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001d28:	048ab783          	ld	a5,72(s5)
    80001d2c:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001d30:	058ab683          	ld	a3,88(s5)
    80001d34:	87b6                	mv	a5,a3
    80001d36:	058a3703          	ld	a4,88(s4)
    80001d3a:	12068693          	addi	a3,a3,288
    80001d3e:	6388                	ld	a0,0(a5)
    80001d40:	678c                	ld	a1,8(a5)
    80001d42:	6b90                	ld	a2,16(a5)
    80001d44:	e308                	sd	a0,0(a4)
    80001d46:	e70c                	sd	a1,8(a4)
    80001d48:	eb10                	sd	a2,16(a4)
    80001d4a:	6f90                	ld	a2,24(a5)
    80001d4c:	ef10                	sd	a2,24(a4)
    80001d4e:	02078793          	addi	a5,a5,32
    80001d52:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001d56:	fed794e3          	bne	a5,a3,80001d3e <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001d5a:	058a3783          	ld	a5,88(s4)
    80001d5e:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001d62:	0d0a8493          	addi	s1,s5,208
    80001d66:	0d0a0913          	addi	s2,s4,208
    80001d6a:	150a8993          	addi	s3,s5,336
    80001d6e:	a831                	j	80001d8a <kfork+0x96>
    freeproc(np);
    80001d70:	8552                	mv	a0,s4
    80001d72:	debff0ef          	jal	80001b5c <freeproc>
    release(&np->lock);
    80001d76:	8552                	mv	a0,s4
    80001d78:	f7dfe0ef          	jal	80000cf4 <release>
    return -1;
    80001d7c:	54fd                	li	s1,-1
    80001d7e:	6a42                	ld	s4,16(sp)
    80001d80:	a885                	j	80001df0 <kfork+0xfc>
  for (i = 0; i < NOFILE; i++)
    80001d82:	04a1                	addi	s1,s1,8
    80001d84:	0921                	addi	s2,s2,8
    80001d86:	01348963          	beq	s1,s3,80001d98 <kfork+0xa4>
    if (p->ofile[i])
    80001d8a:	6088                	ld	a0,0(s1)
    80001d8c:	d97d                	beqz	a0,80001d82 <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001d8e:	5ce020ef          	jal	8000435c <filedup>
    80001d92:	00a93023          	sd	a0,0(s2)
    80001d96:	b7f5                	j	80001d82 <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001d98:	150ab503          	ld	a0,336(s5)
    80001d9c:	69e010ef          	jal	8000343a <idup>
    80001da0:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001da4:	4641                	li	a2,16
    80001da6:	158a8593          	addi	a1,s5,344
    80001daa:	158a0513          	addi	a0,s4,344
    80001dae:	8d2ff0ef          	jal	80000e80 <safestrcpy>
  pid = np->pid;
    80001db2:	030a2483          	lw	s1,48(s4)
  release(&np->lock);
    80001db6:	8552                	mv	a0,s4
    80001db8:	f3dfe0ef          	jal	80000cf4 <release>
  acquire(&wait_lock);
    80001dbc:	00010517          	auipc	a0,0x10
    80001dc0:	78450513          	addi	a0,a0,1924 # 80012540 <wait_lock>
    80001dc4:	ea9fe0ef          	jal	80000c6c <acquire>
  np->parent = p;
    80001dc8:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001dcc:	00010517          	auipc	a0,0x10
    80001dd0:	77450513          	addi	a0,a0,1908 # 80012540 <wait_lock>
    80001dd4:	f21fe0ef          	jal	80000cf4 <release>
  acquire(&np->lock);
    80001dd8:	8552                	mv	a0,s4
    80001dda:	e93fe0ef          	jal	80000c6c <acquire>
  np->state = RUNNABLE;
    80001dde:	478d                	li	a5,3
    80001de0:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001de4:	8552                	mv	a0,s4
    80001de6:	f0ffe0ef          	jal	80000cf4 <release>
  return pid;
    80001dea:	7902                	ld	s2,32(sp)
    80001dec:	69e2                	ld	s3,24(sp)
    80001dee:	6a42                	ld	s4,16(sp)
}
    80001df0:	8526                	mv	a0,s1
    80001df2:	70e2                	ld	ra,56(sp)
    80001df4:	7442                	ld	s0,48(sp)
    80001df6:	74a2                	ld	s1,40(sp)
    80001df8:	6aa2                	ld	s5,8(sp)
    80001dfa:	6121                	addi	sp,sp,64
    80001dfc:	8082                	ret
    return -1;
    80001dfe:	54fd                	li	s1,-1
    80001e00:	bfc5                	j	80001df0 <kfork+0xfc>

0000000080001e02 <scheduler>:
{
    80001e02:	711d                	addi	sp,sp,-96
    80001e04:	ec86                	sd	ra,88(sp)
    80001e06:	e8a2                	sd	s0,80(sp)
    80001e08:	e4a6                	sd	s1,72(sp)
    80001e0a:	e0ca                	sd	s2,64(sp)
    80001e0c:	fc4e                	sd	s3,56(sp)
    80001e0e:	f852                	sd	s4,48(sp)
    80001e10:	f456                	sd	s5,40(sp)
    80001e12:	f05a                	sd	s6,32(sp)
    80001e14:	ec5e                	sd	s7,24(sp)
    80001e16:	e862                	sd	s8,16(sp)
    80001e18:	e466                	sd	s9,8(sp)
    80001e1a:	1080                	addi	s0,sp,96
    80001e1c:	8792                	mv	a5,tp
  int id = r_tp();
    80001e1e:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001e20:	00779a93          	slli	s5,a5,0x7
    80001e24:	00010717          	auipc	a4,0x10
    80001e28:	70470713          	addi	a4,a4,1796 # 80012528 <pid_lock>
    80001e2c:	9756                	add	a4,a4,s5
    80001e2e:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001e32:	00010717          	auipc	a4,0x10
    80001e36:	72e70713          	addi	a4,a4,1838 # 80012560 <cpus+0x8>
    80001e3a:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001e3c:	4c11                	li	s8,4
        c->proc = p;
    80001e3e:	00010b17          	auipc	s6,0x10
    80001e42:	6eab0b13          	addi	s6,s6,1770 # 80012528 <pid_lock>
    80001e46:	079e                	slli	a5,a5,0x7
    80001e48:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001e4c:	4b85                	li	s7,1
    80001e4e:	a881                	j	80001e9e <scheduler+0x9c>
      release(&p->lock);
    80001e50:	8526                	mv	a0,s1
    80001e52:	ea3fe0ef          	jal	80000cf4 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001e56:	16848493          	addi	s1,s1,360
    80001e5a:	03248e63          	beq	s1,s2,80001e96 <scheduler+0x94>
      acquire(&p->lock);
    80001e5e:	8526                	mv	a0,s1
    80001e60:	e0dfe0ef          	jal	80000c6c <acquire>
      if (p->state == RUNNABLE) {
    80001e64:	4c9c                	lw	a5,24(s1)
    80001e66:	ff3795e3          	bne	a5,s3,80001e50 <scheduler+0x4e>
        p->dispatches++;
    80001e6a:	58dc                	lw	a5,52(s1)
    80001e6c:	2785                	addiw	a5,a5,1
    80001e6e:	d8dc                	sw	a5,52(s1)
        p->state = RUNNING;
    80001e70:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001e74:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001e78:	06048593          	addi	a1,s1,96
    80001e7c:	8556                	mv	a0,s5
    80001e7e:	704000ef          	jal	80002582 <swtch>
    80001e82:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001e84:	2781                	sext.w	a5,a5
    80001e86:	079e                	slli	a5,a5,0x7
    80001e88:	97da                	add	a5,a5,s6
    80001e8a:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    80001e8e:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001e92:	8cde                	mv	s9,s7
    80001e94:	bf75                	j	80001e50 <scheduler+0x4e>
    if (found == 0) {
    80001e96:	000c9463          	bnez	s9,80001e9e <scheduler+0x9c>
      asm volatile("wfi");
    80001e9a:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001e9e:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001ea2:	10017073          	csrci	sstatus,2
    int found = 0;
    80001ea6:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001ea8:	00011497          	auipc	s1,0x11
    80001eac:	ab048493          	addi	s1,s1,-1360 # 80012958 <proc>
      if (p->state == RUNNABLE) {
    80001eb0:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001eb2:	00016917          	auipc	s2,0x16
    80001eb6:	4a690913          	addi	s2,s2,1190 # 80018358 <tickslock>
    80001eba:	b755                	j	80001e5e <scheduler+0x5c>

0000000080001ebc <sched>:
{
    80001ebc:	7179                	addi	sp,sp,-48
    80001ebe:	f406                	sd	ra,40(sp)
    80001ec0:	f022                	sd	s0,32(sp)
    80001ec2:	ec26                	sd	s1,24(sp)
    80001ec4:	e84a                	sd	s2,16(sp)
    80001ec6:	e44e                	sd	s3,8(sp)
    80001ec8:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001eca:	ac3ff0ef          	jal	8000198c <myproc>
    80001ece:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001ed0:	d37fe0ef          	jal	80000c06 <holding>
    80001ed4:	c935                	beqz	a0,80001f48 <sched+0x8c>
  asm volatile("mv %0, tp" : "=r"(x));
    80001ed6:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001ed8:	2781                	sext.w	a5,a5
    80001eda:	079e                	slli	a5,a5,0x7
    80001edc:	00010717          	auipc	a4,0x10
    80001ee0:	64c70713          	addi	a4,a4,1612 # 80012528 <pid_lock>
    80001ee4:	97ba                	add	a5,a5,a4
    80001ee6:	0a87a703          	lw	a4,168(a5)
    80001eea:	4785                	li	a5,1
    80001eec:	06f71463          	bne	a4,a5,80001f54 <sched+0x98>
  if (p->state == RUNNING)
    80001ef0:	4c98                	lw	a4,24(s1)
    80001ef2:	4791                	li	a5,4
    80001ef4:	06f70663          	beq	a4,a5,80001f60 <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001ef8:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001efc:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001efe:	e7bd                	bnez	a5,80001f6c <sched+0xb0>
  asm volatile("mv %0, tp" : "=r"(x));
    80001f00:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001f02:	00010917          	auipc	s2,0x10
    80001f06:	62690913          	addi	s2,s2,1574 # 80012528 <pid_lock>
    80001f0a:	2781                	sext.w	a5,a5
    80001f0c:	079e                	slli	a5,a5,0x7
    80001f0e:	97ca                	add	a5,a5,s2
    80001f10:	0ac7a983          	lw	s3,172(a5)
    80001f14:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001f16:	2781                	sext.w	a5,a5
    80001f18:	079e                	slli	a5,a5,0x7
    80001f1a:	07a1                	addi	a5,a5,8
    80001f1c:	00010597          	auipc	a1,0x10
    80001f20:	63c58593          	addi	a1,a1,1596 # 80012558 <cpus>
    80001f24:	95be                	add	a1,a1,a5
    80001f26:	06048513          	addi	a0,s1,96
    80001f2a:	658000ef          	jal	80002582 <swtch>
    80001f2e:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001f30:	2781                	sext.w	a5,a5
    80001f32:	079e                	slli	a5,a5,0x7
    80001f34:	993e                	add	s2,s2,a5
    80001f36:	0b392623          	sw	s3,172(s2)
}
    80001f3a:	70a2                	ld	ra,40(sp)
    80001f3c:	7402                	ld	s0,32(sp)
    80001f3e:	64e2                	ld	s1,24(sp)
    80001f40:	6942                	ld	s2,16(sp)
    80001f42:	69a2                	ld	s3,8(sp)
    80001f44:	6145                	addi	sp,sp,48
    80001f46:	8082                	ret
    panic("sched p->lock");
    80001f48:	00005517          	auipc	a0,0x5
    80001f4c:	25050513          	addi	a0,a0,592 # 80007198 <etext+0x198>
    80001f50:	8e5fe0ef          	jal	80000834 <panic>
    panic("sched locks");
    80001f54:	00005517          	auipc	a0,0x5
    80001f58:	25450513          	addi	a0,a0,596 # 800071a8 <etext+0x1a8>
    80001f5c:	8d9fe0ef          	jal	80000834 <panic>
    panic("sched RUNNING");
    80001f60:	00005517          	auipc	a0,0x5
    80001f64:	25850513          	addi	a0,a0,600 # 800071b8 <etext+0x1b8>
    80001f68:	8cdfe0ef          	jal	80000834 <panic>
    panic("sched interruptible");
    80001f6c:	00005517          	auipc	a0,0x5
    80001f70:	25c50513          	addi	a0,a0,604 # 800071c8 <etext+0x1c8>
    80001f74:	8c1fe0ef          	jal	80000834 <panic>

0000000080001f78 <yield>:
{
    80001f78:	1101                	addi	sp,sp,-32
    80001f7a:	ec06                	sd	ra,24(sp)
    80001f7c:	e822                	sd	s0,16(sp)
    80001f7e:	e426                	sd	s1,8(sp)
    80001f80:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f82:	a0bff0ef          	jal	8000198c <myproc>
    80001f86:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001f88:	ce5fe0ef          	jal	80000c6c <acquire>
  p->state = RUNNABLE;
    80001f8c:	478d                	li	a5,3
    80001f8e:	cc9c                	sw	a5,24(s1)
  sched();
    80001f90:	f2dff0ef          	jal	80001ebc <sched>
  release(&p->lock);
    80001f94:	8526                	mv	a0,s1
    80001f96:	d5ffe0ef          	jal	80000cf4 <release>
}
    80001f9a:	60e2                	ld	ra,24(sp)
    80001f9c:	6442                	ld	s0,16(sp)
    80001f9e:	64a2                	ld	s1,8(sp)
    80001fa0:	6105                	addi	sp,sp,32
    80001fa2:	8082                	ret

0000000080001fa4 <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    80001fa4:	1101                	addi	sp,sp,-32
    80001fa6:	ec06                	sd	ra,24(sp)
    80001fa8:	e822                	sd	s0,16(sp)
    80001faa:	e426                	sd	s1,8(sp)
    80001fac:	e04a                	sd	s2,0(sp)
    80001fae:	1000                	addi	s0,sp,32
    80001fb0:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001fb2:	9dbff0ef          	jal	8000198c <myproc>
    80001fb6:	892a                	mv	s2,a0

  acquire(&p->lock);
    80001fb8:	cb5fe0ef          	jal	80000c6c <acquire>
  if (chan == 0)
    80001fbc:	cc81                	beqz	s1,80001fd4 <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    80001fbe:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    80001fc2:	854a                	mv	a0,s2
    80001fc4:	d31fe0ef          	jal	80000cf4 <release>
}
    80001fc8:	60e2                	ld	ra,24(sp)
    80001fca:	6442                	ld	s0,16(sp)
    80001fcc:	64a2                	ld	s1,8(sp)
    80001fce:	6902                	ld	s2,0(sp)
    80001fd0:	6105                	addi	sp,sp,32
    80001fd2:	8082                	ret
    panic("sleep_prepare: zero chan");
    80001fd4:	00005517          	auipc	a0,0x5
    80001fd8:	20c50513          	addi	a0,a0,524 # 800071e0 <etext+0x1e0>
    80001fdc:	859fe0ef          	jal	80000834 <panic>

0000000080001fe0 <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    80001fe0:	1101                	addi	sp,sp,-32
    80001fe2:	ec06                	sd	ra,24(sp)
    80001fe4:	e822                	sd	s0,16(sp)
    80001fe6:	e426                	sd	s1,8(sp)
    80001fe8:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001fea:	9a3ff0ef          	jal	8000198c <myproc>
    80001fee:	84aa                	mv	s1,a0

  acquire(&p->lock);
    80001ff0:	c7dfe0ef          	jal	80000c6c <acquire>
  if (p->chan != 0) {
    80001ff4:	709c                	ld	a5,32(s1)
    80001ff6:	c789                	beqz	a5,80002000 <sleep+0x20>
    p->state = SLEEPING;
    80001ff8:	4789                	li	a5,2
    80001ffa:	cc9c                	sw	a5,24(s1)
    sched();
    80001ffc:	ec1ff0ef          	jal	80001ebc <sched>
  }
  release(&p->lock);
    80002000:	8526                	mv	a0,s1
    80002002:	cf3fe0ef          	jal	80000cf4 <release>
}
    80002006:	60e2                	ld	ra,24(sp)
    80002008:	6442                	ld	s0,16(sp)
    8000200a:	64a2                	ld	s1,8(sp)
    8000200c:	6105                	addi	sp,sp,32
    8000200e:	8082                	ret

0000000080002010 <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80002010:	7139                	addi	sp,sp,-64
    80002012:	fc06                	sd	ra,56(sp)
    80002014:	f822                	sd	s0,48(sp)
    80002016:	f426                	sd	s1,40(sp)
    80002018:	f04a                	sd	s2,32(sp)
    8000201a:	ec4e                	sd	s3,24(sp)
    8000201c:	e852                	sd	s4,16(sp)
    8000201e:	e456                	sd	s5,8(sp)
    80002020:	0080                	addi	s0,sp,64
    80002022:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002024:	00011497          	auipc	s1,0x11
    80002028:	93448493          	addi	s1,s1,-1740 # 80012958 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    8000202c:	4a09                	li	s4,2
        p->state = RUNNABLE;
    8000202e:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80002030:	00016997          	auipc	s3,0x16
    80002034:	32898993          	addi	s3,s3,808 # 80018358 <tickslock>
    80002038:	a801                	j	80002048 <wakeup+0x38>
      }
    }
    release(&p->lock);
    8000203a:	8526                	mv	a0,s1
    8000203c:	cb9fe0ef          	jal	80000cf4 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002040:	16848493          	addi	s1,s1,360
    80002044:	03348063          	beq	s1,s3,80002064 <wakeup+0x54>
    acquire(&p->lock);
    80002048:	8526                	mv	a0,s1
    8000204a:	c23fe0ef          	jal	80000c6c <acquire>
    if (p->chan == chan) {
    8000204e:	709c                	ld	a5,32(s1)
    80002050:	ff2795e3          	bne	a5,s2,8000203a <wakeup+0x2a>
      p->chan = 0;
    80002054:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    80002058:	4c9c                	lw	a5,24(s1)
    8000205a:	ff4790e3          	bne	a5,s4,8000203a <wakeup+0x2a>
        p->state = RUNNABLE;
    8000205e:	0154ac23          	sw	s5,24(s1)
    80002062:	bfe1                	j	8000203a <wakeup+0x2a>
  }
}
    80002064:	70e2                	ld	ra,56(sp)
    80002066:	7442                	ld	s0,48(sp)
    80002068:	74a2                	ld	s1,40(sp)
    8000206a:	7902                	ld	s2,32(sp)
    8000206c:	69e2                	ld	s3,24(sp)
    8000206e:	6a42                	ld	s4,16(sp)
    80002070:	6aa2                	ld	s5,8(sp)
    80002072:	6121                	addi	sp,sp,64
    80002074:	8082                	ret

0000000080002076 <reparent>:
{
    80002076:	7179                	addi	sp,sp,-48
    80002078:	f406                	sd	ra,40(sp)
    8000207a:	f022                	sd	s0,32(sp)
    8000207c:	ec26                	sd	s1,24(sp)
    8000207e:	e84a                	sd	s2,16(sp)
    80002080:	e44e                	sd	s3,8(sp)
    80002082:	e052                	sd	s4,0(sp)
    80002084:	1800                	addi	s0,sp,48
    80002086:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002088:	00011497          	auipc	s1,0x11
    8000208c:	8d048493          	addi	s1,s1,-1840 # 80012958 <proc>
      pp->parent = initproc;
    80002090:	00008a17          	auipc	s4,0x8
    80002094:	390a0a13          	addi	s4,s4,912 # 8000a420 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002098:	00016997          	auipc	s3,0x16
    8000209c:	2c098993          	addi	s3,s3,704 # 80018358 <tickslock>
    800020a0:	a029                	j	800020aa <reparent+0x34>
    800020a2:	16848493          	addi	s1,s1,360
    800020a6:	01348b63          	beq	s1,s3,800020bc <reparent+0x46>
    if (pp->parent == p) {
    800020aa:	7c9c                	ld	a5,56(s1)
    800020ac:	ff279be3          	bne	a5,s2,800020a2 <reparent+0x2c>
      pp->parent = initproc;
    800020b0:	000a3503          	ld	a0,0(s4)
    800020b4:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800020b6:	f5bff0ef          	jal	80002010 <wakeup>
    800020ba:	b7e5                	j	800020a2 <reparent+0x2c>
}
    800020bc:	70a2                	ld	ra,40(sp)
    800020be:	7402                	ld	s0,32(sp)
    800020c0:	64e2                	ld	s1,24(sp)
    800020c2:	6942                	ld	s2,16(sp)
    800020c4:	69a2                	ld	s3,8(sp)
    800020c6:	6a02                	ld	s4,0(sp)
    800020c8:	6145                	addi	sp,sp,48
    800020ca:	8082                	ret

00000000800020cc <kexit>:
{
    800020cc:	7179                	addi	sp,sp,-48
    800020ce:	f406                	sd	ra,40(sp)
    800020d0:	f022                	sd	s0,32(sp)
    800020d2:	ec26                	sd	s1,24(sp)
    800020d4:	e84a                	sd	s2,16(sp)
    800020d6:	e44e                	sd	s3,8(sp)
    800020d8:	e052                	sd	s4,0(sp)
    800020da:	1800                	addi	s0,sp,48
    800020dc:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800020de:	8afff0ef          	jal	8000198c <myproc>
    800020e2:	89aa                	mv	s3,a0
  if (p == initproc)
    800020e4:	00008797          	auipc	a5,0x8
    800020e8:	33c7b783          	ld	a5,828(a5) # 8000a420 <initproc>
    800020ec:	0d050493          	addi	s1,a0,208
    800020f0:	15050913          	addi	s2,a0,336
    800020f4:	00a79b63          	bne	a5,a0,8000210a <kexit+0x3e>
    panic("init exiting");
    800020f8:	00005517          	auipc	a0,0x5
    800020fc:	10850513          	addi	a0,a0,264 # 80007200 <etext+0x200>
    80002100:	f34fe0ef          	jal	80000834 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    80002104:	04a1                	addi	s1,s1,8
    80002106:	01248963          	beq	s1,s2,80002118 <kexit+0x4c>
    if (p->ofile[fd]) {
    8000210a:	6088                	ld	a0,0(s1)
    8000210c:	dd65                	beqz	a0,80002104 <kexit+0x38>
      fileclose(f);
    8000210e:	294020ef          	jal	800043a2 <fileclose>
      p->ofile[fd] = 0;
    80002112:	0004b023          	sd	zero,0(s1)
    80002116:	b7fd                	j	80002104 <kexit+0x38>
  begin_op();
    80002118:	5d1010ef          	jal	80003ee8 <begin_op>
  iput(p->cwd);
    8000211c:	1509b503          	ld	a0,336(s3)
    80002120:	4d2010ef          	jal	800035f2 <iput>
  end_op();
    80002124:	651010ef          	jal	80003f74 <end_op>
  p->cwd = 0;
    80002128:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    8000212c:	00010517          	auipc	a0,0x10
    80002130:	41450513          	addi	a0,a0,1044 # 80012540 <wait_lock>
    80002134:	b39fe0ef          	jal	80000c6c <acquire>
  reparent(p);
    80002138:	854e                	mv	a0,s3
    8000213a:	f3dff0ef          	jal	80002076 <reparent>
  wakeup(p->parent);
    8000213e:	0389b503          	ld	a0,56(s3)
    80002142:	ecfff0ef          	jal	80002010 <wakeup>
  acquire(&p->lock);
    80002146:	854e                	mv	a0,s3
    80002148:	b25fe0ef          	jal	80000c6c <acquire>
  p->xstate = status;
    8000214c:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    80002150:	4795                	li	a5,5
    80002152:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80002156:	00010517          	auipc	a0,0x10
    8000215a:	3ea50513          	addi	a0,a0,1002 # 80012540 <wait_lock>
    8000215e:	b97fe0ef          	jal	80000cf4 <release>
  sched();
    80002162:	d5bff0ef          	jal	80001ebc <sched>
  panic("zombie exit");
    80002166:	00005517          	auipc	a0,0x5
    8000216a:	0aa50513          	addi	a0,a0,170 # 80007210 <etext+0x210>
    8000216e:	ec6fe0ef          	jal	80000834 <panic>

0000000080002172 <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    80002172:	c525                	beqz	a0,800021da <kkill+0x68>
{
    80002174:	7179                	addi	sp,sp,-48
    80002176:	f406                	sd	ra,40(sp)
    80002178:	f022                	sd	s0,32(sp)
    8000217a:	ec26                	sd	s1,24(sp)
    8000217c:	e84a                	sd	s2,16(sp)
    8000217e:	e44e                	sd	s3,8(sp)
    80002180:	1800                	addi	s0,sp,48
    80002182:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002184:	00010497          	auipc	s1,0x10
    80002188:	7d448493          	addi	s1,s1,2004 # 80012958 <proc>
    8000218c:	00016997          	auipc	s3,0x16
    80002190:	1cc98993          	addi	s3,s3,460 # 80018358 <tickslock>
    acquire(&p->lock);
    80002194:	8526                	mv	a0,s1
    80002196:	ad7fe0ef          	jal	80000c6c <acquire>
    if (p->pid == pid) {
    8000219a:	589c                	lw	a5,48(s1)
    8000219c:	01278b63          	beq	a5,s2,800021b2 <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800021a0:	8526                	mv	a0,s1
    800021a2:	b53fe0ef          	jal	80000cf4 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800021a6:	16848493          	addi	s1,s1,360
    800021aa:	ff3495e3          	bne	s1,s3,80002194 <kkill+0x22>
  }
  return -1;
    800021ae:	557d                	li	a0,-1
    800021b0:	a819                	j	800021c6 <kkill+0x54>
      p->killed = 1;
    800021b2:	4785                	li	a5,1
    800021b4:	d49c                	sw	a5,40(s1)
      if (p->state == SLEEPING) {
    800021b6:	4c98                	lw	a4,24(s1)
    800021b8:	4789                	li	a5,2
    800021ba:	00f70d63          	beq	a4,a5,800021d4 <kkill+0x62>
      release(&p->lock);
    800021be:	8526                	mv	a0,s1
    800021c0:	b35fe0ef          	jal	80000cf4 <release>
      return 0;
    800021c4:	4501                	li	a0,0
}
    800021c6:	70a2                	ld	ra,40(sp)
    800021c8:	7402                	ld	s0,32(sp)
    800021ca:	64e2                	ld	s1,24(sp)
    800021cc:	6942                	ld	s2,16(sp)
    800021ce:	69a2                	ld	s3,8(sp)
    800021d0:	6145                	addi	sp,sp,48
    800021d2:	8082                	ret
        p->state = RUNNABLE;
    800021d4:	478d                	li	a5,3
    800021d6:	cc9c                	sw	a5,24(s1)
    800021d8:	b7dd                	j	800021be <kkill+0x4c>
    return -1;
    800021da:	557d                	li	a0,-1
}
    800021dc:	8082                	ret

00000000800021de <setkilled>:

void
setkilled(struct proc *p)
{
    800021de:	1101                	addi	sp,sp,-32
    800021e0:	ec06                	sd	ra,24(sp)
    800021e2:	e822                	sd	s0,16(sp)
    800021e4:	e426                	sd	s1,8(sp)
    800021e6:	1000                	addi	s0,sp,32
    800021e8:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800021ea:	a83fe0ef          	jal	80000c6c <acquire>
  p->killed = 1;
    800021ee:	4785                	li	a5,1
    800021f0:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800021f2:	8526                	mv	a0,s1
    800021f4:	b01fe0ef          	jal	80000cf4 <release>
}
    800021f8:	60e2                	ld	ra,24(sp)
    800021fa:	6442                	ld	s0,16(sp)
    800021fc:	64a2                	ld	s1,8(sp)
    800021fe:	6105                	addi	sp,sp,32
    80002200:	8082                	ret

0000000080002202 <killed>:

int
killed(struct proc *p)
{
    80002202:	1101                	addi	sp,sp,-32
    80002204:	ec06                	sd	ra,24(sp)
    80002206:	e822                	sd	s0,16(sp)
    80002208:	e426                	sd	s1,8(sp)
    8000220a:	e04a                	sd	s2,0(sp)
    8000220c:	1000                	addi	s0,sp,32
    8000220e:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    80002210:	a5dfe0ef          	jal	80000c6c <acquire>
  k = p->killed;
    80002214:	549c                	lw	a5,40(s1)
    80002216:	893e                	mv	s2,a5
  release(&p->lock);
    80002218:	8526                	mv	a0,s1
    8000221a:	adbfe0ef          	jal	80000cf4 <release>
  return k;
}
    8000221e:	854a                	mv	a0,s2
    80002220:	60e2                	ld	ra,24(sp)
    80002222:	6442                	ld	s0,16(sp)
    80002224:	64a2                	ld	s1,8(sp)
    80002226:	6902                	ld	s2,0(sp)
    80002228:	6105                	addi	sp,sp,32
    8000222a:	8082                	ret

000000008000222c <kwait>:
{
    8000222c:	715d                	addi	sp,sp,-80
    8000222e:	e486                	sd	ra,72(sp)
    80002230:	e0a2                	sd	s0,64(sp)
    80002232:	fc26                	sd	s1,56(sp)
    80002234:	f84a                	sd	s2,48(sp)
    80002236:	f44e                	sd	s3,40(sp)
    80002238:	f052                	sd	s4,32(sp)
    8000223a:	ec56                	sd	s5,24(sp)
    8000223c:	e85a                	sd	s6,16(sp)
    8000223e:	e45e                	sd	s7,8(sp)
    80002240:	0880                	addi	s0,sp,80
    80002242:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    80002244:	f48ff0ef          	jal	8000198c <myproc>
    80002248:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000224a:	00010517          	auipc	a0,0x10
    8000224e:	2f650513          	addi	a0,a0,758 # 80012540 <wait_lock>
    80002252:	a1bfe0ef          	jal	80000c6c <acquire>
        if (pp->state == ZOMBIE) {
    80002256:	4a15                	li	s4,5
        havekids = 1;
    80002258:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000225a:	00016997          	auipc	s3,0x16
    8000225e:	0fe98993          	addi	s3,s3,254 # 80018358 <tickslock>
    release(&wait_lock);
    80002262:	00010b17          	auipc	s6,0x10
    80002266:	2deb0b13          	addi	s6,s6,734 # 80012540 <wait_lock>
    8000226a:	a845                	j	8000231a <kwait+0xee>
          pid = pp->pid;
    8000226c:	0304a983          	lw	s3,48(s1)
          if (addr != 0 &&
    80002270:	000b8e63          	beqz	s7,8000228c <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    80002274:	4711                	li	a4,4
    80002276:	02c48693          	addi	a3,s1,44
    8000227a:	865e                	mv	a2,s7
    8000227c:	04893583          	ld	a1,72(s2)
    80002280:	05093503          	ld	a0,80(s2)
    80002284:	b42ff0ef          	jal	800015c6 <copyout>
          if (addr != 0 &&
    80002288:	02054c63          	bltz	a0,800022c0 <kwait+0x94>
          pp->parent = 0;
    8000228c:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    80002290:	8526                	mv	a0,s1
    80002292:	8cbff0ef          	jal	80001b5c <freeproc>
          release(&pp->lock);
    80002296:	8526                	mv	a0,s1
    80002298:	a5dfe0ef          	jal	80000cf4 <release>
          release(&wait_lock);
    8000229c:	00010517          	auipc	a0,0x10
    800022a0:	2a450513          	addi	a0,a0,676 # 80012540 <wait_lock>
    800022a4:	a51fe0ef          	jal	80000cf4 <release>
}
    800022a8:	854e                	mv	a0,s3
    800022aa:	60a6                	ld	ra,72(sp)
    800022ac:	6406                	ld	s0,64(sp)
    800022ae:	74e2                	ld	s1,56(sp)
    800022b0:	7942                	ld	s2,48(sp)
    800022b2:	79a2                	ld	s3,40(sp)
    800022b4:	7a02                	ld	s4,32(sp)
    800022b6:	6ae2                	ld	s5,24(sp)
    800022b8:	6b42                	ld	s6,16(sp)
    800022ba:	6ba2                	ld	s7,8(sp)
    800022bc:	6161                	addi	sp,sp,80
    800022be:	8082                	ret
            release(&pp->lock);
    800022c0:	8526                	mv	a0,s1
    800022c2:	a33fe0ef          	jal	80000cf4 <release>
            release(&wait_lock);
    800022c6:	00010517          	auipc	a0,0x10
    800022ca:	27a50513          	addi	a0,a0,634 # 80012540 <wait_lock>
    800022ce:	a27fe0ef          	jal	80000cf4 <release>
            return -1;
    800022d2:	59fd                	li	s3,-1
    800022d4:	bfd1                	j	800022a8 <kwait+0x7c>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800022d6:	16848493          	addi	s1,s1,360
    800022da:	03348063          	beq	s1,s3,800022fa <kwait+0xce>
      if (pp->parent == p) {
    800022de:	7c9c                	ld	a5,56(s1)
    800022e0:	ff279be3          	bne	a5,s2,800022d6 <kwait+0xaa>
        acquire(&pp->lock);
    800022e4:	8526                	mv	a0,s1
    800022e6:	987fe0ef          	jal	80000c6c <acquire>
        if (pp->state == ZOMBIE) {
    800022ea:	4c9c                	lw	a5,24(s1)
    800022ec:	f94780e3          	beq	a5,s4,8000226c <kwait+0x40>
        release(&pp->lock);
    800022f0:	8526                	mv	a0,s1
    800022f2:	a03fe0ef          	jal	80000cf4 <release>
        havekids = 1;
    800022f6:	8756                	mv	a4,s5
    800022f8:	bff9                	j	800022d6 <kwait+0xaa>
    if (!havekids || killed(p)) {
    800022fa:	c715                	beqz	a4,80002326 <kwait+0xfa>
    800022fc:	854a                	mv	a0,s2
    800022fe:	f05ff0ef          	jal	80002202 <killed>
    80002302:	e115                	bnez	a0,80002326 <kwait+0xfa>
    sleep_prepare(p); //DOC: wait-sleep
    80002304:	854a                	mv	a0,s2
    80002306:	c9fff0ef          	jal	80001fa4 <sleep_prepare>
    release(&wait_lock);
    8000230a:	855a                	mv	a0,s6
    8000230c:	9e9fe0ef          	jal	80000cf4 <release>
    sleep();
    80002310:	cd1ff0ef          	jal	80001fe0 <sleep>
    acquire(&wait_lock);
    80002314:	855a                	mv	a0,s6
    80002316:	957fe0ef          	jal	80000c6c <acquire>
    havekids = 0;
    8000231a:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000231c:	00010497          	auipc	s1,0x10
    80002320:	63c48493          	addi	s1,s1,1596 # 80012958 <proc>
    80002324:	bf6d                	j	800022de <kwait+0xb2>
      release(&wait_lock);
    80002326:	00010517          	auipc	a0,0x10
    8000232a:	21a50513          	addi	a0,a0,538 # 80012540 <wait_lock>
    8000232e:	9c7fe0ef          	jal	80000cf4 <release>
      return -1;
    80002332:	59fd                	li	s3,-1
    80002334:	bf95                	j	800022a8 <kwait+0x7c>

0000000080002336 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002336:	7179                	addi	sp,sp,-48
    80002338:	f406                	sd	ra,40(sp)
    8000233a:	f022                	sd	s0,32(sp)
    8000233c:	ec26                	sd	s1,24(sp)
    8000233e:	e84a                	sd	s2,16(sp)
    80002340:	e44e                	sd	s3,8(sp)
    80002342:	e052                	sd	s4,0(sp)
    80002344:	1800                	addi	s0,sp,48
    80002346:	84aa                	mv	s1,a0
    80002348:	8a2e                	mv	s4,a1
    8000234a:	89b2                	mv	s3,a2
    8000234c:	8936                	mv	s2,a3
  struct proc *p = myproc();
    8000234e:	e3eff0ef          	jal	8000198c <myproc>
  if (user_dst) {
    80002352:	c085                	beqz	s1,80002372 <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    80002354:	874a                	mv	a4,s2
    80002356:	86ce                	mv	a3,s3
    80002358:	8652                	mv	a2,s4
    8000235a:	652c                	ld	a1,72(a0)
    8000235c:	6928                	ld	a0,80(a0)
    8000235e:	a68ff0ef          	jal	800015c6 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002362:	70a2                	ld	ra,40(sp)
    80002364:	7402                	ld	s0,32(sp)
    80002366:	64e2                	ld	s1,24(sp)
    80002368:	6942                	ld	s2,16(sp)
    8000236a:	69a2                	ld	s3,8(sp)
    8000236c:	6a02                	ld	s4,0(sp)
    8000236e:	6145                	addi	sp,sp,48
    80002370:	8082                	ret
    memmove((char *)dst, src, len);
    80002372:	0009061b          	sext.w	a2,s2
    80002376:	85ce                	mv	a1,s3
    80002378:	8552                	mv	a0,s4
    8000237a:	a13fe0ef          	jal	80000d8c <memmove>
    return 0;
    8000237e:	8526                	mv	a0,s1
    80002380:	b7cd                	j	80002362 <either_copyout+0x2c>

0000000080002382 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002382:	7179                	addi	sp,sp,-48
    80002384:	f406                	sd	ra,40(sp)
    80002386:	f022                	sd	s0,32(sp)
    80002388:	ec26                	sd	s1,24(sp)
    8000238a:	e84a                	sd	s2,16(sp)
    8000238c:	e44e                	sd	s3,8(sp)
    8000238e:	e052                	sd	s4,0(sp)
    80002390:	1800                	addi	s0,sp,48
    80002392:	8a2a                	mv	s4,a0
    80002394:	84ae                	mv	s1,a1
    80002396:	89b2                	mv	s3,a2
    80002398:	8936                	mv	s2,a3
  struct proc *p = myproc();
    8000239a:	df2ff0ef          	jal	8000198c <myproc>
  if (user_src) {
    8000239e:	c085                	beqz	s1,800023be <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    800023a0:	874a                	mv	a4,s2
    800023a2:	86ce                	mv	a3,s3
    800023a4:	8652                	mv	a2,s4
    800023a6:	652c                	ld	a1,72(a0)
    800023a8:	6928                	ld	a0,80(a0)
    800023aa:	ae2ff0ef          	jal	8000168c <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    800023ae:	70a2                	ld	ra,40(sp)
    800023b0:	7402                	ld	s0,32(sp)
    800023b2:	64e2                	ld	s1,24(sp)
    800023b4:	6942                	ld	s2,16(sp)
    800023b6:	69a2                	ld	s3,8(sp)
    800023b8:	6a02                	ld	s4,0(sp)
    800023ba:	6145                	addi	sp,sp,48
    800023bc:	8082                	ret
    memmove(dst, (char *)src, len);
    800023be:	0009061b          	sext.w	a2,s2
    800023c2:	85ce                	mv	a1,s3
    800023c4:	8552                	mv	a0,s4
    800023c6:	9c7fe0ef          	jal	80000d8c <memmove>
    return 0;
    800023ca:	8526                	mv	a0,s1
    800023cc:	b7cd                	j	800023ae <either_copyin+0x2c>

00000000800023ce <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800023ce:	715d                	addi	sp,sp,-80
    800023d0:	e486                	sd	ra,72(sp)
    800023d2:	e0a2                	sd	s0,64(sp)
    800023d4:	fc26                	sd	s1,56(sp)
    800023d6:	f84a                	sd	s2,48(sp)
    800023d8:	f44e                	sd	s3,40(sp)
    800023da:	f052                	sd	s4,32(sp)
    800023dc:	ec56                	sd	s5,24(sp)
    800023de:	e85a                	sd	s6,16(sp)
    800023e0:	e45e                	sd	s7,8(sp)
    800023e2:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    800023e4:	00005517          	auipc	a0,0x5
    800023e8:	c9450513          	addi	a0,a0,-876 # 80007078 <etext+0x78>
    800023ec:	91efe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    800023f0:	00010497          	auipc	s1,0x10
    800023f4:	6c048493          	addi	s1,s1,1728 # 80012ab0 <proc+0x158>
    800023f8:	00016917          	auipc	s2,0x16
    800023fc:	0b890913          	addi	s2,s2,184 # 800184b0 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002400:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002402:	00005997          	auipc	s3,0x5
    80002406:	e1e98993          	addi	s3,s3,-482 # 80007220 <etext+0x220>
    printk("%d %s %s", p->pid, state, p->name);
    8000240a:	00005a97          	auipc	s5,0x5
    8000240e:	e1ea8a93          	addi	s5,s5,-482 # 80007228 <etext+0x228>
    printk("\n");
    80002412:	00005a17          	auipc	s4,0x5
    80002416:	c66a0a13          	addi	s4,s4,-922 # 80007078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000241a:	00005b97          	auipc	s7,0x5
    8000241e:	32eb8b93          	addi	s7,s7,814 # 80007748 <states.0>
    80002422:	a829                	j	8000243c <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002424:	ed86a583          	lw	a1,-296(a3)
    80002428:	8556                	mv	a0,s5
    8000242a:	8e0fe0ef          	jal	8000050a <printk>
    printk("\n");
    8000242e:	8552                	mv	a0,s4
    80002430:	8dafe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002434:	16848493          	addi	s1,s1,360
    80002438:	03248263          	beq	s1,s2,8000245c <procdump+0x8e>
    if (p->state == UNUSED)
    8000243c:	86a6                	mv	a3,s1
    8000243e:	ec04a783          	lw	a5,-320(s1)
    80002442:	dbed                	beqz	a5,80002434 <procdump+0x66>
      state = "???";
    80002444:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002446:	fcfb6fe3          	bltu	s6,a5,80002424 <procdump+0x56>
    8000244a:	02079713          	slli	a4,a5,0x20
    8000244e:	01d75793          	srli	a5,a4,0x1d
    80002452:	97de                	add	a5,a5,s7
    80002454:	6390                	ld	a2,0(a5)
    80002456:	f679                	bnez	a2,80002424 <procdump+0x56>
      state = "???";
    80002458:	864e                	mv	a2,s3
    8000245a:	b7e9                	j	80002424 <procdump+0x56>
  }
}
    8000245c:	60a6                	ld	ra,72(sp)
    8000245e:	6406                	ld	s0,64(sp)
    80002460:	74e2                	ld	s1,56(sp)
    80002462:	7942                	ld	s2,48(sp)
    80002464:	79a2                	ld	s3,40(sp)
    80002466:	7a02                	ld	s4,32(sp)
    80002468:	6ae2                	ld	s5,24(sp)
    8000246a:	6b42                	ld	s6,16(sp)
    8000246c:	6ba2                	ld	s7,8(sp)
    8000246e:	6161                	addi	sp,sp,80
    80002470:	8082                	ret

0000000080002472 <getprocs>:

// Copia la informacion de los procesos activos hacia el espacio de usuario.
// Valida puntero, capacidad del bufer y evita mantener spinlocks durante copyout.
int
getprocs(uint64 addr, int max)
{
    80002472:	7119                	addi	sp,sp,-128
    80002474:	fc86                	sd	ra,120(sp)
    80002476:	f8a2                	sd	s0,112(sp)
    80002478:	f0ca                	sd	s2,96(sp)
    8000247a:	ecce                	sd	s3,88(sp)
    8000247c:	e0da                	sd	s6,64(sp)
    8000247e:	0100                	addi	s0,sp,128
    80002480:	89aa                	mv	s3,a0
    80002482:	8b2e                	mv	s6,a1
  struct proc *p;
  struct procinfo info;
  struct proc *current = myproc();
    80002484:	d08ff0ef          	jal	8000198c <myproc>
  int count = 0;

  if (addr == 0 || max <= 0)
    80002488:	0c098063          	beqz	s3,80002548 <getprocs+0xd6>
    8000248c:	e8d2                	sd	s4,80(sp)
    8000248e:	8a2a                	mv	s4,a0
    80002490:	0b605b63          	blez	s6,80002546 <getprocs+0xd4>
    80002494:	f4a6                	sd	s1,104(sp)
    80002496:	e4d6                	sd	s5,72(sp)
    80002498:	fc5e                	sd	s7,56(sp)
    8000249a:	f862                	sd	s8,48(sp)
    8000249c:	f466                	sd	s9,40(sp)
    8000249e:	f06a                	sd	s10,32(sp)
  int count = 0;
    800024a0:	4901                	li	s2,0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    800024a2:	00010497          	auipc	s1,0x10
    800024a6:	4b648493          	addi	s1,s1,1206 # 80012958 <proc>

    acquire(&p->lock);
    if (p->state != UNUSED) {
      active = 1;
      info.pid = p->pid;
      safestrcpy(info.name, p->name, sizeof(info.name));
    800024aa:	f8440c13          	addi	s8,s0,-124
    800024ae:	4bc1                	li	s7,16

      uint64 dst = addr + (uint64)count * sizeof(info);
      if (dst < addr)
        return -1;

      if (copyout(current->pagetable, current->sz, dst,
    800024b0:	f8040d13          	addi	s10,s0,-128
    800024b4:	4cf1                	li	s9,28
  for (p = proc; p < &proc[NPROC]; p++) {
    800024b6:	00016a97          	auipc	s5,0x16
    800024ba:	ea2a8a93          	addi	s5,s5,-350 # 80018358 <tickslock>
    800024be:	a8a1                	j	80002516 <getprocs+0xa4>
      info.pid = p->pid;
    800024c0:	589c                	lw	a5,48(s1)
    800024c2:	f8f42023          	sw	a5,-128(s0)
      safestrcpy(info.name, p->name, sizeof(info.name));
    800024c6:	865e                	mv	a2,s7
    800024c8:	15848593          	addi	a1,s1,344
    800024cc:	8562                	mv	a0,s8
    800024ce:	9b3fe0ef          	jal	80000e80 <safestrcpy>
      info.state = p->state;
    800024d2:	4c9c                	lw	a5,24(s1)
    800024d4:	f8f42a23          	sw	a5,-108(s0)
      info.dispatches = p->dispatches;
    800024d8:	58dc                	lw	a5,52(s1)
    800024da:	f8f42c23          	sw	a5,-104(s0)
    release(&p->lock);
    800024de:	8526                	mv	a0,s1
    800024e0:	815fe0ef          	jal	80000cf4 <release>
      if (count >= max)
    800024e4:	07695463          	bge	s2,s6,8000254c <getprocs+0xda>
      uint64 dst = addr + (uint64)count * sizeof(info);
    800024e8:	00391613          	slli	a2,s2,0x3
    800024ec:	41260633          	sub	a2,a2,s2
    800024f0:	060a                	slli	a2,a2,0x2
    800024f2:	964e                	add	a2,a2,s3
      if (dst < addr)
    800024f4:	07366563          	bltu	a2,s3,8000255e <getprocs+0xec>
      if (copyout(current->pagetable, current->sz, dst,
    800024f8:	8766                	mv	a4,s9
    800024fa:	86ea                	mv	a3,s10
    800024fc:	048a3583          	ld	a1,72(s4)
    80002500:	050a3503          	ld	a0,80(s4)
    80002504:	8c2ff0ef          	jal	800015c6 <copyout>
    80002508:	06054463          	bltz	a0,80002570 <getprocs+0xfe>
                  (char *)&info, sizeof(info)) < 0)
        return -1;

      count++;
    8000250c:	2905                	addiw	s2,s2,1
  for (p = proc; p < &proc[NPROC]; p++) {
    8000250e:	16848493          	addi	s1,s1,360
    80002512:	01548b63          	beq	s1,s5,80002528 <getprocs+0xb6>
    acquire(&p->lock);
    80002516:	8526                	mv	a0,s1
    80002518:	f54fe0ef          	jal	80000c6c <acquire>
    if (p->state != UNUSED) {
    8000251c:	4c9c                	lw	a5,24(s1)
    8000251e:	f3cd                	bnez	a5,800024c0 <getprocs+0x4e>
    release(&p->lock);
    80002520:	8526                	mv	a0,s1
    80002522:	fd2fe0ef          	jal	80000cf4 <release>
    if (active) {
    80002526:	b7e5                	j	8000250e <getprocs+0x9c>
    80002528:	74a6                	ld	s1,104(sp)
    8000252a:	6a46                	ld	s4,80(sp)
    8000252c:	6aa6                	ld	s5,72(sp)
    8000252e:	7be2                	ld	s7,56(sp)
    80002530:	7c42                	ld	s8,48(sp)
    80002532:	7ca2                	ld	s9,40(sp)
    80002534:	7d02                	ld	s10,32(sp)
    }
  }

  return count;
}
    80002536:	854a                	mv	a0,s2
    80002538:	70e6                	ld	ra,120(sp)
    8000253a:	7446                	ld	s0,112(sp)
    8000253c:	7906                	ld	s2,96(sp)
    8000253e:	69e6                	ld	s3,88(sp)
    80002540:	6b06                	ld	s6,64(sp)
    80002542:	6109                	addi	sp,sp,128
    80002544:	8082                	ret
    80002546:	6a46                	ld	s4,80(sp)
    return -1;
    80002548:	597d                	li	s2,-1
    8000254a:	b7f5                	j	80002536 <getprocs+0xc4>
        return -1;
    8000254c:	597d                	li	s2,-1
    8000254e:	74a6                	ld	s1,104(sp)
    80002550:	6a46                	ld	s4,80(sp)
    80002552:	6aa6                	ld	s5,72(sp)
    80002554:	7be2                	ld	s7,56(sp)
    80002556:	7c42                	ld	s8,48(sp)
    80002558:	7ca2                	ld	s9,40(sp)
    8000255a:	7d02                	ld	s10,32(sp)
    8000255c:	bfe9                	j	80002536 <getprocs+0xc4>
        return -1;
    8000255e:	597d                	li	s2,-1
    80002560:	74a6                	ld	s1,104(sp)
    80002562:	6a46                	ld	s4,80(sp)
    80002564:	6aa6                	ld	s5,72(sp)
    80002566:	7be2                	ld	s7,56(sp)
    80002568:	7c42                	ld	s8,48(sp)
    8000256a:	7ca2                	ld	s9,40(sp)
    8000256c:	7d02                	ld	s10,32(sp)
    8000256e:	b7e1                	j	80002536 <getprocs+0xc4>
        return -1;
    80002570:	597d                	li	s2,-1
    80002572:	74a6                	ld	s1,104(sp)
    80002574:	6a46                	ld	s4,80(sp)
    80002576:	6aa6                	ld	s5,72(sp)
    80002578:	7be2                	ld	s7,56(sp)
    8000257a:	7c42                	ld	s8,48(sp)
    8000257c:	7ca2                	ld	s9,40(sp)
    8000257e:	7d02                	ld	s10,32(sp)
    80002580:	bf5d                	j	80002536 <getprocs+0xc4>

0000000080002582 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002582:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002586:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    8000258a:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    8000258c:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    8000258e:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002592:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002596:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    8000259a:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    8000259e:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800025a2:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800025a6:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800025aa:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800025ae:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800025b2:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800025b6:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800025ba:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800025be:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800025c0:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800025c2:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800025c6:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800025ca:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800025ce:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800025d2:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800025d6:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800025da:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800025de:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800025e2:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800025e6:	0685bd83          	ld	s11,104(a1)
        
        ret
    800025ea:	8082                	ret

00000000800025ec <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800025ec:	1141                	addi	sp,sp,-16
    800025ee:	e406                	sd	ra,8(sp)
    800025f0:	e022                	sd	s0,0(sp)
    800025f2:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800025f4:	00005597          	auipc	a1,0x5
    800025f8:	c7458593          	addi	a1,a1,-908 # 80007268 <etext+0x268>
    800025fc:	00016517          	auipc	a0,0x16
    80002600:	d5c50513          	addi	a0,a0,-676 # 80018358 <tickslock>
    80002604:	de8fe0ef          	jal	80000bec <initlock>
}
    80002608:	60a2                	ld	ra,8(sp)
    8000260a:	6402                	ld	s0,0(sp)
    8000260c:	0141                	addi	sp,sp,16
    8000260e:	8082                	ret

0000000080002610 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002610:	1141                	addi	sp,sp,-16
    80002612:	e406                	sd	ra,8(sp)
    80002614:	e022                	sd	s0,0(sp)
    80002616:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002618:	00003797          	auipc	a5,0x3
    8000261c:	21878793          	addi	a5,a5,536 # 80005830 <kernelvec>
    80002620:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002624:	60a2                	ld	ra,8(sp)
    80002626:	6402                	ld	s0,0(sp)
    80002628:	0141                	addi	sp,sp,16
    8000262a:	8082                	ret

000000008000262c <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    8000262c:	1141                	addi	sp,sp,-16
    8000262e:	e406                	sd	ra,8(sp)
    80002630:	e022                	sd	s0,0(sp)
    80002632:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002634:	b58ff0ef          	jal	8000198c <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002638:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000263c:	04000737          	lui	a4,0x4000
    80002640:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80002642:	0732                	slli	a4,a4,0xc
    80002644:	00004797          	auipc	a5,0x4
    80002648:	9bc78793          	addi	a5,a5,-1604 # 80006000 <_trampoline>
    8000264c:	00004697          	auipc	a3,0x4
    80002650:	9b468693          	addi	a3,a3,-1612 # 80006000 <_trampoline>
    80002654:	8f95                	sub	a5,a5,a3
    80002656:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002658:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    8000265c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    8000265e:	18002773          	csrr	a4,satp
    80002662:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002664:	6d38                	ld	a4,88(a0)
    80002666:	613c                	ld	a5,64(a0)
    80002668:	6685                	lui	a3,0x1
    8000266a:	97b6                	add	a5,a5,a3
    8000266c:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000266e:	6d3c                	ld	a5,88(a0)
    80002670:	00000717          	auipc	a4,0x0
    80002674:	0fc70713          	addi	a4,a4,252 # 8000276c <usertrap>
    80002678:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    8000267a:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    8000267c:	8712                	mv	a4,tp
    8000267e:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002680:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002684:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002688:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    8000268c:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002690:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002692:	6f9c                	ld	a5,24(a5)
    80002694:	14179073          	csrw	sepc,a5
}
    80002698:	60a2                	ld	ra,8(sp)
    8000269a:	6402                	ld	s0,0(sp)
    8000269c:	0141                	addi	sp,sp,16
    8000269e:	8082                	ret

00000000800026a0 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800026a0:	1141                	addi	sp,sp,-16
    800026a2:	e406                	sd	ra,8(sp)
    800026a4:	e022                	sd	s0,0(sp)
    800026a6:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    800026a8:	ab0ff0ef          	jal	80001958 <cpuid>
    800026ac:	cd11                	beqz	a0,800026c8 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    800026ae:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800026b2:	000f4737          	lui	a4,0xf4
    800026b6:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800026ba:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800026bc:	14d79073          	csrw	stimecmp,a5
}
    800026c0:	60a2                	ld	ra,8(sp)
    800026c2:	6402                	ld	s0,0(sp)
    800026c4:	0141                	addi	sp,sp,16
    800026c6:	8082                	ret
    acquire(&tickslock);
    800026c8:	00016517          	auipc	a0,0x16
    800026cc:	c9050513          	addi	a0,a0,-880 # 80018358 <tickslock>
    800026d0:	d9cfe0ef          	jal	80000c6c <acquire>
    ticks++;
    800026d4:	00008717          	auipc	a4,0x8
    800026d8:	d5470713          	addi	a4,a4,-684 # 8000a428 <ticks>
    800026dc:	431c                	lw	a5,0(a4)
    800026de:	2785                	addiw	a5,a5,1
    800026e0:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800026e2:	853a                	mv	a0,a4
    800026e4:	92dff0ef          	jal	80002010 <wakeup>
    release(&tickslock);
    800026e8:	00016517          	auipc	a0,0x16
    800026ec:	c7050513          	addi	a0,a0,-912 # 80018358 <tickslock>
    800026f0:	e04fe0ef          	jal	80000cf4 <release>
    800026f4:	bf6d                	j	800026ae <clockintr+0xe>

00000000800026f6 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    800026f6:	1101                	addi	sp,sp,-32
    800026f8:	ec06                	sd	ra,24(sp)
    800026fa:	e822                	sd	s0,16(sp)
    800026fc:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    800026fe:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    80002702:	57fd                	li	a5,-1
    80002704:	17fe                	slli	a5,a5,0x3f
    80002706:	07a5                	addi	a5,a5,9
    80002708:	00f70c63          	beq	a4,a5,80002720 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    8000270c:	57fd                	li	a5,-1
    8000270e:	17fe                	slli	a5,a5,0x3f
    80002710:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80002712:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    80002714:	04f70863          	beq	a4,a5,80002764 <devintr+0x6e>
  }
}
    80002718:	60e2                	ld	ra,24(sp)
    8000271a:	6442                	ld	s0,16(sp)
    8000271c:	6105                	addi	sp,sp,32
    8000271e:	8082                	ret
    80002720:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002722:	1bc030ef          	jal	800058de <plic_claim>
    80002726:	872a                	mv	a4,a0
    80002728:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    8000272a:	47a9                	li	a5,10
    8000272c:	00f50963          	beq	a0,a5,8000273e <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    80002730:	4785                	li	a5,1
    80002732:	00f50963          	beq	a0,a5,80002744 <devintr+0x4e>
    return 1;
    80002736:	4505                	li	a0,1
    } else if (irq) {
    80002738:	eb09                	bnez	a4,8000274a <devintr+0x54>
    8000273a:	64a2                	ld	s1,8(sp)
    8000273c:	bff1                	j	80002718 <devintr+0x22>
      uartintr();
    8000273e:	ab0fe0ef          	jal	800009ee <uartintr>
    if (irq)
    80002742:	a819                	j	80002758 <devintr+0x62>
      virtio_disk_intr();
    80002744:	656030ef          	jal	80005d9a <virtio_disk_intr>
    if (irq)
    80002748:	a801                	j	80002758 <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    8000274a:	85ba                	mv	a1,a4
    8000274c:	00005517          	auipc	a0,0x5
    80002750:	b2450513          	addi	a0,a0,-1244 # 80007270 <etext+0x270>
    80002754:	db7fd0ef          	jal	8000050a <printk>
      plic_complete(irq);
    80002758:	8526                	mv	a0,s1
    8000275a:	1a6030ef          	jal	80005900 <plic_complete>
    return 1;
    8000275e:	4505                	li	a0,1
    80002760:	64a2                	ld	s1,8(sp)
    80002762:	bf5d                	j	80002718 <devintr+0x22>
    clockintr();
    80002764:	f3dff0ef          	jal	800026a0 <clockintr>
    return 2;
    80002768:	4509                	li	a0,2
    8000276a:	b77d                	j	80002718 <devintr+0x22>

000000008000276c <usertrap>:
{
    8000276c:	1101                	addi	sp,sp,-32
    8000276e:	ec06                	sd	ra,24(sp)
    80002770:	e822                	sd	s0,16(sp)
    80002772:	e426                	sd	s1,8(sp)
    80002774:	e04a                	sd	s2,0(sp)
    80002776:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002778:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    8000277c:	1007f793          	andi	a5,a5,256
    80002780:	eba5                	bnez	a5,800027f0 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002782:	00003797          	auipc	a5,0x3
    80002786:	0ae78793          	addi	a5,a5,174 # 80005830 <kernelvec>
    8000278a:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    8000278e:	9feff0ef          	jal	8000198c <myproc>
    80002792:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002794:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002796:	14102773          	csrr	a4,sepc
    8000279a:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    8000279c:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    800027a0:	47a1                	li	a5,8
    800027a2:	04f70d63          	beq	a4,a5,800027fc <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    800027a6:	f51ff0ef          	jal	800026f6 <devintr>
    800027aa:	892a                	mv	s2,a0
    800027ac:	e54d                	bnez	a0,80002856 <usertrap+0xea>
    800027ae:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800027b2:	47bd                	li	a5,15
    800027b4:	08f70463          	beq	a4,a5,8000283c <usertrap+0xd0>
    800027b8:	14202773          	csrr	a4,scause
    800027bc:	47b5                	li	a5,13
    800027be:	06f70f63          	beq	a4,a5,8000283c <usertrap+0xd0>
    800027c2:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800027c6:	5890                	lw	a2,48(s1)
    800027c8:	00005517          	auipc	a0,0x5
    800027cc:	ae850513          	addi	a0,a0,-1304 # 800072b0 <etext+0x2b0>
    800027d0:	d3bfd0ef          	jal	8000050a <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800027d4:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800027d8:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800027dc:	00005517          	auipc	a0,0x5
    800027e0:	b0450513          	addi	a0,a0,-1276 # 800072e0 <etext+0x2e0>
    800027e4:	d27fd0ef          	jal	8000050a <printk>
    setkilled(p);
    800027e8:	8526                	mv	a0,s1
    800027ea:	9f5ff0ef          	jal	800021de <setkilled>
    800027ee:	a015                	j	80002812 <usertrap+0xa6>
    panic("usertrap: not from user mode");
    800027f0:	00005517          	auipc	a0,0x5
    800027f4:	aa050513          	addi	a0,a0,-1376 # 80007290 <etext+0x290>
    800027f8:	83cfe0ef          	jal	80000834 <panic>
    if (killed(p))
    800027fc:	a07ff0ef          	jal	80002202 <killed>
    80002800:	e915                	bnez	a0,80002834 <usertrap+0xc8>
    p->trapframe->epc += 4;
    80002802:	6cb8                	ld	a4,88(s1)
    80002804:	6f1c                	ld	a5,24(a4)
    80002806:	0791                	addi	a5,a5,4
    80002808:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    8000280a:	10016073          	csrsi	sstatus,2
    syscall();
    8000280e:	244000ef          	jal	80002a52 <syscall>
  if (killed(p))
    80002812:	8526                	mv	a0,s1
    80002814:	9efff0ef          	jal	80002202 <killed>
    80002818:	e521                	bnez	a0,80002860 <usertrap+0xf4>
  prepare_return();
    8000281a:	e13ff0ef          	jal	8000262c <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    8000281e:	68a8                	ld	a0,80(s1)
    80002820:	8131                	srli	a0,a0,0xc
    80002822:	57fd                	li	a5,-1
    80002824:	17fe                	slli	a5,a5,0x3f
    80002826:	8d5d                	or	a0,a0,a5
}
    80002828:	60e2                	ld	ra,24(sp)
    8000282a:	6442                	ld	s0,16(sp)
    8000282c:	64a2                	ld	s1,8(sp)
    8000282e:	6902                	ld	s2,0(sp)
    80002830:	6105                	addi	sp,sp,32
    80002832:	8082                	ret
      kexit(-1);
    80002834:	557d                	li	a0,-1
    80002836:	897ff0ef          	jal	800020cc <kexit>
    8000283a:	b7e1                	j	80002802 <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    8000283c:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80002840:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80002844:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80002846:	0016b693          	seqz	a3,a3
    8000284a:	64ac                	ld	a1,72(s1)
    8000284c:	68a8                	ld	a0,80(s1)
    8000284e:	cfdfe0ef          	jal	8000154a <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002852:	f161                	bnez	a0,80002812 <usertrap+0xa6>
    80002854:	b7bd                	j	800027c2 <usertrap+0x56>
  if (killed(p))
    80002856:	8526                	mv	a0,s1
    80002858:	9abff0ef          	jal	80002202 <killed>
    8000285c:	c511                	beqz	a0,80002868 <usertrap+0xfc>
    8000285e:	a011                	j	80002862 <usertrap+0xf6>
    80002860:	4901                	li	s2,0
    kexit(-1);
    80002862:	557d                	li	a0,-1
    80002864:	869ff0ef          	jal	800020cc <kexit>
  if (which_dev == 2)
    80002868:	4789                	li	a5,2
    8000286a:	faf918e3          	bne	s2,a5,8000281a <usertrap+0xae>
    yield();
    8000286e:	f0aff0ef          	jal	80001f78 <yield>
    80002872:	b765                	j	8000281a <usertrap+0xae>

0000000080002874 <kerneltrap>:
{
    80002874:	7179                	addi	sp,sp,-48
    80002876:	f406                	sd	ra,40(sp)
    80002878:	f022                	sd	s0,32(sp)
    8000287a:	ec26                	sd	s1,24(sp)
    8000287c:	e84a                	sd	s2,16(sp)
    8000287e:	e44e                	sd	s3,8(sp)
    80002880:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002882:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002886:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    8000288a:	142027f3          	csrr	a5,scause
    8000288e:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    80002890:	1004f793          	andi	a5,s1,256
    80002894:	c795                	beqz	a5,800028c0 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002896:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000289a:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    8000289c:	eb85                	bnez	a5,800028cc <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    8000289e:	e59ff0ef          	jal	800026f6 <devintr>
    800028a2:	c91d                	beqz	a0,800028d8 <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    800028a4:	4789                	li	a5,2
    800028a6:	04f50a63          	beq	a0,a5,800028fa <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    800028aa:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800028ae:	10049073          	csrw	sstatus,s1
}
    800028b2:	70a2                	ld	ra,40(sp)
    800028b4:	7402                	ld	s0,32(sp)
    800028b6:	64e2                	ld	s1,24(sp)
    800028b8:	6942                	ld	s2,16(sp)
    800028ba:	69a2                	ld	s3,8(sp)
    800028bc:	6145                	addi	sp,sp,48
    800028be:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800028c0:	00005517          	auipc	a0,0x5
    800028c4:	a4850513          	addi	a0,a0,-1464 # 80007308 <etext+0x308>
    800028c8:	f6dfd0ef          	jal	80000834 <panic>
    panic("kerneltrap: interrupts enabled");
    800028cc:	00005517          	auipc	a0,0x5
    800028d0:	a6450513          	addi	a0,a0,-1436 # 80007330 <etext+0x330>
    800028d4:	f61fd0ef          	jal	80000834 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028d8:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800028dc:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    800028e0:	85ce                	mv	a1,s3
    800028e2:	00005517          	auipc	a0,0x5
    800028e6:	a6e50513          	addi	a0,a0,-1426 # 80007350 <etext+0x350>
    800028ea:	c21fd0ef          	jal	8000050a <printk>
    panic("kerneltrap");
    800028ee:	00005517          	auipc	a0,0x5
    800028f2:	a8a50513          	addi	a0,a0,-1398 # 80007378 <etext+0x378>
    800028f6:	f3ffd0ef          	jal	80000834 <panic>
  if (which_dev == 2 && myproc() != 0)
    800028fa:	892ff0ef          	jal	8000198c <myproc>
    800028fe:	d555                	beqz	a0,800028aa <kerneltrap+0x36>
    yield();
    80002900:	e78ff0ef          	jal	80001f78 <yield>
    80002904:	b75d                	j	800028aa <kerneltrap+0x36>

0000000080002906 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002906:	1101                	addi	sp,sp,-32
    80002908:	ec06                	sd	ra,24(sp)
    8000290a:	e822                	sd	s0,16(sp)
    8000290c:	e426                	sd	s1,8(sp)
    8000290e:	1000                	addi	s0,sp,32
    80002910:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002912:	87aff0ef          	jal	8000198c <myproc>
  switch (n) {
    80002916:	4795                	li	a5,5
    80002918:	0497e163          	bltu	a5,s1,8000295a <argraw+0x54>
    8000291c:	048a                	slli	s1,s1,0x2
    8000291e:	00005717          	auipc	a4,0x5
    80002922:	e5a70713          	addi	a4,a4,-422 # 80007778 <states.0+0x30>
    80002926:	94ba                	add	s1,s1,a4
    80002928:	409c                	lw	a5,0(s1)
    8000292a:	97ba                	add	a5,a5,a4
    8000292c:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    8000292e:	6d3c                	ld	a5,88(a0)
    80002930:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002932:	60e2                	ld	ra,24(sp)
    80002934:	6442                	ld	s0,16(sp)
    80002936:	64a2                	ld	s1,8(sp)
    80002938:	6105                	addi	sp,sp,32
    8000293a:	8082                	ret
    return p->trapframe->a1;
    8000293c:	6d3c                	ld	a5,88(a0)
    8000293e:	7fa8                	ld	a0,120(a5)
    80002940:	bfcd                	j	80002932 <argraw+0x2c>
    return p->trapframe->a2;
    80002942:	6d3c                	ld	a5,88(a0)
    80002944:	63c8                	ld	a0,128(a5)
    80002946:	b7f5                	j	80002932 <argraw+0x2c>
    return p->trapframe->a3;
    80002948:	6d3c                	ld	a5,88(a0)
    8000294a:	67c8                	ld	a0,136(a5)
    8000294c:	b7dd                	j	80002932 <argraw+0x2c>
    return p->trapframe->a4;
    8000294e:	6d3c                	ld	a5,88(a0)
    80002950:	6bc8                	ld	a0,144(a5)
    80002952:	b7c5                	j	80002932 <argraw+0x2c>
    return p->trapframe->a5;
    80002954:	6d3c                	ld	a5,88(a0)
    80002956:	6fc8                	ld	a0,152(a5)
    80002958:	bfe9                	j	80002932 <argraw+0x2c>
  panic("argraw");
    8000295a:	00005517          	auipc	a0,0x5
    8000295e:	a2e50513          	addi	a0,a0,-1490 # 80007388 <etext+0x388>
    80002962:	ed3fd0ef          	jal	80000834 <panic>

0000000080002966 <fetchaddr>:
{
    80002966:	1101                	addi	sp,sp,-32
    80002968:	ec06                	sd	ra,24(sp)
    8000296a:	e822                	sd	s0,16(sp)
    8000296c:	e426                	sd	s1,8(sp)
    8000296e:	e04a                	sd	s2,0(sp)
    80002970:	1000                	addi	s0,sp,32
    80002972:	84aa                	mv	s1,a0
    80002974:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002976:	816ff0ef          	jal	8000198c <myproc>
  if (addr >= p->sz ||
    8000297a:	652c                	ld	a1,72(a0)
    8000297c:	02b4f663          	bgeu	s1,a1,800029a8 <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002980:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80002984:	02f5e463          	bltu	a1,a5,800029ac <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002988:	4721                	li	a4,8
    8000298a:	86a6                	mv	a3,s1
    8000298c:	864a                	mv	a2,s2
    8000298e:	6928                	ld	a0,80(a0)
    80002990:	cfdfe0ef          	jal	8000168c <copyin>
    80002994:	00a03533          	snez	a0,a0
    80002998:	40a0053b          	negw	a0,a0
}
    8000299c:	60e2                	ld	ra,24(sp)
    8000299e:	6442                	ld	s0,16(sp)
    800029a0:	64a2                	ld	s1,8(sp)
    800029a2:	6902                	ld	s2,0(sp)
    800029a4:	6105                	addi	sp,sp,32
    800029a6:	8082                	ret
    return -1;
    800029a8:	557d                	li	a0,-1
    800029aa:	bfcd                	j	8000299c <fetchaddr+0x36>
    800029ac:	557d                	li	a0,-1
    800029ae:	b7fd                	j	8000299c <fetchaddr+0x36>

00000000800029b0 <fetchstr>:
{
    800029b0:	7179                	addi	sp,sp,-48
    800029b2:	f406                	sd	ra,40(sp)
    800029b4:	f022                	sd	s0,32(sp)
    800029b6:	ec26                	sd	s1,24(sp)
    800029b8:	e84a                	sd	s2,16(sp)
    800029ba:	e44e                	sd	s3,8(sp)
    800029bc:	1800                	addi	s0,sp,48
    800029be:	89aa                	mv	s3,a0
    800029c0:	84ae                	mv	s1,a1
    800029c2:	8932                	mv	s2,a2
  struct proc *p = myproc();
    800029c4:	fc9fe0ef          	jal	8000198c <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    800029c8:	874a                	mv	a4,s2
    800029ca:	86ce                	mv	a3,s3
    800029cc:	8626                	mv	a2,s1
    800029ce:	652c                	ld	a1,72(a0)
    800029d0:	6928                	ld	a0,80(a0)
    800029d2:	d57fe0ef          	jal	80001728 <copyinstr>
    800029d6:	00054c63          	bltz	a0,800029ee <fetchstr+0x3e>
  return strlen(buf);
    800029da:	8526                	mv	a0,s1
    800029dc:	cdafe0ef          	jal	80000eb6 <strlen>
}
    800029e0:	70a2                	ld	ra,40(sp)
    800029e2:	7402                	ld	s0,32(sp)
    800029e4:	64e2                	ld	s1,24(sp)
    800029e6:	6942                	ld	s2,16(sp)
    800029e8:	69a2                	ld	s3,8(sp)
    800029ea:	6145                	addi	sp,sp,48
    800029ec:	8082                	ret
    return -1;
    800029ee:	557d                	li	a0,-1
    800029f0:	bfc5                	j	800029e0 <fetchstr+0x30>

00000000800029f2 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    800029f2:	1101                	addi	sp,sp,-32
    800029f4:	ec06                	sd	ra,24(sp)
    800029f6:	e822                	sd	s0,16(sp)
    800029f8:	e426                	sd	s1,8(sp)
    800029fa:	1000                	addi	s0,sp,32
    800029fc:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800029fe:	f09ff0ef          	jal	80002906 <argraw>
    80002a02:	c088                	sw	a0,0(s1)
}
    80002a04:	60e2                	ld	ra,24(sp)
    80002a06:	6442                	ld	s0,16(sp)
    80002a08:	64a2                	ld	s1,8(sp)
    80002a0a:	6105                	addi	sp,sp,32
    80002a0c:	8082                	ret

0000000080002a0e <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002a0e:	1101                	addi	sp,sp,-32
    80002a10:	ec06                	sd	ra,24(sp)
    80002a12:	e822                	sd	s0,16(sp)
    80002a14:	e426                	sd	s1,8(sp)
    80002a16:	1000                	addi	s0,sp,32
    80002a18:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002a1a:	eedff0ef          	jal	80002906 <argraw>
    80002a1e:	e088                	sd	a0,0(s1)
}
    80002a20:	60e2                	ld	ra,24(sp)
    80002a22:	6442                	ld	s0,16(sp)
    80002a24:	64a2                	ld	s1,8(sp)
    80002a26:	6105                	addi	sp,sp,32
    80002a28:	8082                	ret

0000000080002a2a <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002a2a:	1101                	addi	sp,sp,-32
    80002a2c:	ec06                	sd	ra,24(sp)
    80002a2e:	e822                	sd	s0,16(sp)
    80002a30:	e426                	sd	s1,8(sp)
    80002a32:	e04a                	sd	s2,0(sp)
    80002a34:	1000                	addi	s0,sp,32
    80002a36:	892e                	mv	s2,a1
    80002a38:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002a3a:	ecdff0ef          	jal	80002906 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002a3e:	8626                	mv	a2,s1
    80002a40:	85ca                	mv	a1,s2
    80002a42:	f6fff0ef          	jal	800029b0 <fetchstr>
}
    80002a46:	60e2                	ld	ra,24(sp)
    80002a48:	6442                	ld	s0,16(sp)
    80002a4a:	64a2                	ld	s1,8(sp)
    80002a4c:	6902                	ld	s2,0(sp)
    80002a4e:	6105                	addi	sp,sp,32
    80002a50:	8082                	ret

0000000080002a52 <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80002a52:	1101                	addi	sp,sp,-32
    80002a54:	ec06                	sd	ra,24(sp)
    80002a56:	e822                	sd	s0,16(sp)
    80002a58:	e426                	sd	s1,8(sp)
    80002a5a:	e04a                	sd	s2,0(sp)
    80002a5c:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002a5e:	f2ffe0ef          	jal	8000198c <myproc>
    80002a62:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002a64:	05853903          	ld	s2,88(a0)
    80002a68:	0a893783          	ld	a5,168(s2)
    80002a6c:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002a70:	37fd                	addiw	a5,a5,-1
    80002a72:	475d                	li	a4,23
    80002a74:	00f76f63          	bltu	a4,a5,80002a92 <syscall+0x40>
    80002a78:	00369713          	slli	a4,a3,0x3
    80002a7c:	00005797          	auipc	a5,0x5
    80002a80:	d1478793          	addi	a5,a5,-748 # 80007790 <syscalls>
    80002a84:	97ba                	add	a5,a5,a4
    80002a86:	639c                	ld	a5,0(a5)
    80002a88:	c789                	beqz	a5,80002a92 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002a8a:	9782                	jalr	a5
    80002a8c:	06a93823          	sd	a0,112(s2)
    80002a90:	a829                	j	80002aaa <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80002a92:	15848613          	addi	a2,s1,344
    80002a96:	588c                	lw	a1,48(s1)
    80002a98:	00005517          	auipc	a0,0x5
    80002a9c:	8f850513          	addi	a0,a0,-1800 # 80007390 <etext+0x390>
    80002aa0:	a6bfd0ef          	jal	8000050a <printk>
    p->trapframe->a0 = -1;
    80002aa4:	6cbc                	ld	a5,88(s1)
    80002aa6:	577d                	li	a4,-1
    80002aa8:	fbb8                	sd	a4,112(a5)
  }
}
    80002aaa:	60e2                	ld	ra,24(sp)
    80002aac:	6442                	ld	s0,16(sp)
    80002aae:	64a2                	ld	s1,8(sp)
    80002ab0:	6902                	ld	s2,0(sp)
    80002ab2:	6105                	addi	sp,sp,32
    80002ab4:	8082                	ret

0000000080002ab6 <sys_exit>:
#include "meminfo.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002ab6:	1101                	addi	sp,sp,-32
    80002ab8:	ec06                	sd	ra,24(sp)
    80002aba:	e822                	sd	s0,16(sp)
    80002abc:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002abe:	fec40593          	addi	a1,s0,-20
    80002ac2:	4501                	li	a0,0
    80002ac4:	f2fff0ef          	jal	800029f2 <argint>
  kexit(n);
    80002ac8:	fec42503          	lw	a0,-20(s0)
    80002acc:	e00ff0ef          	jal	800020cc <kexit>
  return 0; // not reached
}
    80002ad0:	4501                	li	a0,0
    80002ad2:	60e2                	ld	ra,24(sp)
    80002ad4:	6442                	ld	s0,16(sp)
    80002ad6:	6105                	addi	sp,sp,32
    80002ad8:	8082                	ret

0000000080002ada <sys_getpid>:

uint64
sys_getpid(void)
{
    80002ada:	1141                	addi	sp,sp,-16
    80002adc:	e406                	sd	ra,8(sp)
    80002ade:	e022                	sd	s0,0(sp)
    80002ae0:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002ae2:	eabfe0ef          	jal	8000198c <myproc>
}
    80002ae6:	5908                	lw	a0,48(a0)
    80002ae8:	60a2                	ld	ra,8(sp)
    80002aea:	6402                	ld	s0,0(sp)
    80002aec:	0141                	addi	sp,sp,16
    80002aee:	8082                	ret

0000000080002af0 <sys_fork>:

uint64
sys_fork(void)
{
    80002af0:	1141                	addi	sp,sp,-16
    80002af2:	e406                	sd	ra,8(sp)
    80002af4:	e022                	sd	s0,0(sp)
    80002af6:	0800                	addi	s0,sp,16
  return kfork();
    80002af8:	9fcff0ef          	jal	80001cf4 <kfork>
}
    80002afc:	60a2                	ld	ra,8(sp)
    80002afe:	6402                	ld	s0,0(sp)
    80002b00:	0141                	addi	sp,sp,16
    80002b02:	8082                	ret

0000000080002b04 <sys_wait>:

uint64
sys_wait(void)
{
    80002b04:	1101                	addi	sp,sp,-32
    80002b06:	ec06                	sd	ra,24(sp)
    80002b08:	e822                	sd	s0,16(sp)
    80002b0a:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002b0c:	fe840593          	addi	a1,s0,-24
    80002b10:	4501                	li	a0,0
    80002b12:	efdff0ef          	jal	80002a0e <argaddr>
  return kwait(p);
    80002b16:	fe843503          	ld	a0,-24(s0)
    80002b1a:	f12ff0ef          	jal	8000222c <kwait>
}
    80002b1e:	60e2                	ld	ra,24(sp)
    80002b20:	6442                	ld	s0,16(sp)
    80002b22:	6105                	addi	sp,sp,32
    80002b24:	8082                	ret

0000000080002b26 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002b26:	7179                	addi	sp,sp,-48
    80002b28:	f406                	sd	ra,40(sp)
    80002b2a:	f022                	sd	s0,32(sp)
    80002b2c:	ec26                	sd	s1,24(sp)
    80002b2e:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002b30:	fd840593          	addi	a1,s0,-40
    80002b34:	4501                	li	a0,0
    80002b36:	ebdff0ef          	jal	800029f2 <argint>
  argint(1, &t);
    80002b3a:	fdc40593          	addi	a1,s0,-36
    80002b3e:	4505                	li	a0,1
    80002b40:	eb3ff0ef          	jal	800029f2 <argint>
  addr = myproc()->sz;
    80002b44:	e49fe0ef          	jal	8000198c <myproc>
    80002b48:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002b4a:	fdc42703          	lw	a4,-36(s0)
    80002b4e:	4785                	li	a5,1
    80002b50:	02f70763          	beq	a4,a5,80002b7e <sys_sbrk+0x58>
    80002b54:	fd842783          	lw	a5,-40(s0)
    80002b58:	0207c363          	bltz	a5,80002b7e <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002b5c:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80002b5e:	02000737          	lui	a4,0x2000
    80002b62:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002b64:	0736                	slli	a4,a4,0xd
    80002b66:	02f76a63          	bltu	a4,a5,80002b9a <sys_sbrk+0x74>
    80002b6a:	0297e863          	bltu	a5,s1,80002b9a <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002b6e:	e1ffe0ef          	jal	8000198c <myproc>
    80002b72:	fd842703          	lw	a4,-40(s0)
    80002b76:	653c                	ld	a5,72(a0)
    80002b78:	97ba                	add	a5,a5,a4
    80002b7a:	e53c                	sd	a5,72(a0)
    80002b7c:	a039                	j	80002b8a <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80002b7e:	fd842503          	lw	a0,-40(s0)
    80002b82:	910ff0ef          	jal	80001c92 <growproc>
    80002b86:	00054863          	bltz	a0,80002b96 <sys_sbrk+0x70>
  }
  return addr;
}
    80002b8a:	8526                	mv	a0,s1
    80002b8c:	70a2                	ld	ra,40(sp)
    80002b8e:	7402                	ld	s0,32(sp)
    80002b90:	64e2                	ld	s1,24(sp)
    80002b92:	6145                	addi	sp,sp,48
    80002b94:	8082                	ret
      return -1;
    80002b96:	54fd                	li	s1,-1
    80002b98:	bfcd                	j	80002b8a <sys_sbrk+0x64>
      return -1;
    80002b9a:	54fd                	li	s1,-1
    80002b9c:	b7fd                	j	80002b8a <sys_sbrk+0x64>

0000000080002b9e <sys_pause>:

uint64
sys_pause(void)
{
    80002b9e:	7139                	addi	sp,sp,-64
    80002ba0:	fc06                	sd	ra,56(sp)
    80002ba2:	f822                	sd	s0,48(sp)
    80002ba4:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002ba6:	fcc40593          	addi	a1,s0,-52
    80002baa:	4501                	li	a0,0
    80002bac:	e47ff0ef          	jal	800029f2 <argint>
  if (n < 0)
    80002bb0:	fcc42783          	lw	a5,-52(s0)
    80002bb4:	0807c063          	bltz	a5,80002c34 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002bb8:	00015517          	auipc	a0,0x15
    80002bbc:	7a050513          	addi	a0,a0,1952 # 80018358 <tickslock>
    80002bc0:	8acfe0ef          	jal	80000c6c <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80002bc4:	fcc42783          	lw	a5,-52(s0)
    80002bc8:	cbb9                	beqz	a5,80002c1e <sys_pause+0x80>
    80002bca:	f426                	sd	s1,40(sp)
    80002bcc:	f04a                	sd	s2,32(sp)
    80002bce:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002bd0:	00008997          	auipc	s3,0x8
    80002bd4:	8589a983          	lw	s3,-1960(s3) # 8000a428 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002bd8:	00008917          	auipc	s2,0x8
    80002bdc:	85090913          	addi	s2,s2,-1968 # 8000a428 <ticks>
    release(&tickslock);
    80002be0:	00015497          	auipc	s1,0x15
    80002be4:	77848493          	addi	s1,s1,1912 # 80018358 <tickslock>
    if (killed(myproc())) {
    80002be8:	da5fe0ef          	jal	8000198c <myproc>
    80002bec:	e16ff0ef          	jal	80002202 <killed>
    80002bf0:	e529                	bnez	a0,80002c3a <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002bf2:	854a                	mv	a0,s2
    80002bf4:	bb0ff0ef          	jal	80001fa4 <sleep_prepare>
    release(&tickslock);
    80002bf8:	8526                	mv	a0,s1
    80002bfa:	8fafe0ef          	jal	80000cf4 <release>
    sleep();
    80002bfe:	be2ff0ef          	jal	80001fe0 <sleep>
    acquire(&tickslock);
    80002c02:	8526                	mv	a0,s1
    80002c04:	868fe0ef          	jal	80000c6c <acquire>
  while (ticks - ticks0 < n) {
    80002c08:	00092783          	lw	a5,0(s2)
    80002c0c:	413787bb          	subw	a5,a5,s3
    80002c10:	fcc42703          	lw	a4,-52(s0)
    80002c14:	fce7eae3          	bltu	a5,a4,80002be8 <sys_pause+0x4a>
    80002c18:	74a2                	ld	s1,40(sp)
    80002c1a:	7902                	ld	s2,32(sp)
    80002c1c:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002c1e:	00015517          	auipc	a0,0x15
    80002c22:	73a50513          	addi	a0,a0,1850 # 80018358 <tickslock>
    80002c26:	8cefe0ef          	jal	80000cf4 <release>
  return 0;
    80002c2a:	4501                	li	a0,0
}
    80002c2c:	70e2                	ld	ra,56(sp)
    80002c2e:	7442                	ld	s0,48(sp)
    80002c30:	6121                	addi	sp,sp,64
    80002c32:	8082                	ret
    n = 0;
    80002c34:	fc042623          	sw	zero,-52(s0)
    80002c38:	b741                	j	80002bb8 <sys_pause+0x1a>
      release(&tickslock);
    80002c3a:	00015517          	auipc	a0,0x15
    80002c3e:	71e50513          	addi	a0,a0,1822 # 80018358 <tickslock>
    80002c42:	8b2fe0ef          	jal	80000cf4 <release>
      return -1;
    80002c46:	557d                	li	a0,-1
    80002c48:	74a2                	ld	s1,40(sp)
    80002c4a:	7902                	ld	s2,32(sp)
    80002c4c:	69e2                	ld	s3,24(sp)
    80002c4e:	bff9                	j	80002c2c <sys_pause+0x8e>

0000000080002c50 <sys_kill>:

uint64
sys_kill(void)
{
    80002c50:	1101                	addi	sp,sp,-32
    80002c52:	ec06                	sd	ra,24(sp)
    80002c54:	e822                	sd	s0,16(sp)
    80002c56:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002c58:	fec40593          	addi	a1,s0,-20
    80002c5c:	4501                	li	a0,0
    80002c5e:	d95ff0ef          	jal	800029f2 <argint>
  return kkill(pid);
    80002c62:	fec42503          	lw	a0,-20(s0)
    80002c66:	d0cff0ef          	jal	80002172 <kkill>
}
    80002c6a:	60e2                	ld	ra,24(sp)
    80002c6c:	6442                	ld	s0,16(sp)
    80002c6e:	6105                	addi	sp,sp,32
    80002c70:	8082                	ret

0000000080002c72 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002c72:	1101                	addi	sp,sp,-32
    80002c74:	ec06                	sd	ra,24(sp)
    80002c76:	e822                	sd	s0,16(sp)
    80002c78:	e426                	sd	s1,8(sp)
    80002c7a:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002c7c:	00015517          	auipc	a0,0x15
    80002c80:	6dc50513          	addi	a0,a0,1756 # 80018358 <tickslock>
    80002c84:	fe9fd0ef          	jal	80000c6c <acquire>
  xticks = ticks;
    80002c88:	00007797          	auipc	a5,0x7
    80002c8c:	7a07a783          	lw	a5,1952(a5) # 8000a428 <ticks>
    80002c90:	84be                	mv	s1,a5
  release(&tickslock);
    80002c92:	00015517          	auipc	a0,0x15
    80002c96:	6c650513          	addi	a0,a0,1734 # 80018358 <tickslock>
    80002c9a:	85afe0ef          	jal	80000cf4 <release>
  return xticks;
}
    80002c9e:	02049513          	slli	a0,s1,0x20
    80002ca2:	9101                	srli	a0,a0,0x20
    80002ca4:	60e2                	ld	ra,24(sp)
    80002ca6:	6442                	ld	s0,16(sp)
    80002ca8:	64a2                	ld	s1,8(sp)
    80002caa:	6105                	addi	sp,sp,32
    80002cac:	8082                	ret

0000000080002cae <sys_getmeminfo>:

// Syscall: int getmeminfo(struct meminfo *dst)
uint64
sys_getmeminfo(void)
{
    80002cae:	715d                	addi	sp,sp,-80
    80002cb0:	e486                	sd	ra,72(sp)
    80002cb2:	e0a2                	sd	s0,64(sp)
    80002cb4:	fc26                	sd	s1,56(sp)
    80002cb6:	0880                	addi	s0,sp,80
  uint64 addr;
  struct meminfo info;
  struct proc *p = myproc();
    80002cb8:	cd5fe0ef          	jal	8000198c <myproc>
    80002cbc:	84aa                	mv	s1,a0

  // Obtiene la direccion virtual del puntero pasado por el usuario
  argaddr(0, &addr);
    80002cbe:	fd840593          	addi	a1,s0,-40
    80002cc2:	4501                	li	a0,0
    80002cc4:	d4bff0ef          	jal	80002a0e <argaddr>

  // Validacion de seguridad: rechazar puntero nulo
  if(addr == 0)
    80002cc8:	fd843783          	ld	a5,-40(s0)
    return -1;
    80002ccc:	557d                	li	a0,-1
  if(addr == 0)
    80002cce:	c3a1                	beqz	a5,80002d0e <sys_getmeminfo+0x60>

  // Llenar estructura en memoria del nucleo
  memset(&info, 0, sizeof(info));
    80002cd0:	02000613          	li	a2,32
    80002cd4:	4581                	li	a1,0
    80002cd6:	fb840513          	addi	a0,s0,-72
    80002cda:	852fe0ef          	jal	80000d2c <memset>
  info.page_size   = PGSIZE;
    80002cde:	6785                	lui	a5,0x1
    80002ce0:	faf43c23          	sd	a5,-72(s0)
  info.free_frames = kfreemem_pages();
    80002ce4:	ec5fd0ef          	jal	80000ba8 <kfreemem_pages>
    80002ce8:	fca43023          	sd	a0,-64(s0)
  info.free_bytes  = info.free_frames * PGSIZE;
    80002cec:	00c51793          	slli	a5,a0,0xc
    80002cf0:	fcf43423          	sd	a5,-56(s0)
  info.proc_sz     = p->sz;
    80002cf4:	64ac                	ld	a1,72(s1)
    80002cf6:	fcb43823          	sd	a1,-48(s0)

  // Transferencia segura nucleo -> usuario (evita desreferenciar punteros de usuario)
  if(copyout(p->pagetable, p->sz, addr, (char *)&info, sizeof(info)) < 0)
    80002cfa:	02000713          	li	a4,32
    80002cfe:	fb840693          	addi	a3,s0,-72
    80002d02:	fd843603          	ld	a2,-40(s0)
    80002d06:	68a8                	ld	a0,80(s1)
    80002d08:	8bffe0ef          	jal	800015c6 <copyout>
    80002d0c:	957d                	srai	a0,a0,0x3f
    return -1;

  return 0;
}
    80002d0e:	60a6                	ld	ra,72(sp)
    80002d10:	6406                	ld	s0,64(sp)
    80002d12:	74e2                	ld	s1,56(sp)
    80002d14:	6161                	addi	sp,sp,80
    80002d16:	8082                	ret

0000000080002d18 <sys_getprocs>:

// Syscall: int getprocs(struct procinfo *dst, int max)
uint64
sys_getprocs(void)
{
    80002d18:	1101                	addi	sp,sp,-32
    80002d1a:	ec06                	sd	ra,24(sp)
    80002d1c:	e822                	sd	s0,16(sp)
    80002d1e:	1000                	addi	s0,sp,32
  uint64 addr;
  int max;

  argaddr(0, &addr);
    80002d20:	fe840593          	addi	a1,s0,-24
    80002d24:	4501                	li	a0,0
    80002d26:	ce9ff0ef          	jal	80002a0e <argaddr>
  argint(1, &max);
    80002d2a:	fe440593          	addi	a1,s0,-28
    80002d2e:	4505                	li	a0,1
    80002d30:	cc3ff0ef          	jal	800029f2 <argint>

  if (addr == 0 || max <= 0)
    80002d34:	fe843783          	ld	a5,-24(s0)
    return -1;
    80002d38:	557d                	li	a0,-1
  if (addr == 0 || max <= 0)
    80002d3a:	cb81                	beqz	a5,80002d4a <sys_getprocs+0x32>
    80002d3c:	fe442583          	lw	a1,-28(s0)
    80002d40:	00b05563          	blez	a1,80002d4a <sys_getprocs+0x32>

  return getprocs(addr, max);
    80002d44:	853e                	mv	a0,a5
    80002d46:	f2cff0ef          	jal	80002472 <getprocs>
    80002d4a:	60e2                	ld	ra,24(sp)
    80002d4c:	6442                	ld	s0,16(sp)
    80002d4e:	6105                	addi	sp,sp,32
    80002d50:	8082                	ret

0000000080002d52 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002d52:	7179                	addi	sp,sp,-48
    80002d54:	f406                	sd	ra,40(sp)
    80002d56:	f022                	sd	s0,32(sp)
    80002d58:	ec26                	sd	s1,24(sp)
    80002d5a:	e84a                	sd	s2,16(sp)
    80002d5c:	e44e                	sd	s3,8(sp)
    80002d5e:	e052                	sd	s4,0(sp)
    80002d60:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002d62:	00004597          	auipc	a1,0x4
    80002d66:	64e58593          	addi	a1,a1,1614 # 800073b0 <etext+0x3b0>
    80002d6a:	00015517          	auipc	a0,0x15
    80002d6e:	60650513          	addi	a0,a0,1542 # 80018370 <bcache>
    80002d72:	e7bfd0ef          	jal	80000bec <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002d76:	0001d797          	auipc	a5,0x1d
    80002d7a:	5fa78793          	addi	a5,a5,1530 # 80020370 <bcache+0x8000>
    80002d7e:	0001e717          	auipc	a4,0x1e
    80002d82:	85a70713          	addi	a4,a4,-1958 # 800205d8 <bcache+0x8268>
    80002d86:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002d8a:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002d8e:	00015497          	auipc	s1,0x15
    80002d92:	5fa48493          	addi	s1,s1,1530 # 80018388 <bcache+0x18>
    b->next = bcache.head.next;
    80002d96:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002d98:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002d9a:	00004a17          	auipc	s4,0x4
    80002d9e:	61ea0a13          	addi	s4,s4,1566 # 800073b8 <etext+0x3b8>
    b->next = bcache.head.next;
    80002da2:	2b893783          	ld	a5,696(s2)
    80002da6:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002da8:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002dac:	85d2                	mv	a1,s4
    80002dae:	01048513          	addi	a0,s1,16
    80002db2:	41c010ef          	jal	800041ce <initsleeplock>
    bcache.head.next->prev = b;
    80002db6:	2b893783          	ld	a5,696(s2)
    80002dba:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002dbc:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002dc0:	45848493          	addi	s1,s1,1112
    80002dc4:	fd349fe3          	bne	s1,s3,80002da2 <binit+0x50>
  }
}
    80002dc8:	70a2                	ld	ra,40(sp)
    80002dca:	7402                	ld	s0,32(sp)
    80002dcc:	64e2                	ld	s1,24(sp)
    80002dce:	6942                	ld	s2,16(sp)
    80002dd0:	69a2                	ld	s3,8(sp)
    80002dd2:	6a02                	ld	s4,0(sp)
    80002dd4:	6145                	addi	sp,sp,48
    80002dd6:	8082                	ret

0000000080002dd8 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002dd8:	7179                	addi	sp,sp,-48
    80002dda:	f406                	sd	ra,40(sp)
    80002ddc:	f022                	sd	s0,32(sp)
    80002dde:	ec26                	sd	s1,24(sp)
    80002de0:	e84a                	sd	s2,16(sp)
    80002de2:	e44e                	sd	s3,8(sp)
    80002de4:	1800                	addi	s0,sp,48
    80002de6:	892a                	mv	s2,a0
    80002de8:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002dea:	00015517          	auipc	a0,0x15
    80002dee:	58650513          	addi	a0,a0,1414 # 80018370 <bcache>
    80002df2:	e7bfd0ef          	jal	80000c6c <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002df6:	0001e497          	auipc	s1,0x1e
    80002dfa:	8324b483          	ld	s1,-1998(s1) # 80020628 <bcache+0x82b8>
    80002dfe:	0001d797          	auipc	a5,0x1d
    80002e02:	7da78793          	addi	a5,a5,2010 # 800205d8 <bcache+0x8268>
    80002e06:	02f48b63          	beq	s1,a5,80002e3c <bread+0x64>
    80002e0a:	873e                	mv	a4,a5
    80002e0c:	a021                	j	80002e14 <bread+0x3c>
    80002e0e:	68a4                	ld	s1,80(s1)
    80002e10:	02e48663          	beq	s1,a4,80002e3c <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80002e14:	449c                	lw	a5,8(s1)
    80002e16:	ff279ce3          	bne	a5,s2,80002e0e <bread+0x36>
    80002e1a:	44dc                	lw	a5,12(s1)
    80002e1c:	ff3799e3          	bne	a5,s3,80002e0e <bread+0x36>
      b->refcnt++;
    80002e20:	40bc                	lw	a5,64(s1)
    80002e22:	2785                	addiw	a5,a5,1
    80002e24:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002e26:	00015517          	auipc	a0,0x15
    80002e2a:	54a50513          	addi	a0,a0,1354 # 80018370 <bcache>
    80002e2e:	ec7fd0ef          	jal	80000cf4 <release>
      acquiresleep(&b->lock);
    80002e32:	01048513          	addi	a0,s1,16
    80002e36:	3ce010ef          	jal	80004204 <acquiresleep>
      return b;
    80002e3a:	a889                	j	80002e8c <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002e3c:	0001d497          	auipc	s1,0x1d
    80002e40:	7e44b483          	ld	s1,2020(s1) # 80020620 <bcache+0x82b0>
    80002e44:	0001d797          	auipc	a5,0x1d
    80002e48:	79478793          	addi	a5,a5,1940 # 800205d8 <bcache+0x8268>
    80002e4c:	00f48863          	beq	s1,a5,80002e5c <bread+0x84>
    80002e50:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80002e52:	40bc                	lw	a5,64(s1)
    80002e54:	cb91                	beqz	a5,80002e68 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002e56:	64a4                	ld	s1,72(s1)
    80002e58:	fee49de3          	bne	s1,a4,80002e52 <bread+0x7a>
  panic("bget: no buffers");
    80002e5c:	00004517          	auipc	a0,0x4
    80002e60:	56450513          	addi	a0,a0,1380 # 800073c0 <etext+0x3c0>
    80002e64:	9d1fd0ef          	jal	80000834 <panic>
      b->dev = dev;
    80002e68:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002e6c:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002e70:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002e74:	4785                	li	a5,1
    80002e76:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002e78:	00015517          	auipc	a0,0x15
    80002e7c:	4f850513          	addi	a0,a0,1272 # 80018370 <bcache>
    80002e80:	e75fd0ef          	jal	80000cf4 <release>
      acquiresleep(&b->lock);
    80002e84:	01048513          	addi	a0,s1,16
    80002e88:	37c010ef          	jal	80004204 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80002e8c:	409c                	lw	a5,0(s1)
    80002e8e:	cb89                	beqz	a5,80002ea0 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002e90:	8526                	mv	a0,s1
    80002e92:	70a2                	ld	ra,40(sp)
    80002e94:	7402                	ld	s0,32(sp)
    80002e96:	64e2                	ld	s1,24(sp)
    80002e98:	6942                	ld	s2,16(sp)
    80002e9a:	69a2                	ld	s3,8(sp)
    80002e9c:	6145                	addi	sp,sp,48
    80002e9e:	8082                	ret
    virtio_disk_rw(b, 0);
    80002ea0:	4581                	li	a1,0
    80002ea2:	8526                	mv	a0,s1
    80002ea4:	4c3020ef          	jal	80005b66 <virtio_disk_rw>
    b->valid = 1;
    80002ea8:	4785                	li	a5,1
    80002eaa:	c09c                	sw	a5,0(s1)
  return b;
    80002eac:	b7d5                	j	80002e90 <bread+0xb8>

0000000080002eae <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    80002eae:	1101                	addi	sp,sp,-32
    80002eb0:	ec06                	sd	ra,24(sp)
    80002eb2:	e822                	sd	s0,16(sp)
    80002eb4:	e426                	sd	s1,8(sp)
    80002eb6:	1000                	addi	s0,sp,32
    80002eb8:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002eba:	0541                	addi	a0,a0,16
    80002ebc:	3d4010ef          	jal	80004290 <holdingsleep>
    80002ec0:	c911                	beqz	a0,80002ed4 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002ec2:	4585                	li	a1,1
    80002ec4:	8526                	mv	a0,s1
    80002ec6:	4a1020ef          	jal	80005b66 <virtio_disk_rw>
}
    80002eca:	60e2                	ld	ra,24(sp)
    80002ecc:	6442                	ld	s0,16(sp)
    80002ece:	64a2                	ld	s1,8(sp)
    80002ed0:	6105                	addi	sp,sp,32
    80002ed2:	8082                	ret
    panic("bwrite");
    80002ed4:	00004517          	auipc	a0,0x4
    80002ed8:	50450513          	addi	a0,a0,1284 # 800073d8 <etext+0x3d8>
    80002edc:	959fd0ef          	jal	80000834 <panic>

0000000080002ee0 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002ee0:	1101                	addi	sp,sp,-32
    80002ee2:	ec06                	sd	ra,24(sp)
    80002ee4:	e822                	sd	s0,16(sp)
    80002ee6:	e426                	sd	s1,8(sp)
    80002ee8:	e04a                	sd	s2,0(sp)
    80002eea:	1000                	addi	s0,sp,32
    80002eec:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002eee:	01050913          	addi	s2,a0,16
    80002ef2:	854a                	mv	a0,s2
    80002ef4:	39c010ef          	jal	80004290 <holdingsleep>
    80002ef8:	c125                	beqz	a0,80002f58 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80002efa:	854a                	mv	a0,s2
    80002efc:	35c010ef          	jal	80004258 <releasesleep>

  acquire(&bcache.lock);
    80002f00:	00015517          	auipc	a0,0x15
    80002f04:	47050513          	addi	a0,a0,1136 # 80018370 <bcache>
    80002f08:	d65fd0ef          	jal	80000c6c <acquire>
  b->refcnt--;
    80002f0c:	40bc                	lw	a5,64(s1)
    80002f0e:	37fd                	addiw	a5,a5,-1
    80002f10:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002f12:	e79d                	bnez	a5,80002f40 <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002f14:	68b8                	ld	a4,80(s1)
    80002f16:	64bc                	ld	a5,72(s1)
    80002f18:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002f1a:	68b8                	ld	a4,80(s1)
    80002f1c:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002f1e:	0001d797          	auipc	a5,0x1d
    80002f22:	45278793          	addi	a5,a5,1106 # 80020370 <bcache+0x8000>
    80002f26:	2b87b703          	ld	a4,696(a5)
    80002f2a:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002f2c:	0001d717          	auipc	a4,0x1d
    80002f30:	6ac70713          	addi	a4,a4,1708 # 800205d8 <bcache+0x8268>
    80002f34:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002f36:	2b87b703          	ld	a4,696(a5)
    80002f3a:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002f3c:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    80002f40:	00015517          	auipc	a0,0x15
    80002f44:	43050513          	addi	a0,a0,1072 # 80018370 <bcache>
    80002f48:	dadfd0ef          	jal	80000cf4 <release>
}
    80002f4c:	60e2                	ld	ra,24(sp)
    80002f4e:	6442                	ld	s0,16(sp)
    80002f50:	64a2                	ld	s1,8(sp)
    80002f52:	6902                	ld	s2,0(sp)
    80002f54:	6105                	addi	sp,sp,32
    80002f56:	8082                	ret
    panic("brelse");
    80002f58:	00004517          	auipc	a0,0x4
    80002f5c:	48850513          	addi	a0,a0,1160 # 800073e0 <etext+0x3e0>
    80002f60:	8d5fd0ef          	jal	80000834 <panic>

0000000080002f64 <bpin>:

void
bpin(struct buf *b)
{
    80002f64:	1101                	addi	sp,sp,-32
    80002f66:	ec06                	sd	ra,24(sp)
    80002f68:	e822                	sd	s0,16(sp)
    80002f6a:	e426                	sd	s1,8(sp)
    80002f6c:	1000                	addi	s0,sp,32
    80002f6e:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002f70:	00015517          	auipc	a0,0x15
    80002f74:	40050513          	addi	a0,a0,1024 # 80018370 <bcache>
    80002f78:	cf5fd0ef          	jal	80000c6c <acquire>
  b->refcnt++;
    80002f7c:	40bc                	lw	a5,64(s1)
    80002f7e:	2785                	addiw	a5,a5,1
    80002f80:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002f82:	00015517          	auipc	a0,0x15
    80002f86:	3ee50513          	addi	a0,a0,1006 # 80018370 <bcache>
    80002f8a:	d6bfd0ef          	jal	80000cf4 <release>
}
    80002f8e:	60e2                	ld	ra,24(sp)
    80002f90:	6442                	ld	s0,16(sp)
    80002f92:	64a2                	ld	s1,8(sp)
    80002f94:	6105                	addi	sp,sp,32
    80002f96:	8082                	ret

0000000080002f98 <bunpin>:

void
bunpin(struct buf *b)
{
    80002f98:	1101                	addi	sp,sp,-32
    80002f9a:	ec06                	sd	ra,24(sp)
    80002f9c:	e822                	sd	s0,16(sp)
    80002f9e:	e426                	sd	s1,8(sp)
    80002fa0:	1000                	addi	s0,sp,32
    80002fa2:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002fa4:	00015517          	auipc	a0,0x15
    80002fa8:	3cc50513          	addi	a0,a0,972 # 80018370 <bcache>
    80002fac:	cc1fd0ef          	jal	80000c6c <acquire>
  b->refcnt--;
    80002fb0:	40bc                	lw	a5,64(s1)
    80002fb2:	37fd                	addiw	a5,a5,-1
    80002fb4:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002fb6:	00015517          	auipc	a0,0x15
    80002fba:	3ba50513          	addi	a0,a0,954 # 80018370 <bcache>
    80002fbe:	d37fd0ef          	jal	80000cf4 <release>
}
    80002fc2:	60e2                	ld	ra,24(sp)
    80002fc4:	6442                	ld	s0,16(sp)
    80002fc6:	64a2                	ld	s1,8(sp)
    80002fc8:	6105                	addi	sp,sp,32
    80002fca:	8082                	ret

0000000080002fcc <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002fcc:	1101                	addi	sp,sp,-32
    80002fce:	ec06                	sd	ra,24(sp)
    80002fd0:	e822                	sd	s0,16(sp)
    80002fd2:	e426                	sd	s1,8(sp)
    80002fd4:	e04a                	sd	s2,0(sp)
    80002fd6:	1000                	addi	s0,sp,32
    80002fd8:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002fda:	00d5d79b          	srliw	a5,a1,0xd
    80002fde:	0001e597          	auipc	a1,0x1e
    80002fe2:	a6e5a583          	lw	a1,-1426(a1) # 80020a4c <sb+0x1c>
    80002fe6:	9dbd                	addw	a1,a1,a5
    80002fe8:	df1ff0ef          	jal	80002dd8 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002fec:	0074f713          	andi	a4,s1,7
    80002ff0:	4785                	li	a5,1
    80002ff2:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80002ff6:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    80002ff8:	90d9                	srli	s1,s1,0x36
    80002ffa:	00950733          	add	a4,a0,s1
    80002ffe:	05874703          	lbu	a4,88(a4)
    80003002:	00e7f6b3          	and	a3,a5,a4
    80003006:	c29d                	beqz	a3,8000302c <bfree+0x60>
    80003008:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    8000300a:	94aa                	add	s1,s1,a0
    8000300c:	fff7c793          	not	a5,a5
    80003010:	8f7d                	and	a4,a4,a5
    80003012:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003016:	080010ef          	jal	80004096 <log_write>
  brelse(bp);
    8000301a:	854a                	mv	a0,s2
    8000301c:	ec5ff0ef          	jal	80002ee0 <brelse>
}
    80003020:	60e2                	ld	ra,24(sp)
    80003022:	6442                	ld	s0,16(sp)
    80003024:	64a2                	ld	s1,8(sp)
    80003026:	6902                	ld	s2,0(sp)
    80003028:	6105                	addi	sp,sp,32
    8000302a:	8082                	ret
    panic("freeing free block");
    8000302c:	00004517          	auipc	a0,0x4
    80003030:	3bc50513          	addi	a0,a0,956 # 800073e8 <etext+0x3e8>
    80003034:	801fd0ef          	jal	80000834 <panic>

0000000080003038 <balloc>:
{
    80003038:	715d                	addi	sp,sp,-80
    8000303a:	e486                	sd	ra,72(sp)
    8000303c:	e0a2                	sd	s0,64(sp)
    8000303e:	fc26                	sd	s1,56(sp)
    80003040:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    80003042:	0001e797          	auipc	a5,0x1e
    80003046:	9f27a783          	lw	a5,-1550(a5) # 80020a34 <sb+0x4>
    8000304a:	0e078263          	beqz	a5,8000312e <balloc+0xf6>
    8000304e:	f84a                	sd	s2,48(sp)
    80003050:	f44e                	sd	s3,40(sp)
    80003052:	f052                	sd	s4,32(sp)
    80003054:	ec56                	sd	s5,24(sp)
    80003056:	e85a                	sd	s6,16(sp)
    80003058:	e45e                	sd	s7,8(sp)
    8000305a:	e062                	sd	s8,0(sp)
    8000305c:	8baa                	mv	s7,a0
    8000305e:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003060:	0001eb17          	auipc	s6,0x1e
    80003064:	9d0b0b13          	addi	s6,s6,-1584 # 80020a30 <sb>
      m = 1 << (bi % 8);
    80003068:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    8000306a:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    8000306c:	6c09                	lui	s8,0x2
    8000306e:	a09d                	j	800030d4 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    80003070:	97ca                	add	a5,a5,s2
    80003072:	8e55                	or	a2,a2,a3
    80003074:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80003078:	854a                	mv	a0,s2
    8000307a:	01c010ef          	jal	80004096 <log_write>
        brelse(bp);
    8000307e:	854a                	mv	a0,s2
    80003080:	e61ff0ef          	jal	80002ee0 <brelse>
  bp = bread(dev, bno);
    80003084:	85a6                	mv	a1,s1
    80003086:	855e                	mv	a0,s7
    80003088:	d51ff0ef          	jal	80002dd8 <bread>
    8000308c:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000308e:	40000613          	li	a2,1024
    80003092:	4581                	li	a1,0
    80003094:	05850513          	addi	a0,a0,88
    80003098:	c95fd0ef          	jal	80000d2c <memset>
  log_write(bp);
    8000309c:	854a                	mv	a0,s2
    8000309e:	7f9000ef          	jal	80004096 <log_write>
  brelse(bp);
    800030a2:	854a                	mv	a0,s2
    800030a4:	e3dff0ef          	jal	80002ee0 <brelse>
}
    800030a8:	7942                	ld	s2,48(sp)
    800030aa:	79a2                	ld	s3,40(sp)
    800030ac:	7a02                	ld	s4,32(sp)
    800030ae:	6ae2                	ld	s5,24(sp)
    800030b0:	6b42                	ld	s6,16(sp)
    800030b2:	6ba2                	ld	s7,8(sp)
    800030b4:	6c02                	ld	s8,0(sp)
}
    800030b6:	8526                	mv	a0,s1
    800030b8:	60a6                	ld	ra,72(sp)
    800030ba:	6406                	ld	s0,64(sp)
    800030bc:	74e2                	ld	s1,56(sp)
    800030be:	6161                	addi	sp,sp,80
    800030c0:	8082                	ret
    brelse(bp);
    800030c2:	854a                	mv	a0,s2
    800030c4:	e1dff0ef          	jal	80002ee0 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    800030c8:	015c0abb          	addw	s5,s8,s5
    800030cc:	004b2783          	lw	a5,4(s6)
    800030d0:	04faf863          	bgeu	s5,a5,80003120 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    800030d4:	40dad59b          	sraiw	a1,s5,0xd
    800030d8:	01cb2783          	lw	a5,28(s6)
    800030dc:	9dbd                	addw	a1,a1,a5
    800030de:	855e                	mv	a0,s7
    800030e0:	cf9ff0ef          	jal	80002dd8 <bread>
    800030e4:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800030e6:	004b2503          	lw	a0,4(s6)
    800030ea:	84d6                	mv	s1,s5
    800030ec:	4701                	li	a4,0
    800030ee:	fca4fae3          	bgeu	s1,a0,800030c2 <balloc+0x8a>
      m = 1 << (bi % 8);
    800030f2:	00777693          	andi	a3,a4,7
    800030f6:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    800030fa:	41f7579b          	sraiw	a5,a4,0x1f
    800030fe:	01d7d79b          	srliw	a5,a5,0x1d
    80003102:	9fb9                	addw	a5,a5,a4
    80003104:	4037d79b          	sraiw	a5,a5,0x3
    80003108:	00f90633          	add	a2,s2,a5
    8000310c:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    80003110:	00c6f5b3          	and	a1,a3,a2
    80003114:	ddb1                	beqz	a1,80003070 <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003116:	2705                	addiw	a4,a4,1
    80003118:	2485                	addiw	s1,s1,1
    8000311a:	fd471ae3          	bne	a4,s4,800030ee <balloc+0xb6>
    8000311e:	b755                	j	800030c2 <balloc+0x8a>
    80003120:	7942                	ld	s2,48(sp)
    80003122:	79a2                	ld	s3,40(sp)
    80003124:	7a02                	ld	s4,32(sp)
    80003126:	6ae2                	ld	s5,24(sp)
    80003128:	6b42                	ld	s6,16(sp)
    8000312a:	6ba2                	ld	s7,8(sp)
    8000312c:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    8000312e:	00004517          	auipc	a0,0x4
    80003132:	2d250513          	addi	a0,a0,722 # 80007400 <etext+0x400>
    80003136:	bd4fd0ef          	jal	8000050a <printk>
  return 0;
    8000313a:	4481                	li	s1,0
    8000313c:	bfad                	j	800030b6 <balloc+0x7e>

000000008000313e <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    8000313e:	7179                	addi	sp,sp,-48
    80003140:	f406                	sd	ra,40(sp)
    80003142:	f022                	sd	s0,32(sp)
    80003144:	ec26                	sd	s1,24(sp)
    80003146:	e84a                	sd	s2,16(sp)
    80003148:	e44e                	sd	s3,8(sp)
    8000314a:	1800                	addi	s0,sp,48
    8000314c:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    8000314e:	47ad                	li	a5,11
    80003150:	02b7e363          	bltu	a5,a1,80003176 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    80003154:	02059793          	slli	a5,a1,0x20
    80003158:	01e7d593          	srli	a1,a5,0x1e
    8000315c:	00b509b3          	add	s3,a0,a1
    80003160:	0509a483          	lw	s1,80(s3)
    80003164:	e0b5                	bnez	s1,800031c8 <bmap+0x8a>
      addr = balloc(ip->dev);
    80003166:	4108                	lw	a0,0(a0)
    80003168:	ed1ff0ef          	jal	80003038 <balloc>
    8000316c:	84aa                	mv	s1,a0
      if (addr == 0)
    8000316e:	cd29                	beqz	a0,800031c8 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    80003170:	04a9a823          	sw	a0,80(s3)
    80003174:	a891                	j	800031c8 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003176:	ff45879b          	addiw	a5,a1,-12
    8000317a:	873e                	mv	a4,a5
    8000317c:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    8000317e:	0ff00793          	li	a5,255
    80003182:	06e7e763          	bltu	a5,a4,800031f0 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80003186:	08052483          	lw	s1,128(a0)
    8000318a:	e891                	bnez	s1,8000319e <bmap+0x60>
      addr = balloc(ip->dev);
    8000318c:	4108                	lw	a0,0(a0)
    8000318e:	eabff0ef          	jal	80003038 <balloc>
    80003192:	84aa                	mv	s1,a0
      if (addr == 0)
    80003194:	c915                	beqz	a0,800031c8 <bmap+0x8a>
    80003196:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003198:	08a92023          	sw	a0,128(s2)
    8000319c:	a011                	j	800031a0 <bmap+0x62>
    8000319e:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800031a0:	85a6                	mv	a1,s1
    800031a2:	00092503          	lw	a0,0(s2)
    800031a6:	c33ff0ef          	jal	80002dd8 <bread>
    800031aa:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    800031ac:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    800031b0:	02099713          	slli	a4,s3,0x20
    800031b4:	01e75593          	srli	a1,a4,0x1e
    800031b8:	97ae                	add	a5,a5,a1
    800031ba:	89be                	mv	s3,a5
    800031bc:	4384                	lw	s1,0(a5)
    800031be:	cc89                	beqz	s1,800031d8 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    800031c0:	8552                	mv	a0,s4
    800031c2:	d1fff0ef          	jal	80002ee0 <brelse>
    return addr;
    800031c6:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    800031c8:	8526                	mv	a0,s1
    800031ca:	70a2                	ld	ra,40(sp)
    800031cc:	7402                	ld	s0,32(sp)
    800031ce:	64e2                	ld	s1,24(sp)
    800031d0:	6942                	ld	s2,16(sp)
    800031d2:	69a2                	ld	s3,8(sp)
    800031d4:	6145                	addi	sp,sp,48
    800031d6:	8082                	ret
      addr = balloc(ip->dev);
    800031d8:	00092503          	lw	a0,0(s2)
    800031dc:	e5dff0ef          	jal	80003038 <balloc>
    800031e0:	84aa                	mv	s1,a0
      if (addr) {
    800031e2:	dd79                	beqz	a0,800031c0 <bmap+0x82>
        a[bn] = addr;
    800031e4:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    800031e8:	8552                	mv	a0,s4
    800031ea:	6ad000ef          	jal	80004096 <log_write>
    800031ee:	bfc9                	j	800031c0 <bmap+0x82>
    800031f0:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    800031f2:	00004517          	auipc	a0,0x4
    800031f6:	22650513          	addi	a0,a0,550 # 80007418 <etext+0x418>
    800031fa:	e3afd0ef          	jal	80000834 <panic>

00000000800031fe <iget>:
{
    800031fe:	7179                	addi	sp,sp,-48
    80003200:	f406                	sd	ra,40(sp)
    80003202:	f022                	sd	s0,32(sp)
    80003204:	ec26                	sd	s1,24(sp)
    80003206:	e84a                	sd	s2,16(sp)
    80003208:	e44e                	sd	s3,8(sp)
    8000320a:	e052                	sd	s4,0(sp)
    8000320c:	1800                	addi	s0,sp,48
    8000320e:	892a                	mv	s2,a0
    80003210:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003212:	0001e517          	auipc	a0,0x1e
    80003216:	83e50513          	addi	a0,a0,-1986 # 80020a50 <itable>
    8000321a:	a53fd0ef          	jal	80000c6c <acquire>
  empty = 0;
    8000321e:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80003220:	0001e497          	auipc	s1,0x1e
    80003224:	84848493          	addi	s1,s1,-1976 # 80020a68 <itable+0x18>
    80003228:	0001f697          	auipc	a3,0x1f
    8000322c:	2d068693          	addi	a3,a3,720 # 800224f8 <log>
    80003230:	a809                	j	80003242 <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    80003232:	e781                	bnez	a5,8000323a <iget+0x3c>
    80003234:	00099363          	bnez	s3,8000323a <iget+0x3c>
      empty = ip;
    80003238:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    8000323a:	08848493          	addi	s1,s1,136
    8000323e:	02d48563          	beq	s1,a3,80003268 <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80003242:	449c                	lw	a5,8(s1)
    80003244:	fef057e3          	blez	a5,80003232 <iget+0x34>
    80003248:	4098                	lw	a4,0(s1)
    8000324a:	ff2718e3          	bne	a4,s2,8000323a <iget+0x3c>
    8000324e:	40d8                	lw	a4,4(s1)
    80003250:	ff4715e3          	bne	a4,s4,8000323a <iget+0x3c>
      ip->ref++;
    80003254:	2785                	addiw	a5,a5,1
    80003256:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003258:	0001d517          	auipc	a0,0x1d
    8000325c:	7f850513          	addi	a0,a0,2040 # 80020a50 <itable>
    80003260:	a95fd0ef          	jal	80000cf4 <release>
      return ip;
    80003264:	89a6                	mv	s3,s1
    80003266:	a015                	j	8000328a <iget+0x8c>
  if (empty == 0)
    80003268:	02098a63          	beqz	s3,8000329c <iget+0x9e>
  ip->dev = dev;
    8000326c:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    80003270:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    80003274:	4785                	li	a5,1
    80003276:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    8000327a:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    8000327e:	0001d517          	auipc	a0,0x1d
    80003282:	7d250513          	addi	a0,a0,2002 # 80020a50 <itable>
    80003286:	a6ffd0ef          	jal	80000cf4 <release>
}
    8000328a:	854e                	mv	a0,s3
    8000328c:	70a2                	ld	ra,40(sp)
    8000328e:	7402                	ld	s0,32(sp)
    80003290:	64e2                	ld	s1,24(sp)
    80003292:	6942                	ld	s2,16(sp)
    80003294:	69a2                	ld	s3,8(sp)
    80003296:	6a02                	ld	s4,0(sp)
    80003298:	6145                	addi	sp,sp,48
    8000329a:	8082                	ret
    panic("iget: no inodes");
    8000329c:	00004517          	auipc	a0,0x4
    800032a0:	19450513          	addi	a0,a0,404 # 80007430 <etext+0x430>
    800032a4:	d90fd0ef          	jal	80000834 <panic>

00000000800032a8 <iinit>:
{
    800032a8:	7179                	addi	sp,sp,-48
    800032aa:	f406                	sd	ra,40(sp)
    800032ac:	f022                	sd	s0,32(sp)
    800032ae:	ec26                	sd	s1,24(sp)
    800032b0:	e84a                	sd	s2,16(sp)
    800032b2:	e44e                	sd	s3,8(sp)
    800032b4:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800032b6:	00004597          	auipc	a1,0x4
    800032ba:	18a58593          	addi	a1,a1,394 # 80007440 <etext+0x440>
    800032be:	0001d517          	auipc	a0,0x1d
    800032c2:	79250513          	addi	a0,a0,1938 # 80020a50 <itable>
    800032c6:	927fd0ef          	jal	80000bec <initlock>
  for (i = 0; i < NINODE; i++) {
    800032ca:	0001d497          	auipc	s1,0x1d
    800032ce:	7ae48493          	addi	s1,s1,1966 # 80020a78 <itable+0x28>
    800032d2:	0001f997          	auipc	s3,0x1f
    800032d6:	23698993          	addi	s3,s3,566 # 80022508 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800032da:	00004917          	auipc	s2,0x4
    800032de:	16e90913          	addi	s2,s2,366 # 80007448 <etext+0x448>
    800032e2:	85ca                	mv	a1,s2
    800032e4:	8526                	mv	a0,s1
    800032e6:	6e9000ef          	jal	800041ce <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    800032ea:	08848493          	addi	s1,s1,136
    800032ee:	ff349ae3          	bne	s1,s3,800032e2 <iinit+0x3a>
}
    800032f2:	70a2                	ld	ra,40(sp)
    800032f4:	7402                	ld	s0,32(sp)
    800032f6:	64e2                	ld	s1,24(sp)
    800032f8:	6942                	ld	s2,16(sp)
    800032fa:	69a2                	ld	s3,8(sp)
    800032fc:	6145                	addi	sp,sp,48
    800032fe:	8082                	ret

0000000080003300 <ialloc>:
{
    80003300:	7139                	addi	sp,sp,-64
    80003302:	fc06                	sd	ra,56(sp)
    80003304:	f822                	sd	s0,48(sp)
    80003306:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003308:	0001d717          	auipc	a4,0x1d
    8000330c:	73472703          	lw	a4,1844(a4) # 80020a3c <sb+0xc>
    80003310:	4785                	li	a5,1
    80003312:	06e7f063          	bgeu	a5,a4,80003372 <ialloc+0x72>
    80003316:	f426                	sd	s1,40(sp)
    80003318:	f04a                	sd	s2,32(sp)
    8000331a:	ec4e                	sd	s3,24(sp)
    8000331c:	e852                	sd	s4,16(sp)
    8000331e:	e456                	sd	s5,8(sp)
    80003320:	e05a                	sd	s6,0(sp)
    80003322:	8aaa                	mv	s5,a0
    80003324:	8b2e                	mv	s6,a1
    80003326:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    80003328:	0001da17          	auipc	s4,0x1d
    8000332c:	708a0a13          	addi	s4,s4,1800 # 80020a30 <sb>
    80003330:	00495593          	srli	a1,s2,0x4
    80003334:	018a2783          	lw	a5,24(s4)
    80003338:	9dbd                	addw	a1,a1,a5
    8000333a:	8556                	mv	a0,s5
    8000333c:	a9dff0ef          	jal	80002dd8 <bread>
    80003340:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    80003342:	05850993          	addi	s3,a0,88
    80003346:	00f97793          	andi	a5,s2,15
    8000334a:	079a                	slli	a5,a5,0x6
    8000334c:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    8000334e:	00099783          	lh	a5,0(s3)
    80003352:	cb9d                	beqz	a5,80003388 <ialloc+0x88>
    brelse(bp);
    80003354:	b8dff0ef          	jal	80002ee0 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003358:	0905                	addi	s2,s2,1
    8000335a:	00ca2703          	lw	a4,12(s4)
    8000335e:	0009079b          	sext.w	a5,s2
    80003362:	fce7e7e3          	bltu	a5,a4,80003330 <ialloc+0x30>
    80003366:	74a2                	ld	s1,40(sp)
    80003368:	7902                	ld	s2,32(sp)
    8000336a:	69e2                	ld	s3,24(sp)
    8000336c:	6a42                	ld	s4,16(sp)
    8000336e:	6aa2                	ld	s5,8(sp)
    80003370:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    80003372:	00004517          	auipc	a0,0x4
    80003376:	0de50513          	addi	a0,a0,222 # 80007450 <etext+0x450>
    8000337a:	990fd0ef          	jal	8000050a <printk>
  return 0;
    8000337e:	4501                	li	a0,0
}
    80003380:	70e2                	ld	ra,56(sp)
    80003382:	7442                	ld	s0,48(sp)
    80003384:	6121                	addi	sp,sp,64
    80003386:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003388:	04000613          	li	a2,64
    8000338c:	4581                	li	a1,0
    8000338e:	854e                	mv	a0,s3
    80003390:	99dfd0ef          	jal	80000d2c <memset>
      dip->type = type;
    80003394:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80003398:	8526                	mv	a0,s1
    8000339a:	4fd000ef          	jal	80004096 <log_write>
      brelse(bp);
    8000339e:	8526                	mv	a0,s1
    800033a0:	b41ff0ef          	jal	80002ee0 <brelse>
      return iget(dev, inum);
    800033a4:	0009059b          	sext.w	a1,s2
    800033a8:	8556                	mv	a0,s5
    800033aa:	e55ff0ef          	jal	800031fe <iget>
    800033ae:	74a2                	ld	s1,40(sp)
    800033b0:	7902                	ld	s2,32(sp)
    800033b2:	69e2                	ld	s3,24(sp)
    800033b4:	6a42                	ld	s4,16(sp)
    800033b6:	6aa2                	ld	s5,8(sp)
    800033b8:	6b02                	ld	s6,0(sp)
    800033ba:	b7d9                	j	80003380 <ialloc+0x80>

00000000800033bc <iupdate>:
{
    800033bc:	1101                	addi	sp,sp,-32
    800033be:	ec06                	sd	ra,24(sp)
    800033c0:	e822                	sd	s0,16(sp)
    800033c2:	e426                	sd	s1,8(sp)
    800033c4:	e04a                	sd	s2,0(sp)
    800033c6:	1000                	addi	s0,sp,32
    800033c8:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800033ca:	415c                	lw	a5,4(a0)
    800033cc:	0047d79b          	srliw	a5,a5,0x4
    800033d0:	0001d597          	auipc	a1,0x1d
    800033d4:	6785a583          	lw	a1,1656(a1) # 80020a48 <sb+0x18>
    800033d8:	9dbd                	addw	a1,a1,a5
    800033da:	4108                	lw	a0,0(a0)
    800033dc:	9fdff0ef          	jal	80002dd8 <bread>
    800033e0:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    800033e2:	05850793          	addi	a5,a0,88
    800033e6:	40d8                	lw	a4,4(s1)
    800033e8:	8b3d                	andi	a4,a4,15
    800033ea:	071a                	slli	a4,a4,0x6
    800033ec:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800033ee:	04449703          	lh	a4,68(s1)
    800033f2:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800033f6:	04649703          	lh	a4,70(s1)
    800033fa:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800033fe:	04849703          	lh	a4,72(s1)
    80003402:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003406:	04a49703          	lh	a4,74(s1)
    8000340a:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    8000340e:	44f8                	lw	a4,76(s1)
    80003410:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003412:	03400613          	li	a2,52
    80003416:	05048593          	addi	a1,s1,80
    8000341a:	00c78513          	addi	a0,a5,12
    8000341e:	96ffd0ef          	jal	80000d8c <memmove>
  log_write(bp);
    80003422:	854a                	mv	a0,s2
    80003424:	473000ef          	jal	80004096 <log_write>
  brelse(bp);
    80003428:	854a                	mv	a0,s2
    8000342a:	ab7ff0ef          	jal	80002ee0 <brelse>
}
    8000342e:	60e2                	ld	ra,24(sp)
    80003430:	6442                	ld	s0,16(sp)
    80003432:	64a2                	ld	s1,8(sp)
    80003434:	6902                	ld	s2,0(sp)
    80003436:	6105                	addi	sp,sp,32
    80003438:	8082                	ret

000000008000343a <idup>:
{
    8000343a:	1101                	addi	sp,sp,-32
    8000343c:	ec06                	sd	ra,24(sp)
    8000343e:	e822                	sd	s0,16(sp)
    80003440:	e426                	sd	s1,8(sp)
    80003442:	1000                	addi	s0,sp,32
    80003444:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003446:	0001d517          	auipc	a0,0x1d
    8000344a:	60a50513          	addi	a0,a0,1546 # 80020a50 <itable>
    8000344e:	81ffd0ef          	jal	80000c6c <acquire>
  ip->ref++;
    80003452:	449c                	lw	a5,8(s1)
    80003454:	2785                	addiw	a5,a5,1
    80003456:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003458:	0001d517          	auipc	a0,0x1d
    8000345c:	5f850513          	addi	a0,a0,1528 # 80020a50 <itable>
    80003460:	895fd0ef          	jal	80000cf4 <release>
}
    80003464:	8526                	mv	a0,s1
    80003466:	60e2                	ld	ra,24(sp)
    80003468:	6442                	ld	s0,16(sp)
    8000346a:	64a2                	ld	s1,8(sp)
    8000346c:	6105                	addi	sp,sp,32
    8000346e:	8082                	ret

0000000080003470 <ilock>:
{
    80003470:	1101                	addi	sp,sp,-32
    80003472:	ec06                	sd	ra,24(sp)
    80003474:	e822                	sd	s0,16(sp)
    80003476:	e426                	sd	s1,8(sp)
    80003478:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    8000347a:	cd19                	beqz	a0,80003498 <ilock+0x28>
    8000347c:	84aa                	mv	s1,a0
    8000347e:	451c                	lw	a5,8(a0)
    80003480:	00f05c63          	blez	a5,80003498 <ilock+0x28>
  acquiresleep(&ip->lock);
    80003484:	0541                	addi	a0,a0,16
    80003486:	57f000ef          	jal	80004204 <acquiresleep>
  if (ip->valid == 0) {
    8000348a:	40bc                	lw	a5,64(s1)
    8000348c:	cf89                	beqz	a5,800034a6 <ilock+0x36>
}
    8000348e:	60e2                	ld	ra,24(sp)
    80003490:	6442                	ld	s0,16(sp)
    80003492:	64a2                	ld	s1,8(sp)
    80003494:	6105                	addi	sp,sp,32
    80003496:	8082                	ret
    80003498:	e04a                	sd	s2,0(sp)
    panic("ilock");
    8000349a:	00004517          	auipc	a0,0x4
    8000349e:	fce50513          	addi	a0,a0,-50 # 80007468 <etext+0x468>
    800034a2:	b92fd0ef          	jal	80000834 <panic>
    800034a6:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800034a8:	40dc                	lw	a5,4(s1)
    800034aa:	0047d79b          	srliw	a5,a5,0x4
    800034ae:	0001d597          	auipc	a1,0x1d
    800034b2:	59a5a583          	lw	a1,1434(a1) # 80020a48 <sb+0x18>
    800034b6:	9dbd                	addw	a1,a1,a5
    800034b8:	4088                	lw	a0,0(s1)
    800034ba:	91fff0ef          	jal	80002dd8 <bread>
    800034be:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    800034c0:	05850593          	addi	a1,a0,88
    800034c4:	40dc                	lw	a5,4(s1)
    800034c6:	8bbd                	andi	a5,a5,15
    800034c8:	079a                	slli	a5,a5,0x6
    800034ca:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800034cc:	00059783          	lh	a5,0(a1)
    800034d0:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800034d4:	00259783          	lh	a5,2(a1)
    800034d8:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800034dc:	00459783          	lh	a5,4(a1)
    800034e0:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800034e4:	00659783          	lh	a5,6(a1)
    800034e8:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800034ec:	459c                	lw	a5,8(a1)
    800034ee:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800034f0:	03400613          	li	a2,52
    800034f4:	05b1                	addi	a1,a1,12
    800034f6:	05048513          	addi	a0,s1,80
    800034fa:	893fd0ef          	jal	80000d8c <memmove>
    brelse(bp);
    800034fe:	854a                	mv	a0,s2
    80003500:	9e1ff0ef          	jal	80002ee0 <brelse>
    ip->valid = 1;
    80003504:	4785                	li	a5,1
    80003506:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    80003508:	04449783          	lh	a5,68(s1)
    8000350c:	c399                	beqz	a5,80003512 <ilock+0xa2>
    8000350e:	6902                	ld	s2,0(sp)
    80003510:	bfbd                	j	8000348e <ilock+0x1e>
      panic("ilock: no type");
    80003512:	00004517          	auipc	a0,0x4
    80003516:	f5e50513          	addi	a0,a0,-162 # 80007470 <etext+0x470>
    8000351a:	b1afd0ef          	jal	80000834 <panic>

000000008000351e <iunlock>:
{
    8000351e:	1101                	addi	sp,sp,-32
    80003520:	ec06                	sd	ra,24(sp)
    80003522:	e822                	sd	s0,16(sp)
    80003524:	e426                	sd	s1,8(sp)
    80003526:	e04a                	sd	s2,0(sp)
    80003528:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    8000352a:	c505                	beqz	a0,80003552 <iunlock+0x34>
    8000352c:	84aa                	mv	s1,a0
    8000352e:	01050913          	addi	s2,a0,16
    80003532:	854a                	mv	a0,s2
    80003534:	55d000ef          	jal	80004290 <holdingsleep>
    80003538:	cd09                	beqz	a0,80003552 <iunlock+0x34>
    8000353a:	449c                	lw	a5,8(s1)
    8000353c:	00f05b63          	blez	a5,80003552 <iunlock+0x34>
  releasesleep(&ip->lock);
    80003540:	854a                	mv	a0,s2
    80003542:	517000ef          	jal	80004258 <releasesleep>
}
    80003546:	60e2                	ld	ra,24(sp)
    80003548:	6442                	ld	s0,16(sp)
    8000354a:	64a2                	ld	s1,8(sp)
    8000354c:	6902                	ld	s2,0(sp)
    8000354e:	6105                	addi	sp,sp,32
    80003550:	8082                	ret
    panic("iunlock");
    80003552:	00004517          	auipc	a0,0x4
    80003556:	f2e50513          	addi	a0,a0,-210 # 80007480 <etext+0x480>
    8000355a:	adafd0ef          	jal	80000834 <panic>

000000008000355e <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    8000355e:	7179                	addi	sp,sp,-48
    80003560:	f406                	sd	ra,40(sp)
    80003562:	f022                	sd	s0,32(sp)
    80003564:	ec26                	sd	s1,24(sp)
    80003566:	e84a                	sd	s2,16(sp)
    80003568:	e44e                	sd	s3,8(sp)
    8000356a:	1800                	addi	s0,sp,48
    8000356c:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    8000356e:	05050493          	addi	s1,a0,80
    80003572:	08050913          	addi	s2,a0,128
    80003576:	a021                	j	8000357e <itrunc+0x20>
    80003578:	0491                	addi	s1,s1,4
    8000357a:	01248b63          	beq	s1,s2,80003590 <itrunc+0x32>
    if (ip->addrs[i]) {
    8000357e:	408c                	lw	a1,0(s1)
    80003580:	dde5                	beqz	a1,80003578 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003582:	0009a503          	lw	a0,0(s3)
    80003586:	a47ff0ef          	jal	80002fcc <bfree>
      ip->addrs[i] = 0;
    8000358a:	0004a023          	sw	zero,0(s1)
    8000358e:	b7ed                	j	80003578 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    80003590:	0809a583          	lw	a1,128(s3)
    80003594:	ed89                	bnez	a1,800035ae <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003596:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    8000359a:	854e                	mv	a0,s3
    8000359c:	e21ff0ef          	jal	800033bc <iupdate>
}
    800035a0:	70a2                	ld	ra,40(sp)
    800035a2:	7402                	ld	s0,32(sp)
    800035a4:	64e2                	ld	s1,24(sp)
    800035a6:	6942                	ld	s2,16(sp)
    800035a8:	69a2                	ld	s3,8(sp)
    800035aa:	6145                	addi	sp,sp,48
    800035ac:	8082                	ret
    800035ae:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    800035b0:	0009a503          	lw	a0,0(s3)
    800035b4:	825ff0ef          	jal	80002dd8 <bread>
    800035b8:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    800035ba:	05850493          	addi	s1,a0,88
    800035be:	45850913          	addi	s2,a0,1112
    800035c2:	a021                	j	800035ca <itrunc+0x6c>
    800035c4:	0491                	addi	s1,s1,4
    800035c6:	01248963          	beq	s1,s2,800035d8 <itrunc+0x7a>
      if (a[j])
    800035ca:	408c                	lw	a1,0(s1)
    800035cc:	dde5                	beqz	a1,800035c4 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    800035ce:	0009a503          	lw	a0,0(s3)
    800035d2:	9fbff0ef          	jal	80002fcc <bfree>
    800035d6:	b7fd                	j	800035c4 <itrunc+0x66>
    brelse(bp);
    800035d8:	8552                	mv	a0,s4
    800035da:	907ff0ef          	jal	80002ee0 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    800035de:	0809a583          	lw	a1,128(s3)
    800035e2:	0009a503          	lw	a0,0(s3)
    800035e6:	9e7ff0ef          	jal	80002fcc <bfree>
    ip->addrs[NDIRECT] = 0;
    800035ea:	0809a023          	sw	zero,128(s3)
    800035ee:	6a02                	ld	s4,0(sp)
    800035f0:	b75d                	j	80003596 <itrunc+0x38>

00000000800035f2 <iput>:
{
    800035f2:	7179                	addi	sp,sp,-48
    800035f4:	f406                	sd	ra,40(sp)
    800035f6:	f022                	sd	s0,32(sp)
    800035f8:	ec26                	sd	s1,24(sp)
    800035fa:	1800                	addi	s0,sp,48
    800035fc:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800035fe:	0001d517          	auipc	a0,0x1d
    80003602:	45250513          	addi	a0,a0,1106 # 80020a50 <itable>
    80003606:	e66fd0ef          	jal	80000c6c <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    8000360a:	449c                	lw	a5,8(s1)
    8000360c:	4705                	li	a4,1
    8000360e:	00e78f63          	beq	a5,a4,8000362c <iput+0x3a>
  ip->ref--;
    80003612:	37fd                	addiw	a5,a5,-1
    80003614:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003616:	0001d517          	auipc	a0,0x1d
    8000361a:	43a50513          	addi	a0,a0,1082 # 80020a50 <itable>
    8000361e:	ed6fd0ef          	jal	80000cf4 <release>
}
    80003622:	70a2                	ld	ra,40(sp)
    80003624:	7402                	ld	s0,32(sp)
    80003626:	64e2                	ld	s1,24(sp)
    80003628:	6145                	addi	sp,sp,48
    8000362a:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    8000362c:	40b8                	lw	a4,64(s1)
    8000362e:	d375                	beqz	a4,80003612 <iput+0x20>
    80003630:	e84a                	sd	s2,16(sp)
    80003632:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    80003634:	0004aa03          	lw	s4,0(s1)
    80003638:	0044a903          	lw	s2,4(s1)
  if (last) {
    8000363c:	04a49703          	lh	a4,74(s1)
    80003640:	ef3d                	bnez	a4,800036be <iput+0xcc>
    80003642:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    80003644:	01048793          	addi	a5,s1,16
    80003648:	89be                	mv	s3,a5
    8000364a:	853e                	mv	a0,a5
    8000364c:	3b9000ef          	jal	80004204 <acquiresleep>
    release(&itable.lock);
    80003650:	0001d517          	auipc	a0,0x1d
    80003654:	40050513          	addi	a0,a0,1024 # 80020a50 <itable>
    80003658:	e9cfd0ef          	jal	80000cf4 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    8000365c:	8526                	mv	a0,s1
    8000365e:	f01ff0ef          	jal	8000355e <itrunc>
    ip->valid = 0;
    80003662:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003666:	854e                	mv	a0,s3
    80003668:	3f1000ef          	jal	80004258 <releasesleep>
    acquire(&itable.lock);
    8000366c:	0001d517          	auipc	a0,0x1d
    80003670:	3e450513          	addi	a0,a0,996 # 80020a50 <itable>
    80003674:	df8fd0ef          	jal	80000c6c <acquire>
  ip->ref--;
    80003678:	449c                	lw	a5,8(s1)
    8000367a:	37fd                	addiw	a5,a5,-1
    8000367c:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000367e:	0001d517          	auipc	a0,0x1d
    80003682:	3d250513          	addi	a0,a0,978 # 80020a50 <itable>
    80003686:	e6efd0ef          	jal	80000cf4 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000368a:	0049579b          	srliw	a5,s2,0x4
    8000368e:	0001d597          	auipc	a1,0x1d
    80003692:	3ba5a583          	lw	a1,954(a1) # 80020a48 <sb+0x18>
    80003696:	9dbd                	addw	a1,a1,a5
    80003698:	8552                	mv	a0,s4
    8000369a:	f3eff0ef          	jal	80002dd8 <bread>
    8000369e:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800036a0:	00f97793          	andi	a5,s2,15
  dip->type = 0;
    800036a4:	079a                	slli	a5,a5,0x6
    800036a6:	97aa                	add	a5,a5,a0
    800036a8:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    800036ac:	1eb000ef          	jal	80004096 <log_write>
  brelse(bp);
    800036b0:	8526                	mv	a0,s1
    800036b2:	82fff0ef          	jal	80002ee0 <brelse>
}
    800036b6:	6942                	ld	s2,16(sp)
    800036b8:	69a2                	ld	s3,8(sp)
    800036ba:	6a02                	ld	s4,0(sp)
    800036bc:	b79d                	j	80003622 <iput+0x30>
    800036be:	6942                	ld	s2,16(sp)
    800036c0:	6a02                	ld	s4,0(sp)
    800036c2:	bf81                	j	80003612 <iput+0x20>

00000000800036c4 <iunlockput>:
{
    800036c4:	1101                	addi	sp,sp,-32
    800036c6:	ec06                	sd	ra,24(sp)
    800036c8:	e822                	sd	s0,16(sp)
    800036ca:	e426                	sd	s1,8(sp)
    800036cc:	1000                	addi	s0,sp,32
    800036ce:	84aa                	mv	s1,a0
  iunlock(ip);
    800036d0:	e4fff0ef          	jal	8000351e <iunlock>
  iput(ip);
    800036d4:	8526                	mv	a0,s1
    800036d6:	f1dff0ef          	jal	800035f2 <iput>
}
    800036da:	60e2                	ld	ra,24(sp)
    800036dc:	6442                	ld	s0,16(sp)
    800036de:	64a2                	ld	s1,8(sp)
    800036e0:	6105                	addi	sp,sp,32
    800036e2:	8082                	ret

00000000800036e4 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800036e4:	0001d717          	auipc	a4,0x1d
    800036e8:	35872703          	lw	a4,856(a4) # 80020a3c <sb+0xc>
    800036ec:	4785                	li	a5,1
    800036ee:	0ae7fe63          	bgeu	a5,a4,800037aa <ireclaim+0xc6>
{
    800036f2:	7139                	addi	sp,sp,-64
    800036f4:	fc06                	sd	ra,56(sp)
    800036f6:	f822                	sd	s0,48(sp)
    800036f8:	f426                	sd	s1,40(sp)
    800036fa:	f04a                	sd	s2,32(sp)
    800036fc:	ec4e                	sd	s3,24(sp)
    800036fe:	e852                	sd	s4,16(sp)
    80003700:	e456                	sd	s5,8(sp)
    80003702:	e05a                	sd	s6,0(sp)
    80003704:	0080                	addi	s0,sp,64
    80003706:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003708:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000370a:	0001da17          	auipc	s4,0x1d
    8000370e:	326a0a13          	addi	s4,s4,806 # 80020a30 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    80003712:	00004b17          	auipc	s6,0x4
    80003716:	d76b0b13          	addi	s6,s6,-650 # 80007488 <etext+0x488>
    8000371a:	a099                	j	80003760 <ireclaim+0x7c>
    8000371c:	85ce                	mv	a1,s3
    8000371e:	855a                	mv	a0,s6
    80003720:	debfc0ef          	jal	8000050a <printk>
      ip = iget(dev, inum);
    80003724:	85ce                	mv	a1,s3
    80003726:	8556                	mv	a0,s5
    80003728:	ad7ff0ef          	jal	800031fe <iget>
    8000372c:	89aa                	mv	s3,a0
    brelse(bp);
    8000372e:	854a                	mv	a0,s2
    80003730:	fb0ff0ef          	jal	80002ee0 <brelse>
    if (ip) {
    80003734:	00098f63          	beqz	s3,80003752 <ireclaim+0x6e>
      begin_op();
    80003738:	7b0000ef          	jal	80003ee8 <begin_op>
      ilock(ip);
    8000373c:	854e                	mv	a0,s3
    8000373e:	d33ff0ef          	jal	80003470 <ilock>
      iunlock(ip);
    80003742:	854e                	mv	a0,s3
    80003744:	ddbff0ef          	jal	8000351e <iunlock>
      iput(ip);
    80003748:	854e                	mv	a0,s3
    8000374a:	ea9ff0ef          	jal	800035f2 <iput>
      end_op();
    8000374e:	027000ef          	jal	80003f74 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003752:	0485                	addi	s1,s1,1
    80003754:	00ca2703          	lw	a4,12(s4)
    80003758:	0004879b          	sext.w	a5,s1
    8000375c:	02e7fd63          	bgeu	a5,a4,80003796 <ireclaim+0xb2>
    80003760:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003764:	0044d593          	srli	a1,s1,0x4
    80003768:	018a2783          	lw	a5,24(s4)
    8000376c:	9dbd                	addw	a1,a1,a5
    8000376e:	8556                	mv	a0,s5
    80003770:	e68ff0ef          	jal	80002dd8 <bread>
    80003774:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003776:	05850793          	addi	a5,a0,88
    8000377a:	00f9f713          	andi	a4,s3,15
    8000377e:	071a                	slli	a4,a4,0x6
    80003780:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    80003782:	00079703          	lh	a4,0(a5)
    80003786:	c701                	beqz	a4,8000378e <ireclaim+0xaa>
    80003788:	00679783          	lh	a5,6(a5)
    8000378c:	dbc1                	beqz	a5,8000371c <ireclaim+0x38>
    brelse(bp);
    8000378e:	854a                	mv	a0,s2
    80003790:	f50ff0ef          	jal	80002ee0 <brelse>
    if (ip) {
    80003794:	bf7d                	j	80003752 <ireclaim+0x6e>
}
    80003796:	70e2                	ld	ra,56(sp)
    80003798:	7442                	ld	s0,48(sp)
    8000379a:	74a2                	ld	s1,40(sp)
    8000379c:	7902                	ld	s2,32(sp)
    8000379e:	69e2                	ld	s3,24(sp)
    800037a0:	6a42                	ld	s4,16(sp)
    800037a2:	6aa2                	ld	s5,8(sp)
    800037a4:	6b02                	ld	s6,0(sp)
    800037a6:	6121                	addi	sp,sp,64
    800037a8:	8082                	ret
    800037aa:	8082                	ret

00000000800037ac <fsinit>:
{
    800037ac:	1101                	addi	sp,sp,-32
    800037ae:	ec06                	sd	ra,24(sp)
    800037b0:	e822                	sd	s0,16(sp)
    800037b2:	e426                	sd	s1,8(sp)
    800037b4:	e04a                	sd	s2,0(sp)
    800037b6:	1000                	addi	s0,sp,32
    800037b8:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    800037ba:	4585                	li	a1,1
    800037bc:	e1cff0ef          	jal	80002dd8 <bread>
    800037c0:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    800037c2:	02000613          	li	a2,32
    800037c6:	05850593          	addi	a1,a0,88
    800037ca:	0001d517          	auipc	a0,0x1d
    800037ce:	26650513          	addi	a0,a0,614 # 80020a30 <sb>
    800037d2:	dbafd0ef          	jal	80000d8c <memmove>
  brelse(bp);
    800037d6:	8526                	mv	a0,s1
    800037d8:	f08ff0ef          	jal	80002ee0 <brelse>
  if (sb.magic != FSMAGIC)
    800037dc:	0001d717          	auipc	a4,0x1d
    800037e0:	25472703          	lw	a4,596(a4) # 80020a30 <sb>
    800037e4:	102037b7          	lui	a5,0x10203
    800037e8:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    800037ec:	02f71263          	bne	a4,a5,80003810 <fsinit+0x64>
  initlog(dev, &sb);
    800037f0:	0001d597          	auipc	a1,0x1d
    800037f4:	24058593          	addi	a1,a1,576 # 80020a30 <sb>
    800037f8:	854a                	mv	a0,s2
    800037fa:	66c000ef          	jal	80003e66 <initlog>
  ireclaim(dev);
    800037fe:	854a                	mv	a0,s2
    80003800:	ee5ff0ef          	jal	800036e4 <ireclaim>
}
    80003804:	60e2                	ld	ra,24(sp)
    80003806:	6442                	ld	s0,16(sp)
    80003808:	64a2                	ld	s1,8(sp)
    8000380a:	6902                	ld	s2,0(sp)
    8000380c:	6105                	addi	sp,sp,32
    8000380e:	8082                	ret
    panic("invalid file system");
    80003810:	00004517          	auipc	a0,0x4
    80003814:	c9850513          	addi	a0,a0,-872 # 800074a8 <etext+0x4a8>
    80003818:	81cfd0ef          	jal	80000834 <panic>

000000008000381c <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    8000381c:	1141                	addi	sp,sp,-16
    8000381e:	e406                	sd	ra,8(sp)
    80003820:	e022                	sd	s0,0(sp)
    80003822:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003824:	411c                	lw	a5,0(a0)
    80003826:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003828:	415c                	lw	a5,4(a0)
    8000382a:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    8000382c:	04451783          	lh	a5,68(a0)
    80003830:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003834:	04a51783          	lh	a5,74(a0)
    80003838:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    8000383c:	04c56783          	lwu	a5,76(a0)
    80003840:	e99c                	sd	a5,16(a1)
}
    80003842:	60a2                	ld	ra,8(sp)
    80003844:	6402                	ld	s0,0(sp)
    80003846:	0141                	addi	sp,sp,16
    80003848:	8082                	ret

000000008000384a <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    8000384a:	457c                	lw	a5,76(a0)
    8000384c:	0ed7e663          	bltu	a5,a3,80003938 <readi+0xee>
{
    80003850:	7159                	addi	sp,sp,-112
    80003852:	f486                	sd	ra,104(sp)
    80003854:	f0a2                	sd	s0,96(sp)
    80003856:	eca6                	sd	s1,88(sp)
    80003858:	e0d2                	sd	s4,64(sp)
    8000385a:	fc56                	sd	s5,56(sp)
    8000385c:	f85a                	sd	s6,48(sp)
    8000385e:	f45e                	sd	s7,40(sp)
    80003860:	1880                	addi	s0,sp,112
    80003862:	8b2a                	mv	s6,a0
    80003864:	8bae                	mv	s7,a1
    80003866:	8a32                	mv	s4,a2
    80003868:	84b6                	mv	s1,a3
    8000386a:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    8000386c:	9f35                	addw	a4,a4,a3
    return 0;
    8000386e:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003870:	0ad76b63          	bltu	a4,a3,80003926 <readi+0xdc>
    80003874:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80003876:	00e7f463          	bgeu	a5,a4,8000387e <readi+0x34>
    n = ip->size - off;
    8000387a:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    8000387e:	080a8b63          	beqz	s5,80003914 <readi+0xca>
    80003882:	e8ca                	sd	s2,80(sp)
    80003884:	f062                	sd	s8,32(sp)
    80003886:	ec66                	sd	s9,24(sp)
    80003888:	e86a                	sd	s10,16(sp)
    8000388a:	e46e                	sd	s11,8(sp)
    8000388c:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    8000388e:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003892:	5c7d                	li	s8,-1
    80003894:	a80d                	j	800038c6 <readi+0x7c>
    80003896:	020d1d93          	slli	s11,s10,0x20
    8000389a:	020ddd93          	srli	s11,s11,0x20
    8000389e:	05890613          	addi	a2,s2,88
    800038a2:	86ee                	mv	a3,s11
    800038a4:	963e                	add	a2,a2,a5
    800038a6:	85d2                	mv	a1,s4
    800038a8:	855e                	mv	a0,s7
    800038aa:	a8dfe0ef          	jal	80002336 <either_copyout>
    800038ae:	05850363          	beq	a0,s8,800038f4 <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800038b2:	854a                	mv	a0,s2
    800038b4:	e2cff0ef          	jal	80002ee0 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    800038b8:	013d09bb          	addw	s3,s10,s3
    800038bc:	009d04bb          	addw	s1,s10,s1
    800038c0:	9a6e                	add	s4,s4,s11
    800038c2:	0559f363          	bgeu	s3,s5,80003908 <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    800038c6:	00a4d59b          	srliw	a1,s1,0xa
    800038ca:	855a                	mv	a0,s6
    800038cc:	873ff0ef          	jal	8000313e <bmap>
    800038d0:	85aa                	mv	a1,a0
    if (addr == 0)
    800038d2:	c139                	beqz	a0,80003918 <readi+0xce>
    bp = bread(ip->dev, addr);
    800038d4:	000b2503          	lw	a0,0(s6)
    800038d8:	d00ff0ef          	jal	80002dd8 <bread>
    800038dc:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    800038de:	3ff4f793          	andi	a5,s1,1023
    800038e2:	40fc873b          	subw	a4,s9,a5
    800038e6:	413a86bb          	subw	a3,s5,s3
    800038ea:	8d3a                	mv	s10,a4
    800038ec:	fae6f5e3          	bgeu	a3,a4,80003896 <readi+0x4c>
    800038f0:	8d36                	mv	s10,a3
    800038f2:	b755                	j	80003896 <readi+0x4c>
      brelse(bp);
    800038f4:	854a                	mv	a0,s2
    800038f6:	deaff0ef          	jal	80002ee0 <brelse>
      tot = -1;
    800038fa:	59fd                	li	s3,-1
      break;
    800038fc:	6946                	ld	s2,80(sp)
    800038fe:	7c02                	ld	s8,32(sp)
    80003900:	6ce2                	ld	s9,24(sp)
    80003902:	6d42                	ld	s10,16(sp)
    80003904:	6da2                	ld	s11,8(sp)
    80003906:	a831                	j	80003922 <readi+0xd8>
    80003908:	6946                	ld	s2,80(sp)
    8000390a:	7c02                	ld	s8,32(sp)
    8000390c:	6ce2                	ld	s9,24(sp)
    8000390e:	6d42                	ld	s10,16(sp)
    80003910:	6da2                	ld	s11,8(sp)
    80003912:	a801                	j	80003922 <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003914:	89d6                	mv	s3,s5
    80003916:	a031                	j	80003922 <readi+0xd8>
    80003918:	6946                	ld	s2,80(sp)
    8000391a:	7c02                	ld	s8,32(sp)
    8000391c:	6ce2                	ld	s9,24(sp)
    8000391e:	6d42                	ld	s10,16(sp)
    80003920:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003922:	854e                	mv	a0,s3
    80003924:	69a6                	ld	s3,72(sp)
}
    80003926:	70a6                	ld	ra,104(sp)
    80003928:	7406                	ld	s0,96(sp)
    8000392a:	64e6                	ld	s1,88(sp)
    8000392c:	6a06                	ld	s4,64(sp)
    8000392e:	7ae2                	ld	s5,56(sp)
    80003930:	7b42                	ld	s6,48(sp)
    80003932:	7ba2                	ld	s7,40(sp)
    80003934:	6165                	addi	sp,sp,112
    80003936:	8082                	ret
    return 0;
    80003938:	4501                	li	a0,0
}
    8000393a:	8082                	ret

000000008000393c <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    8000393c:	457c                	lw	a5,76(a0)
    8000393e:	0ed7ee63          	bltu	a5,a3,80003a3a <writei+0xfe>
{
    80003942:	7159                	addi	sp,sp,-112
    80003944:	f486                	sd	ra,104(sp)
    80003946:	f0a2                	sd	s0,96(sp)
    80003948:	e8ca                	sd	s2,80(sp)
    8000394a:	e0d2                	sd	s4,64(sp)
    8000394c:	fc56                	sd	s5,56(sp)
    8000394e:	f85a                	sd	s6,48(sp)
    80003950:	f45e                	sd	s7,40(sp)
    80003952:	1880                	addi	s0,sp,112
    80003954:	8aaa                	mv	s5,a0
    80003956:	8bae                	mv	s7,a1
    80003958:	8a32                	mv	s4,a2
    8000395a:	8936                	mv	s2,a3
    8000395c:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    8000395e:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003962:	00043737          	lui	a4,0x43
    80003966:	0cf76c63          	bltu	a4,a5,80003a3e <writei+0x102>
    8000396a:	0cd7ea63          	bltu	a5,a3,80003a3e <writei+0x102>
    8000396e:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003970:	0a0b0d63          	beqz	s6,80003a2a <writei+0xee>
    80003974:	eca6                	sd	s1,88(sp)
    80003976:	f062                	sd	s8,32(sp)
    80003978:	ec66                	sd	s9,24(sp)
    8000397a:	e86a                	sd	s10,16(sp)
    8000397c:	e46e                	sd	s11,8(sp)
    8000397e:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003980:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003984:	5c7d                	li	s8,-1
    80003986:	a825                	j	800039be <writei+0x82>
    80003988:	020d1d93          	slli	s11,s10,0x20
    8000398c:	020ddd93          	srli	s11,s11,0x20
    80003990:	05848513          	addi	a0,s1,88
    80003994:	86ee                	mv	a3,s11
    80003996:	8652                	mv	a2,s4
    80003998:	85de                	mv	a1,s7
    8000399a:	953e                	add	a0,a0,a5
    8000399c:	9e7fe0ef          	jal	80002382 <either_copyin>
    800039a0:	05850663          	beq	a0,s8,800039ec <writei+0xb0>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    800039a4:	8526                	mv	a0,s1
    800039a6:	6f0000ef          	jal	80004096 <log_write>
    brelse(bp);
    800039aa:	8526                	mv	a0,s1
    800039ac:	d34ff0ef          	jal	80002ee0 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    800039b0:	013d09bb          	addw	s3,s10,s3
    800039b4:	012d093b          	addw	s2,s10,s2
    800039b8:	9a6e                	add	s4,s4,s11
    800039ba:	0369ff63          	bgeu	s3,s6,800039f8 <writei+0xbc>
    uint addr = bmap(ip, off / BSIZE);
    800039be:	00a9559b          	srliw	a1,s2,0xa
    800039c2:	8556                	mv	a0,s5
    800039c4:	f7aff0ef          	jal	8000313e <bmap>
    800039c8:	85aa                	mv	a1,a0
    if (addr == 0)
    800039ca:	c51d                	beqz	a0,800039f8 <writei+0xbc>
    bp = bread(ip->dev, addr);
    800039cc:	000aa503          	lw	a0,0(s5)
    800039d0:	c08ff0ef          	jal	80002dd8 <bread>
    800039d4:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    800039d6:	3ff97793          	andi	a5,s2,1023
    800039da:	40fc873b          	subw	a4,s9,a5
    800039de:	413b06bb          	subw	a3,s6,s3
    800039e2:	8d3a                	mv	s10,a4
    800039e4:	fae6f2e3          	bgeu	a3,a4,80003988 <writei+0x4c>
    800039e8:	8d36                	mv	s10,a3
    800039ea:	bf79                	j	80003988 <writei+0x4c>
      log_write(bp);
    800039ec:	8526                	mv	a0,s1
    800039ee:	6a8000ef          	jal	80004096 <log_write>
      brelse(bp);
    800039f2:	8526                	mv	a0,s1
    800039f4:	cecff0ef          	jal	80002ee0 <brelse>
  }

  if (off > ip->size)
    800039f8:	04caa783          	lw	a5,76(s5)
    800039fc:	0327f963          	bgeu	a5,s2,80003a2e <writei+0xf2>
    ip->size = off;
    80003a00:	052aa623          	sw	s2,76(s5)
    80003a04:	64e6                	ld	s1,88(sp)
    80003a06:	7c02                	ld	s8,32(sp)
    80003a08:	6ce2                	ld	s9,24(sp)
    80003a0a:	6d42                	ld	s10,16(sp)
    80003a0c:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003a0e:	8556                	mv	a0,s5
    80003a10:	9adff0ef          	jal	800033bc <iupdate>

  return tot;
    80003a14:	854e                	mv	a0,s3
    80003a16:	69a6                	ld	s3,72(sp)
}
    80003a18:	70a6                	ld	ra,104(sp)
    80003a1a:	7406                	ld	s0,96(sp)
    80003a1c:	6946                	ld	s2,80(sp)
    80003a1e:	6a06                	ld	s4,64(sp)
    80003a20:	7ae2                	ld	s5,56(sp)
    80003a22:	7b42                	ld	s6,48(sp)
    80003a24:	7ba2                	ld	s7,40(sp)
    80003a26:	6165                	addi	sp,sp,112
    80003a28:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003a2a:	89da                	mv	s3,s6
    80003a2c:	b7cd                	j	80003a0e <writei+0xd2>
    80003a2e:	64e6                	ld	s1,88(sp)
    80003a30:	7c02                	ld	s8,32(sp)
    80003a32:	6ce2                	ld	s9,24(sp)
    80003a34:	6d42                	ld	s10,16(sp)
    80003a36:	6da2                	ld	s11,8(sp)
    80003a38:	bfd9                	j	80003a0e <writei+0xd2>
    return -1;
    80003a3a:	557d                	li	a0,-1
}
    80003a3c:	8082                	ret
    return -1;
    80003a3e:	557d                	li	a0,-1
    80003a40:	bfe1                	j	80003a18 <writei+0xdc>

0000000080003a42 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003a42:	1141                	addi	sp,sp,-16
    80003a44:	e406                	sd	ra,8(sp)
    80003a46:	e022                	sd	s0,0(sp)
    80003a48:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003a4a:	4639                	li	a2,14
    80003a4c:	bb4fd0ef          	jal	80000e00 <strncmp>
}
    80003a50:	60a2                	ld	ra,8(sp)
    80003a52:	6402                	ld	s0,0(sp)
    80003a54:	0141                	addi	sp,sp,16
    80003a56:	8082                	ret

0000000080003a58 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003a58:	711d                	addi	sp,sp,-96
    80003a5a:	ec86                	sd	ra,88(sp)
    80003a5c:	e8a2                	sd	s0,80(sp)
    80003a5e:	e4a6                	sd	s1,72(sp)
    80003a60:	e0ca                	sd	s2,64(sp)
    80003a62:	fc4e                	sd	s3,56(sp)
    80003a64:	f852                	sd	s4,48(sp)
    80003a66:	f456                	sd	s5,40(sp)
    80003a68:	f05a                	sd	s6,32(sp)
    80003a6a:	ec5e                	sd	s7,24(sp)
    80003a6c:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003a6e:	04451703          	lh	a4,68(a0)
    80003a72:	4785                	li	a5,1
    80003a74:	00f71f63          	bne	a4,a5,80003a92 <dirlookup+0x3a>
    80003a78:	892a                	mv	s2,a0
    80003a7a:	8aae                	mv	s5,a1
    80003a7c:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003a7e:	457c                	lw	a5,76(a0)
    80003a80:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003a82:	fa040a13          	addi	s4,s0,-96
    80003a86:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003a88:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003a8c:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003a8e:	e39d                	bnez	a5,80003ab4 <dirlookup+0x5c>
    80003a90:	a8b9                	j	80003aee <dirlookup+0x96>
    panic("dirlookup not DIR");
    80003a92:	00004517          	auipc	a0,0x4
    80003a96:	a2e50513          	addi	a0,a0,-1490 # 800074c0 <etext+0x4c0>
    80003a9a:	d9bfc0ef          	jal	80000834 <panic>
      panic("dirlookup read");
    80003a9e:	00004517          	auipc	a0,0x4
    80003aa2:	a3a50513          	addi	a0,a0,-1478 # 800074d8 <etext+0x4d8>
    80003aa6:	d8ffc0ef          	jal	80000834 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003aaa:	24c1                	addiw	s1,s1,16
    80003aac:	04c92783          	lw	a5,76(s2)
    80003ab0:	02f4fe63          	bgeu	s1,a5,80003aec <dirlookup+0x94>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ab4:	874e                	mv	a4,s3
    80003ab6:	86a6                	mv	a3,s1
    80003ab8:	8652                	mv	a2,s4
    80003aba:	4581                	li	a1,0
    80003abc:	854a                	mv	a0,s2
    80003abe:	d8dff0ef          	jal	8000384a <readi>
    80003ac2:	fd351ee3          	bne	a0,s3,80003a9e <dirlookup+0x46>
    if (de.inum == 0)
    80003ac6:	fa045783          	lhu	a5,-96(s0)
    80003aca:	d3e5                	beqz	a5,80003aaa <dirlookup+0x52>
    if (namecmp(name, de.name) == 0) {
    80003acc:	85da                	mv	a1,s6
    80003ace:	8556                	mv	a0,s5
    80003ad0:	f73ff0ef          	jal	80003a42 <namecmp>
    80003ad4:	f979                	bnez	a0,80003aaa <dirlookup+0x52>
      if (poff)
    80003ad6:	000b8463          	beqz	s7,80003ade <dirlookup+0x86>
        *poff = off;
    80003ada:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003ade:	fa045583          	lhu	a1,-96(s0)
    80003ae2:	00092503          	lw	a0,0(s2)
    80003ae6:	f18ff0ef          	jal	800031fe <iget>
    80003aea:	a011                	j	80003aee <dirlookup+0x96>
  return 0;
    80003aec:	4501                	li	a0,0
}
    80003aee:	60e6                	ld	ra,88(sp)
    80003af0:	6446                	ld	s0,80(sp)
    80003af2:	64a6                	ld	s1,72(sp)
    80003af4:	6906                	ld	s2,64(sp)
    80003af6:	79e2                	ld	s3,56(sp)
    80003af8:	7a42                	ld	s4,48(sp)
    80003afa:	7aa2                	ld	s5,40(sp)
    80003afc:	7b02                	ld	s6,32(sp)
    80003afe:	6be2                	ld	s7,24(sp)
    80003b00:	6125                	addi	sp,sp,96
    80003b02:	8082                	ret

0000000080003b04 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80003b04:	711d                	addi	sp,sp,-96
    80003b06:	ec86                	sd	ra,88(sp)
    80003b08:	e8a2                	sd	s0,80(sp)
    80003b0a:	e4a6                	sd	s1,72(sp)
    80003b0c:	e0ca                	sd	s2,64(sp)
    80003b0e:	fc4e                	sd	s3,56(sp)
    80003b10:	f852                	sd	s4,48(sp)
    80003b12:	f456                	sd	s5,40(sp)
    80003b14:	f05a                	sd	s6,32(sp)
    80003b16:	ec5e                	sd	s7,24(sp)
    80003b18:	e862                	sd	s8,16(sp)
    80003b1a:	e466                	sd	s9,8(sp)
    80003b1c:	e06a                	sd	s10,0(sp)
    80003b1e:	1080                	addi	s0,sp,96
    80003b20:	84aa                	mv	s1,a0
    80003b22:	8b2e                	mv	s6,a1
    80003b24:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80003b26:	00054703          	lbu	a4,0(a0)
    80003b2a:	02f00793          	li	a5,47
    80003b2e:	00f70f63          	beq	a4,a5,80003b4c <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003b32:	e5bfd0ef          	jal	8000198c <myproc>
    80003b36:	15053503          	ld	a0,336(a0)
    80003b3a:	901ff0ef          	jal	8000343a <idup>
    80003b3e:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003b40:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80003b44:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003b46:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003b48:	4b85                	li	s7,1
    80003b4a:	a07d                	j	80003bf8 <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80003b4c:	4585                	li	a1,1
    80003b4e:	852e                	mv	a0,a1
    80003b50:	eaeff0ef          	jal	800031fe <iget>
    80003b54:	8a2a                	mv	s4,a0
    80003b56:	b7ed                	j	80003b40 <namex+0x3c>
      iunlockput(ip);
    80003b58:	8552                	mv	a0,s4
    80003b5a:	b6bff0ef          	jal	800036c4 <iunlockput>
      return 0;
    80003b5e:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003b60:	8552                	mv	a0,s4
    80003b62:	60e6                	ld	ra,88(sp)
    80003b64:	6446                	ld	s0,80(sp)
    80003b66:	64a6                	ld	s1,72(sp)
    80003b68:	6906                	ld	s2,64(sp)
    80003b6a:	79e2                	ld	s3,56(sp)
    80003b6c:	7a42                	ld	s4,48(sp)
    80003b6e:	7aa2                	ld	s5,40(sp)
    80003b70:	7b02                	ld	s6,32(sp)
    80003b72:	6be2                	ld	s7,24(sp)
    80003b74:	6c42                	ld	s8,16(sp)
    80003b76:	6ca2                	ld	s9,8(sp)
    80003b78:	6d02                	ld	s10,0(sp)
    80003b7a:	6125                	addi	sp,sp,96
    80003b7c:	8082                	ret
      iunlockput(ip);
    80003b7e:	8552                	mv	a0,s4
    80003b80:	b45ff0ef          	jal	800036c4 <iunlockput>
      return 0;
    80003b84:	4a01                	li	s4,0
    80003b86:	bfe9                	j	80003b60 <namex+0x5c>
      iunlock(ip);
    80003b88:	8552                	mv	a0,s4
    80003b8a:	995ff0ef          	jal	8000351e <iunlock>
      return ip;
    80003b8e:	bfc9                	j	80003b60 <namex+0x5c>
      iunlockput(ip);
    80003b90:	8552                	mv	a0,s4
    80003b92:	b33ff0ef          	jal	800036c4 <iunlockput>
      return 0;
    80003b96:	8a4a                	mv	s4,s2
    80003b98:	b7e1                	j	80003b60 <namex+0x5c>
  while (*path != '/' && *path != 0)
    80003b9a:	8926                	mv	s2,s1
  len = path - s;
    80003b9c:	4d01                	li	s10,0
    80003b9e:	4601                	li	a2,0
    memmove(name, s, len);
    80003ba0:	2601                	sext.w	a2,a2
    80003ba2:	85a6                	mv	a1,s1
    80003ba4:	8556                	mv	a0,s5
    80003ba6:	9e6fd0ef          	jal	80000d8c <memmove>
    name[len] = 0;
    80003baa:	9d56                	add	s10,s10,s5
    80003bac:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffdb8c8>
  while (*path == '/')
    80003bb0:	00094783          	lbu	a5,0(s2)
    80003bb4:	09379b63          	bne	a5,s3,80003c4a <namex+0x146>
    80003bb8:	84ca                	mv	s1,s2
    path++;
    80003bba:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003bbc:	0004c783          	lbu	a5,0(s1)
    80003bc0:	ff378de3          	beq	a5,s3,80003bba <namex+0xb6>
    ilock(ip);
    80003bc4:	8552                	mv	a0,s4
    80003bc6:	8abff0ef          	jal	80003470 <ilock>
    if (ip->type != T_DIR) {
    80003bca:	044a1783          	lh	a5,68(s4)
    80003bce:	f97795e3          	bne	a5,s7,80003b58 <namex+0x54>
    if (ip->nlink == 0) {
    80003bd2:	04aa1783          	lh	a5,74(s4)
    80003bd6:	d7c5                	beqz	a5,80003b7e <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80003bd8:	000b0563          	beqz	s6,80003be2 <namex+0xde>
    80003bdc:	0004c783          	lbu	a5,0(s1)
    80003be0:	d7c5                	beqz	a5,80003b88 <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003be2:	4601                	li	a2,0
    80003be4:	85d6                	mv	a1,s5
    80003be6:	8552                	mv	a0,s4
    80003be8:	e71ff0ef          	jal	80003a58 <dirlookup>
    80003bec:	892a                	mv	s2,a0
    80003bee:	d14d                	beqz	a0,80003b90 <namex+0x8c>
    iunlockput(ip);
    80003bf0:	8552                	mv	a0,s4
    80003bf2:	ad3ff0ef          	jal	800036c4 <iunlockput>
    ip = next;
    80003bf6:	8a4a                	mv	s4,s2
  while (*path == '/')
    80003bf8:	0004c783          	lbu	a5,0(s1)
    80003bfc:	01379763          	bne	a5,s3,80003c0a <namex+0x106>
    path++;
    80003c00:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003c02:	0004c783          	lbu	a5,0(s1)
    80003c06:	ff378de3          	beq	a5,s3,80003c00 <namex+0xfc>
  if (*path == 0)
    80003c0a:	c7a1                	beqz	a5,80003c52 <namex+0x14e>
  while (*path != '/' && *path != 0)
    80003c0c:	0004c783          	lbu	a5,0(s1)
    80003c10:	fd178713          	addi	a4,a5,-47
    80003c14:	d359                	beqz	a4,80003b9a <namex+0x96>
    80003c16:	d3d1                	beqz	a5,80003b9a <namex+0x96>
    80003c18:	8926                	mv	s2,s1
    path++;
    80003c1a:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80003c1c:	00094783          	lbu	a5,0(s2)
    80003c20:	fd178713          	addi	a4,a5,-47
    80003c24:	c311                	beqz	a4,80003c28 <namex+0x124>
    80003c26:	fbf5                	bnez	a5,80003c1a <namex+0x116>
  len = path - s;
    80003c28:	40990633          	sub	a2,s2,s1
    80003c2c:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80003c30:	f7ac58e3          	bge	s8,s10,80003ba0 <namex+0x9c>
    memmove(name, s, DIRSIZ);
    80003c34:	8666                	mv	a2,s9
    80003c36:	85a6                	mv	a1,s1
    80003c38:	8556                	mv	a0,s5
    80003c3a:	952fd0ef          	jal	80000d8c <memmove>
  while (*path == '/')
    80003c3e:	00094783          	lbu	a5,0(s2)
    80003c42:	84ca                	mv	s1,s2
    80003c44:	f7378be3          	beq	a5,s3,80003bba <namex+0xb6>
    80003c48:	bfb5                	j	80003bc4 <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80003c4a:	00090463          	beqz	s2,80003c52 <namex+0x14e>
    80003c4e:	84ca                	mv	s1,s2
    80003c50:	bf95                	j	80003bc4 <namex+0xc0>
  if (nameiparent) {
    80003c52:	f00b07e3          	beqz	s6,80003b60 <namex+0x5c>
    iput(ip);
    80003c56:	8552                	mv	a0,s4
    80003c58:	99bff0ef          	jal	800035f2 <iput>
    return 0;
    80003c5c:	4a01                	li	s4,0
    80003c5e:	b709                	j	80003b60 <namex+0x5c>

0000000080003c60 <dirlink>:
{
    80003c60:	715d                	addi	sp,sp,-80
    80003c62:	e486                	sd	ra,72(sp)
    80003c64:	e0a2                	sd	s0,64(sp)
    80003c66:	f84a                	sd	s2,48(sp)
    80003c68:	ec56                	sd	s5,24(sp)
    80003c6a:	e85a                	sd	s6,16(sp)
    80003c6c:	0880                	addi	s0,sp,80
    80003c6e:	892a                	mv	s2,a0
    80003c70:	8aae                	mv	s5,a1
    80003c72:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003c74:	4601                	li	a2,0
    80003c76:	de3ff0ef          	jal	80003a58 <dirlookup>
    80003c7a:	ed1d                	bnez	a0,80003cb8 <dirlink+0x58>
    80003c7c:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003c7e:	04c92483          	lw	s1,76(s2)
    80003c82:	c4b9                	beqz	s1,80003cd0 <dirlink+0x70>
    80003c84:	f44e                	sd	s3,40(sp)
    80003c86:	f052                	sd	s4,32(sp)
    80003c88:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c8a:	fb040a13          	addi	s4,s0,-80
    80003c8e:	49c1                	li	s3,16
    80003c90:	874e                	mv	a4,s3
    80003c92:	86a6                	mv	a3,s1
    80003c94:	8652                	mv	a2,s4
    80003c96:	4581                	li	a1,0
    80003c98:	854a                	mv	a0,s2
    80003c9a:	bb1ff0ef          	jal	8000384a <readi>
    80003c9e:	03351163          	bne	a0,s3,80003cc0 <dirlink+0x60>
    if (de.inum == 0)
    80003ca2:	fb045783          	lhu	a5,-80(s0)
    80003ca6:	c39d                	beqz	a5,80003ccc <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003ca8:	24c1                	addiw	s1,s1,16
    80003caa:	04c92783          	lw	a5,76(s2)
    80003cae:	fef4e1e3          	bltu	s1,a5,80003c90 <dirlink+0x30>
    80003cb2:	79a2                	ld	s3,40(sp)
    80003cb4:	7a02                	ld	s4,32(sp)
    80003cb6:	a829                	j	80003cd0 <dirlink+0x70>
    iput(ip);
    80003cb8:	93bff0ef          	jal	800035f2 <iput>
    return -1;
    80003cbc:	557d                	li	a0,-1
    80003cbe:	a83d                	j	80003cfc <dirlink+0x9c>
      panic("dirlink read");
    80003cc0:	00004517          	auipc	a0,0x4
    80003cc4:	82850513          	addi	a0,a0,-2008 # 800074e8 <etext+0x4e8>
    80003cc8:	b6dfc0ef          	jal	80000834 <panic>
    80003ccc:	79a2                	ld	s3,40(sp)
    80003cce:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003cd0:	4639                	li	a2,14
    80003cd2:	85d6                	mv	a1,s5
    80003cd4:	fb240513          	addi	a0,s0,-78
    80003cd8:	962fd0ef          	jal	80000e3a <strncpy>
  de.inum = inum;
    80003cdc:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ce0:	4741                	li	a4,16
    80003ce2:	86a6                	mv	a3,s1
    80003ce4:	fb040613          	addi	a2,s0,-80
    80003ce8:	4581                	li	a1,0
    80003cea:	854a                	mv	a0,s2
    80003cec:	c51ff0ef          	jal	8000393c <writei>
    80003cf0:	1541                	addi	a0,a0,-16
    80003cf2:	00a03533          	snez	a0,a0
    80003cf6:	40a0053b          	negw	a0,a0
    80003cfa:	74e2                	ld	s1,56(sp)
}
    80003cfc:	60a6                	ld	ra,72(sp)
    80003cfe:	6406                	ld	s0,64(sp)
    80003d00:	7942                	ld	s2,48(sp)
    80003d02:	6ae2                	ld	s5,24(sp)
    80003d04:	6b42                	ld	s6,16(sp)
    80003d06:	6161                	addi	sp,sp,80
    80003d08:	8082                	ret

0000000080003d0a <namei>:

struct inode *
namei(char *path)
{
    80003d0a:	1101                	addi	sp,sp,-32
    80003d0c:	ec06                	sd	ra,24(sp)
    80003d0e:	e822                	sd	s0,16(sp)
    80003d10:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003d12:	fe040613          	addi	a2,s0,-32
    80003d16:	4581                	li	a1,0
    80003d18:	dedff0ef          	jal	80003b04 <namex>
}
    80003d1c:	60e2                	ld	ra,24(sp)
    80003d1e:	6442                	ld	s0,16(sp)
    80003d20:	6105                	addi	sp,sp,32
    80003d22:	8082                	ret

0000000080003d24 <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003d24:	1141                	addi	sp,sp,-16
    80003d26:	e406                	sd	ra,8(sp)
    80003d28:	e022                	sd	s0,0(sp)
    80003d2a:	0800                	addi	s0,sp,16
    80003d2c:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003d2e:	4585                	li	a1,1
    80003d30:	dd5ff0ef          	jal	80003b04 <namex>
}
    80003d34:	60a2                	ld	ra,8(sp)
    80003d36:	6402                	ld	s0,0(sp)
    80003d38:	0141                	addi	sp,sp,16
    80003d3a:	8082                	ret

0000000080003d3c <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003d3c:	1101                	addi	sp,sp,-32
    80003d3e:	ec06                	sd	ra,24(sp)
    80003d40:	e822                	sd	s0,16(sp)
    80003d42:	e426                	sd	s1,8(sp)
    80003d44:	e04a                	sd	s2,0(sp)
    80003d46:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003d48:	0001e917          	auipc	s2,0x1e
    80003d4c:	7b090913          	addi	s2,s2,1968 # 800224f8 <log>
    80003d50:	01892583          	lw	a1,24(s2)
    80003d54:	02492503          	lw	a0,36(s2)
    80003d58:	880ff0ef          	jal	80002dd8 <bread>
    80003d5c:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003d5e:	02c92603          	lw	a2,44(s2)
    80003d62:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003d64:	00c05f63          	blez	a2,80003d82 <write_head+0x46>
    80003d68:	0001e717          	auipc	a4,0x1e
    80003d6c:	7c070713          	addi	a4,a4,1984 # 80022528 <log+0x30>
    80003d70:	87aa                	mv	a5,a0
    80003d72:	060a                	slli	a2,a2,0x2
    80003d74:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003d76:	4314                	lw	a3,0(a4)
    80003d78:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003d7a:	0711                	addi	a4,a4,4
    80003d7c:	0791                	addi	a5,a5,4
    80003d7e:	fec79ce3          	bne	a5,a2,80003d76 <write_head+0x3a>
  }
  bwrite(buf);
    80003d82:	8526                	mv	a0,s1
    80003d84:	92aff0ef          	jal	80002eae <bwrite>
  brelse(buf);
    80003d88:	8526                	mv	a0,s1
    80003d8a:	956ff0ef          	jal	80002ee0 <brelse>
}
    80003d8e:	60e2                	ld	ra,24(sp)
    80003d90:	6442                	ld	s0,16(sp)
    80003d92:	64a2                	ld	s1,8(sp)
    80003d94:	6902                	ld	s2,0(sp)
    80003d96:	6105                	addi	sp,sp,32
    80003d98:	8082                	ret

0000000080003d9a <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d9a:	0001e797          	auipc	a5,0x1e
    80003d9e:	78a7a783          	lw	a5,1930(a5) # 80022524 <log+0x2c>
    80003da2:	0cf05163          	blez	a5,80003e64 <install_trans+0xca>
{
    80003da6:	715d                	addi	sp,sp,-80
    80003da8:	e486                	sd	ra,72(sp)
    80003daa:	e0a2                	sd	s0,64(sp)
    80003dac:	fc26                	sd	s1,56(sp)
    80003dae:	f84a                	sd	s2,48(sp)
    80003db0:	f44e                	sd	s3,40(sp)
    80003db2:	f052                	sd	s4,32(sp)
    80003db4:	ec56                	sd	s5,24(sp)
    80003db6:	e85a                	sd	s6,16(sp)
    80003db8:	e45e                	sd	s7,8(sp)
    80003dba:	e062                	sd	s8,0(sp)
    80003dbc:	0880                	addi	s0,sp,80
    80003dbe:	8b2a                	mv	s6,a0
    80003dc0:	0001ea97          	auipc	s5,0x1e
    80003dc4:	768a8a93          	addi	s5,s5,1896 # 80022528 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003dc8:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003dca:	00003c17          	auipc	s8,0x3
    80003dce:	72ec0c13          	addi	s8,s8,1838 # 800074f8 <etext+0x4f8>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003dd2:	0001ea17          	auipc	s4,0x1e
    80003dd6:	726a0a13          	addi	s4,s4,1830 # 800224f8 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003dda:	40000b93          	li	s7,1024
    80003dde:	a025                	j	80003e06 <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003de0:	000aa603          	lw	a2,0(s5)
    80003de4:	85ce                	mv	a1,s3
    80003de6:	8562                	mv	a0,s8
    80003de8:	f22fc0ef          	jal	8000050a <printk>
    80003dec:	a839                	j	80003e0a <install_trans+0x70>
    brelse(lbuf);
    80003dee:	854a                	mv	a0,s2
    80003df0:	8f0ff0ef          	jal	80002ee0 <brelse>
    brelse(dbuf);
    80003df4:	8526                	mv	a0,s1
    80003df6:	8eaff0ef          	jal	80002ee0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003dfa:	2985                	addiw	s3,s3,1
    80003dfc:	0a91                	addi	s5,s5,4
    80003dfe:	02ca2783          	lw	a5,44(s4)
    80003e02:	04f9d563          	bge	s3,a5,80003e4c <install_trans+0xb2>
    if (recovering) {
    80003e06:	fc0b1de3          	bnez	s6,80003de0 <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003e0a:	018a2583          	lw	a1,24(s4)
    80003e0e:	013585bb          	addw	a1,a1,s3
    80003e12:	2585                	addiw	a1,a1,1
    80003e14:	024a2503          	lw	a0,36(s4)
    80003e18:	fc1fe0ef          	jal	80002dd8 <bread>
    80003e1c:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80003e1e:	000aa583          	lw	a1,0(s5)
    80003e22:	024a2503          	lw	a0,36(s4)
    80003e26:	fb3fe0ef          	jal	80002dd8 <bread>
    80003e2a:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003e2c:	865e                	mv	a2,s7
    80003e2e:	05890593          	addi	a1,s2,88
    80003e32:	05850513          	addi	a0,a0,88
    80003e36:	f57fc0ef          	jal	80000d8c <memmove>
    bwrite(dbuf);                           // write dst to disk
    80003e3a:	8526                	mv	a0,s1
    80003e3c:	872ff0ef          	jal	80002eae <bwrite>
    if (recovering == 0)
    80003e40:	fa0b17e3          	bnez	s6,80003dee <install_trans+0x54>
      bunpin(dbuf);
    80003e44:	8526                	mv	a0,s1
    80003e46:	952ff0ef          	jal	80002f98 <bunpin>
    80003e4a:	b755                	j	80003dee <install_trans+0x54>
}
    80003e4c:	60a6                	ld	ra,72(sp)
    80003e4e:	6406                	ld	s0,64(sp)
    80003e50:	74e2                	ld	s1,56(sp)
    80003e52:	7942                	ld	s2,48(sp)
    80003e54:	79a2                	ld	s3,40(sp)
    80003e56:	7a02                	ld	s4,32(sp)
    80003e58:	6ae2                	ld	s5,24(sp)
    80003e5a:	6b42                	ld	s6,16(sp)
    80003e5c:	6ba2                	ld	s7,8(sp)
    80003e5e:	6c02                	ld	s8,0(sp)
    80003e60:	6161                	addi	sp,sp,80
    80003e62:	8082                	ret
    80003e64:	8082                	ret

0000000080003e66 <initlog>:
{
    80003e66:	7179                	addi	sp,sp,-48
    80003e68:	f406                	sd	ra,40(sp)
    80003e6a:	f022                	sd	s0,32(sp)
    80003e6c:	ec26                	sd	s1,24(sp)
    80003e6e:	e84a                	sd	s2,16(sp)
    80003e70:	e44e                	sd	s3,8(sp)
    80003e72:	1800                	addi	s0,sp,48
    80003e74:	84aa                	mv	s1,a0
    80003e76:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003e78:	0001e917          	auipc	s2,0x1e
    80003e7c:	68090913          	addi	s2,s2,1664 # 800224f8 <log>
    80003e80:	00003597          	auipc	a1,0x3
    80003e84:	69858593          	addi	a1,a1,1688 # 80007518 <etext+0x518>
    80003e88:	854a                	mv	a0,s2
    80003e8a:	d63fc0ef          	jal	80000bec <initlock>
  log.start = sb->logstart;
    80003e8e:	0149a583          	lw	a1,20(s3)
    80003e92:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80003e96:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80003e9a:	8526                	mv	a0,s1
    80003e9c:	f3dfe0ef          	jal	80002dd8 <bread>
  log.lh.n = lh->n;
    80003ea0:	4d30                	lw	a2,88(a0)
    80003ea2:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    80003ea6:	00c05f63          	blez	a2,80003ec4 <initlog+0x5e>
    80003eaa:	87aa                	mv	a5,a0
    80003eac:	0001e717          	auipc	a4,0x1e
    80003eb0:	67c70713          	addi	a4,a4,1660 # 80022528 <log+0x30>
    80003eb4:	060a                	slli	a2,a2,0x2
    80003eb6:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003eb8:	4ff4                	lw	a3,92(a5)
    80003eba:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003ebc:	0791                	addi	a5,a5,4
    80003ebe:	0711                	addi	a4,a4,4
    80003ec0:	fec79ce3          	bne	a5,a2,80003eb8 <initlog+0x52>
  brelse(buf);
    80003ec4:	81cff0ef          	jal	80002ee0 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003ec8:	4505                	li	a0,1
    80003eca:	ed1ff0ef          	jal	80003d9a <install_trans>
  log.lh.n = 0;
    80003ece:	0001e797          	auipc	a5,0x1e
    80003ed2:	6407ab23          	sw	zero,1622(a5) # 80022524 <log+0x2c>
  write_head(); // clear the log
    80003ed6:	e67ff0ef          	jal	80003d3c <write_head>
}
    80003eda:	70a2                	ld	ra,40(sp)
    80003edc:	7402                	ld	s0,32(sp)
    80003ede:	64e2                	ld	s1,24(sp)
    80003ee0:	6942                	ld	s2,16(sp)
    80003ee2:	69a2                	ld	s3,8(sp)
    80003ee4:	6145                	addi	sp,sp,48
    80003ee6:	8082                	ret

0000000080003ee8 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003ee8:	1101                	addi	sp,sp,-32
    80003eea:	ec06                	sd	ra,24(sp)
    80003eec:	e822                	sd	s0,16(sp)
    80003eee:	e426                	sd	s1,8(sp)
    80003ef0:	e04a                	sd	s2,0(sp)
    80003ef2:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003ef4:	0001e517          	auipc	a0,0x1e
    80003ef8:	60450513          	addi	a0,a0,1540 # 800224f8 <log>
    80003efc:	d71fc0ef          	jal	80000c6c <acquire>
  while (1) {
    if (log.committing) {
    80003f00:	0001e497          	auipc	s1,0x1e
    80003f04:	5f848493          	addi	s1,s1,1528 # 800224f8 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003f08:	4979                	li	s2,30
    80003f0a:	a821                	j	80003f22 <begin_op+0x3a>
      sleep_prepare(&log);
    80003f0c:	8526                	mv	a0,s1
    80003f0e:	896fe0ef          	jal	80001fa4 <sleep_prepare>
      release(&log.lock);
    80003f12:	8526                	mv	a0,s1
    80003f14:	de1fc0ef          	jal	80000cf4 <release>
      sleep();
    80003f18:	8c8fe0ef          	jal	80001fe0 <sleep>
      acquire(&log.lock);
    80003f1c:	8526                	mv	a0,s1
    80003f1e:	d4ffc0ef          	jal	80000c6c <acquire>
    if (log.committing) {
    80003f22:	509c                	lw	a5,32(s1)
    80003f24:	f7e5                	bnez	a5,80003f0c <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003f26:	4cd8                	lw	a4,28(s1)
    80003f28:	2705                	addiw	a4,a4,1
    80003f2a:	0027179b          	slliw	a5,a4,0x2
    80003f2e:	9fb9                	addw	a5,a5,a4
    80003f30:	0017979b          	slliw	a5,a5,0x1
    80003f34:	54d4                	lw	a3,44(s1)
    80003f36:	9fb5                	addw	a5,a5,a3
    80003f38:	00f95e63          	bge	s2,a5,80003f54 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    80003f3c:	8526                	mv	a0,s1
    80003f3e:	866fe0ef          	jal	80001fa4 <sleep_prepare>
      release(&log.lock);
    80003f42:	8526                	mv	a0,s1
    80003f44:	db1fc0ef          	jal	80000cf4 <release>
      sleep();
    80003f48:	898fe0ef          	jal	80001fe0 <sleep>
      acquire(&log.lock);
    80003f4c:	8526                	mv	a0,s1
    80003f4e:	d1ffc0ef          	jal	80000c6c <acquire>
    80003f52:	bfc1                	j	80003f22 <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80003f54:	0001e797          	auipc	a5,0x1e
    80003f58:	5ce7a023          	sw	a4,1472(a5) # 80022514 <log+0x1c>
      release(&log.lock);
    80003f5c:	0001e517          	auipc	a0,0x1e
    80003f60:	59c50513          	addi	a0,a0,1436 # 800224f8 <log>
    80003f64:	d91fc0ef          	jal	80000cf4 <release>
      break;
    }
  }
}
    80003f68:	60e2                	ld	ra,24(sp)
    80003f6a:	6442                	ld	s0,16(sp)
    80003f6c:	64a2                	ld	s1,8(sp)
    80003f6e:	6902                	ld	s2,0(sp)
    80003f70:	6105                	addi	sp,sp,32
    80003f72:	8082                	ret

0000000080003f74 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003f74:	7139                	addi	sp,sp,-64
    80003f76:	fc06                	sd	ra,56(sp)
    80003f78:	f822                	sd	s0,48(sp)
    80003f7a:	f426                	sd	s1,40(sp)
    80003f7c:	f04a                	sd	s2,32(sp)
    80003f7e:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003f80:	0001e497          	auipc	s1,0x1e
    80003f84:	57848493          	addi	s1,s1,1400 # 800224f8 <log>
    80003f88:	8526                	mv	a0,s1
    80003f8a:	ce3fc0ef          	jal	80000c6c <acquire>
  log.outstanding -= 1;
    80003f8e:	4cdc                	lw	a5,28(s1)
    80003f90:	37fd                	addiw	a5,a5,-1
    80003f92:	893e                	mv	s2,a5
    80003f94:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    80003f96:	509c                	lw	a5,32(s1)
    80003f98:	e3b1                	bnez	a5,80003fdc <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    80003f9a:	04091a63          	bnez	s2,80003fee <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    80003f9e:	0001e497          	auipc	s1,0x1e
    80003fa2:	55a48493          	addi	s1,s1,1370 # 800224f8 <log>
    80003fa6:	4785                	li	a5,1
    80003fa8:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003faa:	8526                	mv	a0,s1
    80003fac:	d49fc0ef          	jal	80000cf4 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003fb0:	54dc                	lw	a5,44(s1)
    80003fb2:	06f04063          	bgtz	a5,80004012 <end_op+0x9e>
    acquire(&log.lock);
    80003fb6:	0001e497          	auipc	s1,0x1e
    80003fba:	54248493          	addi	s1,s1,1346 # 800224f8 <log>
    80003fbe:	8526                	mv	a0,s1
    80003fc0:	cadfc0ef          	jal	80000c6c <acquire>
    log.committing = 0;
    80003fc4:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    80003fc8:	549c                	lw	a5,40(s1)
    80003fca:	2785                	addiw	a5,a5,1
    80003fcc:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    80003fce:	8526                	mv	a0,s1
    80003fd0:	840fe0ef          	jal	80002010 <wakeup>
    release(&log.lock);
    80003fd4:	8526                	mv	a0,s1
    80003fd6:	d1ffc0ef          	jal	80000cf4 <release>
}
    80003fda:	a035                	j	80004006 <end_op+0x92>
    80003fdc:	ec4e                	sd	s3,24(sp)
    80003fde:	e852                	sd	s4,16(sp)
    80003fe0:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003fe2:	00003517          	auipc	a0,0x3
    80003fe6:	53e50513          	addi	a0,a0,1342 # 80007520 <etext+0x520>
    80003fea:	84bfc0ef          	jal	80000834 <panic>
    wakeup(&log);
    80003fee:	0001e517          	auipc	a0,0x1e
    80003ff2:	50a50513          	addi	a0,a0,1290 # 800224f8 <log>
    80003ff6:	81afe0ef          	jal	80002010 <wakeup>
  release(&log.lock);
    80003ffa:	0001e517          	auipc	a0,0x1e
    80003ffe:	4fe50513          	addi	a0,a0,1278 # 800224f8 <log>
    80004002:	cf3fc0ef          	jal	80000cf4 <release>
}
    80004006:	70e2                	ld	ra,56(sp)
    80004008:	7442                	ld	s0,48(sp)
    8000400a:	74a2                	ld	s1,40(sp)
    8000400c:	7902                	ld	s2,32(sp)
    8000400e:	6121                	addi	sp,sp,64
    80004010:	8082                	ret
    80004012:	ec4e                	sd	s3,24(sp)
    80004014:	e852                	sd	s4,16(sp)
    80004016:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80004018:	0001ea97          	auipc	s5,0x1e
    8000401c:	510a8a93          	addi	s5,s5,1296 # 80022528 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    80004020:	0001ea17          	auipc	s4,0x1e
    80004024:	4d8a0a13          	addi	s4,s4,1240 # 800224f8 <log>
    80004028:	018a2583          	lw	a1,24(s4)
    8000402c:	012585bb          	addw	a1,a1,s2
    80004030:	2585                	addiw	a1,a1,1
    80004032:	024a2503          	lw	a0,36(s4)
    80004036:	da3fe0ef          	jal	80002dd8 <bread>
    8000403a:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    8000403c:	000aa583          	lw	a1,0(s5)
    80004040:	024a2503          	lw	a0,36(s4)
    80004044:	d95fe0ef          	jal	80002dd8 <bread>
    80004048:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    8000404a:	40000613          	li	a2,1024
    8000404e:	05850593          	addi	a1,a0,88
    80004052:	05848513          	addi	a0,s1,88
    80004056:	d37fc0ef          	jal	80000d8c <memmove>
    bwrite(to); // write the log
    8000405a:	8526                	mv	a0,s1
    8000405c:	e53fe0ef          	jal	80002eae <bwrite>
    brelse(from);
    80004060:	854e                	mv	a0,s3
    80004062:	e7ffe0ef          	jal	80002ee0 <brelse>
    brelse(to);
    80004066:	8526                	mv	a0,s1
    80004068:	e79fe0ef          	jal	80002ee0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000406c:	2905                	addiw	s2,s2,1
    8000406e:	0a91                	addi	s5,s5,4
    80004070:	02ca2783          	lw	a5,44(s4)
    80004074:	faf94ae3          	blt	s2,a5,80004028 <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    80004078:	cc5ff0ef          	jal	80003d3c <write_head>
    install_trans(0); // Now install writes to home locations
    8000407c:	4501                	li	a0,0
    8000407e:	d1dff0ef          	jal	80003d9a <install_trans>
    log.lh.n = 0;
    80004082:	0001e797          	auipc	a5,0x1e
    80004086:	4a07a123          	sw	zero,1186(a5) # 80022524 <log+0x2c>
    write_head(); // Erase the transaction from the log
    8000408a:	cb3ff0ef          	jal	80003d3c <write_head>
    8000408e:	69e2                	ld	s3,24(sp)
    80004090:	6a42                	ld	s4,16(sp)
    80004092:	6aa2                	ld	s5,8(sp)
    80004094:	b70d                	j	80003fb6 <end_op+0x42>

0000000080004096 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004096:	1101                	addi	sp,sp,-32
    80004098:	ec06                	sd	ra,24(sp)
    8000409a:	e822                	sd	s0,16(sp)
    8000409c:	e426                	sd	s1,8(sp)
    8000409e:	1000                	addi	s0,sp,32
    800040a0:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    800040a2:	0001e517          	auipc	a0,0x1e
    800040a6:	45650513          	addi	a0,a0,1110 # 800224f8 <log>
    800040aa:	bc3fc0ef          	jal	80000c6c <acquire>
  if (log.lh.n >= LOGBLOCKS)
    800040ae:	0001e617          	auipc	a2,0x1e
    800040b2:	47662603          	lw	a2,1142(a2) # 80022524 <log+0x2c>
    800040b6:	47f5                	li	a5,29
    800040b8:	04c7cd63          	blt	a5,a2,80004112 <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    800040bc:	0001e797          	auipc	a5,0x1e
    800040c0:	4587a783          	lw	a5,1112(a5) # 80022514 <log+0x1c>
    800040c4:	04f05d63          	blez	a5,8000411e <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800040c8:	4781                	li	a5,0
    800040ca:	06c05063          	blez	a2,8000412a <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    800040ce:	44cc                	lw	a1,12(s1)
    800040d0:	0001e717          	auipc	a4,0x1e
    800040d4:	45870713          	addi	a4,a4,1112 # 80022528 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    800040d8:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    800040da:	4314                	lw	a3,0(a4)
    800040dc:	04b68763          	beq	a3,a1,8000412a <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    800040e0:	2785                	addiw	a5,a5,1
    800040e2:	0711                	addi	a4,a4,4
    800040e4:	fef61be3          	bne	a2,a5,800040da <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    800040e8:	060a                	slli	a2,a2,0x2
    800040ea:	02060613          	addi	a2,a2,32
    800040ee:	0001e797          	auipc	a5,0x1e
    800040f2:	40a78793          	addi	a5,a5,1034 # 800224f8 <log>
    800040f6:	97b2                	add	a5,a5,a2
    800040f8:	44d8                	lw	a4,12(s1)
    800040fa:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    800040fc:	8526                	mv	a0,s1
    800040fe:	e67fe0ef          	jal	80002f64 <bpin>
    log.lh.n++;
    80004102:	0001e717          	auipc	a4,0x1e
    80004106:	3f670713          	addi	a4,a4,1014 # 800224f8 <log>
    8000410a:	575c                	lw	a5,44(a4)
    8000410c:	2785                	addiw	a5,a5,1
    8000410e:	d75c                	sw	a5,44(a4)
    80004110:	a815                	j	80004144 <log_write+0xae>
    panic("too big a transaction");
    80004112:	00003517          	auipc	a0,0x3
    80004116:	41e50513          	addi	a0,a0,1054 # 80007530 <etext+0x530>
    8000411a:	f1afc0ef          	jal	80000834 <panic>
    panic("log_write outside of trans");
    8000411e:	00003517          	auipc	a0,0x3
    80004122:	42a50513          	addi	a0,a0,1066 # 80007548 <etext+0x548>
    80004126:	f0efc0ef          	jal	80000834 <panic>
  log.lh.block[i] = b->blockno;
    8000412a:	00279693          	slli	a3,a5,0x2
    8000412e:	02068693          	addi	a3,a3,32
    80004132:	0001e717          	auipc	a4,0x1e
    80004136:	3c670713          	addi	a4,a4,966 # 800224f8 <log>
    8000413a:	9736                	add	a4,a4,a3
    8000413c:	44d4                	lw	a3,12(s1)
    8000413e:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    80004140:	faf60ee3          	beq	a2,a5,800040fc <log_write+0x66>
  }
  release(&log.lock);
    80004144:	0001e517          	auipc	a0,0x1e
    80004148:	3b450513          	addi	a0,a0,948 # 800224f8 <log>
    8000414c:	ba9fc0ef          	jal	80000cf4 <release>
}
    80004150:	60e2                	ld	ra,24(sp)
    80004152:	6442                	ld	s0,16(sp)
    80004154:	64a2                	ld	s1,8(sp)
    80004156:	6105                	addi	sp,sp,32
    80004158:	8082                	ret

000000008000415a <sys_sync>:

uint64
sys_sync(void)
{
    8000415a:	1101                	addi	sp,sp,-32
    8000415c:	ec06                	sd	ra,24(sp)
    8000415e:	e822                	sd	s0,16(sp)
    80004160:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004162:	0001e517          	auipc	a0,0x1e
    80004166:	39650513          	addi	a0,a0,918 # 800224f8 <log>
    8000416a:	b03fc0ef          	jal	80000c6c <acquire>
  if (log.committing || log.outstanding > 0) {
    8000416e:	0001e797          	auipc	a5,0x1e
    80004172:	3aa7a783          	lw	a5,938(a5) # 80022518 <log+0x20>
    80004176:	e799                	bnez	a5,80004184 <sys_sync+0x2a>
    80004178:	0001e797          	auipc	a5,0x1e
    8000417c:	39c7a783          	lw	a5,924(a5) # 80022514 <log+0x1c>
    80004180:	02f05c63          	blez	a5,800041b8 <sys_sync+0x5e>
    80004184:	e426                	sd	s1,8(sp)
    80004186:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80004188:	0001e917          	auipc	s2,0x1e
    8000418c:	39892903          	lw	s2,920(s2) # 80022520 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    80004190:	0001e497          	auipc	s1,0x1e
    80004194:	36848493          	addi	s1,s1,872 # 800224f8 <log>
    80004198:	8526                	mv	a0,s1
    8000419a:	e0bfd0ef          	jal	80001fa4 <sleep_prepare>
      release(&log.lock);
    8000419e:	8526                	mv	a0,s1
    800041a0:	b55fc0ef          	jal	80000cf4 <release>
      sleep();
    800041a4:	e3dfd0ef          	jal	80001fe0 <sleep>
      acquire(&log.lock);
    800041a8:	8526                	mv	a0,s1
    800041aa:	ac3fc0ef          	jal	80000c6c <acquire>
    while (log.ncommit < n) {
    800041ae:	549c                	lw	a5,40(s1)
    800041b0:	fef954e3          	bge	s2,a5,80004198 <sys_sync+0x3e>
    800041b4:	64a2                	ld	s1,8(sp)
    800041b6:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    800041b8:	0001e517          	auipc	a0,0x1e
    800041bc:	34050513          	addi	a0,a0,832 # 800224f8 <log>
    800041c0:	b35fc0ef          	jal	80000cf4 <release>
  return 0;
}
    800041c4:	4501                	li	a0,0
    800041c6:	60e2                	ld	ra,24(sp)
    800041c8:	6442                	ld	s0,16(sp)
    800041ca:	6105                	addi	sp,sp,32
    800041cc:	8082                	ret

00000000800041ce <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800041ce:	1101                	addi	sp,sp,-32
    800041d0:	ec06                	sd	ra,24(sp)
    800041d2:	e822                	sd	s0,16(sp)
    800041d4:	e426                	sd	s1,8(sp)
    800041d6:	e04a                	sd	s2,0(sp)
    800041d8:	1000                	addi	s0,sp,32
    800041da:	84aa                	mv	s1,a0
    800041dc:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800041de:	00003597          	auipc	a1,0x3
    800041e2:	38a58593          	addi	a1,a1,906 # 80007568 <etext+0x568>
    800041e6:	0521                	addi	a0,a0,8
    800041e8:	a05fc0ef          	jal	80000bec <initlock>
  lk->name = name;
    800041ec:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    800041f0:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800041f4:	0204a423          	sw	zero,40(s1)
}
    800041f8:	60e2                	ld	ra,24(sp)
    800041fa:	6442                	ld	s0,16(sp)
    800041fc:	64a2                	ld	s1,8(sp)
    800041fe:	6902                	ld	s2,0(sp)
    80004200:	6105                	addi	sp,sp,32
    80004202:	8082                	ret

0000000080004204 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004204:	1101                	addi	sp,sp,-32
    80004206:	ec06                	sd	ra,24(sp)
    80004208:	e822                	sd	s0,16(sp)
    8000420a:	e426                	sd	s1,8(sp)
    8000420c:	e04a                	sd	s2,0(sp)
    8000420e:	1000                	addi	s0,sp,32
    80004210:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004212:	00850913          	addi	s2,a0,8
    80004216:	854a                	mv	a0,s2
    80004218:	a55fc0ef          	jal	80000c6c <acquire>
  while (lk->locked) {
    8000421c:	409c                	lw	a5,0(s1)
    8000421e:	cf91                	beqz	a5,8000423a <acquiresleep+0x36>
    sleep_prepare(lk);
    80004220:	8526                	mv	a0,s1
    80004222:	d83fd0ef          	jal	80001fa4 <sleep_prepare>
    release(&lk->lk);
    80004226:	854a                	mv	a0,s2
    80004228:	acdfc0ef          	jal	80000cf4 <release>
    sleep();
    8000422c:	db5fd0ef          	jal	80001fe0 <sleep>
    acquire(&lk->lk);
    80004230:	854a                	mv	a0,s2
    80004232:	a3bfc0ef          	jal	80000c6c <acquire>
  while (lk->locked) {
    80004236:	409c                	lw	a5,0(s1)
    80004238:	f7e5                	bnez	a5,80004220 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    8000423a:	4785                	li	a5,1
    8000423c:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    8000423e:	f4efd0ef          	jal	8000198c <myproc>
    80004242:	591c                	lw	a5,48(a0)
    80004244:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004246:	854a                	mv	a0,s2
    80004248:	aadfc0ef          	jal	80000cf4 <release>
}
    8000424c:	60e2                	ld	ra,24(sp)
    8000424e:	6442                	ld	s0,16(sp)
    80004250:	64a2                	ld	s1,8(sp)
    80004252:	6902                	ld	s2,0(sp)
    80004254:	6105                	addi	sp,sp,32
    80004256:	8082                	ret

0000000080004258 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004258:	1101                	addi	sp,sp,-32
    8000425a:	ec06                	sd	ra,24(sp)
    8000425c:	e822                	sd	s0,16(sp)
    8000425e:	e426                	sd	s1,8(sp)
    80004260:	e04a                	sd	s2,0(sp)
    80004262:	1000                	addi	s0,sp,32
    80004264:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004266:	00850913          	addi	s2,a0,8
    8000426a:	854a                	mv	a0,s2
    8000426c:	a01fc0ef          	jal	80000c6c <acquire>
  lk->locked = 0;
    80004270:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004274:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004278:	8526                	mv	a0,s1
    8000427a:	d97fd0ef          	jal	80002010 <wakeup>
  release(&lk->lk);
    8000427e:	854a                	mv	a0,s2
    80004280:	a75fc0ef          	jal	80000cf4 <release>
}
    80004284:	60e2                	ld	ra,24(sp)
    80004286:	6442                	ld	s0,16(sp)
    80004288:	64a2                	ld	s1,8(sp)
    8000428a:	6902                	ld	s2,0(sp)
    8000428c:	6105                	addi	sp,sp,32
    8000428e:	8082                	ret

0000000080004290 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80004290:	7179                	addi	sp,sp,-48
    80004292:	f406                	sd	ra,40(sp)
    80004294:	f022                	sd	s0,32(sp)
    80004296:	ec26                	sd	s1,24(sp)
    80004298:	e84a                	sd	s2,16(sp)
    8000429a:	1800                	addi	s0,sp,48
    8000429c:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    8000429e:	00850913          	addi	s2,a0,8
    800042a2:	854a                	mv	a0,s2
    800042a4:	9c9fc0ef          	jal	80000c6c <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800042a8:	409c                	lw	a5,0(s1)
    800042aa:	ef81                	bnez	a5,800042c2 <holdingsleep+0x32>
    800042ac:	4481                	li	s1,0
  release(&lk->lk);
    800042ae:	854a                	mv	a0,s2
    800042b0:	a45fc0ef          	jal	80000cf4 <release>
  return r;
}
    800042b4:	8526                	mv	a0,s1
    800042b6:	70a2                	ld	ra,40(sp)
    800042b8:	7402                	ld	s0,32(sp)
    800042ba:	64e2                	ld	s1,24(sp)
    800042bc:	6942                	ld	s2,16(sp)
    800042be:	6145                	addi	sp,sp,48
    800042c0:	8082                	ret
    800042c2:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800042c4:	0284a983          	lw	s3,40(s1)
    800042c8:	ec4fd0ef          	jal	8000198c <myproc>
    800042cc:	5904                	lw	s1,48(a0)
    800042ce:	413484b3          	sub	s1,s1,s3
    800042d2:	0014b493          	seqz	s1,s1
    800042d6:	69a2                	ld	s3,8(sp)
    800042d8:	bfd9                	j	800042ae <holdingsleep+0x1e>

00000000800042da <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800042da:	1141                	addi	sp,sp,-16
    800042dc:	e406                	sd	ra,8(sp)
    800042de:	e022                	sd	s0,0(sp)
    800042e0:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800042e2:	00003597          	auipc	a1,0x3
    800042e6:	29658593          	addi	a1,a1,662 # 80007578 <etext+0x578>
    800042ea:	0001e517          	auipc	a0,0x1e
    800042ee:	35650513          	addi	a0,a0,854 # 80022640 <ftable>
    800042f2:	8fbfc0ef          	jal	80000bec <initlock>
}
    800042f6:	60a2                	ld	ra,8(sp)
    800042f8:	6402                	ld	s0,0(sp)
    800042fa:	0141                	addi	sp,sp,16
    800042fc:	8082                	ret

00000000800042fe <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    800042fe:	1101                	addi	sp,sp,-32
    80004300:	ec06                	sd	ra,24(sp)
    80004302:	e822                	sd	s0,16(sp)
    80004304:	e426                	sd	s1,8(sp)
    80004306:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004308:	0001e517          	auipc	a0,0x1e
    8000430c:	33850513          	addi	a0,a0,824 # 80022640 <ftable>
    80004310:	95dfc0ef          	jal	80000c6c <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004314:	0001e497          	auipc	s1,0x1e
    80004318:	34448493          	addi	s1,s1,836 # 80022658 <ftable+0x18>
    8000431c:	0001f717          	auipc	a4,0x1f
    80004320:	2dc70713          	addi	a4,a4,732 # 800235f8 <disk>
    if (f->ref == 0) {
    80004324:	40dc                	lw	a5,4(s1)
    80004326:	cf89                	beqz	a5,80004340 <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004328:	02848493          	addi	s1,s1,40
    8000432c:	fee49ce3          	bne	s1,a4,80004324 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004330:	0001e517          	auipc	a0,0x1e
    80004334:	31050513          	addi	a0,a0,784 # 80022640 <ftable>
    80004338:	9bdfc0ef          	jal	80000cf4 <release>
  return 0;
    8000433c:	4481                	li	s1,0
    8000433e:	a809                	j	80004350 <filealloc+0x52>
      f->ref = 1;
    80004340:	4785                	li	a5,1
    80004342:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004344:	0001e517          	auipc	a0,0x1e
    80004348:	2fc50513          	addi	a0,a0,764 # 80022640 <ftable>
    8000434c:	9a9fc0ef          	jal	80000cf4 <release>
}
    80004350:	8526                	mv	a0,s1
    80004352:	60e2                	ld	ra,24(sp)
    80004354:	6442                	ld	s0,16(sp)
    80004356:	64a2                	ld	s1,8(sp)
    80004358:	6105                	addi	sp,sp,32
    8000435a:	8082                	ret

000000008000435c <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    8000435c:	1101                	addi	sp,sp,-32
    8000435e:	ec06                	sd	ra,24(sp)
    80004360:	e822                	sd	s0,16(sp)
    80004362:	e426                	sd	s1,8(sp)
    80004364:	1000                	addi	s0,sp,32
    80004366:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004368:	0001e517          	auipc	a0,0x1e
    8000436c:	2d850513          	addi	a0,a0,728 # 80022640 <ftable>
    80004370:	8fdfc0ef          	jal	80000c6c <acquire>
  if (f->ref < 1)
    80004374:	40dc                	lw	a5,4(s1)
    80004376:	02f05063          	blez	a5,80004396 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    8000437a:	2785                	addiw	a5,a5,1
    8000437c:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    8000437e:	0001e517          	auipc	a0,0x1e
    80004382:	2c250513          	addi	a0,a0,706 # 80022640 <ftable>
    80004386:	96ffc0ef          	jal	80000cf4 <release>
  return f;
}
    8000438a:	8526                	mv	a0,s1
    8000438c:	60e2                	ld	ra,24(sp)
    8000438e:	6442                	ld	s0,16(sp)
    80004390:	64a2                	ld	s1,8(sp)
    80004392:	6105                	addi	sp,sp,32
    80004394:	8082                	ret
    panic("filedup");
    80004396:	00003517          	auipc	a0,0x3
    8000439a:	1ea50513          	addi	a0,a0,490 # 80007580 <etext+0x580>
    8000439e:	c96fc0ef          	jal	80000834 <panic>

00000000800043a2 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800043a2:	7139                	addi	sp,sp,-64
    800043a4:	fc06                	sd	ra,56(sp)
    800043a6:	f822                	sd	s0,48(sp)
    800043a8:	f426                	sd	s1,40(sp)
    800043aa:	0080                	addi	s0,sp,64
    800043ac:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800043ae:	0001e517          	auipc	a0,0x1e
    800043b2:	29250513          	addi	a0,a0,658 # 80022640 <ftable>
    800043b6:	8b7fc0ef          	jal	80000c6c <acquire>
  if (f->ref < 1)
    800043ba:	40dc                	lw	a5,4(s1)
    800043bc:	04f05a63          	blez	a5,80004410 <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    800043c0:	37fd                	addiw	a5,a5,-1
    800043c2:	c0dc                	sw	a5,4(s1)
    800043c4:	06f04063          	bgtz	a5,80004424 <fileclose+0x82>
    800043c8:	f04a                	sd	s2,32(sp)
    800043ca:	ec4e                	sd	s3,24(sp)
    800043cc:	e852                	sd	s4,16(sp)
    800043ce:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800043d0:	0004a903          	lw	s2,0(s1)
    800043d4:	0094c783          	lbu	a5,9(s1)
    800043d8:	89be                	mv	s3,a5
    800043da:	689c                	ld	a5,16(s1)
    800043dc:	8a3e                	mv	s4,a5
    800043de:	6c9c                	ld	a5,24(s1)
    800043e0:	8abe                	mv	s5,a5
  f->ref = 0;
    800043e2:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800043e6:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800043ea:	0001e517          	auipc	a0,0x1e
    800043ee:	25650513          	addi	a0,a0,598 # 80022640 <ftable>
    800043f2:	903fc0ef          	jal	80000cf4 <release>

  if (ff.type == FD_PIPE) {
    800043f6:	4785                	li	a5,1
    800043f8:	04f90163          	beq	s2,a5,8000443a <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    800043fc:	ffe9079b          	addiw	a5,s2,-2
    80004400:	4705                	li	a4,1
    80004402:	04f77563          	bgeu	a4,a5,8000444c <fileclose+0xaa>
    80004406:	7902                	ld	s2,32(sp)
    80004408:	69e2                	ld	s3,24(sp)
    8000440a:	6a42                	ld	s4,16(sp)
    8000440c:	6aa2                	ld	s5,8(sp)
    8000440e:	a00d                	j	80004430 <fileclose+0x8e>
    80004410:	f04a                	sd	s2,32(sp)
    80004412:	ec4e                	sd	s3,24(sp)
    80004414:	e852                	sd	s4,16(sp)
    80004416:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004418:	00003517          	auipc	a0,0x3
    8000441c:	17050513          	addi	a0,a0,368 # 80007588 <etext+0x588>
    80004420:	c14fc0ef          	jal	80000834 <panic>
    release(&ftable.lock);
    80004424:	0001e517          	auipc	a0,0x1e
    80004428:	21c50513          	addi	a0,a0,540 # 80022640 <ftable>
    8000442c:	8c9fc0ef          	jal	80000cf4 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004430:	70e2                	ld	ra,56(sp)
    80004432:	7442                	ld	s0,48(sp)
    80004434:	74a2                	ld	s1,40(sp)
    80004436:	6121                	addi	sp,sp,64
    80004438:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    8000443a:	85ce                	mv	a1,s3
    8000443c:	8552                	mv	a0,s4
    8000443e:	36a000ef          	jal	800047a8 <pipeclose>
    80004442:	7902                	ld	s2,32(sp)
    80004444:	69e2                	ld	s3,24(sp)
    80004446:	6a42                	ld	s4,16(sp)
    80004448:	6aa2                	ld	s5,8(sp)
    8000444a:	b7dd                	j	80004430 <fileclose+0x8e>
    begin_op();
    8000444c:	a9dff0ef          	jal	80003ee8 <begin_op>
    iput(ff.ip);
    80004450:	8556                	mv	a0,s5
    80004452:	9a0ff0ef          	jal	800035f2 <iput>
    end_op();
    80004456:	b1fff0ef          	jal	80003f74 <end_op>
    8000445a:	7902                	ld	s2,32(sp)
    8000445c:	69e2                	ld	s3,24(sp)
    8000445e:	6a42                	ld	s4,16(sp)
    80004460:	6aa2                	ld	s5,8(sp)
    80004462:	b7f9                	j	80004430 <fileclose+0x8e>

0000000080004464 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004464:	715d                	addi	sp,sp,-80
    80004466:	e486                	sd	ra,72(sp)
    80004468:	e0a2                	sd	s0,64(sp)
    8000446a:	fc26                	sd	s1,56(sp)
    8000446c:	f052                	sd	s4,32(sp)
    8000446e:	0880                	addi	s0,sp,80
    80004470:	84aa                	mv	s1,a0
    80004472:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    80004474:	d18fd0ef          	jal	8000198c <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    80004478:	409c                	lw	a5,0(s1)
    8000447a:	37f9                	addiw	a5,a5,-2
    8000447c:	4705                	li	a4,1
    8000447e:	04f76963          	bltu	a4,a5,800044d0 <filestat+0x6c>
    80004482:	f84a                	sd	s2,48(sp)
    80004484:	f44e                	sd	s3,40(sp)
    80004486:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    80004488:	fb840993          	addi	s3,s0,-72
    8000448c:	4661                	li	a2,24
    8000448e:	4581                	li	a1,0
    80004490:	854e                	mv	a0,s3
    80004492:	89bfc0ef          	jal	80000d2c <memset>
    ilock(f->ip);
    80004496:	6c88                	ld	a0,24(s1)
    80004498:	fd9fe0ef          	jal	80003470 <ilock>
    stati(f->ip, &st);
    8000449c:	85ce                	mv	a1,s3
    8000449e:	6c88                	ld	a0,24(s1)
    800044a0:	b7cff0ef          	jal	8000381c <stati>
    iunlock(f->ip);
    800044a4:	6c88                	ld	a0,24(s1)
    800044a6:	878ff0ef          	jal	8000351e <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    800044aa:	4761                	li	a4,24
    800044ac:	86ce                	mv	a3,s3
    800044ae:	8652                	mv	a2,s4
    800044b0:	04893583          	ld	a1,72(s2)
    800044b4:	05093503          	ld	a0,80(s2)
    800044b8:	90efd0ef          	jal	800015c6 <copyout>
    800044bc:	41f5551b          	sraiw	a0,a0,0x1f
    800044c0:	7942                	ld	s2,48(sp)
    800044c2:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800044c4:	60a6                	ld	ra,72(sp)
    800044c6:	6406                	ld	s0,64(sp)
    800044c8:	74e2                	ld	s1,56(sp)
    800044ca:	7a02                	ld	s4,32(sp)
    800044cc:	6161                	addi	sp,sp,80
    800044ce:	8082                	ret
  return -1;
    800044d0:	557d                	li	a0,-1
    800044d2:	bfcd                	j	800044c4 <filestat+0x60>

00000000800044d4 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800044d4:	7179                	addi	sp,sp,-48
    800044d6:	f406                	sd	ra,40(sp)
    800044d8:	f022                	sd	s0,32(sp)
    800044da:	e84a                	sd	s2,16(sp)
    800044dc:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    800044de:	00854783          	lbu	a5,8(a0)
    800044e2:	c3dd                	beqz	a5,80004588 <fileread+0xb4>
    800044e4:	ec26                	sd	s1,24(sp)
    800044e6:	e44e                	sd	s3,8(sp)
    800044e8:	84aa                	mv	s1,a0
    800044ea:	892e                	mv	s2,a1
    800044ec:	89b2                	mv	s3,a2
    800044ee:	01f6579b          	srliw	a5,a2,0x1f
    800044f2:	ebc9                	bnez	a5,80004584 <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    800044f4:	411c                	lw	a5,0(a0)
    800044f6:	4705                	li	a4,1
    800044f8:	04e78363          	beq	a5,a4,8000453e <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800044fc:	470d                	li	a4,3
    800044fe:	04e78763          	beq	a5,a4,8000454c <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004502:	4709                	li	a4,2
    80004504:	06e79a63          	bne	a5,a4,80004578 <fileread+0xa4>
    ilock(f->ip);
    80004508:	6d08                	ld	a0,24(a0)
    8000450a:	f67fe0ef          	jal	80003470 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    8000450e:	874e                	mv	a4,s3
    80004510:	5094                	lw	a3,32(s1)
    80004512:	864a                	mv	a2,s2
    80004514:	4585                	li	a1,1
    80004516:	6c88                	ld	a0,24(s1)
    80004518:	b32ff0ef          	jal	8000384a <readi>
    8000451c:	892a                	mv	s2,a0
    8000451e:	00a05563          	blez	a0,80004528 <fileread+0x54>
      f->off += r;
    80004522:	509c                	lw	a5,32(s1)
    80004524:	9fa9                	addw	a5,a5,a0
    80004526:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004528:	6c88                	ld	a0,24(s1)
    8000452a:	ff5fe0ef          	jal	8000351e <iunlock>
    8000452e:	64e2                	ld	s1,24(sp)
    80004530:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004532:	854a                	mv	a0,s2
    80004534:	70a2                	ld	ra,40(sp)
    80004536:	7402                	ld	s0,32(sp)
    80004538:	6942                	ld	s2,16(sp)
    8000453a:	6145                	addi	sp,sp,48
    8000453c:	8082                	ret
    r = piperead(f->pipe, addr, n);
    8000453e:	6908                	ld	a0,16(a0)
    80004540:	3e2000ef          	jal	80004922 <piperead>
    80004544:	892a                	mv	s2,a0
    80004546:	64e2                	ld	s1,24(sp)
    80004548:	69a2                	ld	s3,8(sp)
    8000454a:	b7e5                	j	80004532 <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    8000454c:	02451783          	lh	a5,36(a0)
    80004550:	03079693          	slli	a3,a5,0x30
    80004554:	92c1                	srli	a3,a3,0x30
    80004556:	4725                	li	a4,9
    80004558:	02d76b63          	bltu	a4,a3,8000458e <fileread+0xba>
    8000455c:	0792                	slli	a5,a5,0x4
    8000455e:	0001e717          	auipc	a4,0x1e
    80004562:	04270713          	addi	a4,a4,66 # 800225a0 <devsw>
    80004566:	97ba                	add	a5,a5,a4
    80004568:	639c                	ld	a5,0(a5)
    8000456a:	c79d                	beqz	a5,80004598 <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    8000456c:	4505                	li	a0,1
    8000456e:	9782                	jalr	a5
    80004570:	892a                	mv	s2,a0
    80004572:	64e2                	ld	s1,24(sp)
    80004574:	69a2                	ld	s3,8(sp)
    80004576:	bf75                	j	80004532 <fileread+0x5e>
    panic("fileread");
    80004578:	00003517          	auipc	a0,0x3
    8000457c:	02050513          	addi	a0,a0,32 # 80007598 <etext+0x598>
    80004580:	ab4fc0ef          	jal	80000834 <panic>
    80004584:	64e2                	ld	s1,24(sp)
    80004586:	69a2                	ld	s3,8(sp)
    return -1;
    80004588:	57fd                	li	a5,-1
    8000458a:	893e                	mv	s2,a5
    8000458c:	b75d                	j	80004532 <fileread+0x5e>
      return -1;
    8000458e:	57fd                	li	a5,-1
    80004590:	893e                	mv	s2,a5
    80004592:	64e2                	ld	s1,24(sp)
    80004594:	69a2                	ld	s3,8(sp)
    80004596:	bf71                	j	80004532 <fileread+0x5e>
    80004598:	57fd                	li	a5,-1
    8000459a:	893e                	mv	s2,a5
    8000459c:	64e2                	ld	s1,24(sp)
    8000459e:	69a2                	ld	s3,8(sp)
    800045a0:	bf49                	j	80004532 <fileread+0x5e>

00000000800045a2 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    800045a2:	00954783          	lbu	a5,9(a0)
    800045a6:	12078b63          	beqz	a5,800046dc <filewrite+0x13a>
{
    800045aa:	711d                	addi	sp,sp,-96
    800045ac:	ec86                	sd	ra,88(sp)
    800045ae:	e8a2                	sd	s0,80(sp)
    800045b0:	e0ca                	sd	s2,64(sp)
    800045b2:	f456                	sd	s5,40(sp)
    800045b4:	f05a                	sd	s6,32(sp)
    800045b6:	1080                	addi	s0,sp,96
    800045b8:	892a                	mv	s2,a0
    800045ba:	8b2e                	mv	s6,a1
    800045bc:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    800045be:	01f6579b          	srliw	a5,a2,0x1f
    800045c2:	0e079d63          	bnez	a5,800046bc <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    800045c6:	411c                	lw	a5,0(a0)
    800045c8:	4705                	li	a4,1
    800045ca:	02e78a63          	beq	a5,a4,800045fe <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800045ce:	470d                	li	a4,3
    800045d0:	02e78b63          	beq	a5,a4,80004606 <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    800045d4:	4709                	li	a4,2
    800045d6:	0ce79763          	bne	a5,a4,800046a4 <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    800045da:	0ec05763          	blez	a2,800046c8 <filewrite+0x126>
    800045de:	e4a6                	sd	s1,72(sp)
    800045e0:	fc4e                	sd	s3,56(sp)
    800045e2:	f852                	sd	s4,48(sp)
    800045e4:	ec5e                	sd	s7,24(sp)
    800045e6:	e862                	sd	s8,16(sp)
    800045e8:	e466                	sd	s9,8(sp)
    int i = 0;
    800045ea:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    800045ec:	6b85                	lui	s7,0x1
    800045ee:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800045f2:	6785                	lui	a5,0x1
    800045f4:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    800045f8:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800045fa:	4c05                	li	s8,1
    800045fc:	a8ad                	j	80004676 <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    800045fe:	6908                	ld	a0,16(a0)
    80004600:	206000ef          	jal	80004806 <pipewrite>
    80004604:	a849                	j	80004696 <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004606:	02451783          	lh	a5,36(a0)
    8000460a:	03079693          	slli	a3,a5,0x30
    8000460e:	92c1                	srli	a3,a3,0x30
    80004610:	4725                	li	a4,9
    80004612:	0ad76763          	bltu	a4,a3,800046c0 <filewrite+0x11e>
    80004616:	0792                	slli	a5,a5,0x4
    80004618:	0001e717          	auipc	a4,0x1e
    8000461c:	f8870713          	addi	a4,a4,-120 # 800225a0 <devsw>
    80004620:	97ba                	add	a5,a5,a4
    80004622:	679c                	ld	a5,8(a5)
    80004624:	c3c5                	beqz	a5,800046c4 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004626:	4505                	li	a0,1
    80004628:	9782                	jalr	a5
    8000462a:	a0b5                	j	80004696 <filewrite+0xf4>
      if (n1 > max)
    8000462c:	2981                	sext.w	s3,s3
      begin_op();
    8000462e:	8bbff0ef          	jal	80003ee8 <begin_op>
      ilock(f->ip);
    80004632:	01893503          	ld	a0,24(s2)
    80004636:	e3bfe0ef          	jal	80003470 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000463a:	874e                	mv	a4,s3
    8000463c:	02092683          	lw	a3,32(s2)
    80004640:	016a0633          	add	a2,s4,s6
    80004644:	85e2                	mv	a1,s8
    80004646:	01893503          	ld	a0,24(s2)
    8000464a:	af2ff0ef          	jal	8000393c <writei>
    8000464e:	84aa                	mv	s1,a0
    80004650:	00a05763          	blez	a0,8000465e <filewrite+0xbc>
        f->off += r;
    80004654:	02092783          	lw	a5,32(s2)
    80004658:	9fa9                	addw	a5,a5,a0
    8000465a:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    8000465e:	01893503          	ld	a0,24(s2)
    80004662:	ebdfe0ef          	jal	8000351e <iunlock>
      end_op();
    80004666:	90fff0ef          	jal	80003f74 <end_op>

      if (r != n1) {
    8000466a:	00999d63          	bne	s3,s1,80004684 <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    8000466e:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    80004672:	015a5963          	bge	s4,s5,80004684 <filewrite+0xe2>
      int n1 = n - i;
    80004676:	414a87bb          	subw	a5,s5,s4
    8000467a:	89be                	mv	s3,a5
      if (n1 > max)
    8000467c:	fafbd8e3          	bge	s7,a5,8000462c <filewrite+0x8a>
    80004680:	89e6                	mv	s3,s9
    80004682:	b76d                	j	8000462c <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    80004684:	054a9463          	bne	s5,s4,800046cc <filewrite+0x12a>
    80004688:	8556                	mv	a0,s5
    8000468a:	64a6                	ld	s1,72(sp)
    8000468c:	79e2                	ld	s3,56(sp)
    8000468e:	7a42                	ld	s4,48(sp)
    80004690:	6be2                	ld	s7,24(sp)
    80004692:	6c42                	ld	s8,16(sp)
    80004694:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004696:	60e6                	ld	ra,88(sp)
    80004698:	6446                	ld	s0,80(sp)
    8000469a:	6906                	ld	s2,64(sp)
    8000469c:	7aa2                	ld	s5,40(sp)
    8000469e:	7b02                	ld	s6,32(sp)
    800046a0:	6125                	addi	sp,sp,96
    800046a2:	8082                	ret
    800046a4:	e4a6                	sd	s1,72(sp)
    800046a6:	fc4e                	sd	s3,56(sp)
    800046a8:	f852                	sd	s4,48(sp)
    800046aa:	ec5e                	sd	s7,24(sp)
    800046ac:	e862                	sd	s8,16(sp)
    800046ae:	e466                	sd	s9,8(sp)
    panic("filewrite");
    800046b0:	00003517          	auipc	a0,0x3
    800046b4:	ef850513          	addi	a0,a0,-264 # 800075a8 <etext+0x5a8>
    800046b8:	97cfc0ef          	jal	80000834 <panic>
    return -1;
    800046bc:	557d                	li	a0,-1
    800046be:	bfe1                	j	80004696 <filewrite+0xf4>
      return -1;
    800046c0:	557d                	li	a0,-1
    800046c2:	bfd1                	j	80004696 <filewrite+0xf4>
    800046c4:	557d                	li	a0,-1
    800046c6:	bfc1                	j	80004696 <filewrite+0xf4>
    ret = (i == n ? n : -1);
    800046c8:	8532                	mv	a0,a2
    800046ca:	b7f1                	j	80004696 <filewrite+0xf4>
    800046cc:	557d                	li	a0,-1
    800046ce:	64a6                	ld	s1,72(sp)
    800046d0:	79e2                	ld	s3,56(sp)
    800046d2:	7a42                	ld	s4,48(sp)
    800046d4:	6be2                	ld	s7,24(sp)
    800046d6:	6c42                	ld	s8,16(sp)
    800046d8:	6ca2                	ld	s9,8(sp)
    800046da:	bf75                	j	80004696 <filewrite+0xf4>
    return -1;
    800046dc:	557d                	li	a0,-1
}
    800046de:	8082                	ret

00000000800046e0 <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800046e0:	7179                	addi	sp,sp,-48
    800046e2:	f406                	sd	ra,40(sp)
    800046e4:	f022                	sd	s0,32(sp)
    800046e6:	ec26                	sd	s1,24(sp)
    800046e8:	e052                	sd	s4,0(sp)
    800046ea:	1800                	addi	s0,sp,48
    800046ec:	84aa                	mv	s1,a0
    800046ee:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800046f0:	0005b023          	sd	zero,0(a1)
    800046f4:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800046f8:	c07ff0ef          	jal	800042fe <filealloc>
    800046fc:	e088                	sd	a0,0(s1)
    800046fe:	c549                	beqz	a0,80004788 <pipealloc+0xa8>
    80004700:	bffff0ef          	jal	800042fe <filealloc>
    80004704:	00aa3023          	sd	a0,0(s4)
    80004708:	cd25                	beqz	a0,80004780 <pipealloc+0xa0>
    8000470a:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    8000470c:	c42fc0ef          	jal	80000b4e <kalloc>
    80004710:	892a                	mv	s2,a0
    80004712:	c12d                	beqz	a0,80004774 <pipealloc+0x94>
    80004714:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004716:	4985                	li	s3,1
    80004718:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    8000471c:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004720:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004724:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004728:	00003597          	auipc	a1,0x3
    8000472c:	e9058593          	addi	a1,a1,-368 # 800075b8 <etext+0x5b8>
    80004730:	cbcfc0ef          	jal	80000bec <initlock>
  (*f0)->type = FD_PIPE;
    80004734:	609c                	ld	a5,0(s1)
    80004736:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    8000473a:	609c                	ld	a5,0(s1)
    8000473c:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004740:	609c                	ld	a5,0(s1)
    80004742:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004746:	609c                	ld	a5,0(s1)
    80004748:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    8000474c:	000a3783          	ld	a5,0(s4)
    80004750:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004754:	000a3783          	ld	a5,0(s4)
    80004758:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    8000475c:	000a3783          	ld	a5,0(s4)
    80004760:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004764:	000a3783          	ld	a5,0(s4)
    80004768:	0127b823          	sd	s2,16(a5)
  return 0;
    8000476c:	4501                	li	a0,0
    8000476e:	6942                	ld	s2,16(sp)
    80004770:	69a2                	ld	s3,8(sp)
    80004772:	a01d                	j	80004798 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    80004774:	6088                	ld	a0,0(s1)
    80004776:	c119                	beqz	a0,8000477c <pipealloc+0x9c>
    80004778:	6942                	ld	s2,16(sp)
    8000477a:	a029                	j	80004784 <pipealloc+0xa4>
    8000477c:	6942                	ld	s2,16(sp)
    8000477e:	a029                	j	80004788 <pipealloc+0xa8>
    80004780:	6088                	ld	a0,0(s1)
    80004782:	c10d                	beqz	a0,800047a4 <pipealloc+0xc4>
    fileclose(*f0);
    80004784:	c1fff0ef          	jal	800043a2 <fileclose>
  if (*f1)
    80004788:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    8000478c:	557d                	li	a0,-1
  if (*f1)
    8000478e:	c789                	beqz	a5,80004798 <pipealloc+0xb8>
    fileclose(*f1);
    80004790:	853e                	mv	a0,a5
    80004792:	c11ff0ef          	jal	800043a2 <fileclose>
  return -1;
    80004796:	557d                	li	a0,-1
}
    80004798:	70a2                	ld	ra,40(sp)
    8000479a:	7402                	ld	s0,32(sp)
    8000479c:	64e2                	ld	s1,24(sp)
    8000479e:	6a02                	ld	s4,0(sp)
    800047a0:	6145                	addi	sp,sp,48
    800047a2:	8082                	ret
  return -1;
    800047a4:	557d                	li	a0,-1
    800047a6:	bfcd                	j	80004798 <pipealloc+0xb8>

00000000800047a8 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800047a8:	1101                	addi	sp,sp,-32
    800047aa:	ec06                	sd	ra,24(sp)
    800047ac:	e822                	sd	s0,16(sp)
    800047ae:	e426                	sd	s1,8(sp)
    800047b0:	e04a                	sd	s2,0(sp)
    800047b2:	1000                	addi	s0,sp,32
    800047b4:	84aa                	mv	s1,a0
    800047b6:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800047b8:	cb4fc0ef          	jal	80000c6c <acquire>
  if (writable) {
    800047bc:	02090763          	beqz	s2,800047ea <pipeclose+0x42>
    pi->writeopen = 0;
    800047c0:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800047c4:	21848513          	addi	a0,s1,536
    800047c8:	849fd0ef          	jal	80002010 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    800047cc:	2204a783          	lw	a5,544(s1)
    800047d0:	e781                	bnez	a5,800047d8 <pipeclose+0x30>
    800047d2:	2244a783          	lw	a5,548(s1)
    800047d6:	c38d                	beqz	a5,800047f8 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    800047d8:	8526                	mv	a0,s1
    800047da:	d1afc0ef          	jal	80000cf4 <release>
}
    800047de:	60e2                	ld	ra,24(sp)
    800047e0:	6442                	ld	s0,16(sp)
    800047e2:	64a2                	ld	s1,8(sp)
    800047e4:	6902                	ld	s2,0(sp)
    800047e6:	6105                	addi	sp,sp,32
    800047e8:	8082                	ret
    pi->readopen = 0;
    800047ea:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    800047ee:	21c48513          	addi	a0,s1,540
    800047f2:	81ffd0ef          	jal	80002010 <wakeup>
    800047f6:	bfd9                	j	800047cc <pipeclose+0x24>
    release(&pi->lock);
    800047f8:	8526                	mv	a0,s1
    800047fa:	cfafc0ef          	jal	80000cf4 <release>
    kfree((char *)pi);
    800047fe:	8526                	mv	a0,s1
    80004800:	a66fc0ef          	jal	80000a66 <kfree>
    80004804:	bfe9                	j	800047de <pipeclose+0x36>

0000000080004806 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004806:	7159                	addi	sp,sp,-112
    80004808:	f486                	sd	ra,104(sp)
    8000480a:	f0a2                	sd	s0,96(sp)
    8000480c:	eca6                	sd	s1,88(sp)
    8000480e:	e8ca                	sd	s2,80(sp)
    80004810:	e4ce                	sd	s3,72(sp)
    80004812:	e0d2                	sd	s4,64(sp)
    80004814:	fc56                	sd	s5,56(sp)
    80004816:	1880                	addi	s0,sp,112
    80004818:	84aa                	mv	s1,a0
    8000481a:	8aae                	mv	s5,a1
    8000481c:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    8000481e:	96efd0ef          	jal	8000198c <myproc>
    80004822:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004824:	8526                	mv	a0,s1
    80004826:	c46fc0ef          	jal	80000c6c <acquire>
  while (i < n) {
    8000482a:	0f405a63          	blez	s4,8000491e <pipewrite+0x118>
    8000482e:	f85a                	sd	s6,48(sp)
    80004830:	f45e                	sd	s7,40(sp)
    80004832:	f062                	sd	s8,32(sp)
    80004834:	ec66                	sd	s9,24(sp)
    80004836:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004838:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    8000483a:	f9f40c13          	addi	s8,s0,-97
    8000483e:	4b85                	li	s7,1
    80004840:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004842:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80004846:	21c48c93          	addi	s9,s1,540
    8000484a:	a0a1                	j	80004892 <pipewrite+0x8c>
      release(&pi->lock);
    8000484c:	8526                	mv	a0,s1
    8000484e:	ca6fc0ef          	jal	80000cf4 <release>
      return -1;
    80004852:	597d                	li	s2,-1
    80004854:	7b42                	ld	s6,48(sp)
    80004856:	7ba2                	ld	s7,40(sp)
    80004858:	7c02                	ld	s8,32(sp)
    8000485a:	6ce2                	ld	s9,24(sp)
    8000485c:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    8000485e:	854a                	mv	a0,s2
    80004860:	70a6                	ld	ra,104(sp)
    80004862:	7406                	ld	s0,96(sp)
    80004864:	64e6                	ld	s1,88(sp)
    80004866:	6946                	ld	s2,80(sp)
    80004868:	69a6                	ld	s3,72(sp)
    8000486a:	6a06                	ld	s4,64(sp)
    8000486c:	7ae2                	ld	s5,56(sp)
    8000486e:	6165                	addi	sp,sp,112
    80004870:	8082                	ret
      wakeup(&pi->nread);
    80004872:	856a                	mv	a0,s10
    80004874:	f9cfd0ef          	jal	80002010 <wakeup>
      sleep_prepare(&pi->nwrite);
    80004878:	8566                	mv	a0,s9
    8000487a:	f2afd0ef          	jal	80001fa4 <sleep_prepare>
      release(&pi->lock);
    8000487e:	8526                	mv	a0,s1
    80004880:	c74fc0ef          	jal	80000cf4 <release>
      sleep();
    80004884:	f5cfd0ef          	jal	80001fe0 <sleep>
      acquire(&pi->lock);
    80004888:	8526                	mv	a0,s1
    8000488a:	be2fc0ef          	jal	80000c6c <acquire>
  while (i < n) {
    8000488e:	07495b63          	bge	s2,s4,80004904 <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004892:	2204a783          	lw	a5,544(s1)
    80004896:	dbdd                	beqz	a5,8000484c <pipewrite+0x46>
    80004898:	854e                	mv	a0,s3
    8000489a:	969fd0ef          	jal	80002202 <killed>
    8000489e:	f55d                	bnez	a0,8000484c <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    800048a0:	2184a783          	lw	a5,536(s1)
    800048a4:	21c4a703          	lw	a4,540(s1)
    800048a8:	2007879b          	addiw	a5,a5,512
    800048ac:	fcf703e3          	beq	a4,a5,80004872 <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    800048b0:	875e                	mv	a4,s7
    800048b2:	015906b3          	add	a3,s2,s5
    800048b6:	8662                	mv	a2,s8
    800048b8:	0489b583          	ld	a1,72(s3)
    800048bc:	0509b503          	ld	a0,80(s3)
    800048c0:	dcdfc0ef          	jal	8000168c <copyin>
    800048c4:	03650163          	beq	a0,s6,800048e6 <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    800048c8:	21c4a783          	lw	a5,540(s1)
    800048cc:	0017871b          	addiw	a4,a5,1
    800048d0:	20e4ae23          	sw	a4,540(s1)
    800048d4:	1ff7f793          	andi	a5,a5,511
    800048d8:	97a6                	add	a5,a5,s1
    800048da:	f9f44703          	lbu	a4,-97(s0)
    800048de:	00e78c23          	sb	a4,24(a5)
      i++;
    800048e2:	2905                	addiw	s2,s2,1
    800048e4:	b76d                	j	8000488e <pipewrite+0x88>
        if (i == 0)
    800048e6:	00090863          	beqz	s2,800048f6 <pipewrite+0xf0>
    800048ea:	7b42                	ld	s6,48(sp)
    800048ec:	7ba2                	ld	s7,40(sp)
    800048ee:	7c02                	ld	s8,32(sp)
    800048f0:	6ce2                	ld	s9,24(sp)
    800048f2:	6d42                	ld	s10,16(sp)
    800048f4:	a829                	j	8000490e <pipewrite+0x108>
          i = -1;
    800048f6:	892a                	mv	s2,a0
        break;
    800048f8:	7b42                	ld	s6,48(sp)
    800048fa:	7ba2                	ld	s7,40(sp)
    800048fc:	7c02                	ld	s8,32(sp)
    800048fe:	6ce2                	ld	s9,24(sp)
    80004900:	6d42                	ld	s10,16(sp)
    80004902:	a031                	j	8000490e <pipewrite+0x108>
    80004904:	7b42                	ld	s6,48(sp)
    80004906:	7ba2                	ld	s7,40(sp)
    80004908:	7c02                	ld	s8,32(sp)
    8000490a:	6ce2                	ld	s9,24(sp)
    8000490c:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    8000490e:	21848513          	addi	a0,s1,536
    80004912:	efefd0ef          	jal	80002010 <wakeup>
  release(&pi->lock);
    80004916:	8526                	mv	a0,s1
    80004918:	bdcfc0ef          	jal	80000cf4 <release>
  return i;
    8000491c:	b789                	j	8000485e <pipewrite+0x58>
  int i = 0;
    8000491e:	4901                	li	s2,0
    80004920:	b7fd                	j	8000490e <pipewrite+0x108>

0000000080004922 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004922:	711d                	addi	sp,sp,-96
    80004924:	ec86                	sd	ra,88(sp)
    80004926:	e8a2                	sd	s0,80(sp)
    80004928:	e4a6                	sd	s1,72(sp)
    8000492a:	e0ca                	sd	s2,64(sp)
    8000492c:	fc4e                	sd	s3,56(sp)
    8000492e:	f852                	sd	s4,48(sp)
    80004930:	f456                	sd	s5,40(sp)
    80004932:	1080                	addi	s0,sp,96
    80004934:	84aa                	mv	s1,a0
    80004936:	89ae                	mv	s3,a1
    80004938:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    8000493a:	852fd0ef          	jal	8000198c <myproc>
    8000493e:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004940:	8526                	mv	a0,s1
    80004942:	b2afc0ef          	jal	80000c6c <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004946:	0d505263          	blez	s5,80004a0a <piperead+0xe8>
    8000494a:	2184a703          	lw	a4,536(s1)
    8000494e:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004952:	21848a13          	addi	s4,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004956:	02f71e63          	bne	a4,a5,80004992 <piperead+0x70>
    8000495a:	2244a783          	lw	a5,548(s1)
    8000495e:	c3b9                	beqz	a5,800049a4 <piperead+0x82>
    if (killed(pr)) {
    80004960:	854a                	mv	a0,s2
    80004962:	8a1fd0ef          	jal	80002202 <killed>
    80004966:	e915                	bnez	a0,8000499a <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004968:	8552                	mv	a0,s4
    8000496a:	e3afd0ef          	jal	80001fa4 <sleep_prepare>
    release(&pi->lock);
    8000496e:	8526                	mv	a0,s1
    80004970:	b84fc0ef          	jal	80000cf4 <release>
    sleep();
    80004974:	e6cfd0ef          	jal	80001fe0 <sleep>
    acquire(&pi->lock);
    80004978:	8526                	mv	a0,s1
    8000497a:	af2fc0ef          	jal	80000c6c <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    8000497e:	2184a703          	lw	a4,536(s1)
    80004982:	21c4a783          	lw	a5,540(s1)
    80004986:	fcf70ae3          	beq	a4,a5,8000495a <piperead+0x38>
    8000498a:	f05a                	sd	s6,32(sp)
    8000498c:	ec5e                	sd	s7,24(sp)
    8000498e:	e862                	sd	s8,16(sp)
    80004990:	a829                	j	800049aa <piperead+0x88>
    80004992:	f05a                	sd	s6,32(sp)
    80004994:	ec5e                	sd	s7,24(sp)
    80004996:	e862                	sd	s8,16(sp)
    80004998:	a809                	j	800049aa <piperead+0x88>
      release(&pi->lock);
    8000499a:	8526                	mv	a0,s1
    8000499c:	b58fc0ef          	jal	80000cf4 <release>
      return -1;
    800049a0:	5a7d                	li	s4,-1
    800049a2:	a8a5                	j	80004a1a <piperead+0xf8>
    800049a4:	f05a                	sd	s6,32(sp)
    800049a6:	ec5e                	sd	s7,24(sp)
    800049a8:	e862                	sd	s8,16(sp)
{
    800049aa:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    800049ac:	faf40c13          	addi	s8,s0,-81
    800049b0:	4b85                	li	s7,1
    800049b2:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    800049b4:	2184a783          	lw	a5,536(s1)
    800049b8:	21c4a703          	lw	a4,540(s1)
    800049bc:	06f70e63          	beq	a4,a5,80004a38 <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    800049c0:	1ff7f793          	andi	a5,a5,511
    800049c4:	97a6                	add	a5,a5,s1
    800049c6:	0187c783          	lbu	a5,24(a5)
    800049ca:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    800049ce:	875e                	mv	a4,s7
    800049d0:	86e2                	mv	a3,s8
    800049d2:	864e                	mv	a2,s3
    800049d4:	04893583          	ld	a1,72(s2)
    800049d8:	05093503          	ld	a0,80(s2)
    800049dc:	bebfc0ef          	jal	800015c6 <copyout>
    800049e0:	01650f63          	beq	a0,s6,800049fe <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    800049e4:	2184a783          	lw	a5,536(s1)
    800049e8:	2785                	addiw	a5,a5,1
    800049ea:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    800049ee:	2a05                	addiw	s4,s4,1
    800049f0:	0985                	addi	s3,s3,1
    800049f2:	fd4a91e3          	bne	s5,s4,800049b4 <piperead+0x92>
    800049f6:	7b02                	ld	s6,32(sp)
    800049f8:	6be2                	ld	s7,24(sp)
    800049fa:	6c42                	ld	s8,16(sp)
    800049fc:	a801                	j	80004a0c <piperead+0xea>
      if (i == 0)
    800049fe:	020a0863          	beqz	s4,80004a2e <piperead+0x10c>
    80004a02:	7b02                	ld	s6,32(sp)
    80004a04:	6be2                	ld	s7,24(sp)
    80004a06:	6c42                	ld	s8,16(sp)
    80004a08:	a011                	j	80004a0c <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004a0a:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004a0c:	21c48513          	addi	a0,s1,540
    80004a10:	e00fd0ef          	jal	80002010 <wakeup>
  release(&pi->lock);
    80004a14:	8526                	mv	a0,s1
    80004a16:	adefc0ef          	jal	80000cf4 <release>
  return i;
}
    80004a1a:	8552                	mv	a0,s4
    80004a1c:	60e6                	ld	ra,88(sp)
    80004a1e:	6446                	ld	s0,80(sp)
    80004a20:	64a6                	ld	s1,72(sp)
    80004a22:	6906                	ld	s2,64(sp)
    80004a24:	79e2                	ld	s3,56(sp)
    80004a26:	7a42                	ld	s4,48(sp)
    80004a28:	7aa2                	ld	s5,40(sp)
    80004a2a:	6125                	addi	sp,sp,96
    80004a2c:	8082                	ret
        i = -1;
    80004a2e:	8a2a                	mv	s4,a0
    80004a30:	7b02                	ld	s6,32(sp)
    80004a32:	6be2                	ld	s7,24(sp)
    80004a34:	6c42                	ld	s8,16(sp)
    80004a36:	bfd9                	j	80004a0c <piperead+0xea>
    80004a38:	7b02                	ld	s6,32(sp)
    80004a3a:	6be2                	ld	s7,24(sp)
    80004a3c:	6c42                	ld	s8,16(sp)
    80004a3e:	b7f9                	j	80004a0c <piperead+0xea>

0000000080004a40 <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004a40:	1141                	addi	sp,sp,-16
    80004a42:	e406                	sd	ra,8(sp)
    80004a44:	e022                	sd	s0,0(sp)
    80004a46:	0800                	addi	s0,sp,16
    80004a48:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80004a4a:	0035151b          	slliw	a0,a0,0x3
    80004a4e:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80004a50:	8b89                	andi	a5,a5,2
    80004a52:	c399                	beqz	a5,80004a58 <flags2perm+0x18>
    perm |= PTE_W;
    80004a54:	00456513          	ori	a0,a0,4
  return perm;
}
    80004a58:	60a2                	ld	ra,8(sp)
    80004a5a:	6402                	ld	s0,0(sp)
    80004a5c:	0141                	addi	sp,sp,16
    80004a5e:	8082                	ret

0000000080004a60 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004a60:	de010113          	addi	sp,sp,-544
    80004a64:	20113c23          	sd	ra,536(sp)
    80004a68:	20813823          	sd	s0,528(sp)
    80004a6c:	20913423          	sd	s1,520(sp)
    80004a70:	21213023          	sd	s2,512(sp)
    80004a74:	1400                	addi	s0,sp,544
    80004a76:	892a                	mv	s2,a0
    80004a78:	dea43823          	sd	a0,-528(s0)
    80004a7c:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004a80:	f0dfc0ef          	jal	8000198c <myproc>
    80004a84:	84aa                	mv	s1,a0

  begin_op();
    80004a86:	c62ff0ef          	jal	80003ee8 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004a8a:	854a                	mv	a0,s2
    80004a8c:	a7eff0ef          	jal	80003d0a <namei>
    80004a90:	cd21                	beqz	a0,80004ae8 <kexec+0x88>
    80004a92:	fbd2                	sd	s4,496(sp)
    80004a94:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004a96:	9dbfe0ef          	jal	80003470 <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004a9a:	04000713          	li	a4,64
    80004a9e:	4681                	li	a3,0
    80004aa0:	e5040613          	addi	a2,s0,-432
    80004aa4:	4581                	li	a1,0
    80004aa6:	8552                	mv	a0,s4
    80004aa8:	da3fe0ef          	jal	8000384a <readi>
    80004aac:	04000793          	li	a5,64
    80004ab0:	00f51a63          	bne	a0,a5,80004ac4 <kexec+0x64>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004ab4:	e5042703          	lw	a4,-432(s0)
    80004ab8:	464c47b7          	lui	a5,0x464c4
    80004abc:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004ac0:	02f70863          	beq	a4,a5,80004af0 <kexec+0x90>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80004ac4:	8552                	mv	a0,s4
    80004ac6:	bfffe0ef          	jal	800036c4 <iunlockput>
    end_op();
    80004aca:	caaff0ef          	jal	80003f74 <end_op>
  }
  return -1;
    80004ace:	557d                	li	a0,-1
    80004ad0:	7a5e                	ld	s4,496(sp)
}
    80004ad2:	21813083          	ld	ra,536(sp)
    80004ad6:	21013403          	ld	s0,528(sp)
    80004ada:	20813483          	ld	s1,520(sp)
    80004ade:	20013903          	ld	s2,512(sp)
    80004ae2:	22010113          	addi	sp,sp,544
    80004ae6:	8082                	ret
    end_op();
    80004ae8:	c8cff0ef          	jal	80003f74 <end_op>
    return -1;
    80004aec:	557d                	li	a0,-1
    80004aee:	b7d5                	j	80004ad2 <kexec+0x72>
    80004af0:	f3da                	sd	s6,480(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004af2:	8526                	mv	a0,s1
    80004af4:	f9ffc0ef          	jal	80001a92 <proc_pagetable>
    80004af8:	8b2a                	mv	s6,a0
    80004afa:	26050e63          	beqz	a0,80004d76 <kexec+0x316>
    80004afe:	ffce                	sd	s3,504(sp)
    80004b00:	f7d6                	sd	s5,488(sp)
    80004b02:	efde                	sd	s7,472(sp)
    80004b04:	ebe2                	sd	s8,464(sp)
    80004b06:	e7e6                	sd	s9,456(sp)
    80004b08:	e3ea                	sd	s10,448(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004b0a:	e8845783          	lhu	a5,-376(s0)
    80004b0e:	14078263          	beqz	a5,80004c52 <kexec+0x1f2>
    80004b12:	ff6e                	sd	s11,440(sp)
    80004b14:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004b18:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004b1a:	4d01                	li	s10,0
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004b1c:	03800d93          	li	s11,56
    if (ph.vaddr % PGSIZE != 0)
    80004b20:	6c85                	lui	s9,0x1
    80004b22:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004b26:	def43423          	sd	a5,-536(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80004b2a:	6a85                	lui	s5,0x1
    80004b2c:	a085                	j	80004b8c <kexec+0x12c>
      panic("loadseg: address should exist");
    80004b2e:	00003517          	auipc	a0,0x3
    80004b32:	a9250513          	addi	a0,a0,-1390 # 800075c0 <etext+0x5c0>
    80004b36:	cfffb0ef          	jal	80000834 <panic>
    if (sz - i < PGSIZE)
    80004b3a:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80004b3c:	874a                	mv	a4,s2
    80004b3e:	009b86bb          	addw	a3,s7,s1
    80004b42:	4581                	li	a1,0
    80004b44:	8552                	mv	a0,s4
    80004b46:	d05fe0ef          	jal	8000384a <readi>
    80004b4a:	22a91a63          	bne	s2,a0,80004d7e <kexec+0x31e>
  for (i = 0; i < sz; i += PGSIZE) {
    80004b4e:	009a84bb          	addw	s1,s5,s1
    80004b52:	0334f263          	bgeu	s1,s3,80004b76 <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80004b56:	02049593          	slli	a1,s1,0x20
    80004b5a:	9181                	srli	a1,a1,0x20
    80004b5c:	95e2                	add	a1,a1,s8
    80004b5e:	855a                	mv	a0,s6
    80004b60:	cfcfc0ef          	jal	8000105c <walkaddr>
    80004b64:	862a                	mv	a2,a0
    if (pa == 0)
    80004b66:	d561                	beqz	a0,80004b2e <kexec+0xce>
    if (sz - i < PGSIZE)
    80004b68:	409987bb          	subw	a5,s3,s1
    80004b6c:	893e                	mv	s2,a5
    80004b6e:	fcfcf6e3          	bgeu	s9,a5,80004b3a <kexec+0xda>
    80004b72:	8956                	mv	s2,s5
    80004b74:	b7d9                	j	80004b3a <kexec+0xda>
    sz = sz1;
    80004b76:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004b7a:	2d05                	addiw	s10,s10,1
    80004b7c:	e0843783          	ld	a5,-504(s0)
    80004b80:	0387869b          	addiw	a3,a5,56
    80004b84:	e8845783          	lhu	a5,-376(s0)
    80004b88:	06fd5d63          	bge	s10,a5,80004c02 <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004b8c:	e0d43423          	sd	a3,-504(s0)
    80004b90:	876e                	mv	a4,s11
    80004b92:	e1840613          	addi	a2,s0,-488
    80004b96:	4581                	li	a1,0
    80004b98:	8552                	mv	a0,s4
    80004b9a:	cb1fe0ef          	jal	8000384a <readi>
    80004b9e:	1db51e63          	bne	a0,s11,80004d7a <kexec+0x31a>
    if (ph.type != ELF_PROG_LOAD)
    80004ba2:	e1842783          	lw	a5,-488(s0)
    80004ba6:	4705                	li	a4,1
    80004ba8:	fce799e3          	bne	a5,a4,80004b7a <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    80004bac:	e4043483          	ld	s1,-448(s0)
    80004bb0:	e3843783          	ld	a5,-456(s0)
    80004bb4:	1ef4e363          	bltu	s1,a5,80004d9a <kexec+0x33a>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80004bb8:	e2843783          	ld	a5,-472(s0)
    80004bbc:	94be                	add	s1,s1,a5
    80004bbe:	1ef4e163          	bltu	s1,a5,80004da0 <kexec+0x340>
    if (ph.vaddr % PGSIZE != 0)
    80004bc2:	de843703          	ld	a4,-536(s0)
    80004bc6:	8ff9                	and	a5,a5,a4
    80004bc8:	1c079f63          	bnez	a5,80004da6 <kexec+0x346>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80004bcc:	e1c42503          	lw	a0,-484(s0)
    80004bd0:	e71ff0ef          	jal	80004a40 <flags2perm>
    80004bd4:	86aa                	mv	a3,a0
    80004bd6:	8626                	mv	a2,s1
    80004bd8:	85ca                	mv	a1,s2
    80004bda:	855a                	mv	a0,s6
    80004bdc:	f56fc0ef          	jal	80001332 <uvmalloc>
    80004be0:	dea43c23          	sd	a0,-520(s0)
    80004be4:	1c050463          	beqz	a0,80004dac <kexec+0x34c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004be8:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004bec:	00098863          	beqz	s3,80004bfc <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004bf0:	e2843c03          	ld	s8,-472(s0)
    80004bf4:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004bf8:	4481                	li	s1,0
    80004bfa:	bfb1                	j	80004b56 <kexec+0xf6>
    sz = sz1;
    80004bfc:	df843903          	ld	s2,-520(s0)
    80004c00:	bfad                	j	80004b7a <kexec+0x11a>
    80004c02:	7dfa                	ld	s11,440(sp)
  iunlockput(ip);
    80004c04:	8552                	mv	a0,s4
    80004c06:	abffe0ef          	jal	800036c4 <iunlockput>
  end_op();
    80004c0a:	b6aff0ef          	jal	80003f74 <end_op>
  p = myproc();
    80004c0e:	d7ffc0ef          	jal	8000198c <myproc>
    80004c12:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004c14:	04853a83          	ld	s5,72(a0)
  sz = PGROUNDUP(sz);
    80004c18:	6c05                	lui	s8,0x1
    80004c1a:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    80004c1c:	9c4a                	add	s8,s8,s2
    80004c1e:	77fd                	lui	a5,0xfffff
    80004c20:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80004c24:	4691                	li	a3,4
    80004c26:	6609                	lui	a2,0x2
    80004c28:	9662                	add	a2,a2,s8
    80004c2a:	85e2                	mv	a1,s8
    80004c2c:	855a                	mv	a0,s6
    80004c2e:	f04fc0ef          	jal	80001332 <uvmalloc>
    80004c32:	892a                	mv	s2,a0
    80004c34:	e10d                	bnez	a0,80004c56 <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    80004c36:	85e2                	mv	a1,s8
    80004c38:	855a                	mv	a0,s6
    80004c3a:	eddfc0ef          	jal	80001b16 <proc_freepagetable>
  return -1;
    80004c3e:	557d                	li	a0,-1
    80004c40:	79fe                	ld	s3,504(sp)
    80004c42:	7a5e                	ld	s4,496(sp)
    80004c44:	7abe                	ld	s5,488(sp)
    80004c46:	7b1e                	ld	s6,480(sp)
    80004c48:	6bfe                	ld	s7,472(sp)
    80004c4a:	6c5e                	ld	s8,464(sp)
    80004c4c:	6cbe                	ld	s9,456(sp)
    80004c4e:	6d1e                	ld	s10,448(sp)
    80004c50:	b549                	j	80004ad2 <kexec+0x72>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004c52:	4901                	li	s2,0
    80004c54:	bf45                	j	80004c04 <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80004c56:	75f9                	lui	a1,0xffffe
    80004c58:	95aa                	add	a1,a1,a0
    80004c5a:	855a                	mv	a0,s6
    80004c5c:	8a9fc0ef          	jal	80001504 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004c60:	80090a13          	addi	s4,s2,-2048
    80004c64:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    80004c68:	e0043783          	ld	a5,-512(s0)
    80004c6c:	6388                	ld	a0,0(a5)
    80004c6e:	c545                	beqz	a0,80004d16 <kexec+0x2b6>
  sp = sz;
    80004c70:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80004c72:	4481                	li	s1,0
    ustack[argc] = sp;
    80004c74:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80004c78:	a3efc0ef          	jal	80000eb6 <strlen>
    80004c7c:	0015079b          	addiw	a5,a0,1
    80004c80:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004c84:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80004c88:	134c6563          	bltu	s8,s4,80004db2 <kexec+0x352>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004c8c:	e0043d03          	ld	s10,-512(s0)
    80004c90:	000d3c83          	ld	s9,0(s10)
    80004c94:	8566                	mv	a0,s9
    80004c96:	a20fc0ef          	jal	80000eb6 <strlen>
    80004c9a:	0015071b          	addiw	a4,a0,1
    80004c9e:	86e6                	mv	a3,s9
    80004ca0:	8662                	mv	a2,s8
    80004ca2:	85ca                	mv	a1,s2
    80004ca4:	855a                	mv	a0,s6
    80004ca6:	921fc0ef          	jal	800015c6 <copyout>
    80004caa:	10054663          	bltz	a0,80004db6 <kexec+0x356>
    ustack[argc] = sp;
    80004cae:	00349793          	slli	a5,s1,0x3
    80004cb2:	97de                	add	a5,a5,s7
    80004cb4:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffdb8c8>
  for (argc = 0; argv[argc]; argc++) {
    80004cb8:	0485                	addi	s1,s1,1
    80004cba:	008d0793          	addi	a5,s10,8
    80004cbe:	e0f43023          	sd	a5,-512(s0)
    80004cc2:	008d3503          	ld	a0,8(s10)
    80004cc6:	f94d                	bnez	a0,80004c78 <kexec+0x218>
  ustack[argc] = 0;
    80004cc8:	00349793          	slli	a5,s1,0x3
    80004ccc:	f9078793          	addi	a5,a5,-112
    80004cd0:	97a2                	add	a5,a5,s0
    80004cd2:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80004cd6:	00349713          	slli	a4,s1,0x3
    80004cda:	0721                	addi	a4,a4,8
    80004cdc:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    80004ce0:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    80004ce4:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    80004ce6:	f54be8e3          	bltu	s7,s4,80004c36 <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80004cea:	e9040693          	addi	a3,s0,-368
    80004cee:	865e                	mv	a2,s7
    80004cf0:	85ca                	mv	a1,s2
    80004cf2:	855a                	mv	a0,s6
    80004cf4:	8d3fc0ef          	jal	800015c6 <copyout>
    80004cf8:	f2054fe3          	bltz	a0,80004c36 <kexec+0x1d6>
  p->trapframe->a1 = sp;
    80004cfc:	0589b783          	ld	a5,88(s3)
    80004d00:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    80004d04:	df043783          	ld	a5,-528(s0)
    80004d08:	0007c703          	lbu	a4,0(a5)
    80004d0c:	c30d                	beqz	a4,80004d2e <kexec+0x2ce>
    80004d0e:	0785                	addi	a5,a5,1
    if (*s == '/')
    80004d10:	02f00693          	li	a3,47
    80004d14:	a801                	j	80004d24 <kexec+0x2c4>
  sp = sz;
    80004d16:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80004d18:	4481                	li	s1,0
    80004d1a:	b77d                	j	80004cc8 <kexec+0x268>
  for (last = s = path; *s; s++)
    80004d1c:	0785                	addi	a5,a5,1
    80004d1e:	fff7c703          	lbu	a4,-1(a5)
    80004d22:	c711                	beqz	a4,80004d2e <kexec+0x2ce>
    if (*s == '/')
    80004d24:	fed71ce3          	bne	a4,a3,80004d1c <kexec+0x2bc>
      last = s + 1;
    80004d28:	def43823          	sd	a5,-528(s0)
    80004d2c:	bfc5                	j	80004d1c <kexec+0x2bc>
  safestrcpy(p->name, last, sizeof(p->name));
    80004d2e:	4641                	li	a2,16
    80004d30:	df043583          	ld	a1,-528(s0)
    80004d34:	15898513          	addi	a0,s3,344
    80004d38:	948fc0ef          	jal	80000e80 <safestrcpy>
  oldpagetable = p->pagetable;
    80004d3c:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80004d40:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80004d44:	0529b423          	sd	s2,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80004d48:	0589b783          	ld	a5,88(s3)
    80004d4c:	e6843703          	ld	a4,-408(s0)
    80004d50:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80004d52:	0589b783          	ld	a5,88(s3)
    80004d56:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004d5a:	85d6                	mv	a1,s5
    80004d5c:	dbbfc0ef          	jal	80001b16 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004d60:	0004851b          	sext.w	a0,s1
    80004d64:	79fe                	ld	s3,504(sp)
    80004d66:	7a5e                	ld	s4,496(sp)
    80004d68:	7abe                	ld	s5,488(sp)
    80004d6a:	7b1e                	ld	s6,480(sp)
    80004d6c:	6bfe                	ld	s7,472(sp)
    80004d6e:	6c5e                	ld	s8,464(sp)
    80004d70:	6cbe                	ld	s9,456(sp)
    80004d72:	6d1e                	ld	s10,448(sp)
    80004d74:	bbb9                	j	80004ad2 <kexec+0x72>
    80004d76:	7b1e                	ld	s6,480(sp)
    80004d78:	b3b1                	j	80004ac4 <kexec+0x64>
    80004d7a:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    80004d7e:	df843583          	ld	a1,-520(s0)
    80004d82:	855a                	mv	a0,s6
    80004d84:	d93fc0ef          	jal	80001b16 <proc_freepagetable>
  if (ip) {
    80004d88:	79fe                	ld	s3,504(sp)
    80004d8a:	7abe                	ld	s5,488(sp)
    80004d8c:	7b1e                	ld	s6,480(sp)
    80004d8e:	6bfe                	ld	s7,472(sp)
    80004d90:	6c5e                	ld	s8,464(sp)
    80004d92:	6cbe                	ld	s9,456(sp)
    80004d94:	6d1e                	ld	s10,448(sp)
    80004d96:	7dfa                	ld	s11,440(sp)
    80004d98:	b335                	j	80004ac4 <kexec+0x64>
    80004d9a:	df243c23          	sd	s2,-520(s0)
    80004d9e:	b7c5                	j	80004d7e <kexec+0x31e>
    80004da0:	df243c23          	sd	s2,-520(s0)
    80004da4:	bfe9                	j	80004d7e <kexec+0x31e>
    80004da6:	df243c23          	sd	s2,-520(s0)
    80004daa:	bfd1                	j	80004d7e <kexec+0x31e>
    80004dac:	df243c23          	sd	s2,-520(s0)
    80004db0:	b7f9                	j	80004d7e <kexec+0x31e>
  sz = sz1;
    80004db2:	8c4a                	mv	s8,s2
    80004db4:	b549                	j	80004c36 <kexec+0x1d6>
    80004db6:	8c4a                	mv	s8,s2
    80004db8:	bdbd                	j	80004c36 <kexec+0x1d6>

0000000080004dba <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004dba:	7179                	addi	sp,sp,-48
    80004dbc:	f406                	sd	ra,40(sp)
    80004dbe:	f022                	sd	s0,32(sp)
    80004dc0:	ec26                	sd	s1,24(sp)
    80004dc2:	e84a                	sd	s2,16(sp)
    80004dc4:	1800                	addi	s0,sp,48
    80004dc6:	892e                	mv	s2,a1
    80004dc8:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004dca:	fdc40593          	addi	a1,s0,-36
    80004dce:	c25fd0ef          	jal	800029f2 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80004dd2:	fdc42703          	lw	a4,-36(s0)
    80004dd6:	47bd                	li	a5,15
    80004dd8:	02e7ea63          	bltu	a5,a4,80004e0c <argfd+0x52>
    80004ddc:	bb1fc0ef          	jal	8000198c <myproc>
    80004de0:	fdc42703          	lw	a4,-36(s0)
    80004de4:	00371793          	slli	a5,a4,0x3
    80004de8:	0d078793          	addi	a5,a5,208
    80004dec:	953e                	add	a0,a0,a5
    80004dee:	611c                	ld	a5,0(a0)
    80004df0:	c385                	beqz	a5,80004e10 <argfd+0x56>
    return -1;
  if (pfd)
    80004df2:	00090463          	beqz	s2,80004dfa <argfd+0x40>
    *pfd = fd;
    80004df6:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80004dfa:	4501                	li	a0,0
  if (pf)
    80004dfc:	c091                	beqz	s1,80004e00 <argfd+0x46>
    *pf = f;
    80004dfe:	e09c                	sd	a5,0(s1)
}
    80004e00:	70a2                	ld	ra,40(sp)
    80004e02:	7402                	ld	s0,32(sp)
    80004e04:	64e2                	ld	s1,24(sp)
    80004e06:	6942                	ld	s2,16(sp)
    80004e08:	6145                	addi	sp,sp,48
    80004e0a:	8082                	ret
    return -1;
    80004e0c:	557d                	li	a0,-1
    80004e0e:	bfcd                	j	80004e00 <argfd+0x46>
    80004e10:	557d                	li	a0,-1
    80004e12:	b7fd                	j	80004e00 <argfd+0x46>

0000000080004e14 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004e14:	1101                	addi	sp,sp,-32
    80004e16:	ec06                	sd	ra,24(sp)
    80004e18:	e822                	sd	s0,16(sp)
    80004e1a:	e426                	sd	s1,8(sp)
    80004e1c:	1000                	addi	s0,sp,32
    80004e1e:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004e20:	b6dfc0ef          	jal	8000198c <myproc>
    80004e24:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80004e26:	0d050793          	addi	a5,a0,208
    80004e2a:	4501                	li	a0,0
    80004e2c:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80004e2e:	6398                	ld	a4,0(a5)
    80004e30:	cb19                	beqz	a4,80004e46 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    80004e32:	2505                	addiw	a0,a0,1
    80004e34:	07a1                	addi	a5,a5,8
    80004e36:	fed51ce3          	bne	a0,a3,80004e2e <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004e3a:	557d                	li	a0,-1
}
    80004e3c:	60e2                	ld	ra,24(sp)
    80004e3e:	6442                	ld	s0,16(sp)
    80004e40:	64a2                	ld	s1,8(sp)
    80004e42:	6105                	addi	sp,sp,32
    80004e44:	8082                	ret
      p->ofile[fd] = f;
    80004e46:	00351793          	slli	a5,a0,0x3
    80004e4a:	0d078793          	addi	a5,a5,208
    80004e4e:	963e                	add	a2,a2,a5
    80004e50:	e204                	sd	s1,0(a2)
      return fd;
    80004e52:	b7ed                	j	80004e3c <fdalloc+0x28>

0000000080004e54 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    80004e54:	715d                	addi	sp,sp,-80
    80004e56:	e486                	sd	ra,72(sp)
    80004e58:	e0a2                	sd	s0,64(sp)
    80004e5a:	fc26                	sd	s1,56(sp)
    80004e5c:	f84a                	sd	s2,48(sp)
    80004e5e:	f052                	sd	s4,32(sp)
    80004e60:	ec56                	sd	s5,24(sp)
    80004e62:	e85a                	sd	s6,16(sp)
    80004e64:	0880                	addi	s0,sp,80
    80004e66:	8a2e                	mv	s4,a1
    80004e68:	8ab2                	mv	s5,a2
    80004e6a:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    80004e6c:	fb040593          	addi	a1,s0,-80
    80004e70:	eb5fe0ef          	jal	80003d24 <nameiparent>
    80004e74:	84aa                	mv	s1,a0
    80004e76:	12050f63          	beqz	a0,80004fb4 <create+0x160>
    return 0;

  ilock(dp);
    80004e7a:	df6fe0ef          	jal	80003470 <ilock>

  if (dp->nlink == 0) {
    80004e7e:	04a49783          	lh	a5,74(s1)
    80004e82:	cbb9                	beqz	a5,80004ed8 <create+0x84>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    80004e84:	7761                	lui	a4,0xffff8
    80004e86:	0705                	addi	a4,a4,1 # ffffffffffff8001 <end+0xffffffff7ffd48c9>
    80004e88:	97ba                	add	a5,a5,a4
    80004e8a:	e781                	bnez	a5,80004e92 <create+0x3e>
    80004e8c:	fffa0793          	addi	a5,s4,-1
    80004e90:	cba9                	beqz	a5,80004ee2 <create+0x8e>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004e92:	4601                	li	a2,0
    80004e94:	fb040593          	addi	a1,s0,-80
    80004e98:	8526                	mv	a0,s1
    80004e9a:	bbffe0ef          	jal	80003a58 <dirlookup>
    80004e9e:	892a                	mv	s2,a0
    80004ea0:	c939                	beqz	a0,80004ef6 <create+0xa2>
    iunlockput(dp);
    80004ea2:	8526                	mv	a0,s1
    80004ea4:	821fe0ef          	jal	800036c4 <iunlockput>
    ilock(ip);
    80004ea8:	854a                	mv	a0,s2
    80004eaa:	dc6fe0ef          	jal	80003470 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004eae:	4789                	li	a5,2
    80004eb0:	02fa1e63          	bne	s4,a5,80004eec <create+0x98>
    80004eb4:	04495783          	lhu	a5,68(s2)
    80004eb8:	37f9                	addiw	a5,a5,-2
    80004eba:	17c2                	slli	a5,a5,0x30
    80004ebc:	93c1                	srli	a5,a5,0x30
    80004ebe:	4705                	li	a4,1
    80004ec0:	02f76663          	bltu	a4,a5,80004eec <create+0x98>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004ec4:	854a                	mv	a0,s2
    80004ec6:	60a6                	ld	ra,72(sp)
    80004ec8:	6406                	ld	s0,64(sp)
    80004eca:	74e2                	ld	s1,56(sp)
    80004ecc:	7942                	ld	s2,48(sp)
    80004ece:	7a02                	ld	s4,32(sp)
    80004ed0:	6ae2                	ld	s5,24(sp)
    80004ed2:	6b42                	ld	s6,16(sp)
    80004ed4:	6161                	addi	sp,sp,80
    80004ed6:	8082                	ret
    iunlockput(dp);
    80004ed8:	8526                	mv	a0,s1
    80004eda:	feafe0ef          	jal	800036c4 <iunlockput>
    return 0;
    80004ede:	4901                	li	s2,0
    80004ee0:	b7d5                	j	80004ec4 <create+0x70>
    iunlockput(dp);
    80004ee2:	8526                	mv	a0,s1
    80004ee4:	fe0fe0ef          	jal	800036c4 <iunlockput>
    return 0;
    80004ee8:	4901                	li	s2,0
    80004eea:	bfe9                	j	80004ec4 <create+0x70>
    iunlockput(ip);
    80004eec:	854a                	mv	a0,s2
    80004eee:	fd6fe0ef          	jal	800036c4 <iunlockput>
    return 0;
    80004ef2:	4901                	li	s2,0
    80004ef4:	bfc1                	j	80004ec4 <create+0x70>
    80004ef6:	f44e                	sd	s3,40(sp)
  if ((ip = ialloc(dp->dev, type)) == 0) {
    80004ef8:	85d2                	mv	a1,s4
    80004efa:	4088                	lw	a0,0(s1)
    80004efc:	c04fe0ef          	jal	80003300 <ialloc>
    80004f00:	89aa                	mv	s3,a0
    80004f02:	cd1d                	beqz	a0,80004f40 <create+0xec>
  ilock(ip);
    80004f04:	d6cfe0ef          	jal	80003470 <ilock>
  ip->major = major;
    80004f08:	05599323          	sh	s5,70(s3)
  ip->minor = minor;
    80004f0c:	05699423          	sh	s6,72(s3)
  ip->nlink = 1;
    80004f10:	4705                	li	a4,1
    80004f12:	04e99523          	sh	a4,74(s3)
  iupdate(ip);
    80004f16:	854e                	mv	a0,s3
    80004f18:	ca4fe0ef          	jal	800033bc <iupdate>
  if (type == T_DIR) { // Create . and .. entries.
    80004f1c:	4705                	li	a4,1
    80004f1e:	02ea0763          	beq	s4,a4,80004f4c <create+0xf8>
  if (dirlink(dp, name, ip->inum) < 0)
    80004f22:	0049a603          	lw	a2,4(s3)
    80004f26:	fb040593          	addi	a1,s0,-80
    80004f2a:	8526                	mv	a0,s1
    80004f2c:	d35fe0ef          	jal	80003c60 <dirlink>
    80004f30:	06054563          	bltz	a0,80004f9a <create+0x146>
  iunlockput(dp);
    80004f34:	8526                	mv	a0,s1
    80004f36:	f8efe0ef          	jal	800036c4 <iunlockput>
  return ip;
    80004f3a:	894e                	mv	s2,s3
    80004f3c:	79a2                	ld	s3,40(sp)
    80004f3e:	b759                	j	80004ec4 <create+0x70>
    iunlockput(dp);
    80004f40:	8526                	mv	a0,s1
    80004f42:	f82fe0ef          	jal	800036c4 <iunlockput>
    return 0;
    80004f46:	894e                	mv	s2,s3
    80004f48:	79a2                	ld	s3,40(sp)
    80004f4a:	bfad                	j	80004ec4 <create+0x70>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004f4c:	0049a603          	lw	a2,4(s3)
    80004f50:	00002597          	auipc	a1,0x2
    80004f54:	69058593          	addi	a1,a1,1680 # 800075e0 <etext+0x5e0>
    80004f58:	854e                	mv	a0,s3
    80004f5a:	d07fe0ef          	jal	80003c60 <dirlink>
    80004f5e:	02054e63          	bltz	a0,80004f9a <create+0x146>
    80004f62:	40d0                	lw	a2,4(s1)
    80004f64:	00002597          	auipc	a1,0x2
    80004f68:	68458593          	addi	a1,a1,1668 # 800075e8 <etext+0x5e8>
    80004f6c:	854e                	mv	a0,s3
    80004f6e:	cf3fe0ef          	jal	80003c60 <dirlink>
    80004f72:	02054463          	bltz	a0,80004f9a <create+0x146>
  if (dirlink(dp, name, ip->inum) < 0)
    80004f76:	0049a603          	lw	a2,4(s3)
    80004f7a:	fb040593          	addi	a1,s0,-80
    80004f7e:	8526                	mv	a0,s1
    80004f80:	ce1fe0ef          	jal	80003c60 <dirlink>
    80004f84:	00054b63          	bltz	a0,80004f9a <create+0x146>
    dp->nlink++; // for ".."
    80004f88:	04a4d783          	lhu	a5,74(s1)
    80004f8c:	2785                	addiw	a5,a5,1
    80004f8e:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004f92:	8526                	mv	a0,s1
    80004f94:	c28fe0ef          	jal	800033bc <iupdate>
    80004f98:	bf71                	j	80004f34 <create+0xe0>
  ip->nlink = 0;
    80004f9a:	04099523          	sh	zero,74(s3)
  iupdate(ip);
    80004f9e:	854e                	mv	a0,s3
    80004fa0:	c1cfe0ef          	jal	800033bc <iupdate>
  iunlockput(ip);
    80004fa4:	854e                	mv	a0,s3
    80004fa6:	f1efe0ef          	jal	800036c4 <iunlockput>
  iunlockput(dp);
    80004faa:	8526                	mv	a0,s1
    80004fac:	f18fe0ef          	jal	800036c4 <iunlockput>
  return 0;
    80004fb0:	79a2                	ld	s3,40(sp)
    80004fb2:	bf09                	j	80004ec4 <create+0x70>
    return 0;
    80004fb4:	892a                	mv	s2,a0
    80004fb6:	b739                	j	80004ec4 <create+0x70>

0000000080004fb8 <sys_dup>:
{
    80004fb8:	7179                	addi	sp,sp,-48
    80004fba:	f406                	sd	ra,40(sp)
    80004fbc:	f022                	sd	s0,32(sp)
    80004fbe:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80004fc0:	fd840613          	addi	a2,s0,-40
    80004fc4:	4581                	li	a1,0
    80004fc6:	4501                	li	a0,0
    80004fc8:	df3ff0ef          	jal	80004dba <argfd>
    return -1;
    80004fcc:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    80004fce:	02054363          	bltz	a0,80004ff4 <sys_dup+0x3c>
    80004fd2:	ec26                	sd	s1,24(sp)
    80004fd4:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    80004fd6:	fd843483          	ld	s1,-40(s0)
    80004fda:	8526                	mv	a0,s1
    80004fdc:	e39ff0ef          	jal	80004e14 <fdalloc>
    80004fe0:	892a                	mv	s2,a0
    return -1;
    80004fe2:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    80004fe4:	00054d63          	bltz	a0,80004ffe <sys_dup+0x46>
  filedup(f);
    80004fe8:	8526                	mv	a0,s1
    80004fea:	b72ff0ef          	jal	8000435c <filedup>
  return fd;
    80004fee:	87ca                	mv	a5,s2
    80004ff0:	64e2                	ld	s1,24(sp)
    80004ff2:	6942                	ld	s2,16(sp)
}
    80004ff4:	853e                	mv	a0,a5
    80004ff6:	70a2                	ld	ra,40(sp)
    80004ff8:	7402                	ld	s0,32(sp)
    80004ffa:	6145                	addi	sp,sp,48
    80004ffc:	8082                	ret
    80004ffe:	64e2                	ld	s1,24(sp)
    80005000:	6942                	ld	s2,16(sp)
    80005002:	bfcd                	j	80004ff4 <sys_dup+0x3c>

0000000080005004 <sys_read>:
{
    80005004:	7179                	addi	sp,sp,-48
    80005006:	f406                	sd	ra,40(sp)
    80005008:	f022                	sd	s0,32(sp)
    8000500a:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000500c:	fd840593          	addi	a1,s0,-40
    80005010:	4505                	li	a0,1
    80005012:	9fdfd0ef          	jal	80002a0e <argaddr>
  argint(2, &n);
    80005016:	fe440593          	addi	a1,s0,-28
    8000501a:	4509                	li	a0,2
    8000501c:	9d7fd0ef          	jal	800029f2 <argint>
  if (argfd(0, 0, &f) < 0)
    80005020:	fe840613          	addi	a2,s0,-24
    80005024:	4581                	li	a1,0
    80005026:	4501                	li	a0,0
    80005028:	d93ff0ef          	jal	80004dba <argfd>
    8000502c:	87aa                	mv	a5,a0
    return -1;
    8000502e:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005030:	0007ca63          	bltz	a5,80005044 <sys_read+0x40>
  return fileread(f, p, n);
    80005034:	fe442603          	lw	a2,-28(s0)
    80005038:	fd843583          	ld	a1,-40(s0)
    8000503c:	fe843503          	ld	a0,-24(s0)
    80005040:	c94ff0ef          	jal	800044d4 <fileread>
}
    80005044:	70a2                	ld	ra,40(sp)
    80005046:	7402                	ld	s0,32(sp)
    80005048:	6145                	addi	sp,sp,48
    8000504a:	8082                	ret

000000008000504c <sys_write>:
{
    8000504c:	7179                	addi	sp,sp,-48
    8000504e:	f406                	sd	ra,40(sp)
    80005050:	f022                	sd	s0,32(sp)
    80005052:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005054:	fd840593          	addi	a1,s0,-40
    80005058:	4505                	li	a0,1
    8000505a:	9b5fd0ef          	jal	80002a0e <argaddr>
  argint(2, &n);
    8000505e:	fe440593          	addi	a1,s0,-28
    80005062:	4509                	li	a0,2
    80005064:	98ffd0ef          	jal	800029f2 <argint>
  if (argfd(0, 0, &f) < 0)
    80005068:	fe840613          	addi	a2,s0,-24
    8000506c:	4581                	li	a1,0
    8000506e:	4501                	li	a0,0
    80005070:	d4bff0ef          	jal	80004dba <argfd>
    80005074:	87aa                	mv	a5,a0
    return -1;
    80005076:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005078:	0007ca63          	bltz	a5,8000508c <sys_write+0x40>
  return filewrite(f, p, n);
    8000507c:	fe442603          	lw	a2,-28(s0)
    80005080:	fd843583          	ld	a1,-40(s0)
    80005084:	fe843503          	ld	a0,-24(s0)
    80005088:	d1aff0ef          	jal	800045a2 <filewrite>
}
    8000508c:	70a2                	ld	ra,40(sp)
    8000508e:	7402                	ld	s0,32(sp)
    80005090:	6145                	addi	sp,sp,48
    80005092:	8082                	ret

0000000080005094 <sys_close>:
{
    80005094:	1101                	addi	sp,sp,-32
    80005096:	ec06                	sd	ra,24(sp)
    80005098:	e822                	sd	s0,16(sp)
    8000509a:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    8000509c:	fe040613          	addi	a2,s0,-32
    800050a0:	fec40593          	addi	a1,s0,-20
    800050a4:	4501                	li	a0,0
    800050a6:	d15ff0ef          	jal	80004dba <argfd>
    return -1;
    800050aa:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    800050ac:	02054163          	bltz	a0,800050ce <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    800050b0:	8ddfc0ef          	jal	8000198c <myproc>
    800050b4:	fec42783          	lw	a5,-20(s0)
    800050b8:	078e                	slli	a5,a5,0x3
    800050ba:	0d078793          	addi	a5,a5,208
    800050be:	953e                	add	a0,a0,a5
    800050c0:	00053023          	sd	zero,0(a0)
  fileclose(f);
    800050c4:	fe043503          	ld	a0,-32(s0)
    800050c8:	adaff0ef          	jal	800043a2 <fileclose>
  return 0;
    800050cc:	4781                	li	a5,0
}
    800050ce:	853e                	mv	a0,a5
    800050d0:	60e2                	ld	ra,24(sp)
    800050d2:	6442                	ld	s0,16(sp)
    800050d4:	6105                	addi	sp,sp,32
    800050d6:	8082                	ret

00000000800050d8 <sys_fstat>:
{
    800050d8:	1101                	addi	sp,sp,-32
    800050da:	ec06                	sd	ra,24(sp)
    800050dc:	e822                	sd	s0,16(sp)
    800050de:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    800050e0:	fe040593          	addi	a1,s0,-32
    800050e4:	4505                	li	a0,1
    800050e6:	929fd0ef          	jal	80002a0e <argaddr>
  if (argfd(0, 0, &f) < 0)
    800050ea:	fe840613          	addi	a2,s0,-24
    800050ee:	4581                	li	a1,0
    800050f0:	4501                	li	a0,0
    800050f2:	cc9ff0ef          	jal	80004dba <argfd>
    800050f6:	87aa                	mv	a5,a0
    return -1;
    800050f8:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800050fa:	0007c863          	bltz	a5,8000510a <sys_fstat+0x32>
  return filestat(f, st);
    800050fe:	fe043583          	ld	a1,-32(s0)
    80005102:	fe843503          	ld	a0,-24(s0)
    80005106:	b5eff0ef          	jal	80004464 <filestat>
}
    8000510a:	60e2                	ld	ra,24(sp)
    8000510c:	6442                	ld	s0,16(sp)
    8000510e:	6105                	addi	sp,sp,32
    80005110:	8082                	ret

0000000080005112 <sys_link>:
{
    80005112:	7169                	addi	sp,sp,-304
    80005114:	f606                	sd	ra,296(sp)
    80005116:	f222                	sd	s0,288(sp)
    80005118:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000511a:	08000613          	li	a2,128
    8000511e:	ed040593          	addi	a1,s0,-304
    80005122:	4501                	li	a0,0
    80005124:	907fd0ef          	jal	80002a2a <argstr>
    return -1;
    80005128:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000512a:	10054163          	bltz	a0,8000522c <sys_link+0x11a>
    8000512e:	08000613          	li	a2,128
    80005132:	f5040593          	addi	a1,s0,-176
    80005136:	4505                	li	a0,1
    80005138:	8f3fd0ef          	jal	80002a2a <argstr>
    return -1;
    8000513c:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000513e:	0e054763          	bltz	a0,8000522c <sys_link+0x11a>
    80005142:	ee26                	sd	s1,280(sp)
  begin_op();
    80005144:	da5fe0ef          	jal	80003ee8 <begin_op>
  if ((ip = namei(old)) == 0) {
    80005148:	ed040513          	addi	a0,s0,-304
    8000514c:	bbffe0ef          	jal	80003d0a <namei>
    80005150:	84aa                	mv	s1,a0
    80005152:	cd35                	beqz	a0,800051ce <sys_link+0xbc>
  ilock(ip);
    80005154:	b1cfe0ef          	jal	80003470 <ilock>
  if (ip->type == T_DIR) {
    80005158:	04449703          	lh	a4,68(s1)
    8000515c:	4785                	li	a5,1
    8000515e:	06f70d63          	beq	a4,a5,800051d8 <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    80005162:	04a49783          	lh	a5,74(s1)
    80005166:	6721                	lui	a4,0x8
    80005168:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    8000516a:	06e78f63          	beq	a5,a4,800051e8 <sys_link+0xd6>
    8000516e:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005170:	2785                	addiw	a5,a5,1
    80005172:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005176:	8526                	mv	a0,s1
    80005178:	a44fe0ef          	jal	800033bc <iupdate>
  iunlock(ip);
    8000517c:	8526                	mv	a0,s1
    8000517e:	ba0fe0ef          	jal	8000351e <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80005182:	fd040593          	addi	a1,s0,-48
    80005186:	f5040513          	addi	a0,s0,-176
    8000518a:	b9bfe0ef          	jal	80003d24 <nameiparent>
    8000518e:	892a                	mv	s2,a0
    80005190:	c93d                	beqz	a0,80005206 <sys_link+0xf4>
  ilock(dp);
    80005192:	adefe0ef          	jal	80003470 <ilock>
  if (dp->nlink == 0) {
    80005196:	04a91783          	lh	a5,74(s2)
    8000519a:	cfb9                	beqz	a5,800051f8 <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    8000519c:	854a                	mv	a0,s2
    8000519e:	00092703          	lw	a4,0(s2)
    800051a2:	409c                	lw	a5,0(s1)
    800051a4:	04f71e63          	bne	a4,a5,80005200 <sys_link+0xee>
    800051a8:	40d0                	lw	a2,4(s1)
    800051aa:	fd040593          	addi	a1,s0,-48
    800051ae:	ab3fe0ef          	jal	80003c60 <dirlink>
    800051b2:	04054763          	bltz	a0,80005200 <sys_link+0xee>
  iunlockput(dp);
    800051b6:	854a                	mv	a0,s2
    800051b8:	d0cfe0ef          	jal	800036c4 <iunlockput>
  iput(ip);
    800051bc:	8526                	mv	a0,s1
    800051be:	c34fe0ef          	jal	800035f2 <iput>
  end_op();
    800051c2:	db3fe0ef          	jal	80003f74 <end_op>
  return 0;
    800051c6:	4781                	li	a5,0
    800051c8:	64f2                	ld	s1,280(sp)
    800051ca:	6952                	ld	s2,272(sp)
    800051cc:	a085                	j	8000522c <sys_link+0x11a>
    end_op();
    800051ce:	da7fe0ef          	jal	80003f74 <end_op>
    return -1;
    800051d2:	57fd                	li	a5,-1
    800051d4:	64f2                	ld	s1,280(sp)
    800051d6:	a899                	j	8000522c <sys_link+0x11a>
    iunlockput(ip);
    800051d8:	8526                	mv	a0,s1
    800051da:	ceafe0ef          	jal	800036c4 <iunlockput>
    end_op();
    800051de:	d97fe0ef          	jal	80003f74 <end_op>
    return -1;
    800051e2:	57fd                	li	a5,-1
    800051e4:	64f2                	ld	s1,280(sp)
    800051e6:	a099                	j	8000522c <sys_link+0x11a>
    iunlockput(ip);
    800051e8:	8526                	mv	a0,s1
    800051ea:	cdafe0ef          	jal	800036c4 <iunlockput>
    end_op();
    800051ee:	d87fe0ef          	jal	80003f74 <end_op>
    return -1;
    800051f2:	57fd                	li	a5,-1
    800051f4:	64f2                	ld	s1,280(sp)
    800051f6:	a81d                	j	8000522c <sys_link+0x11a>
    iunlockput(dp);
    800051f8:	854a                	mv	a0,s2
    800051fa:	ccafe0ef          	jal	800036c4 <iunlockput>
    goto bad;
    800051fe:	a021                	j	80005206 <sys_link+0xf4>
    iunlockput(dp);
    80005200:	854a                	mv	a0,s2
    80005202:	cc2fe0ef          	jal	800036c4 <iunlockput>
  ilock(ip);
    80005206:	8526                	mv	a0,s1
    80005208:	a68fe0ef          	jal	80003470 <ilock>
  ip->nlink--;
    8000520c:	04a4d783          	lhu	a5,74(s1)
    80005210:	37fd                	addiw	a5,a5,-1
    80005212:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005216:	8526                	mv	a0,s1
    80005218:	9a4fe0ef          	jal	800033bc <iupdate>
  iunlockput(ip);
    8000521c:	8526                	mv	a0,s1
    8000521e:	ca6fe0ef          	jal	800036c4 <iunlockput>
  end_op();
    80005222:	d53fe0ef          	jal	80003f74 <end_op>
  return -1;
    80005226:	57fd                	li	a5,-1
    80005228:	64f2                	ld	s1,280(sp)
    8000522a:	6952                	ld	s2,272(sp)
}
    8000522c:	853e                	mv	a0,a5
    8000522e:	70b2                	ld	ra,296(sp)
    80005230:	7412                	ld	s0,288(sp)
    80005232:	6155                	addi	sp,sp,304
    80005234:	8082                	ret

0000000080005236 <sys_unlink>:
{
    80005236:	7151                	addi	sp,sp,-240
    80005238:	f586                	sd	ra,232(sp)
    8000523a:	f1a2                	sd	s0,224(sp)
    8000523c:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    8000523e:	08000613          	li	a2,128
    80005242:	f3040593          	addi	a1,s0,-208
    80005246:	4501                	li	a0,0
    80005248:	fe2fd0ef          	jal	80002a2a <argstr>
    8000524c:	14054d63          	bltz	a0,800053a6 <sys_unlink+0x170>
    80005250:	eda6                	sd	s1,216(sp)
  begin_op();
    80005252:	c97fe0ef          	jal	80003ee8 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    80005256:	fb040593          	addi	a1,s0,-80
    8000525a:	f3040513          	addi	a0,s0,-208
    8000525e:	ac7fe0ef          	jal	80003d24 <nameiparent>
    80005262:	84aa                	mv	s1,a0
    80005264:	c955                	beqz	a0,80005318 <sys_unlink+0xe2>
  ilock(dp);
    80005266:	a0afe0ef          	jal	80003470 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    8000526a:	00002597          	auipc	a1,0x2
    8000526e:	37658593          	addi	a1,a1,886 # 800075e0 <etext+0x5e0>
    80005272:	fb040513          	addi	a0,s0,-80
    80005276:	fccfe0ef          	jal	80003a42 <namecmp>
    8000527a:	10050b63          	beqz	a0,80005390 <sys_unlink+0x15a>
    8000527e:	00002597          	auipc	a1,0x2
    80005282:	36a58593          	addi	a1,a1,874 # 800075e8 <etext+0x5e8>
    80005286:	fb040513          	addi	a0,s0,-80
    8000528a:	fb8fe0ef          	jal	80003a42 <namecmp>
    8000528e:	10050163          	beqz	a0,80005390 <sys_unlink+0x15a>
    80005292:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    80005294:	f2c40613          	addi	a2,s0,-212
    80005298:	fb040593          	addi	a1,s0,-80
    8000529c:	8526                	mv	a0,s1
    8000529e:	fbafe0ef          	jal	80003a58 <dirlookup>
    800052a2:	892a                	mv	s2,a0
    800052a4:	0e050563          	beqz	a0,8000538e <sys_unlink+0x158>
    800052a8:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800052aa:	9c6fe0ef          	jal	80003470 <ilock>
  if (ip->nlink < 1)
    800052ae:	04a91783          	lh	a5,74(s2)
    800052b2:	06f05863          	blez	a5,80005322 <sys_unlink+0xec>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    800052b6:	04491703          	lh	a4,68(s2)
    800052ba:	4785                	li	a5,1
    800052bc:	06f70963          	beq	a4,a5,8000532e <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    800052c0:	fc040993          	addi	s3,s0,-64
    800052c4:	4641                	li	a2,16
    800052c6:	4581                	li	a1,0
    800052c8:	854e                	mv	a0,s3
    800052ca:	a63fb0ef          	jal	80000d2c <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800052ce:	4741                	li	a4,16
    800052d0:	f2c42683          	lw	a3,-212(s0)
    800052d4:	864e                	mv	a2,s3
    800052d6:	4581                	li	a1,0
    800052d8:	8526                	mv	a0,s1
    800052da:	e62fe0ef          	jal	8000393c <writei>
    800052de:	47c1                	li	a5,16
    800052e0:	08f51863          	bne	a0,a5,80005370 <sys_unlink+0x13a>
  if (ip->type == T_DIR) {
    800052e4:	04491703          	lh	a4,68(s2)
    800052e8:	4785                	li	a5,1
    800052ea:	08f70963          	beq	a4,a5,8000537c <sys_unlink+0x146>
  iunlockput(dp);
    800052ee:	8526                	mv	a0,s1
    800052f0:	bd4fe0ef          	jal	800036c4 <iunlockput>
  ip->nlink--;
    800052f4:	04a95783          	lhu	a5,74(s2)
    800052f8:	37fd                	addiw	a5,a5,-1
    800052fa:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    800052fe:	854a                	mv	a0,s2
    80005300:	8bcfe0ef          	jal	800033bc <iupdate>
  iunlockput(ip);
    80005304:	854a                	mv	a0,s2
    80005306:	bbefe0ef          	jal	800036c4 <iunlockput>
  end_op();
    8000530a:	c6bfe0ef          	jal	80003f74 <end_op>
  return 0;
    8000530e:	4501                	li	a0,0
    80005310:	64ee                	ld	s1,216(sp)
    80005312:	694e                	ld	s2,208(sp)
    80005314:	69ae                	ld	s3,200(sp)
    80005316:	a061                	j	8000539e <sys_unlink+0x168>
    end_op();
    80005318:	c5dfe0ef          	jal	80003f74 <end_op>
    return -1;
    8000531c:	557d                	li	a0,-1
    8000531e:	64ee                	ld	s1,216(sp)
    80005320:	a8bd                	j	8000539e <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    80005322:	00002517          	auipc	a0,0x2
    80005326:	2ce50513          	addi	a0,a0,718 # 800075f0 <etext+0x5f0>
    8000532a:	d0afb0ef          	jal	80000834 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    8000532e:	04c92703          	lw	a4,76(s2)
    80005332:	02000793          	li	a5,32
    80005336:	f8e7f5e3          	bgeu	a5,a4,800052c0 <sys_unlink+0x8a>
    8000533a:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000533c:	4741                	li	a4,16
    8000533e:	86ce                	mv	a3,s3
    80005340:	f1840613          	addi	a2,s0,-232
    80005344:	4581                	li	a1,0
    80005346:	854a                	mv	a0,s2
    80005348:	d02fe0ef          	jal	8000384a <readi>
    8000534c:	47c1                	li	a5,16
    8000534e:	00f51b63          	bne	a0,a5,80005364 <sys_unlink+0x12e>
    if (de.inum != 0)
    80005352:	f1845783          	lhu	a5,-232(s0)
    80005356:	ebb1                	bnez	a5,800053aa <sys_unlink+0x174>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005358:	29c1                	addiw	s3,s3,16
    8000535a:	04c92783          	lw	a5,76(s2)
    8000535e:	fcf9efe3          	bltu	s3,a5,8000533c <sys_unlink+0x106>
    80005362:	bfb9                	j	800052c0 <sys_unlink+0x8a>
      panic("isdirempty: readi");
    80005364:	00002517          	auipc	a0,0x2
    80005368:	2a450513          	addi	a0,a0,676 # 80007608 <etext+0x608>
    8000536c:	cc8fb0ef          	jal	80000834 <panic>
    panic("unlink: writei");
    80005370:	00002517          	auipc	a0,0x2
    80005374:	2b050513          	addi	a0,a0,688 # 80007620 <etext+0x620>
    80005378:	cbcfb0ef          	jal	80000834 <panic>
    dp->nlink--;
    8000537c:	04a4d783          	lhu	a5,74(s1)
    80005380:	37fd                	addiw	a5,a5,-1
    80005382:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005386:	8526                	mv	a0,s1
    80005388:	834fe0ef          	jal	800033bc <iupdate>
    8000538c:	b78d                	j	800052ee <sys_unlink+0xb8>
    8000538e:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005390:	8526                	mv	a0,s1
    80005392:	b32fe0ef          	jal	800036c4 <iunlockput>
  end_op();
    80005396:	bdffe0ef          	jal	80003f74 <end_op>
  return -1;
    8000539a:	557d                	li	a0,-1
    8000539c:	64ee                	ld	s1,216(sp)
}
    8000539e:	70ae                	ld	ra,232(sp)
    800053a0:	740e                	ld	s0,224(sp)
    800053a2:	616d                	addi	sp,sp,240
    800053a4:	8082                	ret
    return -1;
    800053a6:	557d                	li	a0,-1
    800053a8:	bfdd                	j	8000539e <sys_unlink+0x168>
    iunlockput(ip);
    800053aa:	854a                	mv	a0,s2
    800053ac:	b18fe0ef          	jal	800036c4 <iunlockput>
    goto bad;
    800053b0:	694e                	ld	s2,208(sp)
    800053b2:	69ae                	ld	s3,200(sp)
    800053b4:	bff1                	j	80005390 <sys_unlink+0x15a>

00000000800053b6 <sys_open>:

uint64
sys_open(void)
{
    800053b6:	7131                	addi	sp,sp,-192
    800053b8:	fd06                	sd	ra,184(sp)
    800053ba:	f922                	sd	s0,176(sp)
    800053bc:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800053be:	f4c40593          	addi	a1,s0,-180
    800053c2:	4505                	li	a0,1
    800053c4:	e2efd0ef          	jal	800029f2 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800053c8:	08000613          	li	a2,128
    800053cc:	f5040593          	addi	a1,s0,-176
    800053d0:	4501                	li	a0,0
    800053d2:	e58fd0ef          	jal	80002a2a <argstr>
    800053d6:	87aa                	mv	a5,a0
    return -1;
    800053d8:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800053da:	0a07c363          	bltz	a5,80005480 <sys_open+0xca>
    800053de:	f526                	sd	s1,168(sp)

  begin_op();
    800053e0:	b09fe0ef          	jal	80003ee8 <begin_op>

  if (omode & O_CREATE) {
    800053e4:	f4c42783          	lw	a5,-180(s0)
    800053e8:	2007f793          	andi	a5,a5,512
    800053ec:	c3dd                	beqz	a5,80005492 <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    800053ee:	4681                	li	a3,0
    800053f0:	4601                	li	a2,0
    800053f2:	4589                	li	a1,2
    800053f4:	f5040513          	addi	a0,s0,-176
    800053f8:	a5dff0ef          	jal	80004e54 <create>
    800053fc:	84aa                	mv	s1,a0
    if (ip == 0) {
    800053fe:	c549                	beqz	a0,80005488 <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    80005400:	04449703          	lh	a4,68(s1)
    80005404:	478d                	li	a5,3
    80005406:	00f71763          	bne	a4,a5,80005414 <sys_open+0x5e>
    8000540a:	0464d703          	lhu	a4,70(s1)
    8000540e:	47a5                	li	a5,9
    80005410:	0ae7ee63          	bltu	a5,a4,800054cc <sys_open+0x116>
    80005414:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    80005416:	ee9fe0ef          	jal	800042fe <filealloc>
    8000541a:	892a                	mv	s2,a0
    8000541c:	c561                	beqz	a0,800054e4 <sys_open+0x12e>
    8000541e:	ed4e                	sd	s3,152(sp)
    80005420:	9f5ff0ef          	jal	80004e14 <fdalloc>
    80005424:	89aa                	mv	s3,a0
    80005426:	0a054b63          	bltz	a0,800054dc <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    8000542a:	04449703          	lh	a4,68(s1)
    8000542e:	478d                	li	a5,3
    80005430:	0cf70363          	beq	a4,a5,800054f6 <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005434:	4789                	li	a5,2
    80005436:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    8000543a:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    8000543e:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005442:	f4c42783          	lw	a5,-180(s0)
    80005446:	0017f713          	andi	a4,a5,1
    8000544a:	00174713          	xori	a4,a4,1
    8000544e:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005452:	0037f713          	andi	a4,a5,3
    80005456:	00e03733          	snez	a4,a4
    8000545a:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    8000545e:	4007f793          	andi	a5,a5,1024
    80005462:	c791                	beqz	a5,8000546e <sys_open+0xb8>
    80005464:	04449703          	lh	a4,68(s1)
    80005468:	4789                	li	a5,2
    8000546a:	08f70d63          	beq	a4,a5,80005504 <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    8000546e:	8526                	mv	a0,s1
    80005470:	8aefe0ef          	jal	8000351e <iunlock>
  end_op();
    80005474:	b01fe0ef          	jal	80003f74 <end_op>

  return fd;
    80005478:	854e                	mv	a0,s3
    8000547a:	74aa                	ld	s1,168(sp)
    8000547c:	790a                	ld	s2,160(sp)
    8000547e:	69ea                	ld	s3,152(sp)
}
    80005480:	70ea                	ld	ra,184(sp)
    80005482:	744a                	ld	s0,176(sp)
    80005484:	6129                	addi	sp,sp,192
    80005486:	8082                	ret
      end_op();
    80005488:	aedfe0ef          	jal	80003f74 <end_op>
      return -1;
    8000548c:	557d                	li	a0,-1
    8000548e:	74aa                	ld	s1,168(sp)
    80005490:	bfc5                	j	80005480 <sys_open+0xca>
    if ((ip = namei(path)) == 0) {
    80005492:	f5040513          	addi	a0,s0,-176
    80005496:	875fe0ef          	jal	80003d0a <namei>
    8000549a:	84aa                	mv	s1,a0
    8000549c:	c11d                	beqz	a0,800054c2 <sys_open+0x10c>
    ilock(ip);
    8000549e:	fd3fd0ef          	jal	80003470 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800054a2:	04449703          	lh	a4,68(s1)
    800054a6:	4785                	li	a5,1
    800054a8:	f4f71ce3          	bne	a4,a5,80005400 <sys_open+0x4a>
    800054ac:	f4c42783          	lw	a5,-180(s0)
    800054b0:	d3b5                	beqz	a5,80005414 <sys_open+0x5e>
      iunlockput(ip);
    800054b2:	8526                	mv	a0,s1
    800054b4:	a10fe0ef          	jal	800036c4 <iunlockput>
      end_op();
    800054b8:	abdfe0ef          	jal	80003f74 <end_op>
      return -1;
    800054bc:	557d                	li	a0,-1
    800054be:	74aa                	ld	s1,168(sp)
    800054c0:	b7c1                	j	80005480 <sys_open+0xca>
      end_op();
    800054c2:	ab3fe0ef          	jal	80003f74 <end_op>
      return -1;
    800054c6:	557d                	li	a0,-1
    800054c8:	74aa                	ld	s1,168(sp)
    800054ca:	bf5d                	j	80005480 <sys_open+0xca>
    iunlockput(ip);
    800054cc:	8526                	mv	a0,s1
    800054ce:	9f6fe0ef          	jal	800036c4 <iunlockput>
    end_op();
    800054d2:	aa3fe0ef          	jal	80003f74 <end_op>
    return -1;
    800054d6:	557d                	li	a0,-1
    800054d8:	74aa                	ld	s1,168(sp)
    800054da:	b75d                	j	80005480 <sys_open+0xca>
      fileclose(f);
    800054dc:	854a                	mv	a0,s2
    800054de:	ec5fe0ef          	jal	800043a2 <fileclose>
    800054e2:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    800054e4:	8526                	mv	a0,s1
    800054e6:	9defe0ef          	jal	800036c4 <iunlockput>
    end_op();
    800054ea:	a8bfe0ef          	jal	80003f74 <end_op>
    return -1;
    800054ee:	557d                	li	a0,-1
    800054f0:	74aa                	ld	s1,168(sp)
    800054f2:	790a                	ld	s2,160(sp)
    800054f4:	b771                	j	80005480 <sys_open+0xca>
    f->type = FD_DEVICE;
    800054f6:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    800054fa:	04649783          	lh	a5,70(s1)
    800054fe:	02f91223          	sh	a5,36(s2)
    80005502:	bf35                	j	8000543e <sys_open+0x88>
    itrunc(ip);
    80005504:	8526                	mv	a0,s1
    80005506:	858fe0ef          	jal	8000355e <itrunc>
    8000550a:	b795                	j	8000546e <sys_open+0xb8>

000000008000550c <sys_mkdir>:

uint64
sys_mkdir(void)
{
    8000550c:	7175                	addi	sp,sp,-144
    8000550e:	e506                	sd	ra,136(sp)
    80005510:	e122                	sd	s0,128(sp)
    80005512:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005514:	9d5fe0ef          	jal	80003ee8 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    80005518:	08000613          	li	a2,128
    8000551c:	f7040593          	addi	a1,s0,-144
    80005520:	4501                	li	a0,0
    80005522:	d08fd0ef          	jal	80002a2a <argstr>
    80005526:	02054363          	bltz	a0,8000554c <sys_mkdir+0x40>
    8000552a:	4681                	li	a3,0
    8000552c:	4601                	li	a2,0
    8000552e:	4585                	li	a1,1
    80005530:	f7040513          	addi	a0,s0,-144
    80005534:	921ff0ef          	jal	80004e54 <create>
    80005538:	c911                	beqz	a0,8000554c <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    8000553a:	98afe0ef          	jal	800036c4 <iunlockput>
  end_op();
    8000553e:	a37fe0ef          	jal	80003f74 <end_op>
  return 0;
    80005542:	4501                	li	a0,0
}
    80005544:	60aa                	ld	ra,136(sp)
    80005546:	640a                	ld	s0,128(sp)
    80005548:	6149                	addi	sp,sp,144
    8000554a:	8082                	ret
    end_op();
    8000554c:	a29fe0ef          	jal	80003f74 <end_op>
    return -1;
    80005550:	557d                	li	a0,-1
    80005552:	bfcd                	j	80005544 <sys_mkdir+0x38>

0000000080005554 <sys_mknod>:

uint64
sys_mknod(void)
{
    80005554:	7135                	addi	sp,sp,-160
    80005556:	ed06                	sd	ra,152(sp)
    80005558:	e922                	sd	s0,144(sp)
    8000555a:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    8000555c:	98dfe0ef          	jal	80003ee8 <begin_op>
  argint(1, &major);
    80005560:	f6c40593          	addi	a1,s0,-148
    80005564:	4505                	li	a0,1
    80005566:	c8cfd0ef          	jal	800029f2 <argint>
  argint(2, &minor);
    8000556a:	f6840593          	addi	a1,s0,-152
    8000556e:	4509                	li	a0,2
    80005570:	c82fd0ef          	jal	800029f2 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005574:	08000613          	li	a2,128
    80005578:	f7040593          	addi	a1,s0,-144
    8000557c:	4501                	li	a0,0
    8000557e:	cacfd0ef          	jal	80002a2a <argstr>
    80005582:	02054563          	bltz	a0,800055ac <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    80005586:	f6841683          	lh	a3,-152(s0)
    8000558a:	f6c41603          	lh	a2,-148(s0)
    8000558e:	458d                	li	a1,3
    80005590:	f7040513          	addi	a0,s0,-144
    80005594:	8c1ff0ef          	jal	80004e54 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005598:	c911                	beqz	a0,800055ac <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    8000559a:	92afe0ef          	jal	800036c4 <iunlockput>
  end_op();
    8000559e:	9d7fe0ef          	jal	80003f74 <end_op>
  return 0;
    800055a2:	4501                	li	a0,0
}
    800055a4:	60ea                	ld	ra,152(sp)
    800055a6:	644a                	ld	s0,144(sp)
    800055a8:	610d                	addi	sp,sp,160
    800055aa:	8082                	ret
    end_op();
    800055ac:	9c9fe0ef          	jal	80003f74 <end_op>
    return -1;
    800055b0:	557d                	li	a0,-1
    800055b2:	bfcd                	j	800055a4 <sys_mknod+0x50>

00000000800055b4 <sys_chdir>:

uint64
sys_chdir(void)
{
    800055b4:	7135                	addi	sp,sp,-160
    800055b6:	ed06                	sd	ra,152(sp)
    800055b8:	e922                	sd	s0,144(sp)
    800055ba:	e14a                	sd	s2,128(sp)
    800055bc:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800055be:	bcefc0ef          	jal	8000198c <myproc>
    800055c2:	892a                	mv	s2,a0

  begin_op();
    800055c4:	925fe0ef          	jal	80003ee8 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    800055c8:	08000613          	li	a2,128
    800055cc:	f6040593          	addi	a1,s0,-160
    800055d0:	4501                	li	a0,0
    800055d2:	c58fd0ef          	jal	80002a2a <argstr>
    800055d6:	04054363          	bltz	a0,8000561c <sys_chdir+0x68>
    800055da:	e526                	sd	s1,136(sp)
    800055dc:	f6040513          	addi	a0,s0,-160
    800055e0:	f2afe0ef          	jal	80003d0a <namei>
    800055e4:	84aa                	mv	s1,a0
    800055e6:	c915                	beqz	a0,8000561a <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    800055e8:	e89fd0ef          	jal	80003470 <ilock>
  if (ip->type != T_DIR) {
    800055ec:	04449703          	lh	a4,68(s1)
    800055f0:	4785                	li	a5,1
    800055f2:	02f71963          	bne	a4,a5,80005624 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    800055f6:	8526                	mv	a0,s1
    800055f8:	f27fd0ef          	jal	8000351e <iunlock>
  iput(p->cwd);
    800055fc:	15093503          	ld	a0,336(s2)
    80005600:	ff3fd0ef          	jal	800035f2 <iput>
  end_op();
    80005604:	971fe0ef          	jal	80003f74 <end_op>
  p->cwd = ip;
    80005608:	14993823          	sd	s1,336(s2)
  return 0;
    8000560c:	4501                	li	a0,0
    8000560e:	64aa                	ld	s1,136(sp)
}
    80005610:	60ea                	ld	ra,152(sp)
    80005612:	644a                	ld	s0,144(sp)
    80005614:	690a                	ld	s2,128(sp)
    80005616:	610d                	addi	sp,sp,160
    80005618:	8082                	ret
    8000561a:	64aa                	ld	s1,136(sp)
    end_op();
    8000561c:	959fe0ef          	jal	80003f74 <end_op>
    return -1;
    80005620:	557d                	li	a0,-1
    80005622:	b7fd                	j	80005610 <sys_chdir+0x5c>
    iunlockput(ip);
    80005624:	8526                	mv	a0,s1
    80005626:	89efe0ef          	jal	800036c4 <iunlockput>
    end_op();
    8000562a:	94bfe0ef          	jal	80003f74 <end_op>
    return -1;
    8000562e:	557d                	li	a0,-1
    80005630:	64aa                	ld	s1,136(sp)
    80005632:	bff9                	j	80005610 <sys_chdir+0x5c>

0000000080005634 <sys_exec>:

uint64
sys_exec(void)
{
    80005634:	7105                	addi	sp,sp,-480
    80005636:	ef86                	sd	ra,472(sp)
    80005638:	eba2                	sd	s0,464(sp)
    8000563a:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    8000563c:	e2840593          	addi	a1,s0,-472
    80005640:	4505                	li	a0,1
    80005642:	bccfd0ef          	jal	80002a0e <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    80005646:	08000613          	li	a2,128
    8000564a:	f3040593          	addi	a1,s0,-208
    8000564e:	4501                	li	a0,0
    80005650:	bdafd0ef          	jal	80002a2a <argstr>
    80005654:	87aa                	mv	a5,a0
    return -1;
    80005656:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005658:	0e07c063          	bltz	a5,80005738 <sys_exec+0x104>
    8000565c:	e7a6                	sd	s1,456(sp)
    8000565e:	e3ca                	sd	s2,448(sp)
    80005660:	ff4e                	sd	s3,440(sp)
    80005662:	fb52                	sd	s4,432(sp)
    80005664:	f756                	sd	s5,424(sp)
    80005666:	f35a                	sd	s6,416(sp)
    80005668:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    8000566a:	e3040a13          	addi	s4,s0,-464
    8000566e:	10000613          	li	a2,256
    80005672:	4581                	li	a1,0
    80005674:	8552                	mv	a0,s4
    80005676:	eb6fb0ef          	jal	80000d2c <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    8000567a:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    8000567c:	89d2                	mv	s3,s4
    8000567e:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005680:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005684:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    80005686:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    8000568a:	00391513          	slli	a0,s2,0x3
    8000568e:	85d6                	mv	a1,s5
    80005690:	e2843783          	ld	a5,-472(s0)
    80005694:	953e                	add	a0,a0,a5
    80005696:	ad0fd0ef          	jal	80002966 <fetchaddr>
    8000569a:	02054663          	bltz	a0,800056c6 <sys_exec+0x92>
    if (uarg == 0) {
    8000569e:	e2043783          	ld	a5,-480(s0)
    800056a2:	c7a1                	beqz	a5,800056ea <sys_exec+0xb6>
    argv[i] = kalloc();
    800056a4:	caafb0ef          	jal	80000b4e <kalloc>
    800056a8:	85aa                	mv	a1,a0
    800056aa:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    800056ae:	cd01                	beqz	a0,800056c6 <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    800056b0:	865a                	mv	a2,s6
    800056b2:	e2043503          	ld	a0,-480(s0)
    800056b6:	afafd0ef          	jal	800029b0 <fetchstr>
    800056ba:	00054663          	bltz	a0,800056c6 <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    800056be:	0905                	addi	s2,s2,1
    800056c0:	09a1                	addi	s3,s3,8
    800056c2:	fd7914e3          	bne	s2,s7,8000568a <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800056c6:	100a0a13          	addi	s4,s4,256
    800056ca:	6088                	ld	a0,0(s1)
    800056cc:	cd31                	beqz	a0,80005728 <sys_exec+0xf4>
    kfree(argv[i]);
    800056ce:	b98fb0ef          	jal	80000a66 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800056d2:	04a1                	addi	s1,s1,8
    800056d4:	ff449be3          	bne	s1,s4,800056ca <sys_exec+0x96>
  return -1;
    800056d8:	557d                	li	a0,-1
    800056da:	64be                	ld	s1,456(sp)
    800056dc:	691e                	ld	s2,448(sp)
    800056de:	79fa                	ld	s3,440(sp)
    800056e0:	7a5a                	ld	s4,432(sp)
    800056e2:	7aba                	ld	s5,424(sp)
    800056e4:	7b1a                	ld	s6,416(sp)
    800056e6:	6bfa                	ld	s7,408(sp)
    800056e8:	a881                	j	80005738 <sys_exec+0x104>
      argv[i] = 0;
    800056ea:	0009079b          	sext.w	a5,s2
    800056ee:	e3040593          	addi	a1,s0,-464
    800056f2:	078e                	slli	a5,a5,0x3
    800056f4:	97ae                	add	a5,a5,a1
    800056f6:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    800056fa:	f3040513          	addi	a0,s0,-208
    800056fe:	b62ff0ef          	jal	80004a60 <kexec>
    80005702:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005704:	100a0a13          	addi	s4,s4,256
    80005708:	6088                	ld	a0,0(s1)
    8000570a:	c511                	beqz	a0,80005716 <sys_exec+0xe2>
    kfree(argv[i]);
    8000570c:	b5afb0ef          	jal	80000a66 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005710:	04a1                	addi	s1,s1,8
    80005712:	ff449be3          	bne	s1,s4,80005708 <sys_exec+0xd4>
  return ret;
    80005716:	854a                	mv	a0,s2
    80005718:	64be                	ld	s1,456(sp)
    8000571a:	691e                	ld	s2,448(sp)
    8000571c:	79fa                	ld	s3,440(sp)
    8000571e:	7a5a                	ld	s4,432(sp)
    80005720:	7aba                	ld	s5,424(sp)
    80005722:	7b1a                	ld	s6,416(sp)
    80005724:	6bfa                	ld	s7,408(sp)
    80005726:	a809                	j	80005738 <sys_exec+0x104>
  return -1;
    80005728:	557d                	li	a0,-1
    8000572a:	64be                	ld	s1,456(sp)
    8000572c:	691e                	ld	s2,448(sp)
    8000572e:	79fa                	ld	s3,440(sp)
    80005730:	7a5a                	ld	s4,432(sp)
    80005732:	7aba                	ld	s5,424(sp)
    80005734:	7b1a                	ld	s6,416(sp)
    80005736:	6bfa                	ld	s7,408(sp)
}
    80005738:	60fe                	ld	ra,472(sp)
    8000573a:	645e                	ld	s0,464(sp)
    8000573c:	613d                	addi	sp,sp,480
    8000573e:	8082                	ret

0000000080005740 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005740:	7139                	addi	sp,sp,-64
    80005742:	fc06                	sd	ra,56(sp)
    80005744:	f822                	sd	s0,48(sp)
    80005746:	f426                	sd	s1,40(sp)
    80005748:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    8000574a:	a42fc0ef          	jal	8000198c <myproc>
    8000574e:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005750:	fd840593          	addi	a1,s0,-40
    80005754:	4501                	li	a0,0
    80005756:	ab8fd0ef          	jal	80002a0e <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    8000575a:	fc840593          	addi	a1,s0,-56
    8000575e:	fd040513          	addi	a0,s0,-48
    80005762:	f7ffe0ef          	jal	800046e0 <pipealloc>
    return -1;
    80005766:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005768:	0a054963          	bltz	a0,8000581a <sys_pipe+0xda>
  fd0 = -1;
    8000576c:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005770:	fd043503          	ld	a0,-48(s0)
    80005774:	ea0ff0ef          	jal	80004e14 <fdalloc>
    80005778:	fca42223          	sw	a0,-60(s0)
    8000577c:	08054663          	bltz	a0,80005808 <sys_pipe+0xc8>
    80005780:	fc843503          	ld	a0,-56(s0)
    80005784:	e90ff0ef          	jal	80004e14 <fdalloc>
    80005788:	fca42023          	sw	a0,-64(s0)
    8000578c:	06054463          	bltz	a0,800057f4 <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005790:	4711                	li	a4,4
    80005792:	fc440693          	addi	a3,s0,-60
    80005796:	fd843603          	ld	a2,-40(s0)
    8000579a:	64ac                	ld	a1,72(s1)
    8000579c:	68a8                	ld	a0,80(s1)
    8000579e:	e29fb0ef          	jal	800015c6 <copyout>
    800057a2:	00054f63          	bltz	a0,800057c0 <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    800057a6:	4711                	li	a4,4
    800057a8:	fc040693          	addi	a3,s0,-64
    800057ac:	fd843603          	ld	a2,-40(s0)
    800057b0:	963a                	add	a2,a2,a4
    800057b2:	64ac                	ld	a1,72(s1)
    800057b4:	68a8                	ld	a0,80(s1)
    800057b6:	e11fb0ef          	jal	800015c6 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800057ba:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    800057bc:	04055f63          	bgez	a0,8000581a <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    800057c0:	fc442783          	lw	a5,-60(s0)
    800057c4:	078e                	slli	a5,a5,0x3
    800057c6:	0d078793          	addi	a5,a5,208
    800057ca:	97a6                	add	a5,a5,s1
    800057cc:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800057d0:	fc042783          	lw	a5,-64(s0)
    800057d4:	078e                	slli	a5,a5,0x3
    800057d6:	0d078793          	addi	a5,a5,208
    800057da:	94be                	add	s1,s1,a5
    800057dc:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    800057e0:	fd043503          	ld	a0,-48(s0)
    800057e4:	bbffe0ef          	jal	800043a2 <fileclose>
    fileclose(wf);
    800057e8:	fc843503          	ld	a0,-56(s0)
    800057ec:	bb7fe0ef          	jal	800043a2 <fileclose>
    return -1;
    800057f0:	57fd                	li	a5,-1
    800057f2:	a025                	j	8000581a <sys_pipe+0xda>
    if (fd0 >= 0)
    800057f4:	fc442783          	lw	a5,-60(s0)
    800057f8:	0007c863          	bltz	a5,80005808 <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    800057fc:	078e                	slli	a5,a5,0x3
    800057fe:	0d078793          	addi	a5,a5,208
    80005802:	97a6                	add	a5,a5,s1
    80005804:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005808:	fd043503          	ld	a0,-48(s0)
    8000580c:	b97fe0ef          	jal	800043a2 <fileclose>
    fileclose(wf);
    80005810:	fc843503          	ld	a0,-56(s0)
    80005814:	b8ffe0ef          	jal	800043a2 <fileclose>
    return -1;
    80005818:	57fd                	li	a5,-1
}
    8000581a:	853e                	mv	a0,a5
    8000581c:	70e2                	ld	ra,56(sp)
    8000581e:	7442                	ld	s0,48(sp)
    80005820:	74a2                	ld	s1,40(sp)
    80005822:	6121                	addi	sp,sp,64
    80005824:	8082                	ret
	...

0000000080005830 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005830:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005832:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005834:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005836:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005838:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000583a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000583c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    8000583e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005840:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005842:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005844:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005846:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005848:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000584a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000584c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    8000584e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005850:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005852:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005854:	820fd0ef          	jal	80002874 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005858:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000585a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000585c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    8000585e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005860:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005862:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005864:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005866:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005868:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000586a:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000586c:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    8000586e:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005870:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005872:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005874:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005876:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005878:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000587a:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000587c:	10200073          	sret
    80005880:	0001                	nop
    80005882:	00000013          	nop
    80005886:	00000013          	nop
    8000588a:	00000013          	nop

000000008000588e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000588e:	1141                	addi	sp,sp,-16
    80005890:	e406                	sd	ra,8(sp)
    80005892:	e022                	sd	s0,0(sp)
    80005894:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005896:	0c000737          	lui	a4,0xc000
    8000589a:	4785                	li	a5,1
    8000589c:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    8000589e:	c35c                	sw	a5,4(a4)
}
    800058a0:	60a2                	ld	ra,8(sp)
    800058a2:	6402                	ld	s0,0(sp)
    800058a4:	0141                	addi	sp,sp,16
    800058a6:	8082                	ret

00000000800058a8 <plicinithart>:

void
plicinithart(void)
{
    800058a8:	1141                	addi	sp,sp,-16
    800058aa:	e406                	sd	ra,8(sp)
    800058ac:	e022                	sd	s0,0(sp)
    800058ae:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800058b0:	8a8fc0ef          	jal	80001958 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    800058b4:	0085179b          	slliw	a5,a0,0x8
    800058b8:	0c002737          	lui	a4,0xc002
    800058bc:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    800058c0:	97ba                	add	a5,a5,a4
    800058c2:	40200713          	li	a4,1026
    800058c6:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    800058c8:	00d5151b          	slliw	a0,a0,0xd
    800058cc:	0c2017b7          	lui	a5,0xc201
    800058d0:	953e                	add	a0,a0,a5
    800058d2:	00052023          	sw	zero,0(a0)
}
    800058d6:	60a2                	ld	ra,8(sp)
    800058d8:	6402                	ld	s0,0(sp)
    800058da:	0141                	addi	sp,sp,16
    800058dc:	8082                	ret

00000000800058de <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800058de:	1141                	addi	sp,sp,-16
    800058e0:	e406                	sd	ra,8(sp)
    800058e2:	e022                	sd	s0,0(sp)
    800058e4:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800058e6:	872fc0ef          	jal	80001958 <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    800058ea:	00d5151b          	slliw	a0,a0,0xd
    800058ee:	0c2017b7          	lui	a5,0xc201
    800058f2:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    800058f4:	953e                	add	a0,a0,a5
    800058f6:	4108                	lw	a0,0(a0)
  return irq;
}
    800058f8:	60a2                	ld	ra,8(sp)
    800058fa:	6402                	ld	s0,0(sp)
    800058fc:	0141                	addi	sp,sp,16
    800058fe:	8082                	ret

0000000080005900 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005900:	1101                	addi	sp,sp,-32
    80005902:	ec06                	sd	ra,24(sp)
    80005904:	e822                	sd	s0,16(sp)
    80005906:	e426                	sd	s1,8(sp)
    80005908:	1000                	addi	s0,sp,32
    8000590a:	84aa                	mv	s1,a0
  int hart = cpuid();
    8000590c:	84cfc0ef          	jal	80001958 <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005910:	00d5179b          	slliw	a5,a0,0xd
    80005914:	0c201737          	lui	a4,0xc201
    80005918:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    8000591a:	97ba                	add	a5,a5,a4
    8000591c:	c384                	sw	s1,0(a5)
}
    8000591e:	60e2                	ld	ra,24(sp)
    80005920:	6442                	ld	s0,16(sp)
    80005922:	64a2                	ld	s1,8(sp)
    80005924:	6105                	addi	sp,sp,32
    80005926:	8082                	ret

0000000080005928 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005928:	1141                	addi	sp,sp,-16
    8000592a:	e406                	sd	ra,8(sp)
    8000592c:	e022                	sd	s0,0(sp)
    8000592e:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005930:	479d                	li	a5,7
    80005932:	04a7ca63          	blt	a5,a0,80005986 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005936:	0001e797          	auipc	a5,0x1e
    8000593a:	cc278793          	addi	a5,a5,-830 # 800235f8 <disk>
    8000593e:	97aa                	add	a5,a5,a0
    80005940:	0187c783          	lbu	a5,24(a5)
    80005944:	e7b9                	bnez	a5,80005992 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005946:	00451693          	slli	a3,a0,0x4
    8000594a:	0001e797          	auipc	a5,0x1e
    8000594e:	cae78793          	addi	a5,a5,-850 # 800235f8 <disk>
    80005952:	6398                	ld	a4,0(a5)
    80005954:	9736                	add	a4,a4,a3
    80005956:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    8000595a:	6398                	ld	a4,0(a5)
    8000595c:	9736                	add	a4,a4,a3
    8000595e:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005962:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005966:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    8000596a:	97aa                	add	a5,a5,a0
    8000596c:	4705                	li	a4,1
    8000596e:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005972:	0001e517          	auipc	a0,0x1e
    80005976:	c9e50513          	addi	a0,a0,-866 # 80023610 <disk+0x18>
    8000597a:	e96fc0ef          	jal	80002010 <wakeup>
}
    8000597e:	60a2                	ld	ra,8(sp)
    80005980:	6402                	ld	s0,0(sp)
    80005982:	0141                	addi	sp,sp,16
    80005984:	8082                	ret
    panic("free_desc 1");
    80005986:	00002517          	auipc	a0,0x2
    8000598a:	caa50513          	addi	a0,a0,-854 # 80007630 <etext+0x630>
    8000598e:	ea7fa0ef          	jal	80000834 <panic>
    panic("free_desc 2");
    80005992:	00002517          	auipc	a0,0x2
    80005996:	cae50513          	addi	a0,a0,-850 # 80007640 <etext+0x640>
    8000599a:	e9bfa0ef          	jal	80000834 <panic>

000000008000599e <virtio_disk_init>:
{
    8000599e:	1101                	addi	sp,sp,-32
    800059a0:	ec06                	sd	ra,24(sp)
    800059a2:	e822                	sd	s0,16(sp)
    800059a4:	e426                	sd	s1,8(sp)
    800059a6:	e04a                	sd	s2,0(sp)
    800059a8:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800059aa:	00002597          	auipc	a1,0x2
    800059ae:	ca658593          	addi	a1,a1,-858 # 80007650 <etext+0x650>
    800059b2:	0001e517          	auipc	a0,0x1e
    800059b6:	d6e50513          	addi	a0,a0,-658 # 80023720 <disk+0x128>
    800059ba:	a32fb0ef          	jal	80000bec <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800059be:	100017b7          	lui	a5,0x10001
    800059c2:	4398                	lw	a4,0(a5)
    800059c4:	2701                	sext.w	a4,a4
    800059c6:	747277b7          	lui	a5,0x74727
    800059ca:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800059ce:	14f71863          	bne	a4,a5,80005b1e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800059d2:	100017b7          	lui	a5,0x10001
    800059d6:	43dc                	lw	a5,4(a5)
    800059d8:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800059da:	4709                	li	a4,2
    800059dc:	14e79163          	bne	a5,a4,80005b1e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800059e0:	100017b7          	lui	a5,0x10001
    800059e4:	479c                	lw	a5,8(a5)
    800059e6:	2781                	sext.w	a5,a5
    800059e8:	12e79b63          	bne	a5,a4,80005b1e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    800059ec:	100017b7          	lui	a5,0x10001
    800059f0:	47d8                	lw	a4,12(a5)
    800059f2:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800059f4:	554d47b7          	lui	a5,0x554d4
    800059f8:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800059fc:	12f71163          	bne	a4,a5,80005b1e <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005a00:	100017b7          	lui	a5,0x10001
    80005a04:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005a08:	4705                	li	a4,1
    80005a0a:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005a0c:	470d                	li	a4,3
    80005a0e:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005a10:	10001737          	lui	a4,0x10001
    80005a14:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005a16:	c7ffe6b7          	lui	a3,0xc7ffe
    80005a1a:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fdae27>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005a1e:	8f75                	and	a4,a4,a3
    80005a20:	100016b7          	lui	a3,0x10001
    80005a24:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005a26:	472d                	li	a4,11
    80005a28:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005a2a:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005a2e:	439c                	lw	a5,0(a5)
    80005a30:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005a34:	8ba1                	andi	a5,a5,8
    80005a36:	0e078a63          	beqz	a5,80005b2a <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005a3a:	100017b7          	lui	a5,0x10001
    80005a3e:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005a42:	43fc                	lw	a5,68(a5)
    80005a44:	2781                	sext.w	a5,a5
    80005a46:	0e079863          	bnez	a5,80005b36 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005a4a:	100017b7          	lui	a5,0x10001
    80005a4e:	5bdc                	lw	a5,52(a5)
    80005a50:	2781                	sext.w	a5,a5
  if (max == 0)
    80005a52:	0e078863          	beqz	a5,80005b42 <virtio_disk_init+0x1a4>
  if (max < NUM)
    80005a56:	471d                	li	a4,7
    80005a58:	0ef77b63          	bgeu	a4,a5,80005b4e <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80005a5c:	8f2fb0ef          	jal	80000b4e <kalloc>
    80005a60:	0001e497          	auipc	s1,0x1e
    80005a64:	b9848493          	addi	s1,s1,-1128 # 800235f8 <disk>
    80005a68:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005a6a:	8e4fb0ef          	jal	80000b4e <kalloc>
    80005a6e:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80005a70:	8defb0ef          	jal	80000b4e <kalloc>
    80005a74:	87aa                	mv	a5,a0
    80005a76:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80005a78:	6088                	ld	a0,0(s1)
    80005a7a:	0e050063          	beqz	a0,80005b5a <virtio_disk_init+0x1bc>
    80005a7e:	0001e717          	auipc	a4,0x1e
    80005a82:	b8273703          	ld	a4,-1150(a4) # 80023600 <disk+0x8>
    80005a86:	cb71                	beqz	a4,80005b5a <virtio_disk_init+0x1bc>
    80005a88:	cbe9                	beqz	a5,80005b5a <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80005a8a:	6605                	lui	a2,0x1
    80005a8c:	4581                	li	a1,0
    80005a8e:	a9efb0ef          	jal	80000d2c <memset>
  memset(disk.avail, 0, PGSIZE);
    80005a92:	0001e497          	auipc	s1,0x1e
    80005a96:	b6648493          	addi	s1,s1,-1178 # 800235f8 <disk>
    80005a9a:	6605                	lui	a2,0x1
    80005a9c:	4581                	li	a1,0
    80005a9e:	6488                	ld	a0,8(s1)
    80005aa0:	a8cfb0ef          	jal	80000d2c <memset>
  memset(disk.used, 0, PGSIZE);
    80005aa4:	6605                	lui	a2,0x1
    80005aa6:	4581                	li	a1,0
    80005aa8:	6888                	ld	a0,16(s1)
    80005aaa:	a82fb0ef          	jal	80000d2c <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005aae:	100017b7          	lui	a5,0x10001
    80005ab2:	4721                	li	a4,8
    80005ab4:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005ab6:	4098                	lw	a4,0(s1)
    80005ab8:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005abc:	40d8                	lw	a4,4(s1)
    80005abe:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005ac2:	649c                	ld	a5,8(s1)
    80005ac4:	0007869b          	sext.w	a3,a5
    80005ac8:	10001737          	lui	a4,0x10001
    80005acc:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005ad0:	9781                	srai	a5,a5,0x20
    80005ad2:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005ad6:	689c                	ld	a5,16(s1)
    80005ad8:	0007869b          	sext.w	a3,a5
    80005adc:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005ae0:	9781                	srai	a5,a5,0x20
    80005ae2:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005ae6:	4785                	li	a5,1
    80005ae8:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005aea:	00f48c23          	sb	a5,24(s1)
    80005aee:	00f48ca3          	sb	a5,25(s1)
    80005af2:	00f48d23          	sb	a5,26(s1)
    80005af6:	00f48da3          	sb	a5,27(s1)
    80005afa:	00f48e23          	sb	a5,28(s1)
    80005afe:	00f48ea3          	sb	a5,29(s1)
    80005b02:	00f48f23          	sb	a5,30(s1)
    80005b06:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005b0a:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005b0e:	07272823          	sw	s2,112(a4)
}
    80005b12:	60e2                	ld	ra,24(sp)
    80005b14:	6442                	ld	s0,16(sp)
    80005b16:	64a2                	ld	s1,8(sp)
    80005b18:	6902                	ld	s2,0(sp)
    80005b1a:	6105                	addi	sp,sp,32
    80005b1c:	8082                	ret
    panic("could not find virtio disk");
    80005b1e:	00002517          	auipc	a0,0x2
    80005b22:	b4250513          	addi	a0,a0,-1214 # 80007660 <etext+0x660>
    80005b26:	d0ffa0ef          	jal	80000834 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005b2a:	00002517          	auipc	a0,0x2
    80005b2e:	b5650513          	addi	a0,a0,-1194 # 80007680 <etext+0x680>
    80005b32:	d03fa0ef          	jal	80000834 <panic>
    panic("virtio disk should not be ready");
    80005b36:	00002517          	auipc	a0,0x2
    80005b3a:	b6a50513          	addi	a0,a0,-1174 # 800076a0 <etext+0x6a0>
    80005b3e:	cf7fa0ef          	jal	80000834 <panic>
    panic("virtio disk has no queue 0");
    80005b42:	00002517          	auipc	a0,0x2
    80005b46:	b7e50513          	addi	a0,a0,-1154 # 800076c0 <etext+0x6c0>
    80005b4a:	cebfa0ef          	jal	80000834 <panic>
    panic("virtio disk max queue too short");
    80005b4e:	00002517          	auipc	a0,0x2
    80005b52:	b9250513          	addi	a0,a0,-1134 # 800076e0 <etext+0x6e0>
    80005b56:	cdffa0ef          	jal	80000834 <panic>
    panic("virtio disk kalloc");
    80005b5a:	00002517          	auipc	a0,0x2
    80005b5e:	ba650513          	addi	a0,a0,-1114 # 80007700 <etext+0x700>
    80005b62:	cd3fa0ef          	jal	80000834 <panic>

0000000080005b66 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005b66:	711d                	addi	sp,sp,-96
    80005b68:	ec86                	sd	ra,88(sp)
    80005b6a:	e8a2                	sd	s0,80(sp)
    80005b6c:	e4a6                	sd	s1,72(sp)
    80005b6e:	e0ca                	sd	s2,64(sp)
    80005b70:	fc4e                	sd	s3,56(sp)
    80005b72:	f852                	sd	s4,48(sp)
    80005b74:	f456                	sd	s5,40(sp)
    80005b76:	f05a                	sd	s6,32(sp)
    80005b78:	ec5e                	sd	s7,24(sp)
    80005b7a:	e862                	sd	s8,16(sp)
    80005b7c:	1080                	addi	s0,sp,96
    80005b7e:	89aa                	mv	s3,a0
    80005b80:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80005b82:	00c52b83          	lw	s7,12(a0)
    80005b86:	001b9b9b          	slliw	s7,s7,0x1
    80005b8a:	1b82                	slli	s7,s7,0x20
    80005b8c:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80005b90:	0001e517          	auipc	a0,0x1e
    80005b94:	b9050513          	addi	a0,a0,-1136 # 80023720 <disk+0x128>
    80005b98:	8d4fb0ef          	jal	80000c6c <acquire>
  for (int i = 0; i < NUM; i++) {
    80005b9c:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005b9e:	0001ea97          	auipc	s5,0x1e
    80005ba2:	a5aa8a93          	addi	s5,s5,-1446 # 800235f8 <disk>
  for (int i = 0; i < 3; i++) {
    80005ba6:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80005ba8:	5c7d                	li	s8,-1
    80005baa:	a8a5                	j	80005c22 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    80005bac:	00fa8733          	add	a4,s5,a5
    80005bb0:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80005bb4:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80005bb6:	0207c563          	bltz	a5,80005be0 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    80005bba:	2905                	addiw	s2,s2,1
    80005bbc:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005bbe:	07490663          	beq	s2,s4,80005c2a <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    80005bc2:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80005bc4:	0001e717          	auipc	a4,0x1e
    80005bc8:	a3470713          	addi	a4,a4,-1484 # 800235f8 <disk>
    80005bcc:	4781                	li	a5,0
    if (disk.free[i]) {
    80005bce:	01874683          	lbu	a3,24(a4)
    80005bd2:	fee9                	bnez	a3,80005bac <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    80005bd4:	2785                	addiw	a5,a5,1
    80005bd6:	0705                	addi	a4,a4,1
    80005bd8:	fe979be3          	bne	a5,s1,80005bce <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80005bdc:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80005be0:	01205d63          	blez	s2,80005bfa <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005be4:	fa042503          	lw	a0,-96(s0)
    80005be8:	d41ff0ef          	jal	80005928 <free_desc>
      for (int j = 0; j < i; j++)
    80005bec:	4785                	li	a5,1
    80005bee:	0127d663          	bge	a5,s2,80005bfa <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005bf2:	fa442503          	lw	a0,-92(s0)
    80005bf6:	d33ff0ef          	jal	80005928 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    80005bfa:	0001e517          	auipc	a0,0x1e
    80005bfe:	a1650513          	addi	a0,a0,-1514 # 80023610 <disk+0x18>
    80005c02:	ba2fc0ef          	jal	80001fa4 <sleep_prepare>
    release(&disk.vdisk_lock);
    80005c06:	0001e517          	auipc	a0,0x1e
    80005c0a:	b1a50513          	addi	a0,a0,-1254 # 80023720 <disk+0x128>
    80005c0e:	8e6fb0ef          	jal	80000cf4 <release>
    sleep();
    80005c12:	bcefc0ef          	jal	80001fe0 <sleep>
    acquire(&disk.vdisk_lock);
    80005c16:	0001e517          	auipc	a0,0x1e
    80005c1a:	b0a50513          	addi	a0,a0,-1270 # 80023720 <disk+0x128>
    80005c1e:	84efb0ef          	jal	80000c6c <acquire>
  for (int i = 0; i < 3; i++) {
    80005c22:	fa040613          	addi	a2,s0,-96
    80005c26:	4901                	li	s2,0
    80005c28:	bf69                	j	80005bc2 <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005c2a:	fa042503          	lw	a0,-96(s0)
    80005c2e:	00451693          	slli	a3,a0,0x4

  if (write)
    80005c32:	0001e797          	auipc	a5,0x1e
    80005c36:	9c678793          	addi	a5,a5,-1594 # 800235f8 <disk>
    80005c3a:	00451713          	slli	a4,a0,0x4
    80005c3e:	0a070713          	addi	a4,a4,160
    80005c42:	973e                	add	a4,a4,a5
    80005c44:	01603633          	snez	a2,s6
    80005c48:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005c4a:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005c4e:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80005c52:	6398                	ld	a4,0(a5)
    80005c54:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005c56:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80005c5a:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    80005c5c:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005c5e:	6390                	ld	a2,0(a5)
    80005c60:	00d60833          	add	a6,a2,a3
    80005c64:	4741                	li	a4,16
    80005c66:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005c6a:	4585                	li	a1,1
    80005c6c:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80005c70:	fa442703          	lw	a4,-92(s0)
    80005c74:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80005c78:	0712                	slli	a4,a4,0x4
    80005c7a:	963a                	add	a2,a2,a4
    80005c7c:	05898813          	addi	a6,s3,88
    80005c80:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005c84:	0007b883          	ld	a7,0(a5)
    80005c88:	9746                	add	a4,a4,a7
    80005c8a:	40000613          	li	a2,1024
    80005c8e:	c710                	sw	a2,8(a4)
  if (write)
    80005c90:	001b3613          	seqz	a2,s6
    80005c94:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005c98:	8e4d                	or	a2,a2,a1
    80005c9a:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005c9e:	fa842603          	lw	a2,-88(s0)
    80005ca2:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005ca6:	00451813          	slli	a6,a0,0x4
    80005caa:	02080813          	addi	a6,a6,32
    80005cae:	983e                	add	a6,a6,a5
    80005cb0:	577d                	li	a4,-1
    80005cb2:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80005cb6:	0612                	slli	a2,a2,0x4
    80005cb8:	98b2                	add	a7,a7,a2
    80005cba:	03068713          	addi	a4,a3,48
    80005cbe:	973e                	add	a4,a4,a5
    80005cc0:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005cc4:	6398                	ld	a4,0(a5)
    80005cc6:	9732                	add	a4,a4,a2
    80005cc8:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005cca:	4689                	li	a3,2
    80005ccc:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005cd0:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005cd4:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80005cd8:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005cdc:	6794                	ld	a3,8(a5)
    80005cde:	0026d703          	lhu	a4,2(a3)
    80005ce2:	8b1d                	andi	a4,a4,7
    80005ce4:	0706                	slli	a4,a4,0x1
    80005ce6:	96ba                	add	a3,a3,a4
    80005ce8:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80005cec:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005cf0:	6798                	ld	a4,8(a5)
    80005cf2:	00275783          	lhu	a5,2(a4)
    80005cf6:	2785                	addiw	a5,a5,1
    80005cf8:	00f71123          	sh	a5,2(a4)
    80005cfc:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005d00:	100017b7          	lui	a5,0x10001
    80005d04:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80005d08:	0049a783          	lw	a5,4(s3)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    80005d0c:	0001e497          	auipc	s1,0x1e
    80005d10:	a1448493          	addi	s1,s1,-1516 # 80023720 <disk+0x128>
  while (b->disk == 1) {
    80005d14:	892e                	mv	s2,a1
    80005d16:	02b79163          	bne	a5,a1,80005d38 <virtio_disk_rw+0x1d2>
    sleep_prepare(b);
    80005d1a:	854e                	mv	a0,s3
    80005d1c:	a88fc0ef          	jal	80001fa4 <sleep_prepare>
    release(&disk.vdisk_lock);
    80005d20:	8526                	mv	a0,s1
    80005d22:	fd3fa0ef          	jal	80000cf4 <release>
    sleep();
    80005d26:	abafc0ef          	jal	80001fe0 <sleep>
    acquire(&disk.vdisk_lock);
    80005d2a:	8526                	mv	a0,s1
    80005d2c:	f41fa0ef          	jal	80000c6c <acquire>
  while (b->disk == 1) {
    80005d30:	0049a783          	lw	a5,4(s3)
    80005d34:	ff2783e3          	beq	a5,s2,80005d1a <virtio_disk_rw+0x1b4>
  }

  disk.info[idx[0]].b = 0;
    80005d38:	fa042903          	lw	s2,-96(s0)
    80005d3c:	00491713          	slli	a4,s2,0x4
    80005d40:	02070713          	addi	a4,a4,32
    80005d44:	0001e797          	auipc	a5,0x1e
    80005d48:	8b478793          	addi	a5,a5,-1868 # 800235f8 <disk>
    80005d4c:	97ba                	add	a5,a5,a4
    80005d4e:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005d52:	0001e997          	auipc	s3,0x1e
    80005d56:	8a698993          	addi	s3,s3,-1882 # 800235f8 <disk>
    80005d5a:	00491713          	slli	a4,s2,0x4
    80005d5e:	0009b783          	ld	a5,0(s3)
    80005d62:	97ba                	add	a5,a5,a4
    80005d64:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005d68:	854a                	mv	a0,s2
    80005d6a:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005d6e:	bbbff0ef          	jal	80005928 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80005d72:	8885                	andi	s1,s1,1
    80005d74:	f0fd                	bnez	s1,80005d5a <virtio_disk_rw+0x1f4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005d76:	0001e517          	auipc	a0,0x1e
    80005d7a:	9aa50513          	addi	a0,a0,-1622 # 80023720 <disk+0x128>
    80005d7e:	f77fa0ef          	jal	80000cf4 <release>
}
    80005d82:	60e6                	ld	ra,88(sp)
    80005d84:	6446                	ld	s0,80(sp)
    80005d86:	64a6                	ld	s1,72(sp)
    80005d88:	6906                	ld	s2,64(sp)
    80005d8a:	79e2                	ld	s3,56(sp)
    80005d8c:	7a42                	ld	s4,48(sp)
    80005d8e:	7aa2                	ld	s5,40(sp)
    80005d90:	7b02                	ld	s6,32(sp)
    80005d92:	6be2                	ld	s7,24(sp)
    80005d94:	6c42                	ld	s8,16(sp)
    80005d96:	6125                	addi	sp,sp,96
    80005d98:	8082                	ret

0000000080005d9a <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005d9a:	1101                	addi	sp,sp,-32
    80005d9c:	ec06                	sd	ra,24(sp)
    80005d9e:	e822                	sd	s0,16(sp)
    80005da0:	e426                	sd	s1,8(sp)
    80005da2:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005da4:	0001e497          	auipc	s1,0x1e
    80005da8:	85448493          	addi	s1,s1,-1964 # 800235f8 <disk>
    80005dac:	0001e517          	auipc	a0,0x1e
    80005db0:	97450513          	addi	a0,a0,-1676 # 80023720 <disk+0x128>
    80005db4:	eb9fa0ef          	jal	80000c6c <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005db8:	100017b7          	lui	a5,0x10001
    80005dbc:	53bc                	lw	a5,96(a5)
    80005dbe:	8b8d                	andi	a5,a5,3
    80005dc0:	10001737          	lui	a4,0x10001
    80005dc4:	d37c                	sw	a5,100(a4)
    80005dc6:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    80005dca:	689c                	ld	a5,16(s1)
    80005dcc:	0204d703          	lhu	a4,32(s1)
    80005dd0:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005dd4:	04f70863          	beq	a4,a5,80005e24 <virtio_disk_intr+0x8a>
    80005dd8:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005ddc:	6898                	ld	a4,16(s1)
    80005dde:	0204d783          	lhu	a5,32(s1)
    80005de2:	8b9d                	andi	a5,a5,7
    80005de4:	078e                	slli	a5,a5,0x3
    80005de6:	97ba                	add	a5,a5,a4
    80005de8:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    80005dea:	00479713          	slli	a4,a5,0x4
    80005dee:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    80005df2:	9726                	add	a4,a4,s1
    80005df4:	01074703          	lbu	a4,16(a4)
    80005df8:	e329                	bnez	a4,80005e3a <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005dfa:	0792                	slli	a5,a5,0x4
    80005dfc:	02078793          	addi	a5,a5,32
    80005e00:	97a6                	add	a5,a5,s1
    80005e02:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    80005e04:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005e08:	a08fc0ef          	jal	80002010 <wakeup>

    disk.used_idx += 1;
    80005e0c:	0204d783          	lhu	a5,32(s1)
    80005e10:	2785                	addiw	a5,a5,1
    80005e12:	17c2                	slli	a5,a5,0x30
    80005e14:	93c1                	srli	a5,a5,0x30
    80005e16:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    80005e1a:	6898                	ld	a4,16(s1)
    80005e1c:	00275703          	lhu	a4,2(a4)
    80005e20:	faf71ce3          	bne	a4,a5,80005dd8 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005e24:	0001e517          	auipc	a0,0x1e
    80005e28:	8fc50513          	addi	a0,a0,-1796 # 80023720 <disk+0x128>
    80005e2c:	ec9fa0ef          	jal	80000cf4 <release>
}
    80005e30:	60e2                	ld	ra,24(sp)
    80005e32:	6442                	ld	s0,16(sp)
    80005e34:	64a2                	ld	s1,8(sp)
    80005e36:	6105                	addi	sp,sp,32
    80005e38:	8082                	ret
      panic("virtio_disk_intr status");
    80005e3a:	00002517          	auipc	a0,0x2
    80005e3e:	8de50513          	addi	a0,a0,-1826 # 80007718 <etext+0x718>
    80005e42:	9f3fa0ef          	jal	80000834 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	0000100f          	fence.i
    800060a0:	12000073          	sfence.vma
    800060a4:	18051073          	csrw	satp,a0
    800060a8:	12000073          	sfence.vma
    800060ac:	02000537          	lui	a0,0x2000
    800060b0:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060b2:	0536                	slli	a0,a0,0xd
    800060b4:	02853083          	ld	ra,40(a0)
    800060b8:	03053103          	ld	sp,48(a0)
    800060bc:	03853183          	ld	gp,56(a0)
    800060c0:	04053203          	ld	tp,64(a0)
    800060c4:	04853283          	ld	t0,72(a0)
    800060c8:	05053303          	ld	t1,80(a0)
    800060cc:	05853383          	ld	t2,88(a0)
    800060d0:	7120                	ld	s0,96(a0)
    800060d2:	7524                	ld	s1,104(a0)
    800060d4:	7d2c                	ld	a1,120(a0)
    800060d6:	6150                	ld	a2,128(a0)
    800060d8:	6554                	ld	a3,136(a0)
    800060da:	6958                	ld	a4,144(a0)
    800060dc:	6d5c                	ld	a5,152(a0)
    800060de:	0a053803          	ld	a6,160(a0)
    800060e2:	0a853883          	ld	a7,168(a0)
    800060e6:	0b053903          	ld	s2,176(a0)
    800060ea:	0b853983          	ld	s3,184(a0)
    800060ee:	0c053a03          	ld	s4,192(a0)
    800060f2:	0c853a83          	ld	s5,200(a0)
    800060f6:	0d053b03          	ld	s6,208(a0)
    800060fa:	0d853b83          	ld	s7,216(a0)
    800060fe:	0e053c03          	ld	s8,224(a0)
    80006102:	0e853c83          	ld	s9,232(a0)
    80006106:	0f053d03          	ld	s10,240(a0)
    8000610a:	0f853d83          	ld	s11,248(a0)
    8000610e:	10053e03          	ld	t3,256(a0)
    80006112:	10853e83          	ld	t4,264(a0)
    80006116:	11053f03          	ld	t5,272(a0)
    8000611a:	11853f83          	ld	t6,280(a0)
    8000611e:	7928                	ld	a0,112(a0)
    80006120:	10200073          	sret
	...
