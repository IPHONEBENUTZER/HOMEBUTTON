TARGET = iphone:clang:latest:9.0
ARCHS = armv7
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = HomeBar
HomeBar_FILES = Tweak.xm
HomeBar_FRAMEWORKS = UIKit
HomeBar_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
include $(THEOS_MAKE_PATH)/tweak.mk
after-install::
	install.exec "killall -9 SpringBoard"
