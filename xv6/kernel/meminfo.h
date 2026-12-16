#ifndef _MEMINFO_H_
#define _MEMINFO_H_

struct meminfo {
  uint64 page_size;    // Tamano de pagina en bytes (4096)
  uint64 free_frames;  // Numero de marcos libres en kmem.freelist
  uint64 free_bytes;   // Memoria fisica libre en bytes (free_frames * PGSIZE)
  uint64 proc_sz;      // Tamano de memoria virtual del proceso actual (p->sz)
};

#endif