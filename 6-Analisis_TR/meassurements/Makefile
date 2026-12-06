# Copyright (C) 2026 kareiku
# This Makefile requires GNU make; other implementations may produce errors.

# Set a value or use the -e option to enable the different verbosity levels.
VERBOSE :=
DEBUG :=

Q := $(if $(DEBUG),,@)

ROOT := $(abspath .)

APP_NAME := main

BUILD_DIR            := $(ROOT)/build
GNAT_ADC             := $(ROOT)/gnat.adc
SOURCE_DIRS_RELPATHS := lib include src test
TEST_SOURCE_DIR      := $(ROOT)/test
TEST_BUILD_DIR       := $(BUILD_DIR)/test

SOURCE_DIRS_ABSPATHS := $(addprefix $(ROOT)/,$(SOURCE_DIRS_RELPATHS))

SOURCE_DIRS := $(shell find $(SOURCE_DIRS_ABSPATHS) -type d \
                ! -path '$(BUILD_DIR)' \
                ! -path '$(BUILD_DIR)/*' \
                ! -path '$(ROOT)/.git' \
                ! -path '$(ROOT)/.git/*' \
                -exec realpath {} + \
                2>/dev/null)

TEST_MAINS ?= $(patsubst $(TEST_SOURCE_DIR)/%,%,$(basename $(shell find $(TEST_SOURCE_DIR) -type f -name '*.adb' -print 2>/dev/null)))

GNATMAKE := sparc-ork-gnatmake
NM       := sparc-ork-nm
SIZE     := sparc-ork-size

BF :=
GF := -g $(if $(VERBOSE),-gnatwa,)
LF := -k -specs ork_specs -mcpu=cypress

DIST_DIR := $(BUILD_DIR)/dist
OBJ_DIR  := $(BUILD_DIR)/obj
GNAT_QUIET_FLAG := $(if $(VERBOSE),,-q)
GNAT_SOURCE_FLAGS := $(addprefix -aI,$(SOURCE_DIRS)) -aO$(OBJ_DIR) -I-

APP_OUTPUT   := $(DIST_DIR)/$(notdir $(basename $(APP_NAME)))
TEST_OUTPUTS := $(addprefix $(TEST_BUILD_DIR)/,$(TEST_MAINS))

.PHONY: all test clean FORCE

.NOTPARALLEL:
all: $(APP_OUTPUT) $(TEST_OUTPUTS)
	$(Q)find $(BUILD_DIR)/dist/ -type f -exec cp -t $(ROOT) {} +

test: $(TEST_OUTPUTS)

$(OBJ_DIR) $(TEST_BUILD_DIR) $(DIST_DIR):
	$(Q)mkdir -p "$@"

# GNAT only reads gnat.adc from the directory it compiles in (OBJ_DIR), so copy it there.
$(OBJ_DIR)/gnat.adc: $(GNAT_ADC) | $(OBJ_DIR)
	$(Q)cp "$<" "$@"

$(DIST_DIR)/%: FORCE $(OBJ_DIR)/gnat.adc | $(OBJ_DIR) $(DIST_DIR)
	$(Q)cd "$(OBJ_DIR)" && $(GNATMAKE) $(GNAT_QUIET_FLAG) $(GNAT_SOURCE_FLAGS) -o "$@" "$*" \
		-cargs $(GF) -bargs $(BF) -largs $(LF) \
		-Xlinker -Map -Xlinker "$(OBJ_DIR)/$*.map"
	$(Q)$(NM) "$@" > "$(OBJ_DIR)/$*.nm"
	$(Q)$(SIZE) "$@"

$(TEST_BUILD_DIR)/%: FORCE $(OBJ_DIR)/gnat.adc | $(OBJ_DIR)
	$(Q)mkdir -p "$(dir $@)"
	$(Q)cd "$(OBJ_DIR)" && $(GNATMAKE) $(GNAT_QUIET_FLAG) $(GNAT_SOURCE_FLAGS) -o "$@" "$(notdir $*)" \
		-cargs $(GF) -bargs $(BF) -largs $(LF) \
		-Xlinker -Map -Xlinker "$(OBJ_DIR)/$(notdir $*).map"
	$(Q)$(NM) "$@" > "$(OBJ_DIR)/$(notdir $*).nm"
	$(Q)$(SIZE) "$@"

clean: FORCE
	$(Q)rm -rf "$(BUILD_DIR)"
