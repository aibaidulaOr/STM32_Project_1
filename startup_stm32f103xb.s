.syntax unified
.cpu cortex-m3
.fpu softvfp
.thumb

.global g_pfnVectors
.global Default_Handler

/* 数据段初始化相关符号（链接脚本会定义） */
.word _sidata
.word _sdata
.word _edata
.word _sbss
.word _ebss

/* 复位 handler 入口 */
.section .text.Reset_Handler
.weak Reset_Handler
.type Reset_Handler, %function
Reset_Handler:
    bl  SystemInit                  /* 初始化系统时钟 */
    ldr r0, =_sdata                 /* 数据段起始地址 */
    ldr r1, =_edata                 /* 数据段结束地址 */
    ldr r2, =_sidata                /* 数据段初始化源地址（Flash中） */
    movs r3, #0
    b LoopCopyDataInit              /* 复制数据段到RAM */

CopyDataInit:
    ldr r4, [r2, r3]
    str r4, [r0, r3]
    adds r3, r3, #4
LoopCopyDataInit:
    adds r4, r0, r3
    cmp r4, r1
    bcc CopyDataInit                /* 未复制完则继续 */

/* 清零BSS段 */
ldr r2, =_sbss
ldr r4, =_ebss
movs r3, #0
b LoopFillZerobss
FillZerobss:
    str  r3, [r2]
    adds r2, r2, #4
LoopFillZerobss:
    cmp r2, r4
    bcc FillZerobss                 /* 未清零完则继续 */

/* 调用C库初始化和main函数 */
bl __libc_init_array
bl main
bx lr                              /* main返回后退出 */
.size Reset_Handler, .-Reset_Handler

/* 默认中断 handler（死循环） */
.section .text.Default_Handler,"ax",%progbits
Default_Handler:
Infinite_Loop:
    b Infinite_Loop
.size Default_Handler, .-Default_Handler

/* 中断向量表（低密度STM32F103专用） */
.section .isr_vector,"a",%progbits
.type g_pfnVectors, %object
.size g_pfnVectors, .-g_pfnVectors

