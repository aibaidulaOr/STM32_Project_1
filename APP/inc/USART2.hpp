#pragma once

extern "C" {
#include "stm32f10x.h"
#include "stm32f10x_rcc.h"
#include "stm32f10x_gpio.h"
#include "stm32f10x_usart.h"
}

void USART2_Init(void);
void USART2_SendByte(uint8_t ch);
void USART2_SendString(const char *str);

uint8_t USART2_ReceiveByte(uint32_t timeout_ms);
