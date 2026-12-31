################################################################################
# @class    Makefile (build description, not a class)
# @brief    Builds the audio_dsp executable with clang++ (C++17)
# @author   Tri Pham Minh
# @author   GitHub Copilot
################################################################################
# @remark   [Input]: src/*.cpp and include/*.hpp
# @remark   [Output]: build/audio_dsp
# @remark   Recipe lines must start with a TAB, not spaces
################################################################################

# ========================================
# Driver configuration
# ========================================
CXX = clang++
CXXFLAGS = -std=c++17 -Wall -Wextra -Wpedantic -I include -MMD -MP

# ========================================
# User-defined variables
# ========================================
SRCS = $(wildcard src/*.cpp)
OBJS = $(patsubst src/%.cpp, build/%.o, $(SRCS))
DEPS = $(OBJS:.o=.d)

# ========================================
# Target definitions
# ========================================
.PHONY: all clean

all: build/audio_dsp

build/audio_dsp: $(OBJS)
	@mkdir -p $(@D)
	$(CXX) $(CXXFLAGS) $^ -o $@

build/%.o: src/%.cpp
	@mkdir -p $(@D)
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	@rm -rf build

-include $(DEPS)

