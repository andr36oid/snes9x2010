LOCAL_PATH := $(call my-dir)

CORE_DIR := $(LOCAL_PATH)/..

include $(CORE_DIR)/build/Makefile.common

COREFLAGS := -DHAVE_THREADS $(COREDEFINES) -ffast-math -funroll-loops -DINLINE=inline -D__LIBRETRO__ -DFRONTEND_SUPPORTS_RGB565 $(INCFLAGS)

GIT_VERSION := " $(shell git rev-parse --short HEAD || echo unknown)"
ifneq ($(GIT_VERSION)," unknown")
  COREFLAGS += -DGIT_VERSION=\"$(GIT_VERSION)\"
endif

include $(CLEAR_VARS)
LOCAL_MODULE    := retro
LOCAL_SRC_FILES := $(SOURCES_C)
LOCAL_CFLAGS    := $(COREFLAGS)
LOCAL_LDFLAGS   := -Wl,-version-script=$(CORE_DIR)/libretro/link.T

ifeq ($(TARGET_ARCH_ABI),armeabi-v7a)
  LOCAL_ARM_NEON := true
endif

ifeq ($(A35),1)
  ifeq ($(TARGET_ARCH_ABI),arm64-v8a)
    # Keep local paths out of file names and the stripped ELF build ID.
    LOCAL_CFLAGS += -ffile-prefix-map=$(abspath $(CORE_DIR))=/snes9x2010
    LOCAL_LDFLAGS += -Wl,--strip-all
    # NDK r27c IR profile from later sections of six gameplay replays.
    LOCAL_CFLAGS += -fprofile-use=$(LOCAL_PATH)/a35.profdata -mllvm -static-func-full-module-prefix=false
  endif
endif

include $(BUILD_SHARED_LIBRARY)
