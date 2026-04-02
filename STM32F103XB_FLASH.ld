/* 入口点：复位 handler */
ENTRY(Reset_Handler)

/* 栈顶地址：RAM 结束地址（RAM 起始 0x20000000 + 4KB = 0x20001000） */
_estack = 0x20001000;

/* 最小堆/栈大小（按需调整） */
_Min_Heap_Size = 0x80;  /* 128字节堆 */
_Min_Stack_Size = 0x200; /* 512字节栈 */

/* 内存区域定义（低密度STM32F103：32KB Flash + 4KB RAM） */
MEMORY
{
  FLASH (rx)      : ORIGIN = 0x08000000, LENGTH = 0x8000  /* 32KB Flash */
  RAM (xrw)       : ORIGIN = 0x20000000, LENGTH = 0x1000   /* 4KB RAM */
  MEMORY_B1 (rx)  : ORIGIN = 0x60000000, LENGTH = 0K       /* 无外部存储 */
}

/* 输出段配置 */
SECTIONS
{
  /* 中断向量表（放在Flash起始地址） */
  .isr_vector :
  {
    . = ALIGN(4);
    KEEP(*(.isr_vector)) /* 启动文件中的中断向量表 */
    . = ALIGN(4);
  } >FLASH

  /* 代码段（Flash中） */
  .text :
  {
    . = ALIGN(4);
    *(.text)           /* 代码 */
    *(.text*)          /* 带后缀的代码 */
    *(.rodata)         /* 只读常量（字符串、const变量） */
    *(.rodata*)        /* 带后缀的只读常量 */
    *(.glue_7)         /* ARM<->Thumb 代码胶水 */
    *(.glue_7t)        /* Thumb<->ARM 代码胶水 */

    KEEP (*(.init))    /* 初始化函数 */
    KEEP (*(.fini))    /* 终止函数 */

    . = ALIGN(4);
    _etext = .;        /* 代码段结束地址（全局符号） */
  } >FLASH

  /* C++ 异常处理相关（禁用异常可保留） */
  .ARM.extab   : { *(.ARM.extab* .gnu.linkonce.armextab.*) } >FLASH
  .ARM : {
    __exidx_start = .;
    *(.ARM.exidx*)
    __exidx_end = .;
  } >FLASH

  .ARM.attributes : { *(.ARM.attributes) } >FLASH

  /* 初始化数组（C++ 静态构造函数） */
  .preinit_array     :
  {
    PROVIDE_HIDDEN (__preinit_array_start = .);
    KEEP (*(.preinit_array*))
    PROVIDE_HIDDEN (__preinit_array_end = .);
  } >FLASH
  .init_array :
  {
    PROVIDE_HIDDEN (__init_array_start = .);
    KEEP (*(SORT(.init_array.*)))
    KEEP (*(.init_array*))
    PROVIDE_HIDDEN (__init_array_end = .);
  } >FLASH
  .fini_array :
  {
    PROVIDE_HIDDEN (__fini_array_start = .);
    KEEP (*(.fini_array*))
    KEEP (*(SORT(.fini_array.*)))
    PROVIDE_HIDDEN (__fini_array_end = .);
  } >FLASH

  /* 数据段初始化源地址（Flash中） */
  _sidata = .;

  /* 初始化数据段（RAM中，加载地址在Flash） */
  .data : AT ( _sidata )
  {
    . = ALIGN(4);
    _sdata = .;        /* 数据段起始地址（全局符号） */
    *(.data)           /* 初始化数据 */
    *(.data*)          /* 带后缀的初始化数据 */

    . = ALIGN(4);
    _edata = .;        /* 数据段结束地址（全局符号） */
  } >RAM

  /* 未初始化数据段（RAM中，自动清零） */
  . = ALIGN(4);
  .bss :
  {
    _sbss = .;         /* BSS段起始地址（全局符号） */
    __bss_start__ = _sbss;
    *(.bss)
    *(.bss*)
    *(COMMON)          /* 公共未初始化变量 */

    . = ALIGN(4);
    _ebss = .;         /* BSS段结束地址（全局符号） */
    __bss_end__ = _ebss;
  } >RAM

  /* 全局结束符号 */
  PROVIDE ( end = _ebss );
  PROVIDE ( _end = _ebss );

  /* 堆/栈检查（确保RAM足够） */
  ._user_heap_stack :
  {
    . = ALIGN(4);
    . = . + _Min_Heap_Size;
    . = . + _Min_Stack_Size;
    . = ALIGN(4);
  } >RAM

  /* 外部存储段（未使用） */
  .memory_b1_text :
  {
    *(.mb1text)
    *(.mb1text*)
    *(.mb1rodata)
    *(.mb1rodata*)
  } >MEMORY_B1

  /* 丢弃标准库未使用部分（减小固件大小） */
  /DISCARD/ :
  {
    libc.a ( * )
    libm.a ( * )
    libgcc.a ( * )
    libstdc++.a ( * )
  }
}