.RECIPEPREFIX := >

PREFIX = arm-none-eabi-

CC = $(PREFIX)gcc
OBJCOPY = $(PREFIX)objcopy
SIZE = $(PREFIX)size

MCU = cortex-m3

BUILD_DIR = build
TARGET = $(BUILD_DIR)/firmware

CMSIS_CORE = third_party/cmsis-core
CMSIS_DEVICE = third_party/cmsis-device-f1

SYSTEM_SRC = $(CMSIS_DEVICE)/Source/Templates/system_stm32f1xx.c

CFLAGS = -mcpu=$(MCU) -mthumb
CFLAGS += -DSTM32F103xB
CFLAGS += -Wall -Wextra -Os -g
CFLAGS += -ffreestanding -fno-builtin
CFLAGS += -ffunction-sections -fdata-sections
CFLAGS += -I$(CMSIS_CORE)/Include
CFLAGS += -I$(CMSIS_DEVICE)/Include

LDFLAGS = -mcpu=$(MCU) -mthumb
LDFLAGS += -Tstm32f103c8.ld
LDFLAGS += -nostdlib
LDFLAGS += -Wl,--gc-sections
LDFLAGS += -Wl,-Map=$(TARGET).map
LDFLAGS += -Wl,--print-memory-usage

OBJS = $(BUILD_DIR)/main.o
OBJS += $(BUILD_DIR)/startup.o
OBJS += $(BUILD_DIR)/system_stm32f1xx.o

all: $(TARGET).elf $(TARGET).bin $(TARGET).hex

$(BUILD_DIR):
>mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/main.o: src/main.c | $(BUILD_DIR)
>$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/startup.o: src/startup.s | $(BUILD_DIR)
>$(CC) -mcpu=$(MCU) -mthumb -c $< -o $@

$(BUILD_DIR)/system_stm32f1xx.o: $(SYSTEM_SRC) | $(BUILD_DIR)
>$(CC) $(CFLAGS) -c $< -o $@

$(TARGET).elf: $(OBJS) stm32f103c8.ld
>$(CC) $(LDFLAGS) $(OBJS) -lgcc -o $@
>$(SIZE) $@

$(TARGET).bin: $(TARGET).elf
>$(OBJCOPY) -O binary $< $@

$(TARGET).hex: $(TARGET).elf
>$(OBJCOPY) -O ihex $< $@

clean:
>rm -rf $(BUILD_DIR)

.PHONY: all clean