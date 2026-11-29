THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = DTPasscode

DTPasscode_FILES = Tweak.x
DTPasscode_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
