#include "USART2.hpp"

void USART2_Init(void)
{
    GPIO_InitTypeDef GPIO_InitStruct = {0};
    USART_InitTypeDef USART_InitStruct = {0};

    // 步骤1：使能时钟
    RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA, ENABLE);  // GPIOA时钟
    RCC_APB1PeriphClockCmd(RCC_APB1Periph_USART2, ENABLE); // USART2时钟（APB1）

    // 步骤2：配置GPIO复用功能
    // PA2（USART2_TX）：复用推挽输出
    GPIO_InitStruct.GPIO_Pin = GPIO_Pin_2;
    GPIO_InitStruct.GPIO_Mode = GPIO_Mode_AF_PP;  // 复用推挽输出（核心！区别普通输出）
    GPIO_InitStruct.GPIO_Speed = GPIO_Speed_50MHz;
    GPIO_Init(GPIOA, &GPIO_InitStruct);

    // PA3（USART2_RX）：浮空输入
    GPIO_InitStruct.GPIO_Pin = GPIO_Pin_3;
    GPIO_InitStruct.GPIO_Mode = GPIO_Mode_IN_FLOATING; // 浮空输入（无需上拉/下拉）
    GPIO_Init(GPIOA, &GPIO_InitStruct);

    // 步骤3：配置USART2参数（9600波特率，8N1）
    USART_InitStruct.USART_BaudRate = 9600;
    USART_InitStruct.USART_WordLength = USART_WordLength_8b;  // 8位数据位
    USART_InitStruct.USART_StopBits = USART_StopBits_1;        // 1位停止位
    USART_InitStruct.USART_Parity = USART_Parity_No;          // 无校验位
    USART_InitStruct.USART_HardwareFlowControl = USART_HardwareFlowControl_None; // 无硬件流控
    USART_InitStruct.USART_Mode = USART_Mode_Tx | USART_Mode_Rx; // 同时开启收发
    USART_Init(USART2, &USART_InitStruct);

    // 步骤4：使能USART2
    USART_Cmd(USART2, ENABLE);
}

// USART2发送单个字节
void USART2_SendByte(uint8_t ch)
{
    // 等待发送缓冲区为空（TXE标志置1）
    while (USART_GetFlagStatus(USART2, USART_FLAG_TXE) == RESET);
    USART_SendData(USART2, ch); // 发送字节
}

// USART2发送字符串
void USART2_SendString(const char *str) // 加const消除C++字符串常量警告
{
    while (*str != '\0')
    {
        USART2_SendByte((uint8_t)*str);
        str++;
    }
}

uint8_t USART2_ReceiveByte(uint32_t timeout_ms)
{
    uint32_t timeout = 0;
    while (USART_GetFlagStatus(USART2, USART_FLAG_RXNE) == RESET) // 等待接收缓冲区非空
    {
        timeout++;
        if (timeout > timeout_ms * 1000) // 简单超时计数（适配ms级）
            return 0xFF; // 超时返回
    }
    return (uint8_t)USART_ReceiveData(USART2); // 返回接收的字节
}
