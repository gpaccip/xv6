# Proyecto de Sistemas Operativos — Extensiones sobre xv6-riscv

Implementación de extensiones en el núcleo (*kernel*) y espacio de usuario sobre el sistema operativo educativo **xv6-riscv** del MIT, desarrollado como parte de la asignatura de Sistemas Operativos.

* **Repositorio base original:** [mit-pdos/xv6-riscv](https://github.com/mit-pdos/xv6-riscv)
* **Commit base de referencia:** `fa2ddcb` *(usertests: bound the zero-length pipe read regression test)*
* **Ubicación del código fuente:** Subdirectorio `xv6/` (conservando la licencia MIT original).

---

## 1. Requisitos previos (Ubuntu / WSL)

Instala la cadena de compilación cruzada para RISC-V, el emulador QEMU y las utilidades necesarias:

```bash
sudo apt update
sudo apt install -y git build-essential gdb-multiarch qemu-system-riscv \
  gcc-riscv64-linux-gnu binutils-riscv64-linux-gnu bc
```

Verifica las versiones instaladas:

```bash
riscv64-linux-gnu-gcc --version
qemu-system-riscv64 --version
```

---

## 2. Clonación, compilación y ejecución

```bash
git clone [https://github.com/gpaccip/xv6.git](https://github.com/gpaccip/xv6.git)
cd xv6/xv6
make clean
make
make qemu
```

Cuando aparezca el prompt `$`, xv6 estará listo para recibir comandos.

* **Para salir de QEMU:** presiona `Ctrl + A`, suelta ambas teclas y luego presiona `X`.

---

## 3. Módulo 1: Inspección y gestión de memoria

### Cambios implementados
* **Llamada al sistema `getmeminfo` (`SYS_getmeminfo = 23`):** consulta dinámicamente el tamaño de página (`PGSIZE`), el número de marcos libres en `kmem.freelist` (mediante `kfreemem_pages()` protegida con `kmem.lock`), la memoria física disponible y el tamaño de memoria virtual del proceso invocador (`p->sz`).
* **Seguridad y validación:** rechazo de punteros nulos (`NULL`) y transferencia segura núcleo → usuario con `copyout(p->pagetable, p->sz, addr, ...)`.
* **Archivos añadidos/modificados:**
  * Núcleo: `kernel/meminfo.h`, `kernel/kalloc.c`, `kernel/defs.h`, `kernel/syscall.h`, `kernel/syscall.c`, `kernel/sysproc.c`
  * Usuario y compilación: `user/meminfo.c`, `user/memtest.c`, `user/user.h`, `user/usys.pl`, `Makefile`

### Uso y pruebas dentro de xv6

Ejecuta los comandos directamente en el shell `$` de xv6:

```text
meminfo
memtest
memtest 64
meminfo
```

* **`meminfo`**: muestra en tiempo real el tamaño de página (4096 bytes), marcos físicos libres, memoria física libre (KiB y bytes) y tamaño de memoria virtual del proceso (`p->sz`).
* **`memtest [paginas]`**: reserva memoria dinámica con `sbrk()` (32 páginas / 128 KiB por defecto, o la cantidad indicada entre `1` y `2048`), escribe en cada página, mide la variación de marcos libres y `p->sz`, libera la memoria con `sbrk()` negativo verificando su recuperación total y ejecuta pruebas de seguridad con puntero nulo y dirección inválida (`PASS` cuando retorna `-1`).

---

## 4. Flujo de trabajo con Git

Cada módulo se desarrolla en su propia rama antes de integrarse a `main` mediante Pull Request:

```bash
git checkout feat/entregable1-memoria
```
