extern "C" {
#include "stm32f10x.h"
#include "stm32f10x_rcc.h"
#include "stm32f10x_gpio.h"
}
#include "sys_tick_timer.hpp"
#include "USART2.hpp"
#include "USART3.hpp"

// #include "UART.hpp"

void GPIO_Configuration_13(void);
void delay_ms(uint32_t ms);
void SysTick_Timer_Init(void);
uint32_t Get_SysTick_MS(void);
// void Soft_UART_Init(void);

void USART2_Init(void);
void USART2_SendString(const char *str);
uint8_t USART2_ReceiveByte(uint32_t timeout_ms);

void USART3_Init(void);
void USART3_SendString(const char *str);
uint8_t USART3_ReceiveByte(uint32_t timeout_ms);

int main(void)
{
    SystemInit();
    SysTick_Timer_Init();
    USART2_Init();
    USART3_Init();
    GPIO_Configuration_13();

    static uint32_t last_led_time = 0;
    const uint32_t led_interval = 500;
    bool a = false;

    while (1)
    {
        uint32_t now = Get_SysTick_MS();
        if(now - last_led_time >= led_interval)
        {
            last_led_time = now;
            a = !a;
        }

        if(a)   // GPIOC->ODR ^= (GPIO_Pin_13 | GPIO_Pin_15);
        {
            GPIO_SetBits(GPIOC, GPIO_Pin_13);    
            GPIO_ResetBits(GPIOC, GPIO_Pin_15);
            USART2_SendString("D");
            USART3_SendString("D");
            // Soft_UART_SendString("Hello Soft UART!\r\n");
        }
        else
        {
            
            GPIO_ResetBits(GPIOC, GPIO_Pin_13);
            GPIO_SetBits(GPIOC, GPIO_Pin_15); // 高电平（共阴极LED亮）
        }        
    }
}
void GPIO_Configuration_13(void)
{
    RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOC, ENABLE);   // 1. 使能GPIOC时钟

    GPIO_InitTypeDef GPIO_InitStructure = {0};
    GPIO_InitStructure.GPIO_Pin     = GPIO_Pin_13 | GPIO_Pin_15;          // 选择要配置的引脚
    GPIO_InitStructure.GPIO_Mode    = GPIO_Mode_Out_PP;     // 推挽输出模式
    GPIO_InitStructure.GPIO_Speed   = GPIO_Speed_2MHz;      // 输出速率为2MHz

    GPIO_Init(GPIOC, &GPIO_InitStructure);
    GPIO_SetBits(GPIOC, GPIO_Pin_13); 
}

// __attribute__((optimize("O0")))
void delay_ms(uint32_t ms)
{
    uint32_t i, j;
    for (i = 0; i < ms; i++)
    {
        for (j = 0; j < 10000; j++);
    }
}



#ifdef  USE_FULL_ASSERT
void assert_failed(uint8_t* file, uint32_t line)
{
    while (1)
    {
    }
}
#endif