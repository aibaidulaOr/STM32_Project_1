#ifndef USART3_HPP
#define USART3__HPP

extern "C" {
#include "stm32f10x.h"
#include "stm32f10x_rcc.h"
#include "stm32f10x_gpio.h"
#include "stm32f10x_usart.h"
}
#include <cstddef>
void USART3_Init(void);
void USART3_SendByte(uint8_t ch);
void USART3_SendString(const char *str);
uint8_t USART3_ReceiveByte(uint32_t timeout_ms);

#endif