g_pfnVectors:
    .word _estack                   /* 栈顶地址（链接脚本定义） */
    .word Reset_Handler             /* 复位 handler */
    .word NMI_Handler               /* NMI handler */
    .word HardFault_Handler         /* 硬 fault handler */
    .word MemManage_Handler         /* 内存管理 fault handler */
    .word BusFault_Handler          /* 总线 fault handler */
    .word UsageFault_Handler        /* 使用 fault handler */
    .word 0                         /* 保留 */
    .word 0                         /* 保留 */
    .word 0                         /* 保留 */
    .word 0                         /* 保留 */
    .word SVC_Handler               /* SVC handler */
    .word DebugMon_Handler          /* 调试 monitor handler */
    .word 0                         /* 保留 */
    .word PendSV_Handler            /* PendSV handler */
    .word SysTick_Handler           /* SysTick handler */

    /* 外部中断 handler */
    .word WWDG_IRQHandler           /* 窗口看门狗 */
    .word PVD_IRQHandler            /* PVD 通过 EXTI 线检测 */
    .word TAMPER_IRQHandler         /* 篡改检测 */
    .word RTC_IRQHandler            /* RTC */
    .word FLASH_IRQHandler          /* FLASH */
    .word RCC_IRQHandler            /* RCC */
    .word EXTI0_IRQHandler          /* EXTI 线0 */
    .word EXTI1_IRQHandler          /* EXTI 线1 */
    .word EXTI2_IRQHandler          /* EXTI 线2 */
    .word EXTI3_IRQHandler          /* EXTI 线3 */
    .word EXTI4_IRQHandler          /* EXTI 线4 */
    .word DMA1_Channel1_IRQHandler  /* DMA1 通道1 */
    .word DMA1_Channel2_IRQHandler  /* DMA1 通道2 */
    .word DMA1_Channel3_IRQHandler  /* DMA1 通道3 */
    .word DMA1_Channel4_IRQHandler  /* DMA1 通道4 */
    .word DMA1_Channel5_IRQHandler  /* DMA1 通道5 */
    .word DMA1_Channel6_IRQHandler  /* DMA1 通道6 */
    .word DMA1_Channel7_IRQHandler  /* DMA1 通道7 */
    .word ADC1_2_IRQHandler         /* ADC1和ADC2 */
    .word USB_HP_CAN1_TX_IRQHandler /* USB 高优先级 / CAN1 TX */
    .word USB_LP_CAN1_RX0_IRQHandler/* USB 低优先级 / CAN1 RX0 */
    .word CAN1_RX1_IRQHandler       /* CAN1 RX1 */
    .word CAN1_SCE_IRQHandler       /* CAN1 SCE */
    .word EXTI9_5_IRQHandler        /* EXTI 线9-5 */
    .word TIM1_BRK_IRQHandler       /* TIM1 刹车 */
    .word TIM1_UP_IRQHandler        /* TIM1 更新 */
    .word TIM1_TRG_COM_IRQHandler   /* TIM1 触发和通信 */
    .word TIM1_CC_IRQHandler        /* TIM1 捕获比较 */
    .word TIM2_IRQHandler           /* TIM2 */
    .word TIM3_IRQHandler           /* TIM3 */
    .word TIM4_IRQHandler           /* TIM4 */
    .word I2C1_EV_IRQHandler        /* I2C1 事件 */
    .word I2C1_ER_IRQHandler        /* I2C1 错误 */
    .word I2C2_EV_IRQHandler        /* I2C2 事件 */
    .word I2C2_ER_IRQHandler        /* I2C2 错误 */
    .word SPI1_IRQHandler           /* SPI1 */
    .word SPI2_IRQHandler           /* SPI2 */
    .word USART1_IRQHandler         /* USART1 */
    .word USART2_IRQHandler         /* USART2 */
    .word USART3_IRQHandler         /* USART3 */
    .word EXTI15_10_IRQHandler      /* EXTI 线15-10 */
    .word RTC_Alarm_IRQHandler      /* RTC 闹钟 */
    .word USBWakeUp_IRQHandler      /* USB 唤醒 */

