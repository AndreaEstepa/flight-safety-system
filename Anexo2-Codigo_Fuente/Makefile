# Copyright (C) 2026 kareiku
# Requires GNU make and a GNAT-compatible compiler.

VERBOSE ?=
DEBUG ?=
Q := $(if $(DEBUG),,@)

ROOT ?= $(abspath .)
BUILD_DIR ?= $(ROOT)/build
GNAT_ADC ?= $(ROOT)/gnat.adc

SOURCE_DIR := src
INCLUDE_DIR := include
TEST_DIR := test
MAIN_PROCEDURE := main

SOURCE_DIRS ?= $(INCLUDE_DIR) $(SOURCE_DIR) $(TEST_DIR)
EXCLUDE_DIRS ?= $(BUILD_DIR) $(ROOT)/.git
SOURCE_DIRS_ABS := $(foreach d,$(SOURCE_DIRS),$(if $(filter /%,$(d)),$(d),$(ROOT)/$(d)))
EXCLUDE_DIRS_ABS := $(foreach d,$(EXCLUDE_DIRS),$(if $(filter /%,$(d)),$(d),$(ROOT)/$(d)))

GNATMAKE ?= sparc-ork-gnatmake
NM ?= sparc-ork-nm
SIZE ?= sparc-ork-size

GF ?= -g
BF ?=
LF ?= -k -specs ork_specs -mcpu=cypress
GNAT_QUIET_FLAG := $(if $(VERBOSE),,-q)

OBJ_DIR ?= $(BUILD_DIR)/obj
BIN_DIR ?= $(BUILD_DIR)/bin

SOURCE_DIRS_FOUND := $(shell find $(SOURCE_DIRS_ABS) -type d \
	$(foreach d,$(EXCLUDE_DIRS_ABS),! -path '$(d)' ! -path '$(d)/*') \
	-print 2>/dev/null)
GNAT_SOURCE_FLAGS := $(addprefix -aI,$(SOURCE_DIRS_FOUND)) -aO$(OBJ_DIR) -I-

TEST_SOURCES ?= $(wildcard $(ROOT)/$(TEST_DIR)/*.adb)
EXECUTABLE_SOURCES := $(ROOT)/$(SOURCE_DIR)/$(MAIN_PROCEDURE).adb $(TEST_SOURCES)
EXECUTABLES := $(foreach s,$(EXECUTABLE_SOURCES),$(BIN_DIR)/$(basename $(notdir $(s))))

.PHONY: all test clean
all: $(BIN_DIR)/$(MAIN_PROCEDURE) $(filter-out $(BIN_DIR)/$(MAIN_PROCEDURE),$(EXECUTABLES))

test: $(filter-out $(BIN_DIR)/$(MAIN_PROCEDURE),$(EXECUTABLES))

$(OBJ_DIR) $(BIN_DIR):
	$(Q)mkdir -p "$@"

$(OBJ_DIR)/gnat.adc: $(GNAT_ADC) | $(OBJ_DIR)
	$(Q)cp "$<" "$@"

$(BIN_DIR)/%: $(ROOT)/$(SOURCE_DIR)/$(MAIN_PROCEDURE).adb $(OBJ_DIR)/gnat.adc | $(OBJ_DIR) $(BIN_DIR)
	$(Q)cd "$(OBJ_DIR)" && $(GNATMAKE) $(GNAT_QUIET_FLAG) $(GNAT_SOURCE_FLAGS) -o "$@" $(MAIN_PROCEDURE) \
		-cargs $(GF) -bargs $(BF) -largs $(LF)
	$(Q)$(NM) "$@" > "$(OBJ_DIR)/$*.nm"
	$(Q)$(SIZE) "$@"

$(BIN_DIR)/%: $(ROOT)/test/%.adb $(OBJ_DIR)/gnat.adc | $(OBJ_DIR) $(BIN_DIR)
	$(Q)cd "$(OBJ_DIR)" && $(GNATMAKE) $(GNAT_QUIET_FLAG) $(GNAT_SOURCE_FLAGS) -o "$@" "$*" \
		-cargs $(GF) -bargs $(BF) -largs $(LF)
	$(Q)$(NM) "$@" > "$(OBJ_DIR)/$*.nm"
	$(Q)$(SIZE) "$@"

clean:
	$(Q)rm -rf "$(BUILD_DIR)"
