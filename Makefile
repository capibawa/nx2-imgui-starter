# make          the plugin and the mod, laid out for the SD card in dist/. a folder that you delete is left out
# make clean

# their names on the SD card
PLUGIN := my-plugin
MOD    := My Mod

ifeq ($(and $(DEVKITPRO),$(IMGUI_DIR),$(NX2_IMGUI_DIR)),)
$(error build it with docker, see README.md)
endif

include $(DEVKITPRO)/libounce/switch2_rules

# all .cpp files in the folders, and what they need of nx2-imgui and dear imgui
IMGUI       := $(notdir $(wildcard $(IMGUI_DIR)/*.cpp))
sources      = $(wildcard $(1)/*.cpp) $(patsubst $(NX2_IMGUI_DIR)/%,%,$(wildcard $(NX2_IMGUI_DIR)/src/common/*.cpp $(NX2_IMGUI_DIR)/src/$(1)/*.cpp)) $(IMGUI)
vpath %.cpp $(NX2_IMGUI_DIR) $(IMGUI_DIR)

CPPFLAGS    += -MMD -MP -I$(NX2_IMGUI_DIR)/include -I$(IMGUI_DIR) -I$(LIBNX)/include
CXXFLAGS    := -std=gnu++20 -g -O2 -Wall -ffunction-sections -fdata-sections -fno-rtti -fno-exceptions $(SWITCH2_CPU) -mtp=soft
LDFLAGS     := -Wl,--gc-sections -L$(PORTLIBS_SWITCH2)/lib -L$(LIBNX)/lib

.PHONY: all plugin mod clean

all: $(wildcard plugin mod)
	cp $(NX2_IMGUI_DIR)/licenses.txt dist

plugin: build/plugin.nso
	rm -rf dist/kaihen
	mkdir -p dist/kaihen/plugins
	cp $< "dist/kaihen/plugins/$(PLUGIN).nso"

mod: build/mod.nso
	rm -rf dist/mods
	mkdir -p "dist/mods/$(MOD)/exefs"
	cp $< "dist/mods/$(MOD)/exefs/subsdk9"
	cp mod/mod.ini "dist/mods/$(MOD)"

build/%.nso: build/%.elf
	elf2nso $< $@

# ---- the plugin. ounce_core is libounce without mimalloc, which doesn't fit a plugin's heap

build/plugin.elf: $(patsubst %.cpp,build/plugin/%.o,$(call sources,plugin))
	$(CXX) -specs=$(LIBNX)/switch.specs $(CXXFLAGS) -fPIE $(LDFLAGS) $^ -lkaihen_plugin -lounce_core -o $@

# the dockerfile has the versions of the toolchain and nx2-imgui
build/plugin/%.o: %.cpp Makefile Dockerfile
	@mkdir -p $(@D)
	$(CXX) $(CPPFLAGS) -DIMGUI_USER_CONFIG='"nx2-imgui/imgui_config.h"' $(CXXFLAGS) -fPIE -c $< -o $@

# ---- the mod. games may use x18, and a module must not export functions to them

MOD_FLAGS   := -fPIC -ffixed-x18 -fvisibility=hidden -fno-asynchronous-unwind-tables -fno-threadsafe-statics
STARTUP     := $(NX2_IMGUI_DIR)/src/startup
MOD_LINK    := -nostdlib -shared -Wl,-T,$(STARTUP)/module.ld -Wl,-Bsymbolic -Wl,-z,text -Wl,-z,defs -Wl,--hash-style=sysv \
               -Wl,--exclude-libs=ALL -Wl,-init=ModuleInit -Wl,--build-id

build/mod.elf: $(patsubst %.cpp,build/mod/%.o,$(call sources,mod) src/startup/runtime.cpp backends/imgui_impl_nvn.cpp) $(STARTUP)/start.s
	$(CXX) $(CXXFLAGS) $(MOD_FLAGS) $(MOD_LINK) $(LDFLAGS) $^ -lounce_core -lc -lm -lgcc -o $@

build/mod/%.o: %.cpp Makefile Dockerfile
	@mkdir -p $(@D)
	$(CXX) $(CPPFLAGS) -DIMGUI_USER_CONFIG='"nx2-imgui/mod_config.h"' $(CXXFLAGS) $(MOD_FLAGS) -c $< -o $@

clean:
	rm -rf build dist

-include $(shell find build -name '*.d' 2>/dev/null)
