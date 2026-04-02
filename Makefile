##--------------------------------------------------------##
TARGET 			:= 	aibaidula
DEBUG 			:= 	0
OPT   			:= 	-O0
OUTDIR 			:= 	out

##--------------------------------------------------------##
CPU 			:= 	-mcpu=cortex-m3
MCU 			:= 	$(CPU) -mthumb

##--------------------------------------------------------##
PREFIX = arm-none-eabi-
CC = $(PREFIX)gcc							# C 编译器
CXX = $(PREFIX)g++							# C++ 编译器
AS = $(PREFIX)gcc -x assembler-with-cpp 	#汇编器 (通常使用 gcc，因为它能很好地处理预处理)
CP = $(PREFIX)objcopy						# 目标文件复制工具 (通用)
SZ = $(PREFIX)size							# 大小分析工具 (通用)

##--------------------------------------------------------##
HEX = $(CP) -O ihex
BIN = $(CP) -O binary -S

##--------------------------------------------------------##
LDSCRIPT 					:= 	\
				STM32F103XB_FLASH.ld
LIBDIR 			:=
LIBS 			:= -lc -lm -lnosys -lstdc++
LDFLAGS 		:= $(MCU) -specs=nano.specs -T$(LDSCRIPT) $(LIBDIR) $(LIBS) -Wl,-Map=$(OUTDIR)/$(TARGET).map,--cref -Wl,--gc-sections

##--------------------------------------------------------##
ASFLAGS 		:= \
$(MCU) $(OPT) -Wall -fdata-sections -ffunction-sections

##--------------------------------------------------------##
C_DEFS 			:=  \
-DSTM32F10X_MD\
-DUSE_STDPERIPH_DRIVER
# 				-Dassert_param 							\
				

##--------------------------------------------------------##
CFLAGS 			+= \
$(MCU) $(C_DEFS) $(HAL_INCLUDES) $(CC_INCLUDES) $(OPT) -Wall -fdata-sections -ffunction-sections
CXXFLAGS		+= \
$(MCU) $(C_DEFS) $(HAL_INCLUDES) $(CXX_INCLUDES) $(OPT) -Wall -fdata-sections -ffunction-sections \
-std=c++11 -fno-exceptions -fno-rtti

ifeq ($(DEBUG), 1)
CFLAGS += -g -gdwarf-2
endif
CFLAGS += -MMD -MP -MF"$(@:%.o=%.d)"

ifeq ($(DEBUG), 1)
CXXFLAGS += -g -gdwarf-2
endif
CXXFLAGS += -MMD -MP -MF"$(@:%.o=%.d)"

##--------------------------------------------------------##
HAL_INCLUDES 	:= 											\
				-IDrivers/STM32F1xx_HAL_Driver/Inc 			\
				-IDrivers/CMSIS/Include						\
				-IDrivers/CMSIS/Device/ST/STM32F1xx/Include

CC_INCLUDES		:=	-IAPP/inc
CXX_INCLUDES	:=	-IAPP/inc

##--------------------------------------------------------##
HAL_SOURCES		:= 	\
$(wildcard Drivers/STM32F1xx_HAL_Driver/Src/*.c)\
Drivers/CMSIS/Device/ST/STM32F1xx/Src/system_stm32f10x.c
##--------------------------------------------------------##
CC_SOURCES		:= \
$(wildcard APP/src/*.c)
CXX_SOURCES		:= \
$(wildcard APP/src/*.cpp)

##--------------------------------------------------------##
-include $(wildcard $(OUTDIR)/*.d)

##--------------------------------------------------------##
ASSRC 				:=  \
				startup_stm32f103xb.s

##--------------------------------------------------------##
OBJECTS			 = $(addprefix $(OUTDIR)/,$(notdir $(CC_SOURCES:.c=.o)))
OBJECTS			+= $(addprefix $(OUTDIR)/,$(notdir $(HAL_SOURCES:.c=.o)))
OBJECTS			+= $(addprefix $(OUTDIR)/,$(notdir $(CXX_SOURCES:.cpp=.o)))
OBJECTS 		+= $(addprefix $(OUTDIR)/,$(notdir $(ASSRC:.s=.o)))
		
##--------------------------------------------------------##
vpath %.c $(sort $(dir $(HAL_SOURCES) $(CC_SOURCES)))
vpath %.cpp $(sort $(dir $(CXX_SOURCES)))
vpath %.s $(sort $(dir $(ASSRC)))

##--------------------------------------------------------##
all: $(OUTDIR)/$(TARGET).elf $(OUTDIR)/$(TARGET).hex $(OUTDIR)/$(TARGET).bin
.PHONY: all clean show

##--------------------------------------------------------##
$(OUTDIR)/%.o: %.c Makefile | $(OUTDIR)				
	$(CC) -c $(CFLAGS) -Wa,-a,-ad,-alms=$(OUTDIR)/$(notdir $(<:.c=.lst)) $< -o $@
$(OUTDIR)/%.o: %.cpp Makefile | $(OUTDIR)				
	$(CXX) -c $(CXXFLAGS) -Wa,-a,-ad,-alms=$(OUTDIR)/$(notdir $(<:.cpp=.lst)) $< -o $@
$(OUTDIR)/%.o: %.s Makefile | $(OUTDIR)				# 编译汇编文件
	$(AS) -c $(ASFLAGS) $< -o $@

$(OUTDIR)/$(TARGET).elf: $(OBJECTS) Makefile				# 链接所有目标文件
	$(CXX) $(OBJECTS) $(LDFLAGS) -o $@
	$(SZ) $@ 

$(OUTDIR)/%.hex: $(OUTDIR)/%.elf | $(OUTDIR)		# 生成 HEX 文件 (使用通用的 CP 变量)
	$(CP) -O ihex $< $@

$(OUTDIR)/%.bin: $(OUTDIR)/%.elf | $(OUTDIR)
	$(CP) -O binary -S $< $@

##--------------------------------------------------------##
$(OUTDIR):
	mkdir -p $@

##--------------------------------------------------------##
show :
	$(info $("--------------------------------------------------"))	
	@echo $(HAL_SOURCES)

##--------------------------------------------------------##
clear : 
	@del /q $(OUTDIR)\*.\n*
	@echo "Deleted  oK"
