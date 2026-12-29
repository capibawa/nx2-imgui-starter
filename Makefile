# make          the app, the plugin and the mod, laid out for the SD card in dist/. a folder that you delete is left out
# make clean

# their names on the SD card
APP    := my-app
PLUGIN := my-plugin
MOD    := My Mod

# in hbmenu
APP_TITLE   := My App
APP_AUTHOR  := Me
APP_VERSION := 1.0

ifeq ($(and $(DEVKITPRO),$(IMGUI_DIR),$(NX2_IMGUI_DIR)),)
$(error build it with docker, see README.md)
endif

include $(DEVKITPRO)/libounce/switch2_rules

# all .cpp files in the folder $(1), and what they need of dear imgui and nx2-imgui, $(2)
IMGUI       := $(notdir $(wildcard $(IMGUI_DIR)/*.cpp))
objects      = $(patsubst %.cpp,build/$(1)/%.o,$(wildcard $(1)/*.cpp) $(patsubst $(NX2_IMGUI_DIR)/%,%,$(wildcard $(2:%=$(NX2_IMGUI_DIR)/%))) $(IMGUI))
vpath %.cpp $(NX2_IMGUI_DIR) $(IMGUI_DIR)

CPPFLAGS    += -MMD -MP -I$(NX2_IMGUI_DIR)/include -I$(IMGUI_DIR) -I$(LIBNX)/include
CXXFLAGS    := -std=gnu++20 -g -O2 -Wall -ffunction-sections -fdata-sections -fno-rtti -fno-exceptions $(SWITCH2_CPU) -mtp=soft
LDFLAGS     := -Wl,--gc-sections -L$(PORTLIBS_SWITCH2)/lib -L$(LIBNX)/lib

.PHONY: all app plugin mod dist clean

all: $(wildcard app plugin mod)
	cp $(NX2_IMGUI_DIR)/licenses.txt dist

# always packed again, as a new icon or file in romfs can have an old date
app: build/app.elf build/app.nacp dist
	mkdir -p dist/switch
	elf2nro $< "dist/switch/$(APP).nro" --icon=$(APP_ICON) --nacp=build/app.nacp $(addprefix --romfsdir=,$(wildcard app/romfs))

plugin: build/plugin.nso dist
	mkdir -p dist/kaihen/plugins
	cp $< "dist/kaihen/plugins/$(PLUGIN).nso"

mod: build/mod.nso dist
	mkdir -p "dist/mods/$(MOD)/exefs"
	cp $< "dist/mods/$(MOD)/exefs/subsdk9"
	cp mod/mod.ini "dist/mods/$(MOD)"

# empty each time, or files with an old name would stay
dist:
	rm -rf dist
	mkdir dist

build/%.nso: build/%.elf
	elf2nso $< $@

# ---- the app

APP_ICON    := $(firstword $(wildcard app/icon.jpg) $(LIBNX)/default_icon.jpg)

build/app.nacp: Makefile
	@mkdir -p $(@D)
	nacptool --create "$(APP_TITLE)" "$(APP_AUTHOR)" "$(APP_VERSION)" $@

build/app.elf: $(call objects,app,backends/imgui_impl_drako3d.cpp backends/imgui_impl_ounce.cpp)
	$(CXX) -specs=$(LIBNX)/switch.specs $(CXXFLAGS) -fPIE $(LDFLAGS) $^ -ldrako3d -lnx -o $@

# the dockerfile has the versions of the toolchain and nx2-imgui. a header in app/ can replace one of nx2-imgui's
build/app/%.o: %.cpp Makefile Dockerfile $(wildcard app/*.h)
	@mkdir -p $(@D)
	$(CXX) $(CPPFLAGS) -I$(NX2_IMGUI_DIR)/backends -I$(NX2_IMGUI_DIR)/examples/app/common -DIMGUI_DISABLE_DEFAULT_SHELL_FUNCTIONS $(CXXFLAGS) -fPIE -c $< -o $@

# ---- the plugin. ounce_core is libounce without mimalloc, which doesn't fit a plugin's heap

build/plugin.elf: $(call objects,plugin,src/common/*.cpp src/plugin/*.cpp)
	$(CXX) -specs=$(LIBNX)/switch.specs $(CXXFLAGS) -fPIE $(LDFLAGS) $^ -lkaihen_plugin -lounce_core -o $@

build/plugin/%.o: %.cpp Makefile Dockerfile
	@mkdir -p $(@D)
	$(CXX) $(CPPFLAGS) -DIMGUI_USER_CONFIG='"nx2-imgui/imgui_config.h"' $(CXXFLAGS) -fPIE -c $< -o $@

# ---- the mod. games may use x18, and a module must not export functions to them

MOD_FLAGS   := -fPIC -ffixed-x18 -fvisibility=hidden -fno-asynchronous-unwind-tables -fno-threadsafe-statics
STARTUP     := $(NX2_IMGUI_DIR)/src/startup
MOD_LINK    := -nostdlib -shared -Wl,-T,$(STARTUP)/module.ld -Wl,-Bsymbolic -Wl,-z,text -Wl,-z,defs -Wl,--hash-style=sysv \
               -Wl,--exclude-libs=ALL -Wl,-init=ModuleInit -Wl,--build-id

build/mod.elf: $(call objects,mod,src/common/*.cpp src/mod/*.cpp src/startup/*.cpp backends/imgui_impl_nvn.cpp) $(STARTUP)/start.s
	$(CXX) $(CXXFLAGS) $(MOD_FLAGS) $(MOD_LINK) $(LDFLAGS) $^ -lounce_core -lc -lm -lgcc -o $@

build/mod/%.o: %.cpp Makefile Dockerfile
	@mkdir -p $(@D)
	$(CXX) $(CPPFLAGS) -DIMGUI_USER_CONFIG='"nx2-imgui/mod_config.h"' $(CXXFLAGS) $(MOD_FLAGS) -c $< -o $@

clean:
	rm -rf build dist

-include $(shell find build -name '*.d' 2>/dev/null)
