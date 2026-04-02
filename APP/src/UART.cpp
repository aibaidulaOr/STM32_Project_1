// extern "C" {
// #include "stm32f10x.h"
// #include "stm32f10x_rcc.h"
// #include "stm32f10x_gpio.h"
// }
// #include "sys_tick_timer.hpp"
// #include "UART.hpp"

// #define BIT_DURATION_US     (1000000 / 9600)

// void delay_us(uint32_t us)
// {
//     uint32_t start_tick = sys_tick_ms * 1000 + (SysTick->LOAD - SysTick->VAL) / 9;
//     // 72MHz/8=9MHz → 1个SysTick时钟=1/9 μs → (LOAD-VAL)/9 = 当前已过μs
//     while((sys_tick_ms * 1000 + (SysTick->LOAD - SysTick->VAL) / 9) - start_tick < us);
// }

// /********************* 3. 软UART GPIO初始化 *********************/
// void Soft_UART_Init(void)
// {
//     GPIO_InitTypeDef GPIO_InitStruct = {0};

//     // 使能GPIOB时钟（引脚对应GPIOB）
//     RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOB, ENABLE);

//     // 配置TX引脚：推挽输出（初始高电平，UART空闲态）
//     GPIO_InitStruct.GPIO_Pin = GPIO_Pin_0;
//     GPIO_InitStruct.GPIO_Mode = GPIO_Mode_Out_PP;
//     GPIO_InitStruct.GPIO_Speed = GPIO_Speed_50MHz;
//     GPIO_Init(GPIOB, &GPIO_InitStruct);
//     GPIO_SetBits(GPIOB, GPIO_Pin_0); 

//     GPIO_InitStruct.GPIO_Pin = GPIO_Pin_1;
//     GPIO_InitStruct.GPIO_Mode = GPIO_Mode_IPU; // 上拉输入
//     GPIO_Init(GPIOB, &GPIO_InitStruct);
// }

// /********************* 4. 软UART发送单个字节（核心） *********************/
// void Soft_UART_SendByte(uint8_t data)
// {
//     /******** 步骤1：发送起始位（低电平，持续1位时长） ********/
//     GPIO_ResetBits(GPIOB, GPIO_Pin_0);
//     delay_us(BIT_DURATION_US);

//     /******** 步骤2：发送8位数据位（先低后高，LSB优先） ********/
//     for(uint8_t i = 0; i < 8; i++)
//     {
//         // 取当前位（最低位开始）
//         if(data & (1 << i))
//         {
//             GPIO_SetBits(GPIOB, GPIO_Pin_0); // 高电平=1
//         }
//         else
//         {
//             GPIO_ResetBits(GPIOB, GPIO_Pin_0); // 低电平=0
//         }
//         delay_us(BIT_DURATION_US); // 保持当前位时长
//     }

//     /******** 步骤3：发送停止位（高电平，持续1位时长） ********/
//     GPIO_SetBits(GPIOB, GPIO_Pin_0);
//     delay_us(BIT_DURATION_US);

//     // 帧间隔（可选，增加稳定性）
//     delay_us(BIT_DURATION_US);
// }

// /********************* 5. 软UART发送字符串（辅助函数） *********************/
// void Soft_UART_SendString(const char *str)
// {
//     while(*str != '\0')
//     {
//         Soft_UART_SendByte(*str);
//         str++;
//     }
// }

// /********************* 6. 软UART接收单个字节（查询方式，新手友好） *********************/
// // 返回值：接收的字节（0xFF表示接收失败）
// uint8_t Soft_UART_ReceiveByte(void)
// {
//     uint8_t data = 0;

//     /******** 步骤1：等待起始位（RX引脚从高→低跳变） ********/
//     // 跳过空闲态（高电平）
//     while(GPIO_ReadInputDataBit(GPIOB, GPIO_Pin_1) == SET);
//     // 延时半个位时长，对准位中心（减少采样误差）
//     delay_us(BIT_DURATION_US / 2);

//     /******** 步骤2：读取8位数据位（LSB优先） ********/
//     for(uint8_t i = 0; i < 8; i++)
//     {
//         delay_us(BIT_DURATION_US); // 等待1位时长
//         // 读取当前位电平，存入data对应位
//         if(GPIO_ReadInputDataBit(GPIOB, GPIO_Pin_1) == SET)
//         {
//             data |= (1 << i);
//         }
//         // 低电平则无需操作（默认0）
//     }

//     /******** 步骤3：验证停止位（高电平） ********/
//     delay_us(BIT_DURATION_US);
//     if(GPIO_ReadInputDataBit(GPIOB, GPIO_Pin_1) != SET)
//     {
//         return 0xFF; // 停止位错误，接收失败
//     }

//     return data;
// }