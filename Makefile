# Disable built-in rules
MAKEFLAGS += --no-builtin-rules

TARGET := main
BUILD_DIR ?= build

SRC_DIRS := src #src/utils
SRCS := $(foreach d,$(SRC_DIRS),$(wildcard $(d)/*.cpp))

OBJS := $(patsubst %.cpp,$(BUILD_DIR)/%.o,$(SRCS))
DEPS := $(OBJS:.o=.d)

CXX ?= g++

CPPFLAGS := -D_GLIBCXX_DEBUG -Iinclude
# -Iincludelook in "include" dir for header files
CXXFLAGS := -Wall -Wextra -Werror -pedantic -Wno-comment -g
CXXSTD := -std=c++20

SANITIZERS := -fsanitize=address -fsanitize=undefined
CXXFLAGS += $(SANITIZERS)
LDFLAGS  += $(SANITIZERS)

DEPFLAGS := -MMD -MP

.PHONY: all run clean

all: $(BUILD_DIR)/$(TARGET)

run: all
	./$(BUILD_DIR)/$(TARGET)

$(BUILD_DIR):
	@mkdir -p $@

$(BUILD_DIR)/$(TARGET): $(OBJS) | $(BUILD_DIR)
	$(CXX) $^ $(LDFLAGS) $(LDLIBS) -o $@

$(BUILD_DIR)/%.o: %.cpp | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) $(CXXSTD) $(DEPFLAGS) -c $< -o $@

-include $(DEPS)

clean:
	$(RM) -r $(BUILD_DIR)
