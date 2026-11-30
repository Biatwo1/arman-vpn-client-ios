# hev-socks5-tunnel for the iPhone: the static library the tunnel extension
# (app/ios/PacketTunnel) links. The sources are the Android build's
# (app/android/hev-socks5-tunnel, the same files), compiled as its Android.mk
# compiles them: the source lists and flags of its build.mk and of the
# third-part modules' own build.mk and configs.mk. Needs Xcode (xcrun);
# scripts/build-ios-core.sh runs it.
#
#   make -C app/ios/hev
#
# Output: app/ios/Frameworks/libhev-socks5-tunnel.a (arm64, iPhoneOS).
# REV_ID is hev-socks5-tunnel's version, which the Android build passes too.

SRC   := ../../android/hev-socks5-tunnel
OUT   := ../Frameworks
BUILD := build

SDK    := $(shell xcrun --sdk iphoneos --show-sdk-path)
TARGET := arm64-apple-ios12.0
CC     := xcrun clang
CFLAGS := -O3 -fno-stack-clash-protection -isysroot $(SDK) -target $(TARGET)
CFLAGS += -DFD_SET_DEFINED -DSOCKLEN_T_DEFINED -DENABLE_LIBRARY
INCLUDES := -I$(SRC)/src -I$(SRC)/src/misc -I$(SRC)/src/core/include \
            -I$(SRC)/third-part/yaml/include \
            -I$(SRC)/third-part/lwip/src/include \
            -I$(SRC)/third-part/lwip/src/ports/include \
            -I$(SRC)/third-part/hev-task-system/include

# The modules' build.mk files give the source lists (SRCFILES) with this.
rwildcard=$(foreach d,$(wildcard $1*), \
          $(call rwildcard,$d/,$2) \
          $(filter $(subst *,%,$2),$d))

HEV_DIR := $(abspath $(SRC))
# hev-socks5-tunnel itself: build.mk also makes VERSION_CFLAGS of REV_ID.
REV_ID  := 2.19.3
SRCDIR  := $(HEV_DIR)/src
include $(HEV_DIR)/build.mk
# hev-jni.c is the Android app's binding (nothing outside Android).
HEV_SRC := $(filter-out $(SRCDIR)/hev-jni.c,$(SRCFILES))
HEV_OBJ := $(patsubst $(HEV_DIR)/src/%,$(BUILD)/hev/%,$(patsubst %.S,%.o,$(HEV_SRC:.c=.o)))

YAML_DIR := $(HEV_DIR)/third-part/yaml
SRCDIR   := $(YAML_DIR)/src
include $(YAML_DIR)/build.mk
include $(YAML_DIR)/configs.mk
YAML_SRC := $(SRCFILES)
YAML_FLAGS := $(CONFIG_CFLAGS)
YAML_OBJ := $(patsubst $(YAML_DIR)/src/%,$(BUILD)/yaml/%,$(YAML_SRC:.c=.o))

LWIP_DIR := $(HEV_DIR)/third-part/lwip
SRCDIR   := $(LWIP_DIR)/src
include $(LWIP_DIR)/build.mk
LWIP_SRC := $(SRCFILES)
LWIP_OBJ := $(patsubst $(LWIP_DIR)/src/%,$(BUILD)/lwip/%,$(patsubst %.S,%.o,$(LWIP_SRC:.c=.o)))

TASK_DIR := $(HEV_DIR)/third-part/hev-task-system
SRCDIR   := $(TASK_DIR)/src
include $(TASK_DIR)/build.mk
include $(TASK_DIR)/configs.mk
TASK_SRC := $(SRCFILES)
TASK_FLAGS := $(CONFIG_CFLAGS)
TASK_OBJ := $(patsubst $(TASK_DIR)/src/%,$(BUILD)/task/%,$(patsubst %.S,%.o,$(TASK_SRC:.c=.o)))

OBJS := $(HEV_OBJ) $(YAML_OBJ) $(LWIP_OBJ) $(TASK_OBJ)
LIB  := $(OUT)/libhev-socks5-tunnel.a

all: $(LIB)

$(LIB): $(OBJS)
	@mkdir -p $(OUT)
	rm -f $@
	ar rcs $@ $(OBJS)

$(BUILD)/hev/%.o: $(HEV_DIR)/src/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) $(INCLUDES) $(VERSION_CFLAGS) -c $< -o $@

$(BUILD)/yaml/%.o: $(YAML_DIR)/src/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) $(YAML_FLAGS) -I$(YAML_DIR)/src -c $< -o $@

$(BUILD)/lwip/%.o: $(LWIP_DIR)/src/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -I$(LWIP_DIR)/src/include -I$(LWIP_DIR)/src/ports/include -c $< -o $@

$(BUILD)/task/%.o: $(TASK_DIR)/src/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -fvisibility=hidden $(TASK_FLAGS) -I$(TASK_DIR)/src -I$(TASK_DIR)/include -c $< -o $@

$(BUILD)/task/%.o: $(TASK_DIR)/src/%.S
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -I$(TASK_DIR)/src -I$(TASK_DIR)/include -c $< -o $@

clean:
	rm -rf $(BUILD) $(LIB)

.PHONY: all clean