/* 定义所有中断 handler 为弱符号，默认指向 Default_Handler */
.weak NMI_Handler
.thumb_set NMI_Handler,Default_Handler
.weak HardFault_Handler
.thumb_set HardFault_Handler,Default_Handler
.weak MemManage_Handler
.thumb_set MemManage_Handler,Default_Handler
.weak BusFault_Handler
.thumb_set BusFault_Handler,Default_Handler
.weak UsageFault_Handler
.thumb_set UsageFault_Handler,Default_Handler
.weak SVC_Handler
.thumb_set SVC_Handler,Default_Handler
.weak DebugMon_Handler
.thumb_set DebugMon_Handler,Default_Handler
.weak PendSV_Handler
.thumb_set PendSV_Handler,Default_Handler
.weak SysTick_Handler
.thumb_set SysTick_Handler,Default_Handler
.weak WWDG_IRQHandler
.thumb_set WWDG_IRQHandler,Default_Handler
.weak PVD_IRQHandler
.thumb_set PVD_IRQHandler,Default_Handler
.weak TAMPER_IRQHandler
.thumb_set TAMPER_IRQHandler,Default_Handler
.weak RTC_IRQHandler
.thumb_set RTC_IRQHandler,Default_Handler
.weak FLASH_IRQHandler
.thumb_set FLASH_IRQHandler,Default_Handler
.weak RCC_IRQHandler
.thumb_set RCC_IRQHandler,Default_Handler
.weak EXTI0_IRQHandler
.thumb_set EXTI0_IRQHandler,Default_Handler
.weak EXTI1_IRQHandler
.thumb_set EXTI1_IRQHandler,Default_Handler
.weak EXTI2_IRQHandler
.thumb_set EXTI2_IRQHandler,Default_Handler
.weak EXTI3_IRQHandler
.thumb_set EXTI3_IRQHandler,Default_Handler
.weak EXTI4_IRQHandler
.thumb_set EXTI4_IRQHandler,Default_Handler
.weak DMA1_Channel1_IRQHandler
.thumb_set DMA1_Channel1_IRQHandler,Default_Handler
.weak DMA1_Channel2_IRQHandler
.thumb_set DMA1_Channel2_IRQHandler,Default_Handler
.weak DMA1_Channel3_IRQHandler
.thumb_set DMA1_Channel3_IRQHandler,Default_Handler
.weak DMA1_Channel4_IRQHandler
.thumb_set DMA1_Channel4_IRQHandler,Default_Handler
.weak DMA1_Channel5_IRQHandler
.thumb_set DMA1_Channel5_IRQHandler,Default_Handler
.weak DMA1_Channel6_IRQHandler
.thumb_set DMA1_Channel6_IRQHandler,Default_Handler
.weak DMA1_Channel7_IRQHandler
.thumb_set DMA1_Channel7_IRQHandler,Default_Handler
.weak ADC1_2_IRQHandler
.thumb_set ADC1_2_IRQHandler,Default_Handler
.weak USB_HP_CAN1_TX_IRQHandler
.thumb_set USB_HP_CAN1_TX_IRQHandler,Default_Handler
.weak USB_LP_CAN1_RX0_IRQHandler
.thumb_set USB_LP_CAN1_RX0_IRQHandler,Default_Handler
.weak CAN1_RX1_IRQHandler
.thumb_set CAN1_RX1_IRQHandler,Default_Handler
.weak CAN1_SCE_IRQHandler
.thumb_set CAN1_SCE_IRQHandler,Default_Handler
.weak EXTI9_5_IRQHandler
.thumb_set EXTI9_5_IRQHandler,Default_Handler
.weak TIM1_BRK_IRQHandler
.thumb_set TIM1_BRK_IRQHandler,Default_Handler
.weak TIM1_UP_IRQHandler
.thumb_set TIM1_UP_IRQHandler,Default_Handler
.weak TIM1_TRG_COM_IRQHandler
.thumb_set TIM1_TRG_COM_IRQHandler,Default_Handler
.weak TIM1_CC_IRQHandler
.thumb_set TIM1_CC_IRQHandler,Default_Handler
.weak TIM2_IRQHandler
.thumb_set TIM2_IRQHandler,Default_Handler
.weak TIM3_IRQHandler
.thumb_set TIM3_IRQHandler,Default_Handler
.weak TIM4_IRQHandler
.thumb_set TIM4_IRQHandler,Default_Handler
.weak I2C1_EV_IRQHandler
.thumb_set I2C1_EV_IRQHandler,Default_Handler
.weak I2C1_ER_IRQHandler
.thumb_set I2C1_ER_IRQHandler,Default_Handler
.weak I2C2_EV_IRQHandler
.thumb_set I2C2_EV_IRQHandler,Default_Handler
.weak I2C2_ER_IRQHandler
.thumb_set I2C2_ER_IRQHandler,Default_Handler
.weak SPI1_IRQHandler
.thumb_set SPI1_IRQHandler,Default_Handler
.weak SPI2_IRQHandler
.thumb_set SPI2_IRQHandler,Default_Handler
.weak USART1_IRQHandler
.thumb_set USART1_IRQHandler,Default_Handler
.weak USART2_IRQHandler
.thumb_set USART2_IRQHandler,Default_Handler
.weak USART3_IRQHandler
.thumb_set USART3_IRQHandler,Default_Handler
.weak EXTI15_10_IRQHandler
.thumb_set EXTI15_10_IRQHandler,Default_Handler
.weak RTC_Alarm_IRQHandler
.thumb_set RTC_Alarm_IRQHandler,Default_Handler
.weak USBWakeUp_IRQHandler
.thumb_set USBWakeUp_IRQHandler,Default_Handler