#include "sys_tick_timer.hpp"

volatile uint32_t sys_tick_ms = 0;

/**
 * @brief SysTick定时器初始化（1ms中断）
 */
void SysTick_Timer_Init(void)
{
    SysTick->CTRL &= ~SysTick_CTRL_ENABLE_Msk;
    
    // ? 硬编码72MHz主频（替代SystemCoreClock，避免宏定义错误）
    uint32_t HCLK = 72000000; // 72MHz
    SysTick->LOAD = (HCLK / 8) / 1000 - 1;  // 8999 → 1ms中断
    SysTick->VAL  = 0;                                 
    SysTick->CTRL = SysTick_CTRL_CLKSOURCE_Msk |       
                    SysTick_CTRL_TICKINT_Msk   |       
                    SysTick_CTRL_ENABLE_Msk;            
}

/**
 * @brief 获取当前毫秒时间戳
 */
uint32_t Get_SysTick_MS(void)
{
    // 读取时做临时变量中转，避免volatile变量频繁访问影响性能
    uint32_t temp = sys_tick_ms;
    return temp;
}

/**
 * @brief SysTick中断服务函数（1ms执行一次，更新时间戳）
 * @note 必须放在全局命名空间，且确保中断向量表映射正确
 */
extern "C" void SysTick_Handler(void)
{
    // 仅更新时间戳，无其他耗时操作（中断中极简原则）
    sys_tick_ms++;
}