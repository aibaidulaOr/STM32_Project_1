#include "USART3.hpp"

void USART3_Init(void)
{
    // 1. 必须初始化结构体（C++局部变量无默认0，避免脏数据）
    GPIO_InitTypeDef GPIO_InitStruct = {0};
    USART_InitTypeDef USART_InitStruct = {0};

    // ========== 关键：禁用TIM2，彻底避免抢占PB10 ==========
    RCC_APB1PeriphClockCmd(RCC_APB1Periph_TIM2, DISABLE);

    // 2. 仅开启AFIO时钟（PB10/11必需），关闭重映射（用默认PB10/11）
    RCC_APB2PeriphClockCmd(RCC_APB2Periph_AFIO, ENABLE);
    // 注释掉重映射！用USART3默认引脚PB10/11
    // GPIO_PinRemapConfig(GPIO_PartialRemap_USART3, ENABLE);

    // 3. 使能GPIOB（PB10/11）和USART3时钟
    RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOB, ENABLE);  
    RCC_APB1PeriphClockCmd(RCC_APB1Periph_USART3, ENABLE);

    // 4. 配置PB10（USART3_TX）：复用推挽输出
    GPIO_InitStruct.GPIO_Pin = GPIO_Pin_10;
    GPIO_InitStruct.GPIO_Mode = GPIO_Mode_AF_PP;
    GPIO_InitStruct.GPIO_Speed = GPIO_Speed_50MHz;
    GPIO_Init(GPIOB, &GPIO_InitStruct);

    // 5. 配置PB11（USART3_RX）：浮空输入
    GPIO_InitStruct.GPIO_Pin = GPIO_Pin_11;
    GPIO_InitStruct.GPIO_Mode = GPIO_Mode_IN_FLOATING;
    GPIO_Init(GPIOB, &GPIO_InitStruct);

    // 6. USART3参数（和USART2完全一致，9600 8N1）
    USART_InitStruct.USART_BaudRate = 9600;
    USART_InitStruct.USART_WordLength = USART_WordLength_8b;
    USART_InitStruct.USART_StopBits = USART_StopBits_1;
    USART_InitStruct.USART_Parity = USART_Parity_No;
    USART_InitStruct.USART_HardwareFlowControl = USART_HardwareFlowControl_None;
    USART_InitStruct.USART_Mode = USART_Mode_Tx | USART_Mode_Rx;
    USART_Init(USART3, &USART_InitStruct);

    // 7. 使能USART3 + 极简同步（无多余操作）
    USART_Cmd(USART3, ENABLE);
    uint32_t sync = 0;
    while(sync++ < 100) { __NOP(); }
}

void USART3_SendByte(uint8_t ch)
{
    uint32_t timeout = 5000; // 超时阈值（足够大，兼容USART3时序，又防卡死）
    // 1. 死等TXE（和USART2完全一致，仅加超时）
    while (USART_GetFlagStatus(USART3, USART_FLAG_TXE) == RESET)
    {
        timeout--;
        if (timeout == 0) return; // 仅超时退出，无其他操作
        __NOP();
    }
    // 2. 发送数据（和USART2完全一致）
    USART_SendData(USART3, ch);
    
    // 3. 新增：等待TC（USART3必需，USART2容错高无需）
    timeout = 5000;
    while (USART_GetFlagStatus(USART3, USART_FLAG_TC) == RESET)
    {
        timeout--;
        if (timeout == 0) return;
        __NOP();
    }
}

void USART3_SendString(const char *str)
{
    while (*str != '\0')
    {
        USART3_SendByte((uint8_t)*str);
        str++;
    }
}

uint8_t USART3_ReceiveByte(uint32_t timeout_ms)
{
    uint32_t timeout = 0;
    while (USART_GetFlagStatus(USART3, USART_FLAG_RXNE) == RESET)
    {
        timeout++;
        if (timeout > timeout_ms * 1000)
            return 0xFF;
    }
    return (uint8_t)USART_ReceiveData(USART3);
}