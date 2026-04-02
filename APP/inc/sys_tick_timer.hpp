#ifndef SYS_TICK_TIMER_HPP
#define SYS_TICK_TIMER_HPP

#include "stm32f10x.h"
extern volatile uint32_t sys_tick_ms;
/**
 * @brief 初始化SysTick定时器，配置为1ms中断一次
 * @note 基于72MHz主频配置，若主频不同需修改内部LOAD值
 * @retval 无
 */
void SysTick_Timer_Init(void);

/**
 * @brief 获取当前毫秒级时间戳（1ms自增）
 * @note 无阻塞，可在任意位置调用
 * @retval 当前时间戳（ms）
 */
uint32_t Get_SysTick_MS(void);

#endif // SYS_TICK_TIMER_HPP