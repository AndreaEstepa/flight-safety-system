# Copyright 2026 kareiku
# Requires GNU make and a GNAT-compatible compiler.

VERBOSE ?=
DEBUG ?=
Q := $(if $(DEBUG),,@)

ROOT ?= $(abspath .)
BUILD_DIR ?= $(ROOT)/build
GNAT_ADC ?= $(ROOT)/gnat.adc

SRC_DIR ?= src
INCLUDE_DIR ?= include
MAIN_PROC ?= main
TEST_DIR ?= test

SOURCE_DIRS ?= $(SRC_DIR) $(INCLUDE_DIR) $(if $(TEST_DIR),$(TEST_DIR))
EXCLUDE_DIRS ?= $(BUILD_DIR) $(ROOT)/.git

GNATMAKE ?= sparc-ork-gnatmake
NM ?= sparc-ork-nm
SIZE ?= sparc-ork-size

GF ?= -g
BF ?=
LF ?= -k -specs ork_specs -mcpu=cypress
GNAT_QUIET_FLAG := $(if $(VERBOSE),,-q)

OBJ_DIR ?= $(BUILD_DIR)/obj
BIN_DIR ?= $(BUILD_DIR)/bin

SOURCE_DIRS_ABS := $(foreach d,$(SOURCE_DIRS),$(if $(filter /%,$(d)),$(d),$(ROOT)/$(d)))
EXCLUDE_DIRS_ABS := $(foreach d,$(EXCLUDE_DIRS),$(if $(filter /%,$(d)),$(d),$(ROOT)/$(d)))

SOURCE_DIRS_FOUND := $(shell find $(SOURCE_DIRS_ABS) -type d \
	$(foreach d,$(EXCLUDE_DIRS_ABS),! -path '$(d)' ! -path '$(d)/*') \
	-print 2>/dev/null)
GNAT_SOURCE_FLAGS := $(addprefix -aI,$(SOURCE_DIRS_FOUND)) -aO$(OBJ_DIR) -I-

MAIN_SOURCE := $(ROOT)/$(SRC_DIR)/$(MAIN_PROC).adb
MAIN_TARGET := $(BIN_DIR)/$(MAIN_PROC)

ifneq ($(strip $(TEST_DIR)),)
TEST_SOURCES := $(wildcard $(ROOT)/$(TEST_DIR)/*.adb)
TEST_TARGETS := $(addprefix $(BIN_DIR)/,$(basename $(notdir $(TEST_SOURCES))))
endif

.NOTPARALLEL:

.PHONY: all test clean
all: $(MAIN_TARGET) $(TEST_TARGETS)
test: $(TEST_TARGETS)

$(OBJ_DIR) $(BIN_DIR):
	$(Q)mkdir -p "$@"

$(OBJ_DIR)/gnat.adc: $(GNAT_ADC) | $(OBJ_DIR)
	$(Q)cp "$<" "$@"

$(MAIN_TARGET): $(MAIN_SOURCE) $(OBJ_DIR)/gnat.adc | $(OBJ_DIR) $(BIN_DIR)
	$(Q)cd "$(OBJ_DIR)" && $(GNATMAKE) $(GNAT_QUIET_FLAG) \
		$(GNAT_SOURCE_FLAGS) -o "$@" "$(MAIN_PROC)" \
		-cargs $(GF) -bargs $(BF) -largs $(LF)
	$(Q)$(NM) "$@" > "$(OBJ_DIR)/$(MAIN_PROC).nm"
	$(Q)$(SIZE) "$@"

ifneq ($(strip $(TEST_DIR)),)
$(BIN_DIR)/%: $(ROOT)/$(TEST_DIR)/%.adb $(OBJ_DIR)/gnat.adc | $(OBJ_DIR) $(BIN_DIR)
	$(Q)cd "$(OBJ_DIR)" && $(GNATMAKE) $(GNAT_QUIET_FLAG) \
		$(GNAT_SOURCE_FLAGS) -o "$@" "$*" \
		-cargs $(GF) -bargs $(BF) -largs $(LF)
	$(Q)$(NM) "$@" > "$(OBJ_DIR)/$*.nm"
	$(Q)$(SIZE) "$@"
endif

clean:
	$(Q)rm -rf "$(BUILD_DIR)"

# Made with the assistance of GPT-6 Luna Fast, model by OpenAI. This disclaimer
# was written by the developer himself, Alberto, after having understood and
# validated the code above.
