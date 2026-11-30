.syntax unified
.cpu cortex-m3
.thumb

.section .isr_vector, "a", %progbits
.align 2

.global g_pfnVectors

g_pfnVectors:
    .word _estack
    .word Reset_Handler

    /* Cortex-M3 exception vectors */
    .rept 5
    .word Default_Handler
    .endr

    .rept 4
    .word 0
    .endr

    .word Default_Handler
    .word Default_Handler
    .word 0
    .word Default_Handler
    .word Default_Handler

    /* STM32F103 medium-density IRQ vectors */
    .rept 43
    .word Default_Handler
    .endr

.section .text.Reset_Handler, "ax", %progbits
.global Reset_Handler
.type Reset_Handler, %function
.thumb_func

Reset_Handler:
    /* Copy initialized data from Flash to RAM */
    ldr r0, =_sidata
    ldr r1, =_sdata
    ldr r2, =_edata

CopyData:
    cmp r1, r2
    bcs InitBss
    ldr r3, [r0], #4
    str r3, [r1], #4
    b CopyData

InitBss:
    /* Clear the BSS section */
    ldr r1, =_sbss
    ldr r2, =_ebss
    movs r3, #0

ClearBss:
    cmp r1, r2
    bcs StartProgram
    str r3, [r1], #4
    b ClearBss

StartProgram:
    bl SystemInit
    bl main

Stop:
    b Stop

.size Reset_Handler, .-Reset_Handler

.section .text.Default_Handler, "ax", %progbits
.global Default_Handler
.type Default_Handler, %function
.thumb_func

Default_Handler:
    b Default_Handler

.size Default_Handler, .-Default_Handler
