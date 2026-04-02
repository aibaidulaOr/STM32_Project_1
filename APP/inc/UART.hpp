// #ifndef USART_HPP
// #define USART__HPP

// extern "C" {
// #include "stm32f10x.h"
// #include "stm32f10x_rcc.h"
// #include "stm32f10x_gpio.h"
// }
// #include "sys_tick_timer.hpp"

// void delay_us(uint32_t us);

// /********************* 3. 软UART GPIO初始化 *********************/
// void Soft_UART_Init(void);

// /********************* 4. 软UART发送单个字节（核心） *********************/
// void Soft_UART_SendByte(uint8_t data);

// /********************* 5. 软UART发送字符串（辅助函数） *********************/
// void Soft_UART_SendString(const char *str);

// /********************* 6. 软UART接收单个字节（查询方式，新手友好） *********************/
// // 返回值：接收的字节（0xFF表示接收失败）
// uint8_t Soft_UART_ReceiveByte(void);

// #endif