#include "stm32f1xx.h"

#define LED_PIN 13U

static void delay_ms(uint32_t ms)
{
    SysTick->LOAD = SystemCoreClock / 1000U - 1U;
    SysTick->VAL = 0U;

    SysTick->CTRL = SysTick_CTRL_CLKSOURCE_Msk |
                    SysTick_CTRL_ENABLE_Msk;

    while (ms > 0U)
    {
        while (!(SysTick->CTRL &
                 SysTick_CTRL_COUNTFLAG_Msk))
        {
        }

        ms--;
    }

    SysTick->CTRL = 0U;
}

int main(void)
{
    SystemCoreClockUpdate();

    // Enable GPIOC peripheral clock
    RCC->APB2ENR |= RCC_APB2ENR_IOPCEN;

    // Configure PC13 as push-pull output, 2 MHz
    GPIOC->CRH &= ~(0xFU << 20U);
    GPIOC->CRH |=  (0x2U << 20U);

    // Initially turn off the LED
    GPIOC->BSRR = (1U << LED_PIN);

    while (1)
    {
        // Turn on the LED
        GPIOC->BRR = (1U << LED_PIN);
        delay_ms(500);

        // Turn off the LED
        GPIOC->BSRR = (1U << LED_PIN);
        delay_ms(500);
    }
}
