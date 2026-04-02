#ifndef __STM32F10X_CONF_H
#define __STM32F10X_CONF_H

// 启用常用外设库（根据需要添加，至少保留这两个）
#include "stm32f10x_gpio.h"   // GPIO外设
#include "stm32f10x_rcc.h"    // 时钟外设
#include "misc.h"             // 参数检查（必须有，否则会报assert_param错误）

// 以下是其他可选外设，暂时用不到可以注释掉
//#include "stm32f10x_adc.h"
//#include "stm32f10x_can.h"
//#include "stm32f10x_usart.h"
//#include "stm32f10x_spi.h"

#endif /* __STM32F10X_CONF_H